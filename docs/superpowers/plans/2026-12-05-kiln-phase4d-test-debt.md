# Kiln phase 4d — test-debt closeout Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Close every documented-but-untested kiln leg: `^R`'s `(exit N)` path and basic-on-board get a golden (one un-marking), `gen_bytes` and `reserve` get the two agreed guards — board-proven, books balanced.

**Architecture:** `tests/edit/rmbasexit.txt` already exercises the nonzero-exit `^R` child but is `## board-only:` with no golden, so nothing PC-side ever compares it. Dropping the mark, blessing the C golden, and letting the next board sweep anchor BOTH legs against that golden closes both 4b1 deferrals with one corpus change plus a comment-truth pass. The guards are one parse-time `SystemExit` (tools) and one `blo.w` (compiler).

**Tech stack:** kiln corpus + `check_edit.py`/`check_kiln.py`, ARM asm emission, python checkers, RP2350 bench over telnet.

**Spec:** `docs/superpowers/specs/2026-12-05-kiln-phase4d-test-debt-design.md` (owner-approved; its fallback ruling for the rmbasexit golden is binding).

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c` (oracle), every EXISTING `tests/edit/golden/**` file (rmbasexit's golden is NEW — allowed; any other movement = wrong mechanism, stop, never bless harder).
- `tests/kiln/golden` may move ONLY `reserve.s` and `reservenoop.s` (the guard adds one instruction to every reserve user) + new case goldens. Any other move = stop.
- `--selfhost` SEVEN IDENTICAL at the phase head — mandatory, `emit.c` changes (4c's binding rule).
- Parity: `check_edit.py --pc` 14 PASS + 2 SKIP, streams otherwise frozen; `--board` FULL twice green at the gate (editk.bin bytes change).
- Bench: single serial port (auto-found), never kill a screen, hub recovery ONLY `uhubctl -l 3-1.4 -p 4 -a cycle -d 3`; telnetd 2323/sesame at 192.168.1.150 (runner self-starts); first post-reset serial run may falsely no-answer — re-run once.
- Bootstrap: `emit.c` stays inside the committed cc's subset (`make` proves).
- No push or merge without the owner's word. Worktree `/home/pontus/.local/share/opencode/worktree/59c0f9/kiln-4d`, branch `kiln-4d` from main `478ee02`.
- No qwen-worker — native harness subagent dispatch only.

## Review Focus

- **One new golden, zero moved ones**: the phase's core evidence discipline (Tasks 1).
- **The golden must survive hardware**: the spec's fallback (re-mark + record + stop) is a FIRST-CLASS outcome of the gate sweep, not a failure to be bandaged — the error-prefix prefix question (FILE vs PATH) is the named risk (Task 4).
- **The guard lands on the SHARED OOM trap**, one instruction, flags proven live at the branch point; exactly the two allowed kiln goldens move (Task 3).
- **Prose matches measurement**: case comment, port comment, HANDOVER/NOTES must state what the suites NOW prove (Tasks 1, 4).

---

### Task 1: un-mark `rmbasexit` — the `(exit N)` leg gets a golden

**Files:**
- Modify: `tests/edit/rmbasexit.txt` (drop `## board-only:`, rewrite its comment block to shipped reality), `src/kiln/apps/edit.kiln` (the runbas comment's "no script covers it" admission, ~:448-470 — comment only, kiln comments emit no bytes)
- Create (via `--bless`): rmbasexit's golden file(s) under `tests/edit/golden/`

**Interfaces:**
- Produces: `check_edit.py --pc` at **14 PASS + 2 SKIP**; board later runs rmbasexit golden-anchored (still 16 board cases — it already ran there). Task 4 cites the golden's existence.

- [ ] **Step 1:** Read `tests/edit/rmbasexit.txt` (its comment explains the mechanism: `^R` saves, clears, execs `/bin/basic.bin` on the FILE, child prints `<file>:1: Syntax error` exits 1, editor tail glues ` (exit 1)`, any key repaints, `^X` exits 0). Drop the `## board-only: board basic` line; rewrite the comment: PC golden exists since 4d, the child's rc reaches the note on BOTH legs, and keep the `PATH`/`FILE` prefix explanation (the prefix is the file argument runbas passes — identical on both sides through the editor; the recon's direct `echo | basic` run just had a different argv).
- [ ] **Step 2:** `python3 tools/check_edit.py --pc --bless` then `git status tests/edit/golden` — ONLY rmbasexit's new golden file(s) appear (A, not M). Re-run `--pc` → **14 PASS + 2 SKIP**, then `--kiln` leg green (port byte-equal on the new case). Any OTHER golden moving = STOP, report.
- [ ] **Step 3:** edit.kiln runbas comment: replace the "no script covers it" claim with the truth (rmbasexit.txt covers the rc!=0 leg; runbasic.txt the rc==0 leg).
- [ ] **Step 4:** `make check` rc 0. Commit (case + both comments + golden): `kiln: rmbasexit sheds board-only - the exit-N leg gets a golden at PC`.

### Task 2: `gen_bytes` parse-time width guard

**Files:**
- Modify: `tools/check_edit.py` (the `elif key == 'gen':` branch — refuse `width < 10` there, house voice of the existing `## gen:` refusals ~:200-202)

**Interfaces:**
- Produces: `## gen: lines <count> <width>` with `width < 10` → `SystemExit` naming the constraint (`%08d` prefix + newline floor), before any staging; `--pc`/`--board` both refuse because it dies at parse.

- [ ] **Step 1 (RED):** temp in-corpus case file with BOTH `## gen: lines 4 9` and `## board-only:` — `--pc` currently parses it fine (no error) and `--board` would stage 13-col lines. Record RED.
- [ ] **Step 2:** implement at parse; pins GREEN: crafted file → named error rc!=0 on `--pc` AND `--board`; DELETE the temp file, `git status` clean (no corpus-dir override exists — use the in-corpus throwaway and say so).
- [ ] **Step 3:** `check_edit.py --pc` → 14 PASS + 2 SKIP unchanged; `make check` rc 0. Commit: `tools: gen width refuses below the eight-digit prefix at parse`.

### Task 3: `reserve` absurd-n guard

**Files:**
- Modify: `src/kiln/emit.c` (`emit_reserve`: one `blo.w` to the shared OOM label immediately after `subs r1, r1, r0`, ~:946)
- Create: `tests/kiln/reserveoom.kiln` (or corpus-convention name) — run case: `reserve` a Buf to an absurd n (e.g. 3000000000); `## expect:` EMPTY, `## exit: 1`

**Interfaces:**
- Produces: `reserve(&mut t, n)` with `n > DGROW` offset → the SHARED pool-OOM trap (same label, same message as cursors-meet), exit 1, no wrapped cursor ever committed. `check_kiln --pc` → **122**. Only `reserve.s` + `reservenoop.s` move (guard is unconditional for reserve users).

- [ ] **Step 1 (RED):** add the case — today absurd n passes the fit check (wrapped cursor committed; program proceeds and dies later or misbehaves — pin what today actually does by running it under qemu first). RED = case's `## exit: 1` + empty stdout not yet satisfied (or the trap message differs). Record.
- [ ] **Step 2:** insert the `blo.w`; the borrow from `subs` IS `n > DGROW offset`; recon verified the instructions between `subs` and the old `cmp` (addw/ldr) do not touch flags — double-check, and place the `blo` adjacent to the `subs` regardless so it can't rot. GREEN: case traps with the shared OOM line on stderr (throwaway qemu probe, quote in commit body), rc 1, stdout empty.
- [ ] **Step 3:** `check_kiln.py --pc` → 122; `git diff --stat -- tests/kiln/golden` shows exactly `reserve.s` `reservenoop.s` (M) + your new case's golden (A). `check_edit.py --pc` 14 + 2 SKIP (editk.bin rebuilt by `make` — guard changes its bytes, streams must NOT move; STOP if they do). `make` bootstrap + `make check` rc 0. Commit: `kiln: reserve refuses what a 32-bit cursor cannot hold - one blo to the shared OOM`.

### Task 4: gates + docs

- [ ] **Step 1 (full gate list at the head, sequential, bench included):** `make` → `check_kiln --pc` 122 → `check_edit --pc` 14+2 → `check_make --pc` → `make check` 0 → `check_ref` different: 0 → `san_kiln.sh` 0 hits (auto-derives 244 runs) → `soup_kiln.py --cases 300 --seed 20261206` (FRESH seed) → **`check_toolchain.py --selfhost` seven IDENTICAL** → `check_edit.py --board` FULL **sweep 1** (16/16, rmbasexit golden-equal both legs — the spec's fallback decision point: on a genuine PC-vs-board stream divergence, re-mark, record the measurement in NOTES, and STOP for controller ruling rather than bandaging) → **sweep 2** identical.
- [ ] **Step 2 (goldens audit):** `git diff 478ee02..HEAD -- tests/edit/golden` shows ONLY the new rmbasexit golden (+ its data golden if the runner keeps one); `git diff 478ee02..HEAD -- tests/kiln/golden` shows ONLY reserve.s/reservenoop.s + the new case golden. Anything else = STOP.
- [ ] **Step 3 (docs):** NOTES `## Current state (Phase 4d complete)` (what landed, with numbers: 14+2, 122, guard instruction, rmbasexit both-leg proof incl. the `(exit 1)` bytes, selfhost shas, gates); HANDOVER new entry `0p` newest-first — mirror exactly how 0n/0o treat their predecessor tails (check first; do not invent a new convention); AGENTS.md: touch ONLY if a row text now lies (the kiln row's board-leg enumeration says "keys-delay/naws/bigfile" — rmbasexit is NOT board-only anymore, so the row stays honest only if that list is understood as examples; if unsure leave it — the board case count never appears in the row).
- [ ] **Step 4:** show the owner the evidence table; nothing pushed or merged without their word.

## Self-review notes (controller)

Coverage: goal 1 → Task 1 (both 4b1 deferrals close on the board via one case); goal 2 → Task 2; goal 3 → Task 3; gates/docs → Task 4. Interfaces agree: `14 PASS + 2 SKIP` (T1→T2→T3→T4), `122` cases (T3→T4), guard-on-shared-OOM (T3 spec echo). Parallelism: T1 and T2 touch disjoint files and neither rebuilds kiln — they may run concurrently with lock-retry commit guidance; T3 rebuilds `root/bin/*` so it runs alone; T4 owns the bench. Bench appears only in T4.
