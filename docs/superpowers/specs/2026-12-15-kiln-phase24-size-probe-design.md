# Kiln phase 24 design: the size probe - three columns, one gate, the ledger decides

Date: 2026-12-15. Branch: `kiln-24` from main at spec-commit time. Owner axis
ruling for this phase: with the `-Os` face shipped (phase 23), optimization no
longer has to serve one track; **this phase spends on SIZE, graded on the
`-Os` face**. Time is regression-guarded only, and the drift law holds: any
time comparison re-times its baseline IN-SESSION (HANDOVER 0ai.).

## Why

Phase 23 closed with the card's answer: promote shipped on `-O` and the
1.83x board time gap held - time and size have decoupled, and the remaining
quality story is the 5.55x SIZE gap (kiln `-O` 23692 B vs cc `-O` 4268 B on
the kbench twins), 93% of which is per-line codegen, not the prelude floor.
The owner's direction: chase the size side through the `-Os` face, where a
size rule earns its bytes without paying for a speed claim.

The phase is a probe first (the phase-21/22 discipline: measure before
writing the pass). Recon has already corrected one false premise that this
spec rests on:

- cc's `licm.c` is NOT a load-hoisting pass. It refuses `ldr`/`str` (no
  alias analysis) and hoists only **address/value math** - `mov/movw/movt/
  movw.16/add/adds/add.w/addw/sub/subs/subw/mul/muls/lsls/lsrs` lines that
  READ the r9 data base - out of a loop, rewriting the body copies to consume
  the hoisted registers (licm.c `licm_mnem`, `licm_rtext`'s two-NUL base
  mark, `licm()` pass 1/2, `licm_ok`, `licm_to`).
- Half of `licm.c` is already in kiln: the harvest peep folds `peep_hsrc`/
  `peep_tohi` are optk rules 15/16. What is genuinely unported is the
  hoist itself.
- kiln materializes globals as `addw r0, r9, #N` and tor9 folds the pair
  into `LD/ST r?, [r9, #N]` when the offset and use site allow (optk.c:23,
  :895). The residue tor9 CANNOT fold - an address used by several readers,
  a far offset, a value carried across a call - is exactly what licm hoists
  in cc. Whether that residue is big enough to own a phase is what the probe
  measures, not what this spec assumes.
- kiln has loop-region recognition to imitate, but not to ride: `pm_weights`
  finds "a branch back to t loops t..i" and weights depth x8 (optk.c:2277,
  2302), but it is stage-D speed-face machinery (computed inside the promote
  pass), so a size-set `-Os` rule cannot call it. **The one authoritative
  region law for BOTH probe and shipped rule is the licm mirror itself**:
  the `c..b` region as cc builds it - `c` walking back over branches that
  land on the head's test (licm.c:158-163) and pass 1's `outl[]` entry
  fixpoint, which `pm_weights` has no counterpart for. Where the two
  disagree (lines in `c..hl` are in licm's masks but outside pm's region -
  a real difference, since kiln's `peep_br` makes the branch-to-head-above-
  label shape exist on `-Os`), licm's region wins, recognized fresh; pm's
  citation above is only evidence that branch-back recognition is expressible
  in this codebase.

## Goals

1. `tools/fingerprint_size24.py` - one command, reproducible census (the
   fingerprint_promote law: every table in NOTES matches its printed output;
   `--emit` writes the corpus it read), over the app corpus compiled on the
   **`-Os` face** (17 apps + the five kbench twins), three columns:

   - **Column 1 - LICM mirror.** Law-for-law port of cc's hoist over the
     `-Os` text; candidates are `licm_mnem`-class lines that read r9; the
     kill/ok conditions mirrored (wmask read-before-write, the call rule for
     r0-r3/r12, the push/pop stack law, the no-out-of-loop-branch walk from
     licm pass 1, the never-move-twice mark). **The byte model, corrected by
     the builder check:** one static hoist is byte-NEUTRAL-to-NEGATIVE - cc
     keeps the body line (rewritten in place, same length, `licm.c:376`) and
     ADDS a copy above the head (`licm_to`), so a mirrored hoist alone is
     roughly +1 line; the cc byte win is entirely DOWNSTREAM, realized only
     by folds that kill the now-dead `movw/movt` pair and fold the readers.
     On `-Os` those monetizers are OFF by the phase-23 axes law (`peep_hsrc`/
     `peep_tohi` and promote are speed-set; `peep_dce` is the parked 0/224
     keep-or-drop). So the probe prints TWO projections per app, kept
     separate and never blended: (1a) `static` - the licm law alone, expected
     ~0/negative, which is a valid column-1 KILL finding; and (1b)
     `reachable` - the hoist PLUS a model of which currently-disabled folds
     become reachable and are licensed to fire on `-Os`, with the fold set
     it assumes spelled out line by line. The SIZE gate is pre-registered
     against ONE NAMED projection after both print. Column 1 is KILLED by
     the `static` number alone unless the owner then licenses monetizing the
     hoist with a speed-set fold on `-Os` (which re-opens the phase-23 axes
     ruling and `peep_dce`'s keep-or-drop) - so that specific win-path is a
     BACK-TO-OWNER fork, not something this phase grants itself. Register
     contract: column 1 censuses candidates under the SAFE law (the hoist
     lands in the line's own destination reg, r0-r3, inheriting licm's
     clobber/call/push-pop refusals, zero new ABI risk); the callee-saved
     variant (hoist into r4-r6) is reported as a SEPARATE, clearly labeled
     upper-bound fiction with a per-function prologue-growth byte term,
     because on `-Os` it diverges from the plain-`libt2` link contract and
     cc's own hoist only terminates through `promote()` - which `-Os` lacks.
     The r7 (frame base) variant likewise stays a labeled fiction (cc's law
     is r9-only), phase-22 far-locals style.
   - **Column 2 - trap-branch census.** Count the bounds/OOM trap idiom
     (the check + its `b<.cc` to the trap label) per app in the `-Os` text,
     and classify provability text-side ONLY: constant index under a literal
     bound, loop counter with constant bounds, just-pushed length. The
     column reports the ceiling (all checks) and the text-provable slice,
     and states plainly which classes need an emitter-side `@prom`-style
     channel before any rule could act - column 2 prices a FUTURE emitter
     phase, it is not implementable this phase as an optk rule.
   - **Column 3 - chores.** Measured counts for the parked size items:
     park-decline windows that a SHRINK+park law would widen (the 121-
     window figure restated at this head, trace id 12), `sz==0` frame-
     pointer pairs (`mov sp, r7` / `mov r7, sp` kept by decision), and the
     `peep_dce` keep-or-drop question re-censused. Each with its projected
     ledger bytes.

2. A verdict note in `docs/NOTES-phase24.md`: which column wins the ledger
   and what ships - the probe can kill any column cheaply, column 1
   included (if tor9 already folds kiln's loop address math to near-zero,
   say so and the phase shrinks to column 3 or stops).

3. Implementation of the winning column ONLY, after the owner pre-registers
   the SIZE gate on the probe's printed numbers: the gate is a percent of
   the `-Os` app-corpus ledger bytes (the 17-app `.s` total on the `-Os`
   face), same pre-registration ritual as phases 22/23. The probe's own
   output, not the author's hope, sets the threshold conversation.

## Non-goals

- No time claim anywhere. `-Os` is the size face; time legs are the
  regression guard only.
- No `-O` behavior change beyond what the AXES LAW forces: a size rule
  rides BOTH faces (`-O` is the speed-union-size set), so `-O` faces and
  `-Os` faces both move; plain stays byte-frozen (check_ref, `editk.bin`
  `227f09f8`/37865, plain `libt2.a` `c90178bb`/2874).
- Column 2 is priced, not built: emitter channels are out of this phase.
- No board legs unless the shipped winner changes linked bytes, and then
  the owner-gated one-at-a-time ritual applies; any card link of `-O`
  stages `build/lib/libt2o.a` first (standing reminder).

## Constraints (inherited law, restated because they bind hard here)

- Goldens grade every face: `check_ports --pc` 228/0 plain and `--pc --opt`
  456/0 on both faces; an optimized face may change HOW, never WHAT.
- `-Os` was byte-pinned since phase 23 as the old co-aligned set; THIS
  phase is the sanctioned re-pin: pins move only where the winning rule
  fires, every moved line mechanically attributed with zero residuals, and
  goldens blessed from the reference face only.
- Bootstrap: nothing here touches toolchain sources; optk.c must stay in
  the committed cc's subset (it already is; a new pass is still checked by
  building with the committed cc + `build/ref/cc`).
- `kiln.bin` restates via the forced committed-cc double build; the receipt
  (sha256/size) rides the docs since `root/bin` is gitignored.
- Time gates, if ever quoted, re-time their baseline in the same session.

## Approaches (considered, with the pick)

1. **One probe, three columns (PICK).** Mirrors how phases 21/22 worked: the
   instrument is cheap, the columns share the corpus loader and the
   loop/barrier recognition, and the owner gates on printed numbers. Trades
   a slightly bigger task 0 for the chance that the census reorders the
   phase - phase 22's most valuable output was a NO-GO that saved four tasks.
2. **Commit straight to the LICM port.** Saves the probe's column 2/3 work
   but bets the phase on the one column recon flagged as possibly already
   tor9-eaten. Rejected: the cheap kill option is the point.
3. **Commit to bounds-check elision.** Likely the bigger pot, but the proof
   is emitter knowledge (the `@prom` lesson): it would make this an emitter
   phase with a much larger surface. Rejected for now; column 2's census is
   the on-ramp if it wins big enough to justify its own phase.

## The how, as decided

- Probe: `tools/fingerprint_size24.py`, fingerprint_promote's structure
  (dual-gated report, `--emit`, checked-in corpus digest). Read-only over
  `.s` text produced by `check_kiln --opt-asm`'s existing plumbing; it
  imports nothing from optk.c (text mirror), so its laws are pinned by
  fixtures the way fingerprint_promote's are.
- Winning-column implementation (shape only until the probe reports): as a
  new optk rule id (next free id 17+) in the SIZE set - fires on `-Os` and
  `-O` alike - with `## opt:` fixtures graded under all three faces on qemu
  against the plain-graded expectations, and the existing fold-shape
  detectors extended. **License boundary (builder-check Q4):** the shipped
  rule is SELF-CONTAINED - it rewrites its own consumers as part of its
  firing (that extension of the fold-shape detectors is inside its license),
  and it does NOT open a new post-pass seam in `opt_pass`. Today `-Os` runs
  no post-rule peep sweep (the harvest re-run is gated on rule_face(15/16));
  if the probe's `reachable` projection only pays with a late sweep on
  `-Os`, that sweep fires other rules too, moves pins outside the winning
  rule, and collides with the zero-residual attribution law - so enabling
  it is a NAMED BACK-TO-OWNER fork with its own attribution story, never a
  builder's free choice.
- Receipts at close: `make`, `make check`, `check_ref` 38/0, `check_kiln
  --pc` + `--opt-asm` (every moved pin attributed), `check_edit --pc` 14,
  `check_ports --pc` + `--pc --opt`, `check_basic --pc`, `check_libs`,
  `bench_kiln --pc` digests equal, freeze hashes; ladder + HANDOVER +
  NOTES-phase24 records.

## Left to the builder

Exact candidate-pattern spellings per kiln dialect (the `.w` forms, `addw`/
`subw` split, `ldr.w` far forms as they appear post-promote), the byte-cost
model constants (2/4-byte encodings per spelling class, per phase 22's
encoding law), trap-idiom label detection details, and the NOTES table
layout - all pinned by probe fixtures at implementation time, not here.
