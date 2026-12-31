# Kiln phase 37: loop and bounds probe

## Goal

Price the remaining loop-invariant work and the runtime-bound case before
changing the optimizer. The loop-hoist pass landed at `a1a25ec`; this phase
starts from that merged state.

## Current hypothesis

Rule 37 still recognizes constant limits only. Argwalk has a runtime length
(`L = len fb`) and a `while (m < L)` loop, so that check is a candidate for a
conservative proof rather than a general alias-analysis project.

## Ruled out for the first pass

- General LICM, alias analysis, or hoisting through stores.
- Changes to existing app or case goldens before a probe identifies a safe
  shape.
- Board runs before the PC checks and a measured reason to run them.

## Next step

Collect the rule 37 and loop-shape probe results, then write an implementation
plan only for a shape that can be proved safe. If no safe shape pays, close this
as a no-go with the measurements. The handover merge-state fix is already in
this branch.
