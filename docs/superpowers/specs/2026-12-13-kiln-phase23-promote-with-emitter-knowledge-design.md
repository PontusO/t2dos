# Kiln phase 23 design: promote with emitter knowledge (approach C done right) + the flag axes

Date: 2026-12-13. Spec: this file. Prior art: phase 22 (`docs/superpowers/specs/2026-12-12-kiln-phase22-locals-in-registers-design.md`, probe `tools/fingerprint_promote.py`, `docs/NOTES-phase22.md`), ladder register item 1 (`docs/kiln-ladder.md` §5, incl. the owner's flag-axes ruling), `docs/HANDOVER.md` 0ah./0ag.

## Why

`kiln -O` is 1.85x cc `-O` on the board (2.09x qemu) and the named cause is promote: cc keeps up to five word-sized locals/parameters in r4, r5, r6, r10, r11; kiln reloads every local from its r7 frame slot at every access. Phase 22 measured the text-side mirror NO-GO and proved WHY: kiln's emitter accesses every local through an address materialization (`subw rX, r7, #N` then `ldr/str [rX]`, folded by stage A to `ldr/str rX, [r7,#-N]`), so cc's law-1 escape test (any address materialization kills the slot) textually escapes nearly every hot slot: 1284 escape lines against 278 candidates. The emitter, unlike a text pass, prints that address from a small set of named sites and knows which uses are real escapes. This phase gives promote that knowledge.

## What (intent, in one paragraph)

Under `-O` only, the emitter marks each local/parameter of each function as escaping or not, hands the flags to optk through a stripped side channel, and promote - the phase-22 law mirror, already verified twice against `src/compiler/regs.c` - rewrites non-escaping scalar slots into registers. promote is kiln's first speed-leaning rule (it grows push/pop lists and entry loads; phase 22 measured text can GROW), so the optimizer flags split by axes first: `-Os` = today's co-aligned set, `-O` = `-Os` + the speed set (promote). Success is TIME: kbench kiln `-O` median totals down against this spec's start; size is a reported side effect, not a promise.

## Goals

- `-Os` flag: today's rule set, byte-identical to current `-O` at split time; the CURRENT `tests/ports/optasm/` and `tests/kiln/golden-opt/` goldens become the `-Os` face pins (unmoved).
- `-O` = `-Os` + promote; promote rewrites selected non-escaping slots to registers per cc's laws with emitter-supplied escape facts; `-O` goldens blessed at close, diffed per app.
- Emitter escape flag: computed at check/emit time from EMIT-SITE CLASS, not dataflow: a scalar local is non-escaping unless an emit site hands its address out (argument-passing of compound names, `&name`, region/FFI shapes) or the name is compound (law 1 already refuses compound slots: their slot holds a header/address, only `subw`-free plain ldr/str slots are candidates).
- Task-0 count probe (population gate) with the phase-22 discipline: one command, deterministic, committed, every count reproducible.
- Time gate decides ship-or-revert of promote; the flag split ships regardless.

## Non-goals

- Native emitter register allocation (approach C taken all the way): no touching the r0-r3 scratch model or the slice/bounds scanners.
- Emitter shape change under `-O` (approach B): the plain emit path keeps printing `subw` pairs; no `ldr/str [r7]` emitted directly.
- Any change to `cc` (the C compiler) or to the plain flag-off faces of kiln.
- Board legs: PENDING, owner-gated one at a time; a board leg that links must stage `libt2o.a` first.

## Anti-goals

- A `-O` regression: any kbench twin slower by more than the harness's stated noise band (10% typical spread) without the digest law holding.
- A blessed-behavior lie: every `-O`/-`Os` face still grades stdout+stderr+rc against the SAME committed plain goldens (228/0 law), byte identity of flag-off emission unmoved, `editk.bin`/plain `libt2.a`/`root/` frozen.
- Channel leakage: an `@prom` (or whatever name lands) line in ANY output that reaches `as` or a `-S` file, flag anywhere.

## Constraints (binding, from the repo and phase 22)

1. Flag-off emission byte-frozen: `check_kiln --pc` goldens, `check_edit --pc`, `check_ports --pc`, `check_libs`, `make`, `make check`, `check_ref` identical 38 / different 0; `editk.bin` `227f09f8`/37865, plain `libt2.a` `c90178bb`/2874, `kiln.bin` moves ONLY via the compiler rebuild (it WILL move this phase: emit.c/optk.c change) and is restated at close by the forced committed-cc double build.
2. Bootstrap: `emit.c`, `optk.c` stay inside the committed cc's subset; selfhost fixed point survives (board leg, owner-gated, at close).
3. The `-O` correctness law: same committed goldens grade behavior on every optimized face.
4. Barrier laws from phase 21 (labels kept, directives/data hard barriers, window per function, movw/movt pairs indivisible, unknown shapes refuse).
5. Pass order per cc's verified pipeline (stmt.c:390): `build_lines; strip channel; peep(); promote; trim_frames(); peep() (harvest)` - trim's recognition must know the grown push list and promote's entry loads inside its anchor; the final peep is the harvest sweep (re-admit `peep_hsrc`/`peep_tohi` only if the post-promote firing census justifies them: phase 22 counted 417 hsrc + 71 tohi shape hits on the plain corpus).
6. Availability/clobber law = phase 22's measured variant C: pool r4, r5, r6, r10, r11 (never r7-r9); `bl` is NOT assumed AAPCS - refuse a register at a call site unless the callee closure proves it preserved (the slice/bounds scanners write r5/r6 unpreserved; refusing ambiguous sites cost -690 vs -706 B, i.e. nothing); the `blx r8` pool/alloc trampoline preserves r4-r11 (CTX_FRAME + cc iscall + selfhost authorities, phase 22 law 3); the syscall leg preserves.
7. Law 6b (kiln deviation, conservative): a slot whose first in-order body reference is a LOAD is not promoted.
8. Selection = cc's: weight x8 per `while`-nest level, cap, parameter -1, top 5 per function, cc pool order; frame shift `sh = 4 * npro` applied to every above-r7 literal of un-promoted names, hidden destination word (`-> buf`/`-> struct`, `extra = 4`) never special-cased - every above-r7 offset shifts by the same sh.
9. Commits ban em dashes; work notes in `docs/NOTES-phase23.md`.

## Approaches considered

- **A. Side channel (PICKED, owner's choice).** Emitter computes the per-symbol flag (emit-site class) and, under `-O` only, emits one metadata line per candidate slot immediately after the function label; optk strips the channel from output, promote consumes the flags. Trades: a new emit-optk contract (pinned by fixtures) for a small emitter diff and a promote mirror that is already written-verified in spirit (phase 22's laws ported to C inside optk, inside the bootstrap subset).
- **B. Emitter reshaping under `-O`:** non-escaping scalars emit as direct slot accesses from the start; promote reads honest text, no contract. Rejected: it edits the universal access path of `emit.c` at every store/region shape (file shared with the frozen plain face), needs escape knowledge BEFORE bodies emit, and buys the same win through a bigger blast radius. Kept as a named later cleanup if the channel is deemed ugly.
- **C. Native emitter allocation:** rejected in the owner conversation (scratch-model rewrite, r5/r6 scanner collision).

## Design

### 1. Flag split (lands FIRST, pinned before promote exists)

- `lex/main`: `-Os` accepted alongside `-O`; when both, `-O` wins (superset). `-O` semantics after the split = `-Os` + speed set; at split time the speed set is EMPTY, so `-O == -Os` byte-for-byte - pinned by running the current opt-asm goldens against BOTH faces.
- optk: the rule dispatch gains a set tag per rule (co-aligned today, speed empty); `opt_pass` gates by the active sets.
- Harness: `check_kiln --opt-asm` grades `-Os` (existing goldens, UNMOVED) and `-O` (equal at this point); `check_ports` gains a `-Os` leg mirroring `--opt` (both faces grade the same plain goldens); `bench_kiln` unchanged (still builds `ko` = `-O`).

### 2. Escape flag (emitter)

- At check time (or first touch), tag each local/param `Sym`: compound (array/buf/string/struct, `new ...`, `-> buf` dest usage) vs scalar; scalar names get `esc = 0` initially; every emit site that materializes an address OUTSIDE the two internal shapes (slot read pair; store park/pop idiom `var_addr/push/.../pop/str`) sets `esc = 1` for that Sym: `&name`, compound argument lending (`var_base`/B/S marks), region bookkeeping that stores the slot address into live memory, KBuf terminal, FFI/syscall out-shapes. Authority: the call-site census of `var_addr`/`var_base` in `emit.c` (phase 23 recon: sites at 189/190, 248, 409, 778, 1253, 1278, 1529, 2372, 2385, 2585-2587 - each classified in NOTES-phase23, unknown site = esc=1, refuse).
- Flag rides to optk ONLY under `-O`, as one line per candidate after the `NAME:` label:
  `@prom <off> <p|l> <w>` (frame offset, param/local, weight hint optional) - a shape `as` never sees: optk strips every `@` line before writing output; `-S` with `-O` shows stripped text; a fixture asserts zero `@prom` lines in any emitted `.s`/object path, both flags; the line is meta, not a barrier (it sits inside the window it describes).
- Plain (`-O`/`-Os` off): emitter path unchanged, zero bytes - proven by the frozen suites.

### 3. Promote (optk, C, bootstrap subset) - TWO steps: reattribution, then allocation

Controller ruling (2026-12-13, from the builder check; owner delegated the remaining calls): the population this phase exists for is exactly the slots whose text shows the emitter's internal park idioms - a slot with no `subw/addw` line was already a phase-22 survivor (278 of them, the 0.11% NO-GO), and refusing idiom shapes would re-derive that NO-GO. So promote runs in two steps, both under the channel flag, and the flag is what makes step 1 safe:

- **3a. Idiom reattribution (new rewrite, speed set, flag-gated only).** For a slot flagged NON-ESCAPING, rewrite its internal address idioms into plain `ldr/str rV, [r7,#off]` accesses and delete the dead lines: (i) the direct pair (`subw rA,r7,#N` + `ldr/str rV,[rA]`) is what peep_ld/r1fr already fold in `-Os`; (ii) the mov handoff (`subw rA,r7,#N; mov rB,rA; ...; ldr/str rV,[rB]`, A/B in r0-r3, no intervening write to either) reattributes through the chain; (iii) the RMW park (`subw rA,r7,#N; push {rA}; X; pop {rB}; ldr/str rV,[rB]`, the store-to-name idiom at emit.c:1278-1282) reattributes AND deletes the `push`/`pop` pair. SAFETY LAW for (iii): the flag says the address never leaves the frame; optk verifies locally that X contains balanced push/pop only (every push inside X matched by a pop inside X), no bare `[sp` or `[sp,#N]` memory reference inside X, and no barrier between `push {rA}` and `pop {rB}`; calls inside X are allowed (callees preserve sp). Any check failing refuses THAT ACCESS, not the slot. These shapes must NOT reach the frozen `-Os` face: all of 3a is speed-set-only, and peep_ld/peep_r1fr/peep_astore's refusal cases stay refused in `-Os`.
- **3b. Allocation.** Port of `tools/fingerprint_promote.py`'s laws (which mirror `regs.c` `r7ref`/`calllive`/`promote` :43-68/:971-1030/:1041-1137), with law 1's escape test REPLACED by the channel flag: after 3a every access of a flagged slot is in plain form, and any still-unfamiliar shape of a flagged slot refuses THAT ACCESS, never guesses. Rewrites exactly as cc: reads to `mov`, writes from `mov`, one entry load per promoted parameter after `mov r7, sp`, push/pop lists grow in cc's reglist order, above-r7 literals shift by sh; law 6b; weight/selection per constraint 8 - idiom accesses COUNT in the law-5 weight (they are accesses, cc counts them at plain weight); `calllive` economy per constraint 6 using the callee-closure table computed inside optk over the window (variant C refusal at unresolved sites).
- `KOPT_TRACE` face prints per-function selections and per-slot reattribution counts for the cross-check (C scanner vs Python probe, phase 22's divergence-discipline).

### 4. trim + harvest

- `trim_frames` recognition updates: grown push list (`push {r4, ..., r7, lr}` shapes), entry loads inside its anchor; recognition ONLY - no new trim behavior.
- Final `peep()` after trim (the harvest); `peep_hsrc`/`peep_tohi` re-admitted only if the post-promote census (Task with the rewrite) shows firings; NOTES records counts either way.

### 5. Gates

- Task-0 count probe (Python over `.kiln` sources + emitted `-Os` text): per-function non-escaping SCALAR candidate count, loop-weighted, top-5 selection simulated. Controller ruling (builder check question 2, answered before the compiler exists, pre-committing question 1): a scalar slot whose escape-looking lines are ONLY internal park idioms (the shapes 3a reattributes, safety law verifiable from text) counts as ELIGIBLE, and its accesses count in the numerator of the access metric - the probe deliberately measures the post-3a population, and the phase's first compiler task must then be able to consume exactly what the probe counted (divergence explained in NOTES before rewrites). A slot with any real-escape shape stays ineligible. GATE 1 (population): mean >= 1 promotable slot per app-corpus function AND >= 30% of plain-slot accesses corpus-wide eligible; else the phase closes as probe + split + census note (the split is gate-free), mirroring phase 22's discipline. The probe ALSO reports the phase-22-strict population (idiom slots ineligible) as a labeled second column, so the gate's sensitivity to this ruling is on the record either way.
- Time gate at ship decision: `bench_kiln --pc`, best-of-3, digests equal: kiln `-O` total ms down >= 5% vs the phase-start matrix (3064 ms at `fbd9d92`), no twin regressed beyond 10%; text ledger reported honestly (may grow). MISS = promote not shipped (stays off the speed set, records closed with numbers); the flag split still ships.
- Board legs (owner-gated, one at a time, at close): `--selfhost` seven IDENTICAL (kiln.bin restated), `check_ports --board`/`--opt`, `bench_kiln --board` (the 1.85x headline re-measured on the new face; `libt2o.a` staging note).

### 6. Close-out

- Ladder: section 2 restated on the new matrix; register item 1 closed or restated with remaining numbers; HANDOVER 0ai. record; README one line (`-Os` exists, `-O` now keeps hot locals in registers); `kiln.bin` restated by the forced committed-cc double build; goldens final blessed state committed.

## What's left to the builder (planner)

- Task ordering inside the design (split, channel, port, trim/harvest, gates, close-out), fixture shapes, optcase names, the exact channel grammar (as long as it satisfies 2), the probe's scalar-classification heuristics (authority stays the emit-site census; divergence between probe and compiler is explained in NOTES before rewrites, phase 22 law).
- Whether `emit.c` pre-scans bodies or the check pass tags syms (either satisfies design 2; choose by bootstrap-subset comfort).

## Owner decisions on record

- Approach A (owner-picked). Gate option 1 (count first, time second) - owner-picked. Flag axes `-O`/`-Os`, axes-not-levels - owner ruling (`fbd9d92`). Remaining questions delegated to the controller ("use your own preference"): gate thresholds set at the numbers above; time-gate miss = promote not shipped, split ships; channel line is stripped, never passed to `as`.
