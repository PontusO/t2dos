// kiln.h - the Kiln compiler: what the compiler's own files share.
//
// Files: state.c (globals, the arena, reading a source file), lex.c (the lexer),
// parse.c (the whole file to an AST), check.c (names, arity, the kerr error line),
// emit.c (the .s in the dialect src/assembler/as.c reads), main.c (the driver:
// arguments, the builtin table, running as and ld).
//
// Written in the subset the committed cc compiles, so the toolchain still builds
// itself (docs/architecture.md "Bootstrap rule"): plain globals only (no static, so
// names are globally unique), every function returns int, no const, unsigned, float,
// do-while, goto, sizeof of an expression, struct assignment or function pointers.
// Each file includes this header exactly once (cc has no include guards); a global is
// defined in the file that owns it and extern here, and every function has its
// prototype here. The gcc build reads the same declarations through the includes
// below; cc ignores those lines and maps the library calls onto its syscall builtins.
//
// The AST, shared with the later phase-1 tasks: add kinds and fields, never rename
// these. A statement list and a call's argument list are both chains of NBlock list
// cells (the element in a, the next cell in b), so a list cell never doubles as an
// operand node. A block statement splices its cells into the list that holds it: a
// block is a list, its only runtime effect is the order of its statements, and a
// nested block's names are already resolved by the parser that read it.
//
//   NInt    val = the number
//   NStr    s = the bytes (NUL terminated), val = their length. When literals land in
//           .data (Task 5) emit rewrites val to the r9 offset of its .LK label.
//   NVar    s = the name, sym = its Sym once resolved (0: still unresolved)
//   NAssign sym = the target, a = the value                                   (Task 2)
//   NCall   s = the callee name, a = its argument list (NBlock cells, 0: no argument)
//   NBin    a, b = the operands, val = the operator token                     (Task 2)
//   NUn     a = the operand, val = the operator token                         (Task 2)
//   NLet    sym = the new local, a = its initializer                          (Task 2)
//   NIf     a = the condition, b = the then list, c = the else list (0: none) (Task 3)
//   NWhile  a = the condition, b = the body list                              (Task 3)
//   NBreak  NCont  loop targets: emit fills in what to branch to              (Task 3)
//   NRet    a = the value, 0: return with no value
//   NBlock  a list cell: a = its element, b = the next cell (0: the end). The empty
//           list, and so an empty block, is the null pointer.
//   NLen    a = the string                                                    (Task 5)
//   NIndex  a = the string, b = the index                                     (Task 5)

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>       // the gcc build: mkdir for the temporary files

// ------------------------------------------------------------------ tokens (lex.c)
// '#' starts a comment to the end of line, which is how a case file's "## expect:"
// header reads as a comment. There is no arrow or type token: "fn main() -> int"
// lexes as TFn TId ( ) TMinus TGt TId and parse skips the return type (a later phase
// can add TArrow and the type keywords; nothing here has to be renamed for that).
enum { TEOF = 0, TInt, TStr, TId,
  TLBrace, TRBrace, TLParen, TRParen, TLBrack, TRBrack, TComma, TSemi,
  TAssign, TEq, TNe, TLt, TGt, TLe, TGe, TNot, TAnd, TOr,
  TPlus, TMinus, TMul, TDiv, TPercent,
  TLet, TIf, TElse, TWhile, TBreak, TContinue, TReturn, TFn, TBad };

#define NAMEMAX 256         // an identifier (longer ones are cut)
#define STRMAX 4096         // one string literal's bytes

// ------------------------------------------------------------------ the AST
enum { NInt = 1, NStr, NVar, NAssign, NCall, NBin, NUn, NLet, NIf, NWhile,
  NBreak, NCont, NRet, NBlock, NLen, NIndex };

struct Sym { char *name; int off; int isparam; struct Sym *next; };
// off: an NStr's byte offset in the .Ldata image (its own field, so no int ever
// travels through a struct Node *). a, b, c: the children by kind (see the AST note)
struct Node { int kind; int line; int val; int off; char *s; struct Node *a, *b, *c; struct Sym *sym; };
struct Fn { char *name; struct Sym *params; struct Sym *locals; struct Node *body;
            int nlocals; int frame; struct Fn *next; };

// ------------------------------------------------------------------ globals
// state.c: the arena the AST lives in (a malloc'd block: a static array of that size
// would inflate every .bin's data image), the source cursor and the token it reads.
extern char *arena;
extern int apos;
extern int asize;
extern char *srcname;                 // the source being compiled, in the error line
extern int line;                      // its line counter, kept by lex
extern char *srcp;                    // the cursor into the source
extern int tok;                       // the token lex read
extern int tkline;                    // the line tok started on
extern int num;                       // TInt: its value
extern char name[NAMEMAX];            // TId: its text
extern char str[STRMAX];              // TStr: its bytes (NUL terminated after slen)
extern int slen;                      // TStr: their length
extern struct Fn *fnlist;             // parse.c: this source's functions, source order
extern struct Fn *prevfns;            // the functions of the sources before it

// check.c: the error count (kerr prints and counts it)
extern int nerr;
extern int mainseen;

// ------------------------------------------------------------------ prototypes
// state.c
int amalloc_init(void);
char *amalloc(int n);
char *readfile(char *path);
int kwrite2(char *s);
// lex.c
int lex(void);
int kw_tok(char *w);
int id_start(int c);
int id_char(int c);
char *tok_name(int t);
// parse.c (its name table and list cells are shared: check and emit read what it built)
int parse_program(void);
char *nsave(char *s);
char *ssave(char *s, int n);
struct Node *nnew(int kind);
struct Sym *sym_link(struct Sym *head, char *nm, int off, int isparam);
struct Sym *sym_find(struct Fn *f, char *nm);
int sym_count(struct Sym *s);
struct Node *list_tail(struct Node *l);
// check.c
int kerr(int ln, char *msg);
int check_program(void);
int check_main(void);
struct Fn *fn_find(char *nm);
int arg_count(struct Node *a);
// emit.c: the .s goes to the file path, which emit opens, writes and closes itself (a
// FILE has no type in the subset the compiler is written in, so it takes a name)
int emit_program(char *path);
int emit_expr(struct Node *e);
int emit_stmt(struct Node *st);
int emit_stmts(struct Node *l);
int emit_assign(struct Node *nd);
int emit_call(struct Node *c);
int emit_args(struct Node *a);
int str_addr(int off);
// main.c: builtins is "name:number:contracts" entries in one string, one contract
// character per argument: 'i' an int, 'S' a NUL-string borrow (Task 5 checks those).
int builtin_num(char *nm);
int builtin_nargs(char *nm);
int builtin_contract(char *nm, int i);
