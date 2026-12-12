// optk.c - kiln -O: the pass over the captured assembly (phase 21).
//
// v0 is the identity: opt_pass hands back the captured text unchanged, so the
// flag's plumbing (the capture in emit.c, the option in main.c, the write at
// emit_program's tail) lands and is pinned byte-for-byte before any rule rides
// on it. The later phases' rules arrive here and nowhere else.
//
// The barrier laws every rule obeys (spec 2026-12-12-kiln-phase21 Mechanism,
// binding - they exist because a whole-file text pass has none of the structure
// cc's per-function arrays get for free):
//
//   - ALL labels are kept, even an unreferenced kL. This is a deliberate
//     deviation from the cc mirror (cc's peep deletes L_LAB lines with
//     labref == 0, licm.c:522): kiln's .globl/main entry face and the trap-tail
//     labels must survive, and keeping every label is the cheap sound rule.
//   - Directives and the .data/.Ldata image are a line kind of their own and
//     hard barriers: .syntax, .text, .data, .Ldata: and the image's .word lines
//     are never instructions - no rule matches them, nothing deletes them.
//   - Every call and return is a barrier (bl, blx rX, the blx r8 tool-shape,
//     bx lr, pop {r7, pc}), and each function's lines form a closed window: a
//     rule firing across a function boundary miscompiles silently.
//   - The movw #:lower16:X / movt #:upper16:X pair is one indivisible unit:
//     ld resolves the pair against a symbol (emit.c's r9_dloc/r9_sym), so no
//     rule may fold, move or delete one half.
//   - Kiln has no PC-relative literal pools, so deleting a line never shifts a
//     pool distance - the one real simplification over the cc mirror.
//
// Written in the subset the committed cc compiles (kiln.h's bootstrap note).

#include "kiln.h"

int optolen;               // the byte length of opt_pass's answer

// the whole captured .s text (text, len - no NUL guaranteed), its optimized
// text out, optolen its length: emit.c writes [answer, answer + optolen) to
// the fd. v0: the same bytes, so emit_program's output equals the plain face.
char *opt_pass(char *text, int len) {
  optolen = len;
  return text;
}
