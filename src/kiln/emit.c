// emit.c - the assembly, in the dialect src/assembler/as.c reads and with the shapes
// src/compiler/cc emits (docs/architecture.md "Calling convention"): r7 is the frame
// pointer, r8 the kernel's sys() entry, r9 the data base, every argument goes on the
// stack left to right (the first deepest), the caller pops them and the result comes
// back in r0. Each sequence below is what `src/compiler/cc -S` puts out for the C that
// does the same thing; nothing here is invented.
//
// Emission is in source order with one kL label counter, so the output is
// deterministic (the golden .s files and the double-build check lean on that).

#include "kiln.h"

#define OBUFSZ 4096

char *obuf; int opos; int ofd;    // the buffered writer
int labn;                         // the next kL label number
int fnlab;                        // the current function's epilogue label

// ------------------------------------------------------------------ the output
int oflush(void) {
  if (opos > 0) {
    if (write(ofd, obuf, opos) != opos) { kwrite2("kiln: cannot write the assembly\n"); exit(1); }
    opos = 0;
  }
  return 0;
}

int oput(char *s) {
  int n;
  n = strlen(s);
  if (n >= OBUFSZ) { oflush(); if (write(ofd, s, n) != n) { kwrite2("kiln: cannot write the assembly\n"); exit(1); } return 0; }
  if (opos + n > OBUFSZ) oflush();
  memcpy(obuf + opos, s, n);
  opos = opos + n;
  return 0;
}

// the line builders: sprintf into a line buffer (the subset the compiler is written in
// has no user variadic functions, so the shapes are spelled out one by one)
int ol1(char *f, int a) { char b[192]; sprintf(b, f, a); return oput(b); }
int ol2(char *f, int a, int b) { char t[224]; sprintf(t, f, a, b); return oput(t); }
int ols(char *f, char *a) { char b[192]; sprintf(b, f, a); return oput(b); }

// ------------------------------------------------------------------ the shapes cc emits
// movw, plus movt when the upper half is not 0 (cc's imm)
int imm(int rd, int v) {
  ol2("\tmovw\tr%d, #%d\n", rd, v & 65535);
  if ((v >> 16) & 65535) ol2("\tmovt\tr%d, #%d\n", rd, (v >> 16) & 65535);
  return 0;
}

// both halves, always: the frame size starts out 0 in cc's buffer and is patched, so
// the pair is what lands in the file (cc's imm2)
int imm2(int rd, int v) {
  ol2("\tmovw\tr%d, #%d\n", rd, v & 65535);
  ol2("\tmovt\tr%d, #%d\n", rd, (v >> 16) & 65535);
  return 0;
}

// the kernel call, sp 8-aligned for it, the arguments already pushed above r2
int sys_call(int num, int n) {
  oput("\tmov\tr2, sp\n");
  oput("\tpush\t{r4}\n");
  oput("\tmov\tr4, sp\n");
  oput("\tmov\tr3, sp\n");
  oput("\tbic.w\tr3, r3, #7\n");      // 8-byte aligned sp for the kernel
  oput("\tmov\tsp, r3\n");
  ol1("\tmovs\tr1, #%d\n", n);        // the argument count
  ol1("\tmovs\tr0, #%d\n", num);      // the syscall number
  oput("\tblx\tr8\n");
  oput("\tmov\tsp, r4\n");
  oput("\tpop\t{r4}\n");
  if (n) ol1("\tadd\tsp, #%d\n", 4 * n);   // the caller pops the arguments
  return 0;
}

// ------------------------------------------------------------------ what this phase cannot emit
char *node_name(int kind) {
  if (kind == NStr) return "a string literal";        // Task 5 (the .LK data labels)
  if (kind == NVar) return "a variable";              // Task 2 (the frame slots)
  if (kind == NAssign) return "an assignment";        // Task 2
  if (kind == NBin || kind == NUn) return "an operator";   // Task 2
  if (kind == NLet) return "'let'";                   // Task 2
  if (kind == NIf) return "'if'";                     // Task 3
  if (kind == NWhile) return "'while'";               // Task 3
  if (kind == NBreak) return "'break'";               // Task 3
  if (kind == NCont) return "'continue'";             // Task 3
  if (kind == NLen) return "'len'";                   // Task 5
  if (kind == NIndex) return "an index";              // Task 5
  return "this";
}

// a node with no code generator yet is an error, never wrong code
int notyet(struct Node *nd) {
  char m[192];
  sprintf(m, "cannot compile %s yet", node_name(nd->kind));
  return kerr(nd->line, m);
}

// ------------------------------------------------------------------ expressions
int emit_stmts(struct Node *l);
int emit_call(struct Node *c);
int emit_args(struct Node *a);

// the value of e in r0
int emit_expr(struct Node *e) {
  if (!e) return imm(0, 0);                   // a return with no value: 0, like cc's
  if (e->kind == NInt) return imm(0, e->val);
  if (e->kind == NCall) return emit_call(e);
  return notyet(e);
}

// the arguments, first pushed deepest, each evaluated into r0 (cc's shape for a call)
int emit_args(struct Node *a) {
  while (a) {
    emit_expr(a->a);
    oput("\tpush\t{r0}\n");
    a = a->b;
  }
  return 0;
}

// a call: a builtin goes through the kernel entry, a fn of this file is called by name.
// Either way the result is in r0 and the arguments are popped here, by the caller.
int emit_call(struct Node *c) {
  int n;
  n = arg_count(c->a);
  emit_args(c->a);
  if (builtin_num(c->s) >= 0) return sys_call(builtin_num(c->s), n);
  ols("\tbl\t%s\n", c->s);
  if (n) ol1("\tadd\tsp, #%d\n", 4 * n);
  return 0;
}

// ------------------------------------------------------------------ statements
int emit_stmt(struct Node *st) {
  if (!st) return 0;
  if (st->kind == NBlock) return emit_stmts(st);       // a spliced nested block
  if (st->kind == NRet) {
    if (st->a) emit_expr(st->a); else imm(0, 0);       // the result r0 carries out
    ol1("\tb.w\tkL%d\n", fnlab);                       // the epilogue of this function
    return 0;
  }
  if (st->kind == NCall) return emit_call(st);         // its result, if any, is dropped
  return notyet(st);
}

// a chain of list cells, in order
int emit_stmts(struct Node *l) { while (l) { emit_stmt(l->a); l = l->b; } return 0; }

// ------------------------------------------------------------------ a function
int emit_fn(struct Fn *f) {
  ols("\t.global\t%s\n", f->name);                     // ld's entry is the one named main
  ols("%s:\n", f->name);
  oput("\tpush\t{r7, lr}\n");
  oput("\tmov\tr7, sp\n");
  imm2(1, f->frame);                                   // the locals, 8-aligned
  oput("\tsub.w\tsp, sp, r1\n");
  fnlab = labn;
  labn = labn + 1;
  emit_stmts(f->body);
  ol1("kL%d:\n", fnlab);                               // fall through, or b.w here
  oput("\tmov\tsp, r7\n");
  oput("\tpop\t{r7, pc}\n");
  return 0;
}

// the whole program to the file path: the header, the functions in source order, and
// the data image (cc's write_data shape; the string literals join it in Task 5)
int emit_program(char *path) {
  struct Fn *f;
  obuf = malloc(OBUFSZ);
  if (!obuf) { kwrite2("kiln: out of memory\n"); return 1; }
  opos = 0;
  labn = 0;
  ofd = open(path, 577, 420);                          // O_WRONLY|O_CREAT|O_TRUNC 0644
  if (ofd < 0) { kwrite2("kiln: cannot write "); kwrite2(path); kwrite2("\n"); return 1; }
  oput("\t.syntax unified\n\t.thumb\n\t.text\n");
  f = fnlist;
  while (f) {
    emit_fn(f);
    if (nerr) break;
    f = f->next;
  }
  oput("\t.data\n.Ldata:\n");
  oflush();
  if (close(ofd) < 0) { kwrite2("kiln: cannot write "); kwrite2(path); kwrite2("\n"); unlink(path); return 1; }
  ofd = -1;
  return nerr;
}
