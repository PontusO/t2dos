# Kiln phase 22 - locals in registers: the promote mirror inside `kiln -O`

## Intent and the why

Phase 21 shipped `kiln -O` and measured the distance that matters: on the
board, `kiln -O` runs the port-shaped workloads in 0.89x cc's plain time but
1.85x cc `-O`'s time and 5.6x its text size (`docs/kiln-ladder.md` section 2).
The ladder names one cause: cc's `promote()` keeps up to five word-sized
locals and parameters in r4, r5, r6, r10 and r11, while kiln keeps every
local in its r7 frame slot and reloads it at every access. The stage A
peep rules made each reload cheaper but never removed one. This phase mirrors
`promote` into `kiln -O` and re-measures: the target is a materially narrower
board ratio, with the probe (below) deciding up front whether the corpus pays
at all.

The owner chose the architecture (Approaches, below) from a fork this phase's
recon opened: cc's own `promote()` is not emitter surgery - it is a post-emit
pass over the structured line pool (`src/compiler/regs.c`), run after the
peep sweeps and the frame passes and harvested by the flush-time peep. That
is exactly the substrate phase 21's `optk.c` already owns:
`build_lines()` splits the captured text into cc's `lkind/ltext/lpool` shape
(optk.c header, Task 2). "Emitter-side ownership" in the phase-21 builder
check distinguished whole-function analysis from peephole, not emit-time from
post-emit; the emitter-side refinement stays the named follow-up, as approach
C was.

## Approaches

Three ways to give kiln's locals registers were on the table; the owner
picked P1 at the design conversation.

- **P1, text-side promote inside optk (chosen).** Mirror regs.c's `promote()`
  as an optk stage over the captured line arrays: eligibility and escapes
  read from the text, plus kiln-specific per-function register-availability
  scans and grown push/pop lists. Trades: promotes only what the text can
  attribute (which the shapes above show is nearly all of it), and inherits
  the text pass's conservatism. Buys: rides every phase-21 law and harness
  (line arrays, barriers, blessed goldens, poison pins, both-faces A/B), the
  plain face byte-frozen by construction, zero emitter risk - and it is what
  cc itself does.
- **P2, emitter-side promote (the old "approach C").** Promote inside emit.c
  using the borrow checker's semantic escape knowledge. Trades: touches
  every emit site, endangers the plain-side byte freeze, and kiln has no
  emit-time line pool to rewrite (phase 21 chose capture precisely because
  of that); cc does not even do it this way. Buys: finer promotion where a
  textual subw over-approximates the escape. Stays the named follow-up,
  re-scoped by this phase's measured result.
- **P3, promote only the callee-free hot loop (a narrowed probe-only
  variant).** Cheap to build, but the corpus's hot loops do I/O (the ports
  suite is stdin/stdout crunchers), so the economy law would refuse almost
  everything it allows - dropped before the conversation.

## Recon the spec stands on (all verified at head af4ded2)

- kiln's frame model is cc's: prologue `push {r7, lr}; mov r7, sp`, epilogue
  `mov sp, r7; pop {r7, pc}` (emit.c:2580-2597); a local's slot is at
  `-4*(off+1)` below r7, a parameter at `8 + extra + 4*(nparams-1-off)` above
  it, `extra = 4` for a hidden destination word on RETStruct/RETBuf returns
  (`var_addr`, emit.c:183-191).
- A scalar local access is a plain `ldr/str rX, [r7, #-N]`; taking a name's
  address is a `subw rX, r7, #N` (local) or `addw rX, r7, #N` (parameter) -
  the same text-visible escape marker cc's `r7ref` keys on (golden-opt/sum.s
  shows every shape: slot loads, `subw`+push for a `&local` argument, alias
  stores `str r0, [r1]` through a pushed address).
- Register facts from the emitter corpus: `r10`/`r11` have zero references in
  emit.c and prelude_img.c; `r4` appears only inside `push {r4} ... pop {r4}`
  bracketed alignment saves (emit.c:151-160, and the golden call sites);
  `r5`/`r6` appear in inline bounds-trap tails (emit.c:1815+). `r8` is the
  call/alloc dispatcher and `r9` the data base: both are never pool candidates.
- cc's `call_sys` trampoline saves sp in r4 in the identical bracket, and
  cc's own screen states the load-bearing ABI fact: "the kernel never touches
  r4 across a call" (regs.c, `sp_syscall_save` comment). Calls preserve
  r4-r11 (proven: cc -O binaries self-host byte-identically and promote across
  calls).
- cc's promote law (regs.c:1041-1137, its doc comment 1-15, `calllive`
  971-1030): eligibility is "only ever plain word `ldr/str` of r0-r3 at
  `[r7, #off]`" (never offset 0 or 4, never the `subw`/`addw` address form,
  never marked array/struct); an unknown r7 use bails the whole function;
  weight 1 per access times 8 per loop depth; a parameter pays -1 for its
  prologue load; the `calllive` economy law denies a register to a slot whose
  every value dies before each call (callee-saved regs only pay when a value
  crosses a call; call-free functions exempt wholesale); the five registers
  go to the top weights; the entry push and every epilogue pop grow with the
  handed-out registers; every un-promoted parameter line shifts by
  `sh = 4 * (npro + nfpro)`; promoted parameters load once at entry; slot
  reads become `mov rX, rP` and writes `mov rP, rX`, and cc's flush-time
  peep then consumes them through `peep_hsrc`/`peep_tohi` (licm.c:404/419,
  both on phase 21's dropped-zero-hit list).
- The kiln corpus drowns in exactly that traffic: stage A's `peep_push` fired
  2661 times over the ports suite (NOTES-phase21), and the loop bodies in the
  goldens alternate `ldr r0, [r7, #-4] ; mov r1, r0` per access.
- As shipped, `kiln -O` optimizes only app windows: `make` builds
  `build/lib/libt2.a` with plain `kiln -c`, and both `check_ports --opt` and
  `bench_kiln.py` rebuild the app with `-O` but link that plain archive
  (bench_kiln.py adds `-lt2` only), so the 16 `-lt2` ports' measured text
  contains no optimized helper code while the cc `-O` comparator optimizes
  everything. The second gate in the probe section is this phase's answer to
  that asymmetry.
- `opt_pass` (optk.c:1110) is `build_lines(); peep(); stage B trim;`. cc's
  true pass order, verified at head (stmt.c:390):
  `peep(); licm_loops(); peep(); promote(); sprel(); frameless();
  trimframe();` and the next `peep()` is inside `flush()` (emit.c:75) - so
  promote sits BEFORE the frame passes and the sweep that harvests promote's
  movs (`peep_hsrc`/`peep_tohi`, gated on `npro > 0`, licm.c:528-529) runs
  AFTER them. The seam promote drops into is between the converged stage A
  rounds and the trim sweep, and the harvest sweep runs after the trim
  sweep, mirroring that order.

## Goals

### 1. `promote` as optk stage B; trim stays C; a harvest sweep closes

The third arm of `opt_pass` runs between the converged stage A rounds and
the trim sweep, and a final harvest sweep runs after the trim sweep - cc's
verified order (peep, promote, frame passes, harvest peep). It mirrors
regs.c rule for rule where the dialects agree, with the kiln-specific
deviations named in the law list below. It runs on the same
line arrays, obeys the same barriers (calls, returns, directives, data,
movw/movt pairs indivisible), and keeps every label. No float bank mirrors:
kiln has no float type, so `nfpro`, `slotf` and the s16-s31 path are absent
by language fact, not by omission.

The law list (each item is `optk.c` commentary at implementation; the probe
measures, this spec freezes the safety):

1. Eligibility mirror: a slot is promotable only if every r7 reference to it
   is a plain `ldr/str r0-r3, [r7, #off]` with `off % 4 == 0`, off not 0 or
   4; any `subw`/`addw rX, r7, #N` to the slot kills it (the address-escape
   law, text-side); any r7 use the pass cannot classify bails the whole
   function, all-or-nothing, exactly as cc's `r7ref() == 2` path.
2. Register pool: r4, r5, r6, r10, r11 in cc's order, filtered per function
   by a kiln-specific availability scan: a register is unavailable in a
   function if the body (outside promote's own rewrites) names it, with one
   adjudicated exception - the bracket law for r4: occurrences of r4 that sit
   inside a `push {r4}` ... `pop {r4}` trampoline unit preserve it (cc's
   `sp_syscall_save` recognizes the identical unit and states the kernel
   preserves r4 across it). The probe measures plain-refusal against the
   bracket law and the controller adjudicates which ships; the probe's own
   number decides, phase-21 style.
3. Kiln clobber table: the pass's call model must know what `blx r8`
   trampolines, `bl` calls and syscalls clobber. The table has three named
   authorities, and the probe may use all three: (a) for kiln's OWN emitted
   code - the trampoline bodies and pool helpers - the emitted corpus, where
   the clobber set is enumerable; (b) for the `blx r8` SYSCALL leg, the
   kernel contract the repo already proves, which cc's promote has been
   spending against for years: the kernel's context switch saves all eight
   callee-saved registers (`CTX_FRAME 100` = "16 s + 8 r + lr",
   kernel.ino:1076), the syscall handler is gcc-compiled AAPCS code, cc's
   own `iscall` explicitly treats `blx r8` as NOT a call (regs.c:990), and
   cc `-O` binaries whose promoted values cross syscalls everywhere
   self-host byte-identically; so the syscall leg mirrors cc: a syscall
   preserves r4-r11 and does not end a `calllive` value; (c) genuinely
   unknown instruction shapes still refuse the register, never assume.
   Unknown-clobber-refused is the rule for what no authority reaches, not a
   ban on the authorities this repo has.
4. `calllive` economy mirror with the loop-shape reachability cc uses
   (back-edge covers the store's line), over kiln's branch shapes; unknown
   instruction forms keep the slot (conservative), per cc's comment.
5. Weighting mirror: 1 per access, x8 per loop depth level; parameter
   penalty -1.
6. Rewrite mirror: `ldr rX, [r7, #off]` to `mov rX, rP`, `str rX, [r7, #off]`
   to `mov rP, rX`; un-promoted lines above r7 shift their literal by sh;
   `push {r7, lr}` and every `pop {r7, pc}` in the function grow the handed
   registers in cc's list order; promoted parameters gain one entry load
   after `mov r7, sp` at the shifted offset (the hidden-word extra rides the
   literal that is already there - the shift is uniform over every offset
   above r7, so the pass never needs to know which word is the hidden one).
7. Harvest sweep last: mirroring cc's flush-time peep, the stage A rounds
   run again AFTER the trim sweep, so the existing rules harvest promote's
   new `mov` traffic after the frame passes have seen the grown-but-unfolded
   lines - exactly cc's order. In that final sweep the two dropped zero-hit
   rules `peep_hsrc` and `peep_tohi` are re-fingerprinted over the
   post-promote corpus and re-adjudicated on their measured hits (phase 21's
   rule law: rules ship on fingerprints, not on hope); they are gated on
   `npro > 0` in cc precisely because they only fire after promote.
8. Stage interaction: trimframe runs after promote and its prologue guards
   must recognize the grown `push {r4, r7, lr}`-shaped list and promote's
   entry loads sitting inside the trim anchor's five lines (recognition
   work, not a new license; its `sub sp, #sz` reasoning is about the
   reservation, which neither touches). The direct-`-c -O` leg parked by
   phase 21's final review rides this phase's test matrix.

### 2. The measurement close-out (same law as phase 21, one number better)

Every PC gate re-runs green with the promoted goldens; the kbench board
matrix re-runs (owner-gated, one leg at a time, after the PC gates) and its
before/after is the phase's report line: `kiln-O/cc-O` board ratio and text
size, against phase 21's 1.85x and 5.6x. The ladder's section 2 and verdict
text are restated with the new numbers, keeping the old ones as the before
column. If the probe (below) or the honest measurement says the corpus does
not pay, the phase stops with the ladder recording that - a measured no-go is
a shipped result, per the phase-21 precedent of the thirteen dropped rules.

## The Task-0 probe (go/no-go, before any optk code)

A fingerprint extension (the `tools/fingerprint_opt.py` pattern) over the
current `kiln -O` output of the whole corpus - the 17 port apps, `edit`, the
kiln cases, the kbench twins - counting per function: plain-slot candidates
(law 1), availability of each pool register (law 2 both variants, law 3's
clobber table), calllive survivors (law 4), the top-5 selection that would
fire, and the predicted line delta (deleted slot `ldr/str` against added
`mov`s, entry loads, grown push/pop, and the parameter-shift rewrites).
Output: the projected assembly delta over the ports suite with per-app rows,
PLUS the same projection for the `libt2.a` members (built `kiln -c -O`),
plus the trampoline clobber table as a checked-in file. Go/no-go at 3%
projected suite-wide text reduction; below that the phase becomes the probe
plus a ladder note and closes. The controller approves the KEEP list of
promote variants (bracket law yes/no, hsrc/tohi re-admission) from the
probe's table before stage B is written.

Second gate, the owner's ruling at the builder check (probe decides): the
`-O` build of the `libt2.a` members is IN this phase if the member projection
justifies it - the gate fires on the probe's own numbers, weighed per app for
the apps that link the archive, since the hot string helpers (`argz`/`rec`/
`msg`) are exactly the traffic promote harvests and app windows bolted onto
plain helpers would let an unoptimized library half pin the headline ratio.
When it fires, the Makefile gains `kiln -c -O` for the members and the member
baselines re-bless in this phase, guarded the way phase 20 guarded the
stdout law: byte-frozen plain faces unmoved, the digest-equality law and the
board legs certify behavior, and the linked-face A/B runs on both sides. When
it does not, the members stay plain, and the ladder's follow-up register
carries the library half with the probe's size on it.

## Non-goals

- No `licm`, `sprel` or `frameless` mirror (the sz==0 dismantle stays parked).
- No emitter-side (approach C) work: the semantic-escape refinement stays the
  named follow-up, re-scoped now to "promote what text-side refusal makes
  conservative" - the spec records it, this phase does not build it.
- No float register bank (no float type exists in kiln).
- No more than five core registers: r8 and r9 are owned by the dispatcher and
  the data base; AAPCS leaves nothing else callee-saved.
- No change to the plain (flag-off) emit face, to the prelude, or to any
  `.kiln` source except none.
- No kernel, cc or board-side change of any kind.

## Freeze list and gates (phase 21's, unchanged in kind)

- Flag-off emission byte-frozen: the plain goldens, all 495 `check_kiln`
  cases, `editk.bin` (`227f09f8...`, 37865 B) unmoved.
- `tests/ports/optasm/` and `tests/kiln/golden-opt/` are BLESSED from the
  `-O` face and re-blessed this phase; poison pins keep `-O == plain` where
  no rule may fire; the correctness law stays the run A/B: `check_ports` 228
  cases byte-identical on both faces, `check_edit --pc` 14, `make` 57,
  `check_ref` 38/0, sanitizer clean, soup `--opt` clean.
- `check_kiln --opt-asm` gains promote cases (the shapes above, each pinning
  one law: escape kill, availability refusal, shift, entry load, grown
  lists, trimframe-after-promote) and its ledger line restates the suite
  total against phase 21's 555091.
- `kiln.bin` baseline restates once at close-out by the forced committed-cc
  double build, recorded with size and sha256; `editk.bin` must not move.
- Board legs at close-out, owner-gated, one at a time: `--selfhost` (seven
  tools IDENTICAL), `check_ports --board`, `bench_kiln --board` (digests
  equal, then the matrix). `check_edit --board` rides if edit's `.s` moved.

## Calls I made (the owner may overrule any)

- Stage naming: promote is stage B, trim stays C, the harvest sweep closes
  (the builder check's correction: cc's verified order at stmt.c:390 is
  peep, promote, frame passes, harvest peep at flush - an earlier draft of
  this spec had the harvest between promote and the frame passes and this
  bullet justified it with a wrong reading of cc; the builder check caught
  both, and the spec now mirrors cc's real order).
- One arm in `optk.c` (no new file): promote shares the line arrays, the
  barrier logic and the label tables; splitting the file would share them by
  extern. Bootstrap law: optk.c stays inside the committed cc's subset.
- Entry loads for promoted parameters go after `mov r7, sp` (the shifted
  incoming offsets are readable there), matching cc's phold loads' position
  in effect.
- The go/no-go threshold is 3% suite-wide text reduction: low enough that
  even a modest promote pays for its goldens churn, high enough that a corpus
  which refuses promotion stops the phase instead of blessing 17 churned
  goldens for noise. Adjust only with a probe number, not before one.

## Risks, named

1. Availability too scarce: if the probe says call-sites' r4 brackets are
   rejected and the bodies also use r5/r6 widely, the pool shrinks toward
   r10/r11. Mitigation: the bracket-law variant, and two registers still
   harvest the hottest slots (cc's selection is weight-ordered).
2. `blx r8` trampolines may clobber more than the recon's r0-r3 reading.
   Mitigation: the probe derives the table from law 3's three authorities
   before any rule relies on it - the kernel side of the syscall leg is
   already proven (CTX_FRAME, cc's `iscall`, the self-host fixed point),
   and the trampoline bodies are kiln's own emitted code; a genuinely
   unknown clobber still means the register is refused, not assumed.
3. Uninitialized-slot divergence: a promoted local read before its first
   store would read register garbage against stack garbage. The A/B law
   catches it empirically; the probe additionally counts candidates whose
   first text use is a load (kiln's ownership discipline is expected to make
   that zero; a nonzero count names it before the rewrite ships).
4. Trimframe interaction: the grown push must not defeat trimframe's guards
   (law 8's recognition update) or shift `sub sp` reasoning - the trim sweep
   runs after promote and its guards see grown lists.
5. Goldens churn: re-blessing 17 ports + kiln goldens is where mistakes hide;
   the poison pins and the both-faces A/B are the phase-21 net, unchanged.
