# Kiln phase 24 size probe - implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build `tools/fingerprint_size24.py` - a three-column size census over the `-Os` corpus - run it, present the verdict, and implement ONLY the owner-gated winning column.

**Architecture:** A read-only text probe (no imports from optk.c) that mirrors cc's licm laws over `.s` files compiled `kiln -Os -S`, plus two simpler censuses (trap branches, parked chores). Its printed tables are the gate input; implementation (if any) lands as optk.c rule ids in the SIZE set.

**Tech Stack:** Python 3 (probe, fixtures), C inside the cc-subset (optk.c rules), `check_kiln.py --opt-asm` + `check_ports.py` as grading harnesses.

**Spec:** `docs/superpowers/specs/2026-12-15-kiln-phase24-size-probe-design.md` (read it with this plan; spec sections are cited as "spec Goal 1c" etc.)

## Global Constraints

- Size axis on `-Os`; NO time claim anywhere; any quoted ms re-times its baseline IN-SESSION (drift law, HANDOVER 0ai.).
- Plain face byte-frozen: `check_ref` 38/0; `root/bin/editk.bin` sha256 `227f09f8...`/37865; plain `build/lib/libt2.a` `c90178bb...`/2874 - UNMOVED or the phase stops.
- Behavior law: `check_ports --pc` 228/0 and `--pc --opt` 456/0 (both faces) - an optimized face may change HOW, never WHAT.
- `-Os` re-pin is sanctioned ONLY for the winning rule's firings: every moved pin line mechanically attributed, zero residuals; goldens blessed from the reference face only.
- A new optk rule rides the SIZE set: fires on `-Os` AND `-O` (axes law); id numbers: next free is 17.
- optk.c stays inside the committed cc's subset: build every change also with the committed `src/compiler/cc` and `build/ref/cc` (run `make ref` first if absent).
- Probe law (fingerprint_promote): every NOTES table byte-equal to the probe's printed output; `--emit` regenerates the corpus; one-command reproducibility.
- Fiction columns (r4-r6 callee-saved, r7 frame base) are labeled FICTION at every print and NEVER enter a gate number (spec Goal 1c).
- Commits: detailed messages in repo style, NO em dashes.
- `make` before any checker run; `make ref` before `check_ref`.

## Review Focus

1. **Fiction leakage:** a FICTION number blended into `static`/`reachable` totals would silently poison the pre-registered gate - fixtures pin that fiction prints on its own labeled line.
2. **Corpus drift:** the gate is against THIS head's `-Os` ledger - the digest line makes any corpus/source move between probe run and gate loud.
3. **Attribution completeness at re-pin (only if implementation runs):** a pin line moved by something other than the winning rule = law violation - the attribution step must reach zero residuals before the commit.
4. **Plain-face collateral:** a rule firing outside `-O`/`-Os` (plain flag parse) - check_ref + frozen hashes gate every implementation task.
5. **Reproducibility:** NOTES tables copied while the probe was reading a stale `build/fp24` - re-run after `--emit` and diff before committing docs.

---

### Task 1: Probe skeleton - corpus, fixtures harness, column 3 (chores)

**Files:**
- Create: `tools/fingerprint_size24.py`
- Create: `tests/probes/sz24/parkdecl.s`, `tests/probes/sz24/parkdecl.expect`, `tests/probes/sz24/sz0fp.s`, `tests/probes/sz24/sz0fp.expect`
- Create: `docs/NOTES-phase24.md` (skeleton: goal, hypothesis, ruled-out, next - the AGENTS.md debugging ledger)

**Interfaces:**
- Produces: `emit_corpus()` -> `build/fp24/{apps,kbench}/NAME.s` (17 `src/kiln/apps/*.kiln` + 5 `tests/kbench/*.kiln`, all `kiln -Os -S`, `build/host/kiln`); `corpus_digest()` -> sha256 over sorted `name\0bytes`; `load_lines(path)` -> list of dicts `{kind, text, target, cond}` mirroring optk's kinds (`INS LAB BAR BR DAT`); `col3(text)` -> `{'park_decline': n, 'sz0_pairs': n, 'dce_firable': n}`; CLI `--emit`, `--fixtures`, `--column N`, default = full run. Consumed by Tasks 2-4.

- [ ] **Step 1: Write the failing fixture** - `tests/probes/sz24/sz0fp.s` is a hand-written 3-function `-Os`-style `.s` (function-head `.global`/`NAME:` pairs, a `sub.sp` frame trio, one function with the `sz==0` pair `mov\tsp, r7` + `mov\tr7, sp` kept, one without); `.expect` holds the exact one-line report the probe must print (`sz0: fns=2 pairs=1`). `parkdecl.s` inlines the park-decline fingerprint the way the phase-23 fixtures pin shapes: the `push {r7, lr}` + `sub.w sp, sp, r1` + parked-hidden-dest trio that trace id 12 counts (read the print in `optk.c` `#ifdef KOPT_TRACE` id-12 site first; mirror what it fires ON).

- [ ] **Step 2: Run, verify failure** - `python3 tools/fingerprint_size24.py --fixtures` fails (no such file / no code).

- [ ] **Step 3: Implement skeleton** - corpus emit via `subprocess.run([KILN, '-Os', '-S', '-o', out, src])` over the two globs (style copied from `fingerprint_promote.py:787-803`); digest; `load_lines` (classify by leading `.`, `NAME:`, mnemonic vs branch `b<cc>.w` table copied from optk:160-175 - literal mirror, no import); `--fixtures` runs each `NAME.s` through the column fns and diffs against `.expect` byte-exactly; col3: `sz0_pairs` counts `mov\tsp, r7` immediately followed (ignoring BAR kinds) by a window-tail `mov\tr7, sp`-epilogue keep; `park_decline` counts the id-12 fingerprint; `dce_firable` counts `mov rX, rY` (X in r0-r3) whose X is dead before rewrite (peep_dce grammar, optk:223 neighbors) - text approximation labeled `approx` in the print.

- [ ] **Step 4: Fixtures pass; corpus census** - `python3 tools/fingerprint_size24.py --emit && python3 tools/fingerprint_size24.py --column 3` prints per-app lines + `TOTAL` + `corpus <sha256>`; sanity: `sz0_pairs` > 0 somewhere (the idiom is known-present; HANDOVER 0ag "kept by decision"), else the recognizer is wrong - fix it, do not report zero.

- [ ] **Step 5: NOTES skeleton + commit** - `docs/NOTES-phase24.md`: goal, current hypothesis, ruled-out (empty), next (col 1); commit `probe: skeleton + column 3 (chores census) - corpus build/fp24 -Os faces, fixtures pin sz0/park fingerprints, digest <sha> at this head`.

### Task 2: Column 1 - licm mirror (static + reachable + fictions)

**Files:**
- Modify: `tools/fingerprint_size24.py`
- Create: `tests/probes/sz24/licmhoist.s|.expect`, `tests/probes/sz24/licmrefuse.s|.expect`

**Interfaces:**
- Consumes: `load_lines`, corpus paths from Task 1.
- Produces: `licm_regions(lines)` -> `[(c, b)]` per cc's `c..b` law (spec: recon bullet "one authoritative region law"); `col1(lines)` -> `{'static': int, 'reachable': int, 'fic_r4r6': int, 'fic_r7': int, 'hoists': int, 'foldset': str}` (bytes, negative = growth); `FOLDSET` module constant - the EXACT fold list `reachable` assumes, printed verbatim.

- [ ] **Step 1: Failing fixtures** - `licmhoist.s`: loop `kL1: ... movw r0, #lo(sym) / movt r0, #hi(sym) / add.w r0, r0, r9 / ldr r1, [r0] / cmp/add rX, #1 / b<.w kL1` with a SECOND reader of `r0` in the body (licm-only win needs >=2 readers after `--emit`), loop-back `b` to `kL1`; `.expect` pins region count, hoists, `static` bytes >= 0 (a single hoist grows: +1 line above head) AND `reachable` bytes < 0 (movw/movt pair killed once readers rewrite) - numbers computed by hand from encoding widths (2/4 B per spelling, spec "Left to the builder": fix widths here, they become the constants). `licmrefuse.s`: same loop plus (a) a `bl` between candidate and head (calls rule kills r0-r3 dest), (b) a body `push {r0}`/matching `pop`, (c) a candidate whose source `r1` the loop writes (wmask), (d) a line with no r9 read - `.expect`: `hoists=0`, static == 0.

- [ ] **Step 2: Run, verify failure.**

- [ ] **Step 3: Implement the mirror** - `licm_mnem` list copied verbatim from `licm.c` (header comment block); regions per cc law: `c` = first line of the loop body region walking BACK over branches landing on the head label (licm.c:158-163), `b` = line after the back-edge; pass-1 out-of-loop-reach walk (mirrors licm.c:230-250 `outl[]` fixpoint, fail closed on unresolvable labels); pass-2 wmask/cstack/dmask loop mirroring licm.c:252-318 including the never-move-twice mark semantics (a hoisted line's rewrite is inert to re-census); `static` = delta of hoisting ONLY (copy above + body rewrite, same-length per cc's in-place body edit); `reachable` = static + fold model: dead-`movw/movt`-pair kill after readers rewrite to direct `[rBase,#N]` uses, the fold list appended to `FOLDSET`; fictions computed on the SAME candidate scan with dest widened to r4-r6 (add per-function prologue-growth term 4 B/function) and base=r7 respectively, printed only behind a `FICTION` label.

- [ ] **Step 4: Fixtures pass; full run** - `--emit && full run` prints columns; verify `static >= 0` everywhere (if any app prints `static < 0` the model is blending folds into static - fix before proceeding); record the four totals in NOTES with the corpus digest.

- [ ] **Step 5: Commit** - `probe: column 1 - licm law mirror (cc c..b region, wmask/cstack/call/branch walks verbatim), static vs reachable split, FOLDSET printed, FICTION columns labeled, fixtures pin hoist + all four refuses`.

### Task 3: Column 2 - trap-branch census

**Files:**
- Modify: `tools/fingerprint_size24.py`
- Create: `tests/probes/sz24/traps.s|.expect`

**Interfaces:**
- Consumes: `load_lines`.
- Produces: `col2(lines)` -> `{'total': n, 'const_idx': n, 'loop_bounded': n, 'fresh_len': n, 'other': n}`; each slice printed with a `needs-emitter-channel: yes|no` tag derived from a fixed table (all classes `yes` except `const_idx`).

- [ ] **Step 1: Failing fixture** - `traps.s` hand-builds the trap idiom read from the emit.c bounds/OOM sites (grep the check+`b<.w`-to-trap-label emission in `src/kiln/emit.c` first; one example per class + two unclassifiable); `.expect` pins `total=6 const_idx=1 loop_bounded=2 fresh_len=1 other=2`.

- [ ] **Step 2: Run, verify failure.**

- [ ] **Step 3: Implement classifiers** - idiom = the cmp/subs + conditional branch to a trap label pattern per emit.c; classes: `const_idx` (#imm index, label-visible literal bound), `loop_bounded` (index reg written only by a counter in a licm-region from Task 2 with constant bound), `fresh_len` (len-read fed by a just-prior push/store to the same slot), else `other`. Print states the honest limit: text-side ceilings only, the real proof needs the `@prom`-style channel (spec Goal 1b).

- [ ] **Step 4: Fixtures pass; record totals + digest in NOTES.**

- [ ] **Step 5: Commit** - `probe: column 2 - trap census with four provability classes, emitter-channel tags, fixture pins the classes`.

### Task 4: Verdict + GATE presentation (docs; stops the phase on schedule)

**Files:**
- Modify: `docs/NOTES-phase24.md`
- Create: nothing

**Interfaces:**
- Consumes: all probe totals + digest from Tasks 1-3.
- Produces: the gate menu the owner pre-registers against: named projection, byte totals, `% of -Os ledger` for each candidate (ledger = 17-app `.s` byte total printed by the probe), and the STOP/CONTINUE record.

- [ ] **Step 1: Full clean run** - `make && python3 tools/fingerprint_size24.py --emit && python3 tools/fingerprint_size24.py | tee /tmp/opencode/sz24-run.txt`; paste tables VERBATIM into NOTES (byte-equal law, Review Focus 5).

- [ ] **Step 2: Verdict section** - per column: bytes, ledger %, kill-or-live against `static` vs `reachable` semantics; state the ONE reachable-column-1 back-to-owner fork plainly (which FOLDSET members would need licensing onto `-Os`, spec Goal 1c) with its byte price.

- [ ] **Step 3: HANDOVER + commit** - one-line "phase 24 probe at head <sha>, corpus <digest>, awaiting owner gate" under a `0aj.` stub; commit `kiln phase 24 probe: three columns at head <sha> - column verdicts, gate menu, no implementation yet`.

- [ ] **Step 4: GATE - STOP.** Present NOTES verdict + gate menu to the owner: the named projection + %-gate they pre-register, and whether the column-1 fold licensing is granted. Do NOT start Task 5 without it (spec: "pre-registered ... after the probe's printed numbers"). Record the ruling in NOTES as `OWNER GATE (date): ...` and commit.

### Task 5: Winning-column implementation (CONDITIONAL - runs only if the gate says CONTINUE)

**Files (shape depends on winner; enumerate at gate time, default = column 3 chores):**
- Column 3 winner: Modify `src/kiln/optk.c` (new rule id 17+ in the SIZE set; per chore: park-decline law change / `sz==0` dismantle / `peep_dce` keep), Create `src/kiln/cases/sz24*.kiln` fixtures under `## opt:`.
- Column 1 winner (`reachable` + owner-licensed fold): new rule id self-contained (re-writes its own consumers; NO new post-pass seam - spec "License boundary").

**Interfaces:**
- Consumes: probe census as the expected firing-count oracle; `check_kiln --opt-asm` faces.
- Produces: re-pinned `-Os`/`-O` goldens with a zero-residual attribution table; shipped rule.

- [ ] **Step 1: RED fixtures first** - one `## opt:` case per winning shape (`sz24*.kiln`) graded 3 faces on qemu; run, verify the expected FAILs pre-fix.
- [ ] **Step 2: Implement the rule**; `make` with committed cc + `build/ref/cc` (bootstrap).
- [ ] **Step 3: Attribution** - `check_kiln --opt-asm`, diff every moved pin to a named firing (probe-forecast counts as the cross-oracle); residual must be 0; re-bless from the reference face only.
- [ ] **Step 4: Behavior + freeze** - `check_ports --pc`, `--pc --opt` (456/0), `check_edit --pc` 14, `check_ref` 38/0, frozen hashes UNMOVED; `bench_kiln --pc` digests equal.
- [ ] **Step 5: `kiln.bin` restatement** - forced committed-cc double build, `cmp` clean; sha256/size receipt into NOTES (root/bin is gitignored).
- [ ] **Step 6: Commit** per rule with the full receipt style.

### Task 6: Close-out records

**Files:** Modify `docs/kiln-ladder.md` (register: struck/win items, chores census closure), `docs/HANDOVER.md` (`0aj.` full record), `docs/NOTES-phase24.md` (CLOSE).

- [ ] **Step 1:** Ladder: update register items this phase closed (3, chores; plus the column verdict), section ledger with the new `-Os` numbers if implementation ran; board legs stay owner-gated and are NOT part of this plan.
- [ ] **Step 2:** HANDOVER `0aj.`: numbers-first record in 0ai. style - probe verdict, gate text, what shipped/killed, receipts, PARKED list (incl. `--board --opt` trap already parked elsewhere; column 2 emitter phase if priced).
- [ ] **Step 3:** Whole-suite receipt run (`make check`, `check_kiln --pc` + `--opt-asm`) logged in NOTES CLOSE; commit.

---

Self-review: spec Goal 1 (three columns) -> Tasks 1-3; Goal 2 (verdict NOTES) -> Task 4; Goal 3 (winning column only, gated) -> Tasks 4-5; constraints section is Global Constraints verbatim; Review Focus 1-5 pinned by Task 2 S1/S4 (1), Task 1/4 digest steps (2), Task 5 S3 (3), Task 5 S4 (4), Task 4 S1 (5). Fiction/gate separation checked in Task 2 S3-S4. Type names (`col1/col2/col3`, `licm_regions`, `FOLDSET`) consistent across Tasks 2-4.
