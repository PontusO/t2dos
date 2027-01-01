# Design: kiln phase 39 — immutable length in context

2027-01-01. Proposed branch `kiln-39`, based on the current local `main`
`0a3eaaf` (the phase-38 merge; the proof itself landed in `94f158b` and
`c6c6f02`).

## Intent and why

Phase 38 proved a narrow straight-line shape: a saved `let L = len fb`
dominates the loop head, the body is quiet, one unit latch, and the only
indexed read is the proved `fb[m]`. When that shape holds, the emitter drops
the runtime bounds check on `fb[m]` — the header-length load, the compare, and
the trap branch go away as a pair (emit.c 2522-2530).

Argwalk's two hot loops — 43 (`while (m < L)`, the strcmp walk) and 56
(`while (j < L)`, the digit parse) — are the loops that should gain, and they
still carry the bounds check on every pass. The phase-38 NOTES put the gap on
the conditional `break` inside those loops. That attribution is incomplete,
and this spec corrects it: the committed code refuses both loops at several
gates earlier, before the break is ever looked at. The fix is bigger than the
NOTES read, but it is still the same proof — widened to work in context:
nested inside other loops, inside `if` arms, with calls elsewhere in the same
function.

## Goals

- Probe first (Task 0): measure the real gate stack that stands between
  argwalk's loops 43/56 and eligibility, against the committed code, and
  record it in `docs/NOTES-phase39.md`.
- Then widen the len38 proof so 43/56 are admitted, keeping:
  - the length-capture requirement (`let L = len fb` on a direct non-param
    `KBuf`),
  - the guard recording (the exact `fb[m]` node, pointer identity),
  - the elision being the bounds-check pair, nothing else.
- Keep loops 33/35/40 refused: their bounds are a literal or `argc()`, not a
  saved length.
- Argwalk's digest (`check 758925` via `tools/bench_kiln.py`) must hold;
  timing is compared against a baseline re-timed in-session.

## Non-goals

- Not a general LICM or alias pass. The proof stays shape-based.
- No rule-19 negative-stride work (no measured payoff).
- No `@len` text-metadata channel (see Approaches).
- Body grammar stays narrow: no `continue`, no `else` arm, no nested `if`,
  nothing in a break arm but the `break`.

## Approaches considered

1. **Extend the len38 proof in context — chosen.** The emitter already holds
   the AST and the window machinery; widening eligibility and the window is
   local work in `emit.c`.
2. **Extend the assembly-level `range_word_pass`.** Rejected: assembly cannot
   see that `L` came from `len fb`. In argwalk the enclosing loop's bound
   comes from `argc()`, and an assembly-level pass has no provenance to lean
   on.
3. **A `@len` text-metadata channel.** Rejected: the proof must happen
   emitter-side anyway, and phase 37 showed annotations get lost between
   passes.

## What the committed code actually refuses (the correction)

The gate stack, in the order it fires (all in `src/kiln/emit.c`):

1. **Function-wide alias risk** (`len38_cand` line 1796 calls
   `len38_alias_risk`, 1668). It scans the whole function. Two things in
   argwalk's `main` trip it: `arg(i, fb)` — builtin 201, contract `iM`, and
   the `M` position is refused at line 1650 — and the prelude calls
   (`put_int`, `print`), which are not builtins, so `builtin_num < 0` refuses
   them at line 1645. Either one refuses every loop in the function before
   shape is ever considered. This is the first gate, and the NOTES never
   mentioned it.
2. **Eligibility** (line 1852): a loop is a candidate only when
   `straight && !len38prefix_bad && !len38depth`. Loop 43 sits inside loops
   40, 35, 33 (`len38depth > 0`) and inside two `if` arms (an `if`'s children
   are collected with `straight = 0`, lines 1863-1864). Refused twice over.
3. **Empty prefix**: prefix events are recorded only when `straight`
   (1872-1875). A candidate inside an `if` arm arrives with an empty prefix
   and fails the `let L = len fb` / `let m = 0` scan (`li < 0 || mi < 0`).
4. **Body grammar** (1730-1744): `if (...) { break; }` is an `NIf`;
   `len38_body_stmt` accepts only `NAssign`/`NLet`.
5. **Expression grammar** (1704-1728): only `TPlus` arithmetic and the exact
   `fb[m]` index are accepted. `fb[m] != tb[toff[k] + m]` needs `TNe` and
   indexes into `tb`/`toff`; loop 56's `v * 10 + (c - 48)` needs `TMul` and
   `TMinus`.

The NOTES' "conditional break" line is real but sits behind gates 1-3. Phase
39 has to widen eligibility and the window, not just the body rule.

## The window law (correctness)

A candidate loop head `m < L` and guard `fb[m]` may drop the runtime bounds
check when all of these hold:

- **W1 capture.** A `let L = len fb` in the window, `L` a direct scalar,
  `fb` a direct non-param `KBuf`. This requirement does not move: loops
  33/35/40 (literal or `argc()` bounds) stay refused here.
- **W2 shape.** Head is `m < L`, both direct scalars; `m` initialized to `0`
  in the window; the final statement is the unit latch `m = m + 1`.
- **W3 quiet window.** Every path from the last execution of
  `let L = len fb` to the loop head and the guard is quiet. Quiet means:
  reads; stores to scalars other than `L`; index stores into a direct
  non-param buf (contents change, the length word does not); the unit latch.
  Not quiet: any call, any borrow, a store to `L`, or a length-changing
  event (anything that could resize or reallocate a buf).
- **W4 re-entry.** Paths back through an enclosing loop's latch count. They
  are quiet as long as no hazardous event falls between the last `L`
  init and the head. A segment that re-passes `L`'s init resets the window —
  events before that init are irrelevant. In argwalk, `arg(i, fb)` runs at
  the top of loop 35's body, before `let L = len fb`, so it never lands
  inside a window.
- **W5 sibling absorption.** An `if` arm that is not on the candidate's path
  is safe when every path from its join back to the candidate head re-passes
  `L`'s init. Argwalk's `else` arm (the digit parse) qualifies: every path
  out of it goes through `i = i + 1`, loop 35's head, and back through
  `arg` / `let L`. An arm with a path back to the head that skips `L`'s init
  and holds a hazardous event refuses the candidate.
- **W6 flag-dead.** The elision removes the bounds-check load+cmp+trap-branch
  as a pair. Every remaining conditional branch must set its own flags:
  `emit_if` always emits `cmp r0, #0` before its branch (3566-3567), and the
  loop head emits its own `cmp` (3595-3596). The straight-line flag-dead
  argument (comment block 1596-1604) is rewritten to cover the branched
  body; Task 5 re-checks it against `emit_if`/`emit_loop`.

## Probe contract (Task 0, read-only)

- For loops 33/35/40/43/56: which check in `len38_cand`/`len38_collect`
  refuses first, and in what order. No code changes left behind; any debug
  printout is removed before the task closes.
- Confirm the alias-risk causes: `arg`'s `M` contract, and how `print` and
  `put_int` resolve (prelude fns — `builtin_num < 0`).
- Count window events per candidate against `LEN38PREMAX` (64) and
  `LEN38MAX` (8).
- Output: a table in `docs/NOTES-phase39.md` — loop, first refusing gate,
  causes, and whether widening that gate is sound within the proof's style.

## Proposed implementation (after the probe confirms the stack)

- **Task 1 — window collection.** Extend `len38_collect` to thread windows
  through `if` arms and nested loops: record events with window attribution,
  treat re-entry segments per W4, absorb sibling arms per W5. The `prebase`
  mechanics stay but become window-aware.
- **Task 2 — candidate gate.** Replace the function-wide `len38_alias_risk`
  with three parts: window-local call/borrow quietness (W3/W4), a
  function-wide `NBorrow` scan (borrow lifetimes are not locally provable,
  so the conservative scan stays), and the param alias check (stays — a
  borrowed `KBuf`/`KStructB` param is an alias from the caller). `arg(i, fb)`
  no longer refuses the whole function; a call inside a window still refuses.
- **Task 3 — body grammar.** Accept break-only `if` arms: `NIf`, no `else`,
  single child `NBreak`, condition from the widened expression grammar. The
  latch must still be the last statement (`len38_final_latch` unchanged).
- **Task 4 — expression grammar.** Add comparisons (`TNe`, `TLt`, `TGt`,
  `TLe`, `TGe`), logical ops (`TAnd`, `TOr`), scalar arithmetic (`TMinus`,
  `TMul`), and read-only `NIndex` reads on a direct non-param `KBuf`,
  `KArrByte`, or `KArrInt` base. An index whose base is
  `fb` but whose index is not the counter refuses; an index on any other
  direct buf or array is a read, not a recorded guard.
- **Task 5 — flag-dead re-check.** Rewrite the 1596-1604 comment block for
  the in-context shape and re-check the W6 argument.
- Guard recording stays unchanged throughout: `len38_guard` still matches
  the exact node recorded at proof time (1701-1703, 1901-1913).

## Validation

- New fixtures in the `range` style: a nested candidate with a break-only
  `if` arm (positive); a call inside the window (refusal); a sibling arm
  with a path back that skips `L`'s init and writes `L` (refusal); a re-entry
  through an enclosing latch (positive). `-O` asm pinned where the suite
  expects it (`check_kiln.py --opt-asm` style).
- Argwalk: PC digest `check 758925` via `tools/bench_kiln.py`; timing against
  a baseline re-timed in-session (the phase-23 drift lesson — never compare
  against an old table).
- Suites: `make`, `make ref`, `check_kiln.py --pc` (baseline 516 ok),
  `check_edit.py --pc`, `check_toolchain.py --selfhost` (seven tools
  identical). Board legs one at a time on the single serial port:
  `bench_kiln.py --board` for the argwalk timing, then `--selfhost`.
- Goldens: argwalk's `-O` asm is not pinned (it is a kbench twin gated on
  the digest), so no re-bless; existing `check_kiln` goldens must stay
  stable apart from the new fixtures.

## Exit criteria

- Positive: loops 43/56 admitted; digest holds; selfhost byte-identical;
  argwalk timing measured against the in-session baseline. The elision
  removes the header-length load, the compare, and the trap branch per guard
  read — a small per-iteration saving, and the first rule since phase 35 that
  can move the benchmark. A neutral result is reported as found, not hidden.
- Negative (allowed, recorded): if Task 0 shows a gate that cannot be
  widened without weakening the capture rule or the guard recording, write
  the finding into `docs/NOTES-phase39.md` and stop. No half-proofs.

## Corrections during planning

- **Read-rule kinds (Task 4).** The first draft said read-only `NIndex`
  reads allow only a direct non-param `KBuf` base. That is too narrow to
  reach the goal: argwalk's `tb` and `toff` are region arrays
  (`let tb = [byte; 64] in s;`), which parse to `KArrByte`/`KArrInt`, not
  `KBuf` (parse.c:831). Loop 43's guard condition is
  `fb[m] != tb[toff[k] + m]`, so the read rule must also accept
  `KArrByte`/`KArrInt` bases or the loop stays unprovable. Reads cannot
  change a length, so widening the base kinds is safe; the non-param
  (direct) requirement stays.