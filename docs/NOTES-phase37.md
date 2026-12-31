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

## Implemented rule

`range_word_pass` is a separate `-O` speed-face pass before relay creation. It
accepts only a simple `loop_shape` loop with the same direct `[r9, #N]` word
load at the head and guard, a memory-quiet body, a nonnegative counter that
only adds one, and no write to the counter or bound. It also refuses `r9`
destinations and `!`/post-index writebacks in the setup and body, so the base
register cannot change between the two loads. It removes the guard's compare
and branch when the flags are dead; the normal sweeps remove the dead load and
unused relay. Plain and `-Os` do not call the pass.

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
- The original `range_pass` was unchanged during the probe. The separate
  same-word pass below is the implemented extension; general register bounds
  still need an emitter/metadata contract or a separate immutable-length proof.

## Loop-shape probe

Command:

    build/host/kiln -O -S -o /dev/stdout tests/kbench/argwalk.kiln |
      grep -nE 'kL(80|82|97|101|116|131|133):|\[r9, #(1044|1052)\]|cmp[[:space:]]+r(4|10), r6'

The `-O` emission has the head bound loaded from `[r9, #1044]` into `r6`;
the `fb[m]` guard reloads that same word into `r2` and compares it with the
counter. The data word `[r9, #1052]` is already above the loop head. The
`-Os` face keeps the guard's length load in the loop and uses an `addw`/`ldr`
form, so any new rule must handle each face deliberately.

This is a candidate for a focused same-word, memory-quiet proof, not a reason
to accept arbitrary register compares. The implementation uses that proof and
leaves the argwalk assembly unchanged, so it makes no timing-improvement claim.

## Fixtures and validation

- `range41.kiln` is the positive same-word case: it exits `4` on plain, `-O`,
  and `-Os`. Its `-O` golden loses the guard, dead load, and unused relay; its
  `bless-plain` contract also pins the plain assembly.
- `range42.kiln` clears the length in the loop. The guard stays, all three
  faces trap with `kiln: index out of bounds: 1 (length 0)`, and its
  `bless-plain` contract pins the plain assembly too.
- `make`, `make check`, `check_ref.py`, the 516 kiln cases, 17 apps/202
  goldens/28 opt cases, 14 bump fixtures, 6 sanitizer fixtures, 12 library
  cases, 140 BASIC cases, 14 editor cases, and 456 optimized-port cases pass.
- `check_toolchain.py --selfhost` passes: all seven tools, including kiln,
  rebuild byte-identically on the board.
- Board: `range41` exited `4` and `range42` trapped with
  `kiln: index out of bounds: 1 (length 0)` and exited `1` on plain, `-O`, and
  `-Os` (six runs).
- `bench_kiln.py --board --only argwalk` passed with equal digests across all
  four builds. One run: cc 15264 ms, cc -O 5734 ms, kiln 16099 ms, kiln -O
  5865 ms. This is one run, not a stable benchmark claim.
- Argwalk's before/after `-O` assembly is byte-identical and both output
  digests are `check 758925`.

## Close-out

Merged and pushed to `main` as `ab3382e` on 2026-12-31. The focused board leg
and the seven-tool self-host check passed. The remaining general runtime-bound
work is deferred to a new phase.
