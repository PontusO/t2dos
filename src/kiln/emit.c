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
char *ocap; int oclen; int occap;  // the -O capture: oflush appends [obuf, opos)
                                  // here instead of writing, opt_pass reads it at
                                  // emit_program's tail (kiln.h's optO). The
                                  // buffer doubles its capacity malloc-and-copy
                                  // style (kiln has no realloc; state.c's readfile
                                  // is the in-house pattern), and byte oclen is
                                  // kept NUL-terminated as a reader's convenience
int fnlaboff;                     // emit_fn: the capture offset right after the
                                  // current function's NAME: line - the byte the
                                  // @prom channel splices at (phase 23 Task 2);
                                  // 0 (unused) unless the capture is live
int labn;                         // the next kL label number
int fnlab;                        // the current function's epilogue label
struct Fn *ecurf;                 // the function being emitted (its parameter count)
int emret;                        // inside a -> & return route (phase 14 law 7): the
                                  // returned borrow's word travels the HEADER (buf)
                                  // or base (struct) - the NBorrow arm's two #8 loads
                                  // gate on this, every lend keeps them
char b27tf[4096];                 // rule 19's stamp ledger: one "# KOPTFIRE 19
                                  // <fn> <base> stride <s> step <k>" line per cursor
int b27tfl;                       // line per firing, appended after opt_pass's answer
                                  // (never oput into the capture: a bare comment in
                                  // the text reads L_UNK to optk, the hunk counts it
                                  // a possible call, and promote flips slots the
                                  // firing has no right to flip - measured, NOTES)

// ------------------------------------------------------------------ the output
// the capture, live only when optO: start it fresh (emit_program runs once per
// compile, but the reset keeps the state honest)
int ocap_init(void) {
  b27tfl = 0;                     // the rule 19 stamp ledger starts fresh too
  occap = 16384;
  ocap = malloc(occap);
  if (!ocap) { kwrite2("kiln: out of memory\n"); return 1; }   // law 9: the caller
  oclen = 0;                                                   // stops the compile
  ocap[0] = 0;
  return 0;
}

// append n bytes, doubling the capacity when they do not fit (one spare byte
// past oclen always holds, so the text is NUL-terminated for the readers)
int ocap_add(char *s, int n) {
  char *big; int need;
  if (n <= 0) return 0;
  if (oclen + n + 1 > occap) {
    need = occap;                             // the doubled size is committed only
    while (oclen + n + 1 > need) need = need * 2;   // with the new buffer: a failed
    big = malloc(need);                       // law 9 keeps the old capture, and
    if (!big) {                               // occap must not outrun what is
      kwrite2("kiln: out of memory\n");       // really allocated behind it
      nerr = nerr + 1;
      return 1;
    }
    memcpy(big, ocap, oclen);
    free(ocap);
    ocap = big;
    occap = need;
  }
  memcpy(ocap + oclen, s, n);
  oclen = oclen + n;
  ocap[oclen] = 0;
  return 0;
}

// splice n bytes into the capture at offset at, shifting [at, oclen) right by
// n: the @prom channel's ride (phase 23 Task 2). The growth is ocap_add's
// doubling; the tail walk moves BACKWARDS so the overlapping shift needs no
// memmove (neither cc's builtin list nor the kernel spells one). The channel
// splices once per function, at that function's recorded NAME:-line end, so
// every later splice point (recorded after this one ran) is already shifted.
int ocap_insert(int at, char *s, int n) {
  char *big; int i; int need;
  if (n <= 0 || at < 0 || at > oclen) return 0;
  need = occap;                               // same law 9 rule as ocap_add: the
  while (oclen + n + 1 > need) need = need * 2;   // bigger occap rides in only
  if (oclen + n + 1 > occap) {                // with the buffer that holds it
    big = malloc(need);
    if (!big) {
      kwrite2("kiln: out of memory\n");
      nerr = nerr + 1;
      return 1;
    }
    memcpy(big, ocap, oclen);
    free(ocap);
    ocap = big;
    occap = need;
  }
  i = oclen - at;
  while (i > 0) { ocap[at + n + i - 1] = ocap[at + i - 1]; i = i - 1; }
  memcpy(ocap + at, s, n);
  oclen = oclen + n;
  ocap[oclen] = 0;
  return 0;
}

// KOPT_TRACE=1 (phase 23 Task 2): the slot-census trace probe, PC build only
// (the board has no environment). Cached: kiln is short lived, one probe per
// run is the whole story. The optk firings' #ifdef KOPT_TRACE face stays the
// compile-time knob it is; this one grades the RUNTIME fixture.
int promtrace;
#ifdef __T2CC__
int prom_trace_on(void) {
  return 0;                       // the board build: no getenv, no trace
}
#endif
#ifndef __T2CC__
int prom_trace_on(void) {
  char *e;
  if (promtrace) return promtrace == 2;
  e = getenv("KOPT_TRACE");
  if (e && e[0] == '1') promtrace = 2; else promtrace = 1;
  return promtrace == 2;
}
#endif

// the function-close channel (phase 23 Task 2; grammar pinned byte-for-byte in
// docs/NOTES-phase23.md): one "@prom <off> <p|l|c>" line per SCALAR slot the
// escape census left clean (esc == 0, not a static), spliced into the capture
// right after this function's NAME: line. <off> is the signed r7 frame offset
// exactly as optk's froff reads it from the TEXT: -(4*(off+1)) for a local's
// subw, 8 + extra + 4*(nparams-1-off) for a parameter's addw (extra 4 below a
// -> Point / -> buf return's hidden destination word) - var_addr's own math.
// A slot with no line means esc == 1: optk refuses it by default. Task 2 adds
// the third flag letter: c = rule-19 cursor slot (an ordinary candidate plus
// the law 10 admission, see emit_prom's locals walk). Both -O faces
// since phase 33 (promote shrinks the code, so -Os takes it too; the c letter
// still shows up under -O only, rule 19 stays speed-only): plain answers as
// if none of this existed. With
// KOPT_TRACE=1 the same walk prints the full slot census - every parameter and
// local, both esc faces - to STDERR, never into the assembly.
int emit_prom(struct Fn *f) {
  struct Sym *s; int np; int extra; int trace; int cnt; int n; int off; int k;
  char *buf; char *p; char line[NAMEMAX + 64];
  trace = prom_trace_on();
  np = sym_count(f->params);
  extra = 0;
  if (f->ret == RETStruct || f->ret == RETBuf) extra = 4;   // var_addr's shift
  cnt = np + sym_count(f->locals);
  buf = malloc(cnt * 32 + 16);          // one channel line: "@prom " plus a
  if (!buf) {                           // law 9: counted, no exit (the channel
    kwrite2("kiln: out of memory\n");   // is skipped and the compile ends
    nerr = nerr + 1;                    // nonzero)
    return 1;
  }                                     // signed word, 2, \n
  n = 0; p = buf;
  s = f->params;
  while (s) {
    off = 8 + extra + 4 * (np - 1 - s->off);
    if (trace) { sprintf(line, "prom %s off=%d p esc=%d\n", s->name, off, s->esc); kwrite2(line); }
    if (s->kind == KScalar && !s->esc && !s->isstatic) {
      sprintf(line, "@prom %d p\n", off);
      k = strlen(line);
      memcpy(p, line, k); p = p + k; n = n + k;
    }
    s = s->next;
  }
  s = f->locals;
  while (s) {
    off = -4 * (s->off + 1);
    if (trace) { sprintf(line, "prom %s off=%d l esc=%d\n", s->name, off, s->esc); kwrite2(line); }
    if (s->kind == KScalar && !s->esc && !s->isstatic) {
      // Task 2 (law 10): a rule-19 cursor slot rides the channel flagged 'c'
      // (the grammar's third flag letter): same candidacy, plus the promote
      // law's cursor admission (its weights may compete even though a hot
      // scan spans no call, the economy law optk's calllive mirrors). Only
      // b27_scan mints @19c names, so this is spelling for those slots and
      // for nothing else; the census line above keeps its p|l shape.
      if (s->name[0] == '@' && s->name[1] == '1' && s->name[2] == '9'
          && s->name[3] == 'c')
        sprintf(line, "@prom %d c\n", off);
      else
        sprintf(line, "@prom %d l\n", off);
      k = strlen(line);
      memcpy(p, line, k); p = p + k; n = n + k;
    }
    s = s->next;
  }
  ocap_insert(fnlaboff, buf, n);
  free(buf);
  return 0;
}

int oflush(void) {
  if (opos > 0) {
    if (optO) { ocap_add(obuf, opos); opos = 0; return 0; }
    if (write(ofd, obuf, opos) != opos) {           // law 9: count the error and
      kwrite2("kiln: cannot write the assembly\n"); // return - main unlinks the
      opos = 0;                                     // output and cleans its temps
      nerr = nerr + 1;
      return 1;
    }
    opos = 0;
  }
  return 0;
}

int oput(char *s) {
  int n;
  n = strlen(s);
  if (n >= OBUFSZ) {                        // a line bigger than the buffer: straight out
    oflush();
    if (optO) { ocap_add(s, n); return 0; }
    if (write(ofd, s, n) != n) {            // law 9: the same counted error, no exit
      kwrite2("kiln: cannot write the assembly\n");
      nerr = nerr + 1;
      return 1;
    }
    return 0;
  }
  if (opos + n > OBUFSZ) oflush();
  memcpy(obuf + opos, s, n);
  opos = opos + n;
  return 0;
}

// the line builders: sprintf into a line buffer (the subset the compiler is written in
// has no user variadic functions, so the shapes are spelled out one by one)
int ol1(char *f, int a) { char b[192]; sprintf(b, f, a); return oput(b); }
int ol2(char *f, int a, int b) { char t[224]; sprintf(t, f, a, b); return oput(t); }
int ols(char *f, char *a) { char b[NAMEMAX + 128]; sprintf(b, f, a); return oput(b); }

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

// -c mode (phase 20): the member's data lands after whatever was linked before
// it, so an own-.Ldata reference cannot bake its offset - it rides a relocation
// instead, cc's dlong shape (src/compiler/emit.c:126-142): the movw #:lower16:
// / movt #:upper16: pair, then r9 folded in. ld resolves the pair against the
// object's own .data to its linked data base + off (ld.c:9; the probe and the
// resolved-value check are in docs/NOTES-phase20.md).
int r9_dloc(int rd, int off) {
  ol2("\tmovw\tr%d, #:lower16:.Ldata+%d\n", rd, off);
  ol2("\tmovt\tr%d, #:upper16:.Ldata+%d\n", rd, off);
  return ol2("\tadds\tr%d, r9, r%d\n", rd, rd);
}

// an app-PROVIDED data symbol (the argv slots kargc/kargv): the same pair,
// aimed at a name this object leaves undefined - the link either resolves it
// from the app image (Task 5 defines the symbols with the preamble) or ld
// refuses loudly. The library's argv glue could not bake an offset anyway:
// the save words sit after layout-dependent areas, not at an architectural
// r9 offset (kiln.h's DCUR/DGROW are the only ones that are).
int r9_sym(int rd, char *sym) {
  char b[NAMEMAX + 64];
  sprintf(b, "\tmovw\tr%d, #:lower16:%s\n", rd, sym);
  oput(b);
  sprintf(b, "\tmovt\tr%d, #:upper16:%s\n", rd, sym);
  oput(b);
  return ol2("\tadds\tr%d, r9, r%d\n", rd, rd);
}

// r9 + off in rd: addw reaches 12 bits, so a .Ldata offset past 4095 - a program
// with more than 4 KB of statics - rides the same far shape as the literal slots
// (str_addr, emit_lit_hdr): the immediate in rd, then r9 folded in. Past 4 KB the
// only budget is the image itself. In -c mode every reference BUT the two
// architectural pool cursors (DCUR/DGROW stay baked: they name the APP image's
// pool at r9+0/r9+4, which is the point of letting a member push) rides r9_dloc.
int r9_addr(int rd, int off) {
  if (libmode && off > DGROW) return r9_dloc(rd, off);
  if (off < 4096) return ol2("\taddw\tr%d, r9, #%d\n", rd, off);
  imm(rd, off);
  return ol2("\tadds\tr%d, r9, r%d\n", rd, rd);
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
  return "this";                                      // (every node kind has a
}                                                     // generator or a parser error)

// a node with no code generator yet is an error, never wrong code
int notyet(struct Node *nd) {
  char m[192];
  sprintf(m, "cannot compile %s yet", node_name(nd->kind));
  return kerr(nd->line, m);
}

// ------------------------------------------------------------------ expressions
// (the prototypes are in kiln.h: these functions call each other in a ring)

// subw r7 reaches 4095 and no further (law 8): a slot deeper in the frame than
// that cannot be addressed by one instruction, so kiln refuses the function by
// name instead of emitting a line that dies inside as - on a temp file that is
// gone before anyone can read it. The same refusal family as the >= 32 lengths
// and >= 64 regions tables. Every subw r7 site that takes a Sym or region
// offset checks here first; edie counts the error, so the statement and fn
// loops stop and main leaves no corpse (law 9's path). A parameter has the
// same reach on the way up, so var_addr checks its addw itself.
int slot_ok(int off) {
  if (4 * (off + 1) > 4095) return edie("kiln: too many locals in one function\n");
  return 0;
}

// the address of a name in rd (cc's shapes: a local below r7, a parameter above it.
// The caller pushed the arguments left to right, so the last parameter is the
// shallowest: 8 + 4*(nparams-1-off), counting r7's own saved r7 and lr)
int var_addr(int rd, struct Sym *s) {
  int extra, imm;
  if (s->isstatic) return r9_addr(rd, s->off);                       // .Ldata slot
  extra = 0;                       // a -> Point fn took one hidden word more: the
  if (s->isparam && ecurf          // destination; phase 9: so does a -> buf fn,
      && (ecurf->ret == RETStruct || ecurf->ret == RETBuf)) extra = 4;
  // Law 8 again, on the way up: addw reaches 4095 and no further either, so a
  // function with ~1018 params puts its first one out of reach. Name the limit
  // instead of emitting a line that dies inside as (the slot_ok family above).
  // The 20 is room for promote (optk.c): each of its five pool registers that
  // a function saves in the prologue moves the params 4 bytes further from r7,
  // after this check has run. Held back in every mode, so a program compiles
  // or refuses the same way plain, -O and -Os.
  if (s->isparam) {
    imm = 8 + extra + 4 * (sym_count(ecurf->params) - 1 - s->off);
    if (imm + 20 > 4095) return edie("kiln: too many parameters in one function\n");
    return ol2("\taddw\tr%d, r7, #%d\n", rd, imm);
  }
  if (slot_ok(s->off)) return 1;   // law 8: the frame's far edge
  return ol2("\tsubw\tr%d, r7, #%d\n", rd, 4 * (s->off + 1));
}

// the base address of a compound name (the one path every array access takes): a
// local's frame slot holds the address the region gave it; a static's .Ldata slot
// will hold the one main gave it (Task 3's static bufs).
int var_base(int rd, struct Sym *s) {
  if (s->isstatic) return r9_addr(rd, s->off);
  if (optO && !s->isparam && 4 * (s->off + 1) <= 252) {   // phase 30: one load, no address
    if (slot_ok(s->off)) return 1;                        // formed first (as emit_assign's
    return ol2("\tldr\tr%d, [r7, #-%d]\n", rd, 4 * (s->off + 1));   // direct store)
  }
  var_addr(rd, s);
  return ol2("\tldr\tr%d, [r%d]\n", rd, rd);
}

// sym = the value, and the value stays in r0 (cc's store shape: the address goes
// under the value, which is evaluated after it)
// the region bump: take sz bytes off the cursor (8-aligned, so ints stay aligned),
// fatal OOM past the end, zero the new block, and leave the base in r0.
int emit_bump(int sz) {
  int lok;
  sz = (sz + 7) & ~7;
  lok = labn;
  labn = labn + 1;
  ol1("\taddw\tr0, r9, #%d\n", DCUR);
  oput("\tldr\tr0, [r0]\n");                    // addr = cursor
  imm2(1, sz);
  oput("\tadds\tr2, r0, r1\n");                 // new cursor
  ol1("\taddw\tr3, r9, #%d\n", DGROW);
  oput("\tldr\tr3, [r3]\n");
  oput("\tcmp\tr2, r3\n");
  ol1("\tbls.w\tkL%d\n", lok);                  // new cursor <= grow cursor still fits
  ol1("\tb.w\tkL%d\n", get_oom());
  ol1("kL%d:\n", lok);
  ol1("\taddw\tr3, r9, #%d\n", DCUR);
  oput("\tstr\tr2, [r3]\n");                    // cursor = new cursor
  oput("\tmov\tr1, r0\n");                      // zero-fill [addr, new): a region can
  imm(3, 0);                                     // be re-entered after an unwind
  lok = labn;                                    // rewound the cursor over these
  labn = labn + 2;                               // bytes, so fresh ones are filled
  ol1("kL%d:\n", lok);
  oput("\tcmp\tr1, r2\n");
  ol1("\tbhs.w\tkL%d\n", lok + 1);
  oput("\tstr\tr3, [r1]\n");
  oput("\tadd\tr1, #4\n");
  ol1("\tb.w\tkL%d\n", lok);
  ol1("kL%d:\n", lok + 1);
  return 0;
}

// ---------------------------------------------------------------- value returns
// (phase 8 Task 2: the machinery behind `-> Point`. The caller pushes the
// destination as the LAST stack word, so it is [r7,#8] at entry — the callee's
// prologue parks that word one slot above every local, where the forward and
// every return shape find it. A value is memory the CALLER owns: r0-r3 may die
// anywhere between the two frames and nothing is lost.)

// the parked destination word of the fn being emitted (its address, then the
// word itself in rd): r7 - 4*(nlocals+1), inside the one hidden word of the
// frame parse.c reserved for it (only -> Point fns have it).
int emit_dest_slot(int rd) {
  if (slot_ok(ecurf->nlocals)) return 1;     // law 8: the frame's far edge
  ol2("\tsubw\tr%d, r7, #%d\n", rd, 4 * (ecurf->nlocals + 1));
  return ol2("\tldr\tr%d, [r%d]\n", rd, rd);
}

// copy sz bytes from r0 into [r1): the words a named return carries across the
// frame boundary. sz is a struct size: word-granular, at least one word.
int emit_wcopy(int sz) {
  int lok;
  lok = labn;
  labn = labn + 1;
  imm2(2, sz);
  ol1("kL%d:\n", lok);
  oput("\tldr\tr3, [r0]\n");
  oput("\tstr\tr3, [r1]\n");
  oput("\tadd\tr0, #4\n");
  oput("\tadd\tr1, #4\n");
  oput("\tsubs\tr2, #4\n");
  ol1("\tbne.w\tkL%d\n", lok);
  return 0;
}

// the address of a whole-struct place (a name, p.g, a[i], a[i].g) in r0: the
// same walks the read, the field store and the borrow emit make - the root's
// base through var_base (a KStruct name's slot holds the block the region gave
// it; a KStructB parameter's word IS the address), the stamped field offsets
// summed, an element's address through emit_eaddr (bounds and scale included).
int emit_src_addr(struct Node *e) {
  struct Node *p;
  int off;
  if (e->kind == NVar) {
    if (!e->sym) return kerr(e->line, "no such name");
    return var_base(0, e->sym);
  }
  if (e->kind == NIndex) {
    if (emit_eaddr(e)) return 1;
    return oput("\tmov\tr0, r1\n");           // the element's own address
  }
  off = 0;                                    // NDot: the chain's byte offsets,
  p = e;                                      // the sum the field read makes,
  while (p->kind == NDot) {                   // minus the final load: the
    if (!p->sym)                              // place's address is the answer
      return kerr(e->line, "internal: unresolved field in a return path");
    off = off + p->sym->off;
    p = p->a;
  }
  if (p->kind == NIndex) {
    if (emit_eaddr(p)) return 1;
    oput("\tmov\tr0, r1\n");
  } else {
    if (!p->sym) return kerr(e->line, "no such name");
    var_base(0, p->sym);
  }
  if (off) ol1("\taddw\tr0, r0, #%d\n", off);
  return 0;
}

// the struct a place holds, word-for-word (the sizes the layout law made
// exact): a field's stamped Sym, an element's array sdef, a name's own sdef.
int emit_place_size(struct Node *e) {
  struct Node *p;
  p = e;
  if (p->kind == NDot) return p->sym && p->sym->sdef ? p->sym->sdef->size : 0;
  if (p->kind == NIndex) p = p->a;
  return p->kind == NVar && p->sym && p->sym->sdef ? p->sym->sdef->size : 0;
}

// phase 10 (the Codegen law): the HEADER ADDRESS of a Buf place - p.b, r.g.b -
// the word an owning field carries, answered exactly as var_base answers it for
// a Buf name. The builder-check: the emit_src_addr walk ALONE is one load short
// here (for an NDot terminal it deliberately stops at &field, and the header
// address is the field word's CONTENTS), so this is that walk - the root's base
// through var_base, the stamped field offsets summed - PLUS the final ldr. It
// takes a destination register because several doors park it in r1 with the
// value in r0 (the index arms, push, the fit tail); a name's var_base does the
// same. The root of a KBuf place is always a name: an owning struct lives in no
// array (law 5 refuses at the element-def site), so no index can sit under
// these offsets and one without a name beneath is a checker gap, refused loud -
// as is the var_addr trap of handing a field Sym to the mutators directly.
int emit_hdr_addr(int rd, struct Node *pl) {
  struct Node *p;
  int off;
  off = 0;                                    // the chain's byte offsets, the
  p = pl;                                     // sum the read and the store make,
  while (p && p->kind == NDot) {              // then ONE load: the field word's
    if (!p->sym)                              // contents are the header address
      return kerr(pl->line, "internal: unresolved field in a Buf place");
    off = off + p->sym->off;
    p = p->a;
  }
  if (!p || p->kind != NVar || !p->sym)
    return kerr(pl->line, "internal: no name under a Buf place");
  var_base(rd, p->sym);
  if (off) { char bb[64]; sprintf(bb, "\taddw\tr%d, r%d, #%d\n", rd, rd, off); oput(bb); }
  return ol2("\tldr\tr%d, [r%d]\n", rd, rd);
}

// law 6's seed: an owning def is born ZERO-FILLED at every materialization, and
// a zero field word is header address 0 - readable FLASH on the RP2350, not a
// trap (len would answer a vector-table word and blow the copy math). So every
// owning field, transitively through nested owning structs, gets a real
// zero-filled 12-byte null header whose address rides the field word. The def's
// block must stand PUSHED at [sp] for the whole walk: emit_bump clobbers r0-r3
// but never the stack, so the destination comes back from under every bump. A
// later normal return or literal word overwrites the seeds; a fallen-off callee
// leaves them, and p.b then answers len 0 and traps on the first index read -
// phase 9's null-Buf story, one level deeper. Only owning defs pay: the caller
// tests def_owns before it calls this.
int emit_seed_def(struct SDef *d, int base) {
  struct Sym *fs;
  int off;
  fs = d->fields;
  off = base;
  while (fs) {
    if (fs->kind == KBuf) {
      emit_bump(12);                          // zero-filled: THIS is the null Buf
      oput("\tldr\tr1, [sp]\n");              // the def's block, from under it
      if (off) ol1("\tstr\tr0, [r1, #%d]\n", off);
      else oput("\tstr\tr0, [r1]\n");
    } else if (fs->kind == KStruct && fs->sdef && def_owns(fs->sdef))
      emit_seed_def(fs->sdef, off);           // a nested owning struct: the same
    off = off + fs->size;                     // walk, based at the field
    fs = fs->next;
  }
  return 0;
}

// let p = mk(); / let p = mk() in r; : the binding law's own site. The args go
// up first (the bump clobbers r0-r3, never the stack), the fresh block becomes
// the destination — pushed LAST — and the base the caller chose comes back from
// the stack after the bl, never from a register: bl is a clobber, the stack is
// the truth. The frame slot then records the base exactly as emit_alloc's tail
// does for a literal, so the let's name owns the block from this word on.
// Phase 9 (law 6): the same door serves the returned Buf. A -> buf call bumps
// the TWELVE header bytes instead of a struct (the bump ZERO-FILLS, which IS
// the fallen-off story: a fn that returns on one branch hands the caller the
// honest null Buf {0, 0, 0}) and the destination word - the header address -
// lands in the let's slot, where every downstream Buf reader - fit tail, push,
// index, len - already looks. No Buf surface reads anything else.
//
// Phase 10 (law 6, site (a)): the bind destination of an OWNING def is born
// zero-filled, so between the size bump's push and the bl this site SEEDS a
// real null header into every owning field - a normal return overwrites the
// seeds, a fallen-off callee leaves them, and in both cases p.b is an honest
// null Buf and never flash address 0. The seeds ride above the destination
// word's push: emit_bump never touches the stack, and the destination stays
// the LAST pushed word, which is what the callee reads its sret slot from.
int emit_sret_bind(struct Node *nd) {
  struct Fn *g;
  int n;
  g = sret_call(nd->a);
  n = arg_count(nd->a->a);
  emit_args(nd->a->a);
  emit_bump(g->ret == RETBuf ? 12 : g->retstruct->size);
  oput("\tpush\t{r0}\n");                     // the destination: [sp, #4*n]
  if (g->ret == RETStruct && def_owns(g->retstruct))
    emit_seed_def(g->retstruct, 0);           // law 6 (a): before the bl, with
                                              // the dest parked at [sp] under
                                              // every seed bump
  ols("\tbl\t%s\n", nd->a->s);
  oput("\tldr\tr0, [sp]\n");                  // reload the destination (r0 died
  ol1("\tadd\tsp, #%d\n", 4 * (n + 1));       // in the call; the stack did not)
  nd->sym->esc = 1;                           // census ESCAPING (NOTES 409): the
  var_addr(1, nd->sym);                       // sret bind's compound slot rides
  oput("\tstr\tr0, [r1]\n");                  // the destination word, refused
  return 0;
}

// Is this expression a buf place - a field holding a Buf, like p.b? Its word
// is an address, its value is the bytes behind it, and moving one in or out
// of it splits it out of its struct. The checker has proven such programs
// legal; the split legs above (the bind, the argument, the return, the clone)
// answer the place with emit_hdr_addr - the walk plus the final load.
static int place_holds_value(struct Node *nd) {
  struct Sym *s;
  if (!nd || nd->kind != NDot || !nd->field || !nd->sym)
    return 0;
  s = nd->sym;
  if (s->kind == KBuf || s->kind == KBufOwn)   // a field holding a whole value
    return 1;                                   // (a Buf, or a whole struct)
  return s->kind == KStruct && s->sdef && def_owns(s->sdef);
}

// phase 12 (deep adoption): one owning field's committed deep copy. The
// destination block waits at [sp] for the whole walk; r1 already holds the
// field's header address, which still names LIVE callee memory (the leg runs
// before the return's unwind). The seeded-empty skip reads the HEADER: len 0
// AND cap 0 is an untouched seed - its header rides the caller's own bumps
// (the sret bind seeded it before the bl) and stays live exactly as long as
// the destination's own words. len 0 alone never skips: a cleared field
// (clear p.b; return p;) still names a live block behind a zero length. The
// commit is the new shape: ONE DGROW commit of 12 + cap, header contiguous
// with its CAP-sized block (a len-sized block wearing the source's cap lets
// the next unchecked push write past the committed ground - CRITICAL), then
// the header triple and ceil(len) WORDS ride the clone's word-copy pattern,
// and the destination's field word is rewritten to the fresh header. No bl
// lives in this recipe; the fresh header is parked on the stack only across
// the copy loop, which consumes the registers it sat in.
static int emit_adopt_field(int off) {
  int lok;
  lok = labn;
  labn = labn + 5;                      // commit, end, fit, copy loop, copied
  oput("\tldr\tr1, [sp]\n");
  if (off) ol1("\taddw\tr1, r1, #%d\n", off);
  oput("\tldr\tr1, [r1]\n");            // r1: the field word, a live header
  oput("\tldr\tr2, [r1]\n");            // len
  oput("\tldr\tr3, [r1, #4]\n");        // cap
  oput("\tcmp\tr2, #0\n");
  ol1("\tbne.w\tkL%d\n", lok);
  oput("\tcmp\tr3, #0\n");
  ol1("\tbne.w\tkL%d\n", lok);
  ol1("\tb.w\tkL%d\n", lok + 1);        // len 0 and cap 0: the seed header stays
  ol1("kL%d:\n", lok);                  // where it is - it outlives the unwind
  oput("\tadds\tr0, r3, #3\n");         // rounded need = 12 + ceil4(cap): the
  oput("\tbic.w\tr0, r0, #3\n");        // block is cap ROUNDED TO A WORD - a
  oput("\taddw\tr0, r0, #12\n");        // cap % 4 != 0 block (reserve makes
                                       // len == cap == n exactly) would let
                                       // the ceil(len) word-copy's padding
                                       // spill onto the previous commit's
                                       // first byte: a neighbouring header
  ol1("\taddw\tr2, r9, #%d\n", DGROW);
  oput("\tldr\tr2, [r2]\n");
  oput("\tsubs\tr2, r2, r0\n");         // the commit hangs below the grow cursor
  ol1("\taddw\tr0, r9, #%d\n", DCUR);
  oput("\tldr\tr0, [r0]\n");
  oput("\tcmp\tr2, r0\n");
  ol1("\tbhs.w\tkL%d\n", lok + 2);      // DGROW - need >= DCUR: the bump's own
  ol1("\tb.w\tkL%d\n", get_oom());      // fit test, equality fits
  ol1("kL%d:\n", lok + 2);
  ol1("\taddw\tr0, r9, #%d\n", DGROW);
  oput("\tstr\tr2, [r0]\n");            // commit: no rewind ever reaches here
  oput("\tldr\tr0, [r1]\n");            // the header triple: header first and
  oput("\tstr\tr0, [r2]\n");            // contiguous with its block - the fresh
  oput("\tldr\tr0, [r1, #4]\n");        // header is r2, its block r2 + 12
  oput("\tstr\tr0, [r2, #4]\n");
  oput("\taddw\tr0, r2, #12\n");
  oput("\tstr\tr0, [r2, #8]\n");
  oput("\tpush\t{r2}\n");               // the fresh header across the copy
  oput("\tldr\tr0, [r1]\n");            // ceil(len) WORDS: the round-up stays
  oput("\tadd\tr0, #3\n");              // inside the block (ceil4(cap) >=
  oput("\tbic.w\tr0, r0, #3\n");        // ceil4(len) >= len), so neither side
  oput("\tldr\tr3, [r1, #8]\n");        // touches a byte it does not own
  oput("\taddw\tr1, r2, #12\n");         // the fresh block
  oput("\tadds\tr2, r1, r0\n");         // end of the copy
  ol1("kL%d:\n", lok + 3);
  oput("\tcmp\tr1, r2\n");
  ol1("\tbhs.w\tkL%d\n", lok + 4);
  oput("\tldr\tr0, [r3]\n");
  oput("\tstr\tr0, [r1]\n");
  oput("\tadd\tr3, #4\n");
  oput("\tadd\tr1, #4\n");
  ol1("\tb.w\tkL%d\n", lok + 3);
  ol1("kL%d:\n", lok + 4);
  oput("\tpop\t{r2}\n");                // the fresh header back
  oput("\tldr\tr1, [sp]\n");            // rewrite the destination's field word:
  if (off) ol1("\taddw\tr1, r1, #%d\n", off);   // the caller's door now names
  oput("\tstr\tr2, [r1]\n");            // the committed header
  ol1("kL%d:\n", lok + 1);
  return 0;
}

// The deep-adoption walk: recurse exactly like emit_seed_def and emit_clone_walk
// (base accumulates byte offsets from the destination BLOCK), but IN PLACE -
// the destination's own words are the source, final after the arms and still
// naming live callee memory until the very next line rewinds it. A KBuf field
// commits through the recipe above; a nested OWNING struct recurses from its
// offset (its bytes rode the arm's plain copy, its doors adopt here); anything
// else is value bytes already home in the destination. NO runtime "already
// committed" test: word >= DGROW is unsound (fresh bumps fit at addresses a
// later commit drops DGROW below), so a field inner already adopted commits a
// SECOND time - correct, one documented extra header+block in that shape.
static int emit_adopt_walk(struct SDef *d, int base) {
  struct Sym *fs;
  int off;
  fs = d->fields;
  off = base;
  while (fs) {
    if (fs->kind == KBuf) emit_adopt_field(off);
    else if (fs->kind == KStruct && fs->sdef && def_owns(fs->sdef)) {
      if (emit_adopt_walk(fs->sdef, off)) return 1;
    }
    off = off + fs->size;
    fs = fs->next;
  }
  return 0;
}

// one return shape of a -> Point fn (law 4's answer, three of them): a fresh
// literal BUILDS its words into the caller's block (no bump here: the caller
// already took the space - the phase-4a lesson, no cursor moves at a return);
// a call forwards the parked destination along; a name or a place copies its
// words. The destination is stashed below any computed source walk (the
// pstore r1 lesson), and the value outlives the epilogue because it was never
// in a register.
int emit_ret_value(struct Node *st) {
  struct Node *e;
  int sz;
  e = st->a;                                  // the check pass proved the shape
  if (e->kind == NStructNew) {
    emit_dest_slot(0);
    emit_fields(e, 0);                        // words straight into the caller's
  } else if (sret_call(e)) {                  // block
    emit_call(e);                             // the forward: dest rides along
  } else {
    sz = emit_place_size(e);
    if (!sz) return kerr(st->line, "internal: no struct under this return");
    emit_dest_slot(0);
    oput("\tpush\t{r0}\n");                   // the destination under the walk:
    if (emit_src_addr(e)) return 1;           // a computed place may call, and a
    oput("\tpop\t{r1}\n");                    // call rebases everything but the
    emit_wcopy(sz);                           // stack
  }
  if (def_owns(ecurf->retstruct) && unwind_pending(0)) {
    emit_dest_slot(0);                  // phase 12, the deep-adoption leg: the
    oput("\tpush\t{r0}\n");             // three arms' merge, every destination
    if (emit_adopt_walk(ecurf->retstruct, 0)) return 1;   // word final. def_owns
    oput("\tadd\tsp, #4\n");            // first (non-owning returns stay
  }                                     // byte-identical), then the SAME
  emit_unwind(0);                       // predicate the unwind is about to
  ol1("\tb.w\tkL%d\n", fnlab);          // apply: no unwind, no copy. The
  return 0;                             // words below still name live callee
}                                       // memory; the next line rewinds it.

// one return shape of a -> buf fn: the three doors check_ret_buf proved, all
// ending in THE no-rewind return. The value is the twelve-byte header
// {len, cap, block} the whole Buf surface reads through, and it travels into
// the caller's zero-filled destination exactly as a struct's words do:
//   named (law 3)  - the source's header address comes from its slot: the
//                    same var_base walk reads a slot-holding KBuf local (the
//                    slot holds the header address) and a KBufOwn param (the
//                    pushed word IS the header address). mv_move poisoned it.
//   literal (law 4)- build the standard fresh Buf (emit_alloc's machinery:
//                    header + 256 block + the bytes) AT the return point -
//                    the bump lands in the caller's region by the no-rewind
//                    rule - and copy its header triple across.
//   forward (law 5)- phase 8's forward shape: the parked destination rides
//                    along as the inner call's last word (emit_call's arm).
// The mechanism is what the tail does NOT do: emit_unwind is SKIPPED. DCUR is
// one global word and the callee has been bumping in the CALLER's region all
// along, so leaving the cursor where the fn left it is the whole "builds in
// the caller's region" story: every bump the fn made (the returned Buf's
// block, its temporaries, what its open regions left) stays claimed until the
// CALLER's innermost region closes - the caller's close reclaims them, and
// program end hands the pool back. Loops inside a -> buf fn still close their
// own regions: fallthrough, region exits and break/continue keep their
// unwinds - only this return skips one. A block that push/reserve relocated
// to DGROW keeps leaking exactly like a clone's does today (law 7, unchanged).
int emit_ret_buf(struct Node *st) {
  struct Node *e;
  int n;
  int lok;
  e = st->a;                                  // the check pass proved the shape
  if (place_holds_value(e)) {                      // return p.b; - the field's bytes
    if (!is_buf_place(e))                     // move out: the destination parks
      return kerr(st->line,                   // under the place's walk (the pstore
        "internal: only a Buf place returns its header");   // r1 lesson) and the twelve
    emit_dest_slot(0);                        // header words cross into the
    oput("\tpush\t{r0}\n");                   // caller's destination: the named
    if (emit_hdr_addr(0, e)) return 1;        // move's own shape, with the slot
    oput("\tpop\t{r1}\n");                    // load replaced by the walk plus
    emit_wcopy(12);                           // final ldr. The caller-side bind/
  } else if (e->kind == NStr) {               // seeding story is UNTOUCHED: the
    emit_bump(12 + 256);                      // the standard fresh Buf: the
    n = e->val;                               // let-literal's own words (check
    imm(1, 256);                              // proved n <= 256), built HERE
    oput("\tstr\tr1, [r0, #4]\n");
    oput("\tadd\tr1, r0, #12\n");
    oput("\tstr\tr1, [r0, #8]\n");
    imm(1, n);
    oput("\tstr\tr1, [r0]\n");                // len = the byte count
    oput("\tpush\t{r0}\n");
    str_addr(e->off);                         // the literal's bytes: a real
    oput("\tmov\tr1, r0\n");                  // copy - .Ldata stays read-only
    imm2(2, n);
    oput("\tadds\tr2, r1, r2\n");
    oput("\tldr\tr0, [sp]\n");
    oput("\tadd\tr0, #12\n");
    lok = labn;
    labn = labn + 2;
    ol1("kL%d:\n", lok);
    oput("\tcmp\tr1, r2\n");
    ol1("\tbhs.w\tkL%d\n", lok + 1);
    oput("\tldrb\tr3, [r1]\n");
    oput("\tstrb\tr3, [r0]\n");
    oput("\tadd\tr1, #1\n");
    oput("\tadd\tr0, #1\n");
    ol1("\tb.w\tkL%d\n", lok);
    ol1("kL%d:\n", lok + 1);
    oput("\tpop\t{r0}\n");                    // r0: the fresh header
    emit_dest_slot(1);                        // r1: the caller's destination
    emit_wcopy(12);                           // the header triple crosses
  } else if (sret_call(e)) {
    emit_call(e);                             // the forward: dest rides along
  } else {
    emit_dest_slot(0);                        // the named move: the destination
    oput("\tpush\t{r0}\n");                   // goes under the source walk (the
    if (!e->sym) return kerr(st->line, "no such name");
    var_base(0, e->sym);                      // pstore r1 lesson - and three
    oput("\tpop\t{r1}\n");                    // header words cross, never a
    emit_wcopy(12);                           // copy of the data
  }
  ol1("\tb.w\tkL%d\n", fnlab);                // and NO emit_unwind: see above
  return 0;
}

// the struct literal's fields, left to right into the fresh block: the base rides
// on the stack under each evaluation (a field expression may call), the value in
// r0, the store at the field's byte offset (from the field Sym). A nested struct
// field's own literal is built at its offset by the same words-into-memory walk:
// the base register (r0) and a running field offset, one recursion per level. The
// base comes back in r0. A struct field may also be a struct CALL (the binding
// law's literal position, checked under chk_litfresh): the call's destination is
// the field's own slot, base plus offset, and the callee writes its words there.
int emit_fields(struct Node *lit, int base) {
  struct Node *c; struct Sym *fs; struct SDef *d; int off; struct Fn *g; int n;
  d = def_find(lit->s);                       // its declaration (check proved the name)
  fs = d ? d->fields : 0;                     // walk the fields with the arguments
  off = base;
  oput("\tpush\t{r0}\n");
  c = lit->a;
  while (c) {
    if (fs && fs->kind == KBuf) {             // an OWNING field (phase 10 law 2):
      if (c->a && c->a->kind == NVar && c->a->sym) {
        var_base(0, c->a->sym);               // the moved name: its slot/param
        oput("\tldr\tr1, [sp]\n");            // word IS the header address -
        ol1("\tstr\tr0, [r1, #%d]\n", off);   // one load, one store, and the
      } else if (c->a && (g = sret_call(c->a))   // word rides the block. The
                 && g->ret == RETBuf) {       // fresh call (a chk_litfresh site,
        n = arg_count(c->a->a);               // the checker's law): the phase-9
        emit_args(c->a->a);                   // sret shape as emit_sret_bind
        emit_bump(12);                        // runs it - args first, the bump-
        oput("\tpush\t{r0}\n");               // 12 destination LAST (the bump is
        ols("\tbl\t%s\n", c->a->s);           // zero-filled, and it IS the
        oput("\tldr\tr0, [sp]\n");            // field's header), and after the
        ol1("\tldr\tr1, [sp, #%d]\n", 4 * (n + 1));  // bl the stack, not a
        ol1("\tstr\tr0, [r1, #%d]\n", off);   // register, brings the destination
        ol1("\tadd\tsp, #%d\n", 4 * (n + 1)); // back: the field word takes its
      } else {                                // ADDRESS, so the destination
        return kerr(lit->line,                // doubles as the header exactly
          "internal: an owning field takes a fresh call or a moved Buf name");
      }                                       // as emit_sret_bind's does. The
      off = off + 4;                          // checker's own fill law, and
      c = c->b;                               // emit is the belt: no third
      if (fs) fs = fs->next;                  // shape codes here. The advance
      continue;                               // is hoisted over BOTH arms: the
                                              // word rode the block either way;
                                              // the NEXT field has its own
    }
    if (fs && fs->kind == KStruct && c->a && c->a->kind == NStructNew) {
      oput("\tldr\tr0, [sp]\n");              // a nested field: the base from under
      emit_fields(c->a, off);                 // the evaluations, and its literal
      off = off + fs->size;                   // builds its words at [base, #off]
    } else if (fs && fs->kind == KStruct && c->a && (g = sret_call(c->a))) {
      if (g->ret != RETStruct)                // the branch on g->ret the RETBuf-
        return kerr(lit->line,                // blindness fix demands: a -> buf
          "internal: a -> buf call fills no struct field");   // call fills no
      n = arg_count(c->a->a);                 // struct field's slot (the checker
      emit_args(c->a->a);                     // keys this on the return kind
      ol1("\tldr\tr0, [sp, #%d]\n", 4 * n);   // since Task 1; emit's belt). The
      if (off) ol1("\taddw\tr0, r0, #%d\n", off);   // field's own slot - base
      oput("\tpush\t{r0}\n");                 // plus offset - is the destination,
      if (def_owns(g->retstruct))             // pushed last. Law 6 (d): when the
        emit_seed_def(g->retstruct, 0);       // callee's def owns, the slot is
      ols("\tbl\t%s\n", c->a->s);             // seeded BEFORE the bl (the dest
      ol1("\tadd\tsp, #%d\n", 4 * (n + 1));   // sits at [sp] under the seed
      off = off + fs->size;                   // bumps): a normal return writes
    } else {                                  // (the same words-into-memory story,
      emit_expr(c->a);                        // one level deeper)
      oput("\tldr\tr1, [sp]\n");
      ol1("\tstr\tr0, [r1, #%d]\n", off);
      off = off + 4;
    }
    c = c->b;
    if (fs) fs = fs->next;
  }
  oput("\tpop\t{r0}\n");
  return 0;
}

// the bump plus the kind's own story: a Buf writes its header, a struct its fields,
// and the let's frame slot records the base: that slot is where the name's
// addresses come from.
int emit_alloc(struct Node *nd) {
  int sz; struct SDef *d; int n; int lok;
  if (nd->a->kind == NBufNew) sz = 12 + 256;      // the header and its first block
  else if (nd->a->kind == NStr) sz = 12 + 256;    // a bound string: the same standard
  else if (nd->a->kind == NStructNew) {           // Buf block a buf let bumps; a
    d = def_find(nd->a->s);                       // struct bumps its field bytes
    sz = d->size;                                 // (SDef.size), no header
  }
  else sz = nd->a->off * nd->a->val;
  emit_bump(sz);
  if (nd->a->kind == NStructNew && def_owns(d)) {  // law 6 (b): the fresh struct-
    oput("\tpush\t{r0}\n");                   // literal bump is another zero-fill
    emit_seed_def(d, 0);                      // materialization - seed the null
    oput("\tpop\t{r0}\n");                    // headers before any field word
  }                                           // is built into the block
  if (nd->a->kind == NBufNew) {                   // the header: {0, cap 256, block}
    imm(1, 256);
    oput("\tstr\tr1, [r0, #4]\n");
    oput("\tadd\tr1, r0, #12\n");
    oput("\tstr\tr1, [r0, #8]\n");
  }
  if (nd->a->kind == NStr) {                      // the header: {len, cap 256, block}
    n = nd->a->val;                               // (check proved n <= 256). The
    imm(1, 256);                                  // copy is real: pushing through
    oput("\tstr\tr1, [r0, #4]\n");                // the bound name must never write
    oput("\tadd\tr1, r0, #12\n");                 // into .Ldata, where the literal
    oput("\tstr\tr1, [r0, #8]\n");                // itself stays read-only
    imm(1, n);
    oput("\tstr\tr1, [r0]\n");                    // len = the byte count
    oput("\tpush\t{r0}\n");
    str_addr(nd->a->off);                         // the literal's bytes: the
    oput("\tmov\tr1, r0\n");                      // pre-walk put them here
    imm(2, n);
    oput("\tadds\tr2, r1, r2\n");                 // the source's end
    oput("\tldr\tr0, [sp]\n");                    // the destination: the fresh
    oput("\tadd\tr0, #12\n");                     // block, under the loop
    lok = labn;
    labn = labn + 2;                              // loop top and done: both
    ol1("kL%d:\n", lok);                          // belong to this loop
    oput("\tcmp\tr1, r2\n");
    ol1("\tbhs.w\tkL%d\n", lok + 1);
    oput("\tldrb\tr3, [r1]\n");                   // byte by byte: .Ldata literals
    oput("\tstrb\tr3, [r0]\n");                   // are not word-aligned
    oput("\tadd\tr1, #1\n");
    oput("\tadd\tr0, #1\n");
    ol1("\tb.w\tkL%d\n", lok);
    ol1("kL%d:\n", lok + 1);
    oput("\tpop\t{r0}\n");                        // the header is the let's value
  }
  if (nd->a->kind == NStructNew) emit_fields(nd->a, 0);
  nd->sym->esc = 1;                            // census ESCAPING (NOTES 778): the
  var_addr(1, nd->sym);                        // alloc bind's compound slot: the
  oput("\tstr\tr0, [r1]\n");                   // block address, refused
  return 0;
}

// p.x = v: the value first, then the base through var_base (the one path every
// field access takes), stored at the field's byte offset: the mirror of
// emit_expr's NDot read - the target's stamped field Syms sum to the offset
// (today only a one-dot scalar-field store reaches the checker; chained stores
// arrive with Task 2 and ride the same sum).
int emit_fstore(struct Node *nd) {
  struct Sym *s;
  struct Node *p;
  int off;
  p = nd->b;                                  // (the check pass proved this chain
  off = 0;                                    // and stamped every NDot's field Sym:
  while (p->kind == NDot) {                   // one without it is a checker gap,
    if (!p->sym)                              // refused loudly, as in the read)
      return kerr(nd->line, "internal: unresolved field in a store path");
    off = off + p->sym->off;
    p = p->a;
  }
  if (p->kind == NIndex) {                    // a field of an element (Task 3): the
    if (emit_eaddr(p)) return 1;              // element's own address first (bounds
    if (off) ol1("\taddw\tr1, r1, #%d\n", off);   // and the field offsets above it),
    oput("\tpush\t{r1}\n");                   // the value after: its arithmetic
    emit_expr(nd->a);                         // clobbers scratch, so the place
    oput("\tpop\t{r1}\n");                    // rides the stack, and the word
    return ol1("\tstr\tr0, [r1, #%d]\n", 0);  // lands at the top of the place
  } else {                                    // today's value-first shape: the
    if (!p->sym) return kerr(nd->line, "internal: no symbol under a store path");
    s = p->sym;
    emit_expr(nd->a);
    var_base(1, s);
  }
  return ol1("\tstr\tr0, [r1, #%d]\n", off);
}

// the place store's phase one: the literal's words, left to right, each pushed
// above the frame. A nested struct field expands into its own words - the same
// flattening the let path's emit_fields walks, only stored later. Nothing
// touches the destination yet, so a word that READS the place reads the old
// words: the literal behaves as a value, exactly like the same literal at a let.
int emit_pstore_words(struct Node *lit) {
  struct Node *c; struct Sym *fs; struct SDef *d; struct Fn *g; int n;
  d = def_find(lit->s);                       // its declaration (check proved the name)
  fs = d ? d->fields : 0;                     // walk the fields with the arguments
  c = lit->a;
  while (c) {
    if (fs && fs->kind == KBuf) {             // an owning field's word in a
      if (c->a && c->a->kind == NVar && c->a->sym) {
        var_base(0, c->a->sym);               // place store: only the MOVED
        oput("\tpush\t{r0}\n");               // name reaches here without a
      } else if (c->a && (g = sret_call(c->a))   // name reaches here without a
                 && g->ret == RETBuf) {       // split: the fresh call's bytes
        n = arg_count(c->a->a);               // must be materialised into the
        emit_args(c->a->a);                   // place's own words - the phase-9
        emit_bump(12);                        // sret shape (emit_fields at a
        oput("\tpush\t{r0}\n");               // fresh let, emit_sret_bind at a
        ols("\tbl\t%s\n", c->a->s);            // bare let): args first, the
        oput("\tldr\tr0, [sp]\n");             // zero-filled bump-12 destination
        ol1("\tadd\tsp, #%d\n", 4 * (n + 1));  // LAST before the bl, and after
        oput("\tpush\t{r0}\n");                // it the stack brings the header
      } else {                                // address back - the field's word
        return kerr(lit->line,                // rides the sequence in turn. The
          "internal: an owning field takes a fresh call or a moved Buf name");
      }                                       // checker's fill law is the belt.
    } else if (fs && fs->kind == KStruct && c->a && c->a->kind == NStructNew)
      emit_pstore_words(c->a);                // nested field: its words, in order
    else {
      emit_expr(c->a);
      oput("\tpush\t{r0}\n");
    }
    c = c->b;
    if (fs) fs = fs->next;
  }
  return 0;
}

// o.i = Inner { 7, 8 }: the whole-place store, in two phases - the literal is a
// VALUE (fix round 1). Phase one pushes every word (emit_pstore_words); phase
// two pops them onto the place. The pop order is the push order REVERSED, so
// the stores walk the place DOWNWARD from its end: the last word pushed sits on
// top and lands on the last word of the place, and each pop walks four bytes
// back toward the base - base below, cursor above, until they meet. No pool
// bump is taken anywhere mid-statement (the phase-4a lesson: a loop body would
// leak the cursor one block per turn). The place is the root's base plus the
// chain's stamped byte offsets, the same sum the read, the field store and the
// borrow emit make.
int emit_pstore(struct Node *nd) {
  struct Node *p;
  struct SDef *d;
  int off; int lok;
  p = nd->b;                                  // (the check pass proved this chain
  off = 0;                                    // and stamped every NDot's field Sym:
  while (p->kind == NDot) {                   // one without it is a checker gap,
    if (!p->sym)                              // refused loudly, as in the read)
      return kerr(nd->line, "internal: unresolved field in a store path");
    off = off + p->sym->off;
    p = p->a;
  }
  d = def_find(nd->a->s);                     // the literal's sdef (check proved it),
                                              // d->size bytes wide (the layout law is
  if (p->kind == NIndex) {                    // word-granular, size % 4 == 0). A whole
    if (emit_eaddr(p)) return 1;              // -element store (Task 3): the element's
    oput("\tpush\t{r1}\n");                   // address comes first (its bounds trap
    emit_pstore_words(nd->a);                 // and any index reads run before any
    ol1("\tldr\tr1, [sp, #%d]\n", d->size);   // value) and the place rides the pushes.
  } else {                                    // A non-constant word clobbers r1 (a
    if (!p->sym) return kerr(nd->line, "internal: no symbol under a store path");
    emit_pstore_words(nd->a);                 // bin pops r1, an indexed read rebases
                                              // it), so the walk reloads the stash
    var_base(1, p->sym);                      // from under the d->size word pushes -
  }                                           // nested literals push their words too,
  if (off) ol1("\taddw\tr1, r1, #%d\n", off); // so the count stays the literal's size.
  if (p->kind != NIndex && def_owns(d)) {     // law 6 (c): a whole-place store
    oput("\tpush\t{r1}\n");                   // into an owning place material-
    emit_seed_def(d, 0);                      // izes the def there too: seed
    oput("\tpop\t{r1}\n");                    // the null headers before the
  }                                           // pops land the literal's words.
                                              // (An element store cannot own:
                                              // law 5 keeps owning defs out of
                                              // arrays, so only the name/place
                                              // arm can meet a def that owns.)
  imm2(2, d->size);                           // Phase two: base in r1, at the
  oput("\tadds\tr2, r1, r2\n");               // path's byte offset, cursor d->size
  lok = labn;                                 // r2 is the cursor, walking back:
  labn = labn + 2;                            // pop, step down, store, repeat while
  ol1("kL%d:\n", lok);                        // the cursor stays above the base -
  oput("\tpop\t{r0}\n");                      // so word k from the top lands on
  oput("\tsub\tr2, #4\n");                     // place word (n-k), the swap literal
  oput("\tstr\tr0, [r2]\n");                   // exchanging cleanly
  oput("\tcmp\tr1, r2\n");
  ol1("\tblo.w\tkL%d\n", lok);
  if (p->kind == NIndex) oput("\tpop\t{r0}\n");   // the whole-element store sheds
  return 0;                                   // the stashed place, now dead
}

// ------------------------------------------------- phase 27 rule 19 "the bump"
// Loop addressing strength reduction, speed face only: b27_scan runs from
// emit_fn when optO && optSpeed (law 4), so plain and -Os never see a cursor
// and emit byte-identical to before. Shape (law 6, fail closed; every refusal
// is today's emission, byte-identical):
//
//   - a while loop whose entry is a straight fall-through. kiln has no goto,
//     so the one way the header label gains an entry edge besides the
//     fall-through and the latch back-edge is a continue in the body, and a
//     body with a NCont is refused (that edge would enter without passing the
//     cursor init or the latch).
//   - the loop's body holds no other loop. A loop nested the other way, in a
//     non-firing outer loop, is a candidate in its own right: its entry runs
//     the cursor init afresh every outer pass and its analysis is self-
//     contained - that is the kbench twins' hot-loop shape (NOTES-phase27).
//   - exactly one top-level statement is the latch: `i = i + K` or `i = i - K`
//     with K an NInt (the signed step). i is KScalar, written nowhere else in
//     the loop and never borrowed there, and no other loop of the function
//     writes i (law 6's shared-index refusal).
//   - every array access in the loop (condition and body, nested expressions
//     and call arguments) has a base that is an NVar of KArrByte or KArrInt
//     whose slot no statement of the loop writes, and an index tree that
//     classifies: NInt literals and loop-invariant scalar leaves (KScalar
//     locals/params, not static, not written nor borrowed in the loop) joined
//     by + and -, with i appearing exactly once and never under a *. That is
//     `i` itself or the explicit `E + i` form: the cursor delta step*stride
//     needs i linear with coefficient 1. An access that does not involve i
//     and is fully loop-invariant stays today's code (it needs no cursor);
//     anything else - a Buf/runtime-length or dyntrap access, a struct array,
//     a borrow of an element (emit_eaddr's path), a string index, an index
//     tree the classifier refuses - kills the candidate.
//   - each distinct (base, index-tree) access shape gets one cursor slot,
//     a compiler-synthesized local appended to f->locals (so the phase 23
//     @prom channel lists it as an ordinary clean scalar: `<off> l`); more
//     than B27MAXC groups on one index, or more than B27MAXN firing loops in
//     one function, and the extra candidates are refused.
//
// Emission skeleton (the exact lines the twins' gap priced, law 2's guard
// untouched - the compare, the count source, the polarity, the raise target
// and the trap tail all stay today's emission on the REAL index):
//
//   loop entry  today's address formation (index, base, scale) once -> cursor slot
//               (the firing stamp for this loop goes to the b27tf ledger, which
//               the compile appends to the file after opt_pass - see b27_stamp)
//   per access  the unchanged guard, then the base register fetch loads the
//               cursor slot; the adds/load/store lines stay today's
//   latch       today's index store, then for every cursor: slot += step*stride
//
// The cursor holds base + index*stride (mod 2^32) by induction: the entry
// init computes it with the access's own arithmetic, the only write of i in
// the loop is the latch, whose bump adds step*stride beside it, so an access
// whose guard passed sees the identical address bits today's rebuild computed
// - including the wrap cases, where the guard still traps on the index.
#define B27MAXC 4                 // cursors per loop (spec: a small fixed cap)
#define B27MAXN 8                 // firing loops per function
#define B27MAXS 24                // analysis set sizes (overflow refuses)
struct Node *b27loop[B27MAXN];    // the firing loops of this function
struct Sym *b27idx[B27MAXN];      // each one's index name
struct Node *b27latch[B27MAXN];   // and its single latch statement
int b27step[B27MAXN];             // the signed latch constant
int b27nc[B27MAXN];               // cursors riding this loop (1..B27MAXC)
struct Node *b27tree[B27MAXN * B27MAXC];   // the access shape of each cursor
struct Sym *b27base[B27MAXN * B27MAXC];    // its base name
struct Sym *b27cur[B27MAXN * B27MAXC];     // its synthesized cursor slot
int b27stride[B27MAXN * B27MAXC];          // 1 (byte) or 4 (int)
int b27n;                         // firing loops recorded for this function
int b27act;                       // the loop being emitted, -1: none of ours
struct Fn *b27fn;                 // the fn b27_scan last scanned: its name rides
                                  // every stamp line (task 3 attributes app+fn+cursor)
struct Fn *b27scanned[64];        // emit_fn idempotence (a fn is scanned once)
int b27scanned_n;

// analysis scratch, one candidate loop at a time
struct Sym *b27wset[B27MAXS];     // names whose SLOT a statement writes
int b27wn;
struct Sym *b27bset[B27MAXS];     // names a borrow mentions (a callee can write
int b27bn;                        // a &mut target, so invariance must count it)
struct Node *b27acc[B27MAXS];     // the mapped NIndex nodes
struct Sym *b27accb[B27MAXS];     // and their base names
int b27an;
int b27bad;                       // 1: this candidate is refused
struct Sym *b27lat_sym;           // the top-level latch found: name, node, step
struct Node *b27lat_nd;
int b27lat_k;
int b27lat_multi;

int b27_in(struct Sym **set, int n, struct Sym *s) {
  int i;
  i = 0;
  while (i < n) { if (set[i] == s) return 1; i = i + 1; }
  return 0;
}

int b27_notew(struct Sym *s) {
  if (!s || b27_in(b27wset, b27wn, s)) return 0;
  if (b27wn >= B27MAXS) { b27bad = 1; return 1; }
  b27wset[b27wn] = s; b27wn = b27wn + 1;
  return 0;
}

int b27_noteb(struct Sym *s) {
  if (!s || b27_in(b27bset, b27bn, s)) return 0;
  if (b27bn >= B27MAXS) { b27bad = 1; return 1; }
  b27bset[b27bn] = s; b27bn = b27bn + 1;
  return 0;
}

// the same access shape: the tree an earlier cursor was built from, node for
// node. The NVar leaves key on the Sym (the same slot), the literals and the
// operators on their val, so two sources of one shape share one cursor.
int b27_tree_eq(struct Node *a, struct Node *b) {
  if (!a || !b) return a == b;
  if (a->kind != b->kind || a->val != b->val) return 0;
  if (a->kind == NInt) return 1;
  if (a->kind == NVar) return a->sym == b->sym;
  if (a->kind == NBin) return b27_tree_eq(a->a, b->a) && b27_tree_eq(a->b, b->b);
  return 0;
}

// a loop-invariant arithmetic leaf: a scalar slot the loop never writes and
// never lends (kiln locals cannot be written across a call, statics can: the
// address the guard checked against them could drift mid-loop)
int b27_leaf_ok(struct Sym *s) {
  if (!s || s->isstatic) return 0;
  if (s->kind != KScalar) return 0;
  if (b27_in(b27wset, b27wn, s)) return 0;
  if (b27_in(b27bset, b27bn, s)) return 0;
  return 1;
}

// an index tree against the loop's index i: 0 loop-invariant, 1 a sum that is
// linear in i with coefficient 1, -1 refused. i exactly once, never under a *
// and never on the right of a minus.
int b27_cls(struct Node *t, struct Sym *i) {
  int a; int b;
  if (!t) return -1;
  if (t->kind == NInt) return 0;
  if (t->kind == NVar) {
    if (!t->sym) return -1;
    if (t->sym == i) return 1;
    if (b27_leaf_ok(t->sym)) return 0;
    return -1;
  }
  if (t->kind == NBin) {
    a = b27_cls(t->a, i);
    b = b27_cls(t->b, i);
    if (a < 0 || b < 0) return -1;
    if (t->val == TMul) return (a || b) ? -1 : 0;
    if (t->val == TPlus) return (a && b) ? -1 : a + b;
    if (t->val == TMinus) return b ? -1 : a;    // c - i runs against i: refused
    return -1;
  }
  return -1;
}

// pass one over the candidate: the write and borrow sets, and the shapes that
// kill it outright (a nested loop, a continue edge, a second write to i, a
// borrow of i, a borrow whose chain holds an element = emit_eaddr's path)
int b27_markw(struct Node *nd, struct Sym *i, struct Node *latch) {
  struct Node *p;
  if (!nd) return 0;
  if (nd->kind == NWhile || nd->kind == NCont) { b27bad = 1; return 0; }
  if (nd->kind == NAssign || nd->kind == NLet) {
    if (nd->sym == i && nd != latch) b27bad = 1;
    if (nd->sym && nd->sym != i) b27_notew(nd->sym);
  }
  if (nd->kind == NPush || nd->kind == NClear) {
    if (nd->sym) b27_notew(nd->sym);          // push/reserve/clear move a Buf
  }
  if (nd->kind == NBorrow) {
    if (nd->sym) { b27_noteb(nd->sym); if (nd->sym == i) b27bad = 1; }
    p = nd->a;
    while (p) {
      if (p->kind == NIndex) { b27bad = 1; break; }
      if (p->kind == NVar && p->sym) {
        b27_noteb(p->sym);
        if (p->sym == i) b27bad = 1;
      }
      p = p->a;
    }
  }
  b27_markw(nd->a, i, latch);
  b27_markw(nd->b, i, latch);
  b27_markw(nd->c, i, latch);
  return 0;
}

// pass two: every NIndex the loop can run must sit on the shape. A borrow
// chain's NIndex died in pass one, so its subtree stays unvisited here.
int b27_accw(struct Node *nd, struct Sym *i) {
  if (!nd || b27bad) return 0;
  if (nd->kind == NBorrow) return 0;
  if (nd->kind == NIndex) {
    if (!nd->a || nd->a->kind != NVar || !nd->a->sym) { b27bad = 1; return 0; }
    if (nd->a->sym->kind != KArrByte && nd->a->sym->kind != KArrInt) {
      b27bad = 1; return 0;                   // a Buf (the dyntrap path), a struct
    }                                         // array, a place: none of them ours
    if (b27_in(b27wset, b27wn, nd->a->sym)) { b27bad = 1; return 0; }  // base written
    if (b27_cls(nd->b, i) == 0) return 0;     // i-free and invariant: today's code
    if (b27_cls(nd->b, i) != 1) { b27bad = 1; return 0; }
    if (b27an >= B27MAXS) { b27bad = 1; return 0; }
    b27acc[b27an] = nd; b27accb[b27an] = nd->a->sym; b27an = b27an + 1;
    return 0;                                 // the index tree holds no statement
  }
  b27_accw(nd->a, i);
  b27_accw(nd->b, i);
  b27_accw(nd->c, i);
  return 0;
}

// the latch: the top-level statement list (a block splices: its only runtime
// effect is the order of its statements), one `i = i + K` / `i = i - K` cell
int b27_latw(struct Node *cells) {
  struct Node *st;
  while (cells) {
    st = cells->a;
    if (st) {
      if (st->kind == NBlock) b27_latw(st->a);
      else if (st->kind == NAssign && st->sym && !st->b
               && st->sym->kind == KScalar && st->a && st->a->kind == NBin
               && st->a->a && st->a->a->kind == NVar && st->a->a->sym == st->sym
               && st->a->b && st->a->b->kind == NInt
               && (st->a->val == TPlus || st->a->val == TMinus)) {
        if (b27lat_nd && b27lat_nd != st) { b27lat_multi = 1; }
        else {
          b27lat_nd = st; b27lat_sym = st->sym;
          b27lat_k = st->a->val == TMinus ? -st->a->b->val : st->a->b->val;
        }
      }
    }
    cells = cells->b;
  }
  return 0;
}

// law 6's shared-index refusal, read through the cursor's live window: a
// second while loop whose BODY writes i is a second owner and refuses (the
// bump_shared fixture). A loop that merely CONTAINS this one is walked into
// (to reach loops deeper still) but its direct statements are not owners: a
// `let k = 0` reset in an enclosing loop body runs outside this cursor's
// live window, and the entry rebuilds the cursor from the real index anyway.
// That is the kbench twins' hot-loop shape, and the twins carry the gate.
int b27_written(struct Node *nd, struct Sym *i) {
  if (!nd) return 0;
  if ((nd->kind == NAssign || nd->kind == NLet) && nd->sym == i) return 1;
  if (nd->kind == NPush && nd->sym == i) return 1;
  return b27_written(nd->a, i) || b27_written(nd->b, i) || b27_written(nd->c, i);
}

// does the loop `self` sit at or below these cells?
int b27_path(struct Node *cells, struct Node *self) {
  struct Node *st;
  while (cells) {
    st = cells->a;
    if (st == self) return 1;
    if (st) {
      if (st->kind == NWhile && b27_path(st->b, self)) return 1;
      if (st->kind == NIf
          && (b27_path(st->b, self) || b27_path(st->c, self))) return 1;
      if ((st->kind == NRegion || st->kind == NBlock) && b27_path(st->a, self))
        return 1;
    }
    cells = cells->b;
  }
  return 0;
}

int b27_other_writes(struct Node *cells, struct Node *self, struct Sym *i) {
  struct Node *st;
  while (cells) {
    st = cells->a;
    if (st && st->kind == NWhile && st != self) {
      if (b27_path(st->b, self)) {                     // an ancestor: walk in,
        if (b27_other_writes(st->b, self, i)) return 1;   // its own writes no claim
      }
      else if (b27_written(st->b, i)) return 1;        // a second owner
    }
    if (st && st->kind == NIf) {
      if (!b27_path(st->b, self)
          && (b27_written(st->b, i) || b27_written(st->c, i))) return 1;
      if (b27_other_writes(st->b, self, i)
          || b27_other_writes(st->c, self, i)) return 1;
    }
    if (st && (st->kind == NRegion || st->kind == NBlock)) {
      if (b27_path(st->a, self)) {
        if (b27_other_writes(st->a, self, i)) return 1;
      }
      else if (b27_written(st->a, i)) return 1;
    }
    cells = cells->b;
  }
  return 0;
}

// one candidate: analyze, and record it with its cursor groups when the shape
// holds exactly. Nothing is allocated here: b27_scan lands the slots.
int b27_cand(struct Fn *f, struct Node *loop) {
  struct Sym *i;
  int g, x, found, j;
  b27lat_nd = 0; b27lat_sym = 0; b27lat_k = 0; b27lat_multi = 0;
  b27_latw(loop->b);
  if (b27lat_multi || !b27lat_sym) return 0;
  i = b27lat_sym;
  b27bad = 0; b27wn = 0; b27bn = 0; b27an = 0;
  b27_markw(loop->a, i, b27lat_nd);
  b27_markw(loop->b, i, b27lat_nd);
  if (!b27bad) {
    b27_accw(loop->a, i);
    b27_accw(loop->b, i);
  }
  if (b27bad || b27an == 0) return 0;         // nothing to strength-reduce
  if (b27_other_writes(f->body, loop, i)) return 0;
  if (b27n >= B27MAXN) return 0;
  g = 0;
  x = 0;
  while (x < b27an) {                          // group the accesses by shape,
    found = -1;                                // straight into this loop's slots
    j = 0;
    while (j < g) {
      if (b27base[b27n * B27MAXC + j] == b27accb[x]
          && b27_tree_eq(b27tree[b27n * B27MAXC + j], b27acc[x]->b)) {
        found = j; break;
      }
      j = j + 1;
    }
    if (found < 0) {
      if (g >= B27MAXC) return 0;              // over the cap: the loop is refused
      b27base[b27n * B27MAXC + g] = b27accb[x];
      b27tree[b27n * B27MAXC + g] = b27acc[x]->b;
      b27stride[b27n * B27MAXC + g] = b27accb[x]->kind == KArrInt ? 4 : 1;
      g = g + 1;
    }
    x = x + 1;
  }
  b27loop[b27n] = loop;
  b27idx[b27n] = i;
  b27latch[b27n] = b27lat_nd;
  b27step[b27n] = b27lat_k;
  b27nc[b27n] = g;
  b27n = b27n + 1;
  return 1;
}

// the candidate sweep: every while at any depth; a loop inside a refused
// outer loop is still a candidate (its own analysis is self-contained)
int b27_collect_stmt(struct Fn *f, struct Node *st);
int b27_collect(struct Fn *f, struct Node *cells) {
  while (cells) { b27_collect_stmt(f, cells->a); cells = cells->b; }
  return 0;
}

int b27_collect_stmt(struct Fn *f, struct Node *st) {
  if (!st) return 0;
  if (st->kind == NWhile) {
    b27_cand(f, st);
    return b27_collect(f, st->b);
  }
  if (st->kind == NIf) {
    b27_collect(f, st->b);
    return b27_collect(f, st->c);
  }
  if (st->kind == NRegion || st->kind == NBlock) return b27_collect(f, st->a);
  return 0;
}

// emit_fn's per-function pass (speed face only): record the firing loops, then
// append one cursor slot per cursor to f->locals and grow nlocals/frame with
// parse.c's own layout law (append only: no pre-existing slot moves, so every
// other frame offset and every pinned emit line stays put). A KScalar local
// with esc == 0, so emit_prom lists it on the @prom channel as `<off> l`.
int b27_scan(struct Fn *f) {
  int j, c, tot, k;
  char nm[16];
  struct Sym *tail;
  b27fn = f;                        // the stamp's fn name (task 3's attribution key)
  j = 0;
  while (j < b27scanned_n) { if (b27scanned[j] == f) return 0; j = j + 1; }
  if (b27scanned_n < 64) { b27scanned[b27scanned_n] = f; b27scanned_n = b27scanned_n + 1; }
  b27n = 0;
  b27act = -1;
  b27_collect(f, f->body);
  tot = 0;
  j = 0;
  while (j < b27n) { tot = tot + b27nc[j]; j = j + 1; }
  if (tot == 0) return 0;
  c = 0;
  j = 0;
  while (j < b27n) {
    k = 0;
    while (k < b27nc[j]) {
      sprintf(nm, "@19c%d", c);                // not a kiln spelling: no source
      f->locals = sym_link(f->locals, nm, sym_count(f->locals), 0);  // name reaches it
      tail = f->locals;
      while (tail->next) tail = tail->next;    // sym_link appends: the new cell
      b27cur[j * B27MAXC + k] = tail;
      c = c + 1;
      k = k + 1;
    }
    j = j + 1;
  }
  f->nlocals = f->nlocals + tot;
  f->frame = (4 * (f->nlocals + ((f->ret == RETStruct || f->ret == RETBuf) ? 1 : 0)) + 7) & -8;
  return 0;
}

// the access redirect: the cursor for this (base, shape) access of the loop
// being emitted, 0 when there is none (then the caller rebuilds as today)
struct Sym *b27_match(struct Sym *base, struct Node *tree) {
  int c; int c0;
  if (b27act < 0) return 0;
  c0 = b27act * B27MAXC;
  c = 0;
  while (c < b27nc[b27act]) {
    if (b27base[c0 + c] == base && b27_tree_eq(b27tree[c0 + c], tree))
      return b27cur[c0 + c];
    c = c + 1;
  }
  return 0;
}

// loop entry, before the header label: the firing stamp and each cursor's
// init - today's address formation run once, guard NOT run (pure arithmetic:
// a huge index at entry only lands wrapped bits in the slot, and the per-
// access guard still refuses to read through them)
//
// Task 2 (law 10): the cursor slot's own accesses spell PLAIN frame form,
// "ldr/str rD, [r7, #off]", exactly what reattr's fold answers and what
// promote's law reads as a plain reference. The var_addr anchor idiom cannot
// reach that form for these slots: reattr folds a chain only when the anchor
// register is dead at the stop, dead() reads a label as alive (cc's wall),
// and every cursor's chain runs into the loop's label - RS_ENDDEAD, the
// anchor survives, and promote's materialisation law kills the slot (the
// pre-probe measured it: no cursor wins a channel through anchors). The
// plain spelling keeps the emitted semantics identical (same slot, same
// value) and stays inside the assembler's offok range (a word-aligned
// negative r7 displacement, |off| <= 252). Out of range: keep the anchor
// form, which simply never promotes - fail closed, the loop still runs the
// cursor through the frame exactly as Task 1 shipped it.
int b27_poff(struct Sym *cur) {
  int off;
  off = -4 * (cur->off + 1);                  // var_addr's own local math
  if (off < -252) return 0;
  return off;
}

int b27_stamp(int j) {
  int c; int c0; int k; int o;
  char line[2 * NAMEMAX + 64];
  c0 = j * B27MAXC;
  c = 0;
  while (c < b27nc[j]) {
    sprintf(line, "# KOPTFIRE 19 %s %s stride %d step %d\n",
            b27fn->name, b27base[c0 + c]->name, b27stride[c0 + c], b27step[j]);
    k = 0;
    while (line[k] && b27tfl < 4095) { b27tf[b27tfl] = line[k]; b27tfl = b27tfl + 1; k = k + 1; }
    emit_expr(b27tree[c0 + c]);                // the index value in r0
    var_base(1, b27base[c0 + c]);              // the base in r1
    if (b27stride[c0 + c] == 4) oput("\tlsl\tr0, r0, #2\n");
    oput("\tadds\tr0, r0, r1\n");              // the address in r0
    o = b27_poff(b27cur[c0 + c]);
    if (o) ol1("\tstr\tr0, [r7, #%d]\n", o);   // parked, plain form
    else {
      var_addr(1, b27cur[c0 + c]);
      oput("\tstr\tr0, [r1]\n");
    }
    c = c + 1;
  }
  return 0;
}

// the latch's second half: every cursor takes step*stride beside the index
int b27_bump(int j) {
  int c; int c0; int d; int o;
  c0 = j * B27MAXC;
  c = 0;
  while (c < b27nc[j]) {
    d = b27step[j] * b27stride[c0 + c];
    o = b27_poff(b27cur[c0 + c]);
    if (o) {
      ol1("\tldr\tr2, [r7, #%d]\n", o);
      imm2(3, d);
      oput("\tadds\tr2, r2, r3\n");
      ol1("\tstr\tr2, [r7, #%d]\n", o);
      c = c + 1;
      continue;
    }
    var_addr(1, b27cur[c0 + c]);
    oput("\tldr\tr2, [r1]\n");
    imm2(3, d);
    oput("\tadds\tr2, r2, r3\n");
    oput("\tstr\tr2, [r1]\n");
    c = c + 1;
  }
  return 0;
}

int b27_find(struct Node *loop) {
  int j;
  j = 0;
  while (j < b27n) { if (b27loop[j] == loop) return j; j = j + 1; }
  return -1;
}

// Phase 38/39: a saved len fb equals the guard's live length under the
// window law (spec 2027-01-01-kiln-phase39-immutable-length-in-context,
// W1-W5): W1 capture, W2 head/latch shape, W3 quiet window, W4 quiet
// re-entry, W5 a sibling arm absorbed only when every path from its join
// re-passes L's init.  The two-phase scan validates it: phase 1 records
// every statement and condition with its loop and fork chain, phase 2
// proves each discovered loop over the completed walk; a cap overflow
// poisons the walk, never proves over a truncated one.  Deliberately not
// a general alias or LICM pass.  The body may carry break-only if arms
// (a bare condition, no else, one NBreak); a call, borrow, nested loop,
// return, or non-matching index still refuses.
// Flag-dead (W6): the elision drops the bounds-check load+cmp+trap-branch
// as one contiguous pair, so nothing between its cmp and branch reads
// its flags; every remaining conditional branch sets its own first:
// emit_if's `cmp r0, #0` before its branch, the loop head's own cmp, and
// the comparison operators' cmp/ite (emit_cc, emit_logic, emit_norm01).
// The accepted scalar stores and direct-Buf arm have no ! or post-index
// writeback; every operation that could emit one is refused.  The same
// proof gives the CFG and single-counter-write checks.
#define LEN38MAX 8
#define LEN38MAXG 16
#define LEN38PREMAX 128      // phase 39 grew this from 64: the two-phase
                              // scan records whole-function events (every
                              // statement and condition), not just the
                              // straight-line prefix. The cap covers the
                              // largest target function: argwalk's main
                              // measures 84 (wck 118 and tailk 79 also grew
                              // past 64; their loops refuse at W1/head-shape;
                              // bigframe's wide() at 262 has no loops and
                              // stays prefix_bad, a safe refusal).
#define LEN38DISCMAX 64       // phase 39: discovered loops per function; past
                              // it the walk is poisoned (sticky prefix_bad):
                              // a miss refuses every candidate, never proves
                              // over a truncated list
#define LEN38FORKMAX 8        // phase 39: the open if-chain depth an event
                              // records; past it prefix_bad is a hard stop
struct Node *len38loop[LEN38MAX];
struct Sym *len38base[LEN38MAX];
struct Sym *len38counter[LEN38MAX];
struct Node *len38guards[LEN38MAX * LEN38MAXG];
int len38ng[LEN38MAX];
int len38n;
int len38act;
// Phase 39: the two-phase scan.  Phase 1 walks the whole function once in
// order and records every statement and every if/while condition as an
// event (len38pre[] plus the attribution arrays below); phase 2 proves each
// discovered loop against the window law over the completed walk.  The old
// prebase/depth segment mechanics are gone: the window restarts at every L
// init, found per candidate, not by walk resets.
struct Node *len38pre[LEN38PREMAX];   // the events, walk order
int len38pren;
int len38prefix_bad;
int len38evcond[LEN38PREMAX];         // 1: the event is a condition node
struct Node *len38evloop[LEN38PREMAX];// the innermost loop enclosing the event
int len38evfn[LEN38PREMAX];           // the event's fork-chain length
struct Node *len38evfork[LEN38PREMAX * LEN38FORKMAX]; // chain: the fork nodes
int len38evfarm[LEN38PREMAX * LEN38FORKMAX];          // chain: 1 then, 2 else
struct Node *len38curfork[LEN38FORKMAX]; // the walk's open fork chain
int len38curfarm[LEN38FORKMAX];
int len38curn;
struct Node *len38curloop;
struct Node *len38disc[LEN38DISCMAX];     // discovered while loops, walk order
int len38dischead[LEN38DISCMAX];          // the loop's head-condition event index
int len38discbody[LEN38DISCMAX];          // exclusive end of the loop's body span
struct Node *len38discpar[LEN38DISCMAX];  // the loop's parent loop (0: top level)
int len38discn;
struct Sym *len38wfb;                     // the window check's found base buf
struct Sym *len38cb;
struct Sym *len38cL;
struct Sym *len38cm;
struct Node *len38clatch;
struct Node *len38tmpg[LEN38MAXG];
int len38tmpn;
int len38clatch_seen;
int len38cbad;

int len38_direct_scalar(struct Sym *s) {
  return s && s->kind == KScalar && !s->isparam && !s->isstatic;
}

int len38_direct_buf(struct Sym *s) {
  return s && s->kind == KBuf && !s->isparam;
}

// Phase 39: the read rule's base test - the directness len38_direct_buf
// checks, over the three kinds a read may name: a buf and the two region
// array kinds (never static, so no isstatic test). KArrStruct/KConst (the
// colliding kind 11) stay out. One helper, two callers: the window walk's
// read clause and the body grammar's read rule answer through it.
int len38_direct_read(struct Sym *s) {
  return s && !s->isparam
      && (s->kind == KBuf || s->kind == KArrByte || s->kind == KArrInt);
}

// Phase 39: the function-wide scan that stays after the window-local call
// gate took over.  Two parts must remain whole-function: a KBuf/KStructB
// param is an alias from the caller - the caller can change the buffer's
// length under any window - and an NBorrow anywhere in the body has a
// lifetime no local proof can bound.  Calls are no longer scanned here:
// the window law judges every call the old scan used to catch.  A call on
// the head's path (li to the head, and the W4 re-entry range) refuses at
// the quiet whitelist - len38_ev_quiet admits no NCall/NBorrow node,
// conditions included - and a call the law exempts is one no path from the
// last L init to the guard re-runs it (before li, or an absorbed arm whose
// every path back re-passes li), where it cannot stale the saved length.
int len38_borrow_form(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NBorrow) return 1;
  return len38_borrow_form(nd->a) || len38_borrow_form(nd->b)
      || len38_borrow_form(nd->c);
}

int len38_fn_borrow_risk(struct Fn *f) {
  struct Sym *p;
  p = f->params;
  while (p) {
    if (p->isparam && (p->kind == KBuf || p->kind == KStructB)) return 1;
    p = p->next;
  }
  return len38_borrow_form(f->body);
}

// Only side-effect-free scalar arithmetic is allowed in the prefix.  In
// particular an index, call, borrow, or compound place cannot hide there.
int len38_pure(struct Node *e) {
  if (!e) return 0;
  if (e->kind == NInt) return 1;
  if (e->kind == NVar) return e->sym && e->sym->kind == KScalar;
  if (e->kind == NBin && e->val == TPlus)
    return len38_pure(e->a) && len38_pure(e->b);
  return 0;
}

int len38_latch(struct Node *st, struct Sym *m) {
  return st && st->kind == NAssign && st->sym == m && !st->b
      && st->a && st->a->kind == NBin && st->a->val == TPlus
      && st->a->a && st->a->a->kind == NVar && st->a->a->sym == m
      && st->a->b && st->a->b->kind == NInt && st->a->b->val == 1;
}

int len38_counter_init(struct Node *st, struct Sym *m) {
  return st && st->kind == NLet && st->sym == m && !st->b
      && st->a && st->a->kind == NInt && st->a->val == 0;
}

// The body expression grammar: scalar arithmetic over the admitted operator
// set, plus reads. The one guard-recording read is the proved fb[m]: base
// len38cb, index exactly the counter len38cm. Any other read on a direct
// base (a region array, a second buf) walks its index and records nothing -
// it keeps its own runtime bounds check. An index on the proved base with
// any other index refuses: its bounds cannot reuse the head's saved L
// (range58). Recording the node, rather than matching a spelling later,
// keeps len38_guard tied to the proof that admitted it.
int len38_expr(struct Node *e) {
  if (!e) { len38cbad = 1; return 0; }
  if (e->kind == NInt) return 0;
  if (e->kind == NVar) {
    if (!e->sym || e->sym->kind != KScalar) len38cbad = 1;
    return 0;
  }
  if (e->kind == NIndex) {
    if (e->a && e->a->kind == NVar && len38_direct_read(e->a->sym)) {
      if (e->a->sym == len38cb) {
        if (e->b && e->b->kind == NVar && e->b->sym == len38cm) {
          if (len38clatch_seen || len38tmpn >= LEN38MAXG) len38cbad = 1;
          else { len38tmpg[len38tmpn] = e; len38tmpn = len38tmpn + 1; }
        }
        else len38cbad = 1;   // the proved base with a wrong index: range58
      }
      else {
        len38_expr(e->b);     // another direct base: a read, records nothing
      }
    }
    else len38cbad = 1;
    return 0;
  }
  if (e->kind == NBin && (e->val == TPlus || e->val == TNe || e->val == TLt
      || e->val == TGt || e->val == TLe || e->val == TGe || e->val == TAnd
      || e->val == TOr || e->val == TMinus || e->val == TMul)) {
    len38_expr(e->a);
    len38_expr(e->b);
    return 0;
  }
  len38cbad = 1;
  return 0;
}

int len38_body_stmt(struct Node *st) {
  if (!st) return 0;
  // Phase 39: the one conditional shape the body grammar admits - a
  // break-only if arm: no else (st->c == 0), a then list of exactly one
  // cell whose a is NBreak (and b == 0), and the condition walked through
  // the CURRENT len38_expr, so an fb[m] read in it records its guard like
  // any other.  A second statement in the arm, an else, a nested if and a
  // continue all stay refused; a break arm is not the latch and records no
  // guard of its own beyond the condition's reads.
  if (st->kind == NIf) {
    if (st->c || !st->b || !st->b->a || st->b->a->kind != NBreak || st->b->b)
      { len38cbad = 1; return 0; }
    len38_expr(st->a);
    return 0;
  }
  if (st->kind != NAssign && st->kind != NLet) { len38cbad = 1; return 0; }
  if (!st->sym || st->b) { len38cbad = 1; return 0; }
  if (st == len38clatch) {
    if (len38clatch_seen || !len38_latch(st, len38cm)) len38cbad = 1;
    len38clatch_seen = len38clatch_seen + 1;
    len38_expr(st->a);
    return 0;
  }
  if (st->sym == len38cm || st->sym == len38cL || st->sym == len38cb
      || !len38_direct_scalar(st->sym)) { len38cbad = 1; return 0; }
  len38_expr(st->a);
  return 0;
}

int len38_body_list(struct Node *cells) {
  while (cells) {
    len38_body_stmt(cells->a);
    cells = cells->b;
  }
  return 0;
}

struct Node *len38_final_latch(struct Node *cells, struct Sym *m) {
  struct Node *last;
  last = 0;
  while (cells) {
    if (cells->a) last = cells->a;
    cells = cells->b;
  }
  if (last && len38_latch(last, m)) return last;
  return 0;
}

// ---------------------------------------------------------------- phase 39
// The window law (the spec's W1-W5) proved over the completed phase-1 walk.
// The forward slice runs from the last `let L = len fb` (li) up to the
// candidate's head in walk order; events before li are exempt - the window
// restarts at every L init.  li must also sit on the head's path: an li
// inside an arm the head's path parts from is a capture some paths never
// re-run, and the law's "last execution of L's init" is unclear there -
// refuse.  On-path events go through the quiet whitelist; arm events the
// path does not take are absorbed per W5 (len38_absorbed) or walked; and
// when li lies outside the candidate's INNERMOST enclosing loop, the W4
// catch-all walks everything up to the end of the OUTERMOST enclosing
// loop's body with the same per-event treatment: re-entry can happen at
// any ancestor's back edge, and only the outermost range covers every
// ancestor's body.  The window walk records no guards - guard recording
// stays in len38_expr/len38_body_stmt.

int len38_discfind(struct Node *loop) {
  int i;
  i = 0;
  while (i < len38discn) { if (len38disc[i] == loop) return i; i = i + 1; }
  return -1;
}

// An event sits on the candidate's path when its fork-arm chain is a prefix
// of the head's chain: the event is either an ancestor of the head or inside
// the same arms the head's path takes.
int len38_ev_onpath(int i, int hd) {
  int ni;
  int nc;
  int j;
  ni = len38evfn[i];
  nc = len38evfn[hd];
  if (ni > nc) return 0;
  j = 0;
  while (j < ni) {
    if (len38evfork[i * LEN38FORKMAX + j] != len38evfork[hd * LEN38FORKMAX + j])
      return 0;
    if (len38evfarm[i * LEN38FORKMAX + j] != len38evfarm[hd * LEN38FORKMAX + j])
      return 0;
    j = j + 1;
  }
  return 1;
}

// An initializer must run on every path to the candidate head.  The fork
// check alone is not enough: an initializer in a sibling nested loop has an
// empty fork chain too, but that loop can have zero trips on a later pass.
// Require its innermost loop to be an ancestor of the candidate (or no loop
// at all); W4 still checks re-entry through those ancestor loops.
int len38_init_onpath(int ei, int kc) {
  int ki;
  int k;
  struct Node *lp;
  if (!len38_ev_onpath(ei, len38dischead[kc])) return 0;
  lp = len38evloop[ei];
  if (!lp) return 1;
  ki = len38_discfind(lp);
  if (ki < 0) return 0;
  lp = len38discpar[kc];
  while (lp) {
    if (lp == len38disc[ki]) return 1;
    k = len38_discfind(lp);
    if (k < 0) return 0;
    lp = len38discpar[k];
  }
  return 0;
}

// The fork whose arm parts from the candidate's path: the first differing
// chain entry, or the entry past the head's chain when the event sits inside
// a fork the path never enters.  0 only for an on-path event.
struct Node *len38_ev_divfork(int i, int hd) {
  int ni;
  int nc;
  int j;
  ni = len38evfn[i];
  nc = len38evfn[hd];
  j = 0;
  while (j < ni && j < nc) {
    if (len38evfork[i * LEN38FORKMAX + j] != len38evfork[hd * LEN38FORKMAX + j]
        || len38evfarm[i * LEN38FORKMAX + j] != len38evfarm[hd * LEN38FORKMAX + j])
      return len38evfork[i * LEN38FORKMAX + j];
    j = j + 1;
  }
  if (ni > nc) return len38evfork[i * LEN38FORKMAX + nc];
  return 0;
}

// W5 absorption, derived from the law: "an if arm that is not on the
// candidate's path is safe when every path from its join back to the
// candidate head re-passes L's init".  E is an event inside an arm of the
// fork G the candidate's path does not take; the arm is exempt only when
// every path from E's arm's join back to the head re-passes li.  All of
// these must hold; any failure sends E to the quiet whitelist (refusal is
// always safe):
//   (a) G is in the head's fork chain - the head sits inside one of G's
//       arms, so taking E's arm skips the head on that pass and the head
//       is re-reached only around a loop's back edge.  Without it, E's
//       arm's join reaches the head on the same pass with L stale
//       (range59's shape).
//   (b) li is strictly before G's condition in walk order - li is not
//       inside any arm of G.  A li in a sibling arm walked before the
//       head's arm fails this: the trip that takes it runs the hazard and
//       a later trip takes the head's arm with L stale (range60, the
//       controller's corner).
//   (c) li is dominated by the body top of G's INNERMOST enclosing loop
//       Lg: li lies strictly inside Lg's body span, li sits in no open arm
//       (its fork chain is empty), and no discovered loop's head event
//       falls between Lg's head and G's condition - then every path from
//       Lg's body top to the head passes li, and re-entry through Lg's
//       back edge re-passes it.  An ancestor loop containing li does not
//       qualify: a back edge of a loop between li and G re-enters below
//       li (range61 is the W4 twin of this failure).
int len38_fork_condidx(struct Node *fork) {
  int i;
  i = 0;
  while (i < len38pren) {
    if (len38evcond[i] == 1 && len38pre[i] == fork->a) return i;
    i = i + 1;
  }
  return -1;
}

int len38_absorbed(struct Node *fork, int li, int hd) {
  int fc;
  int k;
  int j;
  struct Node *lp;
  fc = len38_fork_condidx(fork);
  if (fc < 0) return 0;
  if (li >= fc) return 0;                        // (b)
  j = 0;
  while (j < len38evfn[hd]) {                    // (a)
    if (len38evfork[hd * LEN38FORKMAX + j] == fork) break;
    j = j + 1;
  }
  if (j >= len38evfn[hd]) return 0;
  if (len38evfn[li] != 0) return 0;              // (c) li in no open arm
  lp = len38evloop[fc];
  if (!lp) return 0;
  k = len38_discfind(lp);
  if (k < 0) return 0;                           // undiscovered loop: refuse
  if (li <= len38dischead[k] || li >= len38discbody[k]) return 0;
  j = 0;
  while (j < len38discn) {                       // (c) no loop head between
    if (len38dischead[j] > len38dischead[k] && len38dischead[j] < fc)
      return 0;                                  // Lg's head and the fork's cond
    j = j + 1;
  }
  return 1;
}

// The quiet whitelist (W3): the window walk's own small grammar, wider than
// the body grammar on purpose - a store value's operators cannot change a
// length.  A read walks into its index; an index store into a direct
// non-param buf/array changes contents but not the length word.  Calls,
// borrows, push, clear and every other store to L or m refuse.  The
// post-index-writeback danger (a post-index load writes its base) is
// covered: no writeback spelling is on the list.
int len38_win_expr(struct Node *e) {
  if (!e) return 0;
  if (e->kind == NInt) return 1;
  if (e->kind == NVar) return e->sym && len38_direct_scalar(e->sym);
  if (e->kind == NIndex) {
    // a read: the base is a direct non-param buf or array name - the read
    // rule's kinds, through the named helper (single source of truth); the
    // index walks recursively
    if (!e->a || e->a->kind != NVar || !len38_direct_read(e->a->sym)) return 0;
    return len38_win_expr(e->b);
  }
  if (e->kind == NBin) {
    if (e->val != TEq && e->val != TNe && e->val != TLt && e->val != TGt
        && e->val != TLe && e->val != TGe && e->val != TAnd && e->val != TOr
        && e->val != TPlus && e->val != TMinus && e->val != TMul
        && e->val != TDiv && e->val != TPercent)
      return 0;
    return len38_win_expr(e->a) && len38_win_expr(e->b);
  }
  return 0;
}

// minode is the candidate's counter init `let m = 0`: the one store to m the
// window accepts (the re-entry paths re-run it).  Every other store to L or
// m refuses.
int len38_win_stmt(struct Node *st, struct Sym *L, struct Sym *m,
                   struct Node *minode) {
  struct Node *t;
  struct Sym *s;
  if (!st) return 0;
  if (st->kind != NAssign && st->kind != NLet) return 0;
  if (st == minode) return len38_win_expr(st->a);
  if (st->b) {
    if (st->kind != NAssign) return 0;  // an index store: the target node in b
    t = st->b;
    if (t->kind != NIndex) return 0;    // a field store refuses
    if (!t->a || t->a->kind != NVar || !t->a->sym) return 0;
    s = t->a->sym;
    if (s->isparam) return 0;
    if (s->kind != KBuf && s->kind != KArrByte && s->kind != KArrInt) return 0;
    if (!len38_win_expr(t->b)) return 0;
    return len38_win_expr(st->a);
  }
  if (!st->sym) return 0;
  if (st->sym == L || st->sym == m) return 0;
  if (!len38_direct_scalar(st->sym)) return 0;
  return len38_win_expr(st->a);
}

int len38_ev_quiet(int i, struct Sym *L, struct Sym *m, struct Node *minode) {
  if (len38evcond[i]) return len38_win_expr(len38pre[i]);
  return len38_win_stmt(len38pre[i], L, m, minode);
}

// f is kept for the interface shape (Tasks 3-5 hook the window walk and the
// grammars it calls); the check itself runs over the completed walk.
int len38_window_ok(struct Fn *f, struct Node *loop) {
  int i;
  int k;
  int hd;
  int li;
  int mi;
  int kc;
  int lk;
  int inloop;
  struct Node *st;
  struct Node *fork;
  struct Node *minode;
  struct Node *lp;
  struct Sym *m;
  struct Sym *L;
  struct Sym *fb;
  m = loop->a->a->sym;
  L = loop->a->b->sym;
  kc = len38_discfind(loop);
  if (kc < 0) return 0;
  hd = len38dischead[kc];
  // W1: the last `let L = len fb` before the head; fb a direct non-param buf
  li = -1;
  fb = 0;
  i = 0;
  while (i < hd) {
    st = len38pre[i];
    if (st->kind == NLet && st->sym == L && !st->b
        && st->a && st->a->kind == NLen && st->a->a
        && st->a->a->kind == NVar && st->a->a->sym
        && len38_direct_buf(st->a->a->sym)) {
      li = i;
      fb = st->a->a->sym;
    }
    i = i + 1;
  }
  if (li < 0) return 0;
  // W1's window starts at the last li in walk order.  It must be on the
  // head's fork path and in an ancestor loop (or no loop): a nested sibling
  // loop can be skipped on a later pass, leaving L stale.  Refuse that shape
  // rather than treating its text position as a capture on every path.
  if (!len38_init_onpath(li, kc)) return 0;
  len38wfb = fb;
  // W2: exactly one `let m = 0` in the forward slice
  mi = -1;
  i = li + 1;
  while (i < hd) {
    if (len38_counter_init(len38pre[i], m)) {
      if (mi >= 0) return 0;
      mi = i;
    }
    i = i + 1;
  }
  if (mi < 0) return 0;
  // W2 has the same path requirement as W1: a counter init in a sibling
  // nested loop is not a reset on every path to the candidate head.
  if (!len38_init_onpath(mi, kc)) return 0;
  minode = len38pre[mi];
  // W3 over the forward slice: on-path events through the quiet whitelist;
  // arm events the path does not take absorbed per W5 or walked
  i = li + 1;
  while (i < hd) {
    if (len38_ev_onpath(i, hd)) {
      if (!len38_ev_quiet(i, L, m, minode)) return 0;
    }
    else {
      fork = len38_ev_divfork(i, hd);
      if (!fork || !len38_absorbed(fork, li, hd)) {
        if (!len38_ev_quiet(i, L, m, minode)) return 0;
      }
    }
    i = i + 1;
  }
  // W4 (re-review round 2): the inloop SKIP tests only the candidate's
  // INNERMOST enclosing loop.  li inside its body span means every path
  // back to the head re-enters that body top past li - block scoping keeps
  // li on the way to the head, and the W1 on-path test keeps li on the
  // trunk - and the window resets on re-entry.  An ancestor containing li
  // does not qualify for the skip: the innermost loop's back edge re-enters
  // below li, so a length-changing event after the candidate inside that
  // body (range61's clear fb) would never be re-judged once an ancestor
  // made the skip vacuous.  But the skip's RANGE is the OUTERMOST enclosing
  // loop's body end: re-entry can happen at ANY ancestor's back edge, and a
  // re-entry at an ancestor Lm's back edge descends from Lm's head to the
  // candidate without re-passing li (li above Lm's body top, or in a
  // sibling branch), so any hazard in Lm's body between the candidate and
  // Lm's latch runs with stale L (range62/63's middle-ancestor clear fb).
  // Only the outermost range covers every ancestor's body.  The range is
  // judged with W3's per-event treatment - on-path events must be quiet,
  // off-path events absorbed or quiet - not plain-quiet: argwalk's loop 43
  // would otherwise over-refuse, its else-arm break at :58 sitting inside
  // the outermost range but off-path and absorbed (if38).  The candidate's
  // own span rides behind the head gate and the body grammar.
  // The candidate's innermost enclosing loop is its discovery parent:
  // len38evloop[hd] would be the candidate itself (the head-condition
  // event is recorded with curloop pointing at the loop being
  // discovered).
  lp = len38discpar[kc];
  k = -1;
  inloop = 0;
  if (lp) {
    k = len38_discfind(lp);
    if (k < 0) return 0;      // an undiscovered enclosing loop: refuse
    if (li > len38dischead[k] && li < len38discbody[k]) inloop = 1;
  }
  // the W4 range: the outermost enclosing loop's body end
  lk = -1;
  lp = len38discpar[kc];
  while (lp) {
    k = len38_discfind(lp);
    if (k < 0) return 0;      // an undiscovered enclosing loop: refuse
    lk = k;
    lp = len38discpar[k];
  }
  if (lk >= 0 && !inloop) {
    i = li + 1;
    while (i < len38discbody[lk]) {
      if (i < hd || i >= len38discbody[kc]) {
        if (len38_ev_onpath(i, hd)) {
          if (!len38_ev_quiet(i, L, m, minode)) return 0;
        }
        else {
          fork = len38_ev_divfork(i, hd);
          if (!fork || !len38_absorbed(fork, li, hd)) {
            if (!len38_ev_quiet(i, L, m, minode)) return 0;
          }
        }
      }
      i = i + 1;
    }
  }
  return 1;
}

// Phase 2's per-loop gate: the head shape and the direct scalars stay the
// first test; the window law replaces the old prefix scan, and its quiet
// whitelist is the call gate - every NCall/NBorrow on the path refuses
// there.  What remains whole-function is len38_fn_borrow_risk: borrowed
// params and NBorrow lifetimes.  The body/latch/guard proof is untouched.
int len38_cand(struct Fn *f, struct Node *loop, int eligible) {
  int i;
  struct Sym *m;
  struct Sym *L;
  if (!eligible || len38n >= LEN38MAX || !loop || !loop->a
      || loop->a->kind != NBin || loop->a->val != TLt
      || !loop->a->a || loop->a->a->kind != NVar || !loop->a->a->sym
      || !loop->a->b || loop->a->b->kind != NVar || !loop->a->b->sym)
    return 0;
  m = loop->a->a->sym;
  L = loop->a->b->sym;
  if (!len38_direct_scalar(m) || !len38_direct_scalar(L)) return 0;
  if (!len38_window_ok(f, loop)) return 0;
  if (len38_fn_borrow_risk(f)) return 0;
  len38cb = len38wfb; len38cL = L; len38cm = m; len38cbad = 0;
  len38tmpn = 0; len38clatch_seen = 0;
  len38clatch = len38_final_latch(loop->b, m);
  if (!len38clatch) return 0;
  len38_body_list(loop->b);
  if (len38cbad || len38clatch_seen != 1 || len38tmpn == 0) return 0;
  len38loop[len38n] = loop;
  len38base[len38n] = len38wfb;
  len38counter[len38n] = m;
  len38ng[len38n] = len38tmpn;
  for (i = 0; i < len38tmpn; i = i + 1)
    len38guards[len38n * LEN38MAXG + i] = len38tmpg[i];
  len38n = len38n + 1;
  return 1;
}

// Phase 39, phase 1: one ordered walk of the whole function.  Every statement
// and every while/if condition becomes an event; loops are discovered with
// their head index, body span and parent loop.  No eligibility test runs here
// and nothing is refused mid-walk: phase 2 proves each discovered loop against
// the completed event list.  Events keep arriving past a loop's end - the
// window restarts at every L init, found per candidate - so the old
// prebase/depth segment resets are gone.

int len38_evadd(struct Node *nd, int cond) {
  int j;
  // Both caps are hard stops: prefix_bad is sticky, so an overflowing walk
  // refuses every candidate instead of proving over a truncated list.
  if (len38pren >= LEN38PREMAX) { len38prefix_bad = 1; return 0; }
  if (len38curn >= LEN38FORKMAX) { len38prefix_bad = 1; return 0; }
  len38pre[len38pren] = nd;
  len38evcond[len38pren] = cond;
  len38evloop[len38pren] = len38curloop;
  len38evfn[len38pren] = len38curn;
  j = 0;
  while (j < len38curn) {
    len38evfork[len38pren * LEN38FORKMAX + j] = len38curfork[j];
    len38evfarm[len38pren * LEN38FORKMAX + j] = len38curfarm[j];
    j = j + 1;
  }
  len38pren = len38pren + 1;
  return 1;
}

int len38_collect_stmt(struct Fn *f, struct Node *st);
int len38_collect(struct Fn *f, struct Node *cells);

int len38_collect_child(struct Fn *f, struct Node *cells) {
  while (cells) {
    len38_collect_stmt(f, cells->a);
    cells = cells->b;
  }
  return 0;
}

int len38_collect_stmt(struct Fn *f, struct Node *st) {
  struct Node *oldloop;
  int i;
  int k;
  if (!st) return 0;
  if (st->kind == NWhile) {
    // Discover the loop, then walk its body with curloop pointing at it: the
    // head condition event lands at dischead[k], the body span ends at
    // discbody[k].  Past the discovery cap the loop is skipped whole - and
    // the walk is poisoned: prefix_bad is sticky, so every candidate
    // refuses.  Skipping silently would prove over a truncated list: W4's
    // range reaches past the head to the enclosing loop's body end, and a
    // skipped loop's events can fall in an earlier candidate's W4 range,
    // absent from the list (the old skip-safety argument covered only the
    // forward slice).  Unreachable in today's corpus (needs 65+ loops in
    // one function), but overflow refuses, never proves.
    k = len38discn;
    if (k >= LEN38DISCMAX) { len38prefix_bad = 1; return 0; }
    // Claim the slot before the body walk: nested loops discovered inside
    // the body must land in later slots, not overwrite this one.
    len38discn = k + 1;
    len38disc[k] = st;
    len38discpar[k] = len38curloop;
    len38dischead[k] = len38pren;
    oldloop = len38curloop;
    len38curloop = st;
    len38_evadd(st->a, 1);
    len38_collect_child(f, st->b);
    len38discbody[k] = len38pren;
    len38curloop = oldloop;
    return 0;
  }
  if (st->kind == NIf) {
    // The condition is an event on every path.  The arms record their events
    // with the open fork chain, so phase 2 can tell an on-path event from an
    // arm the candidate's path never takes (the W5 absorption test).
    len38_evadd(st->a, 1);
    if (len38curn >= LEN38FORKMAX) { len38prefix_bad = 1; return 0; }
    i = len38curn;
    len38curfork[i] = st;
    len38curfarm[i] = 1;
    len38curn = i + 1;
    len38_collect_child(f, st->b);
    len38curfarm[i] = 2;
    len38_collect_child(f, st->c);
    len38curn = i;
    return 0;
  }
  if (st->kind == NRegion || st->kind == NBlock) {
    len38_collect(f, st->a);
    return 0;
  }
  len38_evadd(st, 0);
  return 0;
}

int len38_collect(struct Fn *f, struct Node *cells) {
  return len38_collect_child(f, cells);
}

// Phase 2: the walk is complete; now prove every discovered loop against the
// window law.  Discovery order is walk order, and a sticky prefix_bad refuses
// everything once the walk overflowed.
int len38_scan(struct Fn *f) {
  int i;
  len38n = 0; len38act = -1; len38pren = 0;
  len38prefix_bad = 0; len38discn = 0;
  len38curn = 0; len38curloop = 0;
  len38_collect(f, f->body);
  i = 0;
  while (i < len38discn) {
    len38_cand(f, len38disc[i], !len38prefix_bad);
    i = i + 1;
  }
  return len38n;
}

int len38_find(struct Node *loop) {
  int j;
  j = 0;
  while (j < len38n) { if (len38loop[j] == loop) return j; j = j + 1; }
  return -1;
}

int len38_guard(struct Node *e) {
  int c;
  int i;
  if (len38act < 0 || !e || e->kind != NIndex || !e->a
      || e->a->kind != NVar || !e->a->sym || !e->b
      || e->b->kind != NVar || !e->b->sym) return 0;
  c = len38act;
  if (!len38_direct_buf(len38base[c]) || e->a->sym != len38base[c]
      || e->b->sym != len38counter[c]) return 0;
  for (i = 0; i < len38ng[c]; i = i + 1)
    if (len38guards[c * LEN38MAXG + i] == e) return 1;
  return 0;
}

// a[i] = v: index first (its trap wants r0), the value after, the store last.
// From Task 3 the target may be an element of a struct array: it takes a WHOLE
// value (a[i] = P {..}), the two-phase whole-place copy emit_pstore runs.
int emit_ixstore(struct Node *nd) {
  struct Sym *s;
  struct Node *bx;
  struct Sym *b27c;
  int lok;
  int k;
  bx = nd->b;                                 // (the check pass proved this chain)
  s = bx->a->sym;
  if (s && s->sdef) {                         // a whole-element store goes to the
    if (!nd->a || nd->a->kind != NStructNew)  // place, not a word: a scalar that
      return kerr(nd->line,                 // reached this far is a checker gap,
                  "internal: an element store wants a whole value");   // refused
    return emit_pstore(nd);                   // loudly, as everywhere in emit
  }                                           // (s->sdef is the kind-11 test here:
                                                // a byte or int array carries none)
  if (s->kind == KBuf || s->kind == KBufOwn) {  // runtime bounds against len, then
    emit_expr(nd->b->b);                      // the byte lands at data[len..]
    if (bx->a->kind == NVar)                  // a name's slot, or a KBuf field's
      var_base(1, s);                         // word via the walk plus load
    else if (emit_hdr_addr(1, bx->a))         // (p.b[i] = v, phase 10: the
      return 1;                               // stamped chain answers the header,
    oput("\tldr\tr2, [r1]\n");                // never a wrong frame slot)
    oput("\tcmp\tr0, r2\n");
    lok = labn;
    labn = labn + 1;
    ol1("\tblo.w\tkL%d\n", lok);
    ol1("\tb.w\tkL%d\n", get_dyntrap());
    ol1("kL%d:\n", lok);
    oput("\tpush\t{r0}\n");
    emit_expr(nd->a);
    oput("\tpop\t{r1}\n");
    if (bx->a->kind == NVar) var_base(2, s);
    else if (emit_hdr_addr(2, bx->a)) return 1;
    oput("\tldr\tr3, [r2, #8]\n");
    oput("\tadds\tr3, r3, r1\n");
    oput("\tstrb\tr0, [r3]\n");
    return 0;
  }
  emit_expr(nd->b->b);
  emit_bounds(nd->line, s->size);
  oput("\tpush\t{r0}\n");
  emit_expr(nd->a);
  oput("\tpop\t{r1}\n");
  b27c = b27_match(s, nd->b->b);               // rule 19 (fire): the guard above
  if (b27c) {                                  // and the store below stay today's;
    k = b27_poff(b27c);                        // the cursor already holds base +
    if (k) ol1("\tldr\tr2, [r7, #%d]\n", k);   // index*stride: plain fetch, no adds
    else { var_addr(2, b27c); oput("\tldr\tr2, [r2]\n"); }
  }
  else {                                       // the rebuild is what the cursor
    var_base(2, s);                            // replaces (no per-iter scale)
    if (s->kind == KArrInt) oput("\tlsl\tr1, r1, #2\n");
    oput("\tadds\tr2, r2, r1\n");
  }
  if (s->kind == KArrByte) oput("\tstrb\tr0, [r2]\n");
  else oput("\tstr\tr0, [r2]\n");
  return 0;
}

// push b, v: grow-by-copy when full (one bump of cap*2, byte loop, header update),
// then store the byte and bump len. Only r0..r3 are used: the syscall-free stretch
// keeps everything else on the stack.
int emit_push(struct Node *nd) {
  int lb;
  lb = labn;
  labn = labn + 4;                        // lb: copy loop, +1 copy done, +2 fits, +3 fits
  if (nd->a) {                            // the place form (phase 10): the
    if (emit_hdr_addr(1, nd->a)) return 1; // header address is the field word
  } else var_base(1, nd->sym);            // (walk plus load), not the root slot
  oput("\tldr\tr2, [r1]\n");              // (a region that out-of-memory exits from              //  here never returns, so no unwind needed)
  oput("\tldr\tr3, [r1, #4]\n");
  oput("\tcmp\tr2, r3\n");
  ol1("\tblo.w\tkL%d\n", lb + 2);
  oput("\tpush\t{r1, r2, r3}\n");         // grow: hdr, len, cap on the stack
  oput("\tlsl\tr0, r3, #1\n");            // cap2
  ol1("\taddw\tr1, r9, #%d\n", DGROW);
  oput("\tldr\tr2, [r1]\n");              // the block hangs below the grow cursor
  oput("\tsubs\tr2, r2, r0\n");
  ol1("\taddw\tr1, r9, #%d\n", DCUR);
  oput("\tldr\tr1, [r1]\n");
  oput("\tcmp\tr2, r1\n");
  ol1("\tbhs.w\tkL%d\n", lb + 3);         // the cursors meet only when the pool is full
  ol1("\tb.w\tkL%d\n", get_oom());
  ol1("kL%d:\n", lb + 3);
  ol1("\taddw\tr1, r9, #%d\n", DGROW);
  oput("\tstr\tr2, [r1]\n");              // commit the grow cursor: no region rewinds it
  oput("\tmov\tr0, r2\n");                 // the new block = the committed cursor
  oput("\tpop\t{r2}\n");                    // pops return the pushed words lowest
  oput("\tpop\t{r1}\n");                    // first: hdr, len, cap. r0 is the new
  oput("\tpop\t{r3}\n");                    // block, r1 the copy's byte count
  oput("\tpush\t{r0, r2}\n");              // keep the new block and the header
  oput("\tldr\tr3, [r2, #8]\n");           // old block
  ol1("kL%d:\n", lb);
  oput("\tcmp\tr1, #0\n");
  ol1("\tbeq.w\tkL%d\n", lb + 1);
  oput("\tldrb\tr2, [r3]\n");              // old (r3) into new (r0), byte by byte
  oput("\tstrb\tr2, [r0]\n");
  oput("\tadd\tr3, #1\n");
  oput("\tadd\tr0, #1\n");
  oput("\tsub\tr1, #1\n");
  ol1("\tb.w\tkL%d\n", lb);
  ol1("kL%d:\n", lb + 1);
  oput("\tpop\t{r0, r2}\n");               // the same list: the same registers back
  oput("\tstr\tr0, [r2, #8]\n");           // data = new
  oput("\tldr\tr3, [r2, #4]\n");
  oput("\tlsl\tr3, r3, #1\n");
  oput("\tstr\tr3, [r2, #4]\n");           // cap follows the block: push tests against it
  ol1("kL%d:\n", lb + 2);
  emit_expr(nd->b);                       // the value, then the store and len += 1
  if (nd->a) {                            // the header again: recomputed the
    if (emit_hdr_addr(1, nd->a)) return 1; // same way (a name keeps its exact
  } else var_base(1, nd->sym);            // old two words - the goldens)
  oput("\tldr\tr2, [r1]\n");
  oput("\tldr\tr3, [r1, #8]\n");
  oput("\tadds\tr3, r3, r2\n");
  oput("\tstrb\tr0, [r3]\n");
  oput("\tadd\tr2, #1\n");
  oput("\tstr\tr2, [r1]\n");
  return 0;
}

int emit_clear(struct Node *nd) {
  if (nd->a) {                            // clear p.b (phase 10): the place form
    if (emit_hdr_addr(0, nd->a)) return 1; // reads the header through the field
  } else var_base(0, nd->sym);
  imm(1, 0);
  oput("\tstr\tr1, [r0]\n");              // len = 0: the bytes stay, unreachable
  return 0;
}

// The one-Buf deep-copy recipe: r1 holds the SOURCE's header address on entry;
// r0 ends as a fresh header whose block hangs below DGROW exactly like a push
// growth (checked against DCUR the other way, committed so no region rewind
// can reach it): the clone's bytes outlive the regions its name does - one
// more entry in the documented leak model, so the clone can grow past the
// source's view and never touches it. src: the name clone's Sym, whose header
// the recipe reloads through var_base after the bump - the phase-4 bytes the
// goldens pin, instruction for instruction; 0 for a place or a deep-walk
// field, which has no Sym to reload from, parks {r1} under the recipe's own
// pushes and reads the header back through [sp, #8]. Only the final unwind
// then differs (16 instead of 12) - names keep byte identity. The fresh
// header/base ends in r0, so the let, the argument, the rebind and the
// deep-walk field store all ride the existing store.
static int emit_clone_buf(struct Sym *src) {
  int lok;
  if (!src) oput("\tpush\t{r1}\n");         // park the source header
  oput("\tldr\tr0, [r1, #4]\n");        // cap: the clone copies the capacity,
  oput("\tadd\tr0, #3\n");              // ALLOCATES it rounded to a word: a
  oput("\tbic.w\tr0, r0, #3\n");        // reserve-made cap % 4 != 0 block
  oput("\tldr\tr3, [r1, #8]\n");        // would let the ceil(len) word-copy's
                                        // padding spill up onto the previous
                                        // commit's first byte (phase 12 fix
                                        // wave: pinned by clonespill); r3 (the
                                        // source block) rides the alloc below
  ol1("\taddw\tr1, r9, #%d\n", DGROW);  // r3 (the source block) rides the
  oput("\tldr\tr1, [r1]\n");            // alloc untouched below
  oput("\tsubs\tr1, r1, r0\n");         // the new block hangs below DGROW
  ol1("\taddw\tr0, r9, #%d\n", DCUR);
  oput("\tldr\tr0, [r0]\n");
  oput("\tcmp\tr1, r0\n");              // the cursors meet only when full
  lok = labn;
  labn = labn + 4;                      // fit, loop top, loop done: three,
  ol1("\tbhs.w\tkL%d\n", lok);          // reserved before the bump so its
  ol1("\tb.w\tkL%d\n", get_oom());      // own labels cannot land on them
  ol1("kL%d:\n", lok);
  ol1("\taddw\tr0, r9, #%d\n", DGROW);
  oput("\tstr\tr1, [r0]\n");            // commit the grow cursor
  oput("\tpush\t{r1, r3}\n");           // the new block, the source block
  emit_bump(12);                        // the fresh header
  if (src) var_base(1, src);            // the source header again, the
  else oput("\tldr\tr1, [sp, #8]\n");   // name's own door or the parked word
  oput("\tldr\tr2, [r1]\n");            // the header {len, cap, block}
  oput("\tstr\tr2, [r0]\n");
  oput("\tldr\tr2, [r1, #4]\n");
  oput("\tstr\tr2, [r0, #4]\n");
  oput("\tldr\tr2, [sp]\n");
  oput("\tstr\tr2, [r0, #8]\n");
  oput("\tldr\tr2, [r0]\n");            // copy ceil(len) bytes by words:
  oput("\tadd\tr2, #3\n");              // the round-up stays inside the
  oput("\tbic.w\tr2, r2, #3\n");        // rounded block (ceil4(cap) >=
  oput("\tldr\tr1, [sp]\n");            // ceil4(len)), so neither side reads
  oput("\tadds\tr2, r1, r2\n");         // or writes a byte it does not own
  oput("\tpush\t{r2}\n");
  oput("\tldr\tr3, [sp, #8]\n");        // the source block: the bump filled
  ol1("kL%d:\n", lok + 1);              // its block with r3 - read it back
  oput("\tldr\tr2, [sp]\n");
  oput("\tcmp\tr1, r2\n");
  ol1("\tbhs.w\tkL%d\n", lok + 2);
  oput("\tldr\tr2, [r3]\n");
  oput("\tstr\tr2, [r1]\n");
  oput("\tadd\tr3, #4\n");
  oput("\tadd\tr1, #4\n");
  ol1("\tb.w\tkL%d\n", lok + 1);
  ol1("kL%d:\n", lok + 2);
  if (src) oput("\tadd\tsp, #12\n");    // the limit, the block, the source:
  else oput("\tadd\tsp, #16\n");        // plus the parked header (no Sym)
  return 0;                             // r0 (the header) is the value
}

// The clone-deep field walk, recursing exactly like emit_seed_def: base
// accumulates byte offsets from the BLOCK being cloned, and the two block
// bases wait on the stack under every clobber - [sp] is the fresh
// (destination) block, [sp, #4] the source's. The recipe clobbers r0-r3, so
// each leaf reloads its addresses from the stack; the recipe's own pushes are
// balanced, so the bases sit where they were after every field. A KBuf leaf
// deep-copies through the recipe: the source header is its field word's
// CONTENTS, and the copy's fresh header lands in the destination's field word
// - a fresh header per field, so a push through the clone's field can never
// reach the source's bytes. An owning nested struct recurses with this same
// walk from its offset. Everything else is BYTES: scalars and non-owning
// nested structs, which hold no Buf at all (def_owns is transitive, and
// parse keeps arrays out of struct fields), so the word-copy can never
// alias a header or a block. Label budget: labn is uncapped (builder-check
// verified) and each field's recipe and bump take their own rows.
static int emit_clone_walk(struct SDef *d, int base) {
  struct Sym *fs;
  int off;
  int lok;
  fs = d->fields;
  off = base;
  while (fs) {
    if (fs->kind == KBuf) {
      oput("\tldr\tr1, [sp, #4]\n");
      if (off) ol1("\taddw\tr1, r1, #%d\n", off);
      oput("\tldr\tr1, [r1]\n");                // the source header address
      emit_clone_buf(0);                        // deep copy: r0 the fresh one
      oput("\tldr\tr2, [sp]\n");
      if (off) ol1("\tstr\tr0, [r2, #%d]\n", off);
      else oput("\tstr\tr0, [r2]\n");
    } else if (fs->kind == KStruct && fs->sdef && def_owns(fs->sdef)) {
      if (emit_clone_walk(fs->sdef, off)) return 1;
    } else {
      oput("\tldr\tr1, [sp, #4]\n");            // a word copy, emit_wcopy's
      if (off) ol1("\taddw\tr1, r1, #%d\n", off);   // shape between two stack
      oput("\tldr\tr2, [sp]\n");                // addresses
      if (off) ol1("\taddw\tr2, r2, #%d\n", off);
      imm2(3, fs->size);
      lok = labn;
      labn = labn + 2;
      ol1("kL%d:\n", lok);
      oput("\tldr\tr0, [r1]\n");
      oput("\tstr\tr0, [r2]\n");
      oput("\tadd\tr1, #4\n");
      oput("\tadd\tr2, #4\n");
      oput("\tsubs\tr3, #4\n");
      ol1("\tbne.w\tkL%d\n", lok);
    }
    off = off + fs->size;
    fs = fs->next;
  }
  return 0;
}

// clone o in r; for an OWNING struct by name: a fresh block, then the walk -
// the checker refused a dead field door first (the stale word still points at
// the split destination's block: copying it would mint the alias clone must
// never create). Seed FIRST - the bump's zeroes are header address 0, readable
// flash - so every owning field carries a real null header before the walk
// overwrites each seed with the deep copy's own; a field never sits unread at
// flash address 0. The two bases stay pushed for the whole walk; the fresh
// block is the value, as the plain struct clone's pop leaves it.
static int emit_clone_struct(struct Node *nd) {
  struct SDef *d;
  d = nd->a->sym->sdef;
  if (emit_src_addr(nd->a)) return 1;           // the source block base
  oput("\tpush\t{r0}\n");                       // the source, under the walk
  emit_bump(d->size);                           // the fresh block
  oput("\tpush\t{r0}\n");                       // the destination, under it all
  emit_seed_def(d, 0);                          // seed-first, at [sp]
  if (emit_clone_walk(d, 0)) return 1;
  oput("\tldr\tr0, [sp]\n");                    // the new base is the value
  oput("\tadd\tsp, #8\n");
  return 0;
}

// clone: the only copy. The fresh value bumps like any new one; a Buf's
// header comes from the region's DCUR and its BLOCK from DGROW (see the
// helper above), and the new base/header ends in r0, so the let, the argument
// and the rebind positions all ride the existing store.
int emit_clone(struct Node *nd) {
  struct Sym *s;
  int sz; int lok;
  if (place_holds_value(nd->a)) {                  // clone p.b in r; - a place's
    if (nd->a->sym->kind != KBuf && nd->a->sym->kind != KBufOwn)
      return kerr(nd->line,                        // bytes out and back: the
        "clone wants a buf, struct or array name");   // helper on ONE field, the
    if (emit_hdr_addr(1, nd->a)) return 1;         // source's door stays LIVE.
    return emit_clone_buf(0);                      // The checker's NClone arm
  }                                                // admits a buf PLACE only: a
  s = nd->a->sym;                         // (the check pass proved the operand)
  if (s && s->kind == KStruct && s->sdef && def_owns(s->sdef))
    return emit_clone_struct(nd);           // clone o in r; (an OWNING struct
                                            // by name): the deep copy - fresh
                                            // block, fresh header + block per
                                            // owning field, nested owning
                                            // recursed, the rest word-copied
  if (s->kind == KBuf || s->kind == KBufOwn) {
    var_base(1, s);                       // r1 = the source header
    return emit_clone_buf(s);             // the recipe, phase 4's own bytes
  }
  sz = s->size;                           // a struct: the whole block - an owned
  if (s->kind == KArrInt) sz = 4 * s->size;   // param (KStructB) never travels, so
  if (s->kind == KStructB) sz = 0;        // this is Task 1's field-byte sum, and
  if (is_arr_struct(s)) sz = s->size * s->sdef->size;   // a struct array (Task 3)
                                          // clones at elements x element-bytes
  emit_bump(sz);                          // (a byte array copies byte by byte)
  oput("\tpush\t{r0}\n");                 // the new base, under the loop
  var_base(1, s);
  imm2(2, sz);
  oput("\tadds\tr2, r1, r2\n");           // the source's end
  lok = labn;
  labn = labn + 2;
  ol1("kL%d:\n", lok);
  oput("\tcmp\tr1, r2\n");
  ol1("\tbhs.w\tkL%d\n", lok + 1);
  if (s->kind == KArrByte) {
    oput("\tldrb\tr3, [r1]\n");
    oput("\tstrb\tr3, [r0]\n");
    oput("\tadd\tr1, #1\n");
    oput("\tadd\tr0, #1\n");
  } else {
    oput("\tldr\tr3, [r1]\n");
    oput("\tstr\tr3, [r0]\n");
    oput("\tadd\tr1, #4\n");
    oput("\tadd\tr0, #4\n");
  }
  ol1("\tb.w\tkL%d\n", lok);
  ol1("kL%d:\n", lok + 1);
  oput("\tpop\t{r0}\n");                  // the new base is the value
  return 0;
}

int emit_assign(struct Node *nd) {
  // Moving a field's value out (let z = p.b; z = p.b;) is a split: the one
  // Buf's bytes leave the struct's words - that codegen lands with the split
  // lowerings. p.b = q; needs none: the field's word takes over q's header
  // address - it rides the plain field store below. p.g = <whole value>;
  // moves a whole struct's bytes INTO the field's storage: also a split.
  if ((nd->kind == NLet || nd->kind == NAssign) && !nd->b && place_holds_value(nd->a)) {
    if (!nd->sym) return kerr(nd->line, "no such name");   // the check pass is the gate
    if (nd->a->sym->kind != KBuf && nd->a->sym->kind != KBufOwn)
      return kerr(nd->line,                  // the checker keeps a whole nested
        "internal: a whole place does not split like a Buf");   // struct place out of
    emit_hdr_addr(0, nd->a);                 // here: the split arms only ever see
    nd->sym->esc = 1;                        // census ESCAPING (NOTES 1253): the
    var_addr(1, nd->sym);                    // a KBuf terminal. The split value is
    oput("\tstr\tr0, [r1]\n");               // ONE word: the field word's CONTENTS
    return 0;                                // (the header address) land in z's
  }                                          // slot, where every Buf reader finds
                                             // a plain KBuf name. No new surface:
                                             // z's len/index/push/reserve/clear/
                                             // lend all read that slot exactly as
                                             // a let-literal Buf's does.
  if (nd->b && nd->a && nd->a->kind == NStructNew
      && (nd->b->kind == NDot || nd->b->kind == NIndex))
    return emit_pstore(nd);                   // the whole-place store goes to the
                                              // place, not to emit_alloc (which
                                              // would bump a fresh block under the
                                              // target's own frame slot)
  if (nd->kind == NLet && nd->a && sret_call(nd->a)) return emit_sret_bind(nd);
                                              // the binding law's site: a struct
                                              // call's value lands in the let's
                                              // own fresh block (assigns of one
                                              // were refused: rebind the name)
  if (nd->a && (nd->a->kind == NArrNew || nd->a->kind == NBufNew
                || nd->a->kind == NStructNew
                || (nd->a->kind == NStr && nd->a->s2))) return emit_alloc(nd);
  if (nd->b && nd->b->kind == NDot) return emit_fstore(nd);
  if (nd->b) return emit_ixstore(nd);
  if (!nd->sym) return kerr(nd->line, "no such name");   // the check pass is the gate;
  if (optO) {
    // -O and -Os: value first, then the store. The plain shape below parks
    // the slot address on the stack across the right side; when that side
    // holds a bounds check, its branch stops optk from folding the park away,
    // and promote then drops the slot because its address is still taken. So
    // every hot `h = h + a[i]` kept h in the frame. A name's address is fixed
    // (r7 or r9 plus a constant) and no right side can change it, so nothing
    // has to be evaluated before the value.
    emit_expr(nd->a);                       // errors ride nerr, as below
    if (!nd->sym->isstatic && !nd->sym->isparam && 4 * (nd->sym->off + 1) <= 255) {
      if (slot_ok(nd->sym->off)) return 1;
      return ol1("\tstr\tr0, [r7, #-%d]\n", 4 * (nd->sym->off + 1));
    }
    if (var_addr(1, nd->sym)) return 1;     // statics, params, far slots
    oput("\tstr\tr0, [r1]\n");
    return 0;
  }
  var_addr(0, nd->sym);                                   // this is the belt
  oput("\tpush\t{r0}\n");
  emit_expr(nd->a);
  oput("\tpop\t{r1}\n");
  oput("\tstr\tr0, [r1]\n");
  return 0;
}

char *neg_cc(char *cnd);

// r0 = 1 or 0 by the test of r0 against 0 (cc's shape for !x and for the
// normalisation after an && / || right side)
int emit_norm01(char *cnd) {
  char b[64];
  oput("\tcmp\tr0, #0\n");
  sprintf(b, "\tite\t%s\n", cnd); oput(b);
  sprintf(b, "\tmov%s\tr0, #1\n", cnd); oput(b);
  sprintf(b, "\tmov%s\tr0, #0\n", neg_cc(cnd)); oput(b);
  return 0;
}

// the two-arm move cc emits around a comparison: set the flags against r1 op r0,
// then r0 = 1 or 0 by the condition
int emit_cc(char *cnd) {
  char b[64];
  oput("\tcmp\tr1, r0\n");
  sprintf(b, "\tite\t%s\n", cnd); oput(b);
  sprintf(b, "\tmov%s\tr0, #1\n", cnd); oput(b);
  sprintf(b, "\tmov%s\tr0, #0\n", neg_cc(cnd)); oput(b);
  return 0;
}

char *neg_cc(char *cnd) {
  if (!strcmp(cnd, "eq")) return "ne";
  if (!strcmp(cnd, "ne")) return "eq";
  if (!strcmp(cnd, "lt")) return "ge";
  if (!strcmp(cnd, "ge")) return "lt";
  if (!strcmp(cnd, "gt")) return "le";
  return "gt";                                    // le
}

// && and || with the right side skipped when the answer is already known, the
// result normalised to 1/0 on both paths (each operand may set the flags itself,
// so the taken branch decides, never fallthrough flags)
int emit_logic(struct Node *e, int isor) {
  char b[64];
  int l1, l2;
  l1 = labn;
  l2 = labn + 1;
  labn = labn + 2;
  emit_expr(e->a);
  oput("\tcmp\tr0, #0\n");
  sprintf(b, isor ? "\tbeq.w\tkL%d\n" : "\tbne.w\tkL%d\n", l1);
  oput(b);
  sprintf(b, isor ? "\tmovs\tr0, #1\n" : "\tmovs\tr0, #0\n");
  oput(b);
  ol1("\tb.w\tkL%d\n", l2);
  ol1("kL%d:\n", l1);
  emit_expr(e->b);
  emit_norm01("ne");
  ol1("kL%d:\n", l2);                           // the short-circuit lands here too
  return 0;
}

// the value of e in r0
// the element's address in r1 (Task 3): the index with its bounds trap, scaled by
// the element's BYTE size and folded onto the array's base. Bounds stay element-
// count, the scale is bytes - the two numbers the array's Sym carries. The check
// pass proved the chain, so the root is a single NVar of a struct array.
int emit_eaddr(struct Node *pl) {
  struct Sym *s;
  struct Node *root;
  int esz;
  root = pl;
  if (emit_expr(pl->b)) return 1;
  if (root->a && root->a->kind == NIndex)
    return kerr(pl->line, "internal: element of an element");
  s = root->a && root->a->kind == NVar ? root->a->sym : 0;
  if (!s || !s->sdef) return kerr(pl->line, "internal: no type on this element");
  emit_bounds(pl->line, s->size);
  esz = s->sdef->size;
  var_base(1, s);
  if (esz == 4) oput("\tlsl\tr0, r0, #2\n");
  else if (esz != 1) { imm2(2, esz); oput("\tmuls\tr0, r2\n"); }
  oput("\tadds\tr1, r1, r0\n");
  return 0;
}

int emit_expr(struct Node *e) {
  char m[300];
  struct Sym *ebs;
  struct Sym *b27c;
  struct SDef *d;
  struct Node *p;
  int lok;
  int off;
  if (!e) return imm(0, 0);                   // a return with no value: 0, like cc's
  if (e->kind == NInt) return imm(0, e->val);
  if (e->kind == NPush) return emit_push(e);
  if (e->kind == NClear) return emit_clear(e);
  if (e->kind == NLen && e->a && e->a->kind == NVar) {   // len of a name: a buf's
    ebs = e->a->sym;                                      // header word, an array's
    if (ebs->kind == KBuf || ebs->kind == KBufOwn) {     // compile-time count
      var_base(0, ebs);
      oput("\tldr\tr0, [r0]\n");
      return 0;
    }
    return imm(0, ebs->size);
  }
  if (e->kind == NLen && is_buf_place(e->a)) {          // len p.b (phase 10): the
    if (emit_hdr_addr(0, e->a)) return 1;               // header the place answers
    return oput("\tldr\tr0, [r0]\n");                   // with, word zero: the
  }                                                     // name arm's own two words
                                                        // behind the extra walk
  if (e->kind == NStr) return str_addr(e->off);           // registered by the pre-walk
  if (e->kind == NLen) return imm(0, e->a->val);       // check proved the child NStr
  if (e->kind == NBorrow) {                   // a borrow is its array's base; a Buf's
    if (is_buf_place(e->a)) {                 // syscall argument is its bytes, while
      if (emit_hdr_addr(0, e->a)) return 1;   // an owned param lends the same bytes.
      if (!e->off && !emret)                  // &p.b (phase 10): the borrow LOADS
        oput("\tldr\tr0, [r0, #8]\n");         // the field word, and the lend
      return 0;                               // travels through the HEADER address
    }                                         // (the walk plus one load) - never
    var_base(0, e->sym);                      // &field: the walk alone would hand
    if (e->a) {                               // the syscall or callee the field
      off = 0;                                // offsets to the root: the same sum
      p = e->a;                               // the read and the store make, on the
      while (p->kind == NDot) {               // same base (a bare name keeps this
        if (!p->sym)                          // exact instruction text). A KBuf
          return kerr(e->line, "internal: unresolved field in a borrow path");
        off = off + p->sym->off;              // terminal took the arm above: it
        p = p->a;                             // loads the field word, it does not
      }                                       // sum onto a block and lend &field
                                              // (where the header is read: wrong,
                                              // not loud)
      if (p->kind == NIndex) {                // a borrow of an ELEMENT (&a[i], and
        if (emit_eaddr(p)) return 1;          // &a[i].t through the offsets above):
        oput("\tmov\tr0, r1\n");              // the element's own address is the
      }                                       // place; the field offset adds below
      if (off) ol1("\taddw\tr0, r0, #%d\n", off);
    }
    if (e->sym && (e->sym->kind == KBuf || e->sym->kind == KBufOwn) && !e->off && !emret)
      oput("\tldr\tr0, [r0, #8]\n");          // an fn argument is its header (Task 4).
    return 0;                                 // Phase 14 law 7: the two #8 loads above
                                              // are the LEND's bytes - a borrow RETURN
                                              // (emret, set only on the RETBorrow
                                              // return route) travels the header word
                                              // itself, so the two gates skip them
  }
  if (e->kind == NStructNew) {                // a struct literal is its block's base,
    d = def_find(e->s);                       // wherever it is read: the let path
    emit_bump(d->size);                       // above routes through emit_alloc, and
    if (def_owns(d)) {                        // a call argument rides this one. An
      oput("\tpush\t{r0}\n");                 // owning def seeds its null headers
      emit_seed_def(d, 0);                    // at this bump too (law 6 (b)).
      oput("\tpop\t{r0}\n");
    }
    return emit_fields(e, 0);                 // the fields, into the fresh block
  }
  if (e->kind == NClone) return emit_clone(e);   // the copy: a fresh header/base
                                                 // in r0, like any fresh value
  if (e->kind == NDot) {                      // p.x, and r.inner.x: the ROOT's slot
    if (!e->sym) {                            // through var_base, one load at the
      sprintf(m, "internal: unresolved field '%s'", e->s);   // path's byte offset. The
      return kerr(e->line, m);                // check stamps every NDot with its
    }                                         // field Sym: one without it is a
    if (e->sym->kind == KBuf)                 // phase 10: a BARE field read stays
      return kerr(e->line,                    // refused by the law - expr_kind
        "internal: a Buf field travels, lends or works through its place");
                                              // stamps KBuf, so the let split,
                                              // the wants/scalar families, the
                                              // contracts and the returns all
                                              // speak before emit is reached;
                                              // this belt is what keeps a
                                              // checker gap from leaking the
                                              // header word as an int. Every
                                              // legal use (len, index, push,
                                              // reserve, clear, &p.b) reads the
                                              // place through emit_hdr_addr.
    off = e->sym->off;                        // a scalar field: today's read -
    p = e->a;                                 // sum the chain's stamped byte
    while (p->kind == NDot) {                 // offsets onto the root's base.
      if (!p->sym) {                          // An old flat path keeps its
        sprintf(m, "internal: unresolved field in a path");  // number at 4 * index
        return kerr(e->line, m);
      }
      off = off + p->sym->off;
      p = p->a;
    }
    if (p->kind == NIndex) {                // a[i].x, a[i].t.b: the element's own
      if (emit_eaddr(p)) return 1;          // address (bounds and scale included)
      return ol1("\tldr\tr0, [r1, #%d]\n", off);   // lands in r1, and the summed
    }                                       // field offset loads the field from it
    if (!p->sym) { sprintf(m, "no such name '%s'", p->s); return kerr(e->line, m); }
    var_base(0, p->sym);
    return ol1("\tldr\tr0, [r0, #%d]\n", off);
  }
  if (e->kind == NIndex && is_buf_place(e->a)) {    // p.b[i], r.g.b[i] (phase 10):
    emit_expr(e->b);                                // the name arm's runtime bounds
    if (emit_hdr_addr(1, e->a)) return 1;           // against the header's len,
    oput("\tldr\tr2, [r1]\n");                      // with the place's walk and
    oput("\tcmp\tr0, r2\n");                        // final load answering the
    lok = labn;                                     // header where a name's slot
    labn = labn + 1;
    ol1("\tblo.w\tkL%d\n", lok);
    ol1("\tb.w\tkL%d\n", get_dyntrap());
    ol1("kL%d:\n", lok);
    oput("\tldr\tr3, [r1, #8]\n");
    oput("\tadds\tr0, r0, r3\n");
    oput("\tldrb\tr0, [r0]\n");
    return 0;
  }
  if (e->kind == NIndex && e->a && e->a->kind == NVar) {   // the check pass kept a
    ebs = e->a->sym;                                  // borrow off a call argument
    if (ebs && (ebs->kind == KBuf || ebs->kind == KBufOwn)) {   // a buf index: bounds against
      emit_expr(e->b);                                // the header's len, runtime
      var_base(1, ebs);
      if (optO && optSpeed && ebs->kind == KBuf && len38_guard(e)) {  // phase 38
        lok = labn;                                   // keep label numbering stable
        labn = labn + 1;
        off = get_dyntrap();                          // stable number; optk drops the tail
        oput("\tldr\tr3, [r1, #8]\n");               // index and data load stay
        oput("\tadds\tr0, r0, r3\n");
        oput("\tldrb\tr0, [r0]\n");
        return 0;
      }
      oput("\tldr\tr2, [r1]\n");
      oput("\tcmp\tr0, r2\n");
      lok = labn;
      labn = labn + 1;
      ol1("\tblo.w\tkL%d\n", lok);
      ol1("\tb.w\tkL%d\n", get_dyntrap());
      ol1("kL%d:\n", lok);
      oput("\tldr\tr3, [r1, #8]\n");
      oput("\tadds\tr0, r0, r3\n");
      oput("\tldrb\tr0, [r0]\n");
      return 0;
    }
    if (ebs && (ebs->kind == KArrByte || ebs->kind == KArrInt)) {
      b27c = b27_match(ebs, e->b);             // rule 19 (fire): the guard below
      emit_expr(e->b);                         // stays byte-identical to the
      emit_bounds(e->line, ebs->size);         // refuse face; only the address
      if (b27c) {                              // formation moves to the cursor:
        off = b27_poff(b27c);                  // it holds base + index*stride,
        if (off) ol1("\tldr\tr0, [r7, #%d]\n", off);   // plain fetch, no adds
        else { var_addr(1, b27c); oput("\tldr\tr0, [r1]\n"); }
      }
      else {
        var_base(1, ebs);
        if (ebs->kind == KArrInt) oput("\tlsl\tr0, r0, #2\n");
        oput("\tadds\tr0, r0, r1\n");
      }
      if (ebs->kind == KArrByte) oput("\tldrb\tr0, [r0]\n");
      else oput("\tldr\tr0, [r0]\n");
      return 0;
    }
  }
  if (e->kind == NIndex) {
    str_addr(e->a->off);
    oput("\tpush\t{r0}\n");
    emit_expr(e->b);
    oput("\tpop\t{r1}\n");
    oput("\tadds\tr0, r1, r0\n");
    oput("\tldrb\tr0, [r0]\n");                        // the byte, zero extended
    return 0;
  }
  if (e->kind == NCall) return emit_call(e);
  if (e->kind == NVar) {
    if (!e->sym) { sprintf(m, "no such name '%s'", e->s); return kerr(e->line, m); }
    var_addr(0, e->sym);
    oput("\tldr\tr0, [r0]\n");
    return 0;
  }
  if (e->kind == NAssign) return emit_assign(e);      // a let is never a sub-expression:
                                                      // parse_stmt is nnew(NLet)'s only
                                                      // site, so emit_expr only ever
                                                      // sees the assign half of that arm
  if (e->kind == NUn) {
    emit_expr(e->a);
    if (e->val == TMinus) { oput("\tnegs\tr0, r0\n"); return 0; }
    if (e->val == TBitNot) { oput("\tmvns\tr0, r0\n"); return 0; }
    if (e->val == TNot) return emit_norm01("eq");    // !x: 1 exactly when x is zero
    return kerr(e->line, "internal: this unary op has no emit row");
  }
  if (e->kind == NBin) {
    if (e->val == TAnd) return emit_logic(e, 0);
    if (e->val == TOr) return emit_logic(e, 1);
    emit_expr(e->a);
    oput("\tpush\t{r0}\n");
    emit_expr(e->b);
    oput("\tpop\t{r1}\n");                     // left in r1, right in r0 (cc's order)
    if (e->val == TPlus) oput("\tadds\tr0, r1, r0\n");
    else if (e->val == TMinus) oput("\tsubs\tr0, r1, r0\n");
    else if (e->val == TMul) oput("\tmuls\tr0, r1\n");
    else if (e->val == TDiv) oput("\tsdiv\tr0, r1, r0\n");
    else if (e->val == TPercent) { oput("\tsdiv\tr2, r1, r0\n"); oput("\tmls\tr0, r2, r0, r1\n"); }
    else if (e->val == TBitOr) oput("\torrs\tr0, r1, r0\n");
    else if (e->val == TBitXor) oput("\teors\tr0, r1, r0\n");
    else if (e->val == TShl) oput("\tlsl.w\tr0, r1, r0\n");
    else if (e->val == TShr) oput("\tasr.w\tr0, r1, r0\n");
    else if (e->val == TRef) oput("\tands\tr0, r1, r0\n");
    else if (e->val == TEq) return emit_cc("eq");
    else if (e->val == TNe) return emit_cc("ne");
    else if (e->val == TLt) return emit_cc("lt");
    else if (e->val == TGt) return emit_cc("gt");
    else if (e->val == TLe) return emit_cc("le");
    else if (e->val == TGe) return emit_cc("ge");
    else return kerr(e->line, "internal: this binary op has no emit row");
                                // every prec-bearing token is rowed above: an
                                // unrowed one is a kiln bug, and refuses here
                                // rather than silently emitting a ge compare
    return 0;
  }
  return notyet(e);
}

// the call-site half of the static lend header (see hdr_reg): point r1 at the
// site's slot, point r0 at the literal's bytes, store the one word the image
// cannot bake - and hand the slot to the callee. No pool arithmetic: this is
// the whole cost of a lend, and a loop passing it a thousand times leaves the
// pool exactly as it found it. The slot's len and cap are already in .Ldata.
int emit_lit_hdr(struct Node *c) {
  r9_addr(1, c->off);                     // the slot, in -c mode relocated
  oput("\tpush\t{r1}\n");                 // like every other .Ldata reference
  str_addr(c->a->off);                           // and through str_addr itself
  oput("\tpop\t{r1}\n");
  oput("\tstr\tr0, [r1, #8]\n");                 // block = the .Ldata bytes
  oput("\tmov\tr0, r1\n");                       // the header is the argument
  return 0;
}

// the arguments, first pushed deepest, each evaluated into r0 (cc's shape for a call)
int emit_args(struct Node *a) {
  while (a) {
    if (a->val && a->a && a->a->kind == NStr) emit_lit_hdr(a);   // the marked cell:
                                                                 // its slot + the
                                                                 // literal in it
    else if (a->val && a->a && a->a->kind == NVar) {   // check's B- or S-name mark:
      var_base(0, a->a->sym);                          // a live Buf name lends its
      oput("\tldr\tr0, [r0, #8]\n");                   // block bytes, like &b at B
    }                                                  // and the path word at S
    else if (a->val && a->a && a->a->kind == NCall) {  // check's phase-14 law 6 mark:
      if (emit_expr(a->a)) return 1;                   // a direct -> & result at a B/S
      if (a->val == 1 && fn_find(a->a->s) &&           // slot: the call's word is
          !fn_find(a->a->s)->retstruct)                // the returned header (buf) or
                                                       // base (struct). R1: mark 2 keeps
                                                       // the RAW header in the slot so
                                                       // the fit tail can bound the
                                                       // count by the lend's live len
                                                       // (and fix the word back to the
                                                       // bytes after the check passes)
        oput("\tldr\tr0, [r0, #8]\n");                 // the buf takes
    }                                                  // base (struct) - the buf takes
                                                       // the same bytes load the B-name
                                                       // shape makes, the struct base
                                                       // IS the bytes (like &pt at B,
                                                       // which lends the same word).
                                                       // The mid-argument bl is safe:
                                                       // a struct literal's own field
                                                       // calls embed in this list the
                                                       // same way (emit_fields -> the
                                                       // common push below stores the
                                                       // word)
    else if (a->a && a->a->kind == NDot && a->a->field && a->a->sym
             && a->a->sym->kind == KBuf) {   // f(p.b) at a Buf field: the bare
      if (emit_hdr_addr(0, a->a)) return 1;  // place MOVES its bytes out - the
    }                                        // split argument passes the HEADER
                                             // ADDRESS, the same word an `own(b)`
                                             // of a name's NVar load answers (the
                                             // callee's KBufOwn var_base reads its
                                             // slot word as the header address,
                                             // so len/index/push ride it whole).
                                             // The &p.b LEND is not a split: it
                                             // rides the borrow paths above. The
                                             // common push below stores the word.
    else emit_expr(a->a);                               // without a mark: the value
    oput("\tpush\t{r0}\n");
    a = a->b;
  }
  return 0;
}

// a call: a builtin goes through the kernel entry, a fn of this file is called by name.
// Either way the result is in r0 and the arguments are popped here, by the caller.
// A borrow at a B/M syscall position gets its explicit count bounded first: the
// memory-safety promise does not stop at the syscall door (the check pass proved
// the shapes; the limits themselves are read from the argument nodes here).
int emit_len_check(struct Node *c, int nargs);
int emit_argc(void);                 // the pseudo-builtins (main.c's numbers 200/201/202/203:
int emit_arg(struct Node *c);        // kiln answers them; pool and reserve touch the pool
int emit_pool(struct Node *c);       // itself - pool pays a raw syscall, reserve just
int emit_reserve(struct Node *c);    // moves the grow cursor - and both crack the
                                     // region-owns-allocation rule on purpose
int emit_exec(struct Node *c);       // the variadic builtin: a baked argv table

int emit_call(struct Node *c) {
  int n;
  int sv;
  if (builtin_num(c->s) == 200) return emit_argc();   // no arguments reach the stack
  if (builtin_num(c->s) == 201) return emit_arg(c);   // and r8 stays untouched
  if (builtin_num(c->s) == 202) return emit_pool(c);  // pool re-anchors the pool
  if (builtin_num(c->s) == 203) return emit_reserve(c); // reserve grows one Buf exactly
  if (builtin_num(c->s) == 1) return emit_exec(c);    // exec fills its own words
  n = arg_count(c->a);
  sv = emret; emret = 0;                      // a call's arguments are LENDS: the
  emit_args(c->a);                            // bytes shape, whatever the enclosing
  emret = sv;                                 // borrow return says (cheap insurance
  if (builtin_num(c->s) >= 0) {               // for a call inside a return expr)
    emit_len_check(c, n);
    return sys_call(builtin_num(c->s), n);
  }
  if (fn_find(c->s) && (fn_find(c->s)->ret == RETStruct
      || fn_find(c->s)->ret == RETBuf)) { // a value call (phase 9: the returned
    emit_dest_slot(0);                    // Buf rides the same shape): the
    oput("\tpush\t{r0}\n");               // destination joins the words as the
    ols("\tbl\t%s\n", c->s);              // LAST one (the checker only lets a
    ol1("\tadd\tsp, #%d\n", 4 * (n + 1)); // value call stand at a bind site -
    return 0;                             // handled on its own - a forward in
  }                                       // a value fn, or a literal's field
  ols("\tbl\t%s\n", c->s);                // word - and a forward passes the
                                          // parked word along unchanged)
  if (n) ol1("\tadd\tsp, #%d\n", 4 * n);
  return 0;
}

// exec: the kernel wants a pointer array - both drivers' SYS_exec is exactly
// run_bin(path, count, table). The DECISIVE reader is the kernel's argv COPY
// loop in k_spawn (kernel.ino:1239-1246): it copies a string for every strict
// k < argc (a NULL slot is guarded to "" only inside that range) and stops at
// argc - nothing scans the table for a NULL terminator, so the table is the
// words, no sentinel; the child bootstrap pushes (argc, argv) and every reader
// below it likewise walks argv through argc (probed: kernel.ino's and
// host_linux.c's run and echo.c's main). Kiln cannot build an array, so the
// table is the site's area in .Ldata (xtbl_reg) and the call refills every word
// exactly the way emit_lit_hdr refills a lend header's block word: a literal
// is r9 + its offset (str_addr's far shape), a Buf name lends its block word
// [hdr, #8] - the bytes, never the header. A Buf-name slot's bytes end at the
// NUL the copy's strlen sees: the caller pushes it, exactly the S position's
// duty (check.c carries the wording). The refill is idempotent (the same shape
// the hdr slots established): loops and recursion just rewrite bytes that never
// change, and nothing is live across it but the stack. The syscall then carries
// three words whatever the source arity: (path, count, table), and the child's
// exit code is the result (both drivers run the child synchronously and return
// its code).
int emit_exec(struct Node *c) {
  struct Node *arg; int i; int n;
  n = arg_count(c->a) - 1;                        // table words: the args, not the path
  i = 0;
  arg = c->a->b;                                  // past the path cell: the argv slots
  while (arg) {
    if (arg->a->kind == NStr) str_addr(arg->a->off);   // r0 = the literal's bytes
    else if (arg->a->kind == NCall) {         // a direct -> & result at a table
      if (emit_expr(arg->a)) return 1;        // slot (phase 14 law 6): the call's
      if (fn_find(arg->a->s)                  // header/base word, its bytes read
          && !fn_find(arg->a->s)->retstruct)  // the emit_args arm's way - a slot
        oput("\tldr\tr0, [r0, #8]\n");        // word is exactly a syscall path
    }                                         // arg's read of bytes, one family
    else { var_base(0, arg->a->sym);              // r0 = a live Buf's block pointer:
           oput("\tldr\tr0, [r0, #8]\n"); }       // emit_args' B-name shape for it
    r9_addr(1, c->off + 4 * i);                   // the slot, addressed after str_addr
    oput("\tstr\tr0, [r1]\n");                    // (its far shape rides r1)
    i = i + 1;
    arg = arg->b;
  }
  if (c->a->a->kind == NStr) str_addr(c->a->a->off);   // the syscall's words, deepest
  else if (c->a->a->kind == NCall) {         // a direct -> & result at the path
    if (emit_expr(c->a->a)) return 1;        // slot: the same one family as the
    if (fn_find(c->a->a->s)                  // table slots above - the call's
        && !fn_find(c->a->a->s)->retstruct)  // header word, then the bytes, and
      oput("\tldr\tr0, [r0, #8]\n");         // the common push below stores it
  }
  else { var_base(0, c->a->a->sym);                    // first: the path bytes - an S
         oput("\tldr\tr0, [r0, #8]\n"); }            // literal's .Ldata address (the
  oput("\tpush\t{r0}\n");                           // shape emit_expr gave it) or a
  ol1("\tmovs\tr0, #%d\n", n);                      // Buf name's block word, then the
  oput("\tpush\t{r0}\n");                           // count, and the table's address
  r9_addr(0, c->off);
  oput("\tpush\t{r0}\n");
  return sys_call(1, 3);
}

// ------------------------------------------------------------------ string literals
// A literal becomes data: bytes and a NUL, at an r9 offset. The pre-walk registers
// every literal in source order (the registration order is the data layout, so the
// golden files stay stable), and emission only reads the offsets it assigned.
struct Node *lithead;       // the literal chain, threaded through NStr->b (unused there)
struct Node *littail;
int dataoff;
int hdrbase;       // where the lend-site slot area begins in .Ldata
int hdrpad;        // pad before it: the slot area starts 8-aligned, so the header
                   // words are aligned in every image (the repo's invariant)
int xtblbase;      // where the exec-table area begins in .Ldata
int xtblpad;       // pad before it: the tables hold words, so it starts 4-aligned
int oomoff;                                   // the pool's message, in .Ldata (emit.c)
char *oommsg = "kiln: out of memory\n";
int argcoff; int argvoff; int argpad;         // the argc/argv save words, appended
                                              // to the image when needsargs (emit.c
                                              // sets them in emit_program's pre-walk)
int trapoff;                                  // the bounds trap's message, likewise
char *trapfmt = "kiln: index out of bounds: %d (length %d)\n";
int fitoff;                                   // and the syscall fit trap's
char *fitfmt = "kiln: %d bytes does not fit the %d byte target\n";

// pool()'s runtime state, all of it conditional (the 4c builder ruling): every
// word and message below joins the image ONLY for programs that name pool(),
// so every other program's bytes - and every existing golden - stay put.
int poolusers;                                // lit_walk's pre-walk saw a 202 call
char *poolmsg = "kiln: pool() must run before any allocation\n";
char *pooloommsg = "kiln: the pool request does not fit memory\n";
int poolbaseoff; int poolszoff;               // the anchor words and the message
int poolmsgoff; int pooloomoff;               // offsets (emit_program lays them)
int poolpad;                                  // pad before POOLBASE (see below)

int get_dyfit(void);        // the runtime fit tail (with the traps below)

// argc(): the saved count - the ldr the entry save was paid for. In -c mode
// the save words belong to the app image: the ldr reads through the kargc
// symbol instead of a baked offset (main never runs from this object, so no
// save was ever paid here - see r9_sym).
int emit_argc(void) {
  if (libmode) r9_sym(0, "kargc");
  else r9_addr(0, argcoff);
  oput("\tldr\tr0, [r0]\n");
  return 0;
}

// arg(i, b): copy argument i's bytes into b's block and return the count; -1 when i
// is not 0..argc-1 (unsigned compare: a negative i reads huge and gets the same -1
// as one past the end - no trap, the caller reads argc() itself). The scan bounds
// by b's live CAP word - exactly cap bytes still fits, because it is the NUL that
// ends the copy, and one byte more takes the existing M-family fit trap (the count
// wanted and the cap in its two registers). The count also lands in the header's
// len word: indexing and print read that word - bytes no operation could name are
// why the read path keeps refusing a Buf - and the copied argument comes back out
// of print, without the NUL, at exactly the count the call returned.
int emit_arg(struct Node *c) {
  int lneg; int lscan; int latcap; int lcopy; int lmove; int lset; int ldone;
  struct Node *b;
  b = c->a->b->a;                        // check's mark: a live Buf name lives here
  lneg = labn; lscan = labn + 1; latcap = labn + 2;
  lcopy = labn + 3; lmove = labn + 4; lset = labn + 5; ldone = labn + 6;
  labn = labn + 7;
  emit_expr(c->a->a);                    // r0 = i
  if (libmode) r9_sym(1, "kargc");       // the saved argc: the app's slot (see
  else r9_addr(1, argcoff);              // emit_argc for the -c symbol face)
  oput("\tldr\tr1, [r1]\n");             // the saved argc
  oput("\tcmp\tr0, r1\n");
  ol1("\tbhs.w\tkL%d\n", lneg);          // unsigned: out of range takes -1
  if (libmode) r9_sym(1, "kargv");
  else r9_addr(1, argvoff);
  oput("\tldr\tr1, [r1]\n");             // the saved argv base
  oput("\tlsl\tr0, r0, #2\n");
  oput("\tadds\tr0, r0, r1\n");
  oput("\tldr\tr2, [r0]\n");             // r2 = argv[i], the source
  if (optO) {
    // phase 30: the same scan and copy in r0-r3 and r12 only, with indexed
    // byte accesses. The plain shape below names r5 and r6, and a window
    // that names them cannot promote into them: every function calling
    // arg() lost two of its five channels to this copy. The cap rides r3
    // through the scan; the block is loaded once the scan is done.
    var_base(0, b->sym);
    oput("\tldr\tr3, [r0, #4]\n");       // r3 = the live cap
    imm(0, 0);
    ol1("kL%d:\n", lscan);
    oput("\tcmp\tr0, r3\n");            // phase 35: the scan below the cap falls
    ol1("\tbhs.w\tkL%d\n", latcap);     // through and the at-cap block comes after
    oput("\tldrb\tr12, [r2, r0]\n");    // the jump back, so the scan is a loop the
    oput("\tcmp\tr12, #0\n");           // loop turn (rule 30) can take: one taken
    ol1("\tbeq.w\tkL%d\n", lcopy);      // branch a byte, not two
    oput("\tadd\tr0, #1\n");
    ol1("\tb.w\tkL%d\n", lscan);
    ol1("kL%d:\n", latcap);
    oput("\tldrb\tr12, [r2, r0]\n");
    oput("\tcmp\tr12, #0\n");
    ol1("\tbeq.w\tkL%d\n", lcopy);
    oput("\tadd\tr0, #1\n");
    oput("\tmov\tr2, r3\n");
    ol1("\tb.w\tkL%d\n", get_dyfit());
    ol1("kL%d:\n", lcopy);
    oput("\tmov\tr1, r0\n");
    var_base(3, b->sym);
    oput("\tldr\tr3, [r3, #8]\n");       // r3 = the block
    imm(0, 0);
    ol1("kL%d:\n", lmove);
    oput("\tcmp\tr0, r1\n");
    ol1("\tbhs.w\tkL%d\n", lset);
    oput("\tldrb\tr12, [r2, r0]\n");
    oput("\tstrb\tr12, [r3, r0]\n");
    oput("\tadd\tr0, #1\n");
    ol1("\tb.w\tkL%d\n", lmove);
  } else {
    var_base(0, b->sym);                   // the header: its cap bounds, its block
    oput("\tldr\tr5, [r0, #4]\n");         // r5 = the live cap (a static's is fixed,
    oput("\tldr\tr3, [r0, #8]\n");         // r3 = the block   a grown one has moved)
    imm(0, 0);                             // r0 = n, the byte count
    ol1("kL%d:\n", lscan);                 // the scan: to the NUL, but never past
    oput("\tcmp\tr0, r5\n");               // the cap - at the cap only the NUL can
    ol1("\tblo.w\tkL%d\n", latcap);        // still end the copy
    oput("\tmov\tr6, r2\n");
    oput("\tadds\tr6, r0\n");
    oput("\tldrb\tr6, [r6]\n");
    oput("\tcmp\tr6, #0\n");
    ol1("\tbeq.w\tkL%d\n", lcopy);         // exactly cap bytes: it fits
    oput("\tadd\tr0, #1\n");               // one byte wanted past the cap: the fit
    oput("\tmov\tr2, r5\n");               // trap's dynamic tail reads the wanted
    ol1("\tb.w\tkL%d\n", get_dyfit());     // count in r0 and the limit in r2
    ol1("kL%d:\n", latcap);
    oput("\tmov\tr6, r2\n");
    oput("\tadds\tr6, r0\n");
    oput("\tldrb\tr6, [r6]\n");
    oput("\tcmp\tr6, #0\n");
    ol1("\tbeq.w\tkL%d\n", lcopy);
    oput("\tadd\tr0, #1\n");
    ol1("\tb.w\tkL%d\n", lscan);
    ol1("kL%d:\n", lcopy);                 // the copy: n bytes, r2's NUL not among
    oput("\tmov\tr1, r0\n");               // them; r1 holds the count to the end
    imm(0, 0);
    ol1("kL%d:\n", lmove);
    oput("\tcmp\tr0, r1\n");
    ol1("\tbhs.w\tkL%d\n", lset);
    oput("\tmov\tr6, r2\n");
    oput("\tadds\tr6, r0\n");
    oput("\tldrb\tr6, [r6]\n");
    oput("\tmov\tr5, r3\n");
    oput("\tadds\tr5, r0\n");
    oput("\tstrb\tr6, [r5]\n");
    oput("\tadd\tr0, #1\n");
    ol1("\tb.w\tkL%d\n", lmove);
  }
  ol1("kL%d:\n", lset);                   // the count lands as the live len: this is
  var_base(2, b->sym);                    // what makes the bytes readable (r2's src
  oput("\tstr\tr0, [r2]\n");              // pointer is dead, the header is not)
  ol1("\tb.w\tkL%d\n", ldone);
  ol1("kL%d:\n", lneg);
  imm(0, -1);                             // out of range: the answer, nothing written
  ol1("kL%d:\n", ldone);
  return 0;                               // r0 carries the count or the -1 out
}

// pool(n): re-anchor the program pool at a fresh malloc(n) block, so a program
// can size its pool to its task instead of paying POOL everywhere (the 4c plan,
// approach A). It must run before any allocation: the moved-check reads the two
// cursors against the anchors the prologue stored for pool users (POOLBASE/
// POOLSZ, conditional .Ldata words) - first call, both cursors sit exactly on
// them, and a second pool() passes too because the stores below refresh them.
// A failed malloc exits with pool's own OOM line. The old block is NOT freed:
// u_malloc returns b + 1 past an 8-byte Blk header and u_free unlinks at p - 8,
// so freeing demands the RAW pointer - the prologue (and every later anchor)
// keeps only the 8-aligned copy, and whether aligned == raw rests on an
// allocator-alignment guarantee we do not lean on. The block stays; u_free_all
// reclaims every program block at exit (kernel.ino's u_malloc/u_free).
// r0..r3 only, the cc convention: an expression context keeps its intermediates
// on the stack, and the syscall's argument is the pushed copy (sys_call pops it;
// the keeper copy under it survives as n, which is also the call's answer).
int emit_pool(struct Node *c) {
  int lmoved; int loom; int ldone;
  lmoved = labn; loom = labn + 1; ldone = labn + 2;
  labn = labn + 3;
  emit_expr(c->a->a);                     // r0 = n
  r9_addr(1, DCUR);
  oput("\tldr\tr1, [r1]\n");              // the moved-check: DCUR has not budged
  r9_addr(2, poolbaseoff);
  oput("\tldr\tr2, [r2]\n");
  oput("\tcmp\tr1, r2\n");
  ol1("\tbne.w\tkL%d\n", lmoved);
  r9_addr(1, DGROW);
  oput("\tldr\tr1, [r1]\n");              // and neither has DGROW: base + size
  r9_addr(2, poolbaseoff);
  oput("\tldr\tr2, [r2]\n");
  r9_addr(3, poolszoff);
  oput("\tldr\tr3, [r3]\n");
  oput("\tadds\tr2, r2, r3\n");
  oput("\tcmp\tr1, r2\n");
  ol1("\tbne.w\tkL%d\n", lmoved);
  oput("\tpush\t{r0}\n");                 // the keeper (the syscall arg goes above)
  oput("\tpush\t{r0}\n");
  sys_call(64, 1);                        // malloc(n): the prologue's raw SYS 64
  oput("\tcmp\tr0, #0\n");
  ol1("\tbeq.w\tkL%d\n", loom);
  oput("\tpop\t{r1}\n");                  // r1 = n: the size, back from the keeper
  oput("\tadds\tr0, r0, #7\n");
  oput("\tbic.w\tr0, r0, #7\n");          // the prologue's 8-align idiom, once
  oput("\tadds\tr2, r0, r1\n");           // r2 = new base + n (DGROW's new value;
  r9_addr(3, DCUR);                       // computed first: r9_addr's far shape
  oput("\tstr\tr0, [r3]\n");              // re-anchor: DCUR = the new base
  r9_addr(3, poolbaseoff);
  oput("\tstr\tr0, [r3]\n");              // POOLBASE = the new base
  r9_addr(3, poolszoff);
  oput("\tstr\tr1, [r3]\n");              // POOLSZ = n (the second call's anchor)
  r9_addr(3, DGROW);
  oput("\tstr\tr2, [r3]\n");              // DGROW = the new top, falling down
  oput("\tmov\tr0, r1\n");                // the answer is the size, not the base
  ol1("\tb.w\tkL%d\n", ldone);
  ol1("kL%d:\n", lmoved);                 // a cursor moved: write(2, ..); exit(1),
  imm(0, 2);                              // the prologue OOM trap's shape, and the
  oput("\tpush\t{r0}\n");                 // pool() docs' promise the check enforces
  str_addr(poolmsgoff);
  oput("\tpush\t{r0}\n");
  imm(0, strlen(poolmsg));
  oput("\tpush\t{r0}\n");
  sys_call(35, 3);
  imm(0, 1);
  oput("\tpush\t{r0}\n");
  sys_call(0, 1);
  ol1("kL%d:\n", loom);                   // malloc(n) failed: the pool request is
  imm(0, 2);                              // bigger than the heap - same trap shape
  oput("\tpush\t{r0}\n");
  str_addr(pooloomoff);
  oput("\tpush\t{r0}\n");
  imm(0, strlen(pooloommsg));
  oput("\tpush\t{r0}\n");
  sys_call(35, 3);
  imm(0, 1);
  oput("\tpush\t{r0}\n");
  sys_call(0, 1);
  ol1("kL%d:\n", ldone);                  // the success path lands here with r0 = n
  return 0;
}

// reserve(&mut t, n): grow a Buf to EXACTLY n in ONE bump of the grow cursor -
// the known-target sibling of the push ladder. It exists because a ladder that
// doubles from 0 to a target C costs ~2C of the pool and log C copies, while a
// program that already knows C should pay ~C + one copy (the 4c plan, approach
// A: the editor sizes its gap buffer from stat, like the C side's malloc). At
// or below the live len nothing moves: the answer is that len. Above it, the
// new block hangs below DGROW exactly like a push growth or a clone (checked
// against DCUR, committed so no region rewind can reach it, cursors meeting on
// the pool's shared OOM trap), the used bytes copy ONCE, and the header lands
// on len n / cap n - the filled-Buf invariant grow_to kept (len == cap), so a
// reserved Buf indexes exactly like a laddered one. The answer is n, the new
// capacity. r0..r3 only: the cc convention, intermediates ride the stack.
int emit_reserve(struct Node *c) {
  struct Node *b;
  int lb; int lfit; int lkeep; int ldone;
  b = c->a->a;                            // check's mark: the movable Buf is here
  lb = labn; lfit = labn + 2;             // lb: byte loop, +1 loop done, +2 cursors
  lkeep = labn + 3; ldone = labn + 4;     // fit, +3 no-op, +4 done
  labn = labn + 5;
  emit_expr(c->a->b->a);                  // r0 = n
  if (is_buf_place(b)) {                  // reserve p.b, n (phase 10): the place
    if (emit_hdr_addr(1, b)) return 1;    // form reaches the header through the
  } else var_base(1, b->sym);             // field word (var_base spares r0)
  oput("\tldr\tr2, [r1]\n");              // the live len
  oput("\tcmp\tr0, r2\n");
  ol1("\tble.w\tkL%d\n", lkeep);          // n <= len: the capacity already holds
  oput("\tpush\t{r0, r1}\n");             // the size and the header ride the grow
  oput("\tldr\tr2, [r1]\n");              // the copy's byte count: the same len
  oput("\tldr\tr3, [r1, #8]\n");          // and the old block (header not yet moved)
  oput("\tpush\t{r2, r3}\n");
  r9_addr(1, DGROW);
  oput("\tldr\tr1, [r1]\n");
  oput("\tsubs\tr1, r1, r0\n");           // the new block hangs below the cursor
  ol1("\tblo.w\tkL%d\n", get_oom());      // the borrow is n beyond the cursor's own
                                          // offset: an absurd n, so the subtraction
                                          // wrapped. The cursors-meet cmp cannot see
                                          // a wrapped cursor - it lands high, still
                                          // "fitting" - so this borrow is the only
                                          // guard, and it stays adjacent: r9_addr's
                                          // far shape (adds) would clobber the flags.
  r9_addr(3, DCUR);
  oput("\tldr\tr3, [r3]\n");
  oput("\tcmp\tr1, r3\n");
  ol1("\tbhs.w\tkL%d\n", lfit);           // the cursors meet only when the pool is full
  ol1("\tb.w\tkL%d\n", get_oom());
  ol1("kL%d:\n", lfit);
  r9_addr(3, DGROW);
  oput("\tstr\tr1, [r3]\n");              // commit the grow cursor: no region rewinds it
  oput("\tpop\t{r2, r3}\n");              // the count and the old block, same list
  ol1("kL%d:\n", lb);
  oput("\tcmp\tr2, #0\n");
  ol1("\tbeq.w\tkL%d\n", lb + 1);
  oput("\tldrb\tr0, [r3]\n");             // old (r3) into new (r1), byte by byte;
  oput("\tstrb\tr0, [r1]\n");             //  r0's n is spent - its keeper is on the
  oput("\tadd\tr3, #1\n");                //  stack, and r0 returns it at the pop
  oput("\tadd\tr1, #1\n");
  oput("\tsub\tr2, #1\n");
  ol1("\tb.w\tkL%d\n", lb);
  ol1("kL%d:\n", lb + 1);
  r9_addr(2, DGROW);
  oput("\tldr\tr2, [r2]\n");              // the new block: the committed cursor holds
  oput("\tpop\t{r0, r1}\n");              // exactly it; n and the header come back
  oput("\tstr\tr2, [r1, #8]\n");          // data = the new block
  oput("\tstr\tr0, [r1]\n");              // len = n
  oput("\tstr\tr0, [r1, #4]\n");          // cap = n: len == cap, the grow_to invariant
  ol1("\tb.w\tkL%d\n", ldone);
  ol1("kL%d:\n", lkeep);                  // no-op: the answer is the untouched len
  oput("\tmov\tr0, r2\n");
  ol1("kL%d:\n", ldone);                  // r0 carries n (or the kept len) out
  return 0;
}

int lit_reg(struct Node *nd) {
  nd->off = dataoff;
  dataoff = dataoff + nd->val + 1;                    // the bytes and the NUL
  if (!lithead) lithead = nd; else littail->b = nd;
  littail = nd;
  return 0;
}

// the lend-site headers: a literal at a fn's own & parameter lends a header
// {len, cap, block}, and the site gets a 12-byte slot of its own at the
// image's end, never the pool: a per-execution bump cost 16 bytes (rounded)
// per pass, which no region rewinds until the region closes - a status line
// lending inside a loop would eat the whole heap in minutes of use. The
// slot is idempotent: len and cap are baked constants of the site, the one
// word the image cannot hold (a pointer, while r9 is a runtime fact) is
// refilled at the call, and check's rules keep the borrow inside the call -
// so recursion and loops just rewrite bytes that never change. The argument's
// list cell is the site: registration order is the layout, its c chains the
// next site (cells use a and b, never c).
struct Node *hdrhead;
struct Node *hdrtail;
int hdrarea;

int hdr_reg(struct Node *cell) {
  cell->off = hdrarea;                        // relative for now: the walk's
  hdrarea = hdrarea + 12;                     // end turns it into the r9 slot
  if (!hdrhead) hdrhead = cell; else hdrtail->c = cell;
  hdrtail = cell;
  return 0;
}

// The exec tables: one area per call site, one word per argument after the
// path (the path is not in the table - it travels as the syscall's own first
// word). The site is check's marked NCall: its off is the area's offset, its c
// chains the next site, and the same reachability walk that drops an unreached
// fn drops its tables with it (lit_walk_stmts runs only on marked bodies).
struct Node *xtblhead;
struct Node *xtbltail;
int xtblarea;

int xtbl_reg(struct Node *c) {
  c->off = xtblarea;                          // relative for now: the walk's
  xtblarea = xtblarea + 4 * (arg_count(c->a) - 1);   // end turns it into the r9 area
  if (!xtblhead) xtblhead = c; else xtbltail->c = c;
  xtbltail = c;
  return 0;
}

int lit_walk(struct Node *nd);
int lit_walk_stmts(struct Node *l) {
  while (l) {
    if (l->val && l->a && l->a->kind == NStr) hdr_reg(l);   // check's borrow-
    lit_walk(l->a);                                           // param mark: this
    l = l->b;                                                 // site lends a slot
  }
  return 0;
}

int lit_walk(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NStr) return lit_reg(nd);
  if (nd->kind == NCall) {
    if (nd->val) xtbl_reg(nd);       // an exec site (check's mark): its table
    if (builtin_num(nd->s) == 202)   // the program names pool(): this walk runs
      poolusers = 1;                 // before the data layout, and on exactly
    lit_walk_stmts(nd->a);           // the marked bodies - the layout and emit
    return 0;                        // see the same set (a literal's offsets
  }                                  // ride on the same guarantee)
  if (nd->kind == NStructNew) { lit_walk_stmts(nd->a); return 0; }   // field values
  if (nd->kind == NBin || nd->kind == NIndex) { lit_walk(nd->a); lit_walk(nd->b); return 0; }
  if (nd->kind == NUn || nd->kind == NAssign || nd->kind == NLet || nd->kind == NLen) {
    lit_walk(nd->a);                           // an index store's target can hold
    if (nd->kind == NAssign && nd->b) lit_walk(nd->b);   // literals in its index too
    return 0;
  }
  if (nd->kind == NPush) { lit_walk(nd->b); return 0; }
  if (nd->kind == NIf) { lit_walk(nd->a); lit_walk_stmts(nd->b); lit_walk_stmts(nd->c); return 0; }
  if (nd->kind == NWhile) { lit_walk(nd->a); lit_walk_stmts(nd->b); return 0; }
  if (nd->kind == NRet) { lit_walk(nd->a); return 0; }
  if (nd->kind == NRegion) { lit_walk_stmts(nd->a); return 0; }
  if (nd->kind == NBlock) { lit_walk_stmts(nd); return 0; }   // a spliced block: its
  return 0;                                                   // cells chain in b
}

// r9 + off in r0 (the offsets reach past addw's immediate only in programs with
// more than 4 KB of literals, which this phase has none of, but the shape holds)
int str_addr(int off) {
  if (libmode) return r9_dloc(0, off);    // -c: the member carries its own
  if (off < 4096) return ol1("\taddw\tr0, r9, #%d\n", off);   // message bytes
  imm(1, off);                            // (spec item 5's ruling: ordinary
  return oput("\tadds\tr0, r9, r1\n");    // T2OB data relocations, NOTES)
}

// the data image: cc's .byte lines, 16 to a line, every literal after .Ldata
int emit_bytes(char *s, int count) {
  int i; int j; char ln[128]; char *q;
  i = 0;
  while (i < count) {
    q = ln;
    sprintf(q, "\t.byte\t");
    while (*q) q = q + 1;
    for (j = 0; j < 16 && i < count; j = j + 1, i = i + 1) {
      sprintf(q, j == 0 ? "%d" : ", %d", s[i] & 255);
      while (*q) q = q + 1;
    }
    *q = '\n';
    *(q + 1) = 0;
    oput(ln);
  }
  return 0;
}

int emit_data(void) {
  struct Node *n; char *z; char *zeros; int zn; char w[12]; int v;
  zn = statoff;                             // the runtime words and the statics (a
  z = amalloc(zn);                          // buf's block rides along, all zero)
  zeros = amalloc(8);                       // (amalloc zeroes: the slot-area pad too)
  emit_bytes(z, zn);
  emit_bytes(oommsg, strlen(oommsg));
  emit_bytes(trapfmt, strlen(trapfmt) + 1);                 // NUL included: printf's
  emit_bytes(fitfmt, strlen(fitfmt) + 1);                   // both formats read as C strs
  n = lithead;
  while (n) {
    emit_bytes(n->s, n->val + 1);                   // the NUL at s[val] counts too
    n = n->b;
  }
  n = hdrhead;                              // the lend-site headers follow the
  if (hdrpad) emit_bytes(zeros, hdrpad);    // literals (past the pad that keeps
  while (n) {                               // them 8-aligned), in registration
    v = n->a->val;                          // order: len and cap are the site's
    w[0] = v & 255; w[1] = (v / 256) & 255; // constants, baked little-endian
    w[2] = (v / 65536) & 255; w[3] = v / 16777216;          // (no shifts: subset),
    w[4] = w[0]; w[5] = w[1]; w[6] = w[2]; w[7] = w[3];     // cap = len: nothing
    w[8] = 0; w[9] = 0; w[10] = 0; w[11] = 0;               // grows through a &
    emit_bytes(w, 12);                      // block: the call fills the zero
    n = n->c;
  }
  if (xtblpad) emit_bytes(zeros, xtblpad);  // the exec tables follow the slots:
  n = xtblhead;                             // zero is their face before the
  while (n) {                               // first exec refills a site's words
    emit_bytes(zeros, 4 * (arg_count(n->a) - 1));
    n = n->c;
  }
  if (needsargs && !libmode) {            // the argc/argv save words close the
    if (argpad) emit_bytes(zeros, argpad);  // image: emit_arg_save overwrites them
    if (linkarchive) {                    // at entry, zero is their pre-run face.
      oput("\t.global\tkargc\n");         // Linking an object/archive: the two
      oput("kargc:\n");                   // slots join the image under the names
      emit_bytes(zeros, 4);               // the members resolve - plain labels at
      oput("\t.global\tkargv\n");         // the very bytes the baked argcoff/
      oput("kargv:\n");                   // argvoff glue above already refers to,
      emit_bytes(zeros, 4);               // so the app's own instruction bytes are
    }                                     // identical with the flag on and off
    else emit_bytes(zeros, 8);            // -c: the app's slots, never this
  }                                       // member's bytes
  if (poolusers) {                          // pool() users append the two anchor
    if (poolpad) emit_bytes(zeros, poolpad);   // words (word-aligned by poolpad,
    emit_bytes(zeros, 8);                   // the prologue stores over the zeros
    emit_bytes(poolmsg, strlen(poolmsg));   // at entry) and pool()'s two trap
    emit_bytes(pooloommsg, strlen(pooloommsg));   // messages: a non-user's image
  }                                         // ends before every byte here
  return 0;
}

// ------------------------------------------------------------------ regions and the pool
// The bump allocator runs from two cursors (kiln.h): DCUR at .Ldata+0, which regions
// climb and rewind (their KMark frame slot records it on entry), and DGROW at .Ldata+4,
// which only push-growth takes, falling from the pool's top and never rewound. Jumps
// that leave regions open (break, continue, return) unwind to the loop's or the
// function's floor: one restore, to the mark of the outermost region they close.
// regst is the emit-time stack; loopregn remembers regn when each loop was entered,
// the floor its jumps unwind to.
int regst[64]; int regn;
int loopregn[32]; int looprn;

// a table the compiler runs out of is a compile error, not memory corruption: the
// named message goes out, one error is counted so the fn and program loops stop
// and answer nonzero, and main's unlink + cleanup run - no half-written output,
// no temp left behind (law 9: this used to exit(1) right here, skipping both)
int edie(char *msg) {
  kwrite2(msg);
  nerr = nerr + 1;
  return 1;
}

// the fit traps: a borrow lent to a syscall with an explicit count, one tail per
// compile-time limit plus one for a Buf's runtime length (r2 carries it, dynlab's
// shape). r0 carries the offending count in.
int fitn[32]; int fitlab[32]; int fitcnt;
int dyfitlab;

int get_fit(int n) {
  int i;
  i = 0;
  while (i < fitcnt) { if (fitn[i] == n) return fitlab[i]; i = i + 1; }
  if (fitcnt >= 32) return edie("kiln: too many distinct borrow targets in one function\n");
  fitn[fitcnt] = n;
  fitlab[fitcnt] = labn;
  labn = labn + 1;
  fitcnt = fitcnt + 1;
  return fitlab[fitcnt - 1];
}

int get_dyfit(void) {
  if (dyfitlab < 0) { dyfitlab = labn; labn = labn + 1; }
  return dyfitlab;
}

// every argument slot: its contract; at a B or M position, the argument after the
// borrow is the count and its stack slot gets tested against what the borrow lends
// (a literal's bytes, an array's count: compile-time; a Buf's live len: runtime).
// Unsigned, so a negative count reads as huge and traps too.
int emit_len_check(struct Node *c, int nargs) {
  int i; int ch; int lok; int lim; int dyn;
  struct Node *arg; struct Node *b; struct Node *p; struct Sym *s; struct Node *dpl;
  struct Fn *g;
  i = 0;
  arg = c->a;
  while (arg) {
    ch = builtin_contract(c->s, i);
    if ((ch == 'B' || ch == 'M') && builtin_num(c->s) < 200 && arg->b) {
      // (the pseudo-builtins answer their own M position inside emit_arg: no count
      // argument rides the stack beside their borrow, so no tail belongs here)
      // (an M that is the last argument is stat: no count follows it either - its
      // fit is the compile-time rule in check.c, and there is no slot to test)
      b = arg->a;
      lim = -1;
      dyn = 0;
      s = 0;
      dpl = 0;
      if (b && b->kind == NStr) lim = b->val;
      if (b && b->kind == NBorrow && b->sym) {
        s = b->sym;
        p = b->a;                                     // a &place lends the PLACE,
        if (p && p->kind == NDot) {                   // not the root: a chain ending
          if (!p->sym)                                // in a field (&o.i, and from
            return kerr(c->line,                      // Task 3 &a[i].t) lends that
                        "internal: unresolved field in a borrow path");   // terminal
          if (p->sym->kind == KBuf) {                 // KBuf terminal (&p.b, phase
            dyn = 1;                                  // 10): the borrow loads the
            dpl = p;                                  // field word and lends the
            s = 0;                                    // header's BYTES - its LIVE
          } else {                                    // len bounds the count, the
            lim = p->sym->size;                       // whole-name borrow's dyn
            s = 0;                                    // story (the fit tail's dyn
          }                                           // path widens in one stroke)
        } else if (p && p->kind == NIndex) {          // a chain ending at an index
          if (!s->sdef)                               // (&a[i]) lends one element's
            return kerr(c->line, "internal: an index in a borrow of this");
          lim = s->sdef->size;                        // bytes (the checker proved
          s = 0;                                      // the root is a struct array)
        }
        if (s && (s->kind == KBuf || s->kind == KBufOwn)) dyn = 1;   // a whole-name
        else if (s) {                                 // borrow rides the root's
          lim = s->size;                              // byte size: an int array
          if (s->kind == KArrInt) lim = lim * 4;      // lends 4*N of them, a struct
          if (is_arr_struct(s))                       // array elements x element
            lim = lim * s->sdef->size;                // bytes (a KStruct name already
        }                                             // holds a byte count: never
      }                                               // multiply a struct's size)
      if (b && b->kind == NVar && b->sym && b->sym->kind == KBuf) {
        s = b->sym;                          // a live Buf name at a B position
        dyn = 1;                             // (check's mark): its live len bounds
      }                                      // the count, exactly like &b's header
      if (b && b->kind == NCall && (g = borrow_call(b)) && g->retstruct) {
        lim = g->retstruct->size;            // phase 14 R1: the struct flavour of a
      }                                      // direct -> & result lends the struct's
                                             // own bytes - a compile-time bound, the
                                             // same one the escape law carries
      if (b && b->kind == NCall && (g = borrow_call(b)) && !g->retstruct) {
        dyn = 2;                             // the buf flavour beside a count (check's
      }                                      // mark 2, and this tail only exists when
                                             // a count rides the stack): the SLOT holds
                                             // the returned header; its live len bounds
                                             // the count, and after the check the
                                             // header's byte word replaces the header
                                             // in the slot - the callee sees exactly
                                             // what mark 1 pushed
      if (lim >= 0 || dyn) {
        ol1("\tldr\tr0, [sp, #%d]\n", 4 * (nargs - 2 - i));
        lok = labn;
        labn = labn + 1;
        if (dyn) {
          if (dyn == 2) {                        // R1: the header IS the slot word
            ol1("\tldr\tr1, [sp, #%d]\n", 4 * (nargs - 1 - i));
          } else if (dpl) {                      // &p.b: the header comes from
            if (emit_hdr_addr(1, dpl)) return 1; // the field word (the walk plus
          } else var_base(1, s);                 // its final load); a name keeps
          oput("\tldr\tr2, [r1]\n");           // the live len is what the syscall may touch
          oput("\tcmp\tr0, r2\n");
          ol1("\tbls.w\tkL%d\n", lok);
          ol1("\tb.w\tkL%d\n", get_dyfit());
        } else {
          imm2(1, lim);
          oput("\tcmp\tr0, r1\n");
          ol1("\tbls.w\tkL%d\n", lok);
          ol1("\tb.w\tkL%d\n", get_fit(lim));
        }
        ol1("kL%d:\n", lok);
        if (dyn == 2) {                          // passed: the slot answers with the
          ol1("\tldr\tr1, [sp, #%d]\n", 4 * (nargs - 1 - i));   // bytes the callee
          oput("\tldr\tr1, [r1, #8]\n");                       // reads, the same word
          ol1("\tstr\tr1, [sp, #%d]\n", 4 * (nargs - 1 - i));  // mark 1 pushes
        }
      }
    }
    i = i + 1;
    arg = arg->b;
  }
  return 0;
}

// per-function trap tails: one bounds block per (length, function) pair and one OOM
// block, both emitted after the epilogue where no fallthrough can reach them. An
// index test jumps here with the offending index in r0.
int trapn[32]; int traplab[32]; int trapcnt;
int oomlab;
int dynlab;                                   // the runtime-length bounds trap, once

int get_dyntrap(void) {
  if (dynlab < 0) { dynlab = labn; labn = labn + 1; }
  return dynlab;
}

int get_trap(int n) {
  int i;
  i = 0;
  while (i < trapcnt) { if (trapn[i] == n) return traplab[i]; i = i + 1; }
  if (trapcnt >= 32) return edie("kiln: too many distinct array lengths in one function\n");
  trapn[trapcnt] = n;
  traplab[trapcnt] = labn;
  labn = labn + 1;
  trapcnt = trapcnt + 1;
  return traplab[trapcnt - 1];
}

int get_oom(void) {
  if (oomlab < 0) { oomlab = labn; labn = labn + 1; }
  return oomlab;
}

// the bounds test in front of every array access: unsigned, so a negative index
// reads as huge and traps too. r0 carries the index in and the checked value out.
int emit_bounds(int ln, int n) {
  int lok;
  lok = labn;
  labn = labn + 1;
  imm2(1, n);
  oput("\tcmp\tr0, r1\n");
  ol1("\tblo.w\tkL%d\n", lok);
  ol1("\tb.w\tkL%d\n", get_trap(n));
  ol1("kL%d:\n", lok);
  return 0;
}

int unwind_pending(int to) {                 // the fire-test of the leg below and this
  return to < regn;                          // unwind are ONE question, asked once
}

int emit_unwind(int to) {
  if (!unwind_pending(to)) return 0;         // r1/r2 only: a return's value lives in r0
  if (slot_ok(regst[to])) return 1;          // law 8: the mark cell's slot
  ol1("\tsubw\tr1, r7, #%d\n", 4 * (regst[to] + 1));
  oput("\tldr\tr1, [r1]\n");                 // the outermost closed region's mark:
  ol1("\taddw\tr2, r9, #%d\n", DCUR);        // restoring it releases every region
  oput("\tstr\tr1, [r2]\n");                 // this jump leaves, innermost included
  return 0;
}

int emit_region(struct Node *nd) {
  if (regn >= 64) return edie("kiln: too many nested regions\n");
  if (slot_ok(nd->sym->off)) return 1;       // law 8: a mark cell deep in a fat
  regst[regn] = nd->sym->off;                // frame cannot be reached by subw:
  nd->sym->esc = 1;                      // census ESCAPING (NOTES 2385): the
                                         // region's KMark cell is read and
                                         // reparked by emit_unwind (2372) via
                                         // regst - this open tags it first
  regn = regn + 1;
  ol1("\taddw\tr0, r9, #%d\n", DCUR);
  oput("\tldr\tr0, [r0]\n");
  ol1("\tsubw\tr1, r7, #%d\n", 4 * (nd->sym->off + 1));   // the mark lands in its
                                             // slot (guarded above)
  oput("\tstr\tr0, [r1]\n");
  emit_stmts(nd->a);
  emit_unwind(regn - 1);                      // the fallthrough exit closes it
  regn = regn - 1;
  return 0;
}

// main's prologue after the frame: one malloc for the whole pool, its OOM branch,
// then the two runtime words. malloc is a raw syscall number: no builtin name, so
// no Kiln program can reach it (regions own all allocation).
int emit_glue(void) {
  int lok;
  struct Sym *s;
  lok = labn;
  labn = labn + 1;
  imm2(0, POOL);
  oput("\tpush\t{r0}\n");
  sys_call(64, 1);                            // malloc(POOL)
  oput("\tadds\tr0, r0, #7\n");
  oput("\tbic.w\tr0, r0, #7\n");              // 8-aligned for the bump
  oput("\tcmp\tr0, #0\n");
  ol1("\tbne.w\tkL%d\n", lok);
  imm(0, 2);
  oput("\tpush\t{r0}\n");                     // write(2, msg, len)
  str_addr(oomoff);
  oput("\tpush\t{r0}\n");
  imm(0, strlen(oommsg));
  oput("\tpush\t{r0}\n");
  sys_call(35, 3);
  imm(0, 1);
  oput("\tpush\t{r0}\n");
  sys_call(0, 1);                             // exit(1)
  ol1("kL%d:\n", lok);
  oput("\taddw\tr1, r9, #0\n");
  oput("\tstr\tr0, [r1]\n");                  // cursor = pool
  imm2(1, POOL);
  oput("\tadds\tr1, r0, r1\n");
  ol1("\taddw\tr2, r9, #%d\n", DGROW);
  oput("\tstr\tr1, [r2]\n");                  // grow cursor = pool + POOL, falling down
  if (poolusers) {                        // pool() named: the moved-check's anchors
    r9_addr(2, poolbaseoff);              // (a non-user reaches neither word: the
    oput("\tstr\tr0, [r2]\n");            // two extra stores stay off the image)
    imm2(1, POOL);                        // r0 still carries the aligned base
    r9_addr(2, poolszoff);
    oput("\tstr\tr1, [r2]\n");            // POOLSZ = POOL: the first call's anchor
  }
  s = statlist;                               // static bufs: their cap and data are
  while (s) {                                 // fixed in .Ldata, so the header can
    if (s->used && s->kind == KBuf) {         // be filled in right here - and only
                                              // for a buf a marked body named: the
                                              // dropped ones get neither slot nor init
      r9_addr(1, s->off);
      imm(0, s->size);
      oput("\tstr\tr0, [r1, #4]\n");
      r9_addr(0, s->off + 12);
      oput("\tstr\tr0, [r1, #8]\n");
    }
    s = s->next;
  }
  return 0;
}

// the entry save argc and arg pay for (check's needsargs): both runners set r9 to
// the data base and then push argc first and argv second before calling the entry
// - kernel.ino run(): "push {r5}" (argc), "push {r6}" (argv), whose comment names
// argc "arg 0 deepest", and host_linux.c run() is that asm word for word - so at
// entry [sp] is the argv base and [sp+4] is argc. This is the program's first
// instruction, before the frame, before the pool and before the DCUR init it
// feeds: the only moment [sp] still holds what the runner left there.
int emit_arg_save(void) {
  oput("\tldr\tr1, [sp, #4]\n");              // argc
  oput("\tldr\tr2, [sp]\n");                  // argv
  r9_addr(3, argcoff);
  oput("\tstr\tr1, [r3]\n");
  r9_addr(3, argvoff);
  oput("\tstr\tr2, [r3]\n");
  return 0;
}

// ------------------------------------------------------------------ statements
int emit_stmts(struct Node *l);
int loop_brk;                 // the innermost loop's targets (-1: no loop, set per
int loop_cont;                // function in emit_fn: the subset has no initializers)

// if: cc's cmp/beq shape; while: the condition first, tested every pass, so
// continue (to the top) and break (past the end) are plain branches
int emit_if(struct Node *nd) {
  int lelse; int lend;
  emit_expr(nd->a);
  oput("\tcmp\tr0, #0\n");
  lelse = labn;
  labn = labn + 1;
  ol1("\tbeq.w\tkL%d\n", lelse);
  emit_stmts(nd->b);
  if (!nd->c) { ol1("kL%d:\n", lelse); return 0; }
  lend = labn;
  labn = labn + 1;
  ol1("\tb.w\tkL%d\n", lend);
  ol1("kL%d:\n", lelse);
  emit_stmts(nd->c);
  ol1("kL%d:\n", lend);
  return 0;
}

int emit_loop(struct Node *nd) {
  int top; int end; int ob; int oc; int oj; int osv; int ol;
  osv = b27act;
  ol = len38act;
  oj = b27_find(nd);                    // rule 19: -1 unless b27_scan recorded
  if (oj >= 0) b27_stamp(oj);           // this very loop under the speed face
  b27act = oj;                          // (init lines ride before the header
  len38act = -1;
  if (optO && optSpeed) len38act = len38_find(nd);  // phase 38 proven guards
  top = labn;                           // label: with no continue in the body,
  end = labn + 1;                       // falling in is the loop's only entry)
  labn = labn + 2;
  ol1("kL%d:\n", top);
  emit_expr(nd->a);
  oput("\tcmp\tr0, #0\n");
  ol1("\tbeq.w\tkL%d\n", end);
  ob = loop_brk;
  oc = loop_cont;
  loop_brk = end;
  loop_cont = top;
  if (looprn >= 32) { len38act = ol; return edie("kiln: too many nested loops\n"); }
  loopregn[looprn] = regn;                    // a jump out unwinds regions to here
  looprn = looprn + 1;
  emit_stmts(nd->b);
  looprn = looprn - 1;
  loop_brk = ob;
  loop_cont = oc;
  b27act = osv;                               // the latch's cursor bumps are in
  len38act = ol;                              // restore the enclosing loop
  ol1("\tb.w\tkL%d\n", top);                  // the body: close the loop's scope
  ol1("kL%d:\n", end);
  return 0;
}

int emit_stmt(struct Node *st) {
  int sv;
  if (!st) return 0;
  if (st->kind == NBlock) return emit_stmts(st);       // a spliced nested block
  if (st->kind == NRet) {
    if (ecurf && ecurf->ret == RETBuf) return emit_ret_buf(st);   // the no-rewind
                                                        // return (phase 9)
    if (ecurf && ecurf->ret == RETStruct) return emit_ret_value(st);   // the
    if (ecurf && ecurf->ret == RETBorrow) {   // the returned borrow (phase 14 law 7):
      sv = emret; emret = 1;                  // the RETURN travels the header (buf)
      if (st->a) emit_expr(st->a);            // or base (struct) word - emret gates
      emret = sv;                             // the NBorrow arm's two bytes loads.
    }                                         // A dedicated route, in the spirit of
    else if (st->a) emit_expr(st->a); else imm(0, 0);   // the two dispatches above
    emit_unwind(0);                                    // value return: three
    ol1("\tb.w\tkL%d\n", fnlab);                       // shapes, all of them
    return 0;                                          // writing memory the
  }                                           // caller owns
  if (st->kind == NRegion) return emit_region(st);
  if (st->kind == NIf) return emit_if(st);
  if (st->kind == NWhile) return emit_loop(st);
  if (st->kind == NBreak) {
    if (loop_brk < 0) return kerr(st->line, "break outside loop");
    emit_unwind(loopregn[looprn - 1]);                 // the loop's regions close too
    ol1("\tb.w\tkL%d\n", loop_brk);
    return 0;
  }
  if (st->kind == NCont) {
    if (loop_cont < 0) return kerr(st->line, "continue outside loop");
    emit_unwind(loopregn[looprn - 1]);
    ol1("\tb.w\tkL%d\n", loop_cont);
    return 0;
  }
  if (st->kind == NCall) return emit_call(st);         // its result, if any, is dropped
  if (st->kind == NLet || st->kind == NAssign) {
    if (emit_assign(st)) return 1;
    if (b27act >= 0 && st == b27latch[b27act])  // rule 19: the recorded latch
      b27_bump(b27act);                         // stores the index as today,
    return 0;                                   // then every cursor takes
  }                                             // step*stride beside it
  return emit_expr(st);       // an expression statement: the value is dropped (every
}                             // other kind has a generator above, and the check pass
                              // has already said what it says about the node itself)

// a chain of list cells, in order
int emit_stmts(struct Node *l) {
  while (l) {
    emit_stmt(l->a);
    if (nerr) return 1;             // law 9: a refusal inside a statement (edie
                                    // counts one) stops the rest of the function
                                    // at the next statement boundary, so the old
                                    // exit(1)'s message is not repeated per far
                                    // slot; emit_program's nerr check stops there
    l = l->b;
  }
  return 0;
}

// ------------------------------------------------------------------ a function
int emit_fn(struct Fn *f) {
  int i;
  if (f->isextern) {                                   // an extern is a reference,
    ols("\t.global\t%s\n", f->name);                   // never a definition: the
    return 0;                                          // name stays an undefined
  }                                           // global text symbol the calls resolve
                                              // against at link time (a definition
                                              // here would be the silent stub the
                                              // call lands in instead)
  ecurf = f;
  loop_brk = -1;
  loop_cont = -1;
  regn = 0;
  looprn = 0;
  trapcnt = 0;
  oomlab = -1;
  dynlab = -1;
  fitcnt = 0;
  dyfitlab = -1;
  b27n = 0;
  b27act = -1;
  len38n = 0;
  len38act = -1;
  if (optO && optSpeed) b27_scan(f);    // phase 27 rule 19: record this fn's
                                        // firing loops and append their cursor
                                        // slots BEFORE the prologue bakes the
                                        // frame (law 4: plain and -Os never
                                        // scan, so they stay byte-identical)
  if (optO && optSpeed) len38_scan(f);  // phase 38: saved-length guard proof
  ols("\t.global\t%s\n", f->name);                     // ld's entry is the one named main
  ols("%s:\n", f->name);
  fnlaboff = 0;
  if (optO) {                       // the capture is live: push the buffered
    oflush();                       // bytes out so the offset right after the
    fnlaboff = oclen;               // NAME: line is exactly known - emit_prom
  }                                 // splices the @prom channel there at close
  if (!libmode && !strcmp(f->name, "main") && needsargs) emit_arg_save();   // -c emits
  oput("\tpush\t{r7, lr}\n");                          // no entry glue: a member
  oput("\tmov\tr7, sp\n");                             // runs from an app that saved
  imm2(1, f->frame);                                   // the locals, 8-aligned
  oput("\tsub.w\tsp, sp, r1\n");
  if (f->ret == RETStruct || f->ret == RETBuf) {   // park the caller's dest word
    oput("\taddw\tr0, r7, #8\n");         // (pushed last, right above the saved
    oput("\tldr\tr0, [r0]\n");            // r7): every return shape and the
    if (slot_ok(f->nlocals)) return 1;   // law 8: the frame's far edge, checked
    ol1("\tsubw\tr1, r7, #%d\n", 4 * (f->nlocals + 1));   // forward find it here
    oput("\tstr\tr0, [r1]\n");            // again. Below sp already: the frame
  }                                       // holds the one hidden word for it
  if (!libmode && !strcmp(f->name, "main")) emit_glue();  // the pool, once per
                                          // program - and never from a member
  fnlab = labn;
  labn = labn + 1;
  emit_stmts(f->body);
  ol1("kL%d:\n", fnlab);                               // fall through, or b.w here
  oput("\tmov\tsp, r7\n");
  oput("\tpop\t{r7, pc}\n");
  i = 0;                                       // the trap tails: bounds first, the
  while (i < trapcnt) {                         // index rides under the printf args
    ol1("kL%d:\n", traplab[i]);                 // (A(0) is the first word pushed)
    oput("\tpush\t{r0}\n");
    str_addr(trapoff);
    oput("\tpush\t{r0}\n");
    oput("\tadd\tr0, sp, #4\n");
    oput("\tldr\tr0, [r0]\n");
    oput("\tpush\t{r0}\n");
    imm2(0, trapn[i]);
    oput("\tpush\t{r0}\n");
    sys_call(72, 3);                           // printf(fmt, idx, len): pops its own
    oput("\tpop\t{r0}\n");                     // three; the temp is what is left
    imm(0, 1);
    oput("\tpush\t{r0}\n");
    sys_call(0, 1);                            // exit(1)
    i = i + 1;
  }
  if (dynlab >= 0) {                           // runtime-length trap: r2 carries the
    ol1("kL%d:\n", dynlab);                    // live len into the message
    oput("\tpush\t{r0}\n");
    str_addr(trapoff);
    oput("\tpush\t{r0}\n");
    oput("\tadd\tr0, sp, #4\n");
    oput("\tldr\tr0, [r0]\n");
    oput("\tpush\t{r0}\n");
    oput("\tmov\tr0, r2\n");
    oput("\tpush\t{r0}\n");
    sys_call(72, 3);
    oput("\tpop\t{r0}\n");
    imm(0, 1);
    oput("\tpush\t{r0}\n");
    sys_call(0, 1);
  }
  i = 0;                                       // the fit tails: same printf shape,
  while (i < fitcnt) {                         // the count rides under them too
    ol1("kL%d:\n", fitlab[i]);
    oput("\tpush\t{r0}\n");
    str_addr(fitoff);
    oput("\tpush\t{r0}\n");
    oput("\tadd\tr0, sp, #4\n");
    oput("\tldr\tr0, [r0]\n");
    oput("\tpush\t{r0}\n");
    imm2(0, fitn[i]);
    oput("\tpush\t{r0}\n");
    sys_call(72, 3);
    oput("\tpop\t{r0}\n");
    imm(0, 1);
    oput("\tpush\t{r0}\n");
    sys_call(0, 1);
    i = i + 1;
  }
  if (dyfitlab >= 0) {                         // runtime-length fit trap: r2 carries
    ol1("kL%d:\n", dyfitlab);                  // the Buf's live len
    oput("\tpush\t{r0}\n");
    str_addr(fitoff);
    oput("\tpush\t{r0}\n");
    oput("\tadd\tr0, sp, #4\n");
    oput("\tldr\tr0, [r0]\n");
    oput("\tpush\t{r0}\n");
    oput("\tmov\tr0, r2\n");
    oput("\tpush\t{r0}\n");
    sys_call(72, 3);
    oput("\tpop\t{r0}\n");
    imm(0, 1);
    oput("\tpush\t{r0}\n");
    sys_call(0, 1);
  }
  if (oomlab >= 0) {                           // write(2, oommsg, len); exit(1)
    ol1("kL%d:\n", oomlab);
    imm(0, 2);
    oput("\tpush\t{r0}\n");
    str_addr(oomoff);
    oput("\tpush\t{r0}\n");
    imm(0, strlen(oommsg));
    oput("\tpush\t{r0}\n");
    sys_call(35, 3);
    imm(0, 1);
    oput("\tpush\t{r0}\n");
    sys_call(0, 1);
  }
  if (optO) emit_prom(f);            // phase 23: splice this window's @prom
  return 0;                           // channel into the capture (and trace the
}                                     // slots when KOPT_TRACE=1)

// ------------------------------------------------------------------ reachability
// the prelude rides along with every source, so only what the program reaches
// is code: mark from main through direct calls by name (a builtin resolves to
// no fn and ends that edge), and emit only the marked functions. A program
// that never calls the prelude gets the byte-identical image it got before
// the prelude existed - the goldens' discipline for the invisible prelude.
int mark_fn(struct Fn *f);
int mark_body(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NCall) mark_fn(fn_find(nd->s));
  if (nd->sym && nd->sym->isstatic) nd->sym->used = 1;   // a body that names a
  mark_body(nd->a);                                      // static keeps its bytes
  mark_body(nd->b);
  mark_body(nd->c);
  return 0;
}

struct Fn *fn_own(struct Fn *f) {       // -c: is this fn one THIS source
  struct Fn *g;                         // defines (fnlist), not one of the
  g = fnlist;                           // sources before it (the prelude)?
  while (g) { if (g == f) return f; g = g->next; }
  return 0;
}

int mark_fn(struct Fn *f) {
  if (!f || f->marked) return 0;            // the mark is also the visited set
  if (libmode && !fn_own(f)) return 0;      // -c: a prelude call stays an
  f->marked = 1;                            // undefined reference - walking
  return mark_body(f->body);                // its body would define it here
}

// the same discipline pays for data: a static no marked body names (the prelude's
// pnum scratch in a program that never calls put_int) is dropped whole, and the
// used ones pack down from 8 - the runtime words stay at .Ldata+0..+7. Parse
// laid the statics out by source order with no view of the call graph, so this
// is where the image learns its true statics area: every off read after here
// (var_base's addw immediates, the header init, the zero span, dataoff) follows
// the packed values, and a program that names no prelude static keeps the
// exact bytes it had before the prelude owned one.
int stat_compact(void) {
  struct Sym *s; int cur;
  cur = 8;
  s = statlist;
  while (s) {
    if (s->used) { s->off = cur; cur = cur + s->span; }
    s = s->next;
  }
  statoff = cur;
  return 0;
}

// the whole program to the file path: the header, the functions in source order, and
// the data image (cc's write_data shape; the string literals join it in Task 5)
int emit_program(char *path) {
  struct Fn *f; struct Node *h; int pend; char *txt;
  obuf = malloc(OBUFSZ);
  if (!obuf) { kwrite2("kiln: out of memory\n"); return 1; }
  opos = 0;
  labn = 0;
  if (optO) {                       // -O: the text lands in the capture, not the fd;
    if (ocap_init()) return 1;      // the open still speaks for an unwritable path
  }
  ofd = open(path, 577, 420);                          // O_WRONLY|O_CREAT|O_TRUNC 0644
  if (ofd < 0) { kwrite2("kiln: cannot write "); kwrite2(path); kwrite2("\n"); return 1; }
  oput("\t.syntax unified\n\t.thumb\n\t.text\n");
  lithead = 0;
  littail = 0;
  hdrhead = 0;
  hdrtail = 0;
  hdrarea = 0;
  xtblhead = 0;
  xtbltail = 0;
  xtblarea = 0;
  if (libmode) {                          // -c: EVERY defined fn of the source
    f = fnlist;                           // is code - no reachability drop and
    while (f) { mark_fn(f); f = f->next; }   // no main to mark from; the
  }                                       // prelude's fns stay unmarked, which
  else if (linkarchive) {                 // linking an object/archive: the whole
    f = prevfns;                          // prelude is code, not just what main
    while (f) { mark_fn(f); f = f->next; }   // reaches - a member's bl put_int
    mark_fn(fn_find("main"));             // resolves against THIS image, and its
  }                                       // statics ride the marking of the fns
  else mark_fn(fn_find("main"));          // that name them (pnum, wscratch)
  stat_compact();                           // and its data only what that walk names
  dataoff = statoff;                        // past DCUR/DGROW and the static slots
  oomoff = dataoff;
  dataoff = dataoff + strlen(oommsg);         // the pool's message joins the image
  trapoff = dataoff;                          // and the bounds trap's, NUL-terminated
  dataoff = dataoff + strlen(trapfmt) + 1;    // (printf reads it as a C string)
  fitoff = dataoff;                           // and the syscall fit trap's
  dataoff = dataoff + strlen(fitfmt) + 1;
  f = prevfns;                            // assign literal offsets first, and
  while (f) { if (f->marked) lit_walk_stmts(f->body); f = f->next; }   // only the
  f = fnlist;                             // reachable fns (the prelude reads
  while (f) { if (f->marked) lit_walk_stmts(f->body); f = f->next; }   // as the
                                          // source before the user's)
  hdrbase = dataoff;
  if (hdrhead) {                          // the slots hold header words: start
    hdrpad = (8 - (hdrbase & 7)) & 7;     // the area 8-aligned and let emit_data
    hdrbase = hdrbase + hdrpad;           // pad the image to match
  }
  else hdrpad = 0;
  h = hdrhead;                              // the lend-site slots join the end
  while (h) { h->off = h->off + hdrbase; h = h->c; }   // of the finished image
  xtblbase = hdrbase + hdrarea;             // the exec tables follow the slots:
  if (xtblhead) {                           // words only, so the area starts
    xtblpad = (4 - (xtblbase & 3)) & 3;     // 4-aligned and emit_data pads to
    xtblbase = xtblbase + xtblpad;          // match (R1: no exec, no area)
  }
  else xtblpad = 0;
  h = xtblhead;                             // every exec site's table is baked
  while (h) { h->off = h->off + xtblbase; h = h->c; }   // per call site
  argcoff = 0; argvoff = 0; argpad = 0;
  if (needsargs && !libmode) {            // argc/argv used: the two save words
    argpad = (4 - ((xtblbase + xtblarea) & 3)) & 3;    // close the image, 4-aligned
    argcoff = xtblbase + xtblarea + argpad;   // for the ldr pair (R1: a program
    argvoff = argcoff + 4;                  // that names neither keeps its bytes)
  }                                       // -c: the slots are the APP's bytes,
                                          // named by the kargc/kargv symbols
  poolbaseoff = 0; poolszoff = 0;           // pool() users only: the anchor words
  poolmsgoff = 0; pooloomoff = 0;           // and the two messages close the image
  poolpad = 0;                              // at the true end (after the argc/argv
  if (poolusers) {                          // words when they are there), so every
    pend = xtblbase + xtblarea;             // existing offset is untouched. With
    if (needsargs) pend = argvoff + 4;      // no hdr/xtbl/argv area the end is the
    poolpad = (4 - (pend & 3)) & 3;         // raw post-literal dataoff - literal
    poolbaseoff = pend + poolpad;           // lengths are arbitrary, so the anchor
    poolszoff = poolbaseoff + 4;            // words pad up to 4 like every other
    poolmsgoff = poolbaseoff + 8;           // word region of the image (hdrpad,
    pooloomoff = poolmsgoff + strlen(poolmsg);   // xtblpad, argpad) before the
    dataoff = pooloomoff + strlen(pooloommsg);   // ldr/str shapes read and write
  }                                         // them; the messages' odd lengths last
  f = prevfns;
  while (f) {
    if (f->marked) { emit_fn(f); if (nerr) break; }
    f = f->next;
  }
  f = fnlist;
  while (f) {
    if (f->marked) { emit_fn(f); if (nerr) break; }
    f = f->next;
  }
  oput("\t.data\n.Ldata:\n");
  emit_data();
  oflush();
  if (optO) {                 // -O: the whole capture through opt_pass, and only
    txt = opt_pass(ocap, oclen);   // its answer reaches the file (v0: the same
    if (write(ofd, txt, optolen) != optolen) {   // bytes - the identity pass-through)
      kwrite2("kiln: cannot write ");
      kwrite2(path);
      kwrite2("\n");
      close(ofd);
      unlink(path);
      return 1;
    }
    if (b27tfl > 0 && write(ofd, b27tf, b27tfl) != b27tfl) {   // rule 19's stamp
      kwrite2("kiln: cannot write ");                          // ledger, last bytes
      kwrite2(path);
      kwrite2("\n");
      close(ofd);
      unlink(path);
      return 1;
    }
  }
  if (close(ofd) < 0) { kwrite2("kiln: cannot write "); kwrite2(path); kwrite2("\n"); unlink(path); return 1; }
  ofd = -1;
  return nerr;
}
