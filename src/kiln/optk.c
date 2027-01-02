// optk.c - kiln -O: the pass over the captured assembly (phase 21).
//
// v0 was the identity: opt_pass handed the captured text back unchanged, so
// the flag's plumbing (the capture in emit.c, the option in main.c, the write
// at emit_program's tail) landed and pinned byte-for-byte before any rule
// rode on it. Task 3 adds the Stage A rules: the KEEP list adjudicated from
// the fingerprint table (docs/NOTES-phase21.md), mirrored rule for rule from
// src/compiler/opt.c and src/compiler/licm.c and adapted to the line arrays
// this file builds from the captured TEXT (cc's peep owns an emit-time line
// list; kiln -O owns a string). peep() is cc's driver (licm.c:510) with the
// dropped rules removed: full-corpus sweeps until a sweep changes nothing,
// the 16-round cap included, in cc's dispatch order - peep_astore is checked
// from the froff line BEFORE peep_push can claim the same window (licm.c:535
// / 532), and tor9 (the one controller-approved addition, the pool-slot fold
// at addw r0, r9, #N) rides a dispatch arm of its own because kiln - unlike
// cc - addresses .Ldata that way.
//
// The rules: peep_ld (subw/addw r0, r7, #N ; LD r0, [r0] -> LD r0, [r7, #off];
// opt.c:428), peep_push and its fallback peep_push2 (push {r0} X pop {r1} ->
// mov r1, r0 X; opt.c:221/257), peep_ite (the bool materialization collapse,
// opt.c:389), peep_br (the branch shapes, opt.c:407), peep_astore (the frame
// assignment window, licm.c:438), peep_r1fr (r1 frame aliases, opt.c:304),
// peep_dce (dead mov into r0-r3, fp.c:242) and tor9 (addw r0, r9, #N ; LD/ST
// rX, [r0] -> the direct [r9, #N] form, kiln-only). The thirteen zero-hit rules
// stay dropped; re-fingerprint if codegen changes. Stage B (Task 4) adds the
// trimframe mirror: SHRINK a reserved frame to `sub sp, #sz` and DROP a
// zero-size reservation, after the rounds, keyed on kiln's exact prologue
// (see the stage B section for the two rules, their guards and the census).
//
// Task 2 built the line arrays: build_lines() splits the captured text into
// cc's line-array shape (src/compiler/opt.c's lkind/ltext/lpool plus the llab/
// lcond label fields), but built from the TEXT, because kiln -O sees a string
// where cc's peep sees the emit-time list. Task 4 adds the Stage B trimframe
// mirror (the sweep after the rounds converge, cc's stmt.c:390 placement): see
// the trim_fn comment for its two rules, its guards and its deviations. opt_pass answers with the lines'
// texts concatenated EXCEPT the L_DEL-marked ones: the re-emitter contract is
// pure concatenation of the surviving lines' verbatim spans, not normaliza-
// tion - every line stores its span byte-exact, its newline included, a re-
// write appends new text to lpool and moves ltext (cc's pset), a deletion is
// an L_DEL mark (cc's pdel), and everything else is emitted exactly as emit.c
// wrote it. A fold never re-flows a line it did not rewrite.
//
// The barrier laws every rule obeys (spec 2026-12-12-kiln-phase21 Mechanism,
// binding - they exist because a whole-file text pass has none of the structure
// cc's per-function arrays get for free):
//
//   - ALL labels are kept, even an unreferenced kL. This is a deliberate
//     deviation from the cc mirror (cc's peep deletes L_LAB lines with
//     labref == 0, licm.c:522): kiln's .globl/main entry face and the trap-tail
//     labels must survive, and keeping every label is the cheap sound rule.
//   - Directives and the .data/.Ldata image are line kinds of their own and
//     hard barriers: .syntax, .thumb, .text, .global and .data are L_DIR; the
//     .data line opens data mode, and every line after it - .Ldata:, the
//     image's .byte lines, the kargc/kargv labels - is L_DAT. No rule matches
//     or deletes either kind.
//   - Every call and return is a barrier (bl, blx rX, the blx r8 tool-shape,
//     bx lr, pop {r7, pc}): L_BAR, with its kind spelled in lcond (1 call,
//     2 the epilogue pop, 3 bx) for the liveness walk: at a call r0-r3 and r12
//     die (cc opt.c:132's rule), at the epilogue pop only r0 survives (it is
//     the result), and past a bx nothing is ever called dead. A branch is its
//     own kind (L_BR) with its kL target decoded, so a rule can follow control
//     flow - and a rewrite of a branch's condition or target rewrites its TEXT
//     (btext), because the re-emitter prints text, not the decoded fields.
//   - Each function's lines form a closed window (lwin): every .global NAME
//     plus its NAME: head opens one, and a rule firing across a function
//     boundary miscompiles silently. Every pattern scan stops at an lwin
//     change, and so does dead()/fdead(): across the boundary the answer is
//     "not dead".
//   - Anything the classifier does not recognize is L_UNK - the default
//     safe: never matchable, never deletable, and as much a barrier as a
//     call is. The mnemonic list is audited against every line shape emit.c
//     can emit (docs/NOTES-phase21.md): a dialect change that emits a new
//     mnemonic lands in L_UNK, visible and inert, until the audit catches up.
//   - The movw #:lower16:X / movt #:upper16:X pair is one indivisible unit:
//     ld resolves the pair against a symbol (emit.c's r9_dloc/r9_sym), so no
//     rule may fold, move or delete one half. No rule's anchor names movw or
//     movt (dce matches mov exactly, the window rules keep their interior
//     lines in place, and peep_push's rename - which can rename a pair's r1
//     to r2 - rewrites both halves in place and never reorders or splits them).
//   - Kiln has no PC-relative literal pools, so deleting a line never shifts
//     a pool distance - the one real simplification over the cc mirror.
//
// Written in the subset the committed cc compiles (kiln.h's bootstrap note).

#include "kiln.h"

int optolen;               // the byte length of opt_pass's answer

// the line kinds (cc's opt.c names, extended for a whole-file pass: cc has
// L_INS/L_LAB/L_BR/L_DEL; kiln's text also holds directives, the data image,
// call/return barriers and the unknown). L_DEL is the deletion mark the rules
// set (cc's pdel); the re-emitter skips it.
enum { L_INS = 1, L_LAB, L_DIR, L_DAT, L_BAR, L_BR, L_UNK, L_DEL };

// The line arrays, one per line of the captured text:
//
//   ltext[i]   line i's text at lpool + ltext[i], NUL terminated: the span
//              byte-exact as captured, INCLUDING its trailing newline, so
//              concatenating the texts re-emits the capture exactly and a
//              rewrite appends new text to lpool and moves ltext (cc's pset).
//              Nothing frees: kiln is short lived (state.c's arena rule).
//   llab[i]    L_LAB: the defined kL id, -1 for a named label (a function
//              head, or kargc/kargv - those sit in the image and are L_DAT).
//              L_BR: the branch's target kL id, -1: not a decodable kL.
//   lcond[i]   cc's shape: 0..9 index the branch conditions (brcond below),
//              -1 is an unconditional b; on L_BAR it spells the barrier kind
//              (1 call, 2 the epilogue pop, 3 bx) for dead()/fdead(); on
//              other lines it stays -1 unused.
//   lwin[i]    the rewrite window: every .global NAME + NAME: function head
//              opens the next one, so no rule ever spans two functions.
//   labline[n] the line defining kLn, -1: no line does (sized maxlab + 2).
//
// A rule treats L_DIR, L_DAT, L_BAR and L_UNK as hard barriers and stops at
// an lwin change; that is the law section above made concrete.
int *lkind; int *ltext; int *llab; int *lcond; int *lwin; int nlines; int lcap;
int *wmain;                 // wmain[w]: window w's function is named main (stage B:
                            // main's entry glue makes its frame trim conservative)
char *lpool; int lppos; int lpcap;   // lpcap: the pool's byte capacity
int *labline; int maxlab;

int ispre(char *t, char *p) {         // t starts with p's bytes
  int i; i = 0;
  while (p[i]) { if (t[i] != p[i]) return 0; i = i + 1; }
  return 1;
}

int same(char *t, int n, char *u) {   // t[0..n) is all of u (NUL after n)
  int i; i = 0;
  while (i < n) { if (t[i] != u[i]) return 0; i = i + 1; }
  return u[i] == 0;
}

// t[0..n) is kL plus digits and nothing else: the label id, -1: it is not one
int kldig(char *t, int n) {
  int i; int v;
  if (n < 3 || t[0] != 'k' || t[1] != 'L') return -1;
  v = 0; i = 2;
  while (i < n) {
    if (t[i] < '0' || t[i] > '9') return -1;
    v = v * 10 + t[i] - '0';
    if (v > 65535) return -1;
    i = i + 1;
  }
  return v;
}

// a label name as kiln spells one: [A-Za-z_][A-Za-z0-9_]*
int islabname(char *t, int n) {
  int i;
  if (n < 1) return 0;
  if (!((t[0] >= 'a' && t[0] <= 'z') || (t[0] >= 'A' && t[0] <= 'Z') || t[0] == '_')) return 0;
  i = 1;
  while (i < n) {
    if (!((t[i] >= 'a' && t[i] <= 'z') || (t[i] >= 'A' && t[i] <= 'Z')
        || (t[i] >= '0' && t[i] <= '9') || t[i] == '_')) return 0;
    i = i + 1;
  }
  return 1;
}

// the branch family kiln emits: the condition index (cc's lcond value), -1
// for the unconditional b/b.w, -2: not a branch. Only the .w spellings land
// in the dialect; a bare beq would classify L_UNK, which is the safe side.
// The index pairs are inverses under ^1, exactly as cc's CC_* constants are.
int brcond(char *m) {
  if (!strcmp(m, "b.w")) return -1;
  if (!strcmp(m, "beq.w")) return 0;
  if (!strcmp(m, "bne.w")) return 1;
  if (!strcmp(m, "bhs.w")) return 2;
  if (!strcmp(m, "blo.w")) return 3;
  if (!strcmp(m, "bhi.w")) return 4;
  if (!strcmp(m, "bls.w")) return 5;
  if (!strcmp(m, "bge.w")) return 6;
  if (!strcmp(m, "blt.w")) return 7;
  if (!strcmp(m, "bgt.w")) return 8;
  if (!strcmp(m, "ble.w")) return 9;
  return -2;
}

// the 2-char name of condition k (the same table brcond indexes)
int ccchr(int k, int s) {
  if (k == 0) { if (s) return 'q'; return 'e'; }
  if (k == 1) { if (s) return 'e'; return 'n'; }
  if (k == 2) { if (s) return 's'; return 'h'; }
  if (k == 3) { if (s) return 'o'; return 'l'; }
  if (k == 4) { if (s) return 'i'; return 'h'; }
  if (k == 5) { if (s) return 's'; return 'l'; }
  if (k == 6) { if (s) return 'e'; return 'g'; }
  if (k == 7) { if (s) return 't'; return 'l'; }
  if (k == 8) { if (s) return 't'; return 'g'; }
  if (k == 9) { if (s) return 'e'; return 'l'; }   // le: 'l' then 'e' (the fix
  return 'e';                 // round: 9 used to spell 'ee', killing ite gt/le
}                             // folds and would spell bee.w for a ble/w branch)

// the condition index of a 2-char name, -1: not one
int ccidx(char a, char b) {
  int k;
  k = 0;
  while (k < 10) { if (ccchr(k, 0) == a && ccchr(k, 1) == b) return k; k = k + 1; }
  return -1;
}

// every non-branch mnemonic emit.c can emit (the audit in
// docs/NOTES-phase21.md lists each with the line shapes; bl/blx/bx and the
// epilogue pop are L_BAR and branches are L_BR, handled before this runs).
// Unknown spells L_UNK.
int mnemok(char *m) {
  if (!strcmp(m, "add") || !strcmp(m, "add.w") || !strcmp(m, "adds")
    || !strcmp(m, "addw") || !strcmp(m, "ands") || !strcmp(m, "asr.w")) return 1;
  if (!strcmp(m, "bic.w") || !strcmp(m, "cmn") || !strcmp(m, "cmp")
    || !strcmp(m, "eors")) return 1;
  if (!strcmp(m, "ite")) return 1;
  if (!strcmp(m, "ldr") || !strcmp(m, "ldrb") || !strcmp(m, "lsl")
    || !strcmp(m, "lsl.w")) return 1;
  if (!strcmp(m, "mls")) return 1;
  if (!strcmp(m, "mov") || !strcmp(m, "moveq") || !strcmp(m, "movge")
    || !strcmp(m, "movgt") || !strcmp(m, "movle") || !strcmp(m, "movlt")
    || !strcmp(m, "movne") || !strcmp(m, "movs") || !strcmp(m, "movt")
    || !strcmp(m, "movw") || !strcmp(m, "muls") || !strcmp(m, "mvns")) return 1;
  if (!strcmp(m, "negs") || !strcmp(m, "orrs")) return 1;
  if (!strcmp(m, "pop") || !strcmp(m, "push")) return 1;
  if (!strcmp(m, "sdiv") || !strcmp(m, "str") || !strcmp(m, "strb")
    || !strcmp(m, "sub") || !strcmp(m, "sub.w") || !strcmp(m, "subs")
    || !strcmp(m, "subw")) return 1;
  return 0;
}

// the capture into the line arrays: every line of [text, text + len) becomes
// one entry whose text is the span verbatim (newline included) plus a NUL,
// and gets its kind, kL decode, window. .data opens data mode; .global NAME
// followed by NAME: opens a window. The pool carries every rule rewrite after
// the builder is done, so it gets a slack over the captured bytes; space()
// below refuses a fold that would run past it (a kiln -O that simply skips a
// fold is still correct, just less optimized).
//
// The @prom side channel (phase 23 Task 2, grammar pinned in
// docs/NOTES-phase23.md): emit.c splices "@prom <off> <p|l>" lines right after
// each NAME: head on the speed face. build_lines RECOGNIZES, RECORDS and DROPS
// them: a channel line never becomes a line array entry, so no @ byte can ever
// reach opt_pass's answer, the assembler or a -S file on any face. Every line
// recognized lands one PromFlag in the flat proms table (parallel promwin
// spells the window, lwin's 1-based id): PRESENT = promotable candidate,
// ABSENT for a slot = esc=1, refuse-by-default (law 1's replacement).
// Task 2 (law 10) adds the third flag letter c: a rule-19 cursor slot, an
// ordinary candidate PLUS the cursor admission in pm_weights' selection
// (prom_cursor). A malformed @-line is NOT dropped: it classifies L_UNK (loud,
// inert) and the no-leak fixture fails the run.
struct PromFlag { int off; int isparam; int iscursor; };
struct PromFlag *proms;      // the channel's flags, one per recognized line
int *promwin;                // proms[k]'s window id
int nprom;                   // entries recorded (<= the capture's line count)
int nwin;                    // windows the builder saw (the wid it ended on)
// 1 when window win's channel flagged the slot at r7 frame offset off (froff's
// spelling: negative below r7) as a promotable candidate; 0 when it did not
int prom_flag(int win, int off) {
  int k;
  k = 0;
  while (k < nprom) {
    if (promwin[k] == win && proms[k].off == off) return 1;
    k = k + 1;
  }
  return 0;
}
// law 10's cursor admission test: window win's channel flagged off as a
// rule-19 cursor slot ('c'); the ONLY candidate kind the promote law lets
// compete without the calllive economy witness (see pm_weights)
int prom_cursor(int win, int off) {
  int k;
  k = 0;
  while (k < nprom) {
    if (promwin[k] == win && proms[k].off == off && proms[k].iscursor) return 1;
    k = k + 1;
  }
  return 0;
}

#define PM_WNS 40              // window-name stride for promote's closure
char *bl_wname;              // bl_wname + w * PM_WNS: window w's function
                             // name as .global NAME spelled it
int build_lines(char *text, int len) {
  int n; int p; int a; int b; int i; int k; int e; int v; int c;
  int datamode; int pend; int wid;
  char *t; char *s; char *q; char m[16]; char pendname[NAMEMAX];

  n = 0; i = 0;
  while (i < len) { if (text[i] == '\n') n = n + 1; i = i + 1; }
  if (text[len - 1] != '\n') n = n + 1;    // a last line without its newline
  lcap = n + 66;                         // room for the late loop pass's inserts
  lkind = (int *)domalloc(lcap * 4);         // nothing frees: kiln is short lived
  ltext = (int *)domalloc(lcap * 4);
  llab = (int *)domalloc(lcap * 4);
  lcond = (int *)domalloc(lcap * 4);
  lwin = (int *)domalloc(lcap * 4);
  wmain = (int *)domalloc((n + 2) * 4);
  proms = (struct PromFlag *)domalloc((n + 2) * sizeof(struct PromFlag));
  promwin = (int *)domalloc((n + 2) * 4);   // channel lines are a subset of the
  nprom = 0;                              // lines: n + 2 entries always fit
  bl_wname = (char *)domalloc((n + 2) * PM_WNS);
  i = 0;
  while (i < (n + 2) * PM_WNS) { bl_wname[i] = 0; i = i + 1; }
  i = 0;
  while (i < n + 2) { wmain[i] = 0; i = i + 1; }
  lpcap = len + n + 8 + len / 2 + 65536;   // every span plus one NUL per line,
  lpool = domalloc(lpcap);                   // plus the rewrite slack
  nlines = 0; lppos = 0;
  datamode = 0; pend = 0; wid = 0;
  p = 0;
  while (p < len) {
    a = p;
    while (p < len && text[p] != '\n') p = p + 1;
    if (p < len) p = p + 1;                // the newline belongs to the line
    b = p;
    if (a + 6 <= b && text[a] == '@' && text[a + 1] == 'p' && text[a + 2] == 'r'
        && text[a + 3] == 'o' && text[a + 4] == 'm' && text[a + 5] == ' ') {
      k = a + 6; v = 0; c = 0; e = 0;      // @prom <off> <p|l|c>: exact grammar
      if (k < b && text[k] == '-') { c = 1; k = k + 1; }
      while (k < b && text[k] >= '0' && text[k] <= '9') {
        if (e < 9) v = v * 10 + (text[k] - '0');   // cap the parse: no int overflow
        e = e + 1; k = k + 1;
      }
      if (e > 0 && e <= 9 && c) v = -v;
      // A malformed line falls through as L_UNK.  Do not record a valid
      // prefix: a forged flag could authorize a real slot at the same offset.
      if (e > 0 && e <= 9 && k < b && (text[k] == ' ' || text[k] == '\t')) {
        k = k + 1;
        while (k < b && (text[k] == ' ' || text[k] == '\t')) k = k + 1;
        if (k < b && (text[k] == 'p' || text[k] == 'l' || text[k] == 'c')
            && (k + 1 == b || (k + 2 == b && text[k + 1] == '\n'))) {
          proms[nprom].off = v;
          proms[nprom].isparam = text[k] == 'p';
          proms[nprom].iscursor = text[k] == 'c';
          promwin[nprom] = wid;
          nprom = nprom + 1;
#ifdef KOPT_TRACE               // the grammar's both-sides pin (Task 2): every
          fprintf(stderr, "KOPTPROM %d %d\n", wid, v);   // recorded flag, window
#endif                                              // and offset (debug build)
          p = b;
          continue;
        }
      }
    }
    ltext[nlines] = lppos;
    k = a;
    while (k < b) { lpool[lppos] = text[k]; lppos = lppos + 1; k = k + 1; }
    lpool[lppos] = 0; lppos = lppos + 1;
    llab[nlines] = -1; lcond[nlines] = -1;
    t = lpool + ltext[nlines];
    s = t;
    if (*s == '\t') s = s + 1;
    if (datamode) {
      lkind[nlines] = L_DAT;               // the image: .Ldata:, .byte, kargc:
    }
    else if (*s == '.') {
      lkind[nlines] = L_DIR;               // .syntax, .thumb, .text, .data, .global
      if (ispre(s, ".data")) {
        c = s[5];
        if (c == 0 || c == '\n' || c == '\t' || c == ' ') datamode = 1;
      }
      if (ispre(s, ".global")) {
        c = s[7];
        if (c == 0 || c == '\n' || c == '\t' || c == ' ') {
          q = s + 7;
          while (*q == '\t' || *q == ' ') q = q + 1;
          e = 0;
          while (*q && *q != '\n' && *q != '\t' && *q != ' ') {
            if (e < NAMEMAX - 1) pendname[e] = *q;
            e = e + 1; q = q + 1;
          }
          if (e > NAMEMAX - 1) e = NAMEMAX - 1;
          pendname[e] = 0;
          pend = 1;                        // the label below may open a window
        }
      }
    }
    else {
      e = 0;
      while (s[e] && s[e] != '\n') e = e + 1;
      if (e > 0 && s[e - 1] == ':' && islabname(s, e - 1)) {
        lkind[nlines] = L_LAB;             // kL%d: or a named label
        llab[nlines] = kldig(s, e - 1);
        if (pend) {                        // NAME: right after .global NAME
          if (same(s, e - 1, pendname)) {
            wid = wid + 1;
            if (same(s, e - 1, "main")) wmain[wid] = 1;
            k = 0;
            while (k < PM_WNS - 1 && pendname[k]) {   // the closure's name
              bl_wname[wid * PM_WNS + k] = pendname[k];
              k = k + 1;
            }
            bl_wname[wid * PM_WNS + k] = 0;
          }
          pend = 0;
        }
      }
      else {
        e = 0;
        while (s[e] && s[e] != '\t' && s[e] != ' ' && s[e] != '\n') {
          if (e < 15) m[e] = s[e];         // a longer word cannot match a mnemonic
          e = e + 1;
        }
        if (e > 15) e = 15;
        m[e] = 0;
        q = s;
        while (*q && *q != '\t' && *q != ' ' && *q != '\n') q = q + 1;
        while (*q == '\t' || *q == ' ') q = q + 1;
        if (!strcmp(m, "bl") || !strcmp(m, "blx")) {
          lkind[nlines] = L_BAR;           // every call is a barrier
          lcond[nlines] = 1;
        }
        else if (!strcmp(m, "bx")) {
          lkind[nlines] = L_BAR;           // bx too: never emitted, barred by law
          lcond[nlines] = 3;
        }
        else if (!strcmp(m, "pop") && ispre(q, "{r7, pc}")
              && (q[8] == 0 || q[8] == '\n')) {
          lkind[nlines] = L_BAR;           // the epilogue pop returns
          lcond[nlines] = 2;
        }
        else {
          c = brcond(m);
          if (c > -2) {
            lkind[nlines] = L_BR;
            lcond[nlines] = c;
            e = 0;
            while (q[e] && q[e] != '\n') e = e + 1;
            llab[nlines] = kldig(q, e);    // -1 unless the target is a kL
          }
          else if (mnemok(m)) lkind[nlines] = L_INS;
          else lkind[nlines] = L_UNK;      // default safe: inert, a barrier
        }
      }
    }
    lwin[nlines] = wid;
    nlines = nlines + 1;
  }

  nwin = wid;                    // the channel's window ids (promwin) and the
                                 // rules' lwin share this final count
  maxlab = 0; i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] > maxlab) maxlab = llab[i];
    i = i + 1;
  }
  labline = (int *)domalloc((maxlab + 2) * 4);
  i = 0;
  while (i < maxlab + 2) { labline[i] = -1; i = i + 1; }
  i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] >= 0) labline[llab[i]] = i;
    i = i + 1;
  }
  return nlines;
}

// ------------------------------------------------------------------ peephole
// The rules below are cc's, adapted to the text line arrays: cc's lpool lines
// carry no leading tab and no newline; kiln's carry both, so every matcher
// anchors on the tab and accepts the newline as the line's end. Offsets folded
// into loads and stores stay multiples of the access size (as wants that).
int pchg;                    // a rewrite happened in this round
int kfire;                   // KOPT_TRACE: the rule id of the firing in flight (see peep)
int oppw;                    // opinfo(): the written register is only written, not also read
int oprd; int opmask; int opkind; int opn;   // opinfo(): register written (-1 none), registers read
                                             // (bit n: rn), kind (0 plain, 1 call, 2 return, 3 it
                                             // with opn instructions, 4 unknown)
char opmn[64];               // opinfo(): the mnemonic, copied

int nx(int i) { i = i + 1; while (i < nlines && lkind[i] == L_DEL) i = i + 1; return i; }
// Make count empty slots at at, shifting the line tables. The late loop pass
// inserts before a preheader label; labline is rebuilt by the caller.
int line_insert(int at, int count) {
  int i; int j;
  if (at < 0 || at > nlines || count < 1 || nlines + count >= lcap) return 0;
  i = nlines - 1;
  while (i >= at) {
    lkind[i + count] = lkind[i]; ltext[i + count] = ltext[i];
    llab[i + count] = llab[i]; lcond[i + count] = lcond[i]; lwin[i + count] = lwin[i];
    i = i - 1;
  }
  j = 0;
  while (j < count) {
    lkind[at + j] = L_INS; ltext[at + j] = 0; llab[at + j] = -1;
    lcond[at + j] = -1; lwin[at + j] = -1;
    j = j + 1;
  }
  nlines = nlines + count;
  return 1;
}
int isins(int i, char *s) {   // line i is "\t" s "\n" (cc's strcmp against the line)
  char *t; int n;
  if (i >= nlines || lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (*t != '\t') return 0;
  t = t + 1; n = 0;
  while (s[n]) { if (t[n] != s[n]) return 0; n = n + 1; }
  return t[n] == '\n' || t[n] == 0;
}
int preins(int i, char *s) {  // line i starts with "\t" s
  if (i >= nlines || lkind[i] != L_INS) return 0;
  if (*(lpool + ltext[i]) != '\t') return 0;
  return ispre(lpool + ltext[i] + 1, s);
}
// line i is "\t" s then a decimal number and the line end: the number, else -1
int pnum(int i, char *s) {
  char *t; int v;
  if (!preins(i, s)) return -1;
  t = lpool + ltext[i] + 1;
  while (*s) { if (*t != *s) return -1; t = t + 1; s = s + 1; }
  if (*t < '0' || *t > '9') return -1;
  v = 0;
  while (*t >= '0' && *t <= '9') { if (v > 100000) return -1; v = v * 10 + *t - '0'; t = t + 1; }
  if (*t != '\n' && *t != 0) return -1;
  return v;
}
int clen(int i) { char *t; int n;    // line i's length incl. tab and newline
  t = lpool + ltext[i]; n = 0; while (t[n]) n = n + 1; return n;
}
int space(int est) { return lppos + est <= lpcap; }   // rewrite room (see build_lines)
int ap(char *s) { while (*s) { lpool[lppos] = *s; lppos = lppos + 1; s = s + 1; } return 0; }
int apnum(int v) {                  // the decimal v (negative spelled with -)
  char d[12]; int n;
  if (v < 0) { lpool[lppos] = '-'; lppos = lppos + 1; v = -v; }
  n = 0;
  while (1) { d[n] = '0' + v % 10; v = v / 10; if (!v) break; n = n + 1; }
  while (n >= 0) { lpool[lppos] = d[n]; lppos = lppos + 1; n = n - 1; }
  return 0;
}
int endl() { lpool[lppos] = 0; lppos = lppos + 1; return 0; }
int pset(int i) { lkind[i] = L_INS; ltext[i] = lppos; pchg = 1; return 0; }  // the caller checked space()
int pdel(int i) { lkind[i] = L_DEL; pchg = 1; return 0; }
int labat(int l) {
  int t;
  if (l < 0 || l >= maxlab + 2) return -1;
  t = labline[l];
  if (t < 0 || t >= nlines || lkind[t] != L_LAB || llab[t] != l) return -1;
  return t;
}
int lab_rebuild() {
  int i;
  i = 0; while (i < maxlab + 2) { labline[i] = -1; i = i + 1; }
  i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] >= 0) labline[llab[i]] = i;
    i = i + 1;
  }
  return 0;
}
int regword(char *t, int n) {               // t[0..n) as a register number, -1 if it is not one
  if (n == 2 && t[0] == 'r' && t[1] >= '0' && t[1] <= '9') return t[1] - '0';
  if (n == 3 && t[0] == 'r' && t[1] == '1' && t[2] >= '0' && t[2] <= '5') return 10 + t[2] - '0';
  if (n == 2 && t[0] == 's' && t[1] == 'p') return 13;
  if (n == 2 && t[0] == 'l' && t[1] == 'r') return 14;
  if (n == 2 && t[0] == 'p' && t[1] == 'c') return 15;
  return -1;
}
int mnis(char *s) { return !strcmp(opmn, s); }
int peep_push2(int a);       // cc's opt.c carries the same same-file forward
int bra_ins(int i);          // (reattr section) a branch line peep rewrote
int ren12(int i);            // references (peep_push falls back one line down)
// the registers an instruction line writes and reads (conservative: a register the first
// operand also reads counts as read, an unknown form as kind 4) - cc's opt.c:52 over the
// tab-led line (the leading tab skipped; the trailing newline is just another delimiter)
int opinfo(int i) {
  char *t; char *w; int n; int r; int first; int nops; int purew; int b;
  t = lpool + ltext[i];
  if (*t == '\t') t = t + 1;
  n = 0; while (t[n] && t[n] != 9) { opmn[n] = t[n]; n = n + 1; } opmn[n] = 0;
  oprd = -1; opmask = 0; opkind = 0; opn = 0; oppw = 0;
  if (t[n] == 9) t = t + n + 1; else t = t + n;
  if (opmn[0] == 'i' && opmn[1] == 't') { opkind = 3; opn = n - 1; return 0; }
  first = 1; nops = 1; b = 0;
  while (*t) {
    if (*t == '#') { while (*t && *t != ',' && *t != ']') t = t + 1; }
    else if (*t == ',') { if (!b) nops = nops + 1; t = t + 1; }
    else if (*t == '[' || *t == '{') { b = 1; t = t + 1; }
    else if (*t == ']' || *t == '}') { b = 0; t = t + 1; }
    else if ((*t >= 'a' && *t <= 'z') || (*t >= 'A' && *t <= 'Z')) {
      w = t; while ((*t >= 'a' && *t <= 'z') || (*t >= 'A' && *t <= 'Z') || (*t >= '0' && *t <= '9') || *t == '_') t = t + 1;
      r = regword(w, t - w);
      if (r >= 0) {
        if (first && !b && oprd < 0) oprd = r; else opmask = opmask | (1 << r);
        if (b && mnis("pop")) { if (r == 15) opkind = 2; else if (oprd < 0) oprd = r; else opmask = opmask | (1 << r); }
        else if (b) opmask = opmask | (1 << r);
      }
      first = 0;
    }
    else t = t + 1;
  }
  if (mnis("pop")) { opmask = 0; return 0; }               // pop {r1} writes r1; {r7, pc} is L_BAR
  if (mnis("push")) { oprd = -1; return 0; }
  if (mnis("blx")) {                                        // blx rX (L_BAR today; decode-ready)
    if (oprd >= 0) opmask = opmask | (1 << oprd);
    oprd = -1; opkind = 1; if (opmask & 256) opmask = opmask | 7; return 0;
  }
  if (mnis("str") || mnis("strb") || mnis("strh") || mnis("cmp") || mnis("cmn") || mnis("tst")) {
    if (oprd >= 0) opmask = opmask | (1 << oprd);
    oprd = -1; return 0;
  }
  purew = nops >= 3 || mnis("mov") || mnis("movs") || mnis("movw") || mnis("mvns")
    || mnis("ldr") || mnis("ldrb") || (strlen(opmn) == 5 && ispre(opmn, "mov"));   // mov<cond> in an it block
  if (oprd >= 0 && !purew) opmask = opmask | (1 << oprd);
  oppw = purew;
  return 0;
}
// 1 if the value reg holds at line i is never read again (on every path) - cc's
// opt.c:102 walk, with the two whole-file additions the law section demands: the
// walk answers "not dead" once it leaves the window it started in, and kiln's
// calls/returns are L_BAR lines carrying their kind in lcond (the opkind 1/2
// checks below stay for opinfo's own classification). kiln drops cc's
// dvis/dstamp visit marks (opt.c:101) because its walk never continues past a
// label: every branch target lands on an L_LAB line that answers "alive", the
// fall-through only walks forward out of the window, and the depth cap bounds
// the conditional recursion (final review F2: the marks here were dead code).
int dead(int reg, int i, int depth) {
  int t; int k; int j; int a; int c; int w;
  if (depth > 40) return 0;
  w = -1;
  if (i < nlines) w = lwin[i];
  if (!w) return 0;                         // before the first function: no window to follow
  while (i < nlines) {
    if (lwin[i] != w) return 0;             // the function ended: the walk may not speak past it
    k = lkind[i];
    if (k == L_INS && bra_ins(i)) k = L_BR;  // a branch peep rewrote (pset files it under
                                            // L_INS; lcond and llab still hold): still a branch
    if (k == L_LAB) return 0;               // cc's break -> "alive" (opt.c: the label may be
                                            // an outside branch's target mid-span)
    else if (k == L_BR) {
      t = labat(llab[i]); if (t < 0) return 0;
      if (depth == 1) return 0;             // (a depth-1 query is one line deep: licm_ok's
      if (lcond[i] < 0) i = t;              // chain test. What a branch reaches is past it)
      else { if (!dead(reg, t, depth + 1)) return 0; i = i + 1; }
    }
    else if (k == L_BAR) {
      if (lcond[i] == 2) return reg != 0;                 // the epilogue pop: r0 is the result
      if (lcond[i] == 1) {
        opinfo(i);                                         // cc checks the line's own reads first:
        if (opmask & (1 << reg)) return 0;                 // the blx r8 syscall READS r0-r2 (opt.c's
        return reg <= 3 || reg == 12;                      // 256 -> 7 rule), so only r3 and r12 die
      }
      return 0;                                            // bx: nothing is ever dead past it
    }
    else if (k == L_INS) {
      opinfo(i);
      if (opkind == 4) return 0;
      if (opkind == 3) {                   // it block: conditional writes do not end the value
        j = i; a = 0; c = opn;
        while (c > 0) {
          j = nx(j); if (j >= nlines || lwin[j] != w || lkind[j] != L_INS) return 0;
          opinfo(j); if (opkind != 0 || (opmask & (1 << reg))) return 0;
          if (oprd == reg) a = a + 1;
          c = c - 1;
        }
        if (a == 2 && opn == 2) return 1;   // ite: written on both paths
        i = nx(j);
      }
      else {
        if (opmask & (1 << reg)) return 0;
        if (opkind == 2) return reg != 0;   // return: r0 is the result
        if (opkind == 1) return reg <= 3 || reg == 12;
        if (oprd == reg) return 1;
        i = i + 1;
      }
    }
    else if (k == L_DEL) i = i + 1;
    else return 0;                          // L_DIR/L_DAT/L_UNK: barrier, no answer
  }
  return 0;
}
// 1 if the flags at line i are never read again (cc's fdead, same two additions)
int fdead(int i, int depth) {
  int t; int k; int w;
  w = -1;
  if (i < nlines) w = lwin[i];
  if (!w) return 0;
  while (i < nlines) {
    if (lwin[i] != w) return 0;
    k = lkind[i];
    if (k == L_INS && bra_ins(i)) k = L_BR;  // as in dead(): a rewritten branch
    if (k == L_BR) {
      if (lcond[i] >= 0) return 0;
      t = labat(llab[i]); if (t < 0 || depth > 6) return 0;
      i = t; depth = depth + 1;
    }
    else if (k == L_BAR) return 1;          // a call or the epilogue pop: the flags die
    else if (k == L_INS) {
      opinfo(i);
      if (opkind == 3 || opkind == 4) return 0;
      if (opkind == 1 || opkind == 2 || mnis("vmrs")) return 1;
      if (mnis("cmp") || mnis("cmn") || mnis("tst") || mnis("adds") || mnis("subs") || mnis("movs") || mnis("lsls")
        || mnis("lsrs") || mnis("asrs") || mnis("muls") || mnis("ands") || mnis("orrs") || mnis("eors") || mnis("bics")
        || mnis("mvns") || mnis("rsbs")) return 1;
      if (mnis("adc") || mnis("sbc") || mnis("adcs") || mnis("sbcs")) return 0;
      i = i + 1;
    }
    else if (k == L_LAB || k == L_DEL) i = i + 1;   // labels and deletion marks walk past
    else return 0;                                  // L_DIR/L_DAT/L_UNK: barrier, no answer
  }
  return 0;
}
// Phase 30: the full walk. dead() gives up at every label, which is cc's
// wall and costs nearly every fold inside a loop (a loop body starts and ends
// at labels). xdead() answers the same question by following every path from
// line i: through labels, down both sides of a conditional branch, around
// loops. A line seen before on this query is not walked again (a path that
// comes back without reading the register adds no read). Any line it cannot
// judge answers "alive", as in dead(): a window edge, a branch with no known
// target, a bx, an unknown line. At a call only r0-r3 and r12 die; r4 and up
// answer "alive" there (a callee may or may not keep them: the safe side).
// The sweeps that run after promote use it (pxd, see kdead()); the first
// sweep keeps dead(), so the text reattr, promote and trim read is unchanged.
int *xvis; int *xstk; int xstamp; int pxd; int xcap;
int relay_on; int nrelay;      // phase 34 (rule 36, see relay_pass)
int rl_lab[160]; int rl_rs[160]; int rl_rd[160]; int rl_win[160];
int relay_of(int i) {          // the relay a "bCC.w kLrN" line names, -1 if it is none
  char *t; int n;
  if (llab[i] >= 0) return -1;
  t = lpool + ltext[i];
  while (*t && *t != 'k') t = t + 1;
  if (t[0] != 'k' || t[1] != 'L' || t[2] != 'r' || t[3] < '0' || t[3] > '9') return -1;
  t = t + 3; n = 0;
  while (*t >= '0' && *t <= '9') { n = n * 10 + *t - '0'; t = t + 1; }
  if (*t != '\n' || n >= nrelay || rl_win[n] != lwin[i]) return -1;
  return n;
}
int xdead(int reg, int i) {
  int w; int sp; int k; int t; int j; int a; int c; int bit;
  if (i >= nlines) return 0;
  w = lwin[i];
  if (!w || reg < 0 || reg > 12) return 0;
  if (!xvis || !xstk || xcap < nlines + 4) {
    xcap = nlines + 64;
    xvis = (int *)domalloc(xcap * 4);
    xstk = (int *)domalloc(xcap * 4);
    if (!xvis || !xstk) { xvis = 0; xcap = 0; return 0; }
    j = 0;
    while (j < xcap) { xvis[j] = 0; j = j + 1; }
    xstamp = 0;
  }
  xstamp = xstamp + 1;
  bit = 1 << reg;
  sp = 0; xstk[sp] = i; sp = sp + 1;
  while (sp > 0) {
    sp = sp - 1; i = xstk[sp];
    while (1) {
      if (i >= nlines || lwin[i] != w) return 0;
      if (xvis[i] == xstamp) break;
      xvis[i] = xstamp;
      k = lkind[i];
      if (k == L_INS && bra_ins(i)) k = L_BR;
      if (k == L_LAB || k == L_DEL) i = i + 1;
      else if (k == L_BR) {
        j = relay_of(i);                       // a relay: "mov rd, rs ; b trap"
        if (j >= 0 && lcond[i] >= 0) {
          if (reg == rl_rs[j]) return 0;
          if (reg == rl_rd[j]) { i = i + 1; continue; }
          t = labat(rl_lab[j]);
        }
        else t = labat(llab[i]);
        if (t < 0 || lwin[t] != w) return 0;
        if (lcond[i] < 0) i = t;
        else { xstk[sp] = t; sp = sp + 1; i = i + 1; }
      }
      else if (k == L_BAR) {
        if (lcond[i] == 2) { if (reg == 0) return 0; break; }   // the return: r0 is the result
        if (lcond[i] != 1) return 0;                             // bx
        opinfo(i);
        if (opmask & bit) return 0;
        if (reg <= 3 || reg == 12) break;
        return 0;
      }
      else if (k == L_INS) {
        opinfo(i);
        if (opkind == 4) return 0;
        if (opkind == 3) {                     // it block (dead() has the same arm, but
          j = i; a = 0; c = opn; t = opn;      // reads opn after the inner opinfo calls
                                               // cleared it, so its ite case never fires)
          while (c > 0) {
            j = nx(j); if (j >= nlines || lwin[j] != w || lkind[j] != L_INS) return 0;
            opinfo(j); if (opkind != 0 || (opmask & bit)) return 0;
            if (oprd == reg) a = a + 1;
            c = c - 1;
          }
          if (a == 2 && t == 2) break;         // ite: written on both sides
          i = nx(j);
        }
        else {
          if (opmask & bit) return 0;
          if (opkind == 2) { if (reg == 0) return 0; break; }
          if (opkind == 1) { if (reg <= 3 || reg == 12) break; return 0; }
          if (oprd == reg) break;
          i = i + 1;
        }
      }
      else return 0;
    }
  }
  return 1;
}
int kdead(int reg, int i) { if (pxd) return xdead(reg, i); return dead(reg, i, 0); }
// the load mnemonic of "LD\tr0, [r0]" on line i (its access size in *sz), else 0
char *ldform(int i, int *sz) {
  if (isins(i, "ldr\tr0, [r0]")) { *sz = 4; return "ldr"; }
  if (isins(i, "ldrb\tr0, [r0]")) { *sz = 1; return "ldrb"; }
  if (isins(i, "ldrh\tr0, [r0]")) { *sz = 2; return "ldrh"; }
  return 0;
}
char *stform(int i, int *sz) {
  if (isins(i, "str\tr0, [r1]")) { *sz = 4; return "str"; }
  if (isins(i, "strb\tr0, [r1]")) { *sz = 1; return "strb"; }
  if (isins(i, "strh\tr0, [r1]")) { *sz = 2; return "strh"; }
  return 0;
}
// a frame offset (negative: below r7) that a load or store of sz bytes can take
int offok(int off, int sz) {
  if (off % sz) return 0;
  if (off < 0) return -off <= 256 - sz;
  return off <= 4096 - sz;
}
// r7 frame offset of "subw/addw r0, r7, #N" on line i, or 1 (odd: never a valid offset) if not
int froff(int i) {
  int v;
  v = pnum(i, "subw\tr0, r7, #"); if (v >= 0) return -v;
  v = pnum(i, "addw\tr0, r7, #"); if (v >= 0) return v;
  return 1;
}
int lsoff(char *mn, char *rd, int off) {   // the line "\tmn\trd, [r7, #off]\n" (for pset)
  ap("\t"); ap(mn); ap("\t"); ap(rd); ap(", [r7, #"); apnum(off); ap("]\n"); endl(); return 0;
}
// the branch line "\tb{cc}.w\tkL<lab>\n" as emit.c spells it (for pset): the
// re-emitter prints TEXT, so peep_br/peep_ite rewrite the line, not just its
// decoded fields.
int btext(int cond, int lab) {
  ap("\tb");
  if (cond >= 0) { lpool[lppos] = ccchr(cond, 0); lppos = lppos + 1; lpool[lppos] = ccchr(cond, 1); lppos = lppos + 1; }
  ap(".w\tkL"); apnum(lab); ap("\n"); endl(); return 0;
}
// a line inside push {r0} ... pop {r1} that only computes r0: 1 if it does not touch r1 (or
// r2), 2 if it uses r1 as a scratch register for a data address (renamed to r2), 3 for r2
// as that scratch, 0 if it does something else
int pxline(int i) {
  int sz;
  if (lkind[i] != L_INS) return 0;
  if (preins(i, "movw\tr0, #") || preins(i, "movt\tr0, #") || preins(i, "subw\tr0, r7, #")
    || preins(i, "addw\tr0, r7, #") || preins(i, "addw\tr0, r9, #") || ldform(i, &sz)) return 1;
  if (preins(i, "ldr\tr0, [r7, #") || preins(i, "ldrb\tr0, [r7, #") || preins(i, "ldrh\tr0, [r7, #")) return 1;
  if (preins(i, "movw\tr1, #") || preins(i, "movt\tr1, #") || isins(i, "add.w\tr0, r9, r1")) return 2;
  if (preins(i, "movw\tr2, #") || preins(i, "movt\tr2, #") || isins(i, "add.w\tr0, r9, r2")) return 3;
  return 0;
}
// a line pxline() calls 2: the same with r2 for r1 (both halves of a movw/movt
// pair match this shape, so a pair rides along together - never split, law 4)
int to_r2(int i) {
  char *t; int n; int tb;
  t = lpool + ltext[i];
  if (isins(i, "add.w\tr0, r9, r1")) { pset(i); ap("\tadd.w\tr0, r9, r2\n"); endl(); return 0; }
  tb = 1;
  while (t[tb] && t[tb] != '\t') tb = tb + 1;             // the tab between mnemonic and operands
  if (!(t[tb] == '\t' && t[tb + 1] == 'r' && t[tb + 2] == '1'
        && (t[tb + 3] == ',' || t[tb + 3] == '\n'))) return 0;
  pset(i);
  n = 0;                                                   // "...\tr1" up to and including the r1,
  while (n < tb + 3) { lpool[lppos] = t[n]; lppos = lppos + 1; n = n + 1; }
  ap("r2");                                                // then r2,
  n = tb + 3;                                              // then everything from the r1 on
  while (t[n]) { lpool[lppos] = t[n]; lppos = lppos + 1; n = n + 1; }
  endl();
  return 0;
}
int idchar(char c) {
  return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
}
// push {r0} X pop {r1} -> mov r1, r0 X (cc's peep_push; the whole window stays
// inside one function, and a rename rewrites r1-scratch lines to r2 in place)
int peep_push(int a) {
  int j; int k; int r1; int r2; int w1; int w2; int k2; int w;
  w = lwin[a];
  r1 = 0; r2 = 0; w1 = 0; w2 = 0; k2 = 0; j = nx(a);
  if (!w) return 0;
  while (j < nlines && lwin[j] == w && !isins(j, "pop\t{r1}")) {
    k = pxline(j); if (!k) return peep_push2(a);
    if (k == 2) { r1 = 1; k2 = k2 + 1; if (isins(j, "add.w\tr0, r9, r1")) { if (!w1) return peep_push2(a); } else w1 = 1; }
    if (k == 3) { r2 = 1; if (isins(j, "add.w\tr0, r9, r2")) { if (!w2) return peep_push2(a); } else w2 = 1; }
    j = nx(j);
  }
  if (j >= nlines || lwin[j] != w || (r1 && r2)) return peep_push2(a);
  if (!space(k2 * 56 + 24)) return 0;
  if (r1) { k = nx(a); while (k < j) { if (pxline(k) == 2) to_r2(k); k = nx(k); } }
  pset(a); ap("\tmov\tr1, r0\n"); endl();
  pdel(j);
  return 1;
}
// push {r0} X pop {r1} where X uses r1 itself: X's r1 becomes r2 (X must not use r2, r2 must be
// free afterwards, and X must write r1 before it reads it) - cc's peep_push2
int peep_push2(int a) {
  int j; int w1; int n; int w;
  w = lwin[a];
  j = nx(a); w1 = 0; n = 0;
  if (!w) return 0;
  while (j < nlines && lwin[j] == w && !isins(j, "pop\t{r1}")) {
    if (lkind[j] != L_INS) return 0;
    opinfo(j);
    if (opkind != 0 || mnis("push") || mnis("pop")) return 0;
    if (oprd == 13 || (opmask & 8192) || oprd == 2 || (opmask & 4)) return 0;
    if ((opmask & 2) && !w1) return 0;
    if (oprd == 1) w1 = 1;
    n = n + 1; if (n > 40) return 0;
    j = nx(j);
  }
  if (j >= nlines || lwin[j] != w || !dead(2, nx(j), 0)) return 0;
  if (!space(41 * 56 + 24)) return 0;
  n = nx(a);
  while (n < j) { opinfo(n); if (oprd == 1 || (opmask & 2)) ren12(n); n = nx(n); }
  pset(a); ap("\tmov\tr1, r0\n"); endl();
  pdel(j);
  kfire = 3;                     // the trace: this firing is push2, not push
  return 1;
}
// line i with every register r1 spelled r2 (cc's ren12: nothing inside a #imm
// and nothing inside id-chars is touched; the newline rides the default arm)
int ren12(int i) {
  char *t; int prev;
  t = lpool + ltext[i]; pset(i); prev = 0;
  while (*t) {
    if (*t == '#') { while (*t && *t != ',' && *t != ']') { lpool[lppos] = *t; lppos = lppos + 1; prev = *t; t = t + 1; } }
    else if (t[0] == 'r' && t[1] == '1' && !idchar(t[2]) && !idchar(prev)) { ap("r2"); t = t + 2; prev = '2'; }
    else { lpool[lppos] = *t; lppos = lppos + 1; prev = *t; t = t + 1; }
  }
  endl();
  return 0;
}
// the size of "mn\trX, [r1]" on line i (a load or store through r1), else 0
int viar1(int i) {
  char *t; int n;
  if (i >= nlines || lkind[i] != L_INS || *(lpool + ltext[i]) != '\t') return 0;
  t = lpool + ltext[i] + 1; n = 0; while (t[n]) n = n + 1;
  if (n < 8 || strcmp(t + n - 7, ", [r1]\n")) return 0;
  if (preins(i, "ldr\t") || preins(i, "str\t")) return 4;
  if (preins(i, "ldrh\t") || preins(i, "strh\t")) return 2;
  if (preins(i, "ldrb\t") || preins(i, "strb\t")) return 1;
  return 0;
}
// subw/addw r1, r7, #N, then loads and stores through [r1] -> [r7, #off] - cc's peep_r1fr
int peep_r1fr(int a) {
  int off; int v; int j; int n; int cnt; int sz; char *t; int cl;
  if (!lwin[a]) return 0;
  v = pnum(a, "subw\tr1, r7, #"); if (v >= 0) off = -v; else { off = pnum(a, "addw\tr1, r7, #"); if (off < 0) return 0; }
  j = nx(a); n = 0; cnt = 0;
  while (j < nlines && lwin[j] == lwin[a] && lkind[j] == L_INS && n < 8) {
    opinfo(j); if (opkind != 0) break;
    sz = viar1(j);
    if (sz) {
      if (!offok(off, sz)) return 0;
      if (preins(j, "str\tr1") || preins(j, "strb\tr1") || preins(j, "strh\tr1")) return 0;
      cnt = cnt + 1;
      if (oprd == 1) { j = nx(j); break; }  // a load into r1 ends the address
    }
    else if (opmask & 2) return 0;
    else if (oprd == 1) break;
    j = nx(j); n = n + 1;
  }
  if (!cnt || !dead(1, j, 0)) return 0;
  if (!space(8 * 56 + 24)) return 0;
  n = nx(a);
  while (n < j) {
    if (viar1(n)) {
      t = lpool + ltext[n];                              // the span, tab and newline included
      cl = clen(n);                                      // (cl before pset moves ltext)
      pset(n);
      cnt = 0;
      while (cnt < cl - 7) { lpool[lppos] = t[cnt]; lppos = lppos + 1; cnt = cnt + 1; }  // up to ", [r1]\n"
      ap(", [r7, #"); apnum(off); ap("]\n"); endl();
    }
    n = nx(n);
  }
  pdel(a);
  return 1;
}
// ite C ; movC r0, #1 ; mov!C r0, #0 ; cmp r0, #0 ; beq/bne -> b!C/bC - cc's
// peep_ite. The fold drops four lines and rewrites the branch's TEXT (the
// re-emitter prints text, so the flipped condition must reach the bytes).
// a branch line: L_BR, or in the late sweeps one that an earlier rewrite
// filed under L_INS (pset does; lcond and llab still hold on such a line)
int isbr(int i) {
  if (i < 0 || i >= nlines) return 0;
  if (lkind[i] == L_BR) return 1;
  return pxd && lkind[i] == L_INS && bra_ins(i);
}
// 1 when no branch in the window targets the kL label on line l (a label the
// thread rule emptied: every label line stays in the text, law 1, so a rule
// that wants to read across one has to prove nobody lands there)
int lab_unref(int l) {
  int i; int w;
  if (llab[l] < 0) return 0;
  w = lwin[l]; if (!w) return 0;
  i = l - 1;
  while (i >= 0 && lwin[i] == w) {
    if ((lkind[i] == L_BR || (lkind[i] == L_INS && bra_ins(i))) && llab[i] == llab[l]) return 0;
    if (lkind[i] == L_UNK) return 0;
    i = i - 1;
  }
  i = l + 1;
  while (i < nlines && lwin[i] == w) {
    if ((lkind[i] == L_BR || (lkind[i] == L_INS && bra_ins(i))) && llab[i] == llab[l]) return 0;
    if (lkind[i] == L_UNK) return 0;
    i = i + 1;
  }
  return 1;
}
int peep_ite(int a) {
  int b; int c; int d; int e; int cc; int k; int n; char *t;
  if (!lwin[a] || !space(40)) return 0;
  t = lpool + ltext[a] + 1;
  n = clen(a);
  if (n != 8 || t[0] != 'i' || t[1] != 't' || t[2] != 'e' || t[3] != '\t' || t[6] != '\n') return 0;
  cc = ccidx(t[4], t[5]); if (cc < 0) return 0;
  b = nx(a); c = nx(b); d = nx(c);
  while (pxd && d < nlines && lkind[d] == L_LAB && lab_unref(d)) d = nx(d);   // a join nobody
  if (d >= nlines) return 0;                                                  // jumps to any more
  e = nx(d);
  if (b >= nlines || c >= nlines || d >= nlines || e >= nlines) return 0;
  if (lwin[b] != lwin[a] || lwin[c] != lwin[a] || lwin[d] != lwin[a] || lwin[e] != lwin[a]) return 0;
  if (!preins(b, "mov") || !preins(c, "mov") || !isins(d, "cmp\tr0, #0")) return 0;
  if (clen(b) != 14 || clen(c) != 14) return 0;    // "\tmovXY\tr0, #N\n": 14 bytes incl. tab, excl. NUL
  t = lpool + ltext[b] + 1;
  if (t[0] != 'm' || t[1] != 'o' || t[2] != 'v' || strcmp(t + 5, "\tr0, #1\n")
    || t[3] != ccchr(cc, 0) || t[4] != ccchr(cc, 1)) return 0;
  t = lpool + ltext[c] + 1;
  if (t[0] != 'm' || t[1] != 'o' || t[2] != 'v' || strcmp(t + 5, "\tr0, #0\n")
    || t[3] != ccchr(cc ^ 1, 0) || t[4] != ccchr(cc ^ 1, 1)) return 0;
  if (!isbr(e) || (lcond[e] != 0 && lcond[e] != 1)) return 0;
  k = labat(llab[e]); if (k < 0) return 0;
  if (!kdead(0, nx(e)) || !kdead(0, nx(k)) || !fdead(nx(e), 0) || !fdead(k, 0)) return 0;
                                            // (nx(k): the branch's own target label is the
                                            // entry being analysed, not a mid-span unknown)
  if (lcond[e] == 0) lcond[e] = cc ^ 1; else lcond[e] = cc;
  pset(e); btext(lcond[e], llab[e]);
  pdel(a); pdel(b); pdel(c); pdel(d);
  return 1;
}
// the branch shapes (cc's peep_br, licm counts br_fold/br_next_label/br_thunk
// in the corpus). cc's unreferenced-label cleanup (licm.c:520-522) is NOT
// mirrored: kiln keeps every label (law 1), so a folded-away branch leaves
// its target label standing and that is correct, just one line wider.
int peep_br(int a) {
  int j; int t; int u; int n; int w;
  w = lwin[a];
  if (!w) return 0;
  j = nx(a);
  if (lcond[a] < 0) {
    if (llab[a] < 0) return 0;
    n = j; while (n < nlines && lkind[n] == L_LAB && lwin[n] == w) { if (llab[n] == llab[a]) { pdel(a); return 1; } n = nx(n); }
    n = 0;                                  // unreachable lines up to the next label
    while (j < nlines && lwin[j] == w && lkind[j] != L_LAB) {
      if (lkind[j] != L_INS && lkind[j] != L_BR) break;   // kiln's other kinds stay
      pdel(j); j = nx(j); n = 1;
    }
    if (n) return 1;
  }
  else if (pxd && llab[a] >= 0 && j < nlines && lkind[j] == L_LAB) {   // bC L ; L: (late sweeps)
    n = j;
    while (n < nlines && lkind[n] == L_LAB && lwin[n] == w) { if (llab[n] == llab[a]) { pdel(a); return 1; } n = nx(n); }
  }
  if (lcond[a] < 0) n = 0;
  else if (j < nlines && lwin[j] == w && isbr(j) && lcond[j] < 0) {   // bC L1 ; b L2 ; L1: -> b!C L2 ; L1:
    n = nx(j);
    if (n < nlines && lwin[n] == w && lkind[n] == L_LAB && llab[a] >= 0 && llab[n] == llab[a]) {
      if (!space(32)) return 0;
      lcond[a] = lcond[a] ^ 1; llab[a] = llab[j]; pchg = 1;
      pset(a); btext(lcond[a], llab[a]);
      pdel(j); return 1;
    }
  }
  t = labat(llab[a]); if (t < 0) return 0;  // a branch to a b.w goes straight to its target
  u = t; while (u < nlines && lkind[u] == L_LAB) u = nx(u);
  if (u < nlines && lwin[u] == w && isbr(u) && lcond[u] < 0 && llab[u] != llab[a] && labat(llab[u]) >= 0) {
    if (!space(32)) return 0;
    llab[a] = llab[u]; pchg = 1;
    pset(a); btext(lcond[a], llab[a]); return 1;
  }
  if (lcond[a] >= 0 && u < nlines && lwin[u] == w && isbr(u) && lcond[u] == lcond[a] && llab[u] != llab[a] && labat(llab[u]) >= 0) {
    if (!space(32)) return 0;
    llab[a] = llab[u]; pchg = 1;            // the flags are the same there: it branches on too
    pset(a); btext(lcond[a], llab[a]); return 1;
  }
  return 0;
}
// address then load -> one load (cc's peep_ld; its add.w r9 arms stay dropped:
// kiln materializes globals with addw r0, r9, #N, which tor9 folds instead)
int peep_ld(int a) {
  int b; int off; int sz; char *mn;
  if (!lwin[a] || !space(64)) return 0;
  b = nx(a); mn = ldform(b, &sz); if (!mn) return 0;
  if (lwin[b] != lwin[a]) return 0;
  off = froff(a);
  if (off != 1 && offok(off, sz)) { pset(b); lsoff(mn, "r0", off); pdel(a); return 1; }
  return 0;
}
// subw/addw r0, r7, #N ; push {r0} ; X ; pop {r1} ; ST r0, [r1] -> X ; ST r0, [r7, #off]
// (cc's peep_astore: an assignment to a local whose right side uses r1 and r2. X
// must leave the pushed word alone: stack references only to words it pushed
// itself, a syscall's argv only over its own args.)
int peep_astore(int a) {
  int off; int b; int j; int dep; int n; int k; int sz; char *mn; int w;
  w = lwin[a];
  if (!w || !space(64)) return 0;
  off = froff(a); b = nx(a);
  if (off == 1 || b >= nlines || lwin[b] != w || !isins(b, "push\t{r0}")) return 0;
  if (!dead(0, nx(b), 0)) return 0;          // X does not read the address
  j = nx(b); dep = 0; n = 0;
  while (j < nlines && lwin[j] == w && !(dep == 0 && isins(j, "pop\t{r1}"))) {
    if (lkind[j] != L_INS) return 0;
    n = n + 1; if (n > 200) return 0;
    if (isins(j, "push\t{r0}")) dep = dep + 1;
    else if (isins(j, "pop\t{r1}")) dep = dep - 1;
    else if ((k = pnum(j, "add\tsp, #")) >= 0) { dep = dep - k / 4; if (dep < 0) return 0; }
    else if ((k = pnum(j, "ldr\tr1, [sp, #")) >= 0) { if (k >= 4 * dep) return 0; }   // a call's function address
    else if (isins(j, "mov\tr2, sp")) {      // a syscall: its args are the top movs r1, #n words
      k = 0; while (k < 8 && !preins(j, "movs\tr1, #")) { j = nx(j); k = k + 1; }
      if (k >= 8 || pnum(j, "movs\tr1, #") > dep) return 0;
      while (j < nlines && lwin[j] == w && !isins(j, "pop\t{r4}")) { if (lkind[j] != L_INS) return 0; j = nx(j); }
      if (j >= nlines) return 0;
    }
    else {
      opinfo(j);
      if (opkind == 4 || opkind == 2 || oprd == 13 || (opmask & 8192) || mnis("push") || mnis("pop")) return 0;
    }
    j = nx(j);
  }
  if (j >= nlines || lwin[j] != w) return 0;
  k = nx(j); mn = 0; if (k >= nlines || lwin[k] != w) return 0;
  if (isins(k, "str\tr0, [r1]")) { mn = "str"; sz = 4; }
  if (isins(k, "strb\tr0, [r1]")) { mn = "strb"; sz = 1; }
  if (isins(k, "strh\tr0, [r1]")) { mn = "strh"; sz = 2; }
  if (!mn || !offok(off, sz) || !dead(1, nx(k), 0)) return 0;
  pset(k); lsoff(mn, "r0", off);
  pdel(a); pdel(b); pdel(j);
  return 1;
}
// addw r0, r9, #N ; LD/ST rX, [r0] -> the direct [r9, #N] access (the beyond-
// mirror fold the controller adjudicated in, the corpus's 273 pool-slot sites).
// The rewrite keeps the line's own prefix and spells the operand "[r9, #N]" in
// the exact rendering emit.c uses for a base-plus-immediate access ("\tstr\tr0,
// [r1, #4]\n" and friends: a tab, mnem, tab, register, comma, space, then
// [base, #N]) - kiln never emitted a [r9, #N] line before -O, so this is the
// shape that rendering takes here. Only the widths kiln actually emits fold
// (ldr/ldrb/str/strb), only within the widths' own encodable immediate ranges
// (words 0..4095 multiple of 4, bytes 0..255: the 12-bit case the fingerprint
// flagged), and never the str r0, [r0] shape that stores the address itself.
int tor9(int a) {
  int b; int off; int sz; char *t; int n; int m; int rd;
  if (!lwin[a] || !space(80)) return 0;
  off = pnum(a, "addw\tr0, r9, #"); if (off < 0) return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a] || lkind[b] != L_INS) return 0;
  t = lpool + ltext[b] + 1;                    // the content: "mn\trd, [r0]\n"
  n = 0; while (t[n]) n = n + 1;
  if (n < 10 || n > 48 || strcmp(t + n - 7, ", [r0]\n")) return 0;
  if (preins(b, "ldr\t") || preins(b, "str\t")) sz = 4;
  else if (preins(b, "ldrb\t") || preins(b, "strb\t")) sz = 1;
  else return 0;
  m = 0; while (t[m] != '\t') m = m + 1;       // the rd between the operand tab and the comma
  n = m + 1; m = 0;
  while (t[n + m] && t[n + m] != ',') m = m + 1;
  rd = regword(t + n, m);
  if (rd < 0) return 0;
  if (preins(b, "str") && rd == 0) return 0;   // str r0, [r0] stores the address itself
  if (sz == 1) { if (off > 255) return 0; }
  else { if (off > 4092 || off % 4) return 0; }
  if (rd != 0 && !dead(0, nx(b), 0)) return 0;  // rd != 0: the folded-away address must die
                                                 // (rd == 0: mn itself overwrites the address
                                                 // in r0, so the fold kills nothing new)
  t = lpool + ltext[b];                        // from the line start: keep "\tmn\trd, "
  n = clen(b);                                 // full line length (before pset moves ltext)
  pset(b);
  m = 0;
  while (m < n - 5) { lpool[lppos] = t[m]; lppos = lppos + 1; m = m + 1; }
  ap("[r9, #"); apnum(off); ap("]\n"); endl();
  pdel(a);
  return 1;
}
// a line whose result nobody reads: mov into r0-r3 (cc's peep_dce, fp.c:242's
// core rule; the VFP arms stay dropped - kiln emits no FPU lines)
int peep_dce(int i) {
  opinfo(i);
  if (opkind != 0) return 0;
  if (oprd >= 0 && oprd <= 3 && mnis("mov") && kdead(oprd, nx(i))) { pdel(i); return 1; }
  return 0;
}
// ------------------------------------------------------------------ harvest (Task 5)
// cc's harvest laws, the peep arms that reap what promote sows: a promoted
// read is a copy around a use (`mov rA, rP ; X` reading rA - peep_hsrc makes
// X read rP), a promoted write a copy after a def (`X` writing only rA ;
// `mov rP, rA` - peep_tohi makes X write rP). Phase 21 dropped both as
// zero-hit rules (kiln had no channels before promote); Task 5 re-admits
// them on the firing census under the harvest sweep, docs/NOTES-phase23.md
// carries the counts. They ride the speed set (ids 15 and 16), so the first
// peep() - which converges before reattr/promote/trim - can never fire them,
// and -Os stays byte-frozen; the harvest sweep after trim_frames does.
// The channel test is stricter than cc's bare pool membership (regs.c:39):
// rP must be a channel of the WINDOW's own grown save list, so a fold can
// never reach the emitter's own r4 (the syscall brackets) or a register a
// window never took. push/pop pairing is untouched: neither arm rewrites a
// save-list line, and the folds only move values between r0-r3 and a channel
// the window already saves.
int *hp_mask;                  // per-window channel bitmap (harvest arms)
int trim_grown(int p);         // the trim anchor's grown-list parser (below)
int trim_push_mask;            // its out-param: the anchor's channel bitmap
int hp_channels() {            // (re)build it from the grown save lists
  int i; int w; int m;
  if (!hp_mask) hp_mask = (int *)domalloc((nwin + 2) * 4);
  i = 0;
  while (i < nwin + 2) { hp_mask[i] = 0; i = i + 1; }
  i = 0;
  while (i < nlines) {
    w = lwin[i];
    if (w > 0 && preins(i, "push\t{")) {
      m = trim_grown(i);                        // parses the grown list
      if (m > 0) hp_mask[w] = hp_mask[w] | trim_push_mask;
    }
    i = i + 1;
  }
  return 0;
}
int hp_regname(int r, char *out) {              // "r4".."r11", NUL-terminated
  out[0] = 'r';
  if (r < 10) { out[1] = '0' + r; out[2] = 0; return 2; }
  out[1] = '0' + r / 10; out[2] = '0' + r % 10; out[3] = 0; return 3;
}
// the instructions that take r4-r6, r10, r11 in any register operand (the
// wide encodings) - cc's hiok (licm.c:384), same list
int hiok() {
  return mnis("ldr") || mnis("ldrb") || mnis("ldrh") || mnis("ldrsb.w") || mnis("ldrsh.w") || mnis("str") || mnis("strb")
    || mnis("strh") || mnis("cmp") || mnis("mov") || mnis("movw") || mnis("addw") || mnis("subw") || mnis("add.w")
    || mnis("adds") || mnis("subs");
}
// line i with every mention of register rf (r0-r3) spelled to - cc's renreg
// (licm.c:390) over the tab-led kiln line: mnemonic copied untouched,
// nothing inside a #imm and nothing inside id-chars touched; skip=1 leaves
// the first operand's two chars alone (cc's shape: rA prints "rA")
int renreg(int i, int rf, char *to, int skip) {
  char *t; int prev;
  t = lpool + ltext[i]; pset(i); prev = 0;
  while (*t && *t != 9) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }   // the tab
  if (*t) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
  while (*t && *t != 9) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }   // the mnemonic
  if (*t) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
  if (skip) { lpool[lppos] = t[0]; lpool[lppos + 1] = t[1]; lppos = lppos + 2; prev = t[1]; t = t + 2; }
  while (*t) {
    if (*t == '#') { while (*t && *t != ',' && *t != ']') { lpool[lppos] = *t; lppos = lppos + 1; prev = *t; t = t + 1; } }
    else if (t[0] == 'r' && t[1] == '0' + rf && !idchar(t[2]) && !idchar(prev)) { ap(to); t = t + 2; prev = '0'; }
    else { lpool[lppos] = *t; lppos = lppos + 1; prev = *t; t = t + 1; }
  }
  endl();
  return 0;
}
// line i "mn\trX, ..." with rd for the first operand - cc's redest
// (opt.c:236) over the tab-led kiln line (the operand is exactly two chars:
// its r0-r3 spelling)
int hp_redest(int i, char *rd) {
  char *t;
  t = lpool + ltext[i]; pset(i);
  while (*t && *t != 9) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }   // the tab
  if (*t) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
  while (*t && *t != 9) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }   // the mnemonic
  if (*t) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
  ap(rd); ap(t + 2);
  endl();
  return 0;
}
// the register word at t (letters/digits to the next delimiter), or -1
int hp_wordreg(char *t) {
  int n;
  n = 0;
  while ((t[n] >= 'a' && t[n] <= 'z') || (t[n] >= 'A' && t[n] <= 'Z')
         || (t[n] >= '0' && t[n] <= '9') || t[n] == '_') n = n + 1;
  return regword(t, n);
}
// mov rA, rP ; X -> X reading rP in place of rA (rP a channel of the window,
// rA r0-r3 not read after X; X also writing rA keeps its first operand and
// dies through it, cc's oppw arm) - cc's peep_hsrc (licm.c:405)
int peep_hsrc(int a) {
  int j; int ra; int rp; char *t; char to[4];
  if (!hp_mask || !lwin[a] || !space(64)) return 0;
  t = lpool + ltext[a];                       // "\tmov\trA, rP"
  if (t[6] < '0' || t[6] > '3' || t[7] != ',' || t[8] != ' ') return 0;
  rp = hp_wordreg(lpool + ltext[a] + 9);
  if (rp < 0 || !(hp_mask[lwin[a]] & (1 << rp))) return 0;
  ra = t[6] - '0';
  hp_regname(rp, to);
  j = nx(a);
  if (j >= nlines || lkind[j] != L_INS || lwin[j] != lwin[a]) return 0;
  opinfo(j);
  if (opkind != 0 || !hiok() || !(opmask & (1 << ra))) return 0;
  if (oprd == ra) {
    if (!oppw) return 0;                      // rA also read: no fold
    renreg(j, ra, to, 1);
  }
  else {
    if (!kdead(ra, nx(j))) return 0;          // the copy must be the last use
    renreg(j, ra, to, 0);
  }
  pdel(a);
  return 1;
}
// X rA, ... ; mov rP, rA -> X rP, ... (rP a channel of the window, X writes
// rA only, rA not read afterwards) - cc's peep_tohi (licm.c:420)
int peep_tohi(int a) {
  int b; int ra; int rp; char *u; char to[4];
  if (!hp_mask || !lwin[a] || !space(64)) return 0;
  b = nx(a);
  if (b >= nlines || lkind[b] != L_INS || lwin[b] != lwin[a]) return 0;
  if (!preins(b, "mov\tr")) return 0;
  u = lpool + ltext[b] + 5;                   // "rP, rA" (tab, mov, tab)
  rp = hp_wordreg(u);
  if (rp < 0) return 0;
  while (*u && *u != ',') u = u + 1;
  if (*u != ',' || u[1] != ' ') return 0;
  ra = hp_wordreg(u + 2);
  if (ra < 0 || ra > 3) return 0;
  if (!(hp_mask[lwin[a]] & (1 << rp)) && !(pxd && rp <= 3 && rp != ra)) return 0;   // phase 30: a
                                              // copy into r0-r3 folds the same way
  opinfo(a);
  if (opkind != 0 || oprd != ra || !oppw || !hiok()) return 0;
  if (!kdead(ra, nx(b))) return 0;
  hp_regname(rp, to);
  hp_redest(a, to);
  pdel(b);
  return 1;
}

// ------------------------------------------------------------------ tidy (phase 30)
// The late rules: one more sweep after the dead traps, on the final text, so
// nothing upstream (reattr, promote, trim, rule 18) ever reads their output.
// They only delete lines or make them shorter, so both faces run them. All of
// them lean on xdead(), the walk that follows every path.
//   20  movw rX, #n ; movt rX, #0        the movt goes (movw clears the top)
//   21  movw rB, #n ; cmp/adds/subs with rB  the constant moves into the
//       instruction (n <= 255, rB not read afterwards)
//   22  mov rD, rS ; ... readers of rD   the readers read rS, the copy goes
//   23  ite C + cmp r0, #0 + ite ne      the second 0/1 normalisation goes
//   24  movs r0, #0 ; b L  where L: cmp r0, #0 ; beq M   the jump goes to M
//   25  a write nobody reads (mov, movw, movs, ldr, ldrb)
//   26  str rX, [r7, #N] ; ldr rX, [r7, #N]   the reload goes
//   27  adds rT, rA, rB ; LD/ST rX, [rT]  one indexed access [rA, rB]
//   28  push {r0} ; X ; pop {r1}          the word rides in r2 or r3 when X
//       leaves that register alone (X may hold bounds checks: peep_push stops
//       at the first branch)
//   29  sub sp, #N after mov r7, sp       the frame goes when promote left no
//       slot in use (stage B only drops a frame the emitter sized 0)
//   31  addw rX, r9, #N ; LD/ST rY, [rX]  one direct [r9, #N] access (phase 33)
//   35  the same for an address read up to four times (phase 34, -O only)
// (36, the relay, is rule 22 run once more by relay_pass after the size pass;
// 37, the counting loop, is range_pass, run between two tidy sweeps; 38, the
// shifted index, is fin_shift, run after the relay.)
int ptidy;                    // 1 in the late sweep: the arms below may fire
int t18_movimm(int i, char *mn, int *pr, int *pv);
int tidy_r9(int a);
int tidy_r9m(int a);
int range_pass();
int range_word_writeback(int i);
int range_word_pass();
int relay_get(int lab, int rs, int rd, int w);
int sptext(int i);
int *t18_epi;                 // stage E's table: w: window w's LAST epilogue-pop line (-1 none)
int movreg(int i, int *bd, int *ad);
int tidy_low(int r) { return (r >= 0 && r <= 6) || r == 10 || r == 11; }
// "\tmn\trA, rB\n" or "\tmn\trA, rB, rC\n", plain registers only: the count
int tidy_ops(int i, int *r) {
  char *t; int n; int k; int v;
  t = lpool + ltext[i];
  if (*t != '\t') return 0;
  t = t + 1;
  while (*t && *t != '\t') t = t + 1;
  if (*t != '\t') return 0;
  t = t + 1; k = 0;
  while (k < 3) {
    n = 0; while (idchar(t[n])) n = n + 1;
    v = regword(t, n); if (v < 0 || v > 12) return 0;
    r[k] = v; k = k + 1; t = t + n;
    if (*t == '\n' || *t == 0) return k;
    if (t[0] != ',' || t[1] != ' ') return 0;
    t = t + 2;
  }
  return 0;
}
int tidy_movt(int a) {
  int b; int r; int v; int r2; int v2;
  if (!t18_movimm(a, "movw", &r, &v)) return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a]) return 0;
  if (!t18_movimm(b, "movt", &r2, &v2) || r2 != r || v2 != 0) return 0;
  r2 = nx(b);                                 // the prologue's frame trio stays whole: it is
  if (r2 < nlines && isins(r2, "sub.w\tsp, sp, r1")) return 0;   // the shape stage B and the
                                              // shape pins read as "this frame was refused"
  pdel(b);
  return 1;
}
int tidy_imm(int a) {
  int b; int rb; int n; int r[3]; int c; int o; char nm[4];
  if (!space(64)) return 0;
  if (!t18_movimm(a, "movw", &rb, &n) || n < 0 || n > 255 || rb > 12) return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a] || lkind[b] != L_INS) return 0;
  opinfo(b);
  if (opkind != 0) return 0;
  c = tidy_ops(b, r);
  if (mnis("cmp") && c == 2 && r[1] == rb && r[0] != rb) {
    if (!xdead(rb, nx(b))) return 0;
    pset(b); ap("\tcmp\t"); hp_regname(r[0], nm); ap(nm); ap(", #"); apnum(n); ap("\n"); endl();
    pdel(a); return 1;
  }
  if (c != 3) return 0;
  o = -1;
  if (mnis("adds")) {
    if (r[2] == rb && r[1] != rb) o = r[1];
    else if (r[1] == rb && r[2] != rb) o = r[2];
  }
  else if (mnis("subs")) { if (r[2] == rb && r[1] != rb) o = r[1]; }
  if (o < 0) return 0;
  c = mnis("adds");                           // (xdead below runs opinfo over other lines)
  if (r[0] != rb && !xdead(rb, nx(b))) return 0;
  if (c) { pset(b); ap("\tadds\t"); } else { pset(b); ap("\tsubs\t"); }
  hp_regname(r[0], nm); ap(nm); ap(", "); hp_regname(o, nm); ap(nm); ap(", #"); apnum(n); ap("\n"); endl();
  pdel(a);
  return 1;
}
int tidy_copy(int a) {
  int rd; int rs; int j; int w; int cnt; int steps; int done; int stop; int k;
  int rl[8]; int sk[8]; char to[4]; int rb[4]; int rid[4]; int nrb;
  if (!movreg(a, &rd, &rs)) return 0;
  if (rd > 3 || !tidy_low(rs) || rd == rs) return 0;
  w = lwin[a]; if (!w) return 0;
  j = nx(a); cnt = 0; steps = 0; done = 0; stop = -1; nrb = 0;
  while (1) {
    if (j >= nlines || lwin[j] != w) return 0;
    if (isbr(j) && lcond[j] >= 0) {           // a conditional branch (a bounds check, mostly):
      k = labat(llab[j]);                     // walk on when the copy is not read over there
      if (k < 0 || lwin[k] != w) { stop = j; break; }
      if (!xdead(rd, k)) {                    // read over there (a trap prints the index):
        if (!relay_on || nrb == 4) { stop = j; break; }   // rule 36 sends it through a relay
        rb[nrb] = j; nrb = nrb + 1;
      }
      j = nx(j);
      continue;
    }
    if (lkind[j] == L_LAB && lab_unref(j)) { j = nx(j); continue; }   // nobody lands here
    if (lkind[j] != L_INS || bra_ins(j)) { stop = j; break; }
    opinfo(j);
    if (opkind != 0) { stop = j; break; }
    if (opmask & (1 << rd)) {
      if (!hiok() && !mnis("lsl")) return 0;
      if (oprd == rd && !oppw) return 0;
      if (cnt == 8) return 0;
      rl[cnt] = j; sk[cnt] = oprd >= 0; cnt = cnt + 1;
    }
    if (oprd == rd) { done = 1; break; }
    steps = steps + 1;
    if (oprd == rs || steps > 12) { stop = nx(j); break; }
    j = nx(j);
  }
  if (!done && !xdead(rd, stop)) return 0;
  if (!space(64 * (cnt + nrb + 1))) return 0;
  k = 0;
  while (k < nrb) {                           // all relays first: none, then no rewrite at all
    rid[k] = relay_get(llab[rb[k]], rs, rd, w);
    if (rid[k] < 0) return 0;
    k = k + 1;
  }
  k = 0;
  while (k < nrb) {
    j = rb[k];                                // "bCC.w kLr<n>": a named label, so no kL
    pset(j); ap("\tb");                        // number moves and the walks see "unknown"
    lpool[lppos] = ccchr(lcond[j], 0); lppos = lppos + 1; lpool[lppos] = ccchr(lcond[j], 1); lppos = lppos + 1;
    ap(".w\tkLr"); apnum(rid[k]); ap("\n"); endl();
    llab[j] = -1;
    k = k + 1;
  }
  hp_regname(rs, to);
  k = 0;
  while (k < cnt) { renreg(rl[k], rd, to, sk[k]); k = k + 1; }
  pdel(a);
  return 1;
}
int tidy_bool(int a) {
  int b; int c; int d; int e; int f; int g; int cc; char *t;
  if (!lwin[a]) return 0;
  t = lpool + ltext[a] + 1;
  if (clen(a) != 8 || t[0] != 'i' || t[1] != 't' || t[2] != 'e' || t[3] != '\t' || t[6] != '\n') return 0;
  cc = ccidx(t[4], t[5]); if (cc < 0) return 0;
  b = nx(a); c = nx(b); d = nx(c); e = nx(d); f = nx(e); g = nx(f);
  if (g >= nlines || lwin[g] != lwin[a]) return 0;
  if (lkind[b] != L_INS || lkind[c] != L_INS || clen(b) != 14 || clen(c) != 14) return 0;
  t = lpool + ltext[b] + 1;
  if (t[0] != 'm' || t[1] != 'o' || t[2] != 'v' || strcmp(t + 5, "\tr0, #1\n")
    || t[3] != ccchr(cc, 0) || t[4] != ccchr(cc, 1)) return 0;
  t = lpool + ltext[c] + 1;
  if (t[0] != 'm' || t[1] != 'o' || t[2] != 'v' || strcmp(t + 5, "\tr0, #0\n")
    || t[3] != ccchr(cc ^ 1, 0) || t[4] != ccchr(cc ^ 1, 1)) return 0;
  if (!isins(d, "cmp\tr0, #0") || !isins(e, "ite\tne") || !isins(f, "movne\tr0, #1")
    || !isins(g, "moveq\tr0, #0")) return 0;
  if (!fdead(nx(g), 0)) return 0;
  pdel(d); pdel(e); pdel(f); pdel(g);
  return 1;
}
int tidy_thread(int a) {
  int b; int t; int c; int d; int m; int v; int eq;
  if (!lwin[a] || !space(32)) return 0;
  if (isins(a, "movs\tr0, #0") || isins(a, "movw\tr0, #0")) v = 0;
  else if (isins(a, "movs\tr0, #1") || isins(a, "movw\tr0, #1")) v = 1;
  else return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a]) return 0;
  if (!(lkind[b] == L_BR || (lkind[b] == L_INS && bra_ins(b))) || lcond[b] >= 0) return 0;
  t = labat(llab[b]); if (t < 0 || lwin[t] != lwin[a]) return 0;
  c = t; while (c < nlines && lkind[c] == L_LAB) c = nx(c);
  if (c >= nlines || lwin[c] != lwin[a] || !isins(c, "cmp\tr0, #0")) return 0;
  d = nx(c);
  if (d >= nlines || lwin[d] != lwin[a]) return 0;
  if (!(lkind[d] == L_BR || (lkind[d] == L_INS && bra_ins(d)))) return 0;
  eq = ccidx('e', 'q');
  if (v == 0 && lcond[d] != eq) return 0;
  if (v == 1 && lcond[d] != (eq ^ 1)) return 0;
  m = labat(llab[d]); if (m < 0 || lwin[m] != lwin[a]) return 0;
  if (!fdead(m, 0)) return 0;                 // the new path arrives without the cmp's flags
  llab[b] = llab[d];
  pset(b); btext(-1, llab[b]);
  return 1;
}
int tidy_dw(int i) {
  char *t; int rd; int fl;
  opinfo(i);
  if (opkind != 0 || !oppw || !tidy_low(oprd)) return 0;
  if (!(mnis("mov") || mnis("movw") || mnis("movs") || mnis("ldr") || mnis("ldrb"))) return 0;
  t = lpool + ltext[i];
  if (range_word_writeback(i)) return 0;       // deleting the load also deletes its base update
  while (*t) { if (*t == ':') return 0; t = t + 1; }
  rd = oprd; fl = mnis("movs");               // (the walks below run opinfo themselves)
  if (fl && !fdead(nx(i), 0)) return 0;
  if (!xdead(rd, nx(i))) return 0;
  pdel(i);
  return 1;
}
int tidy_idx(int a) {
  int b; int r[3]; int rx; int n; int ld; char *t; char nm[4]; char mn[8];
  if (!lwin[a] || !space(64)) return 0;
  if (!preins(a, "adds\tr") || tidy_ops(a, r) != 3) return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a] || lkind[b] != L_INS) return 0;
  ld = 0;
  if (preins(b, "ldr\tr") || preins(b, "ldrb\tr")) ld = 1;
  else if (!preins(b, "str\tr") && !preins(b, "strb\tr")) return 0;
  t = lpool + ltext[b] + 1;
  n = 0; while (t[n] != '\t') { mn[n] = t[n]; n = n + 1; } mn[n] = 0;
  t = t + n + 1;
  n = 0; while (idchar(t[n])) n = n + 1;
  rx = regword(t, n); if (rx < 0 || rx > 12) return 0;
  t = t + n;
  if (t[0] != ',' || t[1] != ' ' || t[2] != '[') return 0;
  t = t + 3;
  n = 0; while (idchar(t[n])) n = n + 1;
  if (regword(t, n) != r[0] || t[n] != ']' || t[n + 1] != '\n') return 0;
  if (!ld && rx == r[0]) return 0;            // a store of the address itself
  if (!fdead(nx(b), 0)) return 0;             // the adds set the flags
  if (!(ld && rx == r[0]) && !xdead(r[0], nx(b))) return 0;
  pset(b); ap("\t"); ap(mn); ap("\t"); hp_regname(rx, nm); ap(nm); ap(", [");
  hp_regname(r[1], nm); ap(nm); ap(", "); hp_regname(r[2], nm); ap(nm); ap("]\n"); endl();
  pdel(a);
  return 1;
}
int tidy_push(int a) {
  int w; int j; int e; int n; int used; int t; int rt; int i; char nm[4];
  w = lwin[a];
  if (!w || !space(64) || !t18_epi) return 0;
  j = nx(a); n = 0; used = 0; e = -1;
  while (j < nlines && lwin[j] == w) {
    if (isins(j, "pop\t{r1}")) { e = j; break; }
    n = n + 1; if (n > 60) return 0;
    if (lkind[j] == L_LAB) { if (llab[j] < 0) return 0; }
    else if (isbr(j)) { if (labat(llab[j]) < 0) return 0; }
    else if (lkind[j] == L_INS) {
      if (sptext(j)) return 0;
      opinfo(j);
      if (opkind == 1 || opkind == 2 || opkind == 4 || mnis("push") || mnis("pop")) return 0;
      used = used | opmask;
      if (oprd >= 0) used = used | (1 << oprd);
    }
    else return 0;
    j = nx(j);
  }
  if (e < 0) return 0;
  j = nx(a);
  while (j < e) {                             // every edge out of X goes to a trap tail,
    if (lkind[j] != L_DEL && isbr(j)) {       // every edge into X starts inside X
      t = labat(llab[j]);
      if (!(t > a && t < e) && !(lwin[t] == w && t18_epi[w] >= 0 && t > t18_epi[w])) return 0;
    }
    else if (lkind[j] == L_LAB) {
      i = a;
      while (i >= 0 && lwin[i] == w) { if (isbr(i) && llab[i] == llab[j]) return 0; if (lkind[i] == L_UNK) return 0; i = i - 1; }
      i = e;
      while (i < nlines && lwin[i] == w) { if (isbr(i) && llab[i] == llab[j]) return 0; if (lkind[i] == L_UNK) return 0; i = i + 1; }
    }
    j = nx(j);
  }
  rt = -1;
  if (!(used & 4) && xdead(2, nx(a))) rt = 2;
  else if (!(used & 8) && xdead(3, nx(a))) rt = 3;
  if (rt < 0) return 0;
  hp_regname(rt, nm);
  pset(a); ap("\tmov\t"); ap(nm); ap(", r0\n"); endl();
  pset(e); ap("\tmov\tr1, "); ap(nm); ap("\n"); endl();
  return 1;
}
int fp17_word(char *t, char *w);
// the window keeps its locals area but no line reaches below r7 any more:
// every slot was promoted. r7 may still appear as the frame anchor itself
// (mov r7, sp / mov sp, r7 / the save lists) and as the base of a parameter
// access above it ([r7, #N] and addw rX, r7, #N, N never negative there).
// Any other mention of r7, and any line the classifier could not read,
// keeps the frame. main keeps it always (its entry glue, as in stage B).
int tidy_frame(int a) {
  int b; int w; int i; char *t; char *u;
  w = lwin[a];
  if (!w || wmain[w]) return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != w || pnum(b, "sub\tsp, #") < 0) return 0;
  i = a - 1;
  while (i >= 0 && lwin[i] == w) i = i - 1;
  i = i + 1;
  while (i < nlines && lwin[i] == w) {
    if (lkind[i] == L_UNK) return 0;
    if (lkind[i] == L_INS || lkind[i] == L_BAR) {
      t = lpool + ltext[i];
      if (fp17_word(t, "r7") && !isins(i, "mov\tr7, sp") && !isins(i, "mov\tsp, r7")
          && !ispre(t, "\tpush\t{") && !ispre(t, "\tpop\t{")) {
        u = t;
        while (*u && !(u[0] == 'r' && u[1] == '7')) u = u + 1;
        if (!(u > t + 1 && *(u - 1) == '[' && u[2] == ',' && u[3] == ' ' && u[4] == '#'
              && u[5] >= '0' && u[5] <= '9')
            && !(preins(i, "addw\tr") && u[2] == ',' && u[3] == ' ' && u[4] == '#'
                 && u[5] >= '0' && u[5] <= '9')) return 0;
        if (fp17_word(u + 2, "r7")) return 0;   // a second mention on the line
      }
    }
    i = i + 1;
  }
  pdel(b);
  return 1;
}
int tidy_stld(int a) {
  int b;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a] || !lwin[a] || lkind[b] != L_INS) return 0;
  if (!preins(a, "str\tr") || !preins(b, "ldr\tr")) return 0;
  if (strcmp(lpool + ltext[a] + 5, lpool + ltext[b] + 5)) return 0;
  if (!ispre(lpool + ltext[a] + 5, "r0, [r7, #") && !ispre(lpool + ltext[a] + 6, ", [r7, #")) return 0;
  pdel(b);
  return 1;
}
// ------------------------------------------------------------------ flag axes
// (phase 23 Task 1): the two optimized faces share this file. -Os arrives with
// optO set and optSpeed clear: the SIZE face. -O sets both: the SPEED face,
// -Os plus the speed set. Every rule wired today is CO-ALIGNED - each only
// deletes or shortens bytes and never trades them (the kbench ledger: -12..-15%
// bytes on every rule, none slower) - so all of them belong to both faces and
// the pinned tests/kiln/golden-opt goldens grade both. The speed set, the rules
// that may trade bytes for speed, started EMPTY at the split (in_speed_set
// answered 0 everywhere, so -O and -Os emitted byte-identically); a task lists
// its rule's id in in_speed_set and that rule then runs only under -O while
// the -Os face keeps answering the pinned bytes forever. The ids are peep()'s kfire numbers
// (1 br, 2 push/push2, 4 r1fr, 5 ite, 6 astore, 7 ld, 8 tor9, 9 dce,
// 10 trim SHRINK, 11 trim DROP, 13 reattr, 14 promote, and from Task 5 the
// harvest folds 15 hsrc / 16 tohi). Task 3 opened the set with the
// reattribution rule: it trades anchor/push/pop lines for direct accesses,
// rides the @prom channel only the speed face compiles with, and must stay
// out of the -Os face, whose pinned bytes predate it. Phase 24's pair
// dismantle is id 17 and is NOT one of peep()'s kfire numbers: it is a trim
// arm of its own, printing its own KOPTFIRE 17 line instead of riding the
// sweep's kfire id. Its arm does ask rule_face(17), so the id reaches here,
// and 0 is the answer that keeps it in the size set: it fires on both faces.
int in_speed_set(int id) {
  // Phase 33: the speed set is EMPTY again. Reattr and promote (13, 14) and
  // the harvest folds (15, 16) were speed-only from phase 23 on, but measured
  // they shrink the code (the 17 apps at -Os: 499849 -> 483824 B with them),
  // so the size face runs them too and emit.c writes the @prom channel on
  // both faces. What still separates -O from -Os is rule 19 (emit.c's b27
  // cursors) and the loop turn (30), both gated on optSpeed where they run.
  if (id < 0) return 1;
  return 0;                            // (id: the rule's kfire number)
}
// the gate seam: 1 when the rule with this id may fire on the face compiled.
// A co-aligned rule fires on both faces; a speed-set rule fires only when
// optSpeed. Always 1 today (in_speed_set answers 0), so the dispatch reads as
// ungated and the emission matches the frozen goldens byte for byte.
int rule_face(int id) {
  if (in_speed_set(id) && !optSpeed) return 0;
  return 1;
}
// the driver (cc's peep(), licm.c:510): sweeps until a sweep changes nothing,
// 16 rounds at most, over the whole file's windows at once (cc runs it per
// function; the lwin law is what makes that safe here). Dispatch order is
// cc's, kept-rule arms only: peep_astore fires from the froff line BEFORE
// peep_push can claim the same window (licm.c:535 over 532), and tor9 takes
// the addw r0, r9 arm kiln's pool addressing needs. Lines before the first
// function head (lwin 0: the file's directive preamble) anchor nothing. Every
// arm rides rule_face with its own id: the flag-axis gate above (no skip while
// the speed set is empty).
int peep() {
  int i; int round; int k; int hit;
  hp_channels();                 // the harvest arms' per-window channel table
  pchg = 1; round = 0;
  while (pchg && round < 16) {
    pchg = 0;
    i = 0;
    while (i < nlines) {
      k = lkind[i]; hit = 0; kfire = 0;
      if (k == L_BR || (pxd && k == L_INS && bra_ins(i))) { kfire = 1; hit = rule_face(1) && peep_br(i); }
      else if (k == L_INS && lwin[i]) {
        hit = 0;
        if (preins(i, "mov\tr")) { kfire = 15; hit = rule_face(15) && peep_hsrc(i); }
        if (!hit) { kfire = 16; hit = rule_face(16) && peep_tohi(i); }
        if (!hit && preins(i, "mov\tr")) { kfire = 9; hit = rule_face(9) && peep_dce(i); }
        if (ptidy) {
          if (!hit && preins(i, "movw\tr")) { kfire = 20; hit = tidy_movt(i); if (!hit) { kfire = 21; hit = tidy_imm(i); } }
          if (!hit && preins(i, "mov\tr")) { kfire = 22; hit = tidy_copy(i); }
          if (!hit && preins(i, "ite\t")) { kfire = 23; hit = tidy_bool(i); }
          if (!hit && preins(i, "mov")) { kfire = 24; hit = tidy_thread(i); }
          if (!hit) { kfire = 25; hit = tidy_dw(i); }
          if (!hit && preins(i, "str\tr")) { kfire = 26; hit = tidy_stld(i); }
          if (!hit && preins(i, "adds\tr")) { kfire = 27; hit = tidy_idx(i); }
          if (!hit && isins(i, "push\t{r0}")) { kfire = 28; hit = tidy_push(i); }
          if (!hit && isins(i, "mov\tr7, sp")) { kfire = 29; hit = tidy_frame(i); }
          if (!hit && preins(i, "addw\tr")) { kfire = 31; hit = tidy_r9(i); if (!hit && optSpeed) { kfire = 35; hit = tidy_r9m(i); } }
        }
        if (!hit && isins(i, "push\t{r0}")) { kfire = 2; hit = rule_face(2) && peep_push(i); }
        if (!hit && preins(i, "ite\t")) { kfire = 5; hit = rule_face(5) && peep_ite(i); }
        if (!hit && froff(i) != 1) { kfire = 6; hit = rule_face(6) && peep_astore(i); if (!hit) { kfire = 7; hit = rule_face(7) && peep_ld(i); } }
        if (!hit && (preins(i, "subw\tr1, r7, #") || preins(i, "addw\tr1, r7, #"))) { kfire = 4; hit = rule_face(4) && peep_r1fr(i); }
        if (!hit && preins(i, "addw\tr0, r9, #")) { kfire = 8; hit = rule_face(8) && tor9(i); }
      }
#ifdef KOPT_TRACE                // PC debug build (-DKOPT_TRACE): every firing as
      if (hit) fprintf(stderr, "KOPTFIRE %d %d\n", kfire, i);   // id and line
#endif                           // (hit is the arm's return: rules return 1 on pchg)
      i = i + 1;
    }
    round = round + 1;
    if (lppos + 2400 > lpcap) round = 16;   // the pool guard: no rewrite after this round
  }
  return 0;
}

// ------------------------------------------------------------------ stage B
// The trimframe mirror (cc's regs.c:932 trimframe, which cc calls after its
// peep rounds - stmt.c:390 - so frames the peep folds made dead trim dead:
// the same placement here, trim_frames() on the converged lines). kiln's
// prologue is the fixed emit_fn shape (emit.c:2580-2583): push {r7, lr} /
// mov r7, sp / imm2(1, frame) / sub.w sp, sp, r1 - imm2 ALWAYS spells both
// halves (emit.c:102: "both halves, always"), so the anchor is five exact
// lines and the frame size reads back from the movw/movt pair (cc compares
// the pair against its own sz; kiln -O only has the text and parses it).
// Two answers, cc's two:
//
//   SHRINK (trace id 10): frame > 0 and the reservation encodable as
//   `sub sp, #sz`: sz <= 508 and sz % 4 == 0 - exactly as.c's predicate for
//   the SUB SP,SP,#imm6 form (as.c:586, 0xB080 | v >> 2; cc reaches it with
//   its own % 8 sizes through the same gate, regs.c:937). The trio becomes
//   the 13-byte "\tsub\tsp, #sz\n". cc shrinks without any liveness check
//   and neither does kiln: the reservation is the same size, so every
//   r7-relative slot, every [r7, #off] fold and the epilogue land exactly
//   where they were.
//
//   DROP (trace id 11): frame == 0. kiln reserves 0 for a fn with no locals
//   and no hidden word (parse.c:1153), so the trio computes r1 = 0 and
//   subtracts zero: three dead lines - the corpus's most common frame (the
//   zero-local helper, params included). cc's sz == 0 arm deletes the trio
//   unconditionally (regs.c:941) and r7 reads survive it, because they read
//   r7 (set by the kept mov r7, sp), not the reservation: a parameter's
//   addw rX, r7, #8+ still addresses the caller's words.
//
//   kiln kept the frame-pointer dance (push {r7, lr} / mov r7, sp at the
//   head, mov sp, r7 / pop {r7, pc} at the tail) that cc's sz == 0 arm also
//   dismantles (its frameless() + regs.c:944-949: mov sp, r7 goes, mov
//   r7, sp goes when nothing reads r7, and regs.c:950-968 rewrites forward
//   branches to the exit into inline pops). Justification: with sz == 0 the
//   frame base moved nothing, so mov sp, r7 still drains mid-body pushes to
//   the same sp it did with the trio - keeping it is byte-stable for the
//   Stage A laws (the epilogue pop is the return barrier dead() answers at,
//   lcond 2) and for the peep corpus's shapes, and mirroring the full cc
//   dismantle is a second, branch-rewriting rule with no correctness win
//   for four bytes a function. docs/NOTES-phase21.md carries the census.
//   Phase 24 reopens that ruling for the dead half of it: rule 17 (fp17
//   below the guards) deletes the pair right here, only for a window where
//   nothing between head and tail reads or writes r7 and the body never
//   moves sp - the branch-rewriting frameless() half stays parked exactly
//   as it was, lists untouched. The census (NOTES-phase24) is what sized
//   the dead pair set: 33 in the -Os app corpus, almost all reading their
//   parameters through r7 and therefore kept by this same law.
//
// Guards, all conservative (a decline costs bytes, never meaning):
//   - the hidden-slot park (the RETStruct/RETBuf prologue words, emit.c:
//     2584-2589) disables the trim for its function (the task law: the park
//     addresses the one hidden word below sp through r7, above and below).
//     It is four adjacent lines right after the trio, and the Stage A folds
//     rewrite them in place (never reorder), so the park reads as the raw
//     four, the head-folded three, or the fully folded pair - see park_at.
//     A body CAN mimic the folded pair (param 0 copied into local 0 folds
//     to the same two lines): a false park decline loses that function's
//     trim only, the safe side. Trace id 12 prints every park decline, so
//     the attribution census sees declines, not just firings.
//   - main never DROPs: its entry glue (emit_arg_save) reads the entry sp
//     ([sp] and [sp, #4]) - the brief's ruling is to treat main
//     conservatively. (With the glue present the window's first instruction
//     is not push {r7, lr} and the anchor refuses by itself, glue-included
//     mains never trim at all; this guard is the belt for a glue-less main,
//     whose SHRINK stays allowed - same-size, nothing at entry reads
//     through the frame.)
//   - a frame over 508 (or not word-granular: kiln's are always % 8) keeps
//     the movw/movt/sub.w trio: sub sp, #sz cannot spell it.
// Task 5 recognition (no new trim BEHAVIOR): promote runs before the trim
// (cc's order), so the anchor meets two promoted shapes it must recognize
// instead of declining at the exact push line:
//   - the GROWN save list: "\tpush\t{r4, ..., r7, lr}" - the anchor is the
//     plain push or a list whose extra members are exactly promote's pool
//     channels (printed in pm_reglist order, lr last, no doubles); the rest
//     of the anchor and both answers are unchanged. SHRINK keeps the
//     reservation's exact size, so the grown words, the entry loads and
//     every [r7, #off] access land exactly where they were; DROP deletes
//     only the trio, and the entry loads read r7 through the kept mov.
//   - the entry loads (cc's hold area): spliced right after the trio, up to
//     one per channel - "\tldr\trP, [r7, #N]" with P one of THIS anchor's
//     channels and N at or above the first shifted parameter cell (8+sh).
//     The first body line, and the park guard, are read past them.
//   - the hidden-slot park of a promoted window reads its shifted head:
//     addw/ldr off [r7, #8+sh] (pm_apply shifts every above-r7 literal; the
//     local below r7 keeps its offset). park_at takes the head offset.
// (trim_push_mask, the anchor's channel bitmap, is defined above, with the
// harvest arms that read grown lists too.)
int trim_ispro(int r) { return r == 4 || r == 5 || r == 6 || r == 10 || r == 11; }
// parse the window's first push: 0 for the exact plain "push {r7, lr}"
// (mask 0), the channel count for a grown save list (mask into
// trim_push_mask), -1 for anything else - a body-mimic or a foreign
// prologue declines exactly as the ungrown anchor always declined.
int trim_grown(int p) {
  char *t; char *u; int n; int r; int mask; int nch; int seven; int after;
  if (isins(p, "push\t{r7, lr}")) { trim_push_mask = 0; return 0; }
  if (!preins(p, "push\t{")) { trim_push_mask = 0; return -1; }
  t = lpool + ltext[p] + 7;        // past "\tpush\t{"
  mask = 0; nch = 0; seven = 0; after = 0;
  while (1) {
    u = t; n = 0;
    while (u[n] && u[n] != ',' && u[n] != '}') n = n + 1;
    if (u[n] != ',' && u[n] != '}') { trim_push_mask = 0; return -1; }
    r = regword(u, n);
    if (r < 0 || (after && r != 14)) { trim_push_mask = 0; return -1; }
    if (r == 14) after = 1;        // lr prints last (pm_reglist); sp/pc/r8/r9
    else if (mask & (1 << r)) { trim_push_mask = 0; return -1; }   // doubles
    else if (trim_ispro(r)) { mask = mask | (1 << r); nch = nch + 1; }
    else if (r != 7) { trim_push_mask = 0; return -1; }            // and r0-r3
    else if (seven) { trim_push_mask = 0; return -1; }
    else seven = 1;
    if (u[n] == ',') { t = u + n + 2; }   // the comma and the space
    else {                                 // the closing brace: "}\n" ends it
      if (u[n + 1] != '\n' && u[n + 1] != 0) { trim_push_mask = 0; return -1; }
      break;
    }
  }
  if (!seven) { trim_push_mask = 0; return -1; }
  trim_push_mask = mask;
  return nch;
}
// line i is one of THIS window's entry loads: prnum pins the exact ldr spell-
// ing of a channel in the anchor's mask, digits to the bracket; the offset
// sits at or above the first shifted parameter cell (8 + sh).
int prnum(int i, char *s);       // defined below, with the park guard
int trim_entload(int i, int minoff) {
  int v;
  v = -1;
  if (trim_push_mask & 16) v = prnum(i, "ldr\tr4, [r7, #");
  if (v < 0 && (trim_push_mask & 32)) v = prnum(i, "ldr\tr5, [r7, #");
  if (v < 0 && (trim_push_mask & 64)) v = prnum(i, "ldr\tr6, [r7, #");
  if (v < 0 && (trim_push_mask & 1024)) v = prnum(i, "ldr\tr10, [r7, #");
  if (v < 0 && (trim_push_mask & 2048)) v = prnum(i, "ldr\tr11, [r7, #");
  if (v < 0) return 0;
  return v >= minoff;
}
// pnum for bracketed operands: line i is "\t" s <decimal> "]" "\n" - the
// number, else -1 (pnum needs the digits at the line end; [r7, #off] ends
// with the closing bracket)
int prnum(int i, char *s) {
  char *t; int v;
  if (!preins(i, s)) return -1;
  t = lpool + ltext[i] + 1;
  while (*s) { if (*t != *s) return -1; t = t + 1; s = s + 1; }
  if (*t < '0' || *t > '9') return -1;
  v = 0;
  while (*t >= '0' && *t <= '9') { if (v > 100000) return -1; v = v * 10 + *t - '0'; t = t + 1; }
  if (*t != ']' || (t[1] != '\n' && t[1] != 0)) return -1;
  return v;
}
int park_at(int e, int w, int head) {  // the window's first body line opens a park?
  int j;
  if (pnum(e, "addw\tr0, r7, #") == head) {   // the raw park: four lines
    j = nx(e);
    if (j >= nlines || lwin[j] != w || !isins(j, "ldr\tr0, [r0]")) return 0;
    j = nx(j);
    if (j >= nlines || lwin[j] != w || !preins(j, "subw\tr1, r7, #")) return 0;
    j = nx(j);
    return j < nlines && lwin[j] == w && isins(j, "str\tr0, [r1]");
  }
  if (prnum(e, "ldr\tr0, [r7, #") == head) {  // peep_ld folded the head
    j = nx(e);
    if (j >= nlines || lwin[j] != w) return 0;
    if (preins(j, "str\tr0, [r7, #-")) return 1;   // fully folded park pair
    if (!preins(j, "subw\tr1, r7, #")) return 0;   // head-folded: the tail
    j = nx(j);
    return j < nlines && lwin[j] == w && isins(j, "str\tr0, [r1]");
  }
  return 0;
}
// rule 17 (phase 24, shipped under the owner's waiver below the pre-set gate):
// the sz==0 frame-pointer pair dismantle. Fired from the DROP arm the moment
// the trio is gone: with no reservation the frame base moved nothing, so the
// head `mov r7, sp` is dead unless a line reads r7, and the tail `mov sp, r7`
// is dead unless some path reaches the epilogue pop with sp moved. The scan
// runs the whole window from the head out, fail-closed (a line the rule
// cannot read refuses the window, and a decline costs 4 bytes, never meaning):
//   - exactly one `mov sp, r7` in the window, and its next live line is the
//     return barrier `pop {r7, pc}`: a second drain (a trap tail that pops
//     its own way out reads r7 after the head is gone) or a drain not sitting
//     on the return refuses. The head `mov r7, sp` is excused (it is the
//     deletion target); every OTHER line mentioning r7 refuses - cc's r7ref
//     law (regs.c:43) excuses only the save-list and pair shapes, and the
//     corpus's dominant r7 read is a parameter's `ldr rX, [r7, #8+]`, which
//     is exactly what the kept head exists for (the stage B comment above).
//     The epilogue pop is L_BAR and only WRITES r7 (restoring the caller's),
//     paired with the untouched push: lists stay exactly as they are, the
//     priced two-line scope.
//   - the sp belt: before the drain, no line mentions sp and none pushes or
//     pops - with no sp write in the body the drain had nothing to drain and
//     the pop returns on the entry sp. After the drain a trap tail may do
//     anything with sp: it raises and never returns to the pop, unless a
//     branch after the drain aims back at or across it - that would re-enter
//     the drained region with sp moved, so any branch (or peep-demoted one,
//     which keeps its target in llab) whose live kL target is at or before
//     the drain refuses, and a dead target (labat -1) refuses too.
//   - no L_UNK/L_DIR/L_DAT line between head and window end (an unreadable
//     form could write r7 or sp); the only excused directive is a `.global`
//     line, any name (a bare extern ref included: directives are never
//     executed and write no register), which the builder leaves in this
//     window's tail because windows switch at the label.
//   - calls REFUSE. Every L_BAR the scan meets - bl, blx rX, the blx r8
//     tool-shape, bx, any pop that is not the matched epilogue one - lands
//     in the default refuse arm, so a window with a call keeps its pair
//     (parkrmw's probe2 is that pin: the fired probe's shape plus a `bl`).
//     Letting a call ride through on the ABI's word (a callee restores r7
//     and sp behind its own pair and returns with the caller's sp where the
//     ABI put it) is NOT implemented: it is a priced future extension that
//     moves golden bytes and needs its own attribution run and owner call.
// main and the hidden-slot park never reach here (their DROP is disabled);
// a grown save list only ever closes with its exact plain pop under the
// drain law, and its entry loads mention r7, so promoted windows refuse by
// the scan itself.
int fp17_idc(int c) {           // identifier char bordering an r7/sp word
  return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9');
}
int fp17_word(char *t, char *w) {   // the 2-char word w appears in t as a word
  char *u;
  u = t;
  while (*u) {
    if (u[0] == w[0] && u[1] == w[1] && !fp17_idc(u[2])
        && (u == t || !fp17_idc(*(u - 1)))) return 1;
    u = u + 1;
  }
  return 0;
}
int fp17(int a, int w) {        // a: the window's `mov r7, sp`. 1: the pair went.
  char *t; int i; int n; int tail; int pop; int l;
  tail = -1; pop = -1;
  i = nx(a);
  while (i < nlines && lwin[i] == w) {
    if (i == pop) { i = nx(i); continue; }        // the matched epilogue pop
    if (lkind[i] == L_INS) {
      if (tail < 0 && isins(i, "mov\tsp, r7")) {
        n = nx(i);
        if (n < nlines && lwin[n] == w && lkind[n] == L_BAR) {
          t = lpool + ltext[n];
          if (ispre(t, "\tpop\t{r7, pc}")) { tail = i; pop = n; i = nx(i); continue; }
        }
        return 0;               // a drain not sitting on the return pop
      }
      if (fp17_word(lpool + ltext[i], "r7")) return 0;
      if (tail < 0 && (preins(i, "push\t{") || preins(i, "pop\t{")
          || fp17_word(lpool + ltext[i], "sp"))) return 0;
      if (tail >= 0 && llab[i] >= 0) {   // a peep-demoted branch past the drain
        l = labat(llab[i]);
        if (l < 0 || l <= tail) return 0;
      }
    }
    else if (lkind[i] == L_BR) {
      if (tail >= 0) {
        l = labat(llab[i]);
        if (l < 0 || l <= tail) return 0;
      }
    }
    else if (lkind[i] == L_DIR) {
      // the builder switches windows at the NAME: label, so the NEXT
      // window's `.global NAME` directive stands in this one's tail: a
      // directive, executed by nobody. Any other directive refuses.
      if (!ispre(lpool + ltext[i], "\t.global")) return 0;
    }
    else if (lkind[i] != L_LAB) return 0;    // L_UNK/L_DAT: unreadable
    i = nx(i);
  }
  if (tail < 0) return 0;       // no epilogue pair: nothing this rule knows
  pdel(a); pdel(tail);
#ifdef KOPT_TRACE               // one firing deletes the two lines; own trace
  fprintf(stderr, "KOPTFIRE 17 %d\n", a);      // line, like the id 12 decline
#endif
  return 1;
}
int trim_fn(int p) {                // p: the window's first instruction line
  int a; int b; int c; int d; int e; int sz; int v; int w; int nch; int sh;
  w = lwin[p];
  nch = trim_grown(p);              // plain 0, grown: the channel count
  if (nch < 0) return 0;
  sh = 4 * nch;
  a = nx(p);
  if (a >= nlines || lwin[a] != w || !isins(a, "mov\tr7, sp")) return 0;
  b = nx(a);
  v = -1;
  if (b < nlines && lwin[b] == w) v = pnum(b, "movw\tr1, #");
  if (v < 0) return 0;
  sz = v;
  c = nx(b);
  v = -1;
  if (c < nlines && lwin[c] == w) v = pnum(c, "movt\tr1, #");
  if (v < 0) return 0;
  sz = sz + 65536 * v;
  d = nx(c);
  if (d >= nlines || lwin[d] != w || !isins(d, "sub.w\tsp, sp, r1")) return 0;
  e = nx(d);
  while (nch > 0 && e < nlines && lwin[e] == w && trim_entload(e, 8 + sh)) {
    e = nx(e);                     // past the promoted parameters' entry loads
    nch = nch - 1;
  }
  if (e < nlines && lwin[e] == w && park_at(e, w, 8 + sh)) {
#ifdef KOPT_TRACE
    fprintf(stderr, "KOPTFIRE 12 %d\n", e);        // the park decline
#endif
    return 0;
  }
  if (sz > 508 || sz % 4) return 0;                // sub sp, #sz cannot spell it
  if (sz > 0) {                                    // SHRINK
    if (!space(48)) return 0;
    pset(b); ap("\tsub\tsp, #"); apnum(sz); ap("\n"); endl();
    pdel(c); pdel(d);
    kfire = 10;
    return 1;
  }
  if (wmain[w]) return 0;                          // main: DROP disabled
  pdel(b); pdel(c); pdel(d);                       // DROP
  kfire = 11;
  if (rule_face(17)) fp17(a, w);   // phase 24: the id 17 pair dismantle rides
                                   // this firing's window: the trio is gone,
                                   // the frame is proven 0; own KOPT_TRACE line
  return 1;
}
// the sweep: the trim is considered at each window's first instruction only -
// kiln emits the prologue right after the head label, so a window opening
// with anything else (main's entry glue) is not kiln's prologue shape. The
// trim rule answers SHRINK (id 10) or DROP (id 11) from inside trim_fn, so the
// sweep asks rule_face for both ids (co-aligned today; a future speed-only
// trim answer moves its gate to its own arm in trim_fn).
int trim_frames() {
  int i; int w; int seen; int hit;
  w = 0; seen = 0; i = 0;
  while (i < nlines) {
    if (lwin[i] != w) { w = lwin[i]; seen = 0; }
    if (!seen && w && lkind[i] == L_INS) {
      seen = 1;
      kfire = 0; hit = rule_face(10) && rule_face(11) && trim_fn(i);
#ifdef KOPT_TRACE               // same trace face as peep()'s firings
      if (hit) fprintf(stderr, "KOPTFIRE %d %d\n", kfire, i);
#endif
    }
    i = i + 1;
  }
  return 0;
}

// --------------------------------------------------- stage E: dead traps (18)
// kiln phase 25 (spec 2026-12-17-kiln-phase25-dead-trap-removal-design.md):
// a bounds/fit/OOM check whose two compare operands both reduce to literals
// along the window's straight-line path, and whose condition is never taken
// for those literals, is a dead check: the cmp and the conditional b<cc>.w
// into the raise tail never execute, and a literal loader feeding a compared
// register dies with them when nothing else in the window reads that register.
// This sweep deletes those, and then the orphaned raise-tail blocks: a tail
// block (its trap label to the next label/directive/data line) goes only when
// guard 1 holds - every branch in the FILE naming the label is a dead site
// deleted here (file scope is the sound one: kL numbers are global, emit.c's
// labn never restarts, so a label is never reused) - and guard 2 holds - the
// nearest surviving line above the whole run of consecutive all-dead blocks
// is the epilogue drain pop, a bx or an unconditional b. A tail body has no
// textual terminator and a live earlier tail falls through into the next one
// (kL19's body runs into kL10's in hexdumpk.s, and the exit syscall that
// makes that harmless today is a kernel fact, not text), so the whole run is
// judged by that run's surviving head, never tail by tail. A run is deleted
// by the firing that removes its LAST brancher (guard 1 holds at that
// moment); its blocks are marked on that KOPTFIRE line and counted once.
//
// The probe tools/fingerprint_traps25.py is the pricing oracle and this file
// is its line-for-line mirror: the polarity table taken() over the condition
// index and the two literal values (beq..bls unsigned, bge..ble signed, bhs
// is >= - the emit_bounds blo fold spells it - NOT the bhi >); the literal
// walk (an operand is a literal when its single back-def in the window - a
// walk every LAB/BAR/BR/UNK/DIR/DAT line stops, an L_DEL mark invisible like
// it is not in the final text - is a mov/movs/movw #imm or a movw+movt pair);
// the loader law (freed only when the firing's own compare is the register's
// single reader across the whole window: opinfo's masks for plain
// instructions, a word scan for everything else, fail-closed - blx r8's
// syscall leg reads r0-r2 and a movt merge reads its register, so a read
// anywhere, before or after, keeps the loader); and the two tail guards.
//
// Refusals fail closed (fp17's direction: a refusal costs bytes, never
// meaning): wmain's window (the entry glue reads the frame), a digit string
// too wide for this file's int-only polarity walk to judge soundly (a
// symbolic #:upper12: relocation loader never passes the #digits grammar in
// the first place), and any shape the walk cannot read.
//
// Face: the SIZE set - fires on -Os and on -O, never plain. The PLAIN TRAP
// (spec Constraints, binding): the stage masks alone do not distinguish the
// faces, so the seam in opt_pass double-checks the REAL flag state (optO,
// main.c's -O/-Os flag) AND rule_face(18); 18 joins no in_speed_set arm. The
// sweep is one late pass of opt_pass after trim and harvest, so whatever
// stage path a face took, rule_face(18) is reached exactly once, and plain
// cannot fire twice-guarded.
                               // (t18_epi itself is declared in the tidy section: w: window
                               // w's LAST epilogue-pop line, -1 none)
int *t18_dead;                 // i: line i is a dead site's branch line
int *t18_ck;                   // i: dead site i's compare line
int *t18_ld;                   // per compare line: up to 4 freed loader lines
int *t18_own;                  // tail label line: owning firing's branch line
int *t18_run;                  // tail-run member line: run id + 1 (0: none)
int *t18_rhead;                // run: its head label line
int *t18_rok; int *t18_rowner; // run: guard 2 holds; owner branch line
int *t18_blab; int *t18_bend; int *t18_brun;   // block: label, body end, run
int t18_nb;                    // tail blocks counted (all candidates)

int t18_textis(int i, char *s) {   // line i's text is EXACTLY s then line end
  char *t; int n;
  if (i < 0 || i >= nlines) return 0;
  t = lpool + ltext[i];
  n = 0;
  while (s[n]) { if (t[n] != s[n]) return 0; n = n + 1; }
  return t[n] == '\n' || t[n] == 0;
}
int t18_epop(int i) {              // the epilogue drain pop (lcond 2 spells it)
  char *t; int n;
  if (i < 0 || i >= nlines) return 0;
  if (lkind[i] == L_BAR && lcond[i] == 2 && t18_textis(i, "\tpop\t{r7, pc}")) return 1;
  // phase 30: a promoted window's epilogue lists its channels too, and
  // pm_apply's rewrite files the line under L_INS: "\tpop\t{..., pc}". Without
  // this arm every promoted window had no epilogue on record, so no trap tail
  // was known in it and rule 18 never fired there.
  if (lkind[i] != L_INS || !preins(i, "pop\t{r")) return 0;
  t = lpool + ltext[i];
  n = 0; while (t[n]) n = n + 1;
  return n > 6 && !strcmp(t + n - 6, ", pc}\n");
}
// a SURVIVING branch line: L_BR as decoded, or a peep-demoted L_INS still
// spelling "b<cc>.w kL<n>" (the probe reads final text, where that line IS a
// branch). cond -1 is an unconditional b; target -1 is a non-kL target.
int t18_br(int i, int *pc, int *pt) {
  char *t; char m[16]; int e; int c;
  *pc = -2; *pt = -1;
  if (i < 0 || i >= nlines) return 0;
  if (lkind[i] == L_BR) { *pc = lcond[i]; *pt = llab[i]; return 1; }
  if (lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (*t != '\t') return 0;
  t = t + 1;
  e = 0;
  while (*t && *t != '\t' && *t != ' ' && *t != '\n') {
    if (e < 15) m[e] = *t;
    e = e + 1; t = t + 1;
  }
  if (e > 15) e = 15;
  m[e] = 0;
  c = brcond(m);
  if (c < -1) return 0;
  while (*t == '\t' || *t == ' ') t = t + 1;
  e = 0;
  while (t[e] && t[e] != '\n') e = e + 1;
  *pc = c; *pt = kldig(t, e);
  return 1;
}
int t18_ps(int i) {                // the previous SURVIVING line (-1 none)
  i = i - 1;
  while (i >= 0 && lkind[i] == L_DEL) i = i - 1;
  return i;
}
// the word w appears in t as a whole word (idchar borders, _toks' law)
int t18_word(char *t, char *w) {
  int i; int n;
  n = 0; while (w[n]) n = n + 1;
  i = 0;
  while (t[i]) {
    if (ispre(t + i, w) && (i == 0 || !idchar(t[i - 1])) && !idchar(t[i + n]))
      return 1;
    i = i + 1;
  }
  return 0;
}
int t18_hasreg(char *t, int reg) {   // an "rN" token in the line text
  char w[6];
  w[0] = 'r';
  if (reg < 10) { w[1] = '0' + reg; w[2] = 0; }
  else { w[1] = '1'; w[2] = '0' + reg - 10; w[3] = 0; }
  if (reg > 99) return 0;
  return t18_word(t, w);
}
// probe _reads: does the surviving line j READ rX (opinfo's masks for plain
// instructions, a word scan for calls, branches, barriers and the unknown)?
int t18_reads(int j, int reg) {
  int k;
  k = lkind[j];
  if (k == L_LAB || k == L_DIR || k == L_DAT || k == L_DEL) return 0;
  if (k == L_INS) {
    opinfo(j);
    if (reg <= 15 && (opmask & (1 << reg))) return 1;
    if (opkind != 0) return t18_hasreg(lpool + ltext[j], reg);
    return 0;
  }
  return t18_hasreg(lpool + ltext[j], reg);
}
// probe _c2_writes: does the L_INS line j write rX (opinfo's dest, pop's list)
int t18_writes(int j, int reg) {
  opinfo(j);
  if (oprd == reg) return 1;
  if (mnis("pop")) return t18_hasreg(lpool + ltext[j], reg);
  return 0;
}
// probe _c2_back_def: the latest write of rX before line i, walking straight
// back in the window; any other kind stops the walk (L_DEL marks are invisible)
int t18_def(int i, int reg) {
  int w; int j;
  w = lwin[i]; j = i - 1;
  while (j >= 0 && lwin[j] == w) {
    if (lkind[j] != L_DEL) {
      if (lkind[j] != L_INS) return -1;
      if (t18_writes(j, reg)) return j;
    }
    j = j - 1;
  }
  return -1;
}
// the exact grammar "\t" mn "\trN, #V\n" (the probe's mov regexes): register,
// value. Digit strings over 8 refuse: past that the int-only polarity walk
// could not judge the compare soundly (fail closed, never guess).
int t18_movimm(int i, char *mn, int *pr, int *pv) {
  char *t; int n; int r; int v; int neg; int d;
  if (i < 0 || i >= nlines || lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (*t != '\t') return 0;
  t = t + 1;
  n = 0;
  while (mn[n]) { if (t[n] != mn[n]) return 0; n = n + 1; }
  if (t[n] != '\t') return 0;
  t = t + n + 1;
  if (*t != 'r') return 0;
  t = t + 1;
  if (*t < '0' || *t > '9') return 0;
  r = *t - '0'; t = t + 1;
  if (*t >= '0' && *t <= '9') { r = r * 10 + *t - '0'; t = t + 1; }
  if (*t != ',' || t[1] != ' ') return 0;
  t = t + 2;
  if (*t != '#') return 0;
  t = t + 1;
  neg = 0;
  if (*t == '-') { neg = 1; t = t + 1; }
  if (*t < '0' || *t > '9') return 0;
  v = 0; d = 0;
  while (*t >= '0' && *t <= '9') {
    v = v * 10 + *t - '0'; t = t + 1; d = d + 1;
    if (d > 8) return 0;
  }
  if (*t != '\n' && *t != 0) return 0;
  if (neg) v = -v;
  *pr = r; *pv = v;
  return 1;
}
// probe _c2_imm_val: the literal value line j defines (mov/movs/movw imm, or
// a movw+movt pair read at its movt; a lone or unmatched movt answers none)
int t18_lit(int j, int *pv) {
  int r1; int v1; int r2; int v2; int p;
  if (j < 0 || j >= nlines || lkind[j] != L_INS) return 0;
  if (t18_movimm(j, "movt", &r1, &v1)) {
    p = t18_ps(j);
    if (p < 0 || lwin[p] != lwin[j]) return 0;
    if (!t18_movimm(p, "movw", &r2, &v2)) return 0;
    if (r2 != r1) return 0;
    if (v1 > 8191 || v1 < -8192) return 0;   // pair product the walk can judge
    *pv = v2 + 65536 * v1;
    return 1;
  }
  if (t18_movimm(j, "mov", &r1, &v1)) { *pv = v1; return 1; }
  if (t18_movimm(j, "movs", &r1, &v1)) { *pv = v1; return 1; }
  if (t18_movimm(j, "movw", &r1, &v1)) { *pv = v1; return 1; }
  return 0;
}
// the probe's two cmp grammars: 2 = "cmp rA, rB" (operands *pa, *pb),
// 1 = "cmp rA, #imm" (operand *pa, literal *pbi), 0 = any other shape (the
// subs checks included: class other, count-only for the probe)
int t18_cmpgr(int i, int *pa, int *pb, int *pbi) {
  char *t; int r; int v; int d;
  *pa = -1; *pb = -1; *pbi = -1;
  if (i < 0 || i >= nlines || lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (!ispre(t, "\tcmp\tr")) return 0;
  t = t + 6;
  if (*t < '0' || *t > '9') return 0;
  r = *t - '0'; t = t + 1;
  if (*t >= '0' && *t <= '9') { r = r * 10 + *t - '0'; t = t + 1; }
  if (*t != ',' || t[1] != ' ') return 0;
  t = t + 2;
  if (*t == 'r') {
    t = t + 1;
    if (*t < '0' || *t > '9') return 0;
    v = *t - '0'; t = t + 1;
    if (*t >= '0' && *t <= '9') { v = v * 10 + *t - '0'; t = t + 1; }
    if (*t != '\n' && *t != 0) return 0;
    *pa = r; *pb = v;
    return 2;
  }
  if (*t == '#') {
    t = t + 1;
    if (*t < '0' || *t > '9') return 0;     // imm cmps carry no minus (probe)
    v = 0; d = 0;
    while (*t >= '0' && *t <= '9') {
      v = v * 10 + *t - '0'; t = t + 1; d = d + 1;
      if (d > 8) return 0;
    }
    if (*t != '\n' && *t != 0) return 0;
    *pa = r; *pbi = v;
    return 1;
  }
  return 0;
}
// unsigned < over two int bit patterns (the probe's taken() masks to 32 bits)
int t18_ult(int a, int b) {
  if (a < 0) { if (b < 0) return a < b; return 0; }
  if (b < 0) return 1;
  return a < b;
}
// probe taken(): is the condition taken for the two literal values?
// 1 taken (the check is live), 0 never taken (the site is dead)
int t18_taken(int cond, int a, int b) {
  if (cond == 0) return a == b;
  if (cond == 1) return a != b;
  if (cond == 2) return !t18_ult(a, b);
  if (cond == 3) return t18_ult(a, b);
  if (cond == 4) return t18_ult(b, a);
  if (cond == 5) return !t18_ult(b, a);
  if (cond == 6) return a >= b;
  if (cond == 7) return a < b;
  if (cond == 8) return a > b;
  return a <= b;
}
// lab is a trap label of window w: labline(lab) is w's LAB line standing
// below w's LAST epilogue pop (the phase-24 fingerprint of a raise tail)
int t18_istrap(int w, int lab) {
  int t;
  if (w <= 0 || lab < 0 || lab >= maxlab + 2 || t18_epi[w] < 0) return 0;
  t = labat(lab);
  return t >= 0 && lwin[t] == w && t > t18_epi[w];
}
// the loader law for one compared register of compare line ck (its operand
// is a proven literal): record the loader line(s) into t18_ld's next free
// slots when the cmp is the register's single reader across the whole window
int t18_loader(int ck, int reg, int *slot) {
  int dj; int l1; int l2; int j; int w; int r; int v;
  dj = t18_def(ck, reg);
  if (dj < 0) return 0;
  l1 = dj; l2 = -1;
  if (t18_movimm(dj, "movt", &r, &v)) l2 = t18_ps(dj);   // the pair's movw
  j = 0; w = lwin[ck];
  while (j < nlines) {
    if (lwin[j] == w && j != ck && j != l1 && j != l2 && lkind[j] != L_DEL
        && t18_reads(j, reg)) { j = nlines; l1 = -1; }
    j = j + 1;
  }
  if (l1 < 0) return 0;
  if (*slot < 4) { t18_ld[ck * 4 + *slot] = l1; *slot = *slot + 1; }
  if (l2 >= 0 && *slot < 4) { t18_ld[ck * 4 + *slot] = l2; *slot = *slot + 1; }
  return 0;
}

int dead_traps() {
  int i; int j; int s; int b; int w; int c; int t2; int k; int v;
  int ca; int cb; int cbi; int da; int db; int va; int vb; int slot;
  int end; int nr; int r; int head; int nt; int tid[8];
  t18_epi = (int *)domalloc((nwin + 2) * 4);
  i = 0; while (i < nwin + 2) { t18_epi[i] = -1; i = i + 1; }
  i = 0;
  while (i < nlines) {
    if (lwin[i] > 0 && t18_epop(i)) t18_epi[lwin[i]] = i;
    i = i + 1;
  }
  t18_dead = (int *)domalloc((nlines + 2) * 4);
  t18_ck = (int *)domalloc((nlines + 2) * 4);
  t18_ld = (int *)domalloc((nlines + 2) * 16);
  t18_own = (int *)domalloc((nlines + 2) * 4);
  t18_run = (int *)domalloc((nlines + 2) * 4);
  t18_rhead = (int *)domalloc((nlines + 2) * 4);
  t18_rok = (int *)domalloc((nlines + 2) * 4);
  t18_rowner = (int *)domalloc((nlines + 2) * 4);
  t18_blab = (int *)domalloc((nlines + 2) * 4);
  t18_bend = (int *)domalloc((nlines + 2) * 4);
  t18_brun = (int *)domalloc((nlines + 2) * 4);
  i = 0;
  while (i < nlines + 2) {
    t18_dead[i] = 0; t18_ck[i] = -1; t18_own[i] = -1; t18_run[i] = 0;
    t18_ld[i * 4] = -1; t18_ld[i * 4 + 1] = -1;
    t18_ld[i * 4 + 2] = -1; t18_ld[i * 4 + 3] = -1;
    i = i + 1;
  }
  // 1. the deadness verdicts, on the pre-deletion text (the probe's analyze
  //    order: site, cmp grammar, back-def literals, the polarity table),
  //    with each dead site's freed loaders recorded beside it
  i = 0;
  while (i < nlines) {
    if (lkind[i] != L_DEL && t18_br(i, &c, &t2) && c >= 0 && t2 >= 0
        && lwin[i] > 0 && !wmain[lwin[i]] && t18_istrap(lwin[i], t2)) {
      j = t18_ps(i);
      if (j >= 0 && lwin[j] == lwin[i] && lkind[j] == L_INS) {
        opinfo(j);
        if (mnis("cmp") || mnis("subs")) {
          k = t18_cmpgr(j, &ca, &cb, &cbi);
          v = -1;
          if (k == 2) {
            da = t18_def(j, ca); db = t18_def(j, cb);
            if (da >= 0 && db >= 0 && t18_lit(da, &va) && t18_lit(db, &vb))
              v = t18_taken(c, va, vb);
          }
          if (k == 1) {
            da = t18_def(j, ca);
            if (da >= 0 && t18_lit(da, &va)) v = t18_taken(c, va, cbi);
          }
          if (v == 0 && fdead(nx(i), 0)) {     // never taken, and no later reader
            t18_dead[i] = 1; t18_ck[i] = j;
            slot = 0;
            t18_loader(j, ca, &slot);
            if (k == 2) t18_loader(j, cb, &slot);
          }
        }
      }
    }
#ifdef KOPT_TRACE              // refusal bookkeeping (scratch -DKOPT_TRACE
    if (!t18_dead[i] && lkind[i] != L_DEL && t18_br(i, &c, &t2) && c >= 0
        && t2 >= 0 && lwin[i] > 0) {
      j = t18_ps(i);
      if (j >= 0 && lwin[j] == lwin[i] && lkind[j] == L_INS) {
        opinfo(j);
        if (mnis("cmp") || mnis("subs")) {
          if (wmain[lwin[i]]) fprintf(stderr, "KREF18 wmain %d\n", t2);
          else if (!t18_istrap(lwin[i], t2)) fprintf(stderr, "KREF18 notrap %d\n", t2);
          else {
            k = t18_cmpgr(j, &ca, &cb, &cbi);
            v = -1;
            if (k == 2) {
              da = t18_def(j, ca); db = t18_def(j, cb);
              if (da >= 0 && db >= 0 && t18_lit(da, &va) && t18_lit(db, &vb))
                v = t18_taken(c, va, vb);
            }
            if (k == 1) {
              da = t18_def(j, ca);
              if (da >= 0 && t18_lit(da, &va)) v = t18_taken(c, va, cbi);
            }
            if (k == 0) fprintf(stderr, "KREF18 gram %d\n", t2);
            else if (v < 0) fprintf(stderr, "KREF18 lit %d\n", t2);
            else if (v == 1) fprintf(stderr, "KREF18 live %d\n", t2);
          }
        }
      }
    }
#endif
    i = i + 1;
  }
  // 2. the tail blocks: candidates = they have branchers in the file and
  //    EVERY one of them is a dead site here (guard 1)
  t18_nb = 0;
  i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] >= 0 && lwin[i] > 0
        && t18_epi[lwin[i]] >= 0 && i > t18_epi[lwin[i]]) {
      end = i;
      j = nx(i);
      while (j < nlines && lwin[j] == lwin[i] && lkind[j] != L_LAB
             && lkind[j] != L_DIR && lkind[j] != L_DAT) { end = j; j = nx(j); }
      k = 0; b = 0;
      j = 0;
      while (j < nlines) {
        if (t18_br(j, &c, &t2) && t2 == llab[i]) {
          k = k + 1;
          if (t18_dead[j]) b = b + 1;
        }
        j = j + 1;
      }
      if (k > 0 && b == k) {
        t18_blab[t18_nb] = i; t18_bend[t18_nb] = end; t18_nb = t18_nb + 1;
      }
    }
    i = i + 1;
  }
  // 3. runs: consecutive candidates merge into one block judged by the run's
  //    surviving head (only each other between: the next candidate's label
  //    stands right after the previous body's last surviving line)
  nr = 0;
  b = 0;
  while (b < t18_nb) {
    if (b > 0 && nx(t18_bend[b - 1]) == t18_blab[b]) t18_brun[b] = t18_brun[b - 1];
    else { t18_brun[b] = nr; t18_rhead[nr] = t18_blab[b]; nr = nr + 1; }
    j = t18_blab[b];
    while (j <= t18_bend[b] && j < nlines) { t18_run[j] = t18_brun[b] + 1; j = nx(j); }
    b = b + 1;
  }
  b = 0;
  while (b < nr) { t18_rok[b] = 0; t18_rowner[b] = -1; b = b + 1; }
  b = 0;
  while (b < t18_nb) {
    r = t18_brun[b];
    j = 0;
    while (j < nlines) {        // the owner: the run's last brancher overall
      if (t18_br(j, &c, &t2) && t2 == llab[t18_blab[b]] && j > t18_rowner[r])
        t18_rowner[r] = j;
      j = j + 1;
    }
    t18_own[t18_blab[b]] = -1;      // filled below, once owners are final
    b = b + 1;
  }
  // guard 2 per run: the nearest surviving line above the run head - L_DEL
  // marks invisible, labels and the run's own members skipped, everything
  // else stops the walk - must be the drain pop, a bx or an unconditional b
  b = 0;
  while (b < nr) {
    head = t18_rhead[b];
    j = head - 1;
    while (j >= 0 && (lkind[j] == L_DEL || lkind[j] == L_LAB
                      || t18_run[j] == b + 1)) j = j - 1;
    if (j >= 0) {
      if (lkind[j] == L_BAR && (lcond[j] == 2 || lcond[j] == 3)) t18_rok[b] = 1;
      else if (t18_br(j, &c, &t2) && c == -1) t18_rok[b] = 1;
    }
    b = b + 1;
  }
  b = 0;
  while (b < t18_nb) { t18_own[t18_blab[b]] = t18_rowner[t18_brun[b]]; b = b + 1; }
  // 4. fire in line order: the site lines, and for the firing deleting a
  //    guarded run's LAST brancher, the run's blocks (each marked once)
  kfire = 18;
  i = 0;
  while (i < nlines) {
    if (t18_dead[i]) {
      j = t18_ck[i];
      pdel(i);
      if (j >= 0) pdel(j);
      s = 0;
      while (s < 4) {
        if (t18_ld[j * 4 + s] >= 0) pdel(t18_ld[j * 4 + s]);
        s = s + 1;
      }
      nt = 0;
      b = 0;
      while (b < t18_nb) {
        if (t18_rok[t18_brun[b]] && t18_own[t18_blab[b]] == i) {
          pdel(t18_blab[b]);
          s = nx(t18_blab[b]);
          while (s <= t18_bend[b] && s < nlines) { pdel(s); s = nx(s); }
          if (nt < 8) { tid[nt] = llab[t18_blab[b]]; nt = nt + 1; }
        }
        b = b + 1;
      }
#ifdef KOPT_TRACE               // one line per firing; tail-owning firings
      fprintf(stderr, "KOPTFIRE 18 %d\n", i);          // carry the kL ids of
      s = 0;                                           // the blocks they bury
      while (s < nt) {
        fprintf(stderr, "KOPTFIRE 18 %d tail kL%d\n", i, tid[s]);
        s = s + 1;
      }
#endif
    }
    i = i + 1;
  }
  return 0;
}

// ------------------------------------------------------------ idiom reattribution (3a)
// The emitter materialises a stack slot's address (var_addr) and works through
// it: the direct "subw/addw rX, r7, #N" plus access pair, a handoff that moves
// that register into rB, and the park an assignment to a local makes (push the
// address, evaluate the right side, pop it back, store). The phase-23 profile
// measures ~16 handoffs and ~26 parks per 1000 emitted lines. In the speed face
// reattr folds what the peep rules left into plain "ldr/str rV, [r7, #off]"
// accesses - but only for slots the emitter ATTESTED: a fold that deletes the
// anchor also deletes the only line spelling the slot's frame offset, so a slot
// with no "@prom" flag line (emit_prom) keeps its materialised address (a slot
// the escape census marked esc keeps its indirection; a compound slot never
// carries a scalar flag and its base idioms are refused the same way).
//
// The three shapes and their law (the corpus walks that pinned them are in
// docs/NOTES-phase23.md):
//   (i)   anchor  "subw/addw rX, r7, #N" ; ACCESS rV, [rX] ...
//   (ii)  handoff anchor ; "mov rB, rX" ; ACCESS rV, [rB] ...   (the mov adjacent)
//   (iii) park    anchor ; "push {rX}" ; X ; "pop {rB}" ; ACCESS rV, [rB] ...
// For every shape (rB is the register the accesses read - X, the mov's or the
// pop's target):
//   - the anchor is ANY register's subw/addw against r7 (froff reads only the
//     r0 spellings the peep rules dispatch on; what survives those is r1-r15);
//   - prom_flag answers 1 for the anchor's offset in its window, and every
//     folded access encodes: offok(off, size) (as rejects misaligned and
//     out-of-range [r7, #off] spellings);
//   - from the line that establishes B, the chain records every exact
//     "mn rV, [rB]" data access (ldr/ldrb/ldrh/str/strb/strh - a base with its
//     own displacement names another idiom) until B is ONLY written (clean
//     end), a barrier stops it (branch, label, call clobbering r0-r3, epilogue,
//     bx), or a line READS B outside the folded accesses - that read would
//     still want the address the fold deletes: the whole chain is refused,
//     never a partial fold. A stop is accepted only when dead(B) holds from
//     it, peep_astore's own tail law (the label wall is why the pinned
//     goldens stay unmoved: their parks end at a label, alive);
//   - a peep-rewritten branch that pset demoted to L_INS (peep_br, peep_ite:
//     the text still spells "b<cc>.w kL<n>" and llab still holds the target)
//     is barrier-like, not an instruction: a label walls a value's ENTRIES,
//     never its EXITS, so a taken edge that skips the chain's clean end must
//     be audited too. The chain crosses such a line only when dead(B) holds
//     at the branch AND dead(B) holds at its landing (the line after the
//     target label); an undecodable target or a taken path that reads B
//     refuses the whole chain (RS_BRA), a live fall-through stops the chain
//     at the branch under the same dead tail law as any other barrier;
//   - (ii) additionally needs dead(X) from after the mov (the deleted anchor
//     must feed no later read), (iii) dead(X) from after the push, peep_astore's
//     law spelled for any register;
//   - park's X region: instructions and bl calls only - no label, branch,
//     epilogue, bx or blx (a "one() || one()" short-circuit fences X off), no
//     line mentioning sp at all (a syscall's "mov r2, sp" frame, an argument
//     push's "add sp, #4" cleanup: the pushed word and the spill slots live at
//     those addresses), inner pushes/pops balanced by their word counts (a
//     single-register pop at depth 0 is the park's own; anything else closing
//     the region is a refusal), demoted peep branches inside X collected and
//     audited for the pop's target the way the chain audits them once the
//     target is known (an unauditable one refuses the park), and no store of
//     B into itself.
// Refusals are per idiom, never per slot: a chain that must stay keeps its
// anchor, and the KOPT_TRACE face prints "KOPTSKIP <why> <line>" at each one
// (the census in NOTES-phase23 aggregates those).
int ra_l[64]; int ra_r[64]; int ra_m[64]; int ra_n;   // the chain's recorded accesses
int ra_stop;                       // reattr_chain's barrier line (end 3)
#define RS_NOFLAG 1                // the refusal codes, in KOPTSKIP order
#define RS_OFF 2                   // (a folded access would not encode)
#define RS_XBAR 3                  // X fence: label, branch, non-bl call, epilogue
#define RS_XSP 4                   // X mentions sp
#define RS_XUNK 5                  // X line of an unknown kind
#define RS_XPOP 6                  // X's push never closes, or a wrong pop does
#define RS_DEAD 7                  // the anchor register is read past the fold
#define RS_POISON 8                // B read outside the folded accesses
#define RS_ENDDEAD 9               // the chain stopped with B still alive
#define RS_NOACC 10                // no foldable access before the end
#define RS_SPACE 11                // no room in the line pool for the rewrite
#define RS_BRA 12                  // a demoted peep branch: edge unauditable or reads B
#ifdef KOPT_TRACE
int rskip(int why, int ln) {
  fprintf(stderr, "KOPTSKIP %d %d\n", why, ln);
  return 0;
}
#else
int rskip(int why, int ln) { return 0; }
#endif
// line i is "\tmn\trV, [rB]" with mn a data access and the "]" at the line's
// end: the access size, rd in *rd, base in *bs, and the mnemonic's index in
// accmn; 0 for every other line (a "[rB, #D]" base names another idiom).
int accmn;
int accform(int i, int *rd, int *bs) {
  char *t; int n; int sz; int a; int b;
  *rd = -1; *bs = -1;
  if (i >= nlines || lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (*t != '\t') return 0;
  t = t + 1;
  sz = 0; accmn = 0;
  if (ispre(t, "ldr\t")) { sz = 4; accmn = 0; }
  else if (ispre(t, "ldrb\t")) { sz = 1; accmn = 1; }
  else if (ispre(t, "ldrh\t")) { sz = 2; accmn = 2; }
  else if (ispre(t, "str\t")) { sz = 4; accmn = 3; }
  else if (ispre(t, "strb\t")) { sz = 1; accmn = 4; }
  else if (ispre(t, "strh\t")) { sz = 2; accmn = 5; }
  else return 0;
  while (*t != 9) { if (!*t) return 0; t = t + 1; }
  t = t + 1;
  n = 0; while (t[n] && t[n] != ',') n = n + 1;
  a = regword(t, n); if (a < 0) return 0;
  t = t + n;
  if (t[0] != ',' || t[1] != ' ' || t[2] != '[') return 0;
  t = t + 3;
  n = 0; while (t[n] && t[n] != ']') n = n + 1;
  b = regword(t, n); if (b < 0) return 0;
  if (t[n] != ']' || (t[n + 1] != '\n' && t[n + 1] != 0)) return 0;
  *rd = a; *bs = b;
  return sz;
}
char *accmns(int k) {
  if (k == 1) return "ldrb";
  if (k == 2) return "ldrh";
  if (k == 3) return "str";
  if (k == 4) return "strb";
  if (k == 5) return "strh";
  return "ldr";
}
// "\tmn\trV, [r7, #off]\n" for a register spelled by number (lsoff's any-rd twin)
int lsoffr(char *mn, int rd, int off) {
  ap("\t"); ap(mn); ap("\t"); ap("r"); apnum(rd); ap(", [r7, #"); apnum(off); ap("]\n"); endl();
  return 0;
}
// line i is "subw/addw rX, r7, #N" for ANY register X: the signed frame offset
// froff answers for the r0 spelling (subw negates), X in *rg; 1 (odd, never a
// valid offset) when the line is not that shape.
int frparse(int i, int *rg) {
  char *t; int n; int v; int sgn; int r;
  *rg = -1;
  if (i >= nlines || lkind[i] != L_INS) return 1;
  t = lpool + ltext[i];
  if (*t != '\t') return 1;
  t = t + 1;
  sgn = 0;
  if (ispre(t, "subw\t")) { sgn = -1; t = t + 5; }
  else if (ispre(t, "addw\t")) { sgn = 1; t = t + 5; }
  else return 1;
  n = 0; while (t[n] && t[n] != ',') n = n + 1;
  r = regword(t, n); if (r < 0) return 1;
  t = t + n;
  if (t[0] != ',' || t[1] != ' ' || !ispre(t + 2, "r7, #")) return 1;
  t = t + 7;
  v = 0; n = 0;
  while (*t >= '0' && *t <= '9') { if (v > 100000) return 1; v = v * 10 + *t - '0'; t = t + 1; n = n + 1; }
  if (!n) return 1;
  if (*t != '\n' && *t != 0) return 1;
  *rg = r;
  return sgn * v;
}
// line i is "mov rB, rA" for two registers: B in *bd, A in *ad; 0 otherwise.
int movreg(int i, int *bd, int *ad) {
  char *t; int n; int a; int b;
  *bd = -1; *ad = -1;
  if (i >= nlines || lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (*t != '\t') return 0;
  if (!ispre(t + 1, "mov\t")) return 0;
  t = t + 5;
  n = 0; while (t[n] && t[n] != ',') n = n + 1;
  b = regword(t, n); if (b < 0) return 0;
  t = t + n;
  if (t[0] != ',' || t[1] != ' ') return 0;
  t = t + 2;
  n = 0; while (t[n] && t[n] != '\n' && t[n] != 0 && t[n] != ' ') n = n + 1;
  a = regword(t, n); if (a < 0) return 0;
  if (t[n] != '\n' && t[n] != 0) return 0;
  *bd = b; *ad = a;
  return 1;
}
// 1 when the line's text names the stack pointer: any "sp" not glued to the
// word before it (a function named "spaced" is no register).
int sptext(int i) {
  char *t; char c;
  t = lpool + ltext[i];
  c = 0;
  while (*t) {
    if (t[0] == 's' && t[1] == 'p' && c != '_'
        && !(c >= 'a' && c <= 'z') && !(c >= 'A' && c <= 'Z') && !(c >= '0' && c <= '9')) return 1;
    c = *t; t = t + 1;
  }
  return 0;
}
// the line i is a push or a pop of a register list: the list's word count, its
// first register in *r0 and 1 in *one when the list holds exactly one; -1 for
// any other line.
int stkregs(int i, int *r0, int *one) {
  char *t; int cnt; int first; int n; int r;
  *r0 = -1; *one = 0;
  if (i >= nlines || lkind[i] != L_INS) return -1;
  t = lpool + ltext[i];
  if (*t != '\t') return -1;
  t = t + 1;
  if (ispre(t, "push\t{")) t = t + 6;
  else if (ispre(t, "pop\t{")) t = t + 5;
  else return -1;
  cnt = 0; first = -1;
  while (1) {
    n = 0; while (t[n] && t[n] != ',' && t[n] != '}') n = n + 1;
    r = -1;
    if (n == 2 && t[0] == ' ' && t[1] == 'r') { r = regword(t + 1, 1); }
    else r = regword(t, n);
    if (r < 0) return -1;
    if (!cnt) first = r;
    cnt = cnt + 1;
    if (t[n] != ',') break;
    t = t + n + 1;
  }
  if (t[n] != '}' || (t[n + 1] != '\n' && t[n + 1] != 0) || !cnt) return -1;
  *r0 = first; *one = cnt == 1;
  return cnt;
}
// 1 when line i sits inside an it/ite block (peep_astore's dead() refuses a
// conditional write: moveq rB, #0 leaves rB the address on the other path, so
// the chain may not call such a line a clean end). Walking back is conservative
// by construction: the block is at most four instructions, and any label,
// branch or non-line in between proves this line starts fresh.
int in_it(int i) {
  int k; int d;
  k = i; d = 0;
  while (d < 10) {
    k = k - 1;
    while (k >= 0 && (lkind[k] == L_DEL || k < 0)) k = k - 1;
    if (k < 0 || lkind[k] != L_INS) return 0;
    opinfo(k);
    if (opkind == 3) return 1;
    d = d + 1;
  }
  return 0;
}
// the line i is a peep-rewritten branch that pset demoted to L_INS (peep_br
// and peep_ite pset their btext): the text still spells "\tb<cc>.w\tkL<n>"
// and llab still points at its target. Such a line is control flow that the
// kind no longer tells, so reattr audits it by its text; a label walls a
// value's entries, never its exits.
int bra_ins(int i) {
  char *t; int n; char c;
  if (i >= nlines || lkind[i] != L_INS) return 0;
  t = lpool + ltext[i];
  if (t[0] != '\t' || t[1] != 'b') return 0;
  n = 2;
  while (1) {
    c = t[n];
    if (c == 0 || c == '\n') return 0;
    if (c == '\t') break;
    if (!((c >= 'a' && c <= 'z') || c == '.')) return 0;
    n = n + 1;
  }
  return ispre(t + n + 1, "kL");
}
// the line a branch-like line i takes its edge to: the line after its target
// label; -1 when that edge cannot be audited at all (no decodable kL target,
// or the label is gone).
int bralab(int i) {
  int t;
  if (llab[i] < 0) return -1;
  t = labat(llab[i]);
  if (t < 0) return -1;
  return nx(t);
}
// the chain of [rB] accesses from the line that established B as the slot
// address: records the foldable ones (ra_*), returns 2 for a clean end at a
// line that only writes B, 3 for a barrier stop (ra_stop - the caller asks
// dead()), and 0 for a refusal of the whole chain.
int reattr_chain(int j, int w, int b, int off) {
  int sz; int rd; int bs; int i; int t;
  ra_n = 0; ra_stop = -1;
  i = j;
  while (1) {
    if (i >= nlines || lwin[i] != w) return rskip(RS_XUNK, i);   // no speaking past the window
    if (lkind[i] == L_LAB || lkind[i] == L_BR) { ra_stop = i; return 3; }
    if (lkind[i] == L_BAR) {
      if (lcond[i] == 1 && b > 3) { i = nx(i); continue; }   // a call B survives
      ra_stop = i; return 3;
    }
    if (lkind[i] != L_INS) return rskip(RS_XUNK, i);
    if (bra_ins(i)) {                       // a demoted peep branch: barrier-like,
      t = bralab(i);                        // its taken edge is audited too
      if (t < 0) return rskip(RS_BRA, i);   // no target to audit: refuse outright
      if (!dead(b, t, 0)) return rskip(RS_BRA, i);   // the taken path reads B
      if (!dead(b, i, 0)) { ra_stop = i; return 3; } // the fall-through needs it
      i = nx(i); continue;                  // both edges audit clean: cross
    }
    sz = accform(i, &rd, &bs);
    if (sz && bs == b) {
      if (rd == b) return rskip(RS_POISON, i);      // str rB, [rB]: stores the address
      if (!offok(off, sz)) return rskip(RS_OFF, i);
      if (ra_n >= 64) return rskip(RS_XUNK, i);
      ra_l[ra_n] = i; ra_r[ra_n] = rd; ra_m[ra_n] = accmn; ra_n = ra_n + 1;
      i = nx(i); continue;
    }
    opinfo(i);
    if (opkind >= 2) { ra_stop = i; return 3; }     // return, it, bx, unknown
    if (opkind == 1 && b > 3) { i = nx(i); continue; }
    if (opkind == 1) { ra_stop = i; return 3; }
    if (oprd == b && oppw) {                       // B written only: clean end
      if (in_it(i)) { ra_stop = i; return 3; }     // unless it is conditional
      return 2;
    }
    if (oprd == b || (opmask & (1 << b))) return rskip(RS_POISON, i);
    i = nx(i);
  }
}
// the park's X region: 1 when every line from j to the single-register pop that
// closes the slot push obeys the X law (instructions and bl calls, no sp, inner
// pushes balanced by word count); the closing pop's line in *pop and register
// in *bg.
int reattr_x(int j, int w, int *pop, int *bg) {
  int dep; int i; int cnt; int r0; int one; char *t; int k; int xbn;
  int xb[16];
  dep = 0; i = j; xbn = 0;
  while (1) {
    if (i >= nlines || lwin[i] != w) return rskip(RS_XPOP, i);
    if (lkind[i] == L_BAR) {
      if (lcond[i] != 1) return rskip(RS_XBAR, i);
      t = lpool + ltext[i];
      if (!ispre(t + 1, "bl\t") && !ispre(t + 1, "bl.w\t")) return rskip(RS_XBAR, i);
      i = nx(i); continue;
    }
    if (lkind[i] != L_INS) return rskip(RS_XBAR, i);   // a label or branch fences X
    if (bra_ins(i)) {                         // a demoted peep branch inside X:
      if (xbn >= 16) return rskip(RS_XUNK, i);   // crossable, but only dead in
      xb[xbn] = i; xbn = xbn + 1;             // the pop's target on both edges
    }                                         // (B is unknown until then)
    if (sptext(i)) return rskip(RS_XSP, i);
    cnt = stkregs(i, &r0, &one);
    if (cnt > 0) {
      t = lpool + ltext[i] + 1;
      if (ispre(t, "push")) { dep = dep + cnt; i = nx(i); continue; }
      if (dep == 0) {
        if (!one) return rskip(RS_XPOP, i);         // a wider pop would take the slot too
        *pop = i; *bg = r0;
        k = 0;
        while (k < xbn) {                           // the fold deletes the anchor,
          t = bralab(xb[k]);                        // the push and the pop: each
          if (t < 0) return rskip(RS_BRA, xb[k]);   // branch inside X must leave
          if (!dead(r0, xb[k], 0)) return rskip(RS_BRA, xb[k]);     // r0's old value
          if (!dead(r0, t, 0)) return rskip(RS_BRA, xb[k]);         // auditable too
          k = k + 1;
        }
        return 1;
      }
      dep = dep - cnt;
      if (dep < 0) return rskip(RS_XPOP, i);        // X's push never closed
      i = nx(i); continue;
    }
    opinfo(i);
    if (opkind >= 2) return rskip(RS_XUNK, i);
    if (opkind == 1) return rskip(RS_XBAR, i);      // an L_INS call form is no bl
    i = nx(i);
  }
}
// apply a fold: rewrite the recorded accesses, delete anchor, establisher and
// (for a park) the push; 0 with a refusal when the pool has no room.
int reattr_off;
int reattr_fold(int a, int e, int p, int del3) {
  int k;
  k = 0;
  while (k < ra_n) {
    if (!space(32)) { rskip(RS_SPACE, a); return 0; }
    pset(ra_l[k]); lsoffr(accmns(ra_m[k]), ra_r[k], reattr_off);
    k = k + 1;
  }
  pdel(a); pdel(e);
  if (del3) pdel(p);
#ifdef KOPT_TRACE
  fprintf(stderr, "KOPTFIRE 13 %d\n", a);
#endif
  return 1;
}
// the pass (speed face only, rule id 13): fold every attested idiom the peep
// rules left. Folds delete and rewrite but never create an anchor, so one
// sweep is the fixed point; trim_frames runs after it, as it does after peep.
int reattr_pass() {
  int i; int w; int off; int rx; int rb; int b; int p; int end; int r0; int one;
  int nfold;
  nfold = 0;
  i = 0;
  while (i < nlines) {
    off = frparse(i, &rx);
    if (off == 1 || rx > 12 || !lwin[i]) { i = i + 1; continue; }   // no sp/lr/pc anchors
    w = lwin[i];
    if (!prom_flag(w, off)) { rskip(RS_NOFLAG, i); i = nx(i); continue; }
    b = nx(i);
    if (b < nlines && lwin[b] == w && stkregs(b, &r0, &one) == 1 && one
        && r0 == rx && ispre(lpool + ltext[b] + 1, "push")) {
      if (!dead(rx, nx(b), 0)) { rskip(RS_DEAD, i); i = nx(b); continue; }
      if (!reattr_x(nx(b), w, &p, &rb)) { i = nx(i); continue; }
      if (rb > 12) { rskip(RS_XPOP, p); i = nx(i); continue; }   // pop {sp/lr/pc}
      end = reattr_chain(nx(p), w, rb, off);
      if (!end) { i = nx(i); continue; }
      if (!ra_n) { rskip(RS_NOACC, i); i = nx(i); continue; }
      if (end == 3 && !dead(rb, ra_stop, 0)) { rskip(RS_ENDDEAD, i); i = nx(i); continue; }
      reattr_off = off;
      if (reattr_fold(i, b, p, 1)) nfold = nfold + 1;
      i = nx(i); continue;
    }
    if (b < nlines && lwin[b] == w && movreg(b, &rb, &p) && p == rx && rb != rx) {
      if (!dead(rx, nx(b), 0)) { rskip(RS_DEAD, i); i = nx(b); continue; }
      end = reattr_chain(nx(b), w, rb, off);
      if (!end) { i = nx(i); continue; }
      if (!ra_n) { rskip(RS_NOACC, i); i = nx(i); continue; }
      if (end == 3 && !dead(rb, ra_stop, 0)) { rskip(RS_ENDDEAD, i); i = nx(i); continue; }
      reattr_off = off;
      if (reattr_fold(i, b, 0, 0)) nfold = nfold + 1;
      i = nx(i); continue;
    }
    end = reattr_chain(nx(i), w, rx, off);
    if (!end) { i = nx(i); continue; }
    if (!ra_n) { rskip(RS_NOACC, i); i = nx(i); continue; }
    if (end == 3 && !dead(rx, ra_stop, 0)) { rskip(RS_ENDDEAD, i); i = nx(i); continue; }
    reattr_off = off;
    if (reattr_fold(i, i, 0, 0)) nfold = nfold + 1;   // (i): the anchor is its own establisher
    i = nx(i);
  }
  return nfold;
}

// ------------------------------------------------------------------ promote (3b, phase 23)
// Register promotion of the emitter-attested slots: a port of cc's regs.c
// promote() (:1041) over the line arrays, with law 1's escape test replaced
// by the @prom channel. A slot is a candidate only where emit_prom flagged
// it, and any still-materialised shape of a flagged slot (the residual
// subw/addw anchor of a refused fold, a str/ldr through a value register
// outside r0-r3) KILLS that slot (cc's slotw[n] = -1, probed as mis): a slot
// whose frame cell is still addressed through a live base must not split its
// state with a channel register. The laws mirror tools/fingerprint_promote.py
// and tools/probe_promote23.py, which are the verified mirrors of regs.c
// r7ref() :43, calllive() :971 and promote()'s weight loop, constants and
// quirks included: weight 8 per while-nest level capped at 100000, the -1
// parameter penalty from slot 258 up, top 5 per function in cc pool order
// (regnm: r4, r5, r6, r10, r11), law 6b (a local whose first reference is a
// LOAD stays in the frame: the channel register would be read uninitialised;
// parameters are exempt - the entry load initialises theirs), the calllive
// mirror (a value dead at every call it spans gets no callee-saved
// register), and the variant C pool (constraint 6): a pool register is
// refused whole-window when the body names it outside its own balanced
// push/pop bracket (r4's syscall brackets excepted), and per-window for
// every callee whose bl-closure writes it unpreserved; an unresolved callee
// refuses the r5/r6 scanner scratch. blx r8 (the syscall leg) preserves
// r4-r11 and is no call.
//
// The rewrites are cc's verbatim: plain reads become "mov rD, rP", plain
// writes "mov rP, rD"; every other above-r7 literal shifts by sh = 4*npro
// (the hidden "-> buf" destination at [r7, #8] included - constraint 8 never
// special-cases it); the exact "push {r7, lr}" and every "pop {r7, pc}" grow
// in cc's reglist order (quirk and all: r7 printed after the first three
// channel registers. push and pop place words by register NUMBER and the two
// lists are symmetric, so what the shift pays for is the grown word count,
// not the print order - the pairing of the shifted parameter cells at
// [r7, #8+sh] with the entry loads follows from the word count alone);
// each promoted parameter gets one "ldr rP, [r7, #off+sh]" right after the
// window's "mov r7, sp", in ascending slot order (cc's hold-area loop).
//
// Ordering laws: (1) the deleted lines compact away before any analysis - a
// deleted anchor must not kill the slot whose idiom reattr just folded;
// (2) every window's own-writes set and the bl closure fixpoint run over
// pristine text before ANY window rewrites (window w's rewrites could
// otherwise answer another window's closure); (3) promote passes its pool
// registers through no frame write, so a promoted slot needs no readback -
// the caller's cells above r7 are the callee's parameters, read-only to it.
// Task 5's trim recognition reads right through the grown push, the entry
// loads and the shifted park head: the promoted windows trim on both
// answers; the trim section documents the recognized shapes.
#define PM_POOL 5
int pm_pool[PM_POOL] = {4, 5, 6, 10, 11};   // cc's regnm order
int pm_poolmask;               // the pool as a register bitmap
int *pm_ws; int *pm_we;        // window w's line range [pm_ws[w], pm_we[w])
int *pm_pdep;                  // per-line while-nest depth (cc's pdep)
int *pm_lend;                  // per-line: the last branch back to this loop
                               // head, -1 when the line heads no loop
int *pm_lo; int *pm_hi;        // per-slot span, first and last line (pm_weights)
int *pm_cfree;                 // per-slot: 1 when the span holds no call
int *pm_own; int *pm_clos;     // unpreserved pool writes, and their bl closure
int *pm_hcall; int *pm_hunk;   // has_calls / has_unknown (calllive pre-checks)
char *pm_wname;                // = bl_wname: window names, PM_WNS-strided
int *pm_iena; int *pm_ienr; int *pm_ieno;   // entry loads after line i: count,
                               // register, shifted offset (5 slots per line)
int pm_nent;                   // entry loads to insert in total
// body of line i: the text with the leading tab skipped (fp's line.body)
char *pm_body(int i) {
  char *t;
  t = lpool + ltext[i];
  if (*t == '\t') t = t + 1;
  return t;
}
// line i's body is exactly s (fp's fullmatch: the newline ends a body)
int pm_isbody(int i, char *s) {
  char *t; int n;
  t = pm_body(i);
  n = 0;
  while (s[n]) { if (t[n] != s[n]) return 0; n = n + 1; }
  return t[n] == '\n' || t[n] == 0;
}
// the mnemonic of body b into m (a word of at most 15 chars, cut longer ones)
int pm_mnem(char *b, char *m) {
  int n;
  n = 0;
  while (b[n] && b[n] != '\t' && b[n] != ' ') {
    if (n < 15) m[n] = b[n];
    n = n + 1;
  }
  if (n > 15) n = 15;
  m[n] = 0;
  return n;
}
// b[w..w+n) is tok as a whole word (IDCH-bounded both sides): the token test
// behind fp's r7ref scan and the \brN\b law searches
int pm_tok(char *b, int w, int n, char *tok) {
  int k;
  k = 0;
  while (k < n) { if (b[w + k] != tok[k]) return 0; k = k + 1; }
  if (w > 0 && idchar(b[w - 1])) return 0;
  return !idchar(b[w + n]);
}
int pm_tokin(char *b, int from, char *tok) {   // token tok at or after from?
  int n;
  n = 0;
  while (tok[n]) n = n + 1;
  while (b[from]) {
    if (pm_tok(b, from, n, tok)) return 1;
    from = from + 1;
  }
  return 0;
}
void pm_apreg(int r) {          // the register r as "rN" (apnum spells 10, 11)
  lpool[lppos] = 'r'; lppos = lppos + 1;
  if (r < 10) { lpool[lppos] = '0' + r; lppos = lppos + 1; }
  else { lpool[lppos] = '1'; lppos = lppos + 1; lpool[lppos] = '0' + r - 10; lppos = lppos + 1; }
}
// regs.c r7ref() over line i (fp's mirror): 0 none or exempt, 1 a known
// "r7, #off" use (offset in *off, the plain ldr/str r0..r3 form in *plain),
// 2 the unknown use of r7 that declines the whole function
int pm_r7ref(int i, int *off, int *plain) {
  char *b; char *v; char *d; char m[16];
  int k; int u; int neg; int val;
  *off = 0; *plain = 0;
  if (lkind[i] == L_LAB || lkind[i] == L_DIR || lkind[i] == L_DAT || lkind[i] == L_BR)
    return 0;
  b = pm_body(i);
  u = -1;
  k = 0;
  while (b[k]) {
    if (b[k] == 'r' && b[k + 1] == '7') {
      if ((k == 0 || !idchar(b[k - 1])) && !idchar(b[k + 2])) { u = k; break; }
    }
    k = k + 1;
  }
  if (u < 0) return 0;
  if (pm_isbody(i, "push\t{r7, lr}") || pm_isbody(i, "mov\tr7, sp")
      || pm_isbody(i, "mov\tsp, r7") || pm_isbody(i, "pop\t{r7, pc}")) return 0;
  if (ispre(b, "push\t{") && pm_tokin(b, 6, "r7")) return 0;   // a grown entry
  if (ispre(b, "pop\t{") && pm_tokin(b, 5, "pc")) return 0;    // a grown return
  if (b[u + 2] != ',' || b[u + 3] != ' ' || b[u + 4] != '#') return 2;
  v = b + u + 5;
  neg = 0;
  if (*v == '-') { neg = 1; v = v + 1; }
  k = 0;
  d = v;
  while (*d >= '0' && *d <= '9') { k = k + 1; d = d + 1; if (k > 6) return 2; }
  if (!k) return 2;
  val = 0;
  while (k) { val = val * 10 + (*v - '0'); v = v + 1; k = k - 1; }
  if (neg) val = -val;
  pm_mnem(b, m);
  if (!strcmp(m, "subw")) val = -val;
  *off = val;
  // plain: exactly "ldr\trD, [r7, #off]" / "str\trD, [r7, #off]" with D in
  // r0..r3 and the line ending at the "]" (fp's v[k] == ']' and end test)
  if ((ispre(b, "ldr\tr") || ispre(b, "str\tr")) && b[5] >= '0' && b[5] <= '3'
      && ispre(b + 6, ", [r7, #") && *v == ']' && (v[1] == '\n' || v[1] == 0))
    *plain = 1;
  return 1;
}
int pm_slotix(int off) {
  int v;
  v = (off & -4) / 4 + 256;
  if (v < 0 || v > 511) return -1;
  return v;
}
// fp.writes(body): the registers the line writes as the clobber derivation
// reads them (bl writes none it tracks, blx writes r0, pop writes its list,
// everything else writes its first register operand - quirk-for-quirk, with
// str.w included: over-approximate, and a hazard can only ever refuse)
int pm_word(char *b, int n, char *w) {   // the word run at b[n) into w, its len
  int wn;
  wn = 0;
  while ((b[n + wn] >= 'a' && b[n + wn] <= 'z') || (b[n + wn] >= 'A' && b[n + wn] <= 'Z')
         || (b[n + wn] >= '0' && b[n + wn] <= '9')) {
    if (wn < 3) w[wn] = b[n + wn];
    wn = wn + 1;
  }
  if (wn > 3) wn = 3;
  w[wn] = 0;
  return wn;
}
int pm_writes(char *b) {
  char m[16]; char w[4]; char *r;
  int bits; int n; int rg;
  pm_mnem(b, m);
  bits = 0;
  if (!strcmp(m, "bl")) return 0;
  if (!strcmp(m, "blx")) return 1;
  r = b;
  while (*r && *r != '\t' && *r != ' ') r = r + 1;
  while (*r == '\t' || *r == ' ') r = r + 1;
  if (!strcmp(m, "pop")) {
    n = 0;
    while (r[n]) {
      if (r[n] == 'r' || r[n] == 'l' || r[n] == 'p') {
        n = n + pm_word(r, n, w);
        rg = regword(w, strlen(w));
        if (rg > 0 && rg < 15) bits = bits | (1 << rg);
        continue;
      }
      n = n + 1;
    }
    return bits;
  }
  if (!strcmp(m, "push") || !strcmp(m, "cmp") || !strcmp(m, "cmn")
      || !strcmp(m, "str") || !strcmp(m, "strb") || !strcmp(m, "b.w")) return 0;
  if (brcond(m) > -2) return 0;
  if (ispre(m, "it")) return 0;
  n = pm_word(r, 0, w);
  if (r[n] != '\t' && r[n] != ' ' && r[n] != ',') return bits;
  rg = regword(w, n);
  if (rg < 0) return bits;
  if (rg == 13 && ispre(m, "add") && pm_tokin(b, 0, "#4")) return 1 << 13;
  return 1 << rg;
}
// the push/pop-unit scan behind the bracket law (fp._brk_ops for one reg):
// 1 a push {..reg..} unit, 2 a pop {..reg..} unit, 3 the reg named but no
// unit, 0 neither
int pm_brk_op(char *b, int reg) {
  char tok[4]; char *q; char *z;
  if (reg < 10) { tok[0] = 'r'; tok[1] = '0' + reg; tok[2] = 0; }
  else { tok[0] = 'r'; tok[1] = '1'; tok[2] = '0' + reg - 10; tok[3] = 0; }
  if (ispre(b, "push\t{") || ispre(b, "pop\t{")) {
    q = b;
    while (*q && *q != '{') q = q + 1;
    z = q;
    while (*z && *z != '}') z = z + 1;
    if (*z != '}' || (z[1] != '\n' && z[1] != 0)) {   // not the exact unit form
      if (pm_tokin(b, 0, tok)) return 3;
      return 0;
    }
    if (pm_tokin(q + 1, 0, tok)) {  // the list holds the register's word
      if (ispre(b, "push")) return 1;
      return 2;
    }
    return 0;
  }
  if (pm_tokin(b, 0, tok)) return 3;
  return 0;
}
// fp.bracket_ok: every mention of reg sits inside a balanced push {..reg..} ..
// pop {..reg..} unit; an open push, a pop without its push, or a bare mention
// at depth zero all refuse the register (the syscall brackets balance and ride)
int pm_bracket_ok(int ws, int we, int reg) {
  int i; int dep; int ok; int op;
  dep = 0; ok = 1; i = ws;
  while (i < we) {
    if (lkind[i] != L_DIR && lkind[i] != L_DAT && lkind[i] != L_LAB) {
      op = pm_brk_op(pm_body(i), reg);
      if (op == 1) dep = dep + 1;
      else if (op == 2) { dep = dep - 1; if (dep < 0) ok = 0; }
      else if (op == 3 && dep == 0) ok = 0;
    }
    i = i + 1;
  }
  return ok && dep == 0;
}
int pm_stray_bracket(int ws, int we, int reg) {   // an unbalanced reg unit?
  int i; int dep; int op;
  dep = 0; i = ws;
  while (i < we) {
    op = pm_brk_op(pm_body(i), reg);
    if (op == 1) dep = dep + 1;
    else if (op == 2) { dep = dep - 1; if (dep < 0) return 1; }
    i = i + 1;
  }
  return dep != 0;
}
int pm_names_reg(int ws, int we, int reg) {
  int i;
  i = ws;
  while (i < we) {
    if (lkind[i] != L_DIR && lkind[i] != L_DAT && lkind[i] != L_LAB
        && pm_brk_op(pm_body(i), reg) != 0) return 1;
    i = i + 1;
  }
  return 0;
}
// fp.iscallk over the line kinds: bl and blx call (blx r8's syscall leg does
// not), and a bx - barred, never emitted - counts as one if it appears
int pm_iscall(int i) {
  if (lkind[i] != L_BAR) return 0;
  if (lcond[i] == 3) return 1;
  return lcond[i] == 1 && !ispre(pm_body(i), "blx\tr8");
}
// the name a named bl calls (body after "bl\t") into nm; 0 for other lines.
// Names longer than PM_WNS are cut: a cut-name collision merges two callees'
// closures, which can only add hazards - the conservative side
int pm_blname(int i, char *nm) {
  char *b; int e;
  if (lkind[i] != L_BAR || lcond[i] != 1) return 0;
  b = pm_body(i);
  if (!ispre(b, "bl\t")) return 0;
  b = b + 3;
  e = 0;
  while (b[e] && b[e] != '\n' && b[e] != '\t' && b[e] != ' ') {
    if (e < PM_WNS - 1) nm[e] = b[e];
    e = e + 1;
  }
  if (e > PM_WNS - 1) e = PM_WNS - 1;
  nm[e] = 0;
  return 1;
}
// fp.own_writes: the pool registers some line writes and the bracket law
// cannot vouchsafe (the scanner's unpreserved r5/r6 writes live here)
int pm_ownwin(int ws, int we) {
  int i; int bits; int r; int m;
  bits = 0; i = ws;
  while (i < we) {
    if (lkind[i] != L_DIR && lkind[i] != L_DAT && lkind[i] != L_LAB)
      bits = bits | pm_writes(pm_body(i));
    i = i + 1;
  }
  m = 0;
  r = 4;
  while (r < 12) {
    if ((bits & (1 << r)) && !pm_bracket_ok(ws, we, r)) m = m | (1 << r);
    r = r + 1;
  }
  return m & pm_poolmask;
}
// the window named nm (main never: fp.callee_closures' defs skip it)
int pm_callee(int w, char *nm) {
  int p;
  p = 1;
  while (p <= nwin) {
    if (p != w && !wmain[p] && pm_wname[p * PM_WNS]
        && !strcmp(nm, pm_wname + p * PM_WNS)) return p;
    p = p + 1;
  }
  return -1;
}
// the window's variant-C pool (fp.analyze_fn's poolC): avail B minus the
// hazes of the window's call targets
int pm_avail;                  // pool registers the window's own text leaves free
int pm_haz;                    // pool registers a callee may write unpreserved
int pm_poolwin(int w) {
  int p; int r; int a; int i; int haz; int t;
  char nm[PM_WNS];
  a = 0;
  p = 0;
  while (p < PM_POOL) {
    r = pm_pool[p];
    if (!pm_names_reg(pm_ws[w], pm_we[w], r)) a = a | (1 << r);
    else if (r == 4 && !pm_stray_bracket(pm_ws[w], pm_we[w], 4)
             && pm_bracket_ok(pm_ws[w], pm_we[w], 4)) a = a | (1 << r);
    p = p + 1;
  }
  haz = 0;
  i = pm_ws[w];
  while (i < pm_we[w]) {
    if (pm_blname(i, nm)) {
      t = pm_callee(w, nm);
      if (t >= 0) haz = haz | (pm_clos[t] & pm_poolmask);
      else haz = haz | 96;                  // unresolved: r5 and r6 scratch
    }
    i = i + 1;
  }
  pm_avail = a; pm_haz = haz;               // both halves, for pm_weights
  return a & ~haz;
}
// fp.cl_reach mirrored verbatim (regs.c:996) over window w's [s, e]: does
// control flow get from line s to line e? Labels walk past; a target inside
// (s, e] or at-or-before s reaches; the epilogue pop ends the walk; cc's
// quirk - falling THROUGH an unconditional b - stays. A peep-demoted branch
// (L_INS spelling b<cc>.w kL) is a branch: the probe re-classifies the final
// text from its words and sees it as one
int pm_reach(int w, int s, int e) {
  int i; int t; int br;
  if (e <= s) return 1;
  i = s + 1;
  while (i < pm_we[w] && i <= e) {
    br = 0;
    if (lkind[i] == L_BR) br = 1;
    else if (lkind[i] == L_INS && bra_ins(i)) br = 1;
    if (br) {
      if (llab[i] < 0) return 1;            // a branch off no decodable kL
      t = labat(llab[i]);
      if (t < 0 || lwin[t] != w) return 1;  // target outside this window
      if (t <= e && t > i) return 1;
      if (t < i && t <= s) return 1;
      if (lkind[i] == L_BR && lcond[i] < 0) { i = i + 1; continue; }
    }
    if (lkind[i] == L_BAR && lcond[i] == 2) return 0;
    i = i + 1;
  }
  return i > e;
}
// fp.calllive over window w's references to slot n: a LOAD that a call can
// lie between it and its last STORE (or an earlier reference's) makes the
// slot live across that call, and a value that is dead at every call it
// spans gets no register (constraint 6's economy)
int pm_calllive(int w, int n) {
  int i; int j; int off; int plain; int k; int c;
  if (!pm_hcall[w]) return 1;               // call-free: exempt wholesale
  if (pm_hunk[w]) return 1;                 // an unknown form might be a call
  j = pm_ws[w];
  i = pm_ws[w];
  while (i < pm_we[w]) {
    k = pm_r7ref(i, &off, &plain);
    if (k == 2) return 1;                   // promote bails anyway
    if (k == 1 && pm_slotix(off) == n) {
      if (*pm_body(i) == 's') j = i;
      else if (pm_reach(w, j, i)) {
        c = j + 1;
        while (c <= i) { if (pm_iscall(c)) return 1; c = c + 1; }
      }
    }
    i = i + 1;
  }
  return 0;
}
int *pm_sw; int *pm_sf; int *pm_sreg;       // per-window scratch: weights (-1
                               // killed, -2-k selected), first refs, slot to
                               // channel register (-1: not selected)
int *pm_selreg; int *pm_bme; int *pm_np;    // selected k to register, the
                               // entry-load anchor line, the window's npro
// the window's law 1 + law 5 walk and the cc selection loop: the flagged
// slots weigh, the materialised shapes kill, law 6b and calllive refuse, and
// the top npro slots in pool order take the registers. Returns npro (0: the
// window keeps its frame slots)
int pm_weights(int w, int *anch) {
  int i; int k; int off; int plain; int n; int x; int dep; int t; int r;
  int m; int npro; int best; int bw; int wt; int cnt; int pool;
  int wild; int used; int npar;
  i = 0;
  while (i < 512) { pm_sw[i] = 0; pm_sf[i] = 0; pm_sreg[i] = -1; i = i + 1; }
  i = pm_ws[w];
  while (i <= pm_we[w] && i < nlines + 4) { pm_pdep[i] = 0; i = i + 1; }
  // Loop regions (phase 29). A loop is its head label t plus the LAST branch
  // back to t: pm_lend[t] holds that line. Counting one level per head, not
  // per branch, keeps a loop whose if/else arms each jump back to the head
  // (or that holds a continue) at its real depth; one level per branch
  // priced such a cold loop 8 times over a hot one.
  wild = 0;
  i = pm_ws[w];
  while (i < pm_we[w]) { pm_lend[i] = -1; i = i + 1; }
  i = pm_ws[w];
  while (i < pm_we[w]) {
    if (lkind[i] == L_BR || (lkind[i] == L_INS && bra_ins(i))) {
      if (llab[i] < 0) wild = 1;            // a branch nobody can follow
      else {
        t = labat(llab[i]);
        if (t < pm_ws[w] || t >= pm_we[w]) wild = 1;   // leaves the window
        else if (t < i) pm_lend[t] = i;     // ascending walk: the last wins
      }
    }
    i = i + 1;
  }
  i = pm_ws[w];
  while (i < pm_we[w]) {
    if (pm_lend[i] >= 0) {
      pm_pdep[i] = pm_pdep[i] + 1;
      pm_pdep[pm_lend[i] + 1] = pm_pdep[pm_lend[i] + 1] - 1;
    }
    i = i + 1;
  }
  i = pm_ws[w] + 1;
  while (i < pm_we[w]) { pm_pdep[i] = pm_pdep[i] + pm_pdep[i - 1]; i = i + 1; }
  i = 0;
  while (i < 512) { pm_lo[i] = -1; pm_hi[i] = -1; pm_cfree[i] = 0; i = i + 1; }
  i = pm_ws[w];
  while (i < pm_we[w]) {
    k = pm_r7ref(i, &off, &plain);
    if (k == 2) return 0;                   // cc returns: all or nothing
    if (k == 1) {
      n = pm_slotix(off);
      if (n >= 0 && pm_sw[n] >= 0 && prom_flag(w, off)) {
        if (!plain || (off & 3) || off == 0 || off == 4) pm_sw[n] = -1;
        else {
          wt = 1;
          dep = pm_pdep[i];
          while (dep > 0 && wt < 100000) { wt = wt * 8; dep = dep - 1; }
          pm_sw[n] = pm_sw[n] + wt;
          if (!pm_sf[n]) pm_sf[n] = *pm_body(i);
          if (pm_lo[n] < 0) pm_lo[n] = i;
          pm_hi[n] = i;
        }
      }
    }
    i = i + 1;
  }
  // Spans (phase 29). A slot's span starts as first reference to last
  // reference and grows over every loop region it touches, until none is
  // left half inside. After that no branch crosses a span edge backward, so
  // control enters the span from above, leaves below and never comes back:
  // outside its span the slot's value is never read again. Two things follow.
  //   - A span with no call in it holds a value that is never live across a
  //     call. Such a slot may take a register a callee writes unpreserved
  //     (pm_haz), and needs no calllive witness (that economy guards the
  //     callee-saved registers only).
  //   - Two slots whose spans do not overlap may share one register.
  // Parameters span the whole window (their value arrives at the entry load).
  // A window with a branch nobody can follow gets whole-window spans, which
  // switches both off.
  i = 0;
  while (i < 512) {
    if (pm_sw[i] > 0) {
      if (wild || i >= 258) { pm_lo[i] = pm_ws[w]; pm_hi[i] = pm_we[w] - 1; }
      else {
        m = 1;
        while (m) {
          m = 0;
          t = pm_ws[w];
          while (t < pm_we[w]) {
            if (pm_lend[t] >= 0 && t <= pm_hi[i] && pm_lend[t] >= pm_lo[i]
                && (t < pm_lo[i] || pm_lend[t] > pm_hi[i])) {
              if (t < pm_lo[i]) pm_lo[i] = t;
              if (pm_lend[t] > pm_hi[i]) pm_hi[i] = pm_lend[t];
              m = 1;
            }
            t = t + 1;
          }
        }
      }
      pm_cfree[i] = 1;
      t = pm_lo[i];
      while (t <= pm_hi[i]) { if (pm_iscall(t)) pm_cfree[i] = 0; t = t + 1; }
    }
    i = i + 1;
  }
  pool = pm_poolwin(w);
  used = 0; npar = 0; cnt = 0;
  while (cnt < 512) {                       // every slot gets one look at most
    best = -1; bw = 0; i = 0;               // the cc scan: ascending, strict >,
    while (i < 512) {                       // ties to the low slot
      wt = pm_sw[i];
      if (wt > 0) {
        if (i >= 258) wt = wt - 1;          // a parameter costs the entry load
        if (wt > 0 && (i - 256) * 4 < 0 && pm_sf[i] == 'l') wt = 0;   // 6b
        // The calllive economy stays for a slot whose span holds a call: it
        // would take a callee-saved register, and a value dead at every call
        // wastes one. A rule-19 cursor and a call-free span are exempt.
        if (wt > 0 && !pm_cfree[i] && !pm_calllive(w, i)
            && !prom_cursor(w, (i - 256) * 4)) wt = 0;
        if (wt <= 0) pm_sw[i] = 0;          // out for good, do not ask again
      }
      if (wt > bw) { bw = wt; best = i; }
      i = i + 1;
    }
    if (best < 0) break;
    cnt = cnt + 1;
    pm_sw[best] = -2;                       // looked at, whatever the answer
    if (best >= 258 && npar >= 5) continue; // the entry-load table holds five
    m = pool;                               // the registers this slot may take
    if (pm_cfree[best]) m = pm_avail;
    i = 0;
    while (i < 512) {                       // minus those a chosen slot holds
      if (pm_sreg[i] >= 0 && pm_lo[i] <= pm_hi[best] && pm_lo[best] <= pm_hi[i])
        m = m & ~(1 << pm_sreg[i]);         // while this one is alive
      i = i + 1;
    }
    r = -1;
    if (pm_cfree[best]) {                   // a call-free slot takes a callee-
      x = 0;                                // written register first and leaves
      while (x < PM_POOL && r < 0) {        // the preserved ones to the others
        if ((m & pm_haz) & (1 << pm_pool[x])) r = pm_pool[x];
        x = x + 1;
      }
    }
    x = 0;
    while (x < PM_POOL && r < 0) {          // then a register already in the
      if ((m & used) & (1 << pm_pool[x])) r = pm_pool[x];   // save list (free)
      x = x + 1;
    }
    x = 0;
    while (x < PM_POOL && r < 0) {
      if (m & (1 << pm_pool[x])) r = pm_pool[x];
      x = x + 1;
    }
    if (r < 0) continue;                    // every register is busy here
    pm_sreg[best] = r;
    used = used | (1 << r);
    if (best >= 258) npar = npar + 1;
  }
  npro = 0;                                 // the save list: the registers in
  x = 0;                                    // use, in pool order
  while (x < PM_POOL) {
    if (used & (1 << pm_pool[x])) { pm_selreg[npro] = pm_pool[x]; npro = npro + 1; }
    x = x + 1;
  }
  if (!npro) return 0;
  // the entry loads need the mov r7, sp anchor (cc's phold); cc's promote
  // declines the function wholesale without its hold area, and so do we
  *anch = -1;
  i = pm_ws[w];
  while (i < pm_we[w]) {
    if (lkind[i] == L_INS && pm_isbody(i, "mov\tr7, sp")) { *anch = i; break; }
    i = i + 1;
  }
  if (*anch < 0) return 0;
  // cc's hold area sits between the frame setup and the first body line:
  // walk the anchor past the imm2/sub.w reservation trio (kiln's prologue
  // always spells all three, emit.c:102; a window in no trio shape keeps
  // the mov r7, sp line as its point - the loads read only r7 above)
  i = *anch + 1;
  while (i < pm_we[w] && lwin[i] == w && lkind[i] == L_INS
         && (preins(i, "movw\tr1, #") || preins(i, "movt\tr1, #")
             || isins(i, "sub.w\tsp, sp, r1"))) { *anch = i; i = i + 1; }
  // the rewrite room, checked whole-window so a pset never fails half a
  // window apart: every rewrite line can grow to ~40 bytes over the capture
  m = 40 * (pm_we[w] - pm_ws[w]) + 32 * 12;
  if (!space(m)) return 0;
  return npro;
}
// cc's reglist: "{r4, r5, r6, r7, r10, lr}" with the quirk that prints r7
// after the first three channel registers (see the section comment: the
// number-symmetric push/pop makes the print order size-safe)
int pm_reglist(char *last, int npro) {
  int k;
  k = 0;
  while (k < npro && k < 3) { pm_apreg(pm_selreg[k]); ap(", "); k = k + 1; }
  ap("r7, ");
  k = 3;
  while (k < npro) { pm_apreg(pm_selreg[k]); ap(", "); k = k + 1; }
  ap(last); ap("}\n"); endl();
  return 0;
}
// the rewrites for window w (scratch still loaded from pm_weights): reads to
// mov, writes from mov, the sh shift of every other above-r7 literal, the
// grown save list, and the entry-load records for the rebuild
int pm_apply(int w, int anch, int sh, int npro) {
  int i; int k; int off; int plain; int n; char *t;
  i = pm_ws[w];
  while (i < pm_we[w]) {
    k = pm_r7ref(i, &off, &plain);
    if (k == 1) {
      n = pm_slotix(off);
      if (n >= 0 && pm_sreg[n] >= 0 && plain) {
        t = pm_body(i);                     // plain: the value register is t[5]
        pset(i);
        ap("\tmov\t");
        if (*t == 'l') {
          lpool[lppos] = 'r'; lpool[lppos + 1] = t[5]; lppos = lppos + 2;
          ap(", "); pm_apreg(pm_sreg[n]);
        }
        else {
          pm_apreg(pm_sreg[n]);
          lpool[lppos] = ','; lpool[lppos + 1] = ' ';
          lpool[lppos + 2] = 'r'; lpool[lppos + 3] = t[5]; lppos = lppos + 4;
        }
        ap("\n"); endl();
      }
      else if (off > 4) {                   // cc's r7shift: literal plus sh
        t = lpool + ltext[i];
        pset(i);
        while (strncmp(t, "r7, #", 5)) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
        ap("r7, #"); apnum(off + sh);
        t = t + 5;
        while (*t >= '0' && *t <= '9') t = t + 1;
        while (*t) { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
        endl();
      }
    }
    else if (pm_isbody(i, "push\t{r7, lr}")) {
      pset(i); ap("\tpush\t{"); pm_reglist("lr", npro);
    }
    else if (pm_isbody(i, "pop\t{r7, pc}")) {
      // the epilogue pop is an L_BAR line: isins would never see it, and a
      // grown push with an ungrown pop returns into garbage
      pset(i); ap("\tpop\t{"); pm_reglist("pc", npro);
    }
    i = i + 1;
  }
  // the promoted parameters: one entry load each after the anchor, ascending
  // slot (cc's hold-area loop); the rebuild materializes them
  i = 258;
  while (i < 512) {
    if (pm_sreg[i] >= 0) {
      pm_iena[anch] = pm_iena[anch] + 1;
      pm_ienr[anch * 5 + pm_iena[anch] - 1] = pm_sreg[i];
      pm_ieno[anch * 5 + pm_iena[anch] - 1] = (i - 256) * 4 + sh;
      pm_nent = pm_nent + 1;
    }
    i = i + 1;
  }
  return 1;
}
// the pass (speed face, rule id 14): reattr folded every attested slot into
// plain [r7, #off] form, promote pays the hot ones into callee-saved
// registers. Every window is analyzed and the closure fixed before ANY
// window rewrites (a rewrite would feed another window's own-writes law)
int promote_pass() {
  int i; int j; int w; int n; int k; int anch; int sh;
  int *nk; int *nt; int *nl; int *nc; int *nw;
  char nm[PM_WNS];
  // 1. compact away the deleted lines (a deleted anchor must not kill the
  // slot whose idiom reattr folded), and rebuild labline over the survivors
  n = 0; i = 0;
  while (i < nlines) { if (lkind[i] != L_DEL) n = n + 1; i = i + 1; }
  if (n < nlines) {
    lcap = n + 66;                         // keep the late loop pass's insert room
    nk = (int *)domalloc(lcap * 4); nt = (int *)domalloc(lcap * 4);
    nl = (int *)domalloc(lcap * 4); nc = (int *)domalloc(lcap * 4);
    nw = (int *)domalloc(lcap * 4);
    j = 0; i = 0;
    while (i < nlines) {
      if (lkind[i] != L_DEL) {
        nk[j] = lkind[i]; nt[j] = ltext[i]; nl[j] = llab[i]; nc[j] = lcond[i];
        nw[j] = lwin[i]; j = j + 1;
      }
      i = i + 1;
    }
    lkind = nk; ltext = nt; llab = nl; lcond = nc; lwin = nw; nlines = n;
    i = 0;
    while (i < maxlab + 2) { labline[i] = -1; i = i + 1; }
    i = 0;
    while (i < nlines) {
      if (lkind[i] == L_LAB && llab[i] >= 0) labline[llab[i]] = i;
      i = i + 1;
    }
  }
  // 2. the tables
  pm_ws = (int *)domalloc((nwin + 2) * 4); pm_we = (int *)domalloc((nwin + 2) * 4);
  pm_own = (int *)domalloc((nwin + 2) * 4); pm_clos = (int *)domalloc((nwin + 2) * 4);
  pm_hcall = (int *)domalloc((nwin + 2) * 4); pm_hunk = (int *)domalloc((nwin + 2) * 4);
  pm_bme = (int *)domalloc((nwin + 2) * 4); pm_np = (int *)domalloc((nwin + 2) * 4);
  pm_wname = bl_wname;
  pm_pdep = (int *)domalloc((nlines + 4) * 4);
  pm_lend = (int *)domalloc((nlines + 4) * 4);
  pm_lo = (int *)domalloc(512 * 4); pm_hi = (int *)domalloc(512 * 4);
  pm_cfree = (int *)domalloc(512 * 4);
  pm_sw = (int *)domalloc(512 * 4); pm_sf = (int *)domalloc(512 * 4);
  pm_sreg = (int *)domalloc(512 * 4); pm_selreg = (int *)domalloc(5 * 4);
  pm_iena = (int *)domalloc((nlines + 2) * 4);
  pm_ienr = (int *)domalloc((nlines + 2) * 5 * 4);
  pm_ieno = (int *)domalloc((nlines + 2) * 5 * 4);
  pm_nent = 0;
  pm_poolmask = 0;
  k = 0;
  while (k < PM_POOL) { pm_poolmask = pm_poolmask | (1 << pm_pool[k]); k = k + 1; }
  w = 0;
  while (w < nwin + 2) {
    pm_ws[w] = -1; pm_we[w] = 0; pm_own[w] = 0; pm_clos[w] = 0;
    pm_hcall[w] = 0; pm_hunk[w] = 0; pm_bme[w] = -1; pm_np[w] = 0;
    w = w + 1;
  }
  i = 0;
  while (i < nlines + 2) { pm_iena[i] = 0; i = i + 1; }
  i = 0;
  while (i < nlines) {                      // window ranges, barriers, unknowns
    w = lwin[i];
    if (w > 0 && w <= nwin) {
      if (pm_ws[w] < 0) pm_ws[w] = i;
      pm_we[w] = i + 1;
      if (pm_iscall(i)) pm_hcall[w] = 1;
      if (lkind[i] == L_UNK || (lkind[i] == L_BAR && lcond[i] == 3)) pm_hunk[w] = 1;
    }
    i = i + 1;
  }
  // 3. own-writes and the bl-closure fixpoint over pristine text (fp's
  // callee_closures: 32 rounds over the graph, no change no further)
  w = 1;
  while (w <= nwin) {
    pm_own[w] = pm_ownwin(pm_ws[w], pm_we[w]);
    pm_clos[w] = pm_own[w];
    w = w + 1;
  }
  while (1) {                         // monotone bits: stop only at a fixed point
    k = 0;
    w = 1;
    while (w <= nwin) {
      i = pm_ws[w];
      while (i < pm_we[w]) {
        if (pm_blname(i, nm)) {
          j = pm_callee(w, nm);
          if (j >= 0 && (pm_clos[j] & ~pm_clos[w] & pm_poolmask)) {
            pm_clos[w] = pm_clos[w] | pm_clos[j];
            k = 1;
          }
        }
        i = i + 1;
      }
      w = w + 1;
    }
    if (!k) break;
  }
  // 4. per window: weigh, select, rewrite (the laws read window w's own
  // pristine lines; the rewrites that follow touch only w's text)
  w = 1;
  while (w <= nwin) {
    if (pm_ws[w] >= 0) {
      n = pm_weights(w, &anch);
      if (n) {
        pm_bme[w] = anch; pm_np[w] = n;
        sh = 4 * n;
#ifdef KOPT_TRACE
        fprintf(stderr, "KOPTSEL %d %d %d\n", w, n, sh);
        {
          int s2;
          s2 = 0;
          while (s2 < 512) {
            if (pm_sreg[s2] >= 0)
              fprintf(stderr, "KOPTSLOT %d %d %d %d\n", w, s2, (s2 - 256) * 4, pm_sreg[s2]);
            s2 = s2 + 1;
          }
        }
#endif
        pm_apply(w, anch, sh, n);
      }
    }
    w = w + 1;
  }
  // 5. materialize the entry loads: new line arrays with the loads spliced
  // in after their anchors, and labline rebuilt once more
  if (!pm_nent) return 0;
  n = nlines + pm_nent;
  lcap = n + 66;                         // the arrays and lcap change together
  nk = (int *)domalloc(lcap * 4); nt = (int *)domalloc(lcap * 4);
  nl = (int *)domalloc(lcap * 4); nc = (int *)domalloc(lcap * 4);
  nw = (int *)domalloc(lcap * 4);
  j = 0; i = 0;
  while (i < nlines) {
    nk[j] = lkind[i]; nt[j] = ltext[i]; nl[j] = llab[i]; nc[j] = lcond[i];
    nw[j] = lwin[i]; j = j + 1;
    k = 0;
    while (k < pm_iena[i]) {                // "\tldr\trP, [r7, #off]\n"
      space(32);
      nt[j] = lppos;
      ap("\tldr\t"); pm_apreg(pm_ienr[i * 5 + k]); ap(", [r7, #");
      apnum(pm_ieno[i * 5 + k]); ap("]\n"); endl();
      nk[j] = L_INS; nl[j] = -1; nc[j] = -1; nw[j] = lwin[i];
      j = j + 1;
      k = k + 1;
    }
    i = i + 1;
  }
  lkind = nk; ltext = nt; llab = nl; lcond = nc; lwin = nw; nlines = j;
  i = 0;
  while (i < maxlab + 2) { labline[i] = -1; i = i + 1; }
  i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] >= 0) labline[llab[i]] = i;
    i = i + 1;
  }
  return pm_nent;
}

// the whole captured .s text (text, len - no NUL guaranteed), its optimized
// text out, optolen its length: emit.c writes [answer, answer + optolen) to
// the fd. The answer is the built lines' texts concatenated with the L_DEL
// marks skipped: while no rule rewrites that is the captured bytes exactly
// (the round-trip law), and once rules fire it is the capture with exactly
// the folds' deletions, rewrites and branch retargets applied - every other
// byte as emit.c wrote it.
// ------------------------------------------------------------------ phase 33
// Rule 31: tor9 for every scratch register. "addw rX, r9, #N" then a load or
// store through [rX] becomes the direct [r9, #N] access when rX is the loaded
// register itself or is dead after. tor9 (rule 8) only knows r0 and asks
// dead(), which stops at the first label; this one runs in the tidy sweep.
int tidy_r9(int a) {
  int b; int off; int sz; char *t; int n; int m; int rd; int rx; int ld; char nm[4];
  if (!lwin[a] || !space(80)) return 0;
  t = lpool + ltext[a] + 6;                    // past "\taddw\t"
  n = 0; while (idchar(t[n])) n = n + 1;
  rx = regword(t, n);
  if (rx < 0 || (rx > 3 && rx != 12)) return 0;
  t = t + n;
  if (!ispre(t, ", r9, #")) return 0;
  t = t + 7; off = 0; n = 0;
  while (t[n] >= '0' && t[n] <= '9') { off = off * 10 + (t[n] - '0'); n = n + 1; if (n > 5) return 0; }
  if (!n || t[n] != '\n') return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a] || lkind[b] != L_INS) return 0;
  ld = 0;
  if (preins(b, "ldr\t")) { sz = 4; ld = 1; }
  else if (preins(b, "str\t")) sz = 4;
  else if (preins(b, "ldrb\t")) { sz = 1; ld = 1; }
  else if (preins(b, "strb\t")) sz = 1;
  else return 0;
  t = lpool + ltext[b] + 1;
  m = 0; while (t[m] != '\t') m = m + 1;
  t = t + m + 1;
  n = 0; while (idchar(t[n])) n = n + 1;
  rd = regword(t, n);
  if (rd < 0 || rd > 12) return 0;
  t = t + n;
  hp_regname(rx, nm);
  if (!ispre(t, ", [") || !ispre(t + 3, nm)) return 0;
  n = 0; while (nm[n]) n = n + 1;
  if (strcmp(t + 3 + n, "]\n")) return 0;
  if (!ld && rd == rx) return 0;               // str rX, [rX] stores the address itself
  if (sz == 1) { if (off > 255) return 0; }
  else { if (off > 4092 || off % 4) return 0; }
  if (!(ld && rd == rx) && !xdead(rx, nx(b))) return 0;
  t = lpool + ltext[b];
  n = 0; while (t[n] != '[') n = n + 1;        // keep "\tmn\trd, "
  pset(b);
  m = 0;
  while (m < n) { lpool[lppos] = t[m]; lppos = lppos + 1; m = m + 1; }
  ap("[r9, #"); apnum(off); ap("]\n"); endl();
  pdel(a);
  return 1;
}
// ------------------------------------------------------------------ phase 34
// Rule 35: rule 31 for an address read more than once. "addw rX, r9, #N" then
// up to four loads or stores through [rX] or [rX, #K] (a buf's length and
// data words, mostly) become direct [r9, #N+K] accesses. The walk passes
// bounds checks whose trap does not read rX and labels nobody lands on, and
// ends where rX is written again or is dead.
// Speed face only: one instruction less, but the wide [r9, #N] forms make it
// no smaller with two accesses and bigger with three.
int r9m_acc(int b, int rx, int *pk, int *psz, int *prd) {
  char *t; int n; int m; int k; int ld; char nm[4];
  ld = 0;
  if (preins(b, "ldr\t")) { *psz = 4; ld = 1; }
  else if (preins(b, "str\t")) *psz = 4;
  else if (preins(b, "ldrb\t")) { *psz = 1; ld = 1; }
  else if (preins(b, "strb\t")) *psz = 1;
  else return 0;
  t = lpool + ltext[b] + 1;
  m = 0; while (t[m] != '\t') m = m + 1;
  t = t + m + 1;
  n = 0; while (idchar(t[n])) n = n + 1;
  *prd = regword(t, n);
  if (*prd < 0 || *prd > 12) return 0;
  t = t + n;
  hp_regname(rx, nm);
  if (!ispre(t, ", [") || !ispre(t + 3, nm)) return 0;
  n = 0; while (nm[n]) n = n + 1;
  t = t + 3 + n; k = 0;
  if (ispre(t, ", #")) {
    t = t + 3; n = 0;
    while (t[n] >= '0' && t[n] <= '9') { k = k * 10 + (t[n] - '0'); n = n + 1; if (n > 4) return 0; }
    if (!n) return 0;
    t = t + n;
  }
  if (strcmp(t, "]\n")) return 0;
  if (!ld && *prd == rx) return 0;
  *pk = k;
  return 1 + ld;                               // 1 a store, 2 a load
}
int tidy_r9m(int a) {
  int j; int w; int off; int n; int rx; int cnt; int steps; int done; int stop; int k; int sz; int rd; int v; int m;
  int al[4]; int ao[4]; char *t;
  w = lwin[a]; if (!w) return 0;
  t = lpool + ltext[a] + 6;                    // past "\taddw\t"
  n = 0; while (idchar(t[n])) n = n + 1;
  rx = regword(t, n);
  if (rx < 0 || (rx > 3 && rx != 12)) return 0;
  t = t + n;
  if (!ispre(t, ", r9, #")) return 0;
  t = t + 7; off = 0; n = 0;
  while (t[n] >= '0' && t[n] <= '9') { off = off * 10 + (t[n] - '0'); n = n + 1; if (n > 5) return 0; }
  if (!n || t[n] != '\n') return 0;
  j = nx(a); cnt = 0; steps = 0; done = 0; stop = -1;
  while (1) {
    if (j >= nlines || lwin[j] != w) return 0;
    if (isbr(j) && lcond[j] >= 0) {
      k = labat(llab[j]);
      if (k < 0 || lwin[k] != w || !xdead(rx, k)) return 0;
      j = nx(j);
      continue;
    }
    if (lkind[j] == L_LAB && lab_unref(j)) { j = nx(j); continue; }
    if (lkind[j] != L_INS || bra_ins(j)) { stop = j; break; }
    v = r9m_acc(j, rx, &k, &sz, &rd);
    if (v) {
      k = off + k;
      if (sz == 1) { if (k > 255) return 0; }
      else { if (k > 4092 || k % 4) return 0; }
      if (cnt == 4) return 0;
      al[cnt] = j; ao[cnt] = k; cnt = cnt + 1;
      if (v == 2 && rd == rx) { done = 1; break; }
    }
    else {
      opinfo(j);
      if (opkind != 0) { stop = j; break; }
      if (opmask & (1 << rx)) return 0;        // read some other way: the address is needed
      if (oprd == rx) { done = 1; break; }
    }
    steps = steps + 1;
    if (steps > 12) { stop = nx(j); break; }
    j = nx(j);
  }
  if (cnt < 2) return 0;                       // one access is rule 31's
  if (!done && !xdead(rx, stop)) return 0;
  if (!space(80 * cnt)) return 0;
  k = 0;
  while (k < cnt) {
    j = al[k];
    t = lpool + ltext[j];
    n = 0; while (t[n] != '[') n = n + 1;      // keep "\tmn\trd, "
    pset(j);
    m = 0;
    while (m < n) { lpool[lppos] = t[m]; lppos = lppos + 1; m = m + 1; }
    ap("[r9, #"); apnum(ao[k]); ap("]\n"); endl();
    k = k + 1;
  }
  pdel(a);
  return 1;
}
// Rule 36, speed face: the copy in front of a bounds check. "mov r0, r5 ;
// cmp r0, #6 ; bhs trap ; ... r0 ..." keeps its copy under rule 22 because
// the trap block prints the failing index from r0. Here the check branches to
// a relay instead, "kLrN: mov r0, r5 ; b trap", set down after the function's
// last line, and the hot path reads r5 direct. One relay serves every check
// of the function with the same trap and the same pair of registers. It
// costs a few bytes a relay, so -Os leaves it alone. It runs after the size
// pass: a relayed branch names a label with no line of its own (llab -1).
// xdead follows it through relay_of (the relay reads rs, writes rd, then goes
// to the trap); the older walks answer "unknown", and the loop turn refuses a
// label it cannot find.
int relay_get(int lab, int rs, int rd, int w) {
  int i;
  i = 0;
  while (i < nrelay) {
    if (rl_lab[i] == lab && rl_rs[i] == rs && rl_rd[i] == rd && rl_win[i] == w) return i;
    i = i + 1;
  }
  if (nrelay == 160 || !space(2048 + 64 * (nrelay + 1))) return -1;
  rl_lab[i] = lab; rl_rs[i] = rs; rl_rd[i] = rd; rl_win[i] = w;
  nrelay = nrelay + 1;
  return i;
}
int relay_pass() {
  int i; int e; int k; int w; int old; int n; char nm[4];
  nrelay = 0; relay_on = 1;
  i = 0;
  while (i < nlines) {
    if (lkind[i] == L_INS && lwin[i] && preins(i, "mov\tr")) {
#ifdef KOPT_TRACE
      if (tidy_copy(i)) fprintf(stderr, "KOPTFIRE 36 %d\n", i);
#else
      tidy_copy(i);
#endif
    }
    i = i + 1;
  }
  relay_on = 0;
  k = 0;
  while (k < nrelay) {                         // relays come in window order: one splice a window
    w = rl_win[k];
    e = 0;
    while (e < nlines && lwin[e] != w) e = e + 1;
    e = e + 1;                                 // past the .global line that opens the window:
    while (e < nlines && (lkind[e] == L_DEL || (lwin[e] == w && lkind[e] != L_DIR && lkind[e] != L_DAT))) e = e + 1;
    n = 0;                                     // the next function's head or the .data line
    if (e >= nlines) { e = nlines - 1; while (lkind[e] == L_DEL) e = e - 1; n = 1; }
    old = ltext[e];
    ltext[e] = lppos;                          // the line keeps its kind: text in front only
    if (n) ap(lpool + old);                    // (no line follows: behind the last one)
    while (k < nrelay && rl_win[k] == w) {
      ap("kLr"); apnum(k); ap(":\n\tmov\t");
      hp_regname(rl_rd[k], nm); ap(nm); ap(", "); hp_regname(rl_rs[k], nm); ap(nm);
      ap("\n\tb.w\tkL"); apnum(rl_lab[k]); ap("\n");
      k = k + 1;
    }
    if (!n) ap(lpool + old);
    endl();
  }
  return nrelay;
}
// ------------------------------------------------------------------ phase 35
// Rule 37: the bounds check a counting loop makes needless. The shape:
//
//     movs rP, #v            the only way in (v >= 0)
//   H:
//     cmp  rP, #C
//     bge  out
//     ...                    nothing here writes rP
//     adds rP, rP, #1
//     b    H                 the only branch to H
//
// Inside, rP runs from v up and is below C (signed, and never negative), so
// "cmp rP, #K ; bhs trap" with K >= C can never trap and both lines go. The
// same check on a copy ("mov r0, rP ; cmp r0, #K ; bhs trap") goes too; rule
// 22 then takes the copy in the sweep that follows. Refused when any line
// of the function cannot be read, when a branch from outside lands inside
// the loop, or when a line inside names rP with a writeback.
int rg_cond(int i, int c0, int c1) {
  return isbr(i) && lcond[i] >= 0 && ccchr(lcond[i], 0) == c0 && ccchr(lcond[i], 1) == c1;
}
int range_pass() {
  int h; int a; int c; int e; int b; int j; int rp; int v; int cc; int r2; int k; int w; int ok;
  int refs; int t; int x; int y; int inc; int fired; int rq; int rs; char nm[4]; char pat[32]; char *q;
  fired = 0; h = 0;
  while (h < nlines) {
    w = lwin[h];
    ok = w && lkind[h] == L_LAB && llab[h] >= 0;
    c = -1; e = -1; b = -1; inc = -1; rp = -1; cc = 0;
    if (ok) {
      c = nx(h);
      ok = c < nlines && lwin[c] == w && t18_movimm(c, "cmp", &rp, &cc) && cc >= 1 && rp >= 4 && tidy_low(rp);
    }
    if (ok) { e = nx(c); ok = e < nlines && lwin[e] == w && rg_cond(e, 'g', 'e'); }
    if (ok) {
      a = h - 1; while (a >= 0 && lkind[a] == L_DEL) a = a - 1;
      ok = a >= 0 && lwin[a] == w && (t18_movimm(a, "movs", &r2, &v) || t18_movimm(a, "movw", &r2, &v)) && r2 == rp && v >= 0;
    }
    if (ok) {                                 // one branch to H, the jump back; no line the
      refs = 0; j = 0;                        // pass cannot read anywhere in the function
      while (j < nlines && lwin[j] != w) j = j + 1;
      while (ok && j < nlines && lwin[j] == w) {
        if (lkind[j] == L_UNK) ok = 0;
        else if (isbr(j) && llab[j] == llab[h]) { refs = refs + 1; b = j; }
        j = j + 1;
      }
      if (refs != 1 || b <= e || lcond[b] >= 0) ok = 0;
    }
    if (ok) {
      inc = b - 1; while (inc > e && lkind[inc] == L_DEL) inc = inc - 1;
      hp_regname(rp, nm);
      k = 0; t = 0;                           // (pat is built by hand)
      while ("adds\t"[t]) { pat[k] = "adds\t"[t]; k = k + 1; t = t + 1; }
      t = 0; while (nm[t]) { pat[k] = nm[t]; k = k + 1; t = t + 1; }
      pat[k] = ','; pat[k + 1] = ' '; k = k + 2;
      t = 0; while (nm[t]) { pat[k] = nm[t]; k = k + 1; t = t + 1; }
      pat[k] = ','; pat[k + 1] = ' '; pat[k + 2] = '#'; pat[k + 3] = '1'; pat[k + 4] = 0;
      ok = inc > e && isins(inc, pat);
    }
    if (ok) {                                 // no branch from outside lands inside
      j = 0;
      while (j < nlines && lwin[j] != w) j = j + 1;
      while (ok && j < nlines && lwin[j] == w) {
        if ((j < h || j > b) && isbr(j) && llab[j] >= 0) {
          t = labat(llab[j]);
          if (t > h && t <= b) ok = 0;
        }
        j = j + 1;
      }
    }
    if (ok) {                                 // nothing inside writes rP
      j = nx(e);
      while (ok && j < inc) {
        if (lkind[j] == L_DIR || lkind[j] == L_DAT) ok = 0;
        else if (lkind[j] == L_INS && !bra_ins(j)) {
          opinfo(j);
          if (opkind != 0 && opkind != 3) ok = 0;
          if (oprd == rp) ok = 0;
          if (mnis("pop") || mnis("push")) {
            q = lpool + ltext[j];
            while (*q) { if (q[0] == nm[0] && q[1] == nm[1] && (!nm[2] || q[2] == nm[2]) && !idchar(q[2 + (nm[2] != 0)])) ok = 0; q = q + 1; }
          }
          if (range_word_writeback(j)) ok = 0; // post-index updates rP too
        }
        j = nx(j);
      }
    }
    if (ok) {
      x = nx(e);
      while (x < inc) {
        y = nx(x);
        if (lkind[x] == L_INS && t18_movimm(x, "cmp", &rq, &k) && k >= cc && y < inc && rg_cond(y, 'h', 's')) {
          t = rq == rp;
          if (!t && rq <= 3) {                // the check reads a copy made on the line before
            j = x - 1; while (j > e && lkind[j] == L_DEL) j = j - 1;
            t = j > e && movreg(j, &r2, &rs) && r2 == rq && rs == rp;
          }
          if (t && fdead(nx(y), 0)) {
            pdel(x); pdel(y); fired = fired + 1;
#ifdef KOPT_TRACE
            fprintf(stderr, "KOPTFIRE 37 %d\n", x);
#endif
          }
        }
        x = y;
      }
    }
    h = h + 1;
  }
  return fired;
}
// The last size pass, after the tidy sweep and before the loop turn. Two
// rewrites, both faces:
//   32  the kernel call's stack dance moves into one shared helper. Every
//       syscall site carries "push {r4} ; mov r4, sp ; mov r3, sp ;
//       bic.w r3, r3, #7 ; mov sp, r3" before its blx r8 and "mov sp, r4 ;
//       pop {r4}" after (emit.c's sys_call). The site keeps its argument
//       lines and calls kLsys, which does the same dance around the blx r8.
//       16 bytes off a site, 18 for the helper, once a file. The helper is
//       spliced in front of the .data line (fin_sys = 1 asks opt_pass's
//       caller-side splice below). r3 was scratch at the site already; lr is
//       free because every kiln function saved it in its prologue.
//   33  "movw rX, #n" with rX low, n <= 255 and the flags dead after becomes
//       the two-byte "movs rX, #n".
// The line kinds stay as they were: nothing reads these lines again but the
// loop turn, which copies whole texts.
int fin_sys;
int fin_eq(int i, char *s) {
  if (i >= nlines || lkind[i] == L_DEL) return 0;
  return !strcmp(lpool + ltext[i], s);
}
int fin_stub(int a) {
  int b; int c; int d; int e; int j; int k; int x; int y;
  int r; int v; int r2; int v2;
  // The only emitter shape is the stack dance followed by exactly
  // movs r1, #n ; movs r0, #num ; blx r8.  Keep every line in one live
  // instruction window: a data lookalike or an unrelated call is not a stub.
  if (lkind[a] != L_INS || !lwin[a] || !fin_eq(a, "\tpush\t{r4}\n")) return 0;
  b = nx(a); c = nx(b); d = nx(c); e = nx(d);
  if (b >= nlines || lkind[b] != L_INS || lwin[b] != lwin[a]
      || !fin_eq(b, "\tmov\tr4, sp\n")) return 0;
  if (c >= nlines || lkind[c] != L_INS || lwin[c] != lwin[a]
      || !fin_eq(c, "\tmov\tr3, sp\n")) return 0;
  if (d >= nlines || lkind[d] != L_INS || lwin[d] != lwin[a]
      || !fin_eq(d, "\tbic.w\tr3, r3, #7\n")) return 0;
  if (e >= nlines || lkind[e] != L_INS || lwin[e] != lwin[a]
      || !fin_eq(e, "\tmov\tsp, r3\n")) return 0;
  j = nx(e);
  if (j >= nlines || lkind[j] != L_INS || lwin[j] != lwin[a]
      || !t18_movimm(j, "movs", &r, &v) || r != 1) return 0;
  k = nx(j);
  if (k >= nlines || lkind[k] != L_INS || lwin[k] != lwin[a]
      || !t18_movimm(k, "movs", &r2, &v2) || r2 != 0) return 0;
  j = nx(k);
  if (j >= nlines || lkind[j] != L_BAR || lwin[j] != lwin[a]
      || !fin_eq(j, "\tblx\tr8\n")) return 0;
  x = nx(j); y = nx(x);
  if (x >= nlines || lkind[x] != L_INS || lwin[x] != lwin[a]
      || !fin_eq(x, "\tmov\tsp, r4\n")
      || y >= nlines || lkind[y] != L_INS || lwin[y] != lwin[a]
      || !fin_eq(y, "\tpop\t{r4}\n")) return 0;
  if (!space(600)) return 0;
  k = lkind[j];
  pset(j); ap("\tbl\tkLsys\n"); endl();
  lkind[j] = k;
  pdel(a); pdel(b); pdel(c); pdel(d); pdel(e); pdel(x); pdel(y);
  fin_sys = 1;
  return 1;
}
// The IT-block guard, shared by the fin rules that rewrite a line: an it/ite
// line governs up to four instructions below it, so walk back over that many
// live instruction lines (deleted lines do not count) for the block's opener.
// A label or any other non-instruction line ends the walk - the line sits
// outside the block then. kiln's blocks carry conditional suffixes, so a plain
// instruction can only land inside one on output the emitter should not
// produce; the walk keeps the rules out of it whatever the emitter does.
int fin_it_guard(int a) {
  int p; int n;
  p = a - 1; n = 0;
  while (p >= 0 && n < 4) {
    if (lkind[p] == L_DEL) { p = p - 1; continue; }
    if (lkind[p] != L_INS) break;
    if (ispre(lpool + ltext[p], "\tit")) return 1;
    n = n + 1;
    p = p - 1;
  }
  return 0;
}
int fin_movs(int a) {
  int r; int v; int b; int r2; int v2;
  if (lkind[a] != L_INS || !lwin[a] || !space(600)) return 0;
  if (!t18_movimm(a, "movw", &r, &v) || r > 7 || v < 0 || v > 255) return 0;
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a]) return 0;
  if (t18_movimm(b, "movt", &r2, &v2)) return 0;
  if (fin_it_guard(a)) return 0;   // inside an IT block
  if (!fdead(b, 0)) return 0;
  pset(a); ap("\tmovs\tr"); apnum(r); ap(", #"); apnum(v); ap("\n"); endl();
  return 1;
}
// 38: the shifted index. "lsl rA, rB, #S" (S 1 to 3) right in front of a
// load or store through "[rA, rC]" or "[rC, rA]" folds into the access:
//     lsl r0, r4, #2 ; ldr r2, [r0, r1]   ->   ldr r2, [r1, r4, lsl #2]
// when rA is not read again (a load into rA itself ends it anyway). One
// instruction less, never more bytes. It runs after every other rule but the
// loop turn (opt_pass): the rules before it match "[rX, rY]" by its exact
// text, and the relay (rule 36) first has to take the index copies away.
char *fsp;
int fs_reg() {                          // the register at fsp, -1 if none; steps over it
  int n; int r;
  n = 0;
  while ((fsp[n] >= 'a' && fsp[n] <= 'z') || (fsp[n] >= '0' && fsp[n] <= '9')) n = n + 1;
  r = regword(fsp, n);
  if (r >= 0) fsp = fsp + n;
  return r;
}
int fs_lit(char *s) {                   // steps over s if it is next
  int n;
  n = 0;
  while (s[n]) { if (fsp[n] != s[n]) return 0; n = n + 1; }
  fsp = fsp + n;
  return 1;
}
int fin_shift(int a) {
  int ra; int rb; int sh; int b; int rt; int rx; int ry; int rc; int ld; char mn[8]; int n;
  if (lkind[a] != L_INS || !lwin[a] || !space(600)) return 0;
  fsp = lpool + ltext[a];
  if (!fs_lit("\tlsl\t")) return 0;
  ra = fs_reg(); if (ra < 0 || !fs_lit(", ")) return 0;
  rb = fs_reg(); if (rb < 0 || !fs_lit(", #")) return 0;
  sh = *fsp - '0';
  if (sh < 1 || sh > 3 || fsp[1] != '\n' || fsp[2]) return 0;
  if (ra > 12 || rb > 12) return 0;
  if (fin_it_guard(a)) return 0;   // inside an IT block
  b = nx(a);
  if (b >= nlines || lwin[b] != lwin[a] || lkind[b] != L_INS) return 0;
  fsp = lpool + ltext[b];
  if (*fsp != '\t') return 0;
  fsp = fsp + 1;
  n = 0;
  while (n < 6 && fsp[n] >= 'a' && fsp[n] <= 'z') { mn[n] = fsp[n]; n = n + 1; }
  mn[n] = 0;
  ld = 0;
  if (!strcmp(mn, "ldr") || !strcmp(mn, "ldrb") || !strcmp(mn, "ldrh")) ld = 1;
  else if (strcmp(mn, "str") && strcmp(mn, "strb") && strcmp(mn, "strh")) return 0;
  fsp = fsp + n;
  if (!fs_lit("\t")) return 0;
  rt = fs_reg(); if (rt < 0 || rt > 12 || !fs_lit(", [")) return 0;
  rx = fs_reg(); if (rx < 0 || !fs_lit(", ")) return 0;
  ry = fs_reg(); if (ry < 0 || !fs_lit("]\n") || *fsp) return 0;
  if (rx == ra && ry != ra) rc = ry;
  else if (ry == ra && rx != ra) rc = rx;
  else return 0;
  if (rc > 12) return 0;
  if (!ld && rt == ra) return 0;
  if (!(ld && rt == ra) && !xdead(ra, nx(b))) return 0;
  pset(b); ap("\t"); ap(mn); ap("\tr"); apnum(rt); ap(", [r"); apnum(rc); ap(", r"); apnum(rb);
  ap(", lsl #"); apnum(sh); ap("]\n"); endl();
  pdel(a);
#ifdef KOPT_TRACE
  fprintf(stderr, "KOPTFIRE 38 %d\n", a);
#endif
  return 1;
}
// 34: every "bCC.w kLn" loses its ".w". The assembler picks the two-byte
// branch where the target is in reach and grows the ones that are not (as.c,
// like GNU as), so the choice is its to make. Done on the finished text: the
// loop turn splices lines no line table knows.
// fin_narrow sees final text, not line kinds.  Accept only the branch
// mnemonics brcond knows; in particular bl.w is a call, not a branch.
int fin_branch_w(char *o, int i, int j) {
  char mn[8]; int n; int k;
  n = j - i + 1;                       // mnemonic + .w, without the leading tab
  if (n >= 8) return 0;
  k = 0;
  while (k < n) { mn[k] = o[i + 1 + k]; k = k + 1; }
  mn[n] = 0;
  return brcond(mn) >= -1;
}
int fin_narrow(char *o, int n) {
  int i; int k; int j;
  i = 0; k = 0;
  while (i < n) {
    if (o[i] == '\t' && o[i + 1] == 'b' && (i == 0 || o[i - 1] == '\n')) {
      j = i + 1;
      while (j < n && o[j] != '\t' && o[j] != '\n' && o[j] != '.') j = j + 1;
      if (j + 4 < n && o[j] == '.' && o[j + 1] == 'w' && o[j + 2] == '\t' && o[j + 3] == 'k' && o[j + 4] == 'L'
          && fin_branch_w(o, i, j)) {
        while (i < j) { o[k] = o[i]; k = k + 1; i = i + 1; }
        i = i + 2;
      }
    }
    o[k] = o[i]; k = k + 1; i = i + 1;
  }
  return k;
}
int fin_pass() {
  int i; char *t; char *stub;
  fin_sys = 0;
  i = 0;
  while (i < nlines) {
    if (lkind[i] != L_DEL) {
      if (!fin_stub(i)) fin_movs(i);
#ifdef KOPT_TRACE
      else fprintf(stderr, "KOPTFIRE 32 %d\n", i);
#endif
    }
    i = i + 1;
  }
  if (!fin_sys) return 0;
  stub = "kLsys:\n\tpush\t{r4, lr}\n\tmov\tr4, sp\n\tmov\tr3, sp\n\tbic.w\tr3, r3, #7\n\tmov\tsp, r3\n\tblx\tr8\n\tmov\tsp, r4\n\tpop\t{r4, pc}\n";
  i = 0;                                       // in front of the .data line: the end of the code
  while (i < nlines && !fin_eq(i, "\t.data\n")) i = i + 1;
  if (i >= nlines) { i = nlines - 1; while (i > 0 && lkind[i] == L_DEL) i = i - 1; }
  t = lpool + ltext[i];                        // (room: fin_stub and fin_movs leave 512 bytes)
  ltext[i] = lppos;
  if (!strcmp(t, "\t.data\n")) { ap(stub); ap(t); }
  else { ap(t); ap(stub); }
  endl();
  return 0;
}

// ---------------------------------------------------------- narrow loop hoist
// The late pass moves direct [r9, #N] word loads out of a simple innermost
// loop. It is deliberately not cc's licm law: loads need a memory gate, and
// this pass refuses every loop it cannot prove. The walk below follows both
// sides of a branch. A bad line only matters when it can reach the next head
// without passing the preheader; a path through the preheader executes the
// hoisted loads again. Unknown lines fail closed on the memory walk.
#define HOIST_RW 128
int *lpseen; int *lpstack; int domcap; int lpquery; int lpsp;
// One CFG state per line and phase: 0 the candidate has not run, 1 its value
// is live in the destination, 2 the candidate ran but another write killed it.
int lp_edge(int i, int phase, int w) {
  int state;
  if (i < 0 || i >= nlines || lwin[i] != w) return 0;
  state = i * 3 + phase;
  if (lpseen[state] == lpquery) return 0;
  if (lpsp >= domcap * 3) return 1;
  lpseen[state] = lpquery;
  lpstack[lpsp] = state;
  lpsp = lpsp + 1;
  return 0;
}
// Resolve the branch's ACTUAL target, not a stale llab left by an earlier
// rewrite. -2 is a relay exit, -1 an unreadable target, otherwise a line.
int hoist_branch_target(int i) {
  char *t; char *s; int n; int j; int e; int k; int r;
  if (i < 0 || i >= nlines || !isbr(i)) return -1;
  r = relay_of(i);
  if (r >= 0) return -2;
  t = lpool + ltext[i]; s = t + 1;
  while (*s && *s != '\t') s = s + 1;
  if (*s != '\t') return -1;
  s = s + 1;
  while (*s == ' ' || *s == '\t') s = s + 1;
  n = 0; while (s[n] && s[n] != '\n' && s[n] != ' ' && s[n] != '\t') n = n + 1;
  if (n < 1) return -1;
  // A kLr target is valid only through relay_of above.
  if (n >= 3 && s[0] == 'k' && s[1] == 'L' && s[2] == 'r') return -1;
  if (n >= 3 && s[0] == 'k' && s[1] == 'L') {
    r = kldig(s, n);
    if (r >= 0) return labat(r);
  }
  j = 0;
  while (j < nlines) {
    if (lkind[j] == L_LAB) {
      t = lpool + ltext[j]; e = 0;
      while (t[e] && t[e] != '\n' && t[e] != '\t' && t[e] != ' ') e = e + 1;
      if (e > 0 && t[e - 1] == ':' && e - 1 == n) {
        k = 0; while (k < n && t[k] == s[k]) k = k + 1;
        if (k == n) return j;
      }
    }
    j = j + 1;
  }
  return -1;
}
// The CFG target of a branch, including a relay's trap. -1 means unknown.
int hoist_cfg_target(int i) {
  int j;
  j = relay_of(i);
  if (j >= 0) return labat(rl_lab[j]);
  return hoist_branch_target(i);
}
// The old destination must be dead at every exit which can bypass the load.
// Otherwise the hoisted write would replace a value a later instruction reads.
// Relay branches name their trap through relay metadata, not a line label.
int hoist_exit_safe(int d, int h, int b) {
  int i; int w; int j; int t;
  w = lwin[h]; i = h;
  while (i <= b && i < nlines) {
    if (lwin[i] != w) return 0;
    if (isbr(i)) {
      t = hoist_branch_target(i);
      if (t == -2) {
        j = relay_of(i);
        if (j < 0 || d == rl_rs[j]) return 0;
        t = labat(rl_lab[j]);
      }
      if (t >= h && t <= b) { i = nx(i); continue; }
      if (t < 0 || lwin[t] != w || !xdead(d, t)) return 0;
    }
    i = nx(i);
  }
  return i > b;
}
// The whole loop is memory-quiet and r9 stays the base of every hoisted load.
int loop_body_safe(int h, int b) {
  int i; int w; int k;
  w = lwin[h]; i = h;
  while (i <= b && i < nlines) {
    if (lwin[i] != w) return 0;
    k = lkind[i];
    if (k == L_LAB) {
      if (llab[i] < 0) return 0;
    }
    else if (k == L_BR || (k == L_INS && bra_ins(i))) {
    }
    else if (k == L_INS) {
      if (range_word_writeback(i)) return 0; // the base changes without '!'
      opinfo(i);
      if (opkind != 0) return 0;
      if (mnis("str") || mnis("strb") || mnis("strh")
          || mnis("push") || mnis("pop")) return 0;
      if (oprd == 9) return 0;
    }
    else return 0;
    i = nx(i);
  }
  return i > b;
}
// A fresh register must not be mentioned anywhere in the loop. This is
// stronger than a single-linear-scan liveness check and covers both branches.
int loop_reg_free(int h, int b, int reg) {
  int i; int w; int bit;
  w = lwin[h]; bit = 1 << reg; i = h;
  while (i <= b && i < nlines) {
    if (lwin[i] != w) return 0;
    if (lkind[i] == L_INS && !bra_ins(i)) {
      opinfo(i);
      if (opkind == 4 || (opmask & bit) || oprd == reg) return 0;
    }
    i = nx(i);
  }
  return i > b;
}
int hoist_reader(int i, int bit, int *rwline, int *rwmask, int *nrw) {
  int k;
  k = 0; while (k < *nrw && rwline[k] != i) k = k + 1;
  if (k == *nrw) {
    if (*nrw >= HOIST_RW) return 0;
    rwline[k] = i; rwmask[k] = 0; *nrw = k + 1;
  }
  rwmask[k] = rwmask[k] | bit;
  return 1;
}
int hoist_reader_restore(int *rwmask, int *saved, int n) {
  int k;
  k = 0; while (k < n) { rwmask[k] = saved[k]; k = k + 1; }
  return 0;
}
// Prove that load dominates every read which still needs its value, and that
// every path back to b has run it. Readers are unioned into rwline/rwmask so
// two candidates can share an instruction without being rewritten twice.
int hoist_dominance(int load, int d, int h, int b, int bit,
                    int *rwline, int *rwmask, int *nrw) {
  int w; int i; int j; int k; int t; int phase; int state; int nr0; int ok;
  if (load < h || load > b || h < 0 || b >= nlines) return 0;
  if (!lpseen || !lpstack || domcap < nlines + 4) {
    domcap = nlines + 64;
    lpseen = (int *)domalloc(domcap * 3 * 4);
    lpstack = (int *)domalloc(domcap * 3 * 4);
    if (!lpseen || !lpstack) { domcap = 0; return 0; }
    j = 0; while (j < domcap * 3) { lpseen[j] = 0; j = j + 1; }
    lpquery = 0;
  }
  lpquery = lpquery + 1;
  if (lpquery <= 0) {
    j = 0; while (j < domcap * 3) { lpseen[j] = 0; j = j + 1; }
    lpquery = 1;
  }
  w = lwin[h]; nr0 = *nrw; ok = 1; lpsp = 0;
  if (lp_edge(h, 0, w)) return 0;
  while (lpsp > 0 && ok) {
    lpsp = lpsp - 1; state = lpstack[lpsp]; i = state / 3; phase = state % 3;
    if (i == b) { if (phase == 0) ok = 0; continue; }
    if (i < h || i > b) continue;
    if (i == load) phase = 1;
    k = lkind[i];
    if (k == L_DEL || k == L_LAB) {
      j = nx(i);
      if (j > b || lwin[j] != w || lp_edge(j, phase, w)) ok = 0;
      continue;
    }
    if (k == L_BR || (k == L_INS && bra_ins(i))) {
      t = hoist_cfg_target(i);
      if (t == -1) ok = 0;
      else if (t >= h && t <= b) {
        if (lwin[t] != w || lp_edge(t, phase, w)) ok = 0;
      }
      if (ok && lcond[i] >= 0) {
        j = nx(i);
        if (j > b || lwin[j] != w || lp_edge(j, phase, w)) ok = 0;
      }
      continue;
    }
    if (k != L_INS) { ok = 0; continue; }
    opinfo(i);
    if (opkind != 0) { ok = 0; continue; }
    if (opmask & (1 << d)) {
      if (phase == 0 || (phase == 1 && oprd == d)) ok = 0;
      else if (phase == 1 && !hoist_reader(i, bit, rwline, rwmask, nrw)) ok = 0;
    }
    if (ok && i != load && oprd == d && phase == 1) phase = 2;
    j = nx(i);
    if (ok && (j > b || lwin[j] != w || lp_edge(j, phase, w))) ok = 0;
  }
  if (!ok) { *nrw = nr0; return 0; }
  return 1;
}

// line i is exactly "\tldr\trD, [r9, #N]\n"; answer its destination and offset.
int pool_load(int i, int *rd, int *off) {
  char *t; int d; int v;
  if (i < 0 || i >= nlines || lkind[i] != L_INS || lcond[i] == -2) return 0;
  t = lpool + ltext[i];
  if (!ispre(t, "\tldr\tr")) return 0;
  t = t + 6;
  if (*t < '0' || *t > '9') return 0;
  d = *t - '0'; t = t + 1;
  if (*t >= '0' && *t <= '9') { d = d * 10 + *t - '0'; t = t + 1; }
  if (d > 12 || !ispre(t, ", [r9, #")) return 0;
  t = t + 8; v = 0;
  if (*t < '0' || *t > '9') return 0;
  while (*t >= '0' && *t <= '9') {
    v = v * 10 + *t - '0';
    if (v > 4095) return 0;
    t = t + 1;
  }
  if (*t != ']') return 0;
  t = t + 1;
  if (*t != '\n' && *t != 0) return 0;
  *rd = d; *off = v;
  return 1;
}
// Rule 37's runtime-bound form, speed face only. This is deliberately a
// smaller proof than a general register-bound extension. The head must be
//
//   ldr rB, [r9, #N]       (with at most two pure setup lines after it)
//   movs rP, #v            v >= 0
// H: cmp rP, rB ; bge out
//   ... ldr rQ, [r9, #N] ; cmp rP, rQ ; bhs trap ...
//   adds rP, rP, #1 ; b H
//
// loop_shape supplies the CFG proof and loop_body_safe refuses stores, calls,
// push/pop, writeback and unknown lines throughout the loop. The setup walk
// also refuses a label or branch between the bound load and the head. No
// instruction in the body may write rP or rB, so the head and guard compare
// the same immutable word. The counter starts nonnegative and only adds one;
// the signed head test therefore makes the unsigned guard false whenever it
// is reached. Only the compare and branch go; the load stays until the normal
// dead-code sweep. Plain and -Os never call this pass.
// A post-index load writes its base even without a '!'. The accepted rule
// needs r9 to stay the base of every load, so refuse writeback spellings here
// as well as in loop_body_safe's '!' check.
int range_word_writeback(int i) {
  char *t; int k;
  t = lpool + ltext[i];
  while (*t) {
    if (*t == '!') return 1;
    if (*t == ']') {
      k = 1;
      while (1) {                              // whitespace and /* ... */ between ] and ,
        while (t[k] == ' ' || t[k] == '\t') k = k + 1;
        if (t[k] != '/' || t[k + 1] != '*') break;
        k = k + 2;
        while (t[k] && (t[k] != '*' || t[k + 1] != '/')) k = k + 1;
        if (!t[k]) return 1;                   // malformed comment: refuse the rewrite
        k = k + 2;
      }
      if (t[k] == ',') return 1;
    }
    t = t + 1;
  }
  return 0;
}
// Also refuse an r9 write in the plain instructions immediately before the
// matched load. A barrier ends the walk: everything before it is before both
// loads, so it cannot make their addresses differ.
int range_word_prior_base_safe(int load, int w) {
  int i;
  i = t18_ps(load);
  while (i >= 0 && lwin[i] == w && lkind[i] == L_INS && !bra_ins(i)) {
    opinfo(i);
    if (opkind != 0) return 1;
    if (oprd == 9 || range_word_writeback(i)) return 0;
    i = t18_ps(i);
  }
  return 1;
}
int range_word_setup(int h, int rp, int rb, int *init) {
  int i; int n; int r; int v;
  i = h; n = 0;
  while (n < 2) {
    i = t18_ps(i);
    if (i < 0 || lwin[i] != lwin[h] || lkind[i] != L_INS || bra_ins(i)) return 0;
    if (t18_movimm(i, "movs", &r, &v) || t18_movimm(i, "movw", &r, &v)) {
      if (r != rp || v < 0) return 0;
      *init = i;
      return 1;
    }
    opinfo(i);
    if (opkind != 0 || !(mnis("ldr") || mnis("ldrb") || mnis("mov")
        || mnis("movs") || mnis("movw"))) return 0;
    if (oprd == 9 || oprd == rp || oprd == rb
        || (opmask & ((1 << rp) | (1 << rb))) || range_word_writeback(i)) return 0;
    n = n + 1;
  }
  return 0;
}
int range_word_inc(int inc, int rp) {
  char nm[4]; char pat[32]; int k; int t;
  hp_regname(rp, nm);
  k = 0; t = 0;
  while ("adds\t"[t]) { pat[k] = "adds\t"[t]; k = k + 1; t = t + 1; }
  t = 0; while (nm[t]) { pat[k] = nm[t]; k = k + 1; t = t + 1; }
  pat[k] = ','; pat[k + 1] = ' '; k = k + 2;
  t = 0; while (nm[t]) { pat[k] = nm[t]; k = k + 1; t = t + 1; }
  pat[k] = ','; pat[k + 1] = ' '; pat[k + 2] = '#'; pat[k + 3] = '1'; pat[k + 4] = 0;
  return isins(inc, pat);
}
int range_word_regs(int body, int inc, int rp, int rb) {
  int j;
  j = body;
  while (j < inc) {
    if (lkind[j] == L_INS && !bra_ins(j)) {
      opinfo(j);
      if (opkind != 0 || oprd == 9 || oprd == rp || oprd == rb
          || range_word_writeback(j)) return 0;
    }
    j = nx(j);
  }
  return 1;
}
int range_word_pass() {
  int b; int h; int body; int x; int w; int c; int e; int init; int load;
  int inc; int rp; int rb; int rq; int rd; int r2; int off; int loff;
  int imm; int fired; int ok; int j; int g; int good; int copy; int cd; int cs;
  fired = 0; b = 0;
  while (b < nlines) {
    if (loop_shape(b, &h, &body, &x)) {
      w = lwin[h]; c = nx(h); e = nx(c);
      ok = c < nlines && lwin[c] == w && t18_cmpgr(c, &rp, &rb, &imm) == 2
          && rg_cond(e, 'g', 'e') && rp >= 4 && tidy_low(rp)
          && rb >= 0 && rb <= 12 && rb != rp && rb != 9;
      if (ok && !range_word_setup(h, rp, rb, &init)) ok = 0;
      if (ok) {
        load = t18_ps(init);
        ok = load >= 0 && lwin[load] == w && pool_load(load, &r2, &off)
            && r2 == rb && r2 != 9 && range_word_prior_base_safe(load, w);
      }
      if (ok) {
        inc = b - 1; while (inc > e && lkind[inc] == L_DEL) inc = inc - 1;
        ok = inc > e && range_word_inc(inc, rp) && loop_body_safe(h, b)
            && range_word_regs(body, inc, rp, rb);
      }
      if (ok) {
        j = body;
        while (j < inc) {
          g = nx(j);
          if (g >= inc) break;
          if (lkind[j] == L_INS && t18_cmpgr(j, &r2, &rq, &imm) == 2
              && rg_cond(g, 'h', 's')) {
            load = t18_ps(j);
            good = load >= body && load < j && lwin[load] == w
                && pool_load(load, &rd, &loff) && rd == rq && loff == off
                && rd != 9 && rq != rp && rq != rb;
            if (good && r2 != rp) {
              good = r2 >= 0 && r2 <= 3 && r2 != rb && rd != r2;
              if (good) {
                copy = t18_ps(load);
                good = copy >= body && copy < load && lwin[copy] == w
                    && movreg(copy, &cd, &cs) && cd == r2 && cs == rp;
              }
            }
            if (good && fdead(nx(g), 0)) {
              pdel(j); pdel(g); fired = fired + 1;
#ifdef KOPT_TRACE
              fprintf(stderr, "KOPTFIRE 37 %d\n", j);
#endif
            }
          }
          j = g;
        }
      }
    }
    b = b + 1;
  }
  return fired;
}

int append_reg(int r) {
  ap("r");
  if (r >= 10) { lpool[lppos] = '1'; lppos = lppos + 1; apnum(r - 10); }
  else apnum(r);
  return 0;
}
int make_hoist(int i, int nr, int *off) {
  int d; int v;
  if (!pool_load(i, &d, &v) || !space(64)) return 0;
  *off = lppos;
  ap("\tldr\t"); append_reg(nr); ap(", [r9, #"); apnum(v); ap("]\n"); endl();
  return 1;
}
// Rewrite the selected live readers in one pass. A line shared by two
// candidates gets both register substitutions, never two whole-line rewrites.
int rewrite_hoist_regs(int i, int *old, int *nr, int count, int mask) {
  char *t; char *w; int r; int k;
  if (!space(clen(i) + 16 * count + 8)) return 0;
  t = lpool + ltext[i]; pset(i);
  while (*t) {
    if (*t == '#') {
      while (*t && *t != ',' && *t != ']') {
        lpool[lppos] = *t; lppos = lppos + 1; t = t + 1;
      }
    }
    else if ((*t >= 'a' && *t <= 'z') || (*t >= 'A' && *t <= 'Z')) {
      w = t;
      while (idchar(*t)) t = t + 1;
      r = regword(w, t - w); k = 0;
      while (k < count && !(old[k] == r && (mask & (1 << k)))) k = k + 1;
      if (k < count) append_reg(nr[k]);
      else { while (w < t) { lpool[lppos] = *w; lppos = lppos + 1; w = w + 1; } }
    }
    else { lpool[lppos] = *t; lppos = lppos + 1; t = t + 1; }
  }
  endl();
  return 1;
}

// Recognise the pre-turn loop: an unconditional back edge to h, a head
// compare which branches to x, and x immediately after that back edge. The
// insert goes before h; turn_loops then gives the body its own label and moves
// the back edge there, so the hoisted loads run once, not once per trip.
int loop_shape(int b, int *pp, int *hh, int *xx) {
  int h; int w; int i; int c; int e; int n; int x; int t; int nl;
  if (!isbr(b) || lcond[b] >= 0) return 0;
  h = hoist_branch_target(b);
  if (h < 0 || h >= b || !lwin[b] || lwin[h] != lwin[b]) return 0;
  w = lwin[b];
  c = nx(h); nl = 0;
  while (c < b && nl < 4) {
    if (lkind[c] != L_INS || bra_ins(c)) return 0;
    opinfo(c);
    if (opkind != 0) return 0;
    if (mnis("cmp")) break;
    if (nl == 3 || !oppw || !(mnis("mov") || mnis("movw") || mnis("movs")
        || mnis("movt") || mnis("ldr") || mnis("ldrb")) || mnis("movt")) return 0;
    nl = nl + 1; c = nx(c);
  }
  // Keep the pass on loops whose head test is already in registers or an
  // immediate. A head load is a different loop-turn shape; leaving it alone
  // also keeps the existing app goldens frozen while this pass is introduced.
  if (nl != 0 || c >= b || !preins(c, "cmp\t")) return 0;
  e = nx(c);
  if (e >= b || !isbr(e) || lcond[e] < 0) return 0;
  x = hoist_branch_target(e);
  if (x <= b || x >= nlines || lwin[x] != w || lkind[x] != L_LAB || llab[x] < 0
      || nx(b) != x) return 0;
  n = nx(e);
  if (n >= b || lwin[n] != w) return 0;
  i = h;
  while (i <= b && i < nlines) {
    if (lwin[i] != w) return 0;
    if (lkind[i] == L_LAB && llab[i] < 0) return 0;
    i = nx(i);
  }
  // A forward branch inside the body is fine; an outside entry, a branch to
  // the head, or any other backward edge is not. Unknown targets anywhere in
  // the window fail. Relay branches use the same scan through their target.
  i = 0;
  while (i < nlines) {
    if (lwin[i] == w && isbr(i)) {
      t = hoist_cfg_target(i);
      // A relay also moves a register at its trap. Do not model that write
      // in the CFG walk: refuse a relay edge into the region.
      if (relay_of(i) >= 0 && t >= h && t <= b) return 0;
      if (t >= h && t <= b) {
        if (i < h || (t == h && i != b) || (t < i && i != b) || lwin[t] != w) return 0;
      }
      else if (t < 0) return 0;
    }
    i = i + 1;
  }
  *pp = h; *hh = n; *xx = x;
  return 1;
}

int hoist_loop(int b) {
  int h; int body; int x; int w; int i; int k; int d; int v; int nr;
  int count; int oldmask; int newmask; int usedold; int candreg;
  int rwline[HOIST_RW]; int rwmask[HOIST_RW]; int rwtext[HOIST_RW]; int rwkind[HOIST_RW];
  int rwsave[HOIST_RW];
  int nrw; int nr0; int found;
  int loadline[2]; int loadtext[2]; int loadkind[2]; int hoff[2];
  int oldreg[2]; int newreg[2];
  int pool_mark; int old_pchg; int ok;
  int regs[5];
  if (!loop_shape(b, &h, &body, &x)) return 0;
  if (!loop_body_safe(h, b) || nlines + 2 >= lcap) return 0;
  w = lwin[h];
  oldmask = 0; i = body;
  while (i < b) {
    if (pool_load(i, &d, &v)) oldmask = oldmask | (1 << d);
    i = nx(i);
  }
  // Caller-saved scratch only. A callee-saved register needs a save/restore
  // proof around every exit, which this narrow pass deliberately does not make.
  regs[0] = 12; regs[1] = 3; regs[2] = 2; regs[3] = 1; regs[4] = 0;
  count = 0; newmask = 0; usedold = 0; nrw = 0; i = body;
  while (i < b && count < 2) {
    if (!pool_load(i, &d, &v) || d == 7 || d == 9 || (usedold & (1 << d))) {
      i = nx(i); continue;
    }
    if (!hoist_exit_safe(d, h, b)) { i = nx(i); continue; }
    nr0 = nrw;
    k = 0; while (k < nr0) { rwsave[k] = rwmask[k]; k = k + 1; }
    if (!hoist_dominance(i, d, h, b, 1 << count, rwline, rwmask, &nrw)) {
      hoist_reader_restore(rwmask, rwsave, nr0);
      i = nx(i); continue;
    }
    found = 0; k = 0;
    while (k < nrw) {
      if (rwmask[k] & (1 << count)) { found = 1; break; }
      k = k + 1;
    }
    if (!found) {
      hoist_reader_restore(rwmask, rwsave, nr0);
      nrw = nr0; i = nx(i); continue;
    }
    nr = -1; k = 0;
    while (k < 5) {
      candreg = regs[k];
      if (candreg != d && !(oldmask & (1 << candreg)) && !(newmask & (1 << candreg))
          && xdead(candreg, h) && loop_reg_free(h, b, candreg)) { nr = candreg; break; }
      k = k + 1;
    }
    if (nr < 0) {
      hoist_reader_restore(rwmask, rwsave, nr0);
      nrw = nr0; i = nx(i); continue;
    }
    loadline[count] = i; oldreg[count] = d; newreg[count] = nr;
    newmask = newmask | (1 << nr); usedold = usedold | (1 << d);
    count = count + 1; i = nx(i);
  }
  if (!count) return 0;

  // Save every original line before the first rewrite. Any failure restores
  // the complete loop, rather than leaving a half-hoisted body behind.
  pool_mark = lppos; old_pchg = pchg; ok = 1;
  k = 0;
  while (k < count) {
    loadtext[k] = ltext[loadline[k]]; loadkind[k] = lkind[loadline[k]]; k = k + 1;
  }
  k = 0;
  while (k < nrw) {
    rwtext[k] = ltext[rwline[k]]; rwkind[k] = lkind[rwline[k]]; k = k + 1;
  }
  k = 0;
  while (k < count && ok) {
    if (!make_hoist(loadline[k], newreg[k], &hoff[k])) ok = 0;
    k = k + 1;
  }
  k = 0;
  while (k < nrw && ok) {
    if (!rewrite_hoist_regs(rwline[k], oldreg, newreg, count, rwmask[k])) ok = 0;
    k = k + 1;
  }
  if (ok) {
    k = 0; while (k < count) { pdel(loadline[k]); k = k + 1; }
  }
  if (!ok || !line_insert(h, count)) {
    k = 0;
    while (k < nrw) {
      ltext[rwline[k]] = rwtext[k]; lkind[rwline[k]] = rwkind[k]; k = k + 1;
    }
    k = 0;
    while (k < count) {
      ltext[loadline[k]] = loadtext[k]; lkind[loadline[k]] = loadkind[k]; k = k + 1;
    }
    lppos = pool_mark; pchg = old_pchg;
    return 0;
  }
  k = 0;
  while (k < count) {
    lkind[h + k] = L_INS; ltext[h + k] = hoff[k]; llab[h + k] = -1;
    lcond[h + k] = -2; lwin[h + k] = w; k = k + 1;
  }
  lab_rebuild();
  return count;
}
int hoist_loops() {
  int b; int n;
  b = 0;
  while (b < nlines) {
    n = hoist_loop(b);
    if (n) b = b + n;                 // the back edge moved above its old slot
    b = b + 1;
  }
  return 0;
}

// ------------------------------------------------------------------ loop turn (phase 30)
// A while loop comes out of the emitter as
//     kLh:  [loads]  cmp a, b ; bCC.w kLx ;  body... ;  b.w kLh ;  kLx:
// so every trip takes two branches: the jump back and the test. Turned, the
// jump back becomes its own copy of the test:
//     kLh:  [loads]  cmp a, b ; bCC.w kLx ;  kLn: body... ;
//           [loads]  cmp a, b ; b!CC.w kLn ;  kLx:
// one taken branch a trip. The copied lines are the head's own: up to three
// plain loads or moves (mov, movw, movt, ldr, ldrb) and one cmp, nothing with
// a side effect. It applies only where the line after the jump back is the
// exit label itself, so falling out of the copied test lands where the head's
// branch went. It trades bytes for speed (the copied test): speed face only.
// It runs last of all, after the tidy sweep: the new label and the copied
// lines are spliced into existing line texts, which no rule could read.
int turn_loops() {
  int b; int h; int c; int e; int n; int x; int k; int nl; int w; int i; int lead[4];
  int *newlab; int nextlab; char *t; int ok; int est;
  newlab = (int *)domalloc((nlines + 4) * 4);
  if (!newlab) return 0;
  i = 0; while (i < nlines + 4) { newlab[i] = -1; i = i + 1; }
  nextlab = maxlab + 1;
  b = 0;
  while (b < nlines) {
    w = lwin[b];
    if (w && isbr(b) && lcond[b] < 0 && llab[b] >= 0) {
      h = labat(llab[b]);
      ok = h >= 0 && h < b && lwin[h] == w;
      nl = 0; c = -1; e = -1; n = -1;
      if (ok) {
        c = nx(h);
        while (ok && c < b && nl < 4) {       // the loads, then the cmp
          if (lkind[c] != L_INS || bra_ins(c)) { ok = 0; break; }
          opinfo(c);
          if (opkind != 0) { ok = 0; break; }
          if (mnis("cmp")) break;
          if (nl == 3 || !oppw || !(mnis("mov") || mnis("movw") || mnis("movs") || mnis("movt") || mnis("ldr") || mnis("ldrb"))) { ok = 0; break; }
          if (mnis("movt")) ok = 0;           // (movt is never a pure write: kept out)
          lead[nl] = c; nl = nl + 1;
          c = nx(c);
        }
        if (ok && (c >= b || !preins(c, "cmp\t"))) ok = 0;
      }
      if (ok) {
        e = nx(c);
        if (e >= b || !isbr(e) || lcond[e] < 0 || llab[e] < 0) ok = 0;
      }
      if (ok) {
        n = nx(e);                            // the body's first line: the new label's seat
        if (n >= b || lwin[n] != w || lkind[n] == L_DIR || lkind[n] == L_DAT || lkind[n] == L_UNK) ok = 0;
      }
      if (ok) {                               // the exit label sits right after the jump back
        x = nx(b); ok = 0;
        while (x < nlines && lwin[x] == w && lkind[x] == L_LAB) {
          if (llab[x] == llab[e]) { ok = 1; break; }
          x = nx(x);
        }                                     // phase 35: or a jump to it does. The
        if (!ok && x < nlines && lwin[x] == w && isbr(x) && lcond[x] < 0 && llab[x] == llab[e]) ok = 1;
      }                                       // thread rule sent the head's exit past
                                              // a "L: b M" (a loop closing an if arm)
      if (ok) {
        est = 64 + clen(c) + clen(n);
        k = 0; while (k < nl) { est = est + clen(lead[k]); k = k + 1; }
        if (!space(est)) ok = 0;
      }
      if (ok) {
        if (newlab[h] < 0) {                  // one new label a head, however many jumps back
          newlab[h] = nextlab; nextlab = nextlab + 1;
          t = lpool + ltext[n];
          k = lkind[n];
          ltext[n] = lppos;                   // (not pset: the line keeps its kind)
          ap("kL"); apnum(newlab[h]); ap(":\n"); ap(t); endl();
          lkind[n] = k;
        }
        k = lppos;
        i = 0;
        while (i < nl) { ap(lpool + ltext[lead[i]]); i = i + 1; }
        ap(lpool + ltext[c]);
        ap("\tb");
        lpool[lppos] = ccchr(lcond[e] ^ 1, 0); lppos = lppos + 1;
        lpool[lppos] = ccchr(lcond[e] ^ 1, 1); lppos = lppos + 1;
        ap(".w\tkL"); apnum(newlab[h]); ap("\n"); endl();
        ltext[b] = k;
        lkind[b] = L_UNK;                     // spliced text: no later reader may parse it
#ifdef KOPT_TRACE
        fprintf(stderr, "KOPTFIRE 30 %d\n", b);
#endif
      }
    }
    b = b + 1;
  }
  return 0;
}
char *opt_pass(char *text, int len) {
  char *out; char *t; int i; int n;
  if (len <= 0) { optolen = 0; return text; }
  build_lines(text, len);
  peep();
  if (rule_face(13)) reattr_pass();   // stage C, the speed face's reattribution
  if (rule_face(14)) promote_pass();  // stage D, the speed face's allocation
                               // (reatt first: promote's law reads plain
                               // [r7, #off] accesses, trim after: cc's
                               // promote-then-trimframe order)
  trim_frames();               // stage B, after the rounds converge (cc's
                               // stmt.c:390: trimframe rides after peep())
  pxd = 1;                     // from here on the full liveness walk (xdead)
  if (rule_face(15) && rule_face(16)) peep();
                               // the harvest sweep (cc runs it at flush):
                               // reattr/promote/trim rewrote and deleted
                               // lines the converged peep never saw, and
                               // the channel movs meet their folds (ids 15
                               // and 16) here. Speed-set gate as its own
                               // seam: the co-aligned arms have converged
                               // for -Os and -Os has no channels at all
  if (optO && rule_face(18)) dead_traps();
                               // stage E (phase 25 rule 18): the dead trap
                               // checks go away - one late sweep after the
                               // trim and the harvest, so sites are read on
                               // the final text and every stage path of
                               // opt_pass reaches rule_face(18). The gate
                               // checks the REAL -O/-Os flag state AND
                               // rule_face(18): the PLAIN TRAP says the mask
                               // bits alone do not spell the faces, and 18
                               // is a SIZE-set id (in_speed_set untouched:
                               // it names only 13-16), so plain can never
                               // fire it.
  if (optO) {
    ptidy = 1; peep();
    if (range_pass()) peep();   // phase 35: rule 37, then the sweep once more
    if (optSpeed && range_word_pass()) peep(); // same-word runtime bound, -O only
    fin_pass();
  }
  if (optO && optSpeed) relay_pass();
  if (optO) {                  // phase 36: rule 38, after the relay took the
    i = 0;                     // index copies away
    while (i < nlines) { if (lkind[i] != L_DEL) fin_shift(i); i = i + 1; }
  }
  if (optO && optSpeed) hoist_loops();
                               // narrow invariant-load hoist, speed face only
  if (optO && optSpeed) turn_loops();
                               // phase 30: the loop turn, on the final text
                               // phase 30: the tidy sweep, last of all
  n = 0; i = 0;
  while (i < nlines) {
    if (lkind[i] != L_DEL) { t = lpool + ltext[i]; while (*t) { n = n + 1; t = t + 1; } }
    i = i + 1;
  }
  out = domalloc(n + 16);
  n = 0; i = 0;
  while (i < nlines) {
    if (lkind[i] != L_DEL) {
      t = lpool + ltext[i];
      while (*t) { out[n] = *t; n = n + 1; t = t + 1; }
    }
    i = i + 1;
  }
  if (optO) n = fin_narrow(out, n);
  optolen = n;
  return out;
}
