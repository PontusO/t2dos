// optk.c - kiln -O: the pass over the captured assembly (phase 21).
//
// v0 was the identity: opt_pass handed the captured text back unchanged, so
// the flag's plumbing (the capture in emit.c, the option in main.c, the write
// at emit_program's tail) landed and pinned byte-for-byte before any rule
// rode on it. The later phases' rules arrive here and nowhere else.
//
// Task 2 adds the builder: build_lines() splits the captured text into cc's
// line-array shape (src/compiler/opt.c's lkind/ltext/lpool plus the llab/
// lcond label fields), but built from the TEXT, because kiln -O sees a string
// where cc's peep sees the emit-time list. opt_pass then answers with the
// lines' texts concatenated. No rule exists yet, so that concatenation is
// the captured bytes exactly - the round-trip law: re-emission is pure
// concatenation, not normalization, because every line stores its span
// verbatim, its newline included. Every -O leg byte-equal (check_kiln.py
// --opt-asm) says the builder and the re-emitter are exact.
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
//     bx lr, pop {r7, pc}): L_BAR. A branch is its own kind (L_BR) with its
//     kL target decoded, so a rule can follow control flow.
//   - Each function's lines form a closed window (lwin): every .global NAME
//     plus its NAME: head opens one, and a rule firing across a function
//     boundary miscompiles silently.
//   - Anything the classifier does not recognize is L_UNK - the default
//     safe: never matchable, never deletable, and as much a barrier as a
//     call is. The mnemonic list is audited against every line shape emit.c
//     can emit (docs/NOTES-phase21.md): a dialect change that emits a new
//     mnemonic lands in L_UNK, visible and inert, until the audit catches up.
//   - The movw #:lower16:X / movt #:upper16:X pair is one indivisible unit:
//     ld resolves the pair against a symbol (emit.c's r9_dloc/r9_sym), so no
//     rule may fold, move or delete one half.
//   - Kiln has no PC-relative literal pools, so deleting a line never shifts
//     a pool distance - the one real simplification over the cc mirror.
//
// Written in the subset the committed cc compiles (kiln.h's bootstrap note).

#include "kiln.h"

int optolen;               // the byte length of opt_pass's answer

// the line kinds (cc's opt.c names, extended for a whole-file pass: cc has
// L_INS/L_LAB/L_BR/L_DEL; kiln's text also holds directives, the data image,
// call/return barriers and the unknown). L_DEL is the deletion mark the later
// tasks set (cc's pdel); nothing here sets it yet.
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
//   lcond[i]   cc's shape: 0..N index the branch conditions (brcond below),
//              -1 is an unconditional b; on other lines it stays -1 unused.
//   lwin[i]    the rewrite window: every .global NAME + NAME: function head
//              opens the next one, so no rule ever spans two functions.
//   labline[n] the line defining kLn, -1: no line does (sized maxlab + 2).
//
// A rule treats L_DIR, L_DAT, L_BAR and L_UNK as hard barriers and stops at
// an lwin change; that is the law section above made concrete.
int *lkind; int *ltext; int *llab; int *lcond; int *lwin; int nlines;
char *lpool; int lppos;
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
// followed by NAME: opens a window.
int build_lines(char *text, int len) {
  int n; int p; int a; int b; int i; int k; int e; int v; int c;
  int datamode; int pend; int wid;
  char *t; char *s; char *q; char m[16]; char pendname[NAMEMAX];

  n = 0; i = 0;
  while (i < len) { if (text[i] == '\n') n = n + 1; i = i + 1; }
  if (text[len - 1] != '\n') n = n + 1;    // a last line without its newline
  lkind = (int *)malloc((n + 2) * 4);      // nothing frees: kiln is short lived
  ltext = (int *)malloc((n + 2) * 4);
  llab = (int *)malloc((n + 2) * 4);
  lcond = (int *)malloc((n + 2) * 4);
  lwin = (int *)malloc((n + 2) * 4);
  lpool = malloc(len + n + 8);             // every span plus one NUL per line
  nlines = 0; lppos = 0;
  datamode = 0; pend = 0; wid = 0;
  p = 0;
  while (p < len) {
    a = p;
    while (p < len && text[p] != '\n') p = p + 1;
    if (p < len) p = p + 1;                // the newline belongs to the line
    b = p;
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
          if (same(s, e - 1, pendname)) wid = wid + 1;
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
        if (!strcmp(m, "bl") || !strcmp(m, "blx") || !strcmp(m, "bx")) {
          lkind[nlines] = L_BAR;           // every call and bx is a barrier
        }
        else if (!strcmp(m, "pop") && ispre(q, "{r7, pc}")
              && (q[9] == 0 || q[9] == '\n')) {
          lkind[nlines] = L_BAR;           // the epilogue pop returns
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

  maxlab = 0; i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] > maxlab) maxlab = llab[i];
    i = i + 1;
  }
  labline = (int *)malloc((maxlab + 2) * 4);
  i = 0;
  while (i < maxlab + 2) { labline[i] = -1; i = i + 1; }
  i = 0;
  while (i < nlines) {
    if (lkind[i] == L_LAB && llab[i] >= 0) labline[llab[i]] = i;
    i = i + 1;
  }
  return nlines;
}

// the whole captured .s text (text, len - no NUL guaranteed), its optimized
// text out, optolen its length: emit.c writes [answer, answer + optolen) to
// the fd. Task 2: the builder plus identity - the answer is a fresh buffer
// holding the built lines' texts concatenated, which is the captured bytes
// exactly while no rule rewrites (the round-trip law).
char *opt_pass(char *text, int len) {
  char *out; char *t; int i; int n;
  if (len <= 0) { optolen = 0; return text; }
  build_lines(text, len);
  out = malloc(len + 16);
  n = 0; i = 0;
  while (i < nlines) {
    t = lpool + ltext[i];
    while (*t) { out[n] = *t; n = n + 1; t = t + 1; }
    i = i + 1;
  }
  optolen = n;
  return out;
}
