# Kiln phase 37: loop and bounds probe

## Goal

Price the remaining loop-invariant work and the runtime-bound case before
changing the optimizer. The loop-hoist pass landed at `a1a25ec`; this phase
starts from that merged state.

## Baseline (2026-12-31)

- `make`, `make host`, and `make check` pass.
- `check_kiln.py --pc`: 516 cases; `--opt-asm`: 17 apps, 202 goldens, 26 opt
  cases; `--bump27`: 14; `--asan`: 6.
- `check_ref.py`: 38 identical, 0 different.
- `check_libs.py --pc`: 12 cases; `check_basic.py --pc`: 140 cases with ASan
  clean.
- No optimizer code has changed.

## Current hypothesis

Rule 37 still recognizes constant limits only. Argwalk has a runtime length
(`L = len fb`) and a `while (m < L)` loop, so that check is a candidate for a
conservative proof rather than a general alias-analysis project.

## Ruled out for the first pass

- General LICM, alias analysis, or hoisting through stores.
- Changes to existing app or case goldens before a probe identifies a safe
  shape.
- Board runs before the PC checks and a measured reason to run them.

## Rule 37 probe

- `range_pass` accepts only an immediate head compare and an immediate guard
  compare (`src/kiln/optk.c:4078-4163`).
- Argwalk's `L = len fb` and the `fb[m]` guard are separate runtime values.
  The body scan checks counter writes, not whether the buffer length can
  change. Simply accepting `cmp rP,rB` would therefore be unsafe.
- A safe runtime-bound extension needs the same bound value at the head and
  guard, proof that it is invariant, and the existing CFG, counter, and
  flag-dead proofs. The narrow hoist pass cannot supply that proof for `-Os`.
- No rule 37 code changed. This shape needs an emitter/metadata contract or a
  separate immutable-length proof before an implementation plan is written.

## Next step

Collect the rule 37 and loop-shape probe results, then write an implementation
plan only for a shape that can be proved safe. If no safe shape pays, close this
as a no-go with the measurements. The handover merge-state fix is already in
this branch.
