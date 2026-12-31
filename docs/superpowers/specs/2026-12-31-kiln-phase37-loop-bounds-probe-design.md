# Design: kiln phase 37 loop and bounds probe

2026-12-31. Branch `kiln-37` cut from main `a1a25ec`.

## Intent and why

Phases 35 and 36 left work that is repeated on every loop trip. The narrow
loop-hoist pass at `a1a25ec` handles only direct `[r9, #N]` loads in a small
set of simple loops and leaves argwalk assembly unchanged. Rule 37 still
recognizes constant limits, while argwalk has `L = len fb` followed by
`while (m < L)`.

This phase starts with a probe. It must show which remaining shape is safe and
worth changing before any optimizer code moves.

## Goals

- Measure the remaining invariant-load and runtime-bound shapes.
- Find a conservative rule 37 extension for a bound derived from the same
  buffer, if the emitted assembly supports the proof.
- Keep a failed or uncertain proof on today's bytes.
- Record the result in `docs/NOTES-phase37.md`.

## Non-goals

- General LICM, alias analysis, or hoisting through stores.
- Broad changes to existing app or case goldens.
- Board runs before the PC checks and a measured reason to run them.
- Merge or push without a separate owner instruction.

## Approaches

1. **Probe rule 37 first (picked).** Inspect the actual argwalk assembly and
   prove that the loop counter and bound come from the same buffer, with no
   write that can change the bound. This is the smallest possible speed win
   and does not need general alias analysis.
2. **Broaden the loop hoist.** Head loads, relay exits, and more registers
   need a larger CFG and liveness proof. Defer until the rule 37 probe has a
   result.
3. **Stop at the probe.** If no shape is both safe and useful, ship the
   measurements and leave the optimizer unchanged.

## Constraints

- Fail closed: an unreadable line, unknown branch target, possible write to
  the bound, or uncertain CFG leaves the loop alone. A register-register
  compare is not enough: the head and guard must prove the same value, and the
  value must be invariant for the whole loop.
- Plain output stays byte-identical. Any optimized-face change needs its own
  fixtures and golden review.
- Existing app and case goldens stay frozen unless a new fixture proves a
  deliberate exception.
- Use the existing PC checks; do not run board commands during this probe.

## Validation

- Run the read-only probe and save its output or command in the phase notes.
- Re-run `make`, `make check`, `check_kiln.py --pc`, and
  `check_kiln.py --opt-asm` after any code change.
- Compare argwalk output digests before timing it; a timing number without
  equal digests is not a result.
