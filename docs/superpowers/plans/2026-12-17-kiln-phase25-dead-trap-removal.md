# Kiln phase 25: dead trap removal (optk rule 18) - Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship optk rule id 18 - kiln stops emitting provably never-taken bounds/fit/OOM trap checks (the const_idx class) and the orphan raise tails they leave behind, on `-Os` and `-O`, after a before-any-code probe re-prices the win and the owner rules at the pre-registered 0.03% gate.

**Architecture:** A stdlib-only Python probe (`tools/fingerprint_traps25.py`) extends phase 24's column-2 recognizers with a fresh deadness table, shared-tail-block pricing, and loader pricing; its printed tables gate the phase. The rule ships in `src/kiln/optk.c` as a self-contained late sweep (after `trim_frames`), fail-closed like `fp17`, double-guarded so plain cannot fire. Goldens, NOTES and receipts follow the rule-17 ritual exactly.

**Tech Stack:** C (inside committed cc's subset), Python 3 stdlib, GNU make, qemu-arm harnesses (`check_kiln`, `check_ports`, `check_edit`, `check_ref`, `bench_kiln`).

**Spec:** `docs/superpowers/specs/2026-12-17-kiln-phase25-dead-trap-removal-design.md` (binding - read it first; this plan argues from it).

## Global Constraints

- Plain face byte-frozen: `check_ref` 38/0; `root/bin/editk.bin` sha256 prefix `227f09f8`, 37865 B; plain `build/lib/libt2.a` prefix `c90178bb`, 2874 B. Any move = STOP and report.
- Rule 18 fires on `-Os` AND `-O` only: id 18 lands in all four `opt_pass` stage masks AND its firing checks the real `-O`/`-Os` flag state (plain enters `opt_pass` with mask 0 - spec's PLAIN TRAP). `in_speed_set` must not contain 18.
- Gate (owner-set 2026-12-17): 0.03% of the 555043 B `-Os` apps ledger = 167 B, graded in ENCODING bytes at fired sites + deleted tail blocks, combined, apps, `-Os`. No waiver without the owner's explicit word; under-floor = phase closes as a measured kill.
- Attribution law: every moved golden line on both faces attributes to a `KOPTFIRE 18` firing; each tail block counted once (the firing that deleted its last brancher owns it); zero residuals; goldens re-blessed from the reference face only.
- NOTES tables byte-equal to their probe prints; probes stdlib-only and read-only; corpus digests recorded when they move.
- No time claims; no `-O1`/`-O2` naming; emit.c does NOT move; FOLDSET licensing stays REFUSED; no board legs (owner-gated).
- `make` before any checker; `make ref` before `check_ref`. Commits: repo style, plain everyday English (AGENTS.md), NO em dashes. Branch `kiln-25` only; no push, no merge (owner's word at phase end).
- Bootstrap: `optk.c` must compile with the committed `src/compiler/cc`; proof is the forced committed-cc double build of `kiln.bin`, `cmp` clean (ref cc cannot compile optk.c - documented, PARKED 8).

## Review Focus

Failure modes no task's happy-path tests exercise, each pinned by a named test in the owning task:

- A check that CAN fire gets deleted (signedness: `bhs` vs `bhi` after the cmp pair; a register re-written between def and cmp). Pinned: `deadtrap` refuses-side cases + probe fixture polarity pins (Task 1 + Task 3).
- A tail still fallen-into by a live earlier tail gets deleted. Pinned: probe fixture `fall.s` and the `deadtrap` golden pair fallthrough kept (Task 1 + Task 3).
- A shared tail with one live brancher orphaned anyway, or a shared tail double-attributed. Pinned: probe fixture `shared.s`; `deadtrap` two-checks-one-bound golden (Task 1 + Task 3).
- Rule fires on plain. Pinned: plain-face receipts (check_ref 38/0, frozen hashes) + the flag-state guard's negative case in the `deadtrap` plain goldens (Task 3).
- A loader (`movw`/`movt` pair) deleted while a second compare still reads its register. Pinned: probe fixture `loader.s`; `deadtrap` golden `loader2` (Task 1 + Task 3).

---

### Task 0: first-touch banked nits (docs/comment/fixture only)

Carried from the phase-24 final review (docs/NOTES-phase24.md "Next phase first touch").

**Files:**
- Modify: `docs/HANDOVER.md` (0aj. attribution line), `docs/NOTES-phase24.md` (CLOSE attribution line), `src/kiln/optk.c` (`in_speed_set` header comment only), `tests/kiln/optcases/sz24fp.kiln` + goldens under `tests/kiln/golden-opt/` (the `moved` case).

**Interfaces:**
- Produces: nothing consumable; must not move `kiln.bin` or any existing golden.

- [ ] **Step 1:** In HANDOVER `0aj.` and NOTES-phase24 CLOSE, amend "32 pins = 16 sources x 2 faces" with the true split: "(18 sources: 8 both-face + 10 one-face; 21 firings `-O`, 11+10 shared `-Os`)". Reword the `in_speed_set` header so id 17 is described as a trim-arm id with its own KOPTFIRE line, not a peep kfire.
- [ ] **Step 2:** Add a `moved` fn to `sz24fp.kiln` ONLY if the dialect can spell a frame-0 body that changes sp between head and drain (check how a body push lowers in an sz==0 kiln fn first); it pins the fp17 sp-belt refusal as a small labeled case. If the dialect cannot spell it, record why in NOTES-phase25 and skip. Re-bless via `check_kiln` bless flags (docstrings).
- [ ] **Step 3:** Verify nothing moved: `make` clean; `sha256sum root/bin/kiln.bin` still `3232829e...`/396211; `python3 tools/check_kiln.py --pc` 495+green; `--opt-asm` green with all PRE-EXISTING goldens unmoved (only sz24fp's own may differ). A comment edit that moves bytes means code moved - STOP.
- [ ] **Step 4:** Commit: `kiln phase 25 first touch: banked phase-24 nits - attribution split wording, in_speed_set header truth, sz24fp sp-belt case`.

### Task 1: the traps25 probe (prices the phase; owns the gate numbers)

**Files:**
- Create: `tools/fingerprint_traps25.py`
- Create: `tests/probes/traps25/` fixtures + `.expect` files; `docs/NOTES-phase25.md`
- Reference (read-only): `tools/fingerprint_size24.py` recognizers (`_c2_*`), `build/fp24/` corpus.

**Interfaces:**
- Consumes: `fingerprint_size24.py` module (import its recognizers and corpus paths; CLI flags `--emit`, `--fixtures`, `--column` follow its conventions).
- Produces: printed tables - per-file + TOTAL for BOTH faces (`-Os` authoritative, `-O` census beside it): dead/live/unknown const_idx re-check; site bytes WITH loader pricing; tail blocks: bytes, brancher counts, orphanable yes/no under the spec's two guards. Apps/kbench split and % of the 555043 B apps ledger. Fixtures pass; NOTES tables byte-equal. Task 2 quotes these lines VERBATIM.

- [ ] **Step 1 (TDD):** Write fixtures FIRST, each with a hand-computed `.expect` (recompute by hand before running, per repo law): `dead.s` (dead cmp+branch, loader feeds only it, tail with the epilogue drain above it - expect dead=1, site bytes incl. loader, tail orphanable=1); `live.s` (same shape, condition CAN hold - dead=0); `polarity.s` (bhs-vs-bhi pair, one dead one live); `shared.s` (two checks into one tail; both dead - one block; one live brancher - orphanable=0, per-site pricing would double-count - pin it); `fall.s` (dead tail whose nearest surviving line above is a live tail body - orphanable=0); `loader.s` (loader pair read by a second compare - loader not counted). Run `--fixtures`, show the FAILs.
- [ ] **Step 2:** Implement `tools/fingerprint_traps25.py`: import the col-2 recognizers; add the fresh polarity/deadness table, loader pricing (movw/movt pair feeding ONLY that cmp, single-reader check across the window), tail-block ownership (map tail label -> branchers; all-dead = candidate) and the fallthrough guard (nearest surviving line above the run is the epilogue drain or unconditional `b`/`bx`); price every deleted line at its encoding size (phase-24's `NEEDS`/idiom encoding law, extended to `add sp, #N`, `mov #/movw/movt` tail bodies). Emit both faces: `-Os` corpus as committed; the `-O` corpus via the same emit path at `-O` (write to `build/fp25o/`; keep `--emit` regenerating both).
- [ ] **Step 3:** `python3 tools/fingerprint_traps25.py --fixtures` all PASS; full run writes the tables; NOTES-phase25.md carries them byte-equal (diff-prove it, independent extraction like phase 24's).
- [ ] **Step 4:** Reconcile against phase 24's banked numbers and PRINT the delta honestly (97 -> fresh count; any live/unknown site named). If the fresh count is materially lower, still finish and present - task 0 law.
- [ ] **Step 5:** Commit: `kiln phase 25 probe: fresh deadness table, shared-tail-block and loader pricing, both-face census - gate numbers printed at digest <digest>`.

### Task 2: OWNER GATE (stop - controller + owner, no implementation)

- [ ] **Step 1:** Write the gate menu into `docs/NOTES-phase25.md`: the fresh `-Os` apps numbers (sites + tail blocks, encoding bytes, % of ledger), the `-O` census, the refusal list summary, and the two options (ship / measured kill), quoting the probe lines verbatim. Commit.
- [ ] **Step 2:** STOP. The controller presents it; Tasks 3-4 run ONLY after the owner's GO.

### Task 3: optk rule 18 (only after GO)

**Files:**
- Modify: `src/kiln/optk.c` (new late sweep after `trim_frames` in `opt_pass`; `rule_face`/stage masks; `KOPT_TRACE` id 18; flag-state guard per the PLAIN TRAP)
- Create: `tests/kiln/optcases/deadtrap.kiln` (+ `tools/check_kiln.py` shape detectors); goldens via bless.

**Interfaces:**
- Consumes: Task 1's law (identical shape rules - the probe is the oracle: after shipping, `--column` re-print must show fired sites drop to 0 with named refusals only); Task 2's GO and expected firing counts.
- Produces: `KOPTFIRE 18` lines (one per firing, tail-owning firings marked); restated goldens; new corpus digest; restated `kiln.bin` (sha256 + size in the report).

- [ ] **Step 1 (TDD):** `deadtrap.kiln` cases: `pick` (single dead check + orphanable tail - pair and tail die on BOTH faces, live on plain); `keep` (live check); `polar` (bhs dead / bhi live pair); `share` (two checks one bound: one dead - tail stays, dead site dies; second case all-dead - tail goes, attributed to the last firer); `fall` (dead tail under a live tail - tail stays, site dies); `loader2` (loader read twice - site lines die, loader stays). `## opt:` grading per sz24fp's convention. Show the pre-rule FAILs on `check_kiln --pc`.
- [ ] **Step 2:** Implement in `optk.c`: fail-closed scan mirroring the probe (walk per fp17's idiom helpers; polarity table; loader single-reader; tail ownership + fallthrough guard over the line array; `wmain` refuses; anything unknown refuses). Stage: after `trim_frames`; enter all four stage masks; gate on the real `-O`/`-Os` flag state AND `rule_face(18)`; `in_speed_set` untouched except its comment stays true.
- [ ] **Step 3:** `make`; `check_kiln --pc` green; `--opt-asm`: EVERY moved pin attributes to `KOPTFIRE 18` per the receipt equation (site lines + tail blocks once each); head/tail reconcile per file; expected counts match Task 1's printed census per face (state the two numbers); zero residuals = STOP if not. Re-bless from the reference face only.
- [ ] **Step 4:** Behavior + freeze: `check_ports --pc` 228/0 and `--pc --opt` 456/0 (clean-partition worktree if the known ls-order mount tax appears - cite both); `check_edit --pc` 14; `make ref` + `check_ref` 38/0; `editk.bin` `227f09f8`/37865 and plain `libt2.a` `c90178bb`/2874 unmoved; `check_basic --pc`; `check_libs`; `bench_kiln --pc` digests EQUAL across all five builds (behavior proof: removing never-taken checks changes no output byte).
- [ ] **Step 5:** Gate arithmetic from the goldens: encoding bytes deleted at fired apps sites + tail blocks on `-Os` vs the 167 B floor; every number from attributed lines, none estimated. Under floor = STOP, report, owner rules.
- [ ] **Step 6:** `kiln.bin` restated: forced committed-cc double build, `cmp` clean; sha256/size into the report. Commit (fixtures-RED commit first, per ritual).

### Task 4: probe re-run, records, close-out

**Files:** Modify `docs/NOTES-phase25.md`, `docs/HANDOVER.md` (new `0ak.`), `docs/kiln-ladder.md`.

- [ ] **Step 1:** Fresh `--emit` + full probe run: fired const_idx sites now 0 (or named refusals); live/unknown unmoved; `-O` face likewise; new corpus digests recorded; NOTES tables re-stamped byte-equal.
- [ ] **Step 2:** HANDOVER `0ak.` full record in 0aj. house shape (probe, gate, rule + attribution + receipts, kiln.bin receipt, what stays parked); ladder register: trap-pricing item shipped-in-part (text slice done, emitter classes still parked), new `-Os`/`-O` ledger numbers, kiln.bin face entry.
- [ ] **Step 3:** Whole-suite receipt run (make, make check, check_ref, check_kiln both legs, ports matrix, edit, basic, libs, bench) logged with commands + tails in NOTES CLOSE. Known-mount ls fails logged as the known environment class, never re-blessed.
- [ ] **Step 4:** Commit: `kiln phase 25 close-out: rule 18 shipped - <N> dead checks and <M> tail blocks gone on -Os (-<X> B encodings, apps), receipts, records`.
