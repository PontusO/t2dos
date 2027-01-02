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
//   NStr    s = the bytes (NUL terminated), val = their length; the emit pre-walk
//           assigns off = their r9 offset in .Ldata, where they stay read-only. As a
//           let's initialiser an 'in' region name rides s2 (the bytes hold s): the
//           name binds a fresh standard Buf that emit copies the literal into.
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
//           list, and so an empty block, is the null pointer. A bare literal marked
//           by check.c's borrow-parameter rule (cell val = 1) lends a header over
//           its bytes at a fn's own & parameter: the emit pre-walk assigns the site
//           a static 12-byte slot of .Ldata in the cell's off (its c chains the
//           sites), and emit_args reads the mark.
//   NLen    a = the string                                                    (Task 5)
//   NIndex  a = the string, b = the index                                     (Task 5)
//   NRegion s = the region name, a = the body list; the frame's mark slot is the
//           KMark cell linked in the function's locals (phase 2 Task 1)
//   NArrNew val = the element size (1: byte, 4: int), off = the count,
//           s = the 'in' region name, sym = its KMark cell (check resolves both)
//   NStructNew s = the struct name, s2 = the 'in' region name, a = the field
//           expressions (list cells, positional: check matches them to the def).
//           A literal is a value: let, argument and rebind positions all build it
//           through the one emit_expr path
//   NDot    a = the base (a struct name, or another NDot: a path), s = the field
//           name, val = the field's index in its struct and sym = its field Sym
//           once check has resolved it (the Sym's off is the byte offset emit reads)
//   NClone  a = the operand (an owned NVar), s = the region name (Task 4)
//   NBorrow s = the name, val = 0 for & and 1 for &mut, sym = what it borrows;
//             a = &place (Task 2): the NVar+NDot chain under the root (s/sym stay the root's)
//           (a borrow is only legal as a call argument: check.c's position rule),
//           off = 1 when a builtin's B/M position set it: the borrow then lends its
//           target's BYTES; a borrow argument to a fn's own borrow parameter lends
//           the OBJECT (a buf's header, where its length lives)
//   NAssign with no sym: b = the NIndex or NDot target, a = the value (an array
//           or field store)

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
  TLBrace, TRBrace, TLParen, TRParen, TLBrack, TRBrack, TComma, TSemi, TDot,
  TAssign, TEq, TNe, TLt, TGt, TLe, TGe, TNot, TAnd, TOr,
  TPlus, TMinus, TMul, TDiv, TPercent,
  TBitOr, TBitXor, TShl, TShr, TBitNot,
  TLet, TIf, TElse, TWhile, TBreak, TContinue, TReturn, TFn,
  TByte, TRegion, TIn, TRef, TBad };

#define NAMEMAX 256         // an identifier: 255 bytes plus its terminating NUL
#define PLACESMAX (3 * NAMEMAX + 2)   // law 5 (phase 28): place_name's cap - the
                                      // longest place a message prints (a root
                                      // and two fields); a part that does not
                                      // fit is dropped, and every buffer that
                                      // receives a place is sized to this
#define STRMAX 4096         // one string literal's bytes

// ------------------------------------------------------------------ the AST
enum { NInt = 1, NStr, NVar, NAssign, NCall, NBin, NUn, NLet, NIf, NWhile,
  NBreak, NCont, NRet, NBlock, NLen, NIndex, NRegion, NBufNew, NArrNew,
  NBorrow, NPush, NClear, NStructNew, NDot, NClone };

// the region kinds (Sym.kind): a name is a scalar, a Buf, an array of one of the
// scalar types, a struct (Sym.sdef says which), a borrowing parameter (read-only /
// writable), or an owned compound parameter. Depths: 0 is the file (program) region,
// 1 the first region block inside a function, and so on.
#define KScalar 0
#define KBuf 1            // a buf: and a parameter of this kind is a borrow parameter
                          // (& or &mut, Sym.ismut tells which: phase 2 Task 4)
#define KArrByte 2
#define KArrInt 3
#define KRef 4
#define KRefMut 5
#define KMark 6           // a region's frame slot (its bump mark): never a value
#define KStr 7            // a string literal: S/B contract positions accept it
#define KBufOwn 8         // an owned Buf parameter: the caller moves one in (Task 2)
#define KStruct 9         // a struct value, owned name or parameter: Sym.sdef says which
#define KStructB 10       // a borrowed struct parameter (kind + ismut rule like KBuf's)
#define KConst 11         // a file-scope const: the name is folded to its literal by
                          // check.c's NVar arm, so this kind lives only in the static
                          // table - never in an expression, and never in emit.c
#define KArrStruct 11     // an array of structs (phase 7 Task 3 binds it). The number
                          // deliberately collides with KConst's: a KConst lives only
                          // in the static table, this kind only in region bindings,
                          // and the collision stays safe because EVERY KConst reader
                          // discriminates past the kind: check.c's fold and its store
                          // guard read the Sym's isconst flag (only parse_const
                          // stamps it), and parse.c's readers plus late_static run
                          // on stat_find's or statlist's answer, which never holds a
                          // region binding. A new KConst reader must guard likewise.

// the runtime words every emitted program starts reserving in .Ldata, and the size
// of the malloc'd pool main hands the bump allocator (exhaustion is fatal, v1).
// The pool runs from two cursors: DCUR is the region bump, climbing from the bottom
// and rewound when a region closes; DGROW is the grow cursor, falling from the top
// and never rewound: a growth block a Buf took over lives until the program ends,
// so it outlives every region, and the cursors meeting is exhaustion.
#define DCUR 0
#define DGROW 4
#define POOL (1 << 20)

struct Sym { char *name; int off; int isparam; int isstatic; int kind; int depth;
             int rgen;                  // review-fix F1: the IDENTITY of the
                                        // region this name was born in (the
                                        // open-region generation; 0: none)
             int size;                  // an array's element count (bounds checks)
             int span;                  // a static: the bytes its .Ldata area takes
             int used;                  // a static: a marked body named it (emit.c's
                                        // mark walk sets it, stat_compact packs on it)
             int ismut;                 // a &mut parameter: 1 (a & parameter: 0)
             int isconst;               // a KConst: THE KConst test. Kind 11 doubles
                                        // as KArrStruct (kiln.h), so kind alone lies
                                        // once Task 3 binds struct arrays; only
                                        // parse_const stamps this
             int closed;                // a binding whose block closed: frees the name
                                        // for reuse, never the slot
             unsigned char esc;         // phase 23 Task 2: the escape flag. check.c
                                        // sets it for every compound slot, every
                                        // &name root and every B/S/M-marked name;
                                        // emit.c sets it at the ESCAPING sites of
                                        // docs/NOTES-phase23.md's census. At a
                                        // function's close emit.c splices one
                                        // "@prom <off> <p|l>" channel line per
                                        // SCALAR slot with esc == 0 (speed face
                                        // only; optk.c strips the lines and reads
                                        // the flags: an absent slot is refused)
             int val;                   // a KConst: the value its fold computed
             int line;                  // a KConst: the line of its definition
             struct SDef *sdef;         // a struct-typed name (or a struct field): which struct
                                        // (parse resolves)
             struct Node *pend;         // a KConst whose fold stopped on a name that was
                                        // no const yet: that NVar, the use's line and all
                                        // (check.c judges it once the file is complete)
             struct Sym *next; };
// a declared struct (parse.c keeps them all in deflist, source order): the fields
// ride a plain Sym list (their names are scoped to the struct). The layout is the
// fields' byte sizes summed in declaration order: a scalar field is 4 bytes, a
// nested one its own struct's size (SDef.size, computed at the closing brace; the
// field Syms carry the running byte offsets). Word-granular: every old flat
// struct's numbers still read 4*i / 4*nfields.
struct SDef { char *name; struct Sym *fields; int nfields; int size; struct SDef *next; };
// the declared return type of a fn (phase 8 law 1, parsed by parse_program, read
// by check.c's NRet arm). RETUnit is the omitted ->: today's default, where a
// bare return; stays legal. RETInt and RETUnit judge return expr; alike.
// RETStruct's retsdef names the struct whose VALUE the call will deliver (the
// sret mechanism is Task 2: the checker placeholder-refuses its returns);
// RETBorrow's retsdef names the struct a returned &name must borrow. Phase 11
// gives RETBorrow a second flavour: -> &buf records RETBorrow with retstruct
// == 0, the zero word itself the marker (the audit's one NULL site is the
// mismatch arm's f->retstruct->name, which the zero test now walks around).
// RETBuf (phase 9 law 1) carries no retsdef: the fn builds a Buf in the
// caller's region and hands the header over on the sret plumbing's words.
#define RETUnit 0
#define RETInt 1
#define RETByte 2
#define RETStruct 3
#define RETBorrow 4
#define RETBuf 5
// off: an NStr's byte offset in the .Ldata image, or a static's slot offset (its
// own field, so no int ever travels through a struct Node *). a, b, c: the children
// by kind (see the AST note). tk/td: the check pass's kind/depth answers for an
// expression (expr_kind/expr_depth compute them once, emit and later rules read).
struct Node { int kind; int line; int val; int off; int tk; int td; int field;
              // field: 1 on an NDot whose terminal Sym is a STRUCT FIELD (the
              // check pass stamps it as it resolves the Sym; parse.c's statement
              // readers build bare NVar bases that the NDot arm completes, so a
              // place the checker walked always says so). The place readers of
              // phase 10 - is_buf_place, the move and lend rules - read this
              // first: a call-shaped node never carries it.
              char *s; char *s2; struct Node *a; struct Node *b; struct Node *c;
              struct Sym *sym; };   // one member per declaration on purpose: the
                                    // bootstrapped cc types only the first name of
                                    // a comma-chained pointer declaration
struct Fn { char *name; struct Sym *params; struct Sym *locals; struct Node *body;
            int nlocals; int frame; int marked;
            int isextern;            // phase 20: an extern fn declaration - the
                                     // signature with no body (body stays 0). The
                                     // call path resolves calls to it like a defined
                                     // fn's; emit never defines it (t3 emits calls)
            int ret;               // the declared return kind (RET*, phase 8 law 1)
            struct SDef *retstruct;// its struct for RETStruct/RETBorrow, else 0
            int retmut;            // phase 15: the arrow is -> &mut, so the borrow
                                   // return hands back WRITE rights (the RETBorrow
                                   // flavour: rights, not kind - fn_find exports it
                                   // to callers exactly as retstruct is)
            int line;              // the line of the fn word: the one a law that
                                   // judges the whole fn reports at
            struct Fn *next; };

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
extern int numbad;                    // TInt: the literal is past int's reach and
                                      // is not the INT_MIN idiom (lex sets, parse refuses)
extern int strbad;                    // TStr: more bytes than a literal can hold
extern int idbad;                     // TBad: an identifier exceeded NAMEMAX - 1
extern struct Fn *fnlist;             // parse.c: this source's functions, source order
extern struct Fn *prevfns;            // the functions of the sources before it
extern struct Sym *statlist;          // parse.c: file-scope names (statics), in order
extern int statoff;                   // parse.c: bytes of .Ldata the statics use
extern int curdepth;                  // parse.c: the region depth being read (0 = file)
extern struct SDef *deflist;          // parse.c: the declared structs, source order
extern char prelude_img[];            // prelude_img.c: src/kiln/prelude.kiln as
                                      // bytes (tools/genprelude.py generates it,
                                      // and the driver lexes it as the first source)

// check.c: the error count (kerr prints and counts it)
extern int nerr;
extern int mainseen;
extern int libmode;                 // main.c: the driver runs in -c library
                                    // mode: check.c speaks its two refusal
                                    // sentences, emit.c stamps no entry glue
                                    // and aims every own-.Ldata reference at
                                    // a relocation instead of a baked offset
extern struct Sym *libboundary;     // main.c: the last file-scope name of the
                                    // prelude (0: the prelude has none) - the
                                    // -c refusal walk starts after it, so the
                                    // prelude's own statics never speak
extern int linkarchive;             // main.c: an input path ended in .o/.a, so
                                    // this app links an object/archive: emit.c
                                    // force-marks the WHOLE prelude (members
                                    // call its fns by name) and exports the
                                    // argv save slots as kargc/kargv. Flag off
                                    // (every plain compile) emits as ever
extern int optO;                    // main.c: kiln -O or -Os (phase 21): emit.c
                                    // diverts its buffered writer into a growable
                                    // capture instead of the fd, opt_pass (optk.c)
                                    // sees the whole text at emit_program's tail,
                                    // and the answer is what reaches the file. Flag
                                    // off, every byte path is exactly the code -O
                                    // first saw. Phase 23: both optimized faces set
                                    // it; optSpeed tells them apart
extern int optSpeed;                // main.c: set by -O only, not by -Os (phase 23
                                    // flag axes): the speed-leaning optk rules ride
                                    // it, the co-aligned rules run on both faces.
                                    // The speed set is empty at the split, so -O
                                    // and -Os emit byte-identically (optk.c)
extern int optolen;                 // optk.c: the byte length of opt_pass's answer
                                    // (the capture's length while no rule is wired)
extern int needsargs;               // a call named argc or arg: a NAMING gate, not
                                    // the mark walk's reachability - a defined-but-
                                    // unreached caller still pays the two words
                                    // (appending, so R1-safe): emit saves
                                    // argc/argv into two appended .Ldata words only
                                    // when a program names them (R1: the programs
                                    // that do not keep today's image byte for byte)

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
struct Sym *stat_find(char *nm);      // a file-scope name, or 0
struct SDef *def_find(char *nm);      // a declared struct, or 0 (declare-before-use)
struct Sym *field_find(struct SDef *d, char *nm);   // a field name, or 0
int def_owns(struct SDef *d);         // phase 10: does this struct own a Buf -
                                      // a KBuf field, or a nested struct whose
                                      // def owns (transitive: parse.c, and the
                                      // element def of a struct array)
int sym_count(struct Sym *s);
struct Node *list_tail(struct Node *l);
// check.c
int kerr(int ln, char *msg);
int expr_kind(struct Node *nd);         // check.c: the K* of an expression (its nd->tk)
int expr_depth(struct Node *nd);        // and the region depth it lives at (nd->td)
int check_program(void);
int check_main(void);
int check_library(void);                // check.c: the -c refusals (phase 20) -
                                        // a library may not allocate for itself
struct Fn *fn_find(char *nm);
struct Fn *sret_call(struct Node *nd);  // the RETStruct/RETBuf fn a call names
                                        // (check.c: the binding law's subject, emit.c)
struct Fn *borrow_call(struct Node *nd);// the RETBorrow fn a call names (phase 14;
                                        // beside sret_call, never widening it)
int arg_count(struct Node *a);
int is_arr_struct(struct Sym *s);       // a struct-array Sym (not the kind-11
                                        // KConst that shares its number)
int is_buf_place(struct Node *nd);      // a place whose terminal Sym is a KBuf
                                        // field (check.c): phase 10's split /
                                        // lend / stub key, read after the walk
void place_name(char *out, struct Node *nd);  // the place as its writer spelled
                                        // it (check.c): the lend-law wording
// emit.c: the .s goes to the file path, which emit opens, writes and closes itself (a
// FILE has no type in the subset the compiler is written in, so it takes a name)
int emit_program(char *path);
int emit_expr(struct Node *e);
int emit_stmt(struct Node *st);
int emit_stmts(struct Node *l);
int edie(char *msg);             // the emit-time refusals (law 9): print, count
                                 // one error, return - never exit, so main's
                                 // unlink + cleanup run (the slot_ok guard
                                 // below var_addr needs this by name)
int emit_assign(struct Node *nd);
int emit_call(struct Node *c);
int emit_args(struct Node *a);
int emit_region(struct Node *nd);
int unwind_pending(int to);           // phase 12: is a region open at the return?
                                      // the ONE predicate emit_unwind and the
                                      // deep-adoption leg share (never a second,
                                      // slightly different test)
int var_base(int rd, struct Sym *s);
int emit_bounds(int ln, int n);       // trap when r0 (an index) is not below n
int str_addr(int off);
void *domalloc(int n);              // main.c: fatal allocation helper for all compiler passes
// main.c: builtins is "name:number:contracts" entries in one string, one contract
// character per argument: 'i' an int, 'S' a string literal or a live Buf name
// (the bytes a syscall or an exec table slot reads), 'B' a string, borrow or
// Buf name, 'M' a &mut borrow, a trailing '*' a variadic repeat
// (the fixed part counts to the minimum, builtin_vmax counts past the stars).
int builtin_num(char *nm);
int builtin_nargs(char *nm);
int builtin_contract(char *nm, int i);
int builtin_var(char *nm);
int builtin_vmax(char *nm);
// optk.c (phase 21): the -O pass over the captured assembly - text in (no NUL
// guaranteed), its answer out, optolen the answer's byte length (v0: the text
// unchanged). emit_program calls it at its tail when optO and writes only the
// answer to the fd
char *opt_pass(char *text, int len);
// optk.c (phase 23 Task 2): the @prom side channel. 1 when window win's channel
// flagged the slot at r7 frame offset off (froff's spelling: negative below r7)
// as a promotable candidate; a slot the channel does not name is esc=1, refused
// by default. build_lines recognizes, records and DROPS every "@prom " line, so
// no @ byte ever reaches opt_pass's answer, the assembler or a -S file
int prom_flag(int win, int off);
