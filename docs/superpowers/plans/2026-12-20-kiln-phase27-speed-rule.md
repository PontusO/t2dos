# Kiln phase 27: the speed rule (hot-loop addressing bump) - Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship kiln `-O` rule 19 "bump" - a compiler-synthesized address cursor for counted array loops - and prove it on the card at the >=1.0 percent gate, or kill it with records.

**Architecture:** The rule lives in the emitter (`src/kiln/emit.c`), which sees the parse tree: loop, index, base, constant stride. It synthesizes a hidden frame slot holding the access address, bumps it per iteration, and leaves the bounds-guard emission untouched (guard checks the real index, exactly as today). optk stays a text post-pass. Promote (id 14) may take the cursor into a channel under the law-10 carve-out; every pre-existing slot's decision stays byte-identical.

**Tech Stack:** C (kiln compiler: src/kiln/emit.c, optk.c; sources must stay inside the committed cc's subset - bootstrap), Python checkers (tools/check_kiln.py, tools/probe_speed26*.py, tools/bench_kiln.py), ARM Thumb-2 emission, RP2350 card legs.

**Spec:** docs/superpowers/specs/2026-12-20-kiln-phase27-speed-rule-design.md (binding laws 1-10 + gate; read it fully before task 1).

## Global Constraints

- Plain freeze: `root/bin/editk.bin` `227f09f8`/37865, plain `build/lib/libt2.a` `c90178bb`/2874, plain `.s` goldens, `check_edit --pc` 14: byte-unchanged all phase (law 4). The rule fires only when `optSpeed` is set (-O face only).
- Guard semantics: bounds trap emission (compare, count source, polarity, raise target, trap-tail text `kiln: index out of bounds: %d (length %d)`) stays byte-identical; the cursor only forms addresses of accesses the guard passed (law 2).
- Digest law: all five kbench twins `kiln -O` digests equal with the rule on vs off, before any timing is believed (law 3).
- Bootstrap: emit.c/optk.c stay compilable by the committed cc; double build deterministic; `check_ref` stays 38/0 (cc untouched).
- Fail-closed: every shape mismatch refuses and emits today's code byte-identical (law 6).
- Card law: ms only from the card, best-of-3, in-session baseline re-times, one program on the serial port, board legs one at a time, port checked FREE (O_EXCL+flock) before any leg; archive card journals out of /tmp in the SAME command as the run.
- Never push or merge; board flashing is out of scope (rootfs tools only via existing checkers). Plain English, no em dashes, in code comments, tests, NOTES, commits.
- Run `make` before board tests; `make ref` before `check_ref`; triage table in AGENTS.md decides checks per change.

## Review Focus

1. Trap boundary and wrap inputs (index == count, index negative, index*stride wraps 2^32): the trap must fire on the same access with the same printed index on both faces - pinned by task 3's trap programs.
2. Near-miss loop shapes (index written under an if, variable stride, nested loops sharing the index, mid-loop base writes): must REFUSE byte-identically - pinned by task 1's refusal fixtures.
3. Promote collateral: a slot that is not a rule-19 cursor must get byte-identical promote decisions with the carve-out in place - pinned by task 2's non-firing apps diff.
4. Face discipline: plain and -Os emission of every app and case golden unmoved; -O moves only at KOPTFIRE 19 sites - pinned by task 3's golden audits.
5. Gate honesty: baseline re-timed in the same session on the same card, digests checked on put, end-of-leg face hashes - enforced by task 4's runner laws.

---

### Task 1: Emitter rule 19 "bump" with the refusal suite (PC)

**Files:**
- Modify: `src/kiln/emit.c` (loop emission; follow the @prom side-channel precedent at emit.c:112-149/2789 for -O-only emission; read `emit_bounds`/`emit_eaddr` first)
- Modify: `src/kiln/optk.c` only if a text fold must learn the cursor shape (id 19 stamp `KOPTFIRE 19 <site>` printed at the firing, house format like rule 17)
- Create: `tests/kiln/bump27/` fixtures: `bump_<shape>.kiln` + `.expect` (FIRE or REFUSE + the loop-body lines pinned) for: stride-1 byte scan FIRE; stride-4 int scan FIRE; two arrays one index FIRE (two cursors); index written under an if REFUSE; variable stride REFUSE; nested loops REFUSE; base pointer written in loop REFUSE; non-fall-through loop entry REFUSE
- Test: extend `tools/check_kiln.py` cases dir for `bump27/` (house pattern: expect file carries fired/not-fired + pinned body lines; a fired face must contain `KOPTFIRE 19`)

**Interfaces:**
- Consumes: parse tree of while-loops; constant stride/step known at emit; `optSpeed`.
- Produces: emitted -O faces with `KOPTFIRE 19 <base> stride <s> step <k>` stamp lines in the `.s` comments (task 3 attribution greps these); cursor slots visible to promote as ordinary flagged scalars via the existing @prom channel format `<off> <p|l>`.

- [ ] **Step 1:** Write the 9 `bump27` fixtures + expects first (FIRE cases pin the cursor shape: loop-entry init, per-access `ldr/str [cursor]` with the guard lines byte-equal to the refuse face, latch double-bump; REFUSE cases pin the today-shape body). Run `python3 tools/check_kiln.py --bump27` (new mode): all RED (rule does not exist; FIRE expects fail, REFUSE expect passes).
- [ ] **Step 2:** Implement recognition + cursor emission in emit.c behind `optSpeed`: fire only when law 6's shape holds exactly; emit guard unchanged; refuse silently (today's emission, byte-identical) otherwise. Keep kiln-source inside the cc subset.
- [ ] **Step 3:** `python3 tools/check_kiln.py --bump27` 9/9 green; `--bump27 --diff`-style report shows FIRE/REFUSE per fixture.
- [ ] **Step 4:** `make && make check` green; `make ref` + `python3 tools/check_ref.py` 38/0 (plain goldens and plain faces untouched: `git diff --stat tests/kiln/golden/ tests/ports/golden/` empty); bootstrap double build of kiln byte-identical.
- [ ] **Step 5:** NOTES-phase27.md: rule shape, skeleton vs actual emission quoted from one FIRE fixture, refusal list. Commit.

### Task 2: Promote cursor admission + the PC pre-probe (law 10 go/no-go)

**Files:**
- Modify: `src/kiln/optk.c` `promote_pass`/`pm_weights` (optk.c:2470+/2879+) - minimal carve-out: admit rule-19 cursor slots (identified by the @prom flag emitted for them) under the existing escape law; NO pool change for pre-existing slots.
- Create: `tools/preprobe27.py` - builds the 5 twins -O with rule on (repo build, PC), disassembles (build/host/objdump), prints per twin the hot-loop body + whether the cursor lives in a channel register + the KOPTFIRE lines; exits 0/1 as GO/NO-GO.
- Modify: `docs/NOTES-phase27.md` (stamp the pre-probe output verbatim).

**Interfaces:**
- Consumes: task 1's cursor slots + stamps.
- Produces: GO or NO-GO verdict with stamped evidence; if NO-GO: controller kills the phase (records, revert) and no later task runs.

- [ ] **Step 1:** Write `tools/preprobe27.py` expecting: each twin's hot loop carries `KOPTFIRE 19` and the cursor reads/stores appear as register-direct (channel) accesses, not `[r7,#off]`. Run: FAILS (no carve-out yet).
- [ ] **Step 2:** Implement the carve-out minimally. Re-run preprobe: GO (cursor in channel) - if unreachable after an honest attempt, STOP and report NO-GO with the emission evidence instead of forcing it.
- [ ] **Step 3:** Collateral pin (Review Focus 3): rebuild all 17 -O apps; every app whose report shows zero `KOPTFIRE 19` has byte-identical `.s` to pre-change (script the diff; empty).
- [ ] **Step 4:** `make check`, `check_kiln --pc`, `check_ref` 38/0, bootstrap double build, plain digests unchanged. Commit.

### Task 3: Goldens, attribution, size honesty, trap tests, PC receipts

**Files:**
- Modify: `tests/kiln/golden-opt/*`, `tests/ports/optasm/*` via `tools/check_kiln.py --bless-optasm` (only -O sets; plain goldens must stay untouched)
- Create: `tools/attrib27.py` - for every moved golden line, find the `KOPTFIRE 19` site that moved it and vice versa; print the attribution ledger; rc 1 on any orphan either way.
- Create: `tests/kiln/bump27/trap_boundary.kiln` + `trap_wrap.kiln` (index crosses count mid-loop; index near 2^30 with stride 4) - run via qemu `host_linux` on both faces.
- Modify: `docs/NOTES-phase27.md` (ledger + size table + receipts).

**Interfaces:** Consumes tasks 1-2. Produces: the PC-green state the card session runs on; the attribution ledger the close-out cites.

- [ ] **Step 1:** Trap programs first (RED: they must pass on both faces once the rule exists; write runner into `tools/check_kiln.py --bump27` as cases 10-11): same stdout bytes, trap fires at the same iteration, printed index identical, -O face vs plain face.
- [ ] **Step 2:** Re-bless -O goldens; run `attrib27.py`: every moved line attributed, no orphan firings. Review Focus 4: plain + -Os sets byte-unchanged (`git diff` empty on those dirs).
- [ ] **Step 3:** Size honesty (law 9): -Os apps ledger diff empty; -O apps `.s` total before/after, <= +0.5 percent; stamp both numbers in NOTES.
- [ ] **Step 4:** Full receipts in NOTES: `make check`, `check_ref` 38/0, `check_kiln --pc` + `--opt-asm` (17 apps, case goldens, 24 optcases), `check_edit --pc` 14, `bench_kiln --pc` digests equal, `check_basic --pc`, bootstrap double build, plain freeze digests (`sha256sum root/bin/editk.bin build/lib/libt2.a` = `227f09f8`/`c90178bb` prefixes). Commit.

### Task 4: The gate session runner (PC) - controller runs the card

**Files:**
- Create: `tools/gate_speed27.py` - imports `run_session`/journal laws from `tools/probe_speed26_lega.py` (reuse, never fork); plan: Kcal co/ko, the 5 twins kiln -O BASELINE face best-of-3, then RULE face best-of-3 (digest-checked on put per law 3 - a digest mismatch aborts the face), then the two trap programs on-card (same output bytes as PC), then split-band faces before/after for the hot loops, then end-of-leg face-hash check; prints `GATE: baseline <ms> rule <ms> drop <pct> floor 1.0 -> PASS|KILL`.
- Create: `tests/probes/speed27/test_gate27.py` - journal laws (torn tail, resume by both hashes), plan order pins, zero-twin-jobs FAIL, PASS/KILL math on a fake runner (hand-computed: drop 0.9 percent -> KILL, 1.0 -> PASS).
- Session id `gate27-<date>`, journal `/tmp/opencode/gate27.jsonl` (+ archive same-command into `build/kb26/gate27/` then commit to `tests/probes/speed27/`).

**Interfaces:** Consumes: shipped faces vs rule faces built by `make`; bench twins from `tests/kbench/`. Produces: the gate verdict + stamped records tasks 5 needs.

- [ ] **Step 1:** Fixtures RED (fake-runner math, plan pins, journal laws), then implement; `--dry` PASS with the full plan; zero-twin FAIL pinned.
- [ ] **Step 2:** `make check`-level green for the tool (suite file 0 FAIL); commit. Controller then runs the card session automatically (owner conduct ruling), one leg, archive in-command.

### Task 5: Close-out and (on PASS only) shipping legs

**Files:** Modify `docs/NOTES-phase27.md`, `docs/HANDOVER.md` (`0am.`), `docs/kiln-ladder.md`; commit `tests/probes/speed27/` archives.

- [ ] **Step 1 (either branch):** Stamp the gate session records (baseline/rule totals, drop percent, band deltas per loop, trap legs, face hashes); write HANDOVER `0am.` + ladder line - PASS or KILL phrased like phase 24's licm KILL; re-verify every NOTES block byte-equal against its regenerate command; `make` no-op.
- [ ] **Step 2 (PASS only, controller on the card, one leg at a time):** `check_toolchain.py --selfhost` RE-BASELINED at the new kiln.bin face (seven tools byte-identical); `check_ports --board --opt`; receipts into NOTES.
- [ ] **Step 3 (KILL only):** revert `src/` + goldens to shipped bytes in a revert commit (records survive), verify `make` rebuilds the frozen faces, close.
