# Kiln Phase 22 - Locals in Registers Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mirror cc's `promote()` into `kiln -O` as a text-side optk stage over the captured line arrays (locals-in-registers for r4/r5/r6/r10/r11), close the harvest sweep after the frame pass, decide `-O` for the `libt2.a` members on the probe's numbers, and re-measure the board ratios against phase 21's 1.85x / 5.6x.

**Architecture:** `opt_pass` (optk.c:1110) is `build_lines(); peep(); trim_frames(); concat`. Promote lands between `peep()` and `trim_frames()` (stage B), trim stays C with recognition updates for the grown prologue, and a final harvest sweep (`peep()` again, plus re-admitted `peep_hsrc`/`peep_tohi`) runs after trim - cc's verified order (stmt.c:390, flush-time peep). Eligibility, escapes, weights, availability and selection all read the text; rewrites are `pset/ls/lend` line surgery exactly like the stage A rules. A Task-0 fingerprint probe gates the phase (3% suite-wide projection) and gates `-O` for the library members.

**Tech Stack:** C in cc's own subset (`src/kiln/optk.c`), kiln sources, Python 3 harnesses (`tools/fingerprint_promote.py` new, `tools/check_kiln.py`, `tools/check_ports.py`, `tools/bench_kiln.py`), `qemu-arm` + `host_linux` for PC legs.

**Spec:** `docs/superpowers/specs/2026-12-12-kiln-phase22-locals-in-registers-design.md` (builder-checked, corrections folded inline; the law list 1-8 there is binding) - the plan argues from it; read both.

## Global Constraints

- **Flag-off byte freeze:** every flag-off suite runs unmoved: `check_kiln.py --pc` goldens, `check_edit.py --pc` (14), `check_ports --pc`, `check_libs` (12), `make` (57), `make check`, `check_ref.py` identical: 38 / different: 0. `root/bin/editk.bin` `227f09f8...`/37865 MUST NOT move. `root/bin/kiln.bin` is the compiler: its sha MOVES on kiln-source change, restated at close-out by the forced committed-cc double build (house pattern).
- **`-O` correctness law:** every `-O` build's stdout+stderr+rc byte-identical to the plain build against the SAME committed goldens - `check_ports --pc --opt` (228 cases both faces). A wrong promote rewrite is a bug, never a blessed difference.
- **Bootstrap:** `optk.c` stays inside the committed cc's subset; the selfhost fixed point must survive (`--selfhost` leg at close-out).
- **Barrier laws carried from phase 21 (binding):** keep ALL labels; directives/data are hard barriers; windows are function-scoped; `movw #:lower16:` + `movt` pairs indivisible; every unknown line shape refuses, never guesses.
- **The gate is the A/B run, the goldens grade bytes:** `tests/ports/optasm/` and `tests/kiln/golden-opt/` are BLESSED from the `-O` face (`python3 tools/check_kiln.py --bless-optasm`); poison pins keep `-O == plain` where no rule may fire.
- **Board legs are owner-gated, one at a time.** Nothing touches `/dev/ttyACM*` without the owner's go-ahead; PC legs carry the gate weight.
- **Commits ban em dashes.** Work notes live in `docs/NOTES-phase22.md` (create in Task 0; goal / hypothesis / ruled out / next step).

**Phase-start commit:** branch `kiln-22` from main `b051cd3` (the spec commit is the plan's base).

## Review Focus

Each line gets a pinning leg in the owning task:

- **A promoted slot read before its first store reads register garbage where plain reads stack garbage.** -> Task 2 adopts law 6b (kiln deviation, conservative): a slot whose first in-order body reference is a LOAD is not promoted; pinned by an `optcases/prom_uninit.kiln` golden where the promotion must NOT fire, plus the probe counting corpus candidates whose first use is a load (expected zero; nonzero is reported, not suppressed).
- **Parameter shift off-by-a-word at a hidden destination word** (`-> buf` / `-> struct` fns, `extra = 4`): every offset above r7 shifts by the same `sh`, so the pass must never special-case the hidden word. -> Task 2 `optcases/prom_retbuf.kiln`: a RETBuf fn with one promoted param, one plain param and one promoted local; golden pins the entry loads at shifted literals and the untouched hidden-word line.
- **r4-bracket misparse: an unbalanced `push {r4}` must refuse r4, never trust it.** -> Task 1 availability trace pin (`promote_case` unit input with a stray unbalanced `push {r4}` line: the -O face must refuse r4; balanced brackets must allow it per the probe's adjudicated variant).
- **trimframe shrinking a frame under promote's back** (grown push, entry loads inside the trim anchor). -> Task 3 `optcases/prom_trim.kiln`: promote + trim both fire in one fn; golden pins the grown push, the kept reservation and the entry loads; plus a `-> buf` fn where trim must stay off after promote.
- **The harvest sweep must not undo trimframe or fire across a barrier.** -> Task 3 pins an hsrc case whose `mov` sits right after a `bl` (must not fold) and re-runs the full `--opt-asm` ledger (trim results byte-stable under the sweep).

---

## Task 0: The promote probe (both gates, before any optk code)

**Files:**
- Create: `tools/fingerprint_promote.py` (the `fingerprint_opt.py` pattern: reads the corpus, no side effects, committed as the adjudication record)
- Create: `docs/NOTES-phase22.md`
- Scratch: `build/fp22/` (gitignored)

**Gate:** probe runs clean; NOTES carries the full table; STOP conditions stated below are evaluated and recorded before Task 1 starts.

- [ ] Emit the CURRENT `-O` output for the corpus: the 16 `-lt2` ports, `edit.kiln`, every `tests/kiln/optcases/*.kiln`, the kbench twins, AND every `src/lib/*.kiln` member source of `build/lib/libt2.a` (via `kiln -c -O -S` to scratch).
- [ ] Per function (function windows as optk defines them), count: plain-slot candidates (law 1), first-use-is-load candidates (law 6b), per-register availability under BOTH variants (plain-refusal and r4-bracket law), `calllive` survivors using the clobber table, the top-5 selection, and the predicted line delta (slot `ldr/str` deleted vs `mov`/entry-load/push-pop/shift lines added). Loop-depth weights exactly as law 5.
- [ ] Derive the clobber table per spec law 3's three authorities and CHECK IT IN as a NOTES section: per emitted trampoline/pool shape, the register set it writes outside its bracket; syscall leg = preserves r4-r11 (CTX_FRAME kernel.ino:1076, cc `iscall` regs.c:990, selfhost fixed point); `bl` = AAPCS.
- [ ] Report into NOTES: per-app projected `%` for the app corpus (suite-wide sum) and SEPARATELY for the libt2 members; the keep-list proposals (bracket law yes/no; expected hsrc/tohi firings post-promote); every count reproducible by one command line.

**STOP gates (record the verdict in NOTES, do not silently continue):** suite-wide app projection < 3% -> the phase closes as probe + ladder note + HANDOVER line, and Task 1+ do not run. Member projection: recorded for the controller (owner delegated per spec: the probe's numbers decide) -> Task 4's branch is chosen here and written into NOTES.

> Ruling at execution (controller, recorded in HANDOVER 0ah.): the STOP
> clause's "Task 1+" governs the PROMOTE pipeline (Tasks 1-3); the members
> gate is the owner's separate standing delegation and its FIRE ships Task 4
> independently of promote. That is how the phase ran.

## Task 1: Promote stage B - scan and selection only (zero rewrite)

**Files:**
- Modify: `src/kiln/optk.c` - the promote arm: `r7refk(int i)` (kiln's r7 classifier: plain slot ldr/str of r0-r3, escape `subw`/`addw rX, r7, #N`, prologue/epilogue exemption, unknown = bail-the-function), loop-depth map, availability scan (probe-adjudicated variant, clobber table as a comment-referenced constant set), `calllivek(int slot)`, weight table, top-5 selection into a `slotk`-shaped array; a `KOPT_TRACE` face printing per-function selections. `opt_pass` calls `promote_fn()` after `peep()`; THIS task's promote rewrites NOTHING.
- Tests: existing `--opt-asm` goldens UNMOVED (identity-by-construction pin: selection fires, output byte-identical); `tests/kiln/optcases/` gains `prom_availr4.kiln` (balanced vs unbalanced `push {r4}` shapes - trace assertions live in the task report, the golden proves byte-identity).

**Gate:** `check_kiln --pc`, `--opt-asm` (all goldens unmoved), `check_ports --pc --opt` green; the trace over the corpus reports per-app selection counts matching Task 0's projections within the count definition (any drift explained in NOTES - this cross-check catches probe-vs-compiler scanner divergence before rewrites exist).

## Task 2: Promote rewrites (laws 1, 4, 5, 6 + kiln's 6b)

**Files:**
- Modify: `src/kiln/optk.c` - the rewrite: selected slot reads `ldr rX, [r7, #off]` -> `mov rX, rP`, writes -> `mov rP, rX`; un-promoted above-r7 lines shift their literal by `sh = 4 * npro` (reuse the stage A pool-append helpers, `pset/ls/lend`); `push {r7, lr}` / every `pop {r7, pc}` in the function grow in cc's list order (r4, r5, r6, r10, r11); one entry load per promoted PARAMETER after `mov r7, sp`; law 6b init guard; selection recomputed per function on the post-stage-A lines (opt_pass runs promote once after `peep()` converges).
- Tests: `tests/kiln/optcases/` gains `prom_basic.kiln` (hot local in a loop, promoted; plain local escaped by `subw`, refused), `prom_retbuf.kiln` (hidden-word shift pin), `prom_uninit.kiln` (law 6b refusal pin), `prom_param.kiln` (param penalty, entry load, shift). Golden faces via `--bless-optasm` reviewed line by line; then RE-BLESS the 17 `tests/ports/optasm/` app goldens (`--bless-optasm`) and review the diff per app (every changed line must be a law's rewrite).

**Gate:** `check_kiln --pc` + `--opt-asm` green; `check_ports --pc --opt` 228/0 both faces; `check_edit --pc` 14; `san_kiln.sh` + `soup_kiln.py --opt` 0 hits; NOTES: per-app `kiln -O -S` byte sizes before/after promote (the ledger line moving from 555091).

## Task 3: trimframe recognition + the final harvest sweep

**Files:**
- Modify: `src/kiln/optk.c` - trim (`trim_frames`) guards recognize the grown push list and promote's entry loads inside the anchor (recognition only); `opt_pass` order becomes `peep(); promote_fn(); trim_frames(); peep();` - the second `peep()` is the harvest, and the stage A dispatch gains `peep_hsrc`/`peep_tohi` mirrors (licm.c:404/419) gated on the function having promoted registers, IF Task 0's expected-firing count justified them (kept list in NOTES decides; zero-hit means they stay dropped and NOTES records the post-promote re-count).
- Tests: `optcases/prom_trim.kiln` (both fires, `-> buf` trim stays off); `optcases/prom_hsrc.kiln` (harvest folds a `mov` into the consuming instruction; barrier edge: `mov` after `bl` must NOT fold); the parked direct leg lands here: a `kiln -c -O -S` run on a member source pinned equal to that member's window inside the linked `-O` app build (spec law 8); full `--bless-optasm` re-bless if the sweep moves app goldens, reviewed per app.

**Gate:** Task 2's full gate list green at the new order; the `--opt-asm` ledger restated; Review-Focus line 5 pins pass.

## Task 4: The libt2 members gate (branch chosen by Task 0's numbers)

**Files (gate FIRED):**
- Modify: `Makefile` - build a SECOND archive, `build/lib/libt2o.a`, whose members are the same sources built `kiln -c -O`, alongside the plain `libt2.a` (which stays exactly as today: plain shipped `root/bin` ports link it and must not move one byte). The `-O` faces link the new archive: `check_ports --pc --opt` and `bench_kiln.py`'s `ko` builds pass the `-O` archive (the house pattern is how `-lt2` is passed today: an argv word appended when the twin uses `argz`); the guest needs no copy for PC legs (board `--board` legs stage it only if a board `-O` leg ever links it - out of scope, note it).
- Modify: `tools/check_libs.py` / `tools/check_ports.py --opt` legs only as the member rebuild forces; `docs/kiln-ports.md` member notes.
- Tests: linked-face A/B (member `.s` reviewed as a diff set; `check_ports --pc --opt` 228/0; `check_libs` 12; kbench digests equal across builds under `bench_kiln.py --pc`).

**Files (gate NOT fired):** none - NOTES records the member projection and a sized follow-up line for the ladder register (Task 5 carries it).

**Gate:** the both-faces A/B plus digest law; the app goldens unaffected (members link, they do not enter app `.s`).

## Task 5: Close-out - restate the ladder, records, baselines

**Files:**
- Modify: `docs/kiln-ladder.md` - section 2 before/after (phase-21 1.85x/5.6x stays as the before column; new qemu matrix from `bench_kiln.py --pc`; board numbers marked PENDING until the owner-gated legs), §5 register (promote item closed or restated; park-decline moves up), verdict prose ratios restated honestly.
- Modify: `docs/HANDOVER.md` (`0ah.` phase record: baseline chain, gates, freeze receipts, PARKED carried + new: promote mirror refinement / approach C re-scoped, libt2 half if gated off, hsrc/tohi verdict, anything Tasks 1-4 park).
- Modify: `docs/NOTES-phase22.md` (final state, board section left PENDING).
- Modify: `README.md` section 7 kiln paragraph (one sentence: `-O` now promotes locals into registers).
- Restate `root/bin/kiln.bin` by the forced committed-cc double build (`cmp` identical), record size + sha256; verify `editk.bin` UNMOVED; goldens final `--bless-optasm` state committed, `git status` clean.

**Gate:** full PC green matrix at the head; branch review (whole-branch) MERGE-READY; then the owner-gated board legs ONE AT A TIME: `check_toolchain.py --selfhost` (seven IDENTICAL), `check_ports --board`, `bench_kiln.py --board` (digests equal, then the matrix), `check_edit --board` if edit's `.s` moved. Receipts into HANDOVER + NOTES before merge; merge and push need the owner's word.
