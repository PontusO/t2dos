# Kiln phase 26 speed probe Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Measure and price where kiln `-O` loses the 1.84x card gap to cc `-O`, with zero compiler changes, and deliver a ranked fix list plus a gate floor for the follow-up speed phase.

**Architecture:** One stdlib-Python probe tool (`tools/probe_speed26.py`) with five modes: `--static` (disassemble and classify the twins' hot loops PC-side), `--splits` (build and gate phase-timing scratch twins), `--kernels` (build the cause-isolating microkernel corpus both dialects), `--leg-a` (the ~2 h checkpointed card session runner), `--attrib` (the attribution matrix). Card numbers are ms-authoritative, cycles derived from a calibration kernel. Records land in `docs/NOTES-phase26.md`.

**Tech Stack:** Python 3 stdlib; the committed PC toolchain builds (`build/host/*`, `root/bin/{cc,kiln}.bin` via the gcc host builds exactly as `tools/bench_kiln.py` does); `tools/board.py` serial helpers; the RP2350 card for all timings.

**Spec:** `docs/superpowers/specs/2026-12-18-kiln-phase26-speed-probe-design.md` (binding: PROBE-ONLY, CARD, PRICE, ATTRIBUTION, CAUSE-CLASS, GATE-PROPOSAL laws; the ~2 h LEG A sizing, checkpoint staging, same-leg hang resume, and no-ruling-stop rulings; INTERACTION rows are named).

## Global Constraints

- PROBE-ONLY LAW: zero changes to `src/`, `root/`, `tests/kbench/*`, goldens, `tools/bench_kiln.py`, the Makefile, or any build input. `make` stays a no-op before and after every task. Instrumented twins are scratch under `build/kb26/` (gitignored).
- CARD LAW: every claimed timing is card-measured, best of 3, same session, with in-session baseline re-times BEFORE any comparison to a recorded number; every table records the card's `cc.bin`/`kiln.bin` hashes. qemu is smoke only.
- Units: ms authoritative; cycles only via the LEG A calibration kernel, with the calibration stated beside every cycle figure.
- STAMPS: static tables byte-equal-stamped (awk-recipe recipe, independent extractor); timing tables carry command + binary hashes + session id + the three runs (never byte-stable).
- ATTRIBUTION LAW: per twin, coverage % = attributed prices / measured gap; below 80% only with a named, sized UNATTRIBUTED row; interactions get named INTERACTION rows.
- PRICE LAW: a price is card ms from twins/kernels differing ONLY in that cause; unisolable causes print UNPRICED with static evidence.
- Board legs are owner-gated one at a time; the runner must checkpoint per binary (journal line the moment a binary finishes) and resume inside the same leg on identical binary hashes.
- Plain English (AGENTS.md), NO em dashes anywhere, one commit per step group, branch `kiln-26`, never push or merge without the owner's word.
- Context discipline (AGENTS.md): grep first, cap output, never print whole .s files.

## Review Focus

1. An instrumented split twin whose digest differs from the reference twin: its splits must be REFUSED (exit nonzero, nothing printed as a price), not reported with a caveat. Pinned by Task 1's digest-gate test.
2. Split totals that fail to reproduce the unmodified twin's within-session time within noise: printed as a named OVERHEAD row per twin; totals differing more than 5% mark that twin's attribution SUSPECT. Pinned by Task 1's arithmetic test and enforced at Task 4.
3. A microkernel dialect pair that does NOT do identical work (different check digest or different trip semantics): the kernel is refused into the corpus; prices only from parity-clean pairs. Pinned by Task 2's parity test.
4. Resume-after-hang: a journal entry is reusable only if its recorded binary sha256 AND face hash match now; a stale hash re-runs the binary instead of trusting the old number. Pinned by Task 2's journal tests.
5. A timing row in NOTES without its command + hash + session stamp is a failed record; the leg runner and attrib tool emit stamp lines for every table, and Task 5 checks every timing table carries them.

---

### Task 0: static diff tool (`--static`)

**Files:**
- Create: `tools/probe_speed26.py` (skeleton + `--static` mode)
- Create: `tests/probes/speed26/*.s` + `.expect` (hand-pinned classification fixtures)
- Create: `docs/NOTES-phase26.md` (header + static tables; the byte-equal stamp recipe reused from NOTES-phase25)

**Interfaces:**
- Consumes: the same PC build path `tools/bench_kiln.py` uses to build the five faces (import its build helpers read-only if clean, else reimplement the build calls minimally; never edit it); the committed objdump (`build/host/objdump.bin` under qemu, `arm-none-eabi-objdump` as oracle for fixture checks only).
- Produces: `static_table(twin) -> rows {loop, trip_source, kiln_iter_instrs, cc_iter_instrs, classes: [name], deltas}`; class names in `docs/NOTES-phase26.md` section "Static"; the discovered-classes list the kernel corpus (Task 2) consumes. Cause-class checklist (spec law 5) is the seed; new classes get names like `DISCOVERED_*`.

- [ ] **Step 1:** Write fixtures FIRST: 3-4 tiny paired `.s` snippets (kiln side / cc side of the same loop) with hand-computed `.expect` lines naming hot loops, per-iteration instruction counts, and cause classes (`licm`, `addr`, `mul`, `spill` at minimum, plus one `DISCOVERED_` shape). Run `--static --fixtures` and SHOW the FAILs.
- [ ] **Step 2:** Implement `--static`: parse objdump output, find back edges, walk each loop body counting per-iteration instructions, classify diffs against the checklist via shape matchers (invariant-load-in-loop = def outside loop + use inside + no aliasing store between; addressing depth = extra `add`/`mov` feeding a `ldr` base; mul = `mul`/`mla` where cc has shifts/adds; spill = `push/pop/str rX,[sp]` density in a leaf loop). Unknown shapes become `DISCOVERED_<n>` with the differing lines quoted. Fixture run must go green (4/4).
- [ ] **Step 3:** Build the twins' five faces (reuse the exact build path `bench_kiln` uses), objdump both optimized faces, print the per-twin static tables with the regenerate command and `corpus`-style build hashes. Write them byte-equal into `docs/NOTES-phase26.md` ("Static" section) and diff-prove with an independent extractor.
- [ ] **Step 4:** `make` no-op proof + commit `kiln phase 26 static diff: ...` (list discovered classes in the message).

### Task 1: split harness (`--splits`)

**Files:**
- Create: `tools/probe_speed26_splits.py` (scratch-twin generator + gate) or a `--splits` mode in the probe tool (implementer's call, keep it one entry point)
- Test: `tests/probes/speed26/splitcases/` (synthetic split arithmetic + digest-gate cases)

**Interfaces:**
- Consumes: Task 0's hot-loop map (which phases exist per twin); `tests/kbench/*.{c,kiln}` sources READ-ONLY.
- Produces: `build/kb26/split/{twin}.{c,kiln}` instrumented scratch twins: identical algorithm + digest, extra `time <phase> <ms>` lines, and `build/kb26/split/manifest.json` listing every scratch binary with sha256 (the LEG A journal keys on it).

- [ ] **Step 1:** Failing tests first: (a) a split twin whose check digest is mutated must be REFUSED by the gate (nonzero exit, refusal line); (b) the phase-arithmetic checker flags totals that deviate from the unmodified total by >5% as `OVERHEAD <twin> <pct>`; (c) a phase loop instrumented so it calls `millis()` per iteration must be caught by the coarse-phase rule (phases may only wrap whole loops - the reviewer test simulates a fine-grained manifest and expects refusal). Show FAILs.
- [ ] **Step 2:** Implement: derive instrumented copies mechanically (wrap the Task 0 hot loops with `millis()` deltas in both dialects), build all faces, run each under qemu with the standard argv/fixtures, assert `check` equality with the reference twin, emit the manifest with hashes. qemu times are smoke: print, label SMOKE, claim nothing.
- [ ] **Step 3:** Green tests; `make` no-op; commit `kiln phase 26 split harness: ...`.

### Task 2: microkernel corpus + LEG A runner (`--kernels`, `--leg-a`)

**Files:**
- Create: `tests/probes/speed26/kernels/K*.c` + `K*.kiln` + `K*.expect` (the parity expects)
- Create: `tools/probe_speed26_lega.py` (session runner + journal)
- Test: journal unit tests in `tests/probes/speed26/` (synthetic journals, no board)

**Interfaces:**
- Consumes: Task 0's discovered classes; Task 1's manifest schema.
- Produces: `build/kb26/kernels/*.bin` (both dialects + gcc-native parity referee per kernel), `build/kb26/kernel-manifest.json`; the journal at `/tmp/opencode/legA26.jsonl` with per-line `{id, bin_sha, face_sha, runs:[ms,ms,ms], best_ms, ts}`; totals file `/tmp/opencode/legA26-results.json` consumed by Task 3's `--attrib`.

- [ ] **Step 1:** Write the kernels FIRST as a hand-checked corpus: one shape per checklist class (`Klicm`, `Kaddr`, `Kmul`, `Kcall`, `Kbyte`, `Kspill`, `Ktab`, `Kbranch` - `.c` + `.kiln` twins of identical algorithm, same trip counts, one `check <digest>` line), at least two PAIRED kernels for the biggest predicted interactions (e.g. `Kaddr+Klicm` as one shape), and `Kcal`: a fixed known-cycle busy loop (~100M iterations of a 1-cycle add + backward branch, cycles printed from the known count). Size every kernel to >=100 ms per single run on silicon (sized from the twins' known ms-per-work: twins run 5-25 s; state the arithmetic in the kernel header comment). Hand-compute each `.expect` parity digest BEFORE running. Show the parity FAILs, then make the kernels digest-parity green on the PC builds.
- [ ] **Step 2:** Failing journal tests first: (a) resume skips entries whose `bin_sha` AND `face_sha` match the current manifest; (b) a changed `bin_sha` re-runs instead of trusting the old best; (c) a torn last line is dropped and that binary re-runs. Show FAILs.
- [ ] **Step 3:** Implement `--leg-a`: stage everything to the card `/tmp/kb26` once (board.py put with hash checks), run each binary best-of-3 in one session, append a journal line the moment each finishes, on any exception or restart resume from the journal per (a)-(c); in-session FIRST steps are the mandatory baseline re-times (the unmodified twins, both optimized faces, journal entries tagged `"tag": "baseline"`) and `Kcal`; final step re-fetches nothing but a hash check of `/bin/cc.bin` + `/bin/kiln.bin` against the shipped hashes `1549717f...`/414263 for kiln. Unit tests green.
- [ ] **Step 4:** Dry-run mode `--leg-a --dry` that walks the whole plan against a FAKE runner (echo timings) proving staging order, checkpointing, resume, and the results file, no board. Green; `make` no-op; commit `kiln phase 26 kernel corpus + leg runner: ...`.

### Task 3: attribution tool (`--attrib`)

**Files:**
- Modify: `tools/probe_speed26.py` (`--attrib` mode)
- Test: `tests/probes/speed26/attribcases/` (synthetic journals + splits + kernel deltas)

**Interfaces:**
- Consumes: Task 2's results file and manifest; Task 1's per-phase splits (from LEG A runs, same schema); the in-session baseline re-times (journal entries tagged `baseline`).
- Produces: the attribution matrix rows `{twin, phase, cause, kernel_delta_ms_per_iter, iters, price_ms}`; `INTERACTION <name>` rows from paired kernels; `UNATTRIBUTED <twin> <ms>` when coverage < 100%; `UNPRICED <cause> <static evidence>` rows; coverage % per twin; the calibration line; predicted-vs-split consistency columns.

- [ ] **Step 1:** Failing fixtures first, hand-computed: (a) two causes + one interaction sum to exactly the gap (coverage 100%, interaction row present, no UNATTRIBUTED); (b) overshoot case where isolated prices sum to 120% of the gap - the tool caps attribution at the gap, prints the excess as an INTERACTION/negative-coherence row, never silently >100% coverage; (c) shortfall case prints a sized UNATTRIBUTED row and marks coverage; (d) a twin whose splits carry the OVERHEAD flag comes out attributed but SUSPECT-marked; (e) cycles = ms x calibration and the calibration constant is echoed on the table. Show FAILs.
- [ ] **Step 2:** Implement the arithmetic (prices = kernel ms-per-iteration x the twin loop's trip counts from the twin source; consistency check vs the phase-split delta printed side by side with the % mismatch). Green fixtures; commit `kiln phase 26 attrib: ...`.

### Task 4: LEG A - the card session (CONTROLLER-owned, OWNER-GATED)

Not dispatched. The controller: asks the owner for the LEG A go-ahead; runs `python3 tools/probe_speed26.py --leg-a` (~2 h budget, resume inside the leg allowed on identical hashes, stop and report on any face-hash mismatch); then runs `--attrib` on the real journal; stamps the timing tables into `docs/NOTES-phase26.md` with full command/hash/session stamps; re-stamps the static tables if any build moved (they must not). If coverage < 80% on any twin, or a consistency mismatch is gross, the controller proposes LEG B (kernels to add / re-prices) to the owner - no second leg without a word. Acceptance gates run here: `make check`, `check_ref` 38/0, `check_kiln --pc` 495 + `--opt-asm` unchanged, freeze hashes, `kiln.bin` still `1549717f`/414263, `bench_kiln --pc` digests equal (baseline harness untouched).

### Task 5: close-out - ranked fixes, gate floor, records

**Files:**
- Modify: `docs/NOTES-phase26.md` (ranked fix list, gate proposal, CLOSE)
- Modify: `docs/HANDOVER.md` (new `0al.`), `docs/kiln-ladder.md` (gap entry: unprobed -> measured)

- [ ] **Step 1:** Ranked fix list from the matrix: each candidate = cause, measured total price across twins (ms), the rule shape it implies, a STATIC size-cost estimate per firing (bytes of the fix's per-site overhead, labeled static), and the twins it moves. Rank by measured win.
- [ ] **Step 2:** Gate floor for the follow-up phase per GATE-PROPOSAL LAW: top candidate's projected card win discounted by the phase-23 prediction-vs-realized ratio (state both numbers), as "the next speed rule must cut the card total by at least X% of the measured baseline or die" - X computed, presented for the owner to amend.
- [ ] **Step 3:** HANDOVER `0al.` in the 0ak. house shape (goal, method, prices, coverage, ranked list, gate proposal, what moves nothing: the freeze receipt) + ladder restatement of the 1.84x entry with the priced causes. Whole-suite receipts with commands + tails in NOTES CLOSE, plus the stamp audit from Review Focus 5.
- [ ] **Step 4:** Commit `kiln phase 26 close-out: the 1.84x gap is priced - <top causes>, gate floor X% proposed, nothing shipped`. Then the final whole-branch review and the owner's merge word (board legs stay untouched after the acceptance run; the card already runs the unchanged shipping face).
