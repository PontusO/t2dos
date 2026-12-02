# Kiln Phase 4b2 (Board Proving Ground) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Board gates that prove the Kiln editor port is byte-for-byte parity with C `edit` on hardware, and add `kiln` to the on-board self-host fixed point.

**Architecture:** A telnet-based runner in `tools/check_edit.py --board` replays every `tests/edit` keystroke script against both `edit.bin` (C) and `editk.bin` (Kiln) on the board, comparing both streams to each other and to the existing PC goldens after a CRLF-cook fold. Session plumbing is extracted from `check_telnetd.py` into `tools/tdsession.py`. Self-host reuses `check_toolchain.py`'s `SELFHOST` loop with a seventh tool.

**Tech Stack:** Python 3 (stdlib), the board's serial console (`tools/board.py`), telnet to `telnetd` on 2323, `arduino-cli` for the kernel flash.

**Spec:** `docs/superpowers/specs/2026-12-02-kiln-phase4b2-board-design.md` (read it with this plan).

## Global Constraints

- Compiler `src/kiln/*.c` and the kernel (`src/kernel/*`) are FROZEN. The port `src/kiln/apps/edit.kiln` is fixable in-phase; every port fix re-runs the full PC parity suite (`check_edit.py --pc`, `check_kiln.py --pc`) and the goldens must stay byte-identical. `src/userland/edit.c` is never touched.
- No golden moves. Goldens are never blessed from the board.
- Byte-parity contract: board streams fold `0d 0a` -> `0a` at compare time (exact inverse of the console's LF cooking; the program's own `\r\n` survives cook+fold intact), then must equal the C golden; the two binaries' folded streams must also equal each other.
- The harness sends no NAWS except in a `## naws:` case; everywhere else the kernel's 80x24 fallback holds.
- Board safety (AGENTS.md): one serial port; the only hub command is `uhubctl -l 3-1.4 -p 4 -a cycle -d 3`; board-cc flakiness (`docs/NOTES-board-cc-flaky.md`) allows bounded retries, each recorded in the run notes.
- PC legs stay green after every task: `check_edit.py --pc`, `check_kiln.py --pc`, `make check`.
- Kernel flash: FQBN `rp2040:rp2040:challenger_2350_wifi6_ble5:flash=8388608_7340032,espwifitype=esp_hosted`, `--library third_party/ESPHost`, per AGENTS.md. Reflashing keeps the flash filesystem (verified, not assumed).
- Commits: prefix `kiln:`. No push or merge without owner OK.

## Review Focus

- **Fold is the exact inverse of the cook:** a byte stream containing program-written `\r\n` and bare `\n` must survive put->console->capture->fold unchanged; a fold that is a plain `rstrip` of CRs corrupts silently. Pinned in Task 5 with a crafted-stream unit test.
- **No-newline tail glued to the prompt:** a program ending without `\n` glues its last bytes to the prompt; `--raw` must keep them. Pinned in Task 2 using `termprog` (golden tail `... 34`, no `0a`).
- **Key echo:** typed bytes must not leak into the compared stream; if the console echoes them, the folded stream can never equal the golden - which itself fails loudly, and Task 4's spike documents the mechanism. Pinned in Task 5 (corpus equality).
- **Reclaim and isolation:** after a TIMEOUT leg the session must be reclaimable (prompt back) and the next case must run on fresh state (new run dir under `/tmp/edittest`). Pinned in Task 5 (eofkeys + following-case prompt).
- **Link-order byte-match, not link-only:** a wrong source order for the kiln self-host links but does not byte-match; the gate is the sha compare, never exit 0 alone. Pinned in Task 8.

---

### Task 1: Bench preflight - flash HEAD kernel, WiFi, staged binaries

**Files:**
- Modify: `docs/NOTES-kiln.md` (append "4b2 bench" lines: kernel size, ip, what was staged)

**Interfaces:**
- Produces: a board at the bench, kernel at HEAD, on WiFi (ip recorded in NOTES), `telnetd` startable on 2323, `/bin` holding `edit.bin`, `editk.bin`, `basic.bin` from THIS tree's `make`.

- [ ] Confirm with the user the port is free (`ls /dev/serial/by-id/`, one iLabs device, nothing holding it - never kill the user's screen).
- [ ] `make` (host builds + root/bin), record `sha256sum root/bin/editk.bin root/bin/kiln.bin` into NOTES.
- [ ] Flash: `FQBN=rp2040:rp2040:challenger_2350_wifi6_ble5:flash=8388608_7340032,espwifitype=esp_hosted`; `arduino-cli compile --fqbn $FQBN --build-property "compiler.cpp.extra_flags=-I$PWD" --library third_party/ESPHost --output-dir build/kernel src/kernel` then `arduino-cli upload --fqbn $FQBN -p <port> --input-dir build/kernel`.
- [ ] Serial comes back at the shell prompt; `ls /bin` proves the flash fs survived. Board join is automatic from `/etc/wifi`; `python3 tools/board.py run 'wifi'` must show `connected, ip <IP>` (give it up to ~60 s per backlog item "slow start"; if it never joins, stop and ask the user).
- [ ] `put` `root/bin/{edit.bin,editk.bin,basic.bin}` to `/bin/<name>.bin` (board.py put handles the handshake).
- [ ] Record kernel byte size, board ip, shas in NOTES; commit `kiln: 4b2 bench preflight - HEAD kernel, WiFi joined, binaries staged`.

### Task 2: `board.py --raw` raw capture

**Files:**
- Modify: `tools/board.py`
- Test: scripted pins via `python3 -c` runs on the board (no permanent test file; evidence goes into the commit message).

**Interfaces:**
- Produces: `Board.run_raw(cmd: str, wait: float = 15.0, quiet: float = 0.5) -> bytes` - writes `cmd\r`, reads with the existing quiet/prompt logic, strips ONLY the echoed command prefix and the trailing prompt/`[exit N, T ms]` line, returns interior bytes untouched (CRLFs intact). CLI: `board.py run --raw 'CMD' [WAIT]`. Docstring states the no-newline prompt-glue case as expected prompt-adjacent content.

- [ ] Implement `run_raw` + CLI flag. Do not touch `run()` (callers rely on the filtering).
- [ ] Pin 1 (glue): build termprog with the host kiln to `root/tmp/termprog.bin`, `put` it to `/tmp/tp.bin`, `board.py run --raw '/tmp/tp.bin'` and assert the captured bytes END with `34` (no `0a`) before the prompt - the exact 4a evidence tail `1b 5b 48 41 42 43 5a 0a 34`.
- [ ] Pin 2 (CRLF): `board.py run --raw 'echo crlf'` - every `0a` in the returned stream is preceded by `0d` (console cook visible in the raw capture; `run()`'s fold would have hidden it).
- [ ] Commit `kiln: board.py run_raw - raw capture, prompt glue documented`.

### Task 3: Extract `tools/tdsession.py` from `check_telnetd.py`

**Files:**
- Create: `tools/tdsession.py`
- Modify: `tools/check_telnetd.py` (imports, same behavior)

**Interfaces:**
- Produces (move verbatim, no behavior change): constants `IAC DONT DO WONT WILL SB SE IP`, `HELLO`, `PW = 'sesame'`; `class Reader(read, fail)` with `wait(what, timeout=10.0, name='') -> bool`, `closed(timeout=5.0, name='') -> bool`, attributes `buf seen eof`; `class Client(host, port, fail)` with attributes `s r` and methods `send(b)` (str or bytes), `login(name) -> bool`, `close()`; new `def send_naws(w: int, h: int) -> bytes` returning `IAC SB 31 w>>8 w&255 h>>8 h&255 IAC SE`.
- `fail` is an explicit callable now (check_telnetd passes its own `fail`; callers that want hard stops pass a raising recorder). check_telnetd's module-level `IAC`/`SB`/`SE` references now come from the import.

- [ ] Extract, import, delete the moved code from check_telnetd.py.
- [ ] `python3 tools/check_telnetd.py --pc` fully green (its board leg needs the bench session; skip with reason, Task 5 exercises the module there).
- [ ] Commit `kiln: tdsession - shared telnet client, login and NAWS sender`.

### Task 4: Integration spike (throwaway-by-design)

**Files:**
- Modify: `docs/NOTES-kiln.md` (a "4b2 spike" section with the captured answers)

**Interfaces:**
- Produces, as recorded answers that Task 5 builds on: (1) do typed key bytes echo into the telnet stream (send `abc^X` into `/bin/editk.bin <file>` and hexdump the capture)? (2) the exact command-echo and prompt byte shapes around a program run; (3) after `Client.close()` on a HUNG editor (no `^X` in keys), does the shell prompt return within 5 s, and does a follow-up `echo back` succeed? if not, does sending `^X` blind first fix it? (4) `^R` into `/bin/basic.bin` on the board with the `runbasic` shape actually runs BASIC and returns to the editor; (5) does `basic` exit nonzero on a syntax-error program (probe under qemu first: `printf '@\n' | qemu-arm ./host_linux -r root /bin/basic.bin; echo $?`)?

- [ ] Run the probes with ad-hoc python importing `tdsession` + `board` (scripts live in /tmp/opencode, NOT committed).
- [ ] Record the five answers in NOTES verbatim with byte excerpts; if (3) shows an unreclaimable session, STOP and escalate to the owner (kernel blocker per spec).
- [ ] Commit `kiln: 4b2 spike - echo, prompt glue, reclaim, board basic - answers` (NOTES only).

### Task 5: `check_edit.py --board` parity runner

**Files:**
- Modify: `tools/check_edit.py` (headers, board runner, `--board` in main)
- Create: `tests/edit/nawsresize.txt`, `tests/edit/rmbasexit.txt`, `tests/edit/rmbasexit.bas`

**Interfaces:**
- Consumes: `tdsession.Client/Reader/send_naws`, `Board.run_raw`.
- Produces in `check_edit.py`: `FOLD = lambda b: b.replace(b'\r\n', b'\n')`; HDR extended with `board-only` and `naws`; `Case.board_only: bool`, `Case.naws: tuple | None` (parse `## naws: <w> <h>`); `def run_board(binary: str, case) -> tuple` mirroring `run_case`'s contract (returns folded `out`, `rc` as `str(N)` from the `[exit N, T ms]` line or `'TIMEOUT'`, `posts` dict via `board.fetch`); `def board_main()`.
- Case-run flow: serial `Board` for staging (`put` binaries to `/bin` once, run dirs `/tmp/edittest/NAME` with siblings via `put`, `mkdir` legs); start `telnetd on 2323` once via serial with a Reader on `b.s` (the `check_telnetd.board_main` pattern); per run a fresh `Client`, `login`, then over the socket: `cd /tmp/edittest/NAME` + run `<binary> <args>`, feed `case.keys` raw after the run-line settles (sacrificial probe byte unchanged), if `case.naws` send `send_naws(w, h)` once the stream goes quiet, capture until the prompt line returns after exit.
- Timeout legs: at `case.timeout` close the Client; per the spike's reclaim answer get the prompt back (blind `^X` first if needed); rc stays `'TIMEOUT'`.
- Comparison in board_main: for each case the PC also runs (not `skip`, not `board_only`, and the Kiln leg like `--kiln`): folded out == golden `.out`, rc == golden `.rc`, posts == golden `.post<i>`. `board_only` cases have no golden: their gate is dual-leg equality only. Both binaries run for every case; their folded streams must always equal each other. Goldens are read, never written: `--board` has no bless path.

- [ ] Add the fold unit pin first (plain python asserts, run once): fold of `b'a\r\nb\nc'` after a simulated cook (`b.replace(b'\n', b'\r\n')`) equals the original; fold of a program-written `\r\n` stream stays intact. Then implement headers + fields; `check_edit.py --pc` still green (unknown-header error text lists the two new names).
- [ ] Add `nawsresize.txt` (`## board-only: resize needs telnet`, `## naws: 100 30`, keys: probe byte + a few types + `^X`) and `rmbasexit.txt`/`.bas` (`## board-only: board basic`, keys: probe + `^R` + any-key + `^X`; `.bas` = one invalid statement so board basic exits nonzero per the spike's answer).
- [ ] Board smoke: `--board usage` then `--board type` (both legs) green.
- [ ] Full `--board`: every case green both legs (or a failure investigated per the spec's fix-authority ladder, then green).
- [ ] Reclaim pin: eofkeys leg completes and the immediately following case runs (prompt proven).
- [ ] `--pc` and `check_kiln.py --pc` still green; commit `kiln: check_edit --board - telnet parity, both binaries, folded goldens`.

### Task 6: Board-leg extras land in the corpus

(Already created in Task 5; this task makes them first-class.)

- [ ] `nawsresize`: both binaries' folded streams equal (resize redraw parity). If the golden compare cannot apply (PC has no `.out` golden for board-only cases), the dual-leg equality IS the gate - implement board-only cases that way from the start in Task 5.
- [ ] `rmbasexit`: both legs show ` (exit N)` for the same N.
- [ ] `idle` on the board: streams equal with the poll body actually running.
- [ ] Commit `kiln: 4b2 board legs - resize redraw, board basic exit, live idle`.

### Task 7: The 262144 grow-ceiling measurement

**Files:**
- Modify: `docs/NOTES-kiln.md` (a "4b2 bigfile" section)

- [ ] Generate a ~300 KB text file on the PC, serve via `python3 tools/fileserver.py <dir> 7777` (background), pull it onto the board: `board.py run 'get <PC-IP>:7777 big.txt /tmp/big.txt' 120` (usage per `src/userland/get.c`).
- [ ] Open it in BOTH editors (telnet legs like Task 5), insert one char, save, exit; `board.py fetch` each saved file and byte-compare against the expected result (original + the one byte). If ramfs `/tmp` cannot hold 300 KB x 2, run in a flash-fs dir and record that choice.
- [ ] Record in NOTES what each side does past the ceiling (C's `malloc(size + 262144)` vs Kiln's doubling capped at 262144) - a round trip that fails on one side is DIVERGENCE EVIDENCE for the owner, not an in-phase fix.
- [ ] Commit `kiln: 4b2 bigfile - grow-ceiling measured on board, C/Kiln divergence documented`.

### Task 8: `kiln` in the self-host fixed point

**Files:**
- Modify: `tools/check_toolchain.py` (SELFHOST entry, `/lib` staging, per-tool timeout)
- Modify: `Makefile.board` (`KILN_SRC` list, `/src/kiln.bin` target, `tools:` gains it)
- Modify: `tools/check_make.py` (fixture drift, if it embeds the tools list)

**Interfaces:**
- Produces: `SELFHOST` includes a `('kiln', <sorted src/kiln/*.c>)` entry using the same ROOT-relative path-string shape as the existing entries (e.g. `sorted(os.path.relpath(p, ROOT) for p in glob.glob('src/kiln/*.c'))`) - `sorted` yields the load-bearing order (`prelude_img.c` before `state.c`); `kiln.h` added to the `/lib` put loop alongside `cc.h`. Per-tool timeout: default 300.0 s, `kiln` 900.0 s until measured otherwise.

- [ ] Implement; `python3 -c` import check that the sorted order matches `check.c emit.c lex.c main.c parse.c prelude_img.c state.c`.
- [ ] `make check` green; `python3 tools/check_make.py --pc` green (fixture updated where Makefile.board is embedded).
- [ ] Board: `python3 tools/check_toolchain.py --selfhost` - SEVEN tools IDENTICAL; kiln's board build also re-ties `/src/kiln` by construction. Record `kiln2.bin` sha == `root/bin/kiln.bin` sha in the commit message; flake-class retry recorded per AGENTS, do not mask a real diff.
- [ ] Commit `kiln: kiln joins the self-host - seven tools byte-identical`.

### Task 9: Promote the sanitizer + soup runners

**Files:**
- Create: `tools/san_kiln.sh`, `tools/soup_kiln.py` (from `/tmp/opencode/kiln_san_suite.sh` + `soup4b.py`, rebuilt only if they fail)

- [ ] Move into `tools/`, add usage docstrings, and the leaks-off WHY comment (kiln deliberately leaks its arena at exit; LSAN must stay off) inline at the `detect_leaks=0` line.
- [ ] `bash tools/san_kiln.sh` over the suite green (leaks off); `python3 tools/soup_kiln.py` one bounded run (e.g. `--cases 300` plus its seed flag) green.
- [ ] Commit `kiln: sanitizer and soup rigs promoted to tools/`.

### Task 10: Phase gates + docs

- [ ] Full gate list at the head: `check_edit.py --pc` AND `--board` green twice (stability); `check_kiln.py --pc` green; `make check` rc 0; `check_ref.py` different: 0; `check_toolchain --selfhost` seven IDENTICAL; bigfile recorded; goldens untouched since the phase start (`git diff` on `tests/edit/golden` empty).
- [ ] `docs/NOTES-kiln.md`: "Current state (Phase 4b2 complete)" with the real hashes/numbers; HANDOVER entry `0n` (0m-dense, newest-first); AGENTS.md triage row flips from "4b2 owns the board" to the real commands (`check_edit.py --board`, `--selfhost` seven tools).
- [ ] Commit `kiln: phase 4b2 gates - parity on hardware, seven-tool fixed point, docs`.
- [ ] Show the owner the evidence table; push and merge only on their word.
