// check.c - what a program can be caught of before any code is generated: names, call
// arity against the builtin table, and the errors a later task adds here (escape and
// move rules, the borrow contracts, redefinition). Anything this pass rejects never
// reaches emit.c.

#include "kiln.h"

int nerr;
int mainseen;       // one of the sources this run defined main (the driver asks at the end)
int chk_depth;      // while bodies open around the node being checked (break/continue)
int chk_arg;        // 1 while checking a call's direct arguments: the borrow position
struct Sym *regchk[64];   // the region blocks open at the node being checked (check)
int regchkn;              // borrows and escape rules read this stack

// NAME.kiln:LINE: msg, on stderr. Every error counts: the driver stops when the
// count is not 0, so a program with an error never runs. The line goes out in
// pieces: srcname is whatever argv gave and msg can carry a full name, and the
// subset has no length-bounded sprintf to size a whole-line buffer against.
int kerr(int ln, char *msg) {
  char m[32];
  kwrite2(srcname);
  sprintf(m, ":%d: ", ln);
  kwrite2(m);
  kwrite2(msg);
  kwrite2("\n");
  nerr = nerr + 1;
  return nerr;
}

// a fn of this source, or of one of the sources before it (each source is parsed,
// checked and emitted on its own; ld ties the objects together)
struct Fn *fn_find(char *nm) {
  struct Fn *f;
  f = fnlist;
  while (f) { if (!strcmp(f->name, nm)) return f; f = f->next; }
  f = prevfns;
  while (f) { if (!strcmp(f->name, nm)) return f; f = f->next; }
  return 0;
}

// the length of a call's argument list (the NBlock cells parse built)
int arg_count(struct Node *a) { int n; n = 0; while (a) { n = n + 1; a = a->b; } return n; }

// how a type reads in a mismatch message: "a Point", "a Buf", "an array", "a
// scalar". A name or parameter answers from its symbol; sdef says which struct.
int sym_word(char *out, struct Sym *s) {
  struct SDef *d;
  if (s && (s->kind == KStruct || s->kind == KStructB)) {
    d = s->sdef;
    sprintf(out, "a %s", d->name);
    return 0;
  }
  if (s && (s->kind == KBuf || s->kind == KBufOwn)) { strcpy(out, "a Buf"); return 0; }
  if (s && (s->kind == KArrByte || s->kind == KArrInt)) { strcpy(out, "an array"); return 0; }
  strcpy(out, "a scalar");
  return 0;
}

// what an argument carries (a borrow answers with what it borrows: that is the
// value the parameter receives)
int arg_word(char *out, struct Node *a2) {
  struct SDef *d;
  if (a2 && a2->kind == NStructNew) {
    d = def_find(a2->s);
    if (d) { sprintf(out, "a %s", d->name); return 0; }
  }
  if (a2 && (a2->kind == NVar || a2->kind == NBorrow) && a2->sym) return sym_word(out, a2->sym);
  strcpy(out, "a scalar");
  return 0;
}

int check_stmts(struct Node *l);

// one call: a builtin's argument count comes from the table, a fn of this file's from
// its parameter list. A builtin's contract characters then judge each argument:
// S a string literal, B a string literal or a borrow, M a &mut borrow, i (or none)
// any scalar. The arguments are checked first: their kinds are what the contracts read.
int check_call(struct Node *nd) {
  struct Fn *f; char m[NAMEMAX + 128]; int want; int have; int i; int c; int save;
  struct Node *arg; struct Node *a2; struct Sym *p; struct Sym *bs;
  char w1[NAMEMAX + 16]; char w2[NAMEMAX + 16]; int ok;
  have = arg_count(nd->a);
  want = builtin_nargs(nd->s);
  if (want >= 0) {
    if (have != want) {
      sprintf(m, "'%s' takes %d argument(s), this call gives %d", nd->s, want, have);
      return kerr(nd->line, m);
    }
    save = chk_arg;                              // a borrow is a value only directly
    chk_arg = 1;                                 // in a call's argument list
    check_stmts(nd->a);
    chk_arg = save;
    i = 0;                                       // the contracts, with kinds known
    arg = nd->a;
    while (arg) {
      c = builtin_contract(nd->s, i);
      if (c == 'S' && arg->a && arg->a->kind != NStr) {
        sprintf(m, "argument %d of '%s': S contract wants a string literal", i + 1, nd->s);
        kerr(nd->line, m);
      }
      if (c == 'B' && arg->a && arg->a->tk != KStr && arg->a->tk != KRef &&
          arg->a->tk != KRefMut) {
        sprintf(m, "argument %d of '%s': B contract wants a string or a borrow", i + 1, nd->s);
        kerr(nd->line, m);
      }
      if (c == 'M' && arg->a && arg->a->tk != KRefMut) {
        sprintf(m, "argument %d of '%s': M contract wants &mut", i + 1, nd->s);
        kerr(nd->line, m);
      }
      if (c == 'M' && arg->a && arg->a->kind == NBorrow && arg->a->sym) {
        bs = arg->a->sym;
        if (bs->kind == KBuf) {
          sprintf(m, "argument %d of '%s': a Buf is not a read target: the M contract wants"
                     " a &mut array (a Buf keeps its own length)", i + 1, nd->s);
          kerr(nd->line, m);      // read cannot grow or re-length a Buf: the bytes it
        }                         // took would stay unreachable behind len == 0
      }
      i = i + 1;
      arg = arg->b;
    }
    return 0;
  }
  f = fn_find(nd->s);
  if (!f) {
    sprintf(m, "no such function %s", nd->s);
    return kerr(nd->line, m);
  }
  want = sym_count(f->params);
  if (have != want) {
    sprintf(m, "'%s' takes %d argument(s), this call gives %d", nd->s, want, have);
    return kerr(nd->line, m);
  }
  save = chk_arg;                                // the arguments first: their kinds are
  chk_arg = 1;                                   // what the parameters judge
  check_stmts(nd->a);
  chk_arg = save;
  arg = nd->a;
  p = f->params;
  i = 0;
  while (arg) {
    a2 = arg->a;
    if (is_ref_param(p)) {                        // the parameter borrows: a Buf or a
      if (!a2 || a2->kind != NBorrow) {           // struct (Task 1's KStructB)
        if (!is_compound_name(a2)) {              // a bare name: the move rule spoke
          sprintf(m, "argument %d of '%s': this parameter borrows, pass & or &mut",
                  i + 1, nd->s);
          kerr(nd->line, m);
        }
      } else if (p->ismut && a2->tk != KRefMut) {  // &mut only (the M contract's rule)
        sprintf(m, "argument %d of '%s': this parameter is &mut, pass &mut",
                i + 1, nd->s);
        kerr(nd->line, m);
      } else if (p->kind == KStructB) {           // a struct borrow: the target is
        bs = a2->sym;                             // that struct, owned or re-borrowed
        if (bs) {                                 // (its base rides, no header at all)
          ok = (bs->kind == KStruct || bs->kind == KStructB) && bs->sdef == p->sdef;
          if (!ok) {
            sym_word(w1, bs);
            sym_word(w2, p);
            sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
            kerr(nd->line, m);
          }
        }
      } else if (a2->sym && a2->sym->kind != KBuf) {   // a borrow parameter borrows a
        sprintf(m, "argument %d of '%s': a borrowing parameter borrows a Buf (an array's"
                   " length cannot travel yet)", i + 1, nd->s);   // Buf: its header
        kerr(nd->line, m);                                        // carries the length
      } else {
        a2->off = 1;                              // lend the header, not the bytes
      }
    } else if (p && (p->kind == KStruct || p->kind == KBufOwn)) {
      ok = 0;                                     // an owned parameter takes a value:
      if (a2 && a2->kind == NBorrow) {            // this phase has one value form,
        sprintf(m, "argument %d of '%s': this parameter is a value, a borrow does not fit",
                i + 1, nd->s);                    // the matching anonymous literal
        kerr(nd->line, m);                        // (names move in with Task 2)
      } else if (a2 && a2->kind == NStructNew && p->kind == KStruct
                 && def_find(a2->s) == p->sdef) {
        ok = 1;
      }
      if (!ok && a2 && a2->kind != NBorrow && !is_compound_name(a2)) {
        sym_word(w2, p);
        arg_word(w1, a2);
        sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
        kerr(nd->line, m);
      }
    } else if (a2 && a2->kind == NBorrow) {       // a plain parameter takes a value
      sprintf(m, "argument %d of '%s': this parameter is a value, a borrow does not fit",
              i + 1, nd->s);
      kerr(nd->line, m);
    } else if (a2 && a2->tk != KScalar) {
      sprintf(m, "argument %d of '%s': this parameter wants a scalar", i + 1, nd->s);
      kerr(nd->line, m);
    }
    p = p->next;
    i = i + 1;
    arg = arg->b;
  }
  return 0;
}

// what an expression is (a K* kind) and how deep it lives (0: the program region).
// These are the answers the safety rules read; check_expr computes them once per node
// into nd->tk/nd->td, and emit and later rules read the fields rather than recompute.
int expr_kind(struct Node *nd) {
  if (!nd) return KScalar;
  if (nd->kind == NStr) return KStr;
  if (nd->kind == NBorrow) return nd->val ? KRefMut : KRef;
  if (nd->kind == NArrNew) return nd->val == 1 ? KArrByte : KArrInt;
  if (nd->kind == NStructNew) return KStruct;
  if (nd->kind == NVar && nd->sym) return nd->sym->kind;
  return KScalar;
}

int expr_depth(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NVar && nd->sym) return nd->sym->depth;   // a static lives at 0
  if (nd->kind == NBorrow && nd->sym) return nd->sym->depth;
  if (nd->kind == NArrNew && nd->sym) return nd->sym->depth;  // its region's mark cell
  if (nd->kind == NStructNew && nd->sym) return nd->sym->depth;
  return 0;
}

// a compound name used bare: that is a move, which this phase refuses. The branch
// that reads it says so once; the parents (let, assignment, return, an argument)
// stay quiet about a child this names, so one mistake is one message.
int is_compound_name(struct Node *nd) {
  struct Sym *s;
  if (!nd || nd->kind != NVar) return 0;
  s = nd->sym;
  if (!s) return 0;
  return s->kind == KBuf || s->kind == KBufOwn || s->kind == KStruct
      || s->kind == KArrByte || s->kind == KArrInt;
}

// a parameter that borrows (kind KBuf or KStructB, set by the parser for & and &mut)
int is_ref_param(struct Sym *s) {
  return s && s->isparam && (s->kind == KBuf || s->kind == KStructB);
}

// a compound name lives in a region: it is usable only while that region is open.
// Past the closing brace its arena is released, so reading or lending it there is
// use-after-free - the depth rule that makes "escape is nesting depth" true.
int region_open(struct Node *nd, struct Sym *s) {
  if (!s || s->isparam || s->isstatic) return 0;
  if (s->kind != KBuf && s->kind != KArrByte && s->kind != KArrInt && s->kind != KStruct)
    return 0;
  if (s->depth <= regchkn) return 0;
  return kerr(nd->line, "this name's region is closed: move the use inside it");
}

// the field's position in its struct: the layout is four bytes per field in
// declaration order, so the index is the offset's other name. -1: not a field.
int field_index(struct SDef *d, char *nm) {
  struct Sym *s; int i;
  i = 0;
  s = d->fields;
  while (s) { if (!strcmp(s->name, nm)) return i; s = s->next; i = i + 1; }
  return -1;
}

// a struct literal against its declaration: the def, the field count, and every
// field expression a scalar (or a name the move rule already spoke about). The
// def comes back for the let's symbol; 0 when there is nothing to bind. The
// expression arm and the NLet region block share this.
struct SDef *check_struct_lit(struct Node *nd) {
  char m[NAMEMAX + 128]; struct SDef *d; struct Node *c; int n;
  d = def_find(nd->s);
  if (!d) { sprintf(m, "no such struct %s", nd->s); kerr(nd->line, m); return 0; }
  n = arg_count(nd->a);
  if (n != d->nfields) {
    sprintf(m, "struct '%s' takes %d field(s), this literal gives %d", nd->s, d->nfields, n);
    kerr(nd->line, m);
  }
  chk_arg = 0;
  c = nd->a;
  while (c) {
    check_expr(c->a);
    if (c->a && c->a->tk != KScalar && !is_compound_name(c->a))
      kerr(nd->line, "struct field wants an int");
    c = c->b;
  }
  return d;
}

// the 'in' region rule shared by every position that builds a fresh compound:
// the name must be the innermost open one, and the region's mark cell rides the
// literal (the bump and the escape rules read it there). The NLet arm and a
// struct rebind (an assignment's fresh-literal RHS) call it; Task 3's deeper
// region rule will widen both callers at once.
int lit_in_region(struct Node *nd, struct Node *lit) {
  char m[NAMEMAX + 128]; char *rn; struct Sym *s; int i;
  rn = lit->kind == NStructNew ? lit->s2 : lit->s;
  if (!rn) {
    if (lit->kind == NStructNew) return kerr(nd->line, "a struct wants 'in' with a region");
    return kerr(nd->line, "an array wants 'in' with a region");
  }
  i = -1;                                    // the name must be the innermost open one
  if (regchkn) {
    s = regchk[regchkn - 1];
    if (!strcmp(s->name, rn)) i = regchkn - 1;
  }
  if (i < 0) { sprintf(m, "'%s' is not the innermost region here", rn);
               return kerr(nd->line, m); }
  lit->sym = regchk[i];
  return 0;
}

// the safety walk: names, arity and contracts (check_call), the borrow position rule
// (a borrow is a value only directly in a call's argument list), what may be stored
// and returned (scalars: an array or a borrow has no move in v1), and the in-region
// of an array. Every path that is not an argument list clears chk_arg first, so a
// borrow can only reach a check_expr that was entered as one.
int check_expr1(struct Node *nd) {
  char m[2 * NAMEMAX + 128];      // the move message names the same name twice
  struct Sym *s;
  struct Node *s2;
  struct SDef *d;
  char *rn;
  int i;
  if (!nd) return 0;
  if (nd->kind == NVar) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (region_open(nd, nd->sym)) return 1;
    if (nd->sym->kind == KBuf || nd->sym->kind == KBufOwn) {   // a bare compound name
      sprintf(m, "'%s' is a Buf: buffers do not move yet (next phase), pass &mut '%s'"
                 " or index it", nd->s, nd->s);                // is a move, and Phase 3
      return kerr(nd->line, m);                                // gives it move semantics
    }
    if (nd->sym->kind == KStruct) {
      sprintf(m, "'%s' is a struct: structs do not move yet (next phase), pass &mut"
                 " '%s' or use its fields", nd->s, nd->s);
      return kerr(nd->line, m);
    }
    if (nd->sym->kind == KArrByte || nd->sym->kind == KArrInt) {
      sprintf(m, "'%s' is an array: arrays do not move yet (next phase), pass &mut '%s'"
                 " or index it", nd->s, nd->s);
      return kerr(nd->line, m);
    }
    return 0;
  }
  if (nd->kind == NBorrow) {
    if (!chk_arg) return kerr(nd->line, "borrow wants a call argument");
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (region_open(nd, nd->sym)) return 1;
    if (nd->sym->kind != KArrByte && nd->sym->kind != KArrInt && nd->sym->kind != KBuf
        && nd->sym->kind != KStruct && nd->sym->kind != KStructB)
      return kerr(nd->line, "borrow wants an array or a struct");
    if (nd->val == 1 && nd->sym->isparam && !nd->sym->ismut)
      return kerr(nd->line, "cannot mint &mut from a &: this name is borrowed read-only");
    return 0;
  }
  if (nd->kind == NStructNew) { check_struct_lit(nd); return 0; }
  if (nd->kind == NDot) {                 // p.x: a field of a struct name (the NIndex
    if (!nd->a || nd->a->kind != NVar)    // arm's rule: no check_expr tripwire, a
      return kerr(nd->line, "cannot take a field of this");   // compound reads through
    s = nd->a->sym;                       // its fields only
    if (!s) { sprintf(m, "no such name '%s'", nd->a->s); return kerr(nd->line, m); }
    if (region_open(nd, s)) return 1;
    if (s->kind != KStruct && s->kind != KStructB)
      return kerr(nd->line, "cannot take a field of this");
    d = s->sdef;
    i = field_index(d, nd->s);
    if (i < 0) { sprintf(m, "no field '%s' in '%s'", nd->s, d->name); return kerr(nd->line, m); }
    nd->val = i;                          // the field's slot: emit's offset
    return 0;
  }
  if (nd->kind == NArrNew || nd->kind == NBufNew)
    return kerr(nd->line, "an array wants a let with 'in'");
  if (nd->kind == NPush) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KBuf) return kerr(nd->line, "push wants a buf");
    if (region_open(nd, nd->sym)) return 1;
    if (nd->sym->isparam && !nd->sym->ismut)
      return kerr(nd->line, "push wants a &mut borrow: this parameter is &");
    chk_arg = 0;
    check_expr(nd->b);
    if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "push wants a scalar byte");
    return 0;
  }
  if (nd->kind == NClear) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KBuf) return kerr(nd->line, "clear wants a buf");
    if (region_open(nd, nd->sym)) return 1;
    if (nd->sym->isparam && !nd->sym->ismut)
      return kerr(nd->line, "clear wants a &mut borrow: this parameter is &");
    return 0;
  }
  if (nd->kind == NAssign) {
    if (nd->b) {                              // a store through a target node: the
      s2 = nd->b->a;                          // index store a[i] = v or the field
      if (!s2 || s2->kind != NVar || !s2->sym)// store p.x = v (the board cc reads a
        return kerr(nd->line, "no such name");// triple -> as prose: the base lives here)
      s = s2->sym;
      if (nd->b->kind == NDot) {              // a field store mirrors the index
        if (s->kind != KStruct && s->kind != KStructB)   // store below: the region,
          return kerr(nd->line, "cannot take a field of this");    // the mut rule, a
        if (region_open(nd, s)) return 1;                      // scalar value. An
        if (s->kind == KStructB && s->isparam && !s->ismut)    // owned parameter mutates
          return kerr(nd->line, "cannot store through a &: this parameter is not &mut");
        d = s->sdef;
        i = field_index(d, nd->b->s);
        if (i < 0) { sprintf(m, "no field '%s' in '%s'", nd->b->s, d->name);
                     return kerr(nd->line, m); }
        nd->b->val = i;                       // emit's offset rides the NDot node
        chk_arg = 0;
        check_expr(nd->a);
        if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "a struct field wants a scalar");
        return 0;
      }
      if (s->kind != KArrByte && s->kind != KArrInt && s->kind != KBuf)
        return kerr(nd->line, "cannot index this");
      if (region_open(nd, s)) return 1;
      if (s->isparam && !s->ismut)               // a & parameter is read-only
        return kerr(nd->line, "cannot store through a &: this parameter is not &mut");
      chk_arg = 0;
      check_expr(nd->b->b);
      if (nd->b->b && nd->b->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
      check_expr(nd->a);
      if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "an array element wants a scalar");
      return 0;
    }
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind == KArrByte || nd->sym->kind == KArrInt || nd->sym->kind == KBuf
        || nd->sym->kind == KBufOwn)
      return kerr(nd->line, "an array is assigned element by element");
    if (nd->sym->kind == KStruct) {           // rebinding to a fresh literal is the
      if (region_open(nd, nd->sym)) return 1; // one whole-value store Task 1 owns
      if (nd->a && nd->a->kind == NStructNew  // (the let's region rule, the target
          && !nd->sym->isparam                // keeps its slot: Task 2 layers the
          && !nd->sym->isstatic) {            // move tracking on this path)
        if (lit_in_region(nd, nd->a)) return 1;
        check_struct_lit(nd->a);
        return 0;
      }
      chk_arg = 0;
      check_expr(nd->a);                      // a bare name is a move and refused
      if (nd->a && (is_compound_name(nd->a)   // itself (the move rule names the
                    || nd->a->kind == NBorrow))   // reason); a borrow is refused
        return 1;                             // by its own position rule
      return kerr(nd->line, "a struct is assigned field by field");
    }
    if (nd->sym->kind == KStructB)            // a borrowed name cannot re-lend
      return kerr(nd->line, "a struct is assigned field by field");   // its slot
    chk_arg = 0;
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && !is_compound_name(nd->a)
        && nd->a->kind != NBorrow)          // a move or a misplaced borrow: the child
      return kerr(nd->line, "only scalars can be stored");   // named the reason
    return 0;
  }
  if (nd->kind == NCall) return check_call(nd);
  if (nd->kind == NBin) {                   // every operator (comparisons included)
    chk_arg = 0;                            // reads scalars; a compound operand was
    check_expr(nd->a);                      // named by its own arm, not twice here
    check_expr(nd->b);
    if (nd->a && nd->a->tk != KScalar && !is_compound_name(nd->a))
      return kerr(nd->line, "arithmetic wants scalars");
    if (nd->b && nd->b->tk != KScalar && !is_compound_name(nd->b))
      return kerr(nd->line, "arithmetic wants scalars");
    return 0;
  }
  if (nd->kind == NIndex) {
    if (nd->a && nd->a->kind == NStr) {          // a literal's byte (phase 1)
      chk_arg = 0;
      check_expr(nd->b);
      if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
      return 0;
    }
    if (!nd->a || nd->a->kind != NVar)
      return kerr(nd->line, "indexing wants an array");
    s = nd->a->sym;
    if (!s) return kerr(nd->line, "indexing wants an array");
    if (s->kind != KArrByte && s->kind != KArrInt && s->kind != KBuf)
      return kerr(nd->line, "cannot index this");
    if (region_open(nd, s)) return 1;
    chk_arg = 0;
    check_expr(nd->b);
    if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
    return 0;
  }
  if (nd->kind == NUn) {
    chk_arg = 0;
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && !is_compound_name(nd->a))
      return kerr(nd->line, "arithmetic wants scalars");
    return 0;
  }
  if (nd->kind == NLet) {
    chk_arg = 0;
    if (nd->a && (nd->a->kind == NArrNew || nd->a->kind == NBufNew
                  || nd->a->kind == NStructNew)) {   // the region
      if (lit_in_region(nd, nd->a)) return 1;
      if (nd->a->kind == NStructNew) {           // the let's name owns the struct:
        d = check_struct_lit(nd->a);             // its slot holds the block's base,
        if (d) {                                 // and sdef says which struct the
          nd->sym->kind = KStruct;               // fields resolve against
          nd->sym->size = 4 * d->nfields;
          nd->sym->sdef = d;
        }
        return 0;
      }
      if (nd->a->kind == NArrNew &&
          (nd->a->off < 0 || nd->a->off > POOL / nd->a->val)) {
        sprintf(m, "an array of %d elements does not fit the pool", nd->a->off);
        return kerr(nd->line, m);        // a wrapping or pool-sized count would defeat
      }                                  // both the arena bound and the bounds check
      return 0;
    }
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && !is_compound_name(nd->a)
        && nd->a->kind != NBorrow)          // a move or a misplaced borrow: the child
      return kerr(nd->line, "a let binds a scalar or an array");   // named the reason
    return 0;
  }
  if (nd->kind == NLen) {
    chk_arg = 0;
    if (nd->a && nd->a->kind == NVar) {       // a compound base reads through len
      s = nd->a->sym;                          // only: no check_expr tripwire
      if (!s) { sprintf(m, "no such name '%s'", nd->a->s); return kerr(nd->line, m); }
      if (region_open(nd, s)) return 1;
      if (s->kind == KBuf || s->kind == KArrByte || s->kind == KArrInt) return 0;
      return kerr(nd->line, "len wants a string, a buf or an array");
    }
    check_expr(nd->a);
    if (nd->a && nd->a->kind == NStr) return 0;                 // folded at parse
    return kerr(nd->line, "len wants a string, a buf or an array");
  }
  if (nd->kind == NIf) {
    chk_arg = 0;
    check_expr(nd->a);
    check_stmts(nd->b);
    check_stmts(nd->c);
    return 0;
  }
  if (nd->kind == NWhile) {
    chk_arg = 0;
    check_expr(nd->a);
    chk_depth = chk_depth + 1;
    check_stmts(nd->b);
    chk_depth = chk_depth - 1;
    return 0;
  }
  if (nd->kind == NBreak || nd->kind == NCont) {
    if (!chk_depth) {
      if (nd->kind == NBreak) return kerr(nd->line, "break outside loop");
      return kerr(nd->line, "continue outside loop");
    }
    return 0;
  }
  if (nd->kind == NRet) {
    chk_arg = 0;
    if (is_compound_name(nd->a))            // named here: the move rule would say
      return kerr(nd->line, "cannot return a Buf, struct or array: return a scalar or a"
                            " borrow");     // "do not move" about the same mistake
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && nd->a->kind != NBorrow)
      return kerr(nd->line, "cannot return a Buf, struct or array");
    return 0;
  }
  return 0;
}

// one walk, then the stash: every caller (and the contracts) may read the kinds the
// moment this returns, so the fields are set on every path, errors included.
int check_expr(struct Node *nd) {
  int r;
  if (!nd) return 0;
  r = check_expr1(nd);
  nd->tk = expr_kind(nd);
  nd->td = expr_depth(nd);
  return r;
}

int check_stmt(struct Node *st) {
  if (!st) return 0;
  if (st->kind == NBlock) return check_stmts(st);        // a spliced nested block
  if (st->kind == NRegion) {                      // the region stack: in-regions and
    if (regchkn >= 64)                            // the escape rules read it
      return kerr(st->line, "more than 64 nested regions");
    regchk[regchkn] = st->sym;
    regchkn = regchkn + 1;
    check_stmts(st->a);
    regchkn = regchkn - 1;
    return 0;
  }
  return check_expr(st);
}

// a chain of list cells: statements, or a call's arguments
int check_stmts(struct Node *l) { while (l) { check_stmt(l->a); l = l->b; } return 0; }

// every call in this source. It does not clear nerr: an error parse already reported
// stands, so a program does not get reported twice.
int check_program(void) {
  struct Fn *f;
  f = fnlist;
  while (f) {
    if (!strcmp(f->name, "main")) mainseen = 1;
    check_stmts(f->body);
    f = f->next;
  }
  return nerr;
}

// ld's entry is the symbol main, so the program needs one: the driver calls this after
// every source, because only the program as a whole has to have it.
int check_main(void) {
  if (!mainseen) kerr(1, "no main function in this program");
  return nerr;
}
