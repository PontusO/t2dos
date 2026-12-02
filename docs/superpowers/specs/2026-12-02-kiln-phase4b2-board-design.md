# Kiln phase 4b2 design - the board proving ground

Date: 2026-12-02. Status: draft for owner review.
Branch `kiln-4b2`, cut from `main` at `f686668` (all of 4b1 merged).

## Why

4b1 proved the Kiln editor port (`src/kiln/apps/edit.kiln` -> `editk.bin`)
reproduces the C `edit` byte stream exactly - under qemu only. Spec section 8
phase 4 names two milestones that live only on hardware: key-for-key parity
with `edit` **on the board**, and `--selfhost` with **`kiln` in the toolchain
set** (the board's own `kiln` rebuilds itself byte-identically). This phase
turns the HANDOVER `0m` "deliberately later" list into repeatable checker legs
and passes them on the bench.

## Goals

0. Bench preflight (first task): flash the kernel at HEAD to the Challenger
   2350 WiFi board (AGENTS recipe: `challenger_2350_wifi6_ble5`,
   `espwifitype=esp_hosted`, `--library third_party/ESPHost`), confirm the
   flash filesystem survived, join WiFi, `telnetd on 2323`. The board kernel
   is assumed STALE by owner ruling: 4b1 merged the kernel-side argc/argv
   push that `argc()`/`arg()` need, and 4b1 never touched the board.
1. `tools/board.py --raw`: raw capture mode for `run`.
2. `tools/check_edit.py --board`: telnet-based parity runner. Every corpus
   script replays against BOTH `edit.bin` (C) and `editk.bin` (Kiln) on the
   board; the two streams must be byte-identical to each other, and each must
   match the existing PC C golden after the documented CRLF-cook inverse. No
   golden moves; no golden is blessed from the board.
3. Board-only legs the PC physically cannot run:
   - a real resize: send raw `IAC SB 31 ...` NAWS at a live editor, both
     binaries must redraw identically (precedent: `check_telnetd.py:202-211`);
   - a scripted real idle (~2 s of poll-loop silence, then quit);
   - `^R` into `basic` **on the board** (board basic takes line-numberless
     programs; the PC `runbasic` leg pinned only the qemu shape), including
     the `(exit N)` leg via a BASIC program that exits nonzero;
   - the `262144` grow-ceiling measurement: edit a file larger than the
     ceiling and record what each side does (C `malloc(size + 262144)` vs
     Kiln doubling capped at 262144). Documented divergence, not fixed.
4. Self-host fixed point: add `kiln` to `check_toolchain.py`'s `SELFHOST`
   (sources `src/kiln/*.c` staged at `/src/kiln`, `kiln.h` added to the `/lib`
   header set). This run re-ties the board's stale 4a-era `/src/kiln` by
   construction. `Makefile.board`'s `tools:` target and the `check_make`
   plan-board fixture gain the `kiln` line (the debt booked in
   `NOTES-kiln.md`).
5. Commit the sanitizer/soup runners to `tools/` (promote the still-live
   `/tmp/opencode/kiln_san_suite.sh` and `soup4b.py`, rebuilt only if they
   fail; leaks-off WHY comment lands with them).
6. Evidence: `NOTES-kiln.md` 4b2 section with real numbers/hashes, HANDOVER
   entry `0n`.

## Non-goals

- **No compiler or language changes.** `src/kiln/*.c` (the compiler proper) is
  frozen. If a board leg fails on a compiler bug, it is evidence plus a 4c
  booking, not an in-phase fix. Carried to 4c: bare string literal at a
  builtin `i` position, the four 4a ledger nits, and anything new the board
  surfaces on the compiler side.
- **No kernel changes.** If the spike finds a kernel-side blocker (e.g. a hung
  foreground program not reclaimable on socket close), stop and escalate.

## Fix authority (board-revealed divergences)

Owner-assented defaults, 2026-12-02:

- `src/kiln/apps/edit.kiln` (the port) is **fixable in-phase** - it is this
  phase's deliverable, not frozen code. Every port fix re-runs the FULL PC
  parity suite and the goldens must stay byte-identical: a port fix that
  changes PC-observable bytes is by definition the wrong fix.
- `src/userland/edit.c` (the C reference) is **never touched** - it defines
  the goldens. A genuine C-side board misbehavior is evidence plus an owner
  call.
- The compiler (`src/kiln/*.c`) **stays frozen** - `## skip-4b2:` on the
  affected case with a reason, booked to 4c.
- Not replacing the board's `/bin/edit` with `editk` (an owner product call).
- No golden edits (`## skip-4b2:` marks are allowed where a leg is PC-only by
  nature, with a reason comment).

## Constraints

- Board safety per AGENTS.md: one serial port; hub power cycle only the
  documented `uhubctl` command; board-cc flakiness (`NOTES-board-cc-flaky.md`)
  is a known class - bounded retries allowed, each recorded.
- Byte-exactness: the board console cooks `0a` into `0d 0a`. Comparison folds
  `0d 0a` -> `0a` on the captured stream only. The fold inverts the cook
  exactly: a program's own `\r\n` survives cook+fold intact.
- The harness sends no NAWS except during the resize leg, so the kernel
  fallback `80x24` holds everywhere else - what the PC scripts assume.
- Session plumbing is reused, not reinvented: `check_telnetd.py`'s
  `Client`/`Reader`/login (password `sesame`, `telnetd on 2323`).
- Goldens and the PC legs must stay green: `check_edit.py --pc` and
  `check_kiln.py --pc` run unchanged after the refactor.
- No pushes or merges without owner OK.

## Approaches (decided 2026-12-02)

**A. Telnet-based `check_edit.py --board` - chosen.** One socket-based runner
serves the whole corpus plus resize/idle/`^R`. Resize forces telnet anyway
(serial has no size path: the kernel learns the window only from NAWS).
Trades: needs WiFi joined + `telnetd on 2323` on the bench.

B. Serial harness (copy `check_basic.py`'s `Remote` stdin pattern), telnet
only for resize. Rejected: two session mechanisms, prompt/`[exit N]` soup
inside the compared stream, strictly more work for less coverage.

C. Scripted manual session like 4a's termprog run. Rejected: unrepeatable;
the phase exists to make board parity provable.

## The parts

### 1. `board.py --raw` (independent)

`run --raw CMD [WAIT]`: write `CMD\r`, read raw bytes with the existing
quiet/prompt logic, strip only the echoed command prefix and the trailing
prompt/`[exit N, T ms]` line, return the rest untouched (CRLFs intact).
Docstring states the no-newline prompt-glue case as expected prompt-adjacent
content, per `0m`.

### 2. Shared session module: `tools/tdsession.py`

Extract `Client` + `Reader` + login + a `send_naws(w, h)` helper from
`check_telnetd.py`; that checker imports it and its behavior (and the
documented board/pc flows) must not change. The module is the only telnet
dialect the new legs speak.

### 3. `check_edit.py --board`

Per case: stage `edit.bin`+`editk.bin` to `/bin` once per session; per case
build `/tmp/edittest/NAME` (ramfs) with the sibling data files; in a telnet
session `cd /tmp/edittest/NAME`, run the binary with the case args; feed
`## keys:` raw (the sacrificial probe byte applies unchanged); capture the
stream from the command echo end to the shell prompt; fold CRLF; compare vs
golden; fetch post-run siblings and compare vs `post<i>` goldens; rc from the
`[exit N, T ms]` line.
Timeout legs: on `case.timeout` the runner closes the socket and reclaims the
session (send `^X` if the shell prompt does not return; if it still does not,
that is the spike's kernel-blocker escalation). The board rc mapping is
pinned in the runner: `TIMEOUT` golden means "stream equal through the kill
point"; exit-code goldens must equal `[exit N]`.
`stdin exhausted`-style EOF legs are PC-only by nature (a socket never EOFs):
`eofkeys` keeps its hang-and-reclaim shape on the board, still dual-leg equal.

### 4. Integration spike (first task, throwaway-by-design)

One scripted session answering with captured evidence, written into
`NOTES-kiln.md`: does the console echo typed bytes into the telnet stream
(edit is full-screen; `td` says WILL ECHO); exact command-echo/prompt bytes;
`^X` reclaim after a hung editor; board `basic` on a line-numberless file
from `^R`; resize redraw byte shape. The harness task builds on these answers,
not on guesses.

### 5. Board legs

- `resize` (new `tests/edit` case, `## naws:` header): open, quiet, NAWS to
  100x30, settle, quit. Dual-leg byte-identical; no PC golden applies (PC
  stays as-is).
- `idle`: exists; on the board the poll body actually runs - that is the
  point; streams stay equal.
- `rmbasexit` (new): a line-numberless `.bas` sibling exiting nonzero, `^R`,
  expect `(exit N)` in both streams, any-key return, `^X` quit.
- `bigfile`: file > 262144 built on the board (no giant serial `put`); open,
  one edit, save, verify by `fetch` + byte compare where time allows (the
  hexdump fetch is slow: one leg, documented), plus a NOTES paragraph
  recording where C and Kiln diverge past the ceiling.

### 6. Self-host with kiln

`SELFHOST += ('kiln', sorted(glob('src/kiln/*.c')))` - `sorted` yields the
load-bearing order (`prelude_img.c` before `state.c`; a hand-written wrong
order links but does not byte-match, per `0m`). Add `kiln.h` to the `/lib`
staging. Board compile timeout: measure first pass (cc takes ~38 s; kiln is
the biggest source set), set generously. Expect `kiln2.bin` == 
`root/bin/kiln.bin` byte-identical; flake-class retries recorded.

### 7. Close-out

Sanitizer + soup runners into `tools/` with usage docstrings; `NOTES-kiln.md`
4b2 state; HANDOVER `0n` entry (dense, `0m`-style); triage-table row in
AGENTS.md flips from "4b2 owns the board" to the real commands.

## Definition of done

- `check_edit.py --board` fully green: every non-skipped case, both binaries,
  streams equal to each other and to the folded goldens; rc pins hold;
  resize/idle/`^R`-exit legs green.
- `check_toolchain.py --selfhost` green with SEVEN tools IDENTICAL, kiln
  first-attempt or with recorded flake retries.
- `check_edit.py --pc`, `check_kiln.py --pc`, `make check`, `check_make
  --pc`, `check_ref` different: 0 - all unchanged-green after the refactor.
- `make check` stays clean; bigfile measurement documented.
- Evidence + `0n` committed; branch pushed; merge at owner instruction only.

## Left to the builder

Host/port discovery for the telnet leg (env `T2DOS_TELNET_HOST` or read the
board IP over serial at setup - builder's call, documented in the docstring);
`## naws:` header exact syntax; session teardown and retry policy; bigfile
verification depth; case-name choices; timing constants.
