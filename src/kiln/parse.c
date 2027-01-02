// parse.c - the whole source file to an AST: fnlist, in source order.
//
// The grammar here is what phase 1's first task needs: a list of fn definitions, a
// block of statements, and the statements 'return', a nested block, an expression
// statement and ';'. An expression is a primary (a number, a string, a name, a call,
// parentheses) until Task 2 adds the operator ladder in front of parse_expr; the
// kinds for everything later is already in kiln.h, so no name changes there.

#include "kiln.h"

struct Fn *curfn;         // the function whose body is being read (its names)
struct Fn *prevfns;       // the functions of the sources parsed before this one

// a copy of s out of the arena: name and str are the lexer's one buffers, so nothing
// may keep a pointer into them
char *nsave(char *s) { char *p; p = amalloc(strlen(s) + 1); strcpy(p, s); return p; }

// the same for a string literal: its slen bytes, then a NUL (a copy by hand, because
// a literal may hold a NUL byte and strcpy would stop at it)
char *ssave(char *s, int n) { char *p; int i; p = amalloc(n + 1); i = 0; while (i < n) { p[i] = s[i]; i = i + 1; } p[n] = 0; return p; }

struct Node *nnew(int kind) {
  struct Node *nd;
  nd = (struct Node *)amalloc(sizeof(struct Node));   // amalloc zeroes it
  nd->kind = kind;
  nd->line = tkline;
  return nd;
}

// ------------------------------------------------------------------ names
// the cell for nm at the end of the list head; returns that list's head
struct Sym *sym_link(struct Sym *head, char *nm, int off, int isparam) {
  struct Sym *s; struct Sym *t;
  s = (struct Sym *)amalloc(sizeof(struct Sym));
  s->name = nsave(nm);
  s->off = off;
  s->isparam = isparam;
  if (!head) return s;
  t = head;
  while (t->next) t = t->next;
  t->next = s;
  return head;
}

// the newest binding of nm: locals is linked head->newest, so a use of a name
// means the most recently linked cell (a closed one is a valid answer: closing
// frees the name for the let gate, it does not ban resolving it)
struct Sym *sym_find(struct Fn *f, char *nm) {
  struct Sym *s; struct Sym *hit;
  if (!f) return 0;
  hit = 0;
  s = f->locals;
  while (s) { if (s->kind != KMark && !strcmp(s->name, nm)) hit = s; s = s->next; }
  if (hit) return hit;
  s = f->params;
  while (s) { if (s->kind != KMark && !strcmp(s->name, nm)) return s; s = s->next; }
  return 0;
}

// the gate's question: is a binding of nm LIVE here (a closed one does not
// count)? Same walk as sym_find, skipping closed cells too - a parameter is
// never closed (the flag is let-only) but the walk stays uniform
struct Sym *sym_live(struct Fn *f, char *nm) {
  struct Sym *s; struct Sym *hit;
  if (!f) return 0;
  hit = 0;
  s = f->locals;
  while (s) { if (s->kind != KMark && !s->closed && !strcmp(s->name, nm)) hit = s; s = s->next; }
  if (hit) return hit;
  s = f->params;
  while (s) { if (s->kind != KMark && !s->closed && !strcmp(s->name, nm)) hit = s; s = s->next; }
  return hit;
}

// ------------------------------------------------------------------ statics
// File-scope names, read before the first fn: `int n;`, `byte b;`. Their storage is
// four bytes in the .Ldata image (after the two runtime words), so they resolve to
// r9 + off at emit and see nothing of frames or regions: depth 0, the program region.
struct Sym *statlist;
struct Sym *stattail;
int statoff;              // the next static slot's .Ldata offset
int curdepth;             // the region depth being read (0 = the file)

struct Sym *stat_find(char *nm) {
  struct Sym *s;
  s = statlist;
  while (s) { if (!strcmp(s->name, nm)) return s; s = s->next; }
  return 0;
}

// ------------------------------------------------------------------ structs
// declare-before-use: the parser resolves a type word or literal against the defs
// read so far in source order, so structs interleave freely with fns but must
// precede their first use. The fields ride a plain Sym list: their names are
// scoped to the struct, and lookup reads like any other name table.
struct SDef *deflist;
struct SDef *deftail;

struct SDef *def_find(char *nm) {
  struct SDef *d;
  d = deflist;
  while (d) { if (!strcmp(d->name, nm)) return d; d = d->next; }
  return 0;
}

struct Sym *field_find(struct SDef *d, char *nm) {
  struct Sym *s;
  s = d->fields;
  while (s) { if (!strcmp(s->name, nm)) return s; s = s->next; }
  return 0;
}

// words no name may use: the builtins and the prelude words read their own way,
// and so do struct (the def spelling) and clone (Task 4's copy form). const is
// the same kind of word with teeth: the file-scope definition reads the word
// itself, so a name spelled "const" could never be reached by that reading.
int reserved(char *nm) {
  return builtin_nargs(nm) >= 0 || !strcmp(nm, "len") || !strcmp(nm, "push")
      || !strcmp(nm, "clear") || !strcmp(nm, "clone") || !strcmp(nm, "struct")
      || !strcmp(nm, "const");
}

// phase 28 law 2: names the compiler's own emitter writes into the assembly -
// the kL labels (kL plus one or more digits, nothing else: kLab is an ordinary
// name), the two runtime data words kargc and kargv, and the optimizer's kLsys
// helper. A fn that took one of these would bind its calls onto compiler code.
int internal_name(char *nm) {
  char *p;
  if (!strcmp(nm, "kargc") || !strcmp(nm, "kargv") || !strcmp(nm, "kLsys")) return 1;
  if (nm[0] != 'k' || nm[1] != 'L') return 0;
  p = nm + 2;
  while (*p) {
    if (*p < '0' || *p > '9') return 0;
    p = p + 1;
  }
  return p > nm + 2;                        // bare kL (no digits) stays legal
}

// a file-scope type word: "int" (a TId today: TInt is the number literal), byte,
// buf (a static buffer: header and block live in .Ldata, Task 3), or the name of
// a declared struct (a struct static: one .Ldata word per field, and the def must
// precede it exactly like a literal's struct name does: declare-before-use)
int stat_type(void) {
  if (tok == TByte) return 1;
  if (tok == TId && !strcmp(name, "buf")) return 2;
  if (tok == TId && !strcmp(name, "int")) return 1;
  if (tok == TId && def_find(name)) return 3;
  return 0;
}

#define STATIC_BUF 1024       // a static buf's block (a region buf starts at 256)

// (the error helpers are defined below with the expressions they guard)
int perr(char *msg);
int perr_at(int t);
int expect(int t);

int parse_stat(void) {
  struct Sym *s;
  struct SDef *d;
  int ty;
  char m[NAMEMAX + 40];
  ty = stat_type();
  d = 0;
  if (ty == 3) d = def_find(name);                // the struct this static's type spells
  lex();                                          // the type word
  if (tok != TId) { perr_at(TId); return nerr; }
  s = stat_find(name);
  if (s) {
    if (s->kind == KConst) {                      // a const owns its name for the
      sprintf(m, "redefinition of const '%s'", name);   // whole file (design 5.1): a
      perr(m);                                    // static may not re-take it either
      return nerr;
    }
    perr("redefinition of a static");
    return nerr;
  }
  if (reserved(name)) { perr("cannot use a builtin or prelude word as a name"); return nerr; }
  if (d && def_owns(d)) {                       // phase 10 law 5: no image can name
    perr("a struct with Buf fields cannot be static: statics are program images");
    return nerr;                                // a region block
  }
  s = (struct Sym *)amalloc(sizeof(struct Sym));
  s->name = nsave(name);
  s->isstatic = 1;
  s->off = statoff;                               // the parse-order layout; emit
  if (ty == 2) {                                  // repacks it around the statics
    s->kind = KBuf;                               // a marked body named (emit.c's
    s->size = STATIC_BUF;                         // stat_compact), so these off and
    s->span = 12 + STATIC_BUF;                    // span values are only its own
    statoff = statoff + s->span;                  // first, provisional answer
  }
  else if (ty == 3) {                             // a struct static: the .Ldata image
    s->kind = KStruct;                            // already zero-fills every byte it
    s->sdef = d;                                  // spans, so the fields start zero
    s->size = d->size;                            // its bytes; nothing to emit per
    s->span = s->size;                            // field: the image spans them zero
    statoff = statoff + s->span;
  }
  else { s->size = 1; s->span = 4; statoff = statoff + 4; }
  if (!statlist) statlist = s; else stattail->next = s;
  stattail = s;
  lex();
  if (expect(TSemi)) return nerr;
  return 0;
}

int sym_count(struct Sym *s) { int n; n = 0; while (s) { n = n + 1; s = s->next; } return n; }

// the last cell of a list
struct Node *list_tail(struct Node *l) { while (l->b) l = l->b; return l; }

// phase 10: does this struct OWN a Buf - one of its fields is a buf, or a
// nested struct field whose def owns (recursion ends: a field names only an
// already-defined struct). The law's key: owning statics and owning array
// elements refuse, the clone and the emitter's seed answer on it, and a
// struct-array's element def is judged through the same Sym->sdef.
int def_owns(struct SDef *d) {
  struct Sym *f;
  if (!d) return 0;
  f = d->fields;
  while (f) {
    if (f->kind == KBuf) return 1;
    if (f->kind == KStruct && def_owns(f->sdef)) return 1;
    f = f->next;
  }
  return 0;
}

// ------------------------------------------------------------------ errors
int perr(char *msg) { kerr(tkline, msg); return 1; }

int perr_at(int t) {
  char m[160];
  if (tok == TBad && idbad) return perr("identifier too long");
  sprintf(m, "expected %s, got %s", tok_name(t), tok_name(tok));
  return perr(m);
}

int expect(int t) {
  if (tok == t) { lex(); return 0; }
  return perr_at(t);
}

// ------------------------------------------------------------------ consts
// `const NAME = <int expr>;` at file scope: the init folds to an integer here and
// the name joins the static table as a KConst - no .Ldata slot, no move-table row.
// check.c's NVar arm turns every use into that literal before the move rules or
// emit ever see the name.
//
// The fold walks the same ladder parse_bin climbs, but over integers, and below
// the comparisons: ==, && and friends only read true/false at run time. A name
// the fold cannot resolve yet stays fold-pending rather than a parse error: the
// file may define that const further down, and only the check pass - reading the
// whole table - can tell a forward use (its own message, at the use's line) from
// no name at all. So the name rides into the const's own pend slot as a plain
// NVar, the use's line and all, and the rest of the definition is skipped: a
// half-folded value would read as a plain wrong number somewhere else in the file.
struct Node *foldpend;    // the first name this fold could not resolve (0: none)

int fold_un(void);
int fold_mul(void);
int fold_add(void);

int fold_primary(void) {
  struct Sym *k;
  struct Node *pend;
  int v;
  if (tok == TInt) {                            // an over-big literal (law 1) is
    if (numbad) { perr("number does not fit an int"); return 0; }   // refused before
    v = num; lex(); return v;                   // its value can fold into a const
  }
  if (tok == TLParen) {
    lex();
    v = fold_add();
    if (foldpend || nerr) return 0;
    if (expect(TRParen)) return 0;
    return v;
  }
  if (tok == TId) {
    k = stat_find(name);                        // an earlier const: the fold takes
    if (k && k->kind == KConst) { v = k->val; lex(); return v; }   // its value
    pend = nnew(NVar);                          // a forward const or no name at all:
    pend->s = nsave(name);                      // a static too, which has no value to
    lex();                                      // fold - check's walk of the complete
    foldpend = pend;                            // table is the one that speaks
    return 0;
  }
  perr_at(TId);
  return 0;
}

// The language's constant folds wrap like the ARM runtime. Hosted signed C
// overflow is undefined, so do the host arithmetic in 32-bit unsigned and
// convert back without a hosted signed overflow. The board build keeps the
// machine's wrapping operations; the committed cc does not need unsigned here.
#ifndef __T2CC__
int fold_uval(unsigned int x) {
  if (x > 2147483647U) return -1 - (int)(4294967295U - x);
  return (int)x;
}
int fold_add_wrap(int a, int b) {
  return fold_uval((unsigned int)a + (unsigned int)b);
}
int fold_sub_wrap(int a, int b) {
  return fold_uval((unsigned int)a - (unsigned int)b);
}
int fold_mul_wrap(int a, int b) {
  return fold_uval((unsigned int)a * (unsigned int)b);
}
int fold_neg_wrap(int a) {
  return fold_uval(0U - (unsigned int)a);
}
#else
int fold_add_wrap(int a, int b) { return a + b; }
int fold_sub_wrap(int a, int b) { return a - b; }
int fold_mul_wrap(int a, int b) { return a * b; }
int fold_neg_wrap(int a) { return 0 - a; }
#endif

int fold_un(void) {
  int v;
  if (tok == TMinus) {
    lex();
    v = fold_un();
    if (foldpend || nerr) return 0;
    return fold_neg_wrap(v);
  }
  return fold_primary();
}

// the zero test reads the operand and says so where the division is: the value
// is already gone by the time the operator could ask the run time for it
int fold_mul(void) {
  int left, right, t;
  left = fold_un();
  while (tok == TMul || tok == TDiv || tok == TPercent) {
    if (foldpend || nerr) return left;          // the value means nothing any more
    t = tok;
    lex();
    right = fold_un();
    if (foldpend || nerr) return left;
    if (t == TMul) left = fold_mul_wrap(left, right);
    else {
      if (!right) { perr("cannot divide by zero in a const"); return left; }
      if (right == -1) {              // law 6 (phase 28): the machine WRAPS on
        if (t == TDiv) left = fold_neg_wrap(left); // INT_MIN by -1 (ARM SDIV answers
        else left = 0;                  // INT_MIN, SMOD answers 0) where a
      }                             // host / or % would trap with SIGFPE.
      else if (t == TDiv) left = left / right;   // So the fold wraps too: the
      else left = left % right;       // answer the program gets at run time,
    }                             // no message and no refuse.
  }
  return left;
}

int fold_add(void) {
  int left, right, t;
  left = fold_mul();
  while (tok == TPlus || tok == TMinus) {
    if (foldpend || nerr) return left;
    t = tok;
    lex();
    right = fold_mul();
    if (foldpend || nerr) return left;
    if (t == TPlus) left = fold_add_wrap(left, right);
    else left = fold_sub_wrap(left, right);
  }
  return left;
}

// the definition itself: tok is the word "const" (a TId: the keyword reads the way
// struct and clone do, and reserved() keeps it out of every name position).
int parse_const(void) {
  struct Sym *s;
  char *nm;
  int ln;
  char m[NAMEMAX + 40];
  ln = tkline;                                // the definition's line: a use above
  lex();                                      // the word "const"
  if (tok != TId) { perr_at(TId); return 1; }
  nm = nsave(name);
  if (stat_find(nm)) { sprintf(m, "redefinition of const '%s'", nm); return perr(m); }
  if (fn_find(nm)) {                       // a fn owns its name whole-file too (the
    sprintf(m, "redefinition of const '%s'", nm);   // fn side answers the mirror with
    return perr(m);                                   // "redefinition of a function",
  }                                                   // and prevfns carries the prelude's
  if (reserved(nm)) { perr("cannot use a builtin or prelude word as a name"); return 1; }
  lex();
  if (expect(TAssign)) return 1;
  foldpend = 0;
  s = (struct Sym *)amalloc(sizeof(struct Sym));   // amalloc zeroes it: no off, no slot
  s->name = nm;
  s->kind = KConst;
  s->isconst = 1;                           // kind 11 doubles as KArrStruct: the
                                            // KConst readers trust this stamp, not it
  s->line = ln;                               // a use reading above this is a forward one
  s->val = fold_add();
  if (nerr) return 1;                         // a hard fold error perr'd itself
  if (foldpend) {
    s->pend = foldpend;                       // the val is a partial fold now: it is
    while (tok != TSemi && tok != TEOF) lex();      // only ever read by the compile the
  }                                           // pending name has already failed
  if (expect(TSemi)) return 1;
  if (!statlist) statlist = s; else stattail->next = s;
  stattail = s;
  return 0;
}

// ------------------------------------------------------------------ struct defs
// struct Name { int x; byte y; Inner i; } - fields are scalars or the names of
// ALREADY-DEFINED structs (definition order, like a static's type word), separated
// by ',' or ';' with no trailing separator required. The name reads like any other
// name: reserved words and redefinition are errors. Each field Sym rides the byte
// offset it starts at, so emit needs nothing but the Sym to address a field.
int parse_def(void) {
  struct SDef *d; struct SDef *d2; struct Sym *f;
  char *nm; char m[NAMEMAX + 128]; int off; int isbuf;
  lex();                                        // the word "struct"
  if (tok != TId) { perr_at(TId); return 1; }
  nm = nsave(name);
  if (def_find(nm)) { sprintf(m, "redefinition of struct '%s'", nm); return perr(m); }
  if (reserved(nm)) { perr("cannot use a builtin or prelude word as a struct name"); return 1; }
  if (!strcmp(nm, "int") || !strcmp(nm, "byte") || !strcmp(nm, "in")) {
    perr("cannot use a type word as a struct name");   // the field parser reads
    return 1;                                          // these as the type word:
  }                                                    // a struct of one name
                                                       // would poison it
  lex();
  if (expect(TLBrace)) return 1;
  d = (struct SDef *)amalloc(sizeof(struct SDef));   // amalloc zeroes it
  d->name = nm;
  off = 0;
  while (tok != TRBrace && tok != TEOF) {
    d2 = 0;                                     // the field's struct, if it names one
    isbuf = 0;                                  // phase 10 law 1: buf lifts out of
    if (tok == TId && !strcmp(name, "buf")) isbuf = 1;   // the refusal - the field's
    else if (tok == TId && strcmp(name, "int")) d2 = def_find(name);   // word is the
    if (!d2 && !isbuf && tok != TByte && !(tok == TId && !strcmp(name, "int"))) {
      perr("a struct field holds values: int, byte or an already-defined struct");
      return 1;                                 // ONE message for every non-value:
    }                                           // a later-defined name is no type
                                                // yet (and arrays never move, so an
                                                // array field stays out too)
    lex();                                        // the type word
    if (tok != TId) { perr_at(TId); return 1; }
    if (field_find(d, name)) { sprintf(m, "redefinition of field '%s'", name); return perr(m); }
    if (reserved(name)) { perr("cannot use a builtin or prelude word as a field name"); return 1; }
    d->fields = sym_link(d->fields, name, off, 0);      // off: the field's BYTE offset
    f = d->fields;
    while (f->next) f = f->next;                        // the cell sym_link appended
    if (isbuf) { f->kind = KBuf; f->size = 4; off = off + 4; }  // the header-address
    else if (d2) { f->kind = KStruct; f->sdef = d2; f->size = d2->size; off = off + d2->size; }
    else { f->size = 4; off = off + 4; }                // a scalar: one word, as ever
    d->nfields = d->nfields + 1;
    lex();
    if (tok == TComma || tok == TSemi) lex();     // separators: a trailing one is noise
  }
  d->size = off;                                  // one value's bytes, summed at the
  if (expect(TRBrace)) return 1;                  // closing brace: for an old flat
                                                  // struct exactly 4 * nfields
  if (!d->nfields) { sprintf(m, "struct '%s' needs at least one field", nm); return perr(m); }
  if (tok == TSemi) lex();                        // "struct P { int x; };" reads too
  if (!deflist) deflist = d; else deftail->next = d;
  deftail = d;
  return 0;
}

// ------------------------------------------------------------------ expressions
struct Node *parse_expr(void);
struct Node *parse_args(void);
struct Node *parse_un(void);
struct Node *parse_bin(int minprec);

// the postfix chain: p.x, r.inner.x, a[i], a[i].x, &a[i].t - field dots and
// array brackets, read in any order until neither follows. parse_primary's
// names and the TRef arm's &place share this one loop, so a borrow, a read and
// a store's target all sit over exactly the same NVar-rooted chain (the check
// pass resolves it as a place: root plus byte offsets). The node kinds and the
// order they are consumed in are the ones parse_primary's dots and parse_un's
// [ built before phase 7: p.x is the same NDot, a[i] the same NIndex over the
// same NVar - the goldens are the proof.
struct Node *parse_post(struct Node *nd) {
  struct Node *dt; struct Node *a; struct Node *ix;
  while (tok == TDot || tok == TLBrack) {
    if (tok == TDot) {                      // postfix field access: the loop
      lex();                                // chains, and the check pass is
      if (tok != TId) { perr_at(TId); return 0; }   // the field rules' home
      dt = nnew(NDot);
      dt->a = nd;
      dt->s = nsave(name);
      lex();
      nd = dt;
    } else {                                // postfix [ ]: byte and int arrays and
      lex();                                // literal bytes keep the base's exact
      a = parse_expr();                     // read - a bare chain ends here, so a
      if (!a) return 0;                     // following 'in' is still the let's. A
      if (expect(TRBrack)) return 0;        // struct array (and any chain already
      ix = nnew(NIndex);                    // over an element) carries on: its
      ix->a = nd;                           // element is a place the dots above
      ix->b = a;                            // resolve
      if (nd->kind == NDot || nd->kind == NIndex
          || (nd->kind == NVar && nd->sym && nd->sym->kind == KArrStruct
              && !nd->sym->isconst)) {      // KArrStruct and KConst share 11: the
        nd = ix;                            // isconst tag (kiln.h) is the KConst
      } else {                              // test, and a const is a static, never
        return ix;                          // a region binding
      }
    }
  }
  return nd;
}

struct Node *parse_primary(void) {
  struct Node *nd; struct Node *dt; char *nm; int v; struct Node *nl; char m[300];
  struct SDef *d; struct Sym *k;
  if (tok == TInt) {                            // law 1 (phase 28): the lexer flagged
    if (numbad) { perr("number does not fit an int"); return 0; }   // a literal it
    nd = nnew(NInt); nd->val = num; lex(); return nd;               // cannot hold -
  }                                             // refuse before anything reads num
  if (tok == TStr) {                            // law 4: an over-long literal, same
    if (strbad) { perr("string literal too long"); return 0; }      // deal
    nd = nnew(NStr); nd->s = ssave(str, slen); nd->val = slen; lex(); return nd;
  }
  if (tok == TRef) {                            // &name or &mut name: the check pass
    lex();                                      // allows it only as a call argument,
    nd = nnew(NBorrow);                         // and Task 4's rules give &mut teeth
    if (tok == TId && !strcmp(name, "mut")) { nd->val = 1; lex(); }
    if (tok != TId) { perr_at(TId); return 0; }
    nd->s = nsave(name);
    nd->sym = sym_find(curfn, nd->s);
    if (!nd->sym) nd->sym = stat_find(nd->s);
    lex();
    if (tok == TDot || tok == TLBrack) {      // &place (&o.i, &a[i], Task 2-3): the
      dt = nnew(NVar);                        // same postfix chain a read parses,
      dt->s = nd->s;                          // under the borrow - the root name
      dt->sym = nd->sym;                      // stays in s/sym, so the region,
      dt = parse_post(dt);                    // move and immutability rules read
      if (!dt) return 0;                      // the root as they always have
      nd->a = dt;
    }
    return nd;
  }
  if (tok == TLBrack) {                         // [byte; n] / [int; n] / [P; n]: an
    lex();                                      // array lives in a region, and only
    v = 0;                                      // a let with 'in' gives it one (check
    d = 0;                                      // .c sees to that, and to the count)
    nm = 0;
    if (tok == TByte) v = 1;
    else if (tok == TId && !strcmp(name, "int")) v = 4;
    else if (tok == TId) {                      // an ALREADY-DEFINED struct is the
      d = def_find(name);                       // element type: declare-before-use,
      if (d && def_owns(d)) {                   // exactly like a field's type. Phase
        perr("a struct that owns Bufs does not live in an array yet: nothing fills"
             " its elements");                  // 10 law 5: an owning ELEMENT refuses
        return 0;                               // at this element-def site (no whole-
      }                                         // element store carries a call arm,
      if (d) { nm = nsave(name); v = d->size; } // no field store a Buf arm). val
    }                                           // is the element's BYTE size (the
    if (!v) {                                   // pool fit, the region bump and the
      perr("an array wants byte, int or an already-defined struct");   // index scale
      return 0;                                 // all read it there), and the type
    }                                           // name rides s2 (s is the region
    lex();                                      // name: parse_let stamps it below)
    if (expect(TSemi)) return 0;
    k = 0;                                      // the count is a literal - or, the
    if (tok == TId) k = stat_find(name);        // consts being folded by now, an
    nd = nnew(NArrNew);                         // earlier const (check and emit read
    nd->val = v;                                // the count as a plain number either
    nd->s2 = nm;                                // way, from the literal or the fold)
    if (tok == TInt) {                          // the count, law 1: an over-big
      if (numbad) { perr("number does not fit an int"); return 0; }   // literal never
      nd->off = num; lex();                     // reaches the pool check as a count
    }
    else if (k && k->kind == KConst) { nd->off = k->val; lex(); }
    else { perr_at(TInt); return 0; }
    if (expect(TRBrack)) return 0;
    return nd;
  }
  if (tok == TLParen) {
    lex();
    nd = parse_expr();
    if (!nd) return 0;
    if (expect(TRParen)) return 0;
    return nd;
  }
  if (tok == TId) {
    nm = nsave(name);
    lex();
    if (!strcmp(nm, "len")) {                   // len is a prelude word: on a literal
      if (tok != TStr && tok != TId) {          // it folds at parse, on a name it
        perr("len wants a string, a buf or a buf field");   // becomes an NLen the
        return 0;                               // check pass kinds. The argument
      }                                         // the word BARE: what follows is a
                                                // literal or a name, and a paren
                                                // (`len ("x")`) is neither - the
                                                // honest wording names what may
                                                // stand, not a literal only
      nd = parse_primary();                     // a literal's length folds here, so
      if (!nd) return 0;                        // a length-only literal never reaches
      if (nd->kind == NStr) {                   // the data image
        v = nd->val;
        nd = nnew(NInt);
        nd->val = v;
        return nd;
      }
      if (nd->kind != NVar && nd->kind != NDot) {  // phase 10: len takes a NAME or
        perr("len wants a string, a buf or an array");   // a PLACE (len p.b): the
        return 0;                               // chain rides NLen's a exactly
      }                                         // as the &place arm rides NBorrow's
      nl = nnew(NLen);                          // a, and the check pass judges
      nl->a = nd;                               // what the path ends in: only a
      return nl;                                // KBuf field answers len there
    }
    if (!strcmp(nm, "clone")) {                   // clone is a prelude word: an
      nd = parse_primary();                       // owned compound name, copied
      if (!nd) return 0;                          // into the named region (the
      if (nd->kind != NVar && nd->kind != NDot) { // check pass judges what it
        perr("clone wants a buf, struct or array name");   // names). Task 3: the
        return 0;                               // parse gate speaks the check's
      }                                         // law - one wording for the
      nl = nnew(NClone);                          // whole clone family, and an
      nl->a = nd;                                 // index (clone a[0]) is not a
      if (expect(TIn)) return 0;                  // name. Phase 10 lets a FIELD
      if (tok != TId) { perr_at(TId); return 0; } // path reach the checker: the
      nl->s = nsave(name);                        // split law gives clone p.b its
      lex();                                      // own family's wording.
      return nl;
    }
    if (tok == TLBrace) {                     // Name { ... }: a struct literal (a name
      d = def_find(nm);                       // followed by '{' reads no other way: a
      if (!d) {                               // block is a statement, never an
        sprintf(m, "no such struct %s", nm);  // expression, and 'if'/'while' take
        perr(m);                              // their braces themselves
        return 0;
      }
      lex();
      nd = nnew(NStructNew);
      nd->s = nm;
      nd->a = parse_args();                   // the positional field expressions
      if (!nd->a && tok != TRBrace) return 0;
      if (expect(TRBrace)) return 0;
      if (tok == TIn) {                       // the 'in' is optional here: a let must
        lex();                                // name one (check.c), and an argument
        if (tok != TId) { perr_at(TId); return 0; }
        nd->s2 = nsave(name);                 // lands in the caller's region without
        lex();                                // one
      }
      return nd;
    }
    if (tok == TLParen) {                     // a call: a builtin or a fn of this file
      lex();
      nd = nnew(NCall);
      nd->s = nm;
      nd->a = parse_args();
      if (!nd->a && tok != TRParen) return 0;  // an argument did not parse
      if (expect(TRParen)) return 0;
      return nd;
    }
    nd = nnew(NVar);                          // a local or parameter name
    nd->s = nm;
    nd->sym = sym_find(curfn, nm);            // check.c reports what is not there
    if (!nd->sym) nd->sym = stat_find(nm);    // a static reads like any other name
    return parse_post(nd);                    // the postfix chain, shared
                                              // with &place above
  }
  perr_at(TId);
  return 0;
}

// the operator ladder (C's): = (right, lowest) | || | && | | ^ | == != | < > <= >=
// | << >> | + - | * / % | unary - ! ~ | primary. parse_bin climbs by precedence,
// left-associative (it parses the right side at minprec+1, so the same operator on
// the right falls back out). 5 is the bitwise-& slot, held for the TRef split.
int bin_prec(int t) {
  if (t == TOr) return 1;
  if (t == TAnd) return 2;
  if (t == TBitOr) return 3;
  if (t == TBitXor) return 4;
  if (t == TRef) return 5;
  if (t == TEq || t == TNe) return 6;
  if (t == TLt || t == TGt || t == TLe || t == TGe) return 7;
  if (t == TShl || t == TShr) return 8;
  if (t == TPlus || t == TMinus) return 9;
  if (t == TMul || t == TDiv || t == TPercent) return 10;
  return 0;
}

struct Node *parse_un(void) {
  struct Node *nd; int t; struct Node *a; struct Node *ix;
  if (tok == TMinus || tok == TNot || tok == TBitNot) {
    t = tok;
    nd = nnew(NUn);
    nd->val = t;
    lex();
    a = parse_un();
    if (!a) return 0;
    nd->a = a;
    return nd;
  }
  nd = parse_primary();
  while (nd && tok == TLBrack) {                // postfix [ ] on whatever read back
    lex();
    a = parse_expr();
    if (!a) return nd;
    if (expect(TRBrack)) return nd;
    ix = nnew(NIndex);
    ix->a = nd;
    ix->b = a;
    nd = ix;
  }
  return nd;
}

struct Node *parse_bin(int minprec) {
  struct Node *left; struct Node *right; struct Node *nd; int p, t;
  left = parse_un();
  while (left) {
    p = bin_prec(tok);
    if (!p || p < minprec) return left;
    t = tok;
    lex();
    right = parse_bin(p + 1);
    if (!right) return left;
    nd = nnew(NBin);
    nd->val = t;
    nd->a = left;
    nd->b = right;
    left = nd;
  }
  return left;
}

// an expression: the ladder, and assignment (right-associative, an expression that
// keeps the value) in front of it. The target is a name: a later phase decides what
// else may take a store.
struct Node *parse_expr(void) {
  struct Node *e; struct Node *v; struct Node *nd; struct Sym *s;
  e = parse_bin(1);
  if (!e) return 0;
  if (tok != TAssign) return e;
  if (e->kind != NVar && e->kind != NIndex && e->kind != NDot) { perr("cannot assign to this"); return 0; }
  lex();
  v = parse_expr();
  if (!v) return 0;
  nd = nnew(NAssign);
  nd->s = e->s;                               // the check pass names it in the error
  nd->sym = e->sym;                           // 0 for an array or field store: the
  if (e->kind == NIndex || e->kind == NDot) nd->b = e;   // target is the target node,
  nd->a = v;                                  // base and index (or field) and all
  return nd;
}

// the argument list of a call: a chain of list cells in a, or 0 for no argument
struct Node *parse_args(void) {
  struct Node *head; struct Node *tail; struct Node *cell; struct Node *e;
  head = 0; tail = 0;
  if (tok == TRParen) return 0;
  while (1) {
    e = parse_expr();
    if (!e) return 0;
    cell = nnew(NBlock);
    cell->a = e;
    if (!head) head = cell; else tail->b = cell;
    tail = cell;
    if (tok != TComma) break;
    lex();
  }
  return head;
}

// ------------------------------------------------------------------ statements
struct Node *parse_block(int close);

// one statement, or 0 for nothing (an empty statement, a block with nothing in it, or
// a statement that failed to parse: then nerr says so)
struct Node *parse_stmt(void) {
  struct Node *nd; struct Node *v; struct Node *dt; struct Sym *s; char m[NAMEMAX + 40], *nm; int off;
  int ln;
  ln = tkline;        // the statement's own line (law 7): the let/break/continue
                      // nodes are built after their last lex() has read ahead, so
                      // nnew's stamp is the NEXT token's line - these three save
                      // it here and stamp it back (diagnostics only, emit never
                      // reads a line)
  if (tok == TSemi) { lex(); return 0; }
  if (tok == TLBrace) return parse_block(1);          // a block: its cells splice in
  if (tok == TReturn) {
    lex();
    nd = nnew(NRet);
    if (tok != TSemi) {
      nd->a = parse_expr();
      if (!nd->a) return 0;
    }
    if (expect(TSemi)) return 0;
    return nd;
  }
  if (tok == TLet) {
    lex();
    if (tok != TId) { perr_at(TId); return 0; }
    nm = nsave(name);
    if (sym_live(curfn, nm)) {                  // one LIVE binding per name: a let
      perr("redefinition of a name in this function");   // cannot shadow a parameter or
      return 0;                                 // a let whose block is still open
    }
    s = stat_find(nm);
    if (s && s->kind == KConst) {               // and a const's name belongs to the
      sprintf(m, "redefinition of const '%s'", nm);     // whole file (design 5.1):
      perr(m);                                  // a local shadows nothing, it is the
      return 0;                                 // const's wording from parse_const
    }
    if (reserved(nm)) {                       // calls and the prelude words
      perr("cannot use a builtin or prelude word as a name");   // read their own way
      return 0;
    }
    lex();
    if (expect(TAssign)) return 0;
    if (tok == TId && !strcmp(name, "buf")) {
      lex();                                      // data) and its first block come
      nd = nnew(NBufNew);                         // from the region, cap 256
      if (!expect(TIn)) {
        if (tok != TId) { perr_at(TId); return 0; }
        nd->s = nsave(name);
        lex();
      }
      v = nd;
    } else {
      v = parse_expr();
      if (!v) return 0;
      if (v->kind == NArrNew && tok == TIn) {     // an array's region: checked against
        lex();                                    // the innermost open one in check.c
        if (tok != TId) { perr_at(TId); return 0; }
        v->s = nsave(name);
        lex();
      }
      if (v->kind == NStr && tok == TIn) {        // a literal's region: s holds the
        lex();                                    // bytes, so the name rides s2 (the
        if (tok != TId) { perr_at(TId); return 0; }   // struct literal's field); check
        v->s2 = nsave(name);                      // binds the name to a fresh Buf
        lex();                                    // copy of the literal
      }
      if (v->kind == NCall && tok == TIn) {       // let p = mk() in r; : the binding
        lex();                                    // law's in-form (phase 8 Task 2) —
        if (tok != TId) { perr_at(TId); return 0; }   // a struct call's destination
        v->s2 = nsave(name);                      // names its region (s keeps the
        lex();                                    // callee's name), the array's
      }                                           // law and the innermost rule
                                                  // judge it in check.c
    }
    if (expect(TSemi)) return 0;
    off = sym_count(curfn->locals);
    curfn->locals = sym_link(curfn->locals, nm, off, 0);
    s = curfn->locals;
    while (s->next) s = s->next;                     // sym_link appends: the new cell
    s->depth = curdepth;                              // its region: task 4's escape
    if (v->kind == NArrNew) {                           // the element count rides the
      if (v->s2) {                                      // symbol: bounds checks and
        s->kind = KArrStruct;                           // emission both read it there
        s->sdef = def_find(v->s2);                      // (Semantics 5: the element is
      }                                                 // a struct - sdef says which,
      else s->kind = v->val == 1 ? KArrByte : KArrInt;  // and the kind's number doubles
      s->size = v->off;                                 // as KConst: a static and never
    }                                                   // a region binding (kiln.h)
    if (v->kind == NBufNew) s->kind = KBuf;
    if (v->kind == NClone && v->a && v->a->kind == NVar   // a clone of a struct
        && v->a->sym && v->a->sym->kind == KArrStruct     // array stamps its fresh
        && !v->a->sym->isconst) {               // name at parse time too (check.c
      s->kind = KArrStruct;                   // repeats it from the same source):
      s->sdef = v->a->sym->sdef;              // len b and b[i] above resolve the
      s->size = v->a->sym->size;              // element only while the kind says
    }                                         // struct
    nd = nnew(NLet);
    nd->line = ln;                            // law 7: the let names its own line
    nd->sym = s;
    nd->a = v;
    return nd;
  }
  if (tok == TIf) {
    lex();
    nd = nnew(NIf);
    if (expect(TLParen)) return 0;
    nd->a = parse_expr();
    if (!nd->a) return 0;
    if (expect(TRParen)) return 0;
    nd->b = parse_block(1);                           // a dangling else binds to the
    if (tok == TElse) { lex(); nd->c = parse_block(1); }  // nearest if, as written
    return nd;
  }
  if (tok == TWhile) {
    lex();
    nd = nnew(NWhile);
    if (expect(TLParen)) return 0;
    nd->a = parse_expr();
    if (!nd->a) return 0;
    if (expect(TRParen)) return 0;
    nd->b = parse_block(1);
    return nd;
  }
  if (tok == TBreak) {                        // law 7: the break names its own line
    lex();
    if (expect(TSemi)) return 0;
    nd = nnew(NBreak);
    nd->line = ln;
    return nd;
  }
  if (tok == TContinue) {                     // law 7: same for the continue
    lex();
    if (expect(TSemi)) return 0;
    nd = nnew(NCont);
    nd->line = ln;
    return nd;
  }
  if (tok == TId && !strcmp(name, "push")) {      // push b, v: the prelude statements
    lex();                                        // read their name like len did.
    nd = nnew(NPush);                             // Phase 10: the operand widens
    if (tok != TId) {                             // to a place (push p.b, c) - the
      perr("push wants a buf name or a buf field");   // same postfix chain &place
      return 0;                                   // and the read parse use, with
    }                                             // the ROOT kept in s/sym so the
    nd->s = nsave(name);                          // region, move and immutability
    nd->sym = sym_find(curfn, nd->s);             // rules read the root as they
    if (!nd->sym) nd->sym = stat_find(nd->s);     // always have. (The bracket case
    lex();                                        // parses an indexed base; the
    if (tok == TDot || tok == TLBrack) {          // checker keeps it out of the
      dt = nnew(NVar);                            // Buf arms.)
      dt->s = nd->s;
      dt->sym = nd->sym;
      dt = parse_post(dt);
      if (!dt) return 0;
      nd->a = dt;
    }
    if (expect(TComma)) return 0;
    nd->b = parse_expr();
    if (!nd->b) return 0;
    if (expect(TSemi)) return 0;
    return nd;
  }
  if (tok == TId && !strcmp(name, "clear")) {     // clear b (phase 10: or clear
    lex();                                        // p.b - the place operand rides
    nd = nnew(NClear);                            // a like push's)
    if (tok != TId) {
      perr("clear wants a buf name or a buf field");
      return 0;
    }
    nd->s = nsave(name);
    nd->sym = sym_find(curfn, nd->s);
    if (!nd->sym) nd->sym = stat_find(nd->s);
    lex();
    if (tok == TDot || tok == TLBrack) {
      dt = nnew(NVar);
      dt->s = nd->s;
      dt->sym = nd->sym;
      dt = parse_post(dt);
      if (!dt) return 0;
      nd->a = dt;
    }
    if (expect(TSemi)) return 0;
    return nd;
  }
  if (tok == TRegion) {                       // region name { }: the name links a
    lex();                                    // KMark cell (its frame slot) so the
    if (tok != TId) { perr_at(TId); return 0; }
    nd = nnew(NRegion);
    nd->s = nsave(name);
    lex();
    curfn->locals = sym_link(curfn->locals, nd->s, sym_count(curfn->locals), 0);
    s = curfn->locals;
    while (s->next) s = s->next;
    s->kind = KMark;
    s->depth = curdepth + 1;
    nd->sym = s;                              // emission restores via this exact cell
    curdepth = curdepth + 1;
    nd->a = parse_block(1);                   // its name lives apart from values:
    curdepth = curdepth - 1;                  // sym_find skips marks
    return nd;
  }
  if (tok == TElse) { perr("unexpected 'else'"); return 0; }
  nd = parse_expr();                                  // an expression statement
  if (!nd) return 0;
  if (expect(TSemi)) return 0;
  return nd;
}

// '{' statements '}': the statements as a chain of list cells (0: no statement).
// close TRUE (every statement caller) closes the block: the value cells its lets
// linked become closed, freeing those names for the next let. The function body
// passes FALSE - its cells close with the function.
struct Node *parse_block(int close) {
  struct Node *head; struct Node *tail; struct Node *cell; struct Node *st; char *was;
  struct Sym *s; struct Sym *snap;
  snap = 0;                                   // the locals tail on entry: everything
  if (close) {                                // linked past it was bound in here.
    s = curfn->locals;                        // Only the closer reads it (below),
    while (s) { snap = s; s = s->next; }      // so a function body (close FALSE,
  }                                           // whose cells close with the fn) does
                                              // not walk its whole locals list for
  if (expect(TLBrace)) return 0;              // nothing: Task 3 retired the walk
  head = 0; tail = 0;
  while (tok != TRBrace && tok != TEOF) {
    was = srcp;                             // progress is the cursor moving, not the
    st = parse_stmt();                      // token changing: two statements in a row
                                            // can start with the same kind of token
    if (nerr) return head;
    if (st) {
      if (st->kind == NBlock) {                 // a nested block: splice its cells in
        if (!head) head = st; else tail->b = st;
        tail = list_tail(st);
      }
      else {
        cell = nnew(NBlock);
        cell->a = st;
        if (!head) head = cell; else tail->b = cell;
        tail = cell;
      }
    }
    if (srcp == was && tok != TEOF) lex();      // no ground covered: skip, do not spin
  }
  if (nerr) return head;
  expect(TRBrace);
  if (close) {                                // the block's lets are over: stamp its
    s = snap ? snap->next : curfn->locals;    // value cells closed (a nested block
    while (s) { if (s->kind != KMark) s->closed = 1; s = s->next; }   // stamped its own
  }                                           // already, restamping is harmless; the
  return head;                                // region's KMark cell is skipped either way
}

// ------------------------------------------------------------------ top level
// the fn header's [ -> type ]: phase 8's law 1, phase 9's law 1 widens it. The
// type is int, byte, a declared struct, & + a declared struct (the borrow
// return), or buf (the returned Buf - the lowercase type word is the canonical
// spelling); bool and array spellings refuse with their honest reasons, and
// every unknown name - '&' shown as written - names the fn and the type. The
// struct must already be defined: the source-order law makes forward use a
// refuse here, not a second pass. Omitting the arrow leaves RETUnit, today's
// default.
int parse_ret(struct Fn *f) {
  int m; int kind; struct SDef *d;
  char nm[NAMEMAX]; char cm[2 * NAMEMAX + 80];   // law 5 (phase 28): the message
                                                 // below spells TWO full names -
                                                 // the fn's and the type's
  f->ret = RETUnit; f->retstruct = 0; f->retmut = 0;
  if (tok != TMinus) return 0;              // no arrow: the unit default
  lex();                                    // the '-' of the arrow (no token
  if (tok != TGt) { perr_at(TGt); return 1; }   // of its own: TMinus TGt)
  lex();
  m = 0;
  if (tok == TRef) { m = 1; lex(); }        // -> &T: a borrow return
  if (m && tok == TId && !strcmp(name, "mut")) {
    f->retmut = 1;                          // -> &mut T: the WRITABLE flavour
    lex();                                  // (phase 15: same kind, real rights;
                                            // the mut word reads as at :470/:1050)
  }
  if (tok == TLBrack) { perr("no array return - pass a Buf or a struct"); return 1; }
  if (tok == TByte) {                       // byte is a keyword token of its own
    if (m) { perr("a borrow return wants a struct: -> &Point"); return 1; }
    lex();
    if (tok == TLBrack) { perr("no array return - pass a Buf or a struct"); return 1; }
    f->ret = RETByte;
    return 0;
  }
  if (tok != TId) {
    if (m) perr("a borrow return wants a struct: -> &Point");   // a bare &
    else perr("a return type wants int, byte, a struct or &struct");
    return 1;
  }
  strcpy(nm, name);                         // lex overwrites name: keep the word
  if (!strcmp(nm, "bool")) { perr("no bool return - return int 0/1"); return 1; }
  if (!strcmp(nm, "buf")) {                   // phase 9 law 1: the lowercase type
    if (m) {                                  // word names the RETBuf kind. The
      lex();                                  // phase 11 borrow flavour - -> &buf -
      if (tok == TLBrack) { perr("no array return - pass a Buf or a struct"); return 1; }
      f->ret = RETBorrow;                     // borrows a Buf's header ADDRESS:
      f->retstruct = 0;                       // the zero retstruct IS the marker
      return 0;                               // (kiln.h: the only NULL site)
    }
    lex();                                    // no retsdef: a Buf is the kind,
    if (tok == TLBrack) { perr("no array return - pass a Buf or a struct"); return 1; }
    f->ret = RETBuf;                          // not a struct that needs naming
    return 0;
  }
  kind = 0; d = 0;
  if (!strcmp(nm, "int")) kind = RETInt;    // int reads as a word (kiln.h: TInt
  else d = def_find(nm);                    // is the number literal), a struct
  lex();                                    // by its declared name
  if (tok == TLBrack) { perr("no array return - pass a Buf or a struct"); return 1; }
  if (m) {
    if (kind == RETInt) { perr("a borrow return wants a struct: -> &Point"); return 1; }
    if (!d) { sprintf(cm, "%s: unknown return type &%s", f->name, nm); perr(cm); return 1; }
    f->ret = RETBorrow; f->retstruct = d;
    return 0;
  }
  if (kind == RETInt) { f->ret = RETInt; return 0; }
  if (d) { f->ret = RETStruct; f->retstruct = d; return 0; }
  sprintf(cm, "%s: unknown return type %s", f->name, nm);
  return perr(cm);
}

// fn NAME ( params ) [ -> type ] { statements }, one after another, in source order.
// The parameter list already takes "int n" as well as "n": the first name is then the
// type's, and Task 4 is where the types get checked. The return type is checked by
// parse_ret above: what it records (f->ret, f->retstruct) is the law check.c's NRet
// arm enforces, so the decoration of phases 3-7 is gone.
int parse_program(void) {
  struct Fn *f; struct Fn *tail; char *tn; char *pn; int np; int m; struct Sym *s;
  struct SDef *d; char cm[NAMEMAX + 40]; char *tmp; int isext;
  prevfns = fnlist;       // earlier sources stay callable
  fnlist = 0; tail = 0; curfn = 0;
  if (!statoff) statoff = 8;  // the runtime words live at .Ldata +0..+7 (kiln.h
                              // DCUR/DGROW): claim the area before the FIRST pass
                              // only - the prelude pass and this one share it
  while (tok != TEOF) {
    if (nerr) return nerr;
    if (tok == TId && !strcmp(name, "const")) {   // a const definition claims the word
      if (parse_const()) return nerr;             // before any type word or struct name
      continue;                                   // can read it (it is a hard keyword)
    }
    if (stat_type()) { if (parse_stat()) return nerr; continue; }   // statics, then fns
    if (tok == TId && !strcmp(name, "struct")) { if (parse_def()) return nerr; continue; }
    if (tok == TId && name[0] >= 'A' && name[0] <= 'Z') {  // a capitalised word here
      sprintf(cm, "no such struct '%s'", name);            // began the struct-static
      perr(cm);                                   // reading: stat_type already took
      return nerr;                                // the declared ones, so what is
    }                                             // missing is the def: name it
    isext = 0;
    if (tok == TId && !strcmp(name, "extern")) {  // extern fn <sig>;: a callable
      isext = 1;                            // declared here and defined in a
      lex();                                // library object (phase 20): the fn
    }                                       // path reads today's signature and
    if (tok != TFn) { perr_at(TFn); return nerr; }   // closes it with a ;
    lex();
    if (tok != TId) { perr_at(TId); return nerr; }
    // phase 28 laws 2 + 3: a source-level fn name (definition or extern) must
    // not collide with a compiler label, and must not be a builtin or prelude
    // word (a defined fn exit today is dead: the call path answers builtins
    // first). Library-header names are not re-gated here: their own compiles
    // refused them at this same gate. The extern-builtin case steps past
    // reserved() so check.c's sharper "redefinition of a builtin NAME" still
    // speaks for it (extern_builtin.kiln pins that message).
    if (internal_name(name)) { perr("fn name collides with a compiler label"); return nerr; }
    if (reserved(name) && !(isext && builtin_nargs(name) >= 0)) {
      perr("cannot use a builtin or prelude word as a name"); return nerr;
    }
    if (fn_find(name) || stat_find(name)) { perr("redefinition of a function"); return nerr; }   // ld
    f = (struct Fn *)amalloc(sizeof(struct Fn));                                          // would say
    f->name = nsave(name);                                                   // it too late
    f->line = tkline;                            // the fn word's line: a whole-fn
    lex();                                       // law reports at it (NRet arm)
    if (expect(TLParen)) return nerr;
    np = 0;
    while (tok != TRParen && tok != TEOF) {
      if (tok == TRef) {                          // &name / &mut name: a borrowing
        lex();                                    // parameter lends the caller's buf
        m = 0;
        if (tok == TId && !strcmp(name, "mut")) { m = 1; lex(); }
        if (tok != TId) { perr_at(TId); return nerr; }
        tn = nsave(name);
        lex();
        pn = 0;
        if (tok == TId) { pn = nsave(name); lex(); }    // "&Type name": tn is a type word
        if (!pn) { pn = tn; tn = 0; }             // "&name": the phase 2 buf form
        if (sym_find(f, pn)) { perr("redefinition of a parameter"); return nerr; }
        s = stat_find(pn);                        // a parameter may not shadow a
        if (s && s->kind == KConst) {             // const either (design 5.1)
          sprintf(cm, "redefinition of const '%s'", pn); perr(cm); return nerr;
        }
        if (reserved(pn)) { perr("cannot use a builtin or prelude word as a parameter"); return nerr; }
        f->params = sym_link(f->params, pn, np, 1);
        s = f->params;
        while (s->next) s = s->next;              // the cell sym_link just appended
        if (tn) {                                 // a struct borrow: the slot holds
          d = def_find(tn);                       // the struct's base, not a header
          if (!d) {
            if (!strcmp(tn, "buf")) {             // &buf reads as a type word, but
              perr("a Buf borrow is spelled &b, no type word");   // a Buf borrow is
              return nerr;                                        // the bare &name
            }                                                     // form itself
            sprintf(cm, "no such struct %s", tn); perr(cm); return nerr;
          }
          s->kind = KStructB;
          s->size = d->size;                      // its bytes: the fit limit at a syscall
          s->sdef = d;
        } else {
          s->kind = KBuf;                         // a borrow parameter is a Buf view:
        }                                         // its slot holds the header
        s->ismut = m;
        np = np + 1;
        if (tok == TComma) lex();
        else break;
        continue;
      }
      if (tok != TId) { perr_at(TId); return nerr; }
      tn = nsave(name);
      lex();
      if (tok == TId) { pn = nsave(name); lex(); }         // "int n": tn held "int"
      else { pn = tn; tn = 0; }
      if (tn && strcmp(tn, "int") && strcmp(tn, "buf") && !def_find(tn)
          && (def_find(pn) || !strcmp(pn, "buf"))) {       // "p Point" and "out buf"
        tmp = tn; tn = pn; pn = tmp;                       // name the type second: the
      }                                                    // swap reads them type first
      if (sym_find(f, pn)) { perr("redefinition of a parameter"); return nerr; }
      s = stat_find(pn);                          // a parameter may not shadow a
      if (s && s->kind == KConst) {               // const either (design 5.1)
        sprintf(cm, "redefinition of const '%s'", pn); perr(cm); return nerr;
      }
      if (reserved(pn)) { perr("cannot use a builtin or prelude word as a parameter"); return nerr; }
      f->params = sym_link(f->params, pn, np, 1);
      s = f->params;
      while (s->next) s = s->next;
      if (tn) {                                   // a typed parameter: a declared
        d = def_find(tn);                         // struct, an owned buf, or the
        if (d) {                                  // decorative "int" (a scalar as
          s->kind = KStruct;                      // before); anything else is no
          s->size = d->size;                      // type at all
          s->sdef = d;
        }
        else if (!strcmp(tn, "buf")) s->kind = KBufOwn;
        else if (strcmp(tn, "int")) { sprintf(cm, "'%s' is not a type here", tn); perr(cm); return nerr; }
      }
      np = np + 1;
      if (tok == TComma) lex();
      else break;
    }
    if (expect(TRParen)) return nerr;
    if (parse_ret(f)) return nerr;              // [ -> type ] checked, not skipped
    if (!strcmp(f->name, "main") && f->ret == RETStruct)   // main's word is the
      return perr("main cannot return a struct - it is the exit code");   // exit
    if (!strcmp(f->name, "main") && f->ret == RETBuf)      // code; phase 9 law 1
      return perr("main cannot return a Buf - it is the exit code");      // reads
                                                          // the same law at -> buf
    if (isext) {                        // a declaration: the ; closes it. A brace
      if (tok == TLBrace) { perr("extern fn cannot have a body"); return nerr; }
      f->isextern = 1;                  // body here would define the name twice:
      if (expect(TSemi)) return nerr;   // the definition lives in a library
    } else {                            // object. No body: the mark walk never
      if (tok != TLBrace) { perr_at(TLBrace); return nerr; }   // reaches it, so
      curfn = f;                                                // emit stays as
      f->body = parse_block(0);                                 // today, byte for
      curfn = 0;                                                // byte, and a
      if (nerr) return nerr;            // declare-nothing-else program is clean.
    }
    f->nlocals = sym_count(f->locals);        // 'let' lands in Task 2
    // Phase 8 Task 2: a -> Point fn gets ONE hidden slot above every local (the
    // parked destination word, emit_fn's prologue read). Phase 9 Task 2: so does
    // a -> buf fn - the destination is the 12-byte header now, but the frame
    // shape is the same one word. Only value-returning fns pay for it: Llocaln
    // (nlocals) and every pre-existing frame stay exact (no old fn returns a Buf).
    f->frame = (4 * (f->nlocals + ((f->ret == RETStruct || f->ret == RETBuf) ? 1 : 0)) + 7) & -8;
    if (!fnlist) fnlist = f; else tail->next = f;
    tail = f;
  }
  return nerr;
}
