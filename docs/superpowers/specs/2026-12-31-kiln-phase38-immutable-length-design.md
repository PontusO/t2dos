# Design: kiln phase 38 — emitter-backed immutable length

2026-12-31. Proposed branch `kiln-38`, based on the current local `main`
`2eae5da` (the phase-37 close-out; the code merge is `ab3382e`).

## Intent and why

Phase 37 proved a narrow assembly shape: the loop head and the `fb[m]` guard
must read the same direct `[r9, #N]` length word, and the loop must be memory
quiet. Argwalk still reloads the Buf length in its guards. The emitter knows
more than the assembly does: it can see that `let L = len fb` saved a length
and that a later `fb[m]` guard belongs to the same Buf.

The goal is to use that emitter knowledge without weakening the runtime
bounds rule. A register-register compare alone is not enough, and metadata
alone is not proof that the length stayed the same.

## Goals

- Start with a read-only probe of the remaining loop shapes.
- If the probe finds a safe shape, let the speed-face emitter reuse a saved
  `len fb` value for the matching loop head and guards.
- Keep the first rule to a direct Buf name, a scalar counter, and the same
  counter in the guard. Do not attempt general alias analysis in this phase.
- Record a measured refusal if the probe does not support a safe change.

## Non-goals

- General LICM, hoisting through stores, or arbitrary register-register
  compares.
- General Buf fields, borrows, arrays, or alias tracking.
- A new runtime length word, a new syscall, or a change to Buf semantics.
- Broad changes to existing app or case goldens.
- `-Os` `addw`/`ldr` forms in the first implementation.

## Approaches

1. **Emitter snapshot proof (picked).** Use the AST and symbol identity to
   associate `L = len fb` with the loop and its guards. Under `-O` only, emit
   the guard from that saved value after a conservative proof that neither
   the value nor the Buf length can change. This uses knowledge the emitter
   already has and avoids asking the optimizer to infer provenance from
   registers.
2. **Text metadata channel.** Add a stripped `@len` channel and consume it in
   `optk`. This is a fallback if the emitter cannot preserve the association
   through its passes. It needs careful pass-order and rewrite rules; phase 37
   showed that annotations can be lost when lines are promoted or deleted.
3. **Broader assembly or LICM proof.** Defer. It needs a larger CFG, liveness,
   alias, and store proof and is not a safe first step.

## Probe contract

Task 0 is read-only. Use temporary instrumentation or a separate probe script;
do not change the committed optimizer to make the probe pass.

For each `while` loop, report:

- whether the condition names a scalar bound;
- whether that bound was defined by `let L = len fb` with a direct Buf name;
- whether the counter and guard use the same index;
- whether the body can write the bound, the counter, the Buf header, or an
  alias; and
- whether calls, borrows, nested loops, or uncertain control flow are present.

Include `range41`, `range42`, and the loops in `tests/kbench/argwalk.kiln`.
Save the result and the exact probe command in `docs/NOTES-phase38.md`.
Do not run a timing comparison until the before/after output digests match.

## Proposed implementation if the probe passes

- Record the `L`/`fb` association in emitter-side AST or symbol data, not in
  assembler output. Do not add a runtime snapshot word.
- Under `optSpeed` only, emit matching guards from the saved `L` value when
  the proof holds. The head and guard must denote the same value on every
  iteration; otherwise leave the original emission alone.
- Refuse any write to `L` or the counter, any `push`/`clear`/`reserve` or call
  that can change the Buf, and any borrow or alias that the scan cannot prove
  unrelated. Scalar stores are allowed only when the write set proves they
  cannot touch `fb` or its header. If that proof is not ready, keep the body
  memory quiet instead of relaxing the existing safety check.
- Keep plain and `-Os` byte-identical. Existing goldens stay frozen unless an
  argwalk `-O` change is a deliberate, reviewed exception with before/after
  assembly and equal output digests.
- Do not remove a guard from a register-register compare or from metadata
  alone. The emitter proof and the existing CFG, counter, flag-dead, and
  writeback checks must all hold.

## Correctness law

A guard may be removed or given the saved bound only when that bound is equal
to the Buf's live length at every reached guard. Any possible length write,
call, borrow alias, counter write, or uncertain CFG refuses the whole loop.
`range42` must continue to trap with its current message and exit code.

## Validation

- Task 0 probe and its recorded candidate/refusal counts.
- New positive and refusal fixtures for the exact accepted shape, plus the
  existing `range41` and `range42` runs on plain, `-O`, and `-Os`.
- `make`, `make check`, `check_kiln.py --pc`, `--opt-asm`, `--bump27`, and
  `--asan`; run the library, BASIC, editor, and optimized-port legs affected
  by the change.
- Argwalk before/after `-O` assembly and output digests, then a board twin if
  there is a measured reason to run one. Run the focused board fixtures after
  the PC checks.
- If kiln sources change, run the seven-tool self-host check and keep the
  changes inside the committed compiler's bootstrap subset.

## Exit criteria

Either a narrow rule passes all checks with reviewed fixtures and measured
argwalk results, or the probe records why no safe rule was found and leaves
the optimizer unchanged. A failed or uncertain proof is a valid result; it is
not a reason to broaden the rule.
