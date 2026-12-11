// main.c - the kiln driver: arguments, the builtin table, and running as and ld the
// way cc's driver does (docs/architecture.md "Toolchain").
//
//   kiln [-S|-c] -o out file.kiln...
//
// Without -S every source becomes a temporary .s, then a .o (as), and ld links the
// objects into out; with -S the assembly goes to out, which is the review step: read
// the .s before its code ever runs on a board. With -c the one source (plus the
// implicit prelude, which the object never defines - its names stay undefined
// references) becomes ONE library object: emit, as, and STOP: no main is needed,
// no ld (phase 20: the app link pulls the member and resolves it against the app
// image). The temporaries live in root/tmp (build output, created here if it is
// missing) and are removed again; the process id and the source's index keep two
// kiln runs of a parallel make from colliding.

#include "kiln.h"

// The builtins: "name:number:contracts" entries, a space between them, one contract
// character per argument ('i' an int, 'S' a NUL-string borrow). The numbers are sys.h's
// the way cc's builtin string reads them; malloc and free stay out on purpose (a region
// owns allocation in Kiln, so a raw address has nowhere to live in the type system).
// Task 1 needs these two: Task 4 adds the rest of the phase-1 set, Task 5 the string
// contracts. A plain global, because the bootstrap subset has no static.
// The numbers 200/201/202/203 sit outside every number sys.h defines (its highest
// is 130): argc, arg, pool and reserve are pseudo-builtins, kiln-internal answers
// that emit.c writes by hand - the number itself never reaches blx r8. argc/arg
// need no syscall at all; pool is the table's first deliberate crack in the
// region-owns-allocation rule: emit_pool pays malloc with the raw SYS 64 the
// prologue already pays (the number is kiln's own choice, not sys.h's builtin
// space), guarded by the moved-check so it can only size the pool before anything
// is allocated. reserve is the second crack and pays nothing: growing a Buf IS
// the pool's own bump - emit_reserve moves DGROW and copies once, the exact-size
// sibling of the push ladder (known-target growth costs ~1x + one copy, not ~2x).
// sysinfo (the console size: INFO_CONSOLE answers width | height << 16) and stat
// carry sys.h's own numbers 4 and 37: plain syscalls for the editor port. stat's
// target is the uniform M discipline - an &mut borrow the driver fills with
// { size, isdir, mtime }, -1 when the path is missing. Its fit check is BYTE-
// based, the 12 bytes the syscall writes (N * elsize >= 12): an [int; 3] passes
// and so does a [byte; 12]; no driver reads the element type, only the bytes.
// exec is variadic: the contract ends in '*'s, one per optional slot - the path
// and the 1..4 argv words, all 'S': a table word is exactly a syscall path arg's
// read of bytes, so one family checks and emits both. builtin_nargs stops at the
// first '*' (the minimum), builtin_vmax counts past them (the maximum),
// builtin_contract lets a '*' repeat the last real character. No other contract
// carries a '*', so the fixed builtins read every helper exactly as before.
// The phase 19 filesystem wave adds seven plain syscalls (sys.h 38-44): unlink,
// rename, mkdir, rmdir, opendir and closedir are path and int words like the
// names above, and readdir (43) is the second builtin of stat's shape - the M
// is the LAST argument, so no count rides the stack and the kernel writes its
// fixed dirent_t: char name[64] plus three ints, 76 bytes. Its fit is checked
// at compile time like stat's 12, through the shared print in check.c.
char *builtins = "write:35:iBi open:32:Si close:33:i read:34:iMi seek:36:iii exit:0:i putchar:16:i getchar:17: kbhit:18: conctl:19:iii millis:2: sleep:3:i argc:200: arg:201:iM pool:202:i reserve:203:Mi sysinfo:4:i stat:37:SM exec:1:SS*** unlink:38:S rename:39:SS mkdir:40:S rmdir:41:S opendir:42:S readdir:43:iM closedir:44:i";

// the entry whose name is nm, or 0. An entry runs from its name to the next space.
char *bi_entry(char *nm) {
  char *p; char *q; int i; char w[NAMEMAX];
  p = builtins;
  while (*p) {
    while (*p == ' ') p = p + 1;
    if (!*p) return 0;
    q = p; i = 0;
    while (*q != 0 && *q != ':' && *q != ' ' && i < NAMEMAX - 1) { w[i] = *q; i = i + 1; q = q + 1; }
    w[i] = 0;
    if (!strcmp(w, nm)) return p;
    while (*q != 0 && *q != ' ') q = q + 1;
    p = q;
  }
  return 0;
}

// the contract string of nm (what follows "name:number:"), or 0 if it is no builtin
char *bi_contracts(char *nm) {
  char *e;
  e = bi_entry(nm);
  if (!e) return 0;
  while (*e != 0 && *e != ':') e = e + 1;
  if (*e != ':') return 0;
  e = e + 1;
  while (*e >= '0' && *e <= '9') e = e + 1;
  if (*e != ':') return 0;
  return e + 1;
}

// the syscall number (-1: no such builtin), its argument count (-1: no such builtin),
// and the contract character of argument i (0: none). The contracts are checked by
// Task 5, when strings carry their borrow type.
int builtin_num(char *nm) {
  char *e; int v;
  e = bi_entry(nm);
  if (!e) return -1;
  while (*e != 0 && *e != ':') e = e + 1;
  if (*e != ':') return -1;
  e = e + 1;
  v = 0;
  while (*e >= '0' && *e <= '9') { v = v * 10 + (*e - '0'); e = e + 1; }
  return v;
}

int builtin_nargs(char *nm) {
  char *e; int n;
  e = bi_contracts(nm);
  if (!e) return -1;
  n = 0;
  while (*e != 0 && *e != ' ' && *e != '*') { n = n + 1; e = e + 1; }   // a '*'
  return n;                          // ends the fixed part: it is the minimum
}

int builtin_var(char *nm) {          // 1 when the contract carries the '*':
  char *e;                           // the builtin is variadic
  e = bi_contracts(nm);
  if (!e) return 0;
  while (*e != 0 && *e != ' ') { if (*e == '*') return 1; e = e + 1; }
  return 0;
}

int builtin_vmax(char *nm) {         // the most arguments a variadic builtin
  char *e; int n;                    // takes: every star is one optional slot
  e = bi_contracts(nm);
  if (!e) return -1;
  n = 0;
  while (*e != 0 && *e != ' ') { n = n + 1; e = e + 1; }
  return n;
}

int builtin_contract(char *nm, int i) {
  char *e; char last; int k;
  e = bi_contracts(nm);
  if (!e) return 0;
  last = 0;
  k = 0;
  while (*e != 0 && *e != ' ' && k < i) {
    if (*e != '*') last = *e;
    k = k + 1; e = e + 1;
  }
  if (*e == '*') return last & 255;  // a '*' repeats the last real character
  if (*e == 0 || *e == ' ') return 0;
  return *e & 255;
}

// ------------------------------------------------------------------ running as and ld
// tmp_id(): the number in the temporary names. make_tmpdir(): the directory they live
// in. init_tools(argv0): where as and ld are. run_tool(name, argc, argv): a tool's exit
// status (argv[0] is its name), exactly cc's contract.
char *tmpdir;                 // where the temporaries go
char *tmppre;                 // a temporary name is tmppre + index + _ + source + ext
char *toolsdir;               // where as and ld are
char *tmpf[32]; int ntmp;     // the temporaries, removed again when kiln ends
int libmode;                  // the -c face, read by check.c and emit.c (kiln.h)
struct Sym *libboundary;      // the prelude's last static, set before the user
                              // pass: check_library refuses nothing before it
int linkarchive;              // an input named *.o or *.a: this app links an
                              // object/archive, so emit.c grows the app-side
                              // runtime face (kiln.h). The driver reads the
                              // suffix only here - handing the objects to ld
                              // is Task 6's link step

#ifdef __T2CC__
// the board: /bin/as.bin and /bin/ld.bin, run with exec, temporaries in /tmp
int tmp_id(void) { return millis(); }
int make_tmpdir(void) { mkdir("/tmp"); return 0; }      // an error means it is there already
int init_tools(char *argv0) { tmpdir = "/tmp/"; toolsdir = "/bin"; return 0; }
int run_tool(char *name, int argc, char **argv) {
  char *path; int r;
  path = malloc(strlen(name) + 14);
  sprintf(path, "%s/%s.bin", toolsdir, name);
  r = exec(path, argc, argv);
  if (r < 0) { printf("kiln: cannot run %s (%d)\n", path, r); r = 1; }
  free(path);
  return r;
}
#endif

#ifndef __T2CC__
// the PC (gcc) build: build/host/as and build/host/ld, or $T2_TOOLS, run with system().
// The temporaries go in root/tmp, the build output directory, so a kiln run from the
// repo root needs nothing installed (and no /tmp of its own).
int tmp_id(void) { return getpid(); }
int make_tmpdir(void) { mkdir(tmpdir, 0777); return 0; }        // an error means it is there
int init_tools(char *argv0) {
  char buf[1024]; int k; int j; char *sl; char *e;
  tmpdir = "root/tmp/";
  e = getenv("T2_TOOLS");
  if (e && *e) { toolsdir = e; return 0; }
  k = readlink("/proc/self/exe", buf, 1023);              // kiln itself, resolved
  if (k > 0) buf[k] = 0;
  else { strncpy(buf, argv0, 1023); buf[1023] = 0; }
  j = 0;
  while (j < 3) { sl = strrchr(buf, '/'); if (!sl) break; *sl = 0; j = j + 1; }   // <root>/build/host/kiln -> <root>
  toolsdir = malloc(strlen(buf) + 16);
  if (strrchr(buf, '/')) sprintf(toolsdir, "%s/build/host", buf);   // the binutils of this tree
  else strcpy(toolsdir, "build/host");                              // kiln called from the root
  return 0;
}
char *shquote(char *o, char *s) {
  *o = '\''; o = o + 1;
  while (*s) {
    if (*s == '\'') { strcpy(o, "'\\''"); o = o + 4; }
    else { *o = *s; o = o + 1; }
    s = s + 1;
  }
  *o = '\''; o = o + 1;
  *o = 0;
  return o;
}
int run_tool(char *name, int argc, char **argv) {
  int n; int i; int st; char *cmd; char *o; char *path;
  path = malloc(strlen(toolsdir) + strlen(name) + 2);
  sprintf(path, "%s/%s", toolsdir, name);
  n = 4 * strlen(path) + 8;
  i = 1;
  while (i < argc) { n = n + 4 * strlen(argv[i]) + 3; i = i + 1; }
  cmd = malloc(n);
  o = shquote(cmd, path);
  i = 1;
  while (i < argc) { *o = ' '; o = o + 1; o = shquote(o, argv[i]); i = i + 1; }
  fflush(stdout);
  st = system(cmd);                                   // the tool's own messages are the report
  free(cmd);
  free(path);
  if (st < 0) { printf("kiln: cannot run %s\n", toolsdir); return 1; }
  return (st >> 8) & 255;                             // the exit status of the shell's child
}
#endif

// ------------------------------------------------------------------ the driver
// the temporary files are gone again, also when a tool or a pass failed
int cleanup(void) {
  int i;
  i = 0;
  while (i < ntmp) { unlink(tmpf[i]); i = i + 1; }
  ntmp = 0;
  return 0;
}

// a temporary name for source number i (from 1): its own base name, so as's and ld's
// messages point at the source that produced them
char *newtmp(int i, char *src, char *ext) {
  char *t; char *b; char *q; int n;
  b = src; q = src;
  while (*q) { if (*q == '/') b = q + 1; q = q + 1; }
  n = strlen(b);
  if (n > 5 && !strcmp(b + n - 5, ".kiln")) n = n - 5;
  t = malloc(strlen(tmppre) + n + 24);
  sprintf(t, "%s%d.", tmppre, i);
  q = t + strlen(t);
  memcpy(q, b, n);
  q[n] = '.';
  q = q + n + 1;
  strcpy(q, ext);
  if (ntmp >= 32) { printf("kiln: too many temporary files\n"); exit(1); }
  tmpf[ntmp] = t;
  ntmp = ntmp + 1;
  return t;
}

// as -o obj src; its own message and status are the report, so kiln ends with them
int assemble(char *src, char *obj) {
  char **av; int r;
  av = malloc(5 * sizeof(char *));
  av[0] = "as"; av[1] = "-o"; av[2] = obj; av[3] = src; av[4] = 0;
  r = run_tool("as", 4, av);
  free(av);
  if (r) { cleanup(); exit(r); }
  return 0;
}

// -c without -o: NAME.kiln becomes NAME.o (cc's outfile shape: an object
// named a.bin would misname what the archive member really is)
char *objname(char *src) {
  char *t; char *b; char *q; int n;
  b = src; q = src;
  while (*q) { if (*q == '/') b = q + 1; q = q + 1; }
  n = strlen(b);
  if (n > 5 && !strcmp(b + n - 5, ".kiln")) n = n - 5;
  t = malloc(n + 3);
  memcpy(t, b, n);
  t[n] = '.'; t[n + 1] = 'o'; t[n + 2] = 0;
  return t;
}

int main(int argc, char **argv) {
  int i; int mode; int cmode; int nin; int nav; int r; int n; struct Sym *p; char **in; char **av; char *a; char *out; char *s; char *o;
  out = 0; mode = 0; cmode = 0; nin = 0; ntmp = 0; nerr = 0; needsargs = 0;
  libmode = 0; libboundary = 0; linkarchive = 0;
  amalloc_init();                       // the arena the AST is built in
  in = malloc(64 * sizeof(char *));
  i = 1;
  while (i < argc) {
    a = argv[i];
    if (!strcmp(a, "-o")) {
      if (i + 1 >= argc) { printf("kiln: -o needs an argument\n"); return 1; }
      out = argv[i + 1]; i = i + 2;
    }
    else if (!strcmp(a, "-S")) { mode = 1; i = i + 1; }
    else if (!strcmp(a, "-c")) { cmode = 1; i = i + 1; }
    else if (a[0] == '-' && a[1]) { printf("kiln: unknown option %s\n", a); return 1; }
    else {
      n = strlen(a);
      if (n > 2 && (!strcmp(a + n - 2, ".o") || !strcmp(a + n - 2, ".a"))) {
        linkarchive = 1;        // an object/archive input: not a source - it
        i = i + 1;              // sets the app-side runtime face (emit.c); the
      }                         // link itself joins the ld line in Task 6
      else {
        if (nin >= 64) { printf("kiln: too many sources\n"); return 1; }
        in[nin] = a; nin = nin + 1; i = i + 1;
      }
    }
  }
  if (!nin) { printf("usage: kiln [-S|-c] -o out file.kiln...\n"); return 1; }
  if (mode && cmode) { printf("kiln: -c and -S together: pick one (-S writes the .s, -c the .o)\n"); return 1; }
  if (nin != 1) { printf("kiln: one source file per program (no separate compilation)\n"); return 1; }
  if (!out) { if (cmode) out = objname(in[0]); else out = "a.bin"; }
  init_tools(argv[0]);
  make_tmpdir();
  tmppre = malloc(strlen(tmpdir) + 32);
  sprintf(tmppre, "%skiln%d_", tmpdir, tmp_id() & 65535);
  // the prelude: the program's implicit first source, carried in the binary as
  // prelude_img (src/kiln/prelude.kiln through tools/genprelude.py). Its error
  // lines read "prelude:LINE: ...", and one ends the whole run: this is the
  // compiler's own code, so a failure here is a compiler bug, not the user's.
  // Its functions reach the user pass through prevfns, exactly like the
  // functions of a source parsed before this one.
  srcname = "prelude";
  srcp = prelude_img;
  line = 1;
  lex();
  if (parse_program()) return 1;
  if (check_program()) return 1;
  // -c begins its rules HERE, after the prelude passed: the prelude owns
  // buf statics (pnum, wscratch) and the -c refusals must not speak for it,
  // and libboundary marks where the user source's own statics start.
  libmode = cmode;
  if (cmode) {
    p = statlist;
    while (p) { if (!p->next) libboundary = p; p = p->next; }
  }
  av = malloc((nin + 4) * sizeof(char *));
  nav = 3;
  i = 0;
  while (i < nin) {
    srcname = in[i];                    // what the error lines name
    srcp = readfile(in[i]);
    line = 1;
    lex();
    if (parse_program()) { cleanup(); return 1; }       // kerr said where and why
    if (check_program()) { cleanup(); return 1; }
    if (cmode) {
      if (check_library()) { cleanup(); return 1; }     // the -c refusals (phase 20)
      s = newtmp(i + 1, in[i], "s");                    // emit, assemble, STOP:
      if (emit_program(s)) { unlink(s); cleanup(); return 1; }   // no main needed,
      assemble(s, out);                                 // no ld: the app link
      cleanup();                                        // resolves this member
      return 0;                                         // (Task 6's driver)
    }
    if (mode) {
      if (check_main()) { cleanup(); return 1; }        // -S is the pre-board review
      if (emit_program(out)) { unlink(out); cleanup(); return 1; }   // gate: it needs a
      cleanup();                                        // main like the link does
      return 0;
    }
    s = newtmp(i + 1, in[i], "s");
    if (emit_program(s)) { unlink(s); cleanup(); return 1; }
    o = newtmp(i + 1, in[i], "o");
    assemble(s, o);
    av[nav] = o; nav = nav + 1;
    i = i + 1;
  }
  if (check_main()) { cleanup(); return 1; }          // only the program needs a main
  av[0] = "ld"; av[1] = "-o"; av[2] = out; av[nav] = 0;
  r = run_tool("ld", nav, av);
  cleanup();
  return r;
}
