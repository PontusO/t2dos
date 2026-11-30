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

int check_stmts(struct Node *l);

// one call: a builtin's argument count comes from the table, a fn of this file's from
// its parameter list. A builtin's contract characters then judge each argument:
// S a string literal, B a string literal or a borrow, M a &mut borrow, i (or none)
// any scalar. The arguments are checked first: their kinds are what the contracts read.
int check_call(struct Node *nd) {
  struct Fn *f; char m[NAMEMAX + 128]; int want; int have; int i; int c; int save;
  struct Node *arg;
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
  save = chk_arg;                                // borrowing parameters are Task 4;
  chk_arg = 1;                                   // until then a call passes plain
  check_stmts(nd->a);                            // scalars only
  chk_arg = save;
  arg = nd->a;
  while (arg) {
    if (arg->a && arg->a->tk != KScalar) {
      sprintf(m, "'%s' takes scalars: pass an array or a borrow is Task 4", nd->s);
      kerr(nd->line, m);
      break;
    }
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
  if (nd->kind == NVar && nd->sym) return nd->sym->kind;
  return KScalar;
}

int expr_depth(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NVar && nd->sym) return nd->sym->depth;   // a static lives at 0
  if (nd->kind == NBorrow && nd->sym) return nd->sym->depth;
  if (nd->kind == NArrNew && nd->sym) return nd->sym->depth;  // its region's mark cell
  return 0;
}

// the safety walk: names, arity and contracts (check_call), the borrow position rule
// (a borrow is a value only directly in a call's argument list), what may be stored
// and returned (scalars: an array or a borrow has no move in v1), and the in-region
// of an array. Every path that is not an argument list clears chk_arg first, so a
// borrow can only reach a check_expr that was entered as one.
int check_expr1(struct Node *nd) {
  char m[NAMEMAX + 32];
  struct Sym *s;
  struct Node *s2;
  int i;
  if (!nd) return 0;
  if (nd->kind == NVar) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind == KArrByte || nd->sym->kind == KArrInt || nd->sym->kind == KBuf)
      return kerr(nd->line, "an array is a value only through & or an index");
    return 0;
  }
  if (nd->kind == NBorrow) {
    if (!chk_arg) return kerr(nd->line, "borrow wants a call argument");
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KArrByte && nd->sym->kind != KArrInt && nd->sym->kind != KBuf)
      return kerr(nd->line, "borrow wants an array");
    return 0;
  }
  if (nd->kind == NArrNew || nd->kind == NBufNew)
    return kerr(nd->line, "an array wants a let with 'in'");
  if (nd->kind == NPush) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KBuf) return kerr(nd->line, "push wants a buf");
    chk_arg = 0;
    check_expr(nd->b);
    if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "push wants a scalar byte");
    return 0;
  }
  if (nd->kind == NClear) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KBuf) return kerr(nd->line, "clear wants a buf");
    return 0;
  }
  if (nd->kind == NAssign) {
    if (nd->b) {                              // an array or buf store: a[i] = v
      s2 = nd->b->a;                          // (the board cc reads a triple -> as
      if (!s2 || s2->kind != NVar || !s2->sym)// prose: the base lives in a local)
        return kerr(nd->line, "no such name");
      s = s2->sym;
      if (s->kind != KArrByte && s->kind != KArrInt && s->kind != KBuf)
        return kerr(nd->line, "cannot index this");
      chk_arg = 0;
      check_expr(nd->b->b);
      if (nd->b->b && nd->b->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
      check_expr(nd->a);
      if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "an array element wants a scalar");
      return 0;
    }
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind == KArrByte || nd->sym->kind == KArrInt || nd->sym->kind == KBuf)
      return kerr(nd->line, "an array is assigned element by element");
    chk_arg = 0;
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "only scalars can be stored");
    return 0;
  }
  if (nd->kind == NCall) return check_call(nd);
  if (nd->kind == NBin) { chk_arg = 0; check_expr(nd->a); check_expr(nd->b); return 0; }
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
    chk_arg = 0;
    check_expr(nd->b);
    if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
    return 0;
  }
  if (nd->kind == NUn) { chk_arg = 0; check_expr(nd->a); return 0; }
  if (nd->kind == NLet) {
    chk_arg = 0;
    if (nd->a && (nd->a->kind == NArrNew || nd->a->kind == NBufNew)) {   // the region
      if (!nd->a->s) return kerr(nd->line, "an array wants 'in' with a region");
      i = -1;                                    // name must be the innermost open one
      if (regchkn) {
        s = regchk[regchkn - 1];
        if (!strcmp(s->name, nd->a->s)) i = regchkn - 1;
      }
      if (i < 0) { sprintf(m, "'%s' is not the innermost region here", nd->a->s);
                   return kerr(nd->line, m); }
      nd->a->sym = regchk[i];
      return 0;
    }
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "a let binds a scalar or an array");
    return 0;
  }
  if (nd->kind == NLen) {
    chk_arg = 0;
    if (nd->a && nd->a->kind == NVar) {       // a compound base reads through len
      s = nd->a->sym;                          // only: no check_expr tripwire
      if (!s) { sprintf(m, "no such name '%s'", nd->a->s); return kerr(nd->line, m); }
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
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "cannot return an array or a borrow");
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
    regchk[regchkn] = st->sym;                    // the escape rules read it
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
