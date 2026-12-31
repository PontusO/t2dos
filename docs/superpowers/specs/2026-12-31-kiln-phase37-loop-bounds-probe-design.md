# Design: kiln phase 37 loop and bounds probe

2026-12-31. Branch `kiln-37` cut from main `a1a25ec`.

## Intent and why

Phases 35 and 36 left work that is repeated on every loop trip. The narrow
loop-hoist pass at `a1a25ec` handles only direct `[r9, #N]` loads in a small
set of simple loops and leaves argwalk assembly unchanged. Rule 37 still
recognizes constant limits, while argwalk has `L = len fb` followed by
`while (m < L)`.

The probe found a narrow candidate: argwalk's `-O` head and `fb[m]` guard read
the same direct `[r9, #1044]` length word, and the loop has no memory write.
This phase pins that shape and extends rule 37 only if the same-word,
memory-quiet, CFG, and counter proofs all hold. The `-Os` `addw`/`ldr` form is
left alone.

## Goals

- Measure the remaining invariant-load and runtime-bound shapes.
- Add a focused `-O`-only rule 37 extension for identical direct length-word
  loads when the loop proof supports it.
- Pin positive and refusal fixtures before changing the optimizer.
- Keep a failed or uncertain proof on today's bytes.
- Record the result in `docs/NOTES-phase37.md`.

## Non-goals

- General LICM, alias analysis, or hoisting through stores.
- Broad changes to existing app or case goldens.
- Board runs before the PC checks and a measured reason to run them.
- Merge or push without a separate owner instruction.

## Approaches

1. **Focused same-word rule (picked).** Recognize the same direct `[r9, #N]`
   load at the head and guard, prove the loop is memory-quiet, and keep all
   existing counter and CFG checks. This is the smallest safe change and does
   not need general alias analysis.
2. **Emitter length snapshot.** Give the head and guards one immutable length
   value. This could cover more shapes, but it is a larger interface change
   and is deferred.
3. **Broaden the loop hoist or stop.** More hoist shapes need a larger CFG and
   liveness proof. If the focused rule cannot pass its fixtures, leave the
   optimizer unchanged and record the refusal.

## Constraints

- Fail closed: an unreadable line, unknown branch target, possible write to
  the bound, or uncertain CFG leaves the loop alone. A register-register
  compare is not enough: the head and guard must prove the same value, and the
  value must be invariant for the whole loop.
- Plain and `-Os` output stay byte-identical. The new rule is `-O` only and
  needs its own fixtures and golden review.
- Existing app and case goldens stay frozen unless a new fixture proves a
  deliberate exception.
- Use the existing PC checks for the probe. Board and self-host validation are
  separate later legs.

## Validation

- Run the read-only probe and save its output or command in the phase notes.
- Re-run `make`, `make check`, `check_kiln.py --pc`, and
  `check_kiln.py --opt-asm` after any code change.
- Compare argwalk output digests before timing it; a timing number without
  equal digests is not a result.
- The implemented same-word rule has positive and length-clearing refusal
  fixtures. Their `bless-plain` contracts pin both optimized and plain
  assembly. PC checks and the seven-tool self-host check pass; no separate
  board leg has been run.
