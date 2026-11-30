// check.c - what a program can be caught of before any code is generated: names, call
// arity against the builtin table, and the errors a later task adds here (escape and
// move rules, the borrow contracts, redefinition). Anything this pass rejects never
// reaches emit.c.

#include "kiln.h"

int nerr;
int mainseen;       // one of the sources this run defined main (the driver asks at the end)
int chk_depth;      // while bodies open around the node being checked (break/continue)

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
// its parameter list. The 'S' contract characters are checked when strings arrive
// with their borrow types (Task 5).
int check_call(struct Node *nd) {
  struct Fn *f; char m[NAMEMAX + 128]; int want; int have; int i; int c; struct Node *arg;
  have = arg_count(nd->a);
  want = builtin_nargs(nd->s);
  if (want >= 0) {
    if (have != want) {
      sprintf(m, "'%s' takes %d argument(s), this call gives %d", nd->s, want, have);
      return kerr(nd->line, m);
    }
    i = 0;                                      // the borrow contracts: an S position
    arg = nd->a;                                // wants a string literal (phase 1's
    while (arg) {                               // only NUL-terminated thing; a Buf
      c = builtin_contract(nd->s, i);           // joins these checks with Task 2 of
      if (c == 'S' && arg->a && arg->a->kind != NStr) {   // the next plan)
        sprintf(m, "argument %d of '%s': S contract wants a string literal", i + 1, nd->s);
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
  return 0;
}

// every node under this one: calls (check_call) and names. An NVar or an assignment
// target with no Sym is a name nothing declared: the parser resolved it against the
// function's table already, so a null here is the whole "no such name" story, and it
// belongs to this pass: what it rejects never reaches emit.c.
int check_expr(struct Node *nd) {
  char m[NAMEMAX + 32];
  if (!nd) return 0;
  if (nd->kind == NVar) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    return 0;
  }
  if (nd->kind == NAssign) {
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    check_expr(nd->a);
    return 0;
  }
  if (nd->kind == NCall) { check_call(nd); check_stmts(nd->a); return 0; }
  if (nd->kind == NBin) { check_expr(nd->a); check_expr(nd->b); return 0; }
  if (nd->kind == NIndex) {
    check_expr(nd->a);
    check_expr(nd->b);
    if (nd->a && nd->a->kind != NStr) return kerr(nd->line, "indexing wants a string (buffers come with regions)");
    return 0;
  }
  if (nd->kind == NUn || nd->kind == NLet) { check_expr(nd->a); return 0; }
  if (nd->kind == NLen) {
    check_expr(nd->a);
    if (nd->a && nd->a->kind == NStr) return 0;
    return kerr(nd->line, "len wants a string literal");
  }
  if (nd->kind == NIf) { check_expr(nd->a); check_stmts(nd->b); check_stmts(nd->c); return 0; }
  if (nd->kind == NWhile) {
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
  if (nd->kind == NRet) { check_expr(nd->a); return 0; }
  return 0;
}

int check_stmt(struct Node *st) {
  if (!st) return 0;
  if (st->kind == NBlock) return check_stmts(st);        // a spliced nested block
  if (st->kind == NRegion) return check_stmts(st->a);    // a region: just deeper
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
