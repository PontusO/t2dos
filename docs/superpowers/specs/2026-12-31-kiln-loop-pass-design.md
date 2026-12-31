# Design: kiln loop pass (invariant-load hoist, `-O` only)

2026-12-31. Branch `kiln-loop` cut from main `1bef6db`.

## Intent and why

argwalk is the one kbench twin still behind `cc -O` (1.03x at phase 35). Its
`m` loop reloads the buf's data word on every trip:

    let m = 0;
    while (m < L) {
      if (fb[m] != tb[toff[k] + m]) { break; }
      m = m + 1;
    }

The data-base load is invariant. The loop pass moves that direct global word
load above the loop head and uses a fresh register in the body. The length load
stays in the loop when its relay exit cannot be proved safe.

## Why not "port licm"

Phase 24 already measured a law-for-law licm mirror of cc's hoist, graded on
`-Os`: 5 hoists, +20 B static, and the reachable win only appeared if a
companion fold set were licensed onto `-Os`. The owner refused that, so it was
a measured kill. Two reasons it lost: each hoist costs a copy above the head
while the original line stays, so the win is downstream in folds; and cc's own
`licm.c` is a no-op because its liveness guards reject the marks its own pass
places.

This item is deliberately not cc's `licm` law and does not add `FOLDSET`.
It handles only direct `[r9, #N]` word loads, with a separate memory and CFG
proof. Porting address math or doing general alias analysis is out of scope.

## Goals

- Hoist a small number of loop-invariant direct global loads, `-O` (speed face)
  only.
- Move argwalk's data-base load off the repeated load path.
- Keep plain and `-Os` byte-identical to their existing output.
- Refuse a loop the pass cannot prove safe.

## Non-goals

- `-Os` and plain: no output changes.
- General LICM, alias analysis, or hoisting arbitrary address computation.
- Loops with calls, stores, writeback forms, or other memory side effects.
- Changing existing app or case goldens. Only the new loop fixtures get new
  goldens.

## Constraints

- Golden freeze: every existing `-O` app and case golden stays unchanged.
- Fail closed: an unreadable line, an unknown branch target, a store, a call,
  or a failed proof leaves the loop alone.
- The pass runs before `turn_loops()`, on the pre-turn unconditional-back-edge
  shape, and inserts before the head label.

## Approach (picked)

1. Recognise a simple innermost loop: an unconditional back edge to `h`, a head
   `cmp` and conditional exit, and the exit label immediately after the back
   edge. The head test must already use registers or an immediate; a head with
   lead loads is a different shape and is left alone. No outside entry or other
   backward edge may enter the region. Relay branches are resolved to their
   actual trap labels for this scan, so they cannot hide an outside entry.
2. Consider only exact `ldr rD, [r9, #N]` word loads in the body. At most two
   loads are hoisted per loop. The body must be memory-quiet: no stores, stack
   pushes/pops, calls, writeback forms, or writes to `r9`.
3. Use a three-state CFG walk for each candidate. A path that reaches a reader
   before the load, or reaches the back edge without running it, refuses the
   candidate. Readers are collected so their register uses can be rewritten.
4. Prove the old destination is dead on every exit which can bypass the load.
   Relay branches are handled through their relay metadata; a relay which reads
   the old destination refuses the candidate.
5. Allocate only caller-saved scratch registers `{12, 3, 2, 1, 0}`. The new
   register must be dead at the head and absent from the loop. Callee-saved
   registers need a separate save/restore proof and are not used.
6. Save the original line metadata, rewrite the selected readers, insert the
   new loads before the head, and rebuild label lookup. Any failure rolls the
   loop back rather than leaving a partial transform.

## Alternatives considered

- Port cc's `licm` law: refused above. It hoists address math and refuses
  `ldr`, so it would not touch this loop.
- Full alias analysis so loads can be hoisted in store-containing loops: a
  later phase. Too much for the win argwalk needs.
- Hoist every matching loop, including loops with head loads: this changed the
  existing `cpk`, `grepk`, and `mkdirk` goldens. The head-shape restriction
  keeps the introduction narrow and those goldens frozen.
- Do nothing: leaves argwalk behind. Rejected.

## Validation

- `loop39` pins two hoisted loads and their use in the loop comparison.
- `loop40` pins refusal when the body contains a store.
- `python3 tools/check_kiln.py --opt-asm` checks all existing app and case
  goldens plus both optimized faces and the new shape pins.
- The argwalk board twin is the performance measurement; the full PC and
  self-hosting checks must pass before the branch is committed.
