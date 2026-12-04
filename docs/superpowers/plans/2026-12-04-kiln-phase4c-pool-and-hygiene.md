# Kiln phase 4c — pool and hygiene Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove the C-vs-Kiln load-size divergence (port scales like C: `size + 262144`), close the bare-literal check hole, fix the four 4a nits, and land the three tools papercuts — board-proven.

**Architecture:** Two new kiln pseudo-builtins, `pool(N)` (re-anchor the program pool before first use, conditional runtime state so all other programs emit byte-identically) and `reserve(&mut t, n)` (grow a Buf in ONE DGROW step instead of the push-doubling ladder). The port stats the file, sizes its pool like C's `malloc(size + 262144)`, and reserves the buffer exactly. A board-only `bigfile` parity case with a runtime-generated 300 KB file proves C and Kiln agree on hardware.

**Tech stack:** C (inside the committed `cc`'s subset — bootstrap), kiln, ARM asm emission, python checkers, RP2350 bench over serial + telnet.

**Spec:** `docs/superpowers/specs/2026-12-04-kiln-phase4c-pool-and-hygiene-design.md` (read it first; rulings there are binding: conditional `pool()` emission, NO `free` of the prologue block, PSRAM-first `big_alloc`, goldens discipline).

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c` (the oracle), `tests/edit/golden/**` (read-only; a moving edit golden = wrong change).
- Editable: `src/kiln/*.c`, `src/kiln/kiln.h`, `src/kiln/prelude.kiln`, `src/kiln/apps/edit.kiln`, `tools/**`, `tests/kiln/**` (new cases; re-bless ONLY where emission legitimately moves — programs not using the new builtins must NOT move), `docs/**`, `Makefile*`.
- Bootstrap: every `src/kiln/*.c` change stays inside the committed `cc`'s C subset; `check_toolchain.py --selfhost` at the phase head is the proof (seven tools IDENTICAL from the NEW sources).
- Parity streams frozen: `check_edit.py --pc` 13 (+2 SKIP) green with UNCHANGED goldens at every task that touches the compiler or port; `--board` green at the gate, twice.
- Bench: port auto-found (`$T2DOS_PORT` / by-id); never kill a screen; hub recovery ONLY `uhubctl -l 3-1.4 -p 4 -a cycle -d 3`; telnetd 2323/`sesame` at 192.168.1.150 (runner starts it if refused); first serial run after a reset may falsely report no answer — re-run once.
- `tests/kiln` goldens move ONLY: the port's own `.s` (it will use `pool()`/`reserve`), and new cases. Any mass re-bless is evidence of the wrong mechanism — stop and report.
- No push or merge without the owner's word. Worktree: `/home/pontus/.local/share/opencode/worktree/59c0f9/kiln-4c`, branch `kiln-4c`.

## Review Focus

- **Non-users emit byte-identically**: a prologue/.Ldata change leaking into programs that never call `pool()`/`reserve` breaks the phase's core invariant silently — pinned by `check_kiln --pc` 111 with only the port's golden moving (Task 2/3 tests).
- **Misuse order traps, never corrupts**: `pool()` after any pool allocation, or `reserve` past a fitting target, must hit a named trap/OOM path, not write outside the pool — pinned by targeted qemu runs (Tasks 2, 3).
- **Oversize `pool(N)` fails loudly**: `malloc` failure exits with the pool OOM message style; never continue on the default pool — pinned by a qemu run (Task 2).
- **The literal hole closes at the CONTRACT, not at putchar**: every builtin `i` position rejects a bare string — pinned by two cases (`putchar`, `exit`) (Task 5).
- **Bigfile parity is not just "opens"**: the case's keys insert AND save, both legs byte-equal streams, rc and fetched bytes — pins the real round trip (Task 4).

---

### Task 1: Heap ceiling spike (throwaway-by-design)

**Files:**
- Modify: `docs/NOTES-kiln.md` (a `## 4c heap` section)

**Interfaces:**
- Produces: the recorded heap ceiling numbers (board malloc ladder, host `host_linux` ladder) and the chosen `RUNTIME_ROOM` value with its arithmetic — Task 3 cites them.

- [ ] **Step 1:** Write `probe.c` in `/tmp/opencode/` (NOT committed): loops `n = 1 MiB..` stepping, `malloc(n)` cumulatively (keep every pointer), prints each success `ok <total bytes>` and exits 0 on first failure after printing `fail <total>`. Build with `src/compiler/cc -o build/probe.bin probe.c` (host), stage with `tools/board.py put`, run with `board.py run '/bin/probe.bin' 30` (write it to `/tmp` on the board is fine — the probe holds heap, not files). Record the board ceiling.
- [ ] **Step 2:** Same ladder natively (`gcc -marm -static` or run `probe.bin` under `qemu-arm ./host_linux -r root`) — record the host ceiling.
- [ ] **Step 3:** Arithmetic step: for the 300 KB bigfile target, C's holding is `300030 + 262144`; the port's will be `POOL (1 MiB, never freed) + pool-size`, and `pool-size = 300030 + 262144 + RUNTIME_ROOM`. Pick `RUNTIME_ROOM` = 65536 (ob 4096 + sc 512 + clip/findbuf growth headroom, rounded up to 64 KiB — adjust with a stated reason if the ladder says otherwise) and record the totals both sides hold at the bigfile case, next to both ceilings.
- [ ] **Step 4:** Record all of it as `## 4c heap` in `docs/NOTES-kiln.md` (trim output to the last successes + the fail line). Commit ONLY NOTES: `kiln: 4c heap ceiling - board and host ladders, room constant`.

### Task 2: `pool(N)` builtin (conditional runtime state)

**Files:**
- Modify: `src/kiln/main.c` (the `builtins` string, `main.c:37`), `src/kiln/check.c` (accept the new number like 200/201 where pseudo-builtins are judged), `src/kiln/emit.c` (pseudo dispatch at `:651-658`; conditional .Ldata words; prologue anchor; `emit_pool`), `src/kiln/kiln.h` (word offsets if needed)
- Create: `src/kiln/tests/pooluse.kiln` (or the corpus's existing dir convention — follow `tests/kiln`'s case shape; check `check_kiln.py` for how cases + goldens are declared before inventing paths)

**Interfaces:**
- Produces: builtin `pool:202:i` usable in kiln source as `pool(N) -> int` (returns N after success); programs referencing it gain runtime words `POOLBASE`/`POOLSZ` appended at the END of `.Ldata` (existing static offsets byte-unchanged) and a prologue that stores the anchors into them; programs NOT referencing it emit byte-identically (the `poolusers` flag follows the `used`-flag pattern the compiler already carries — grep `oomoff`/`used` in `emit.c` for how "only when needed" emission already works).
- Consumes: Task 1's ceiling numbers (for the NOTES record only).

- [ ] **Step 1 (RED):** Add the case source + expected message/shape per the corpus convention: `pool(4096)` called first statement, then a region with `let a = [byte; 64] in r` and a `print` of something derived from `a` (so a real allocation follows); plus a trap case calling `pool(...)` AFTER a region allocation (expected: runtime trap message). Run `check_kiln.py --pc` — new cases fail (unknown builtin). Record the RED output.
- [ ] **Step 2 (implement, per the spec's mechanism):** add `pool:202:i` to `builtins`; in emit, when a program references 202 set `poolusers = 1`; append the two words at .Ldata end; extend the prologue (`emit_glue`, `emit.c:1134-1181`) ONLY when `poolusers`: after the existing aligned-base store sequence, also `POOLBASE = aligned base`, `POOLSZ = POOL`. `emit_pool`: (a) if `DCUR != POOLBASE || DGROW != POOLBASE + POOLSZ`, write the named trap message (new .Ldata string, e.g. `kiln: pool() must run before any allocation\n`) and `exit(1)`; (b) `r0 = n`, `SYS_malloc`; zero → pool OOM message style (`kiln: out of memory` is the compiler's own — use the RUNTIME's existing oom wording pattern; name the message `kiln: the pool request does not fit memory\n`) + exit 1; (c) apply the existing `#7 bic` align to the raw pointer — do NOT free the old block (spec ruling; comment the reason + `u_free`/`Blk` cite); store new base to `POOLBASE`, set `DCUR = base`, `DGROW = base + n`, store `n` to `POOLSZ`; return `n`. NO prologue change without `poolusers`.
- [ ] **Step 3 (GREEN):** `python3 tools/check_kiln.py --pc` — all old cases PASS UNCHANGED (zero goldens move; if any moves, the conditional emission leaked — fix, don't bless), new compile cases pass their goldens.
- [ ] **Step 4 (run pins, throwaway in /tmp/opencode, evidence in the commit message):** `pooluse.kiln` runs under `qemu-arm ./host_linux -r root` printing the derived value; the after-alloc `pool()` run prints the trap message and exits nonzero; `pool(1000000000)` under qemu prints the pool OOM line, exit 1.
- [ ] **Step 5:** `make check` rc 0. Commit (sources + new case files): `kiln: pool(N) re-anchors the program pool - conditional runtime state, byte-identical for non-users` (body: the three run outputs trimmed; note the no-free ruling).

### Task 3: `reserve(&mut t, n)` + the port sizes like C

**Files:**
- Modify: `src/kiln/main.c` (`reserve:203:Mi`), `src/kiln/check.c` (pseudo accept; the `M` position marks the borrowed array like `arg:201:iM`), `src/kiln/emit.c` (`emit_reserve`), `src/kiln/apps/edit.kiln` (`grow_to` call sites `:485`, `:714`; sizing at main; CAPC + comment `:24-30`)

**Interfaces:**
- Consumes: Task 2's `pool(N)`, `POOLBASE`/`POOLSZ` anchors; Task 1's `RUNTIME_ROOM = 65536`.
- Produces: builtin `reserve:203:Mi` — `reserve(&mut t, n) -> int`: if `n <= len t` return `len t` untouched; else ONE DGROW bump of `n` bytes (round as the existing growth does), copy the used bytes once (model the emit on the one-shot DGROW block at `emit.c:344-370`, NOT the doubling ladder at `:292-301`), set the header to `len n` / cap `n` per the existing Buf header layout, return the new capacity. Cursors meet → the pool's existing OOM trap. `edit.kiln`: `grow_to` (the push-ladder fn at `:105`) is replaced by `reserve` at BOTH call sites; main sizes the pool after the existing `stat` (`:705`): `pool(size + 262144 + 65536)`, then `cap = reserve(&mut b, size + 262144)`; the `CAPC` const becomes the gap/slack constant (rename e.g. `GAP`, keep it load-bearing once) and its header comment is rewritten to describe the SHIPPED policy (single-grow, pool sized from stat, C parity, double holding until exit — the false "still loads" claim gone).

- [ ] **Step 1 (RED):** new corpus case: a kiln program `reserve`ing a Buf from 0 to 1000 then printing `len` (golden: 1000); run-check pin (throwaway): reserves 1000 in ONE step — observable because a doubling ladder would need ~1024 (pin `len == 1000` exactly, run under qemu). RED first.
- [ ] **Step 2:** implement `emit_reserve` (no conditional state needed — DGROW/.Ldata+4 exist for every program); GREEN `check_kiln --pc`: only allowed to move are new cases and the PORT's own `.s` (it now emits two builtin calls + GAP rename; `--bless` those with the reason in the commit message).
- [ ] **Step 3:** the `edit.kiln` change (sizing + reserve + comment). Then the freeze proof: `python3 tools/check_edit.py --pc` — 13 PASS on the SAME goldens (capacity is unobservable in the stream; if a golden differs, stop — the stream changed, which the spec bans). `--kiln` leg green.
- [ ] **Step 4 (small-file behavior pin, throwaway):** under qemu, a 10-byte file: open, insert, save, quit — saved bytes exact; confirms the initial gap is still exactly 262144 for any file size (`cap - size == 262144` by construction; print it from a /tmp probe kiln program if you want it explicit).
- [ ] **Step 5:** `make check` rc 0; `check_kiln --pc` final count green. Commit (kiln sources + edit.kiln + blessed port golden): `kiln: the port scales like C - one-step reserve, stat-sized pool, honest CAPC comment` (body: `len == 1000` pin + the parity line).

### Task 4: `bigfile` board-only parity case

**Files:**
- Modify: `tools/check_edit.py` (new header `## gen:` parsing + `Case.gen`; staging hook: materialise + serial `put` like data siblings), `tests/edit/bigfile.txt` (new case)

**Interfaces:**
- Produces: header `## gen: lines <count> <width>` — runner builds `count` lines, each `%08d <filler>` style deterministic bytes, `width` incl. newline, file committed NOWHERE; PC legs SKIP the case (`board-only`, existing mechanism). Board leg keys: open `big.txt`, Home, insert `X`, save (`^O`), quit (`^X`) — SAME keys both binaries; after both legs: streams (folded) equal to EACH OTHER, rc equal, and each fetched saved file byte-equal to `b'X' + generated` (insert at Home — adjust to what the keys actually do, but the expectation must be computed from the generated bytes, not blessed).
- Consumes: Task 3's port (a stale binary proves nothing — the runner re-stages `edit.bin`/`editk.bin` itself; confirm the staging is by-hash or re-puts unconditionally and fix it if it skips same-name-different-bytes).

- [ ] **Step 1:** implement `## gen:` + case file (`board-only`, `timeout:` generous — a 300 KB serial put + two runs; 120 s per leg if the quiet-timeout logic allows, else per the runner's timeout semantics). `python3 tools/check_edit.py --pc` → 13 + 3 SKIP.
- [ ] **Step 2:** `python3 tools/check_edit.py --board bigfile -v` — FIRST BOARD PROOF OF THE FIX: Kiln leg loads, edits, saves the 300 KB file (before Task 3 this leg died at load with `index out of bounds: 262144`); both legs' streams equal, fetched files byte-equal to expected. Record trimmed evidence. If the serial `put` of 300 KB turns out to be the slow/flaky part, switching staging to `get` from `tools/fileserver.py` is ALLOWED as a runner detail — record the choice, keep determinism.
- [ ] **Step 3:** full `--pc` again (3 SKIP) + `make check` rc 0. Commit: `kiln: bigfile parity case - 300 KB open-edit-save byte-equal on hardware` (body: both-leg sizes + fetched equality proof point).

### Task 5: bare string literal at a builtin `i` position = check error

**Files:**
- Modify: `src/kiln/check.c` (the contract judging in `check_call`, ~`:253-330`), new cases under the `tests/kiln` convention

**Interfaces:**
- Produces: check-time rejection of a bare string literal argument at any `i` contract character of a builtin; message style: `putchar: expected an int, got a string` (name the builtin from `nd->s`; exact wording is yours once both cases pin it).

- [ ] **Step 1 (RED):** cases `putchar("x")` and `exit("x")` (second proves it's the CONTRACT, not putchar): expected compile-error messages as goldens. RED: both silently compile today.
- [ ] **Step 2:** implement at the shared judging point (not a putchar special case); GREEN. Also survey (do NOT fix) whether other contract characters leak literals similarly — one line in the commit message either way.
- [ ] **Step 3:** `check_kiln --pc` green (existing .s goldens UNCHANGED — this is check-only, zero codegen); `make check` 0. Commit: `kiln: a bare string literal at a builtin's i position is a check error`.

### Task 6: nits recon (re-ground the four 4a carry nits)

**Files:**
- Modify: `docs/NOTES-kiln.md` (`## 4c nits` section)

**Interfaces:**
- Produces: per nit — file:line, one-line defect statement, a repro or proof-of-death, and (for live ones) the proposed minimal fix + which gate pins it. Nits: dead `NAssign` routing (hint: `check.c:870`, `emit.c:583/887/1272`); fit-message pin timing (`fitlab`/`get_fit`, `emit.c:988-1000`); `append_int`-at-milestone; static-after-fn clash. No code changes.

- [ ] **Step 1:** re-find each against HEAD (grep, read the site, reproduce with a throwaway case where live). Commit NOTES only: `kiln: 4c nit recon - all four grounded against current code`.

### Task 7: fix the live nits

**Files:**
- Modify: per Task 6's record (expect `src/kiln/*.c`, maybe one `edit.kiln` comment)
- Create: `tests/kiln` pins per live nit (compile-error messages or `.s` goldens as each nit needs)

**Interfaces:**
- Consumes: Task 6's record.

- [ ] **Step 1 (RED per nit):** a pin per live nit; all RED first.
- [ ] **Step 2:** minimal fixes, one commit-hunk per nit.
- [ ] **Step 3:** `check_kiln --pc` (only pins move), `check_edit --pc` 13 unchanged, `check_ref.py` different: 0 (cc untouched — sanity), `make check` 0. Commit: `kiln: the four 4a carry nits - fixed or retired with evidence`.

### Task 8: tools papercuts (one commit)

**Files:**
- Modify: `tools/board.py` (no-CMD `run --raw` → argparse-level error), `tools/san_kiln.sh` + `tools/soup_kiln.py` (`mkdir -p` for the asan build dir), `tools/check_edit.py` (`kiln-pending` + `board-only` together = loud config error at parse)

- [ ] **Step 1:** pins: `board.py run --raw` with no CMD exits nonzero WITHOUT opening the port (a /tmp throwaway asserting exit code + no serial write — mock by unsetting the port env); a fresh temp clone lacking `build/` runs the sanitizer script's build step (or the script proves it creates `build/` — lightest honest check); a crafted case file with both headers makes the runner fail with a named error (`--pc` and `--board` both refuse it).
- [ ] **Step 2:** implement all three; pins GREEN; `check_edit --pc` 13 + skips; `make check` 0. Commit: `tools: papercuts - raw needs a command, rigs build from bare checkouts, vacuous case configs refuse`.

### Task 9: phase gates + docs

- [ ] **Step 1 (full gate list at the head):** `make` → `check_edit.py --board` FULL twice (now 15 PC-visible... 16 cases: 13+3 SKIP on PC; board runs all non-skipped incl. bigfile) green both sweeps; `--pc`; `check_kiln --pc`; `check_make --pc` and `--board` (fixtures follow any surface change — they shouldn't, kiln SOURCES grew but the tool build lists didn't); `make check`; `check_ref` different: 0; `--selfhost` SEVEN IDENTICAL (must RE-RUN this phase — kiln sources changed!); `tools/soup_kiln.py --cases 300 --seed <fresh>` 0 hits; `tools/san_kiln.sh` full 0 hits; goldens: `git diff <base>..HEAD -- tests/edit/golden` EMPTY, `tests/kiln/golden` diff only the allowed moves.
- [ ] **Step 2 (docs):** NOTES `## Current state (Phase 4c complete)` (what landed, real numbers: ceilings, pool/reserve, bigfile both-leg proof, literal error, nits fixed/retired, papercuts; gates); HANDOVER entry `0o` newest-first, 0m/0n-dense; AGENTS triage row: append `bigfile` mention to the board leg if the row text implies a case list (else leave). Commit: `kiln: phase 4c gates - C-parity at 300 KB on hardware, hygiene backlog closed, docs`.
- [ ] **Step 3:** show the owner the evidence table; nothing pushed or merged without their word.

## Self-review notes (controller)

Coverage: goal 1 → Tasks 1-4; goal 2 → Task 3 (comment in-situ); goal 3 → Task 5; goal 4 → Tasks 6-7; goal 5 → Task 8; gates → Task 9. Interfaces consistent (`pool:202:i`, `reserve:203:Mi`, `RUNTIME_ROOM 65536`, `## gen: lines <count> <width>`, `## 4c nits`, `## 4c heap`). Board contention: Tasks 1, 4, 9 use the bench — sequential dispatch, as always.
