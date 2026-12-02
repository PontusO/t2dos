# Kiln phase 4b1 design — the editor's syscall surface, the port, and differential parity

Date: 2026-12-02. Owner-approved approach: contract-reuse surface (option 1) + differential
harness, phase split 4b1/4b2 approved same day.
Parent spec: `2026-11-30-kiln-language-design.md` (goal 4, roadmap phase 4, §9: "anything the
language cannot express is a language bug, fixed in the language").
Predecessor: `2026-12-02-kiln-phase4a-prelude-design.md` (complete at `2021f8a`: const, struct
statics, literal bind/lend, embedded prelude with `print`/`append_int`/`put_int` frozen, far
statics). Phase-4a ledger: `.superpowers/sdd/2026-12-02-kiln-phase4a-prelude/progress.md`.

## 1. Intent and why

The language's acceptance test is a Kiln rewrite of `src/userland/edit.c` (415 lines) with the
same keys, screen layout, status line and behavior. Phase 4b splits:

- **4b1 (this design):** the syscall-surface extensions `edit` needs (`argc`/`arg`, `exec`,
  `sysinfo`, `stat`), the complete port, and an automated key-for-key parity harness that runs BOTH
  editors under `host_linux` and diffs their full byte streams. PC-only.
- **4b2 (separate design later):** board behavior, the manual session on the Challenger, and
  adding `kiln` to the `--selfhost` toolchain set. Explicitly NOT here.

## 2. Goals

1. Four extensions land inside the EXISTING builtin-table + contract-character grammar:
   - `argc()` — int builtin, argument count.
   - `arg(i, b)` — copies argument `i`'s bytes into a `Buf`-shaped M-contract target and returns
     the byte count; exactly today's `read: iMi` discipline (live `cap` bound, M-family fit
     trap). The copy target family is widened to any live Buf name (borrow param, let-bound,
     static), same acceptance Task 4 built for `B`.
   - `sysinfo(k)` — plain `ii` builtin (editor uses `INFO_CONSOLE` = 5, width | height<<16).
   - `exec(path, a0, ..., a3)` — path plus up to 4 string-ish args; the compiler bakes the
     kernel's argv POINTER TABLE per call-site in `.Ldata` and fixes it up at the call, reusing
     the Task-3 literal-header-slot mechanism (values that depend on r9 are the only ones
     written at runtime). Returns the child's exit code (the kernel's `run_bin` is synchronous).
   - `stat(path, &a)` — added per builder-check ruling (controller): `edit.c`'s startup rides
     `stat` for file size, `edit: X is a directory` + exit 1, and `edit: cannot read` shapes.
     The kernel/host write `stat_t { size, isdir, mtime }` (3 ints) into the target pointer
     (`sys.h:102`, both drivers) — the target is a borrow of an `[int; 3]` (or larger) region
     array, which is EXACTLY the existing `M` contract shape (a syscall writing into a borrow,
     like `read: iMi`), so this is a builtin-table entry + an M-acceptance fit rule (lend size
     >= 12 bytes at compile time, the `does not fit` family), not new machinery. (File size
     alone WOULD be expressible as `open` + `seek(fd, 0, END)` — verified on both drivers —
     but directory detection is not, and §9 says gaps get fixed in the language.)
2. `edit.kiln` — a complete port: keys `^O`/`^S` save, `^X`/`^Q` quit (quit-arm on dirty), `^F`
   find + next-match, `^R` save-and-run `basic` on the file, `^B` mark, `^K` cut, `^C` copy
   (block + line-collect modes), `^U` paste, arrows/Home/End/PgUp/PgDn/Backspace/Del/Enter/Tab,
   Enter's indentation-copy, usage line, status line, resize handling, ANSI output buffering
   (one `write` per screen update). Gap buffer = startup-sized region byte-array + integer
   offsets (the parent spec predicted "single byte gap buffer plus integer offsets").
3. Differential parity harness (`tools/check_edit.py`): named keystroke scripts + file arguments
   run through `edit.bin` (the C editor, cc-built — already runnable under `host_linux`) and
   `editk.bin` (the Kiln port); their complete stdout byte streams must be EQUAL, exit codes
   equal. Scripts cover the parity list §7. `make check` gains the leg.
4. Standard gates; existing goldens byte-identical (rule R1 below).

## 3. Non-goals

- Board runs, manual session, `--selfhost` toolchain-set entry (all 4b2).
- Replacing `root/bin/edit.bin` with the Kiln build (the owner decides after 4b2 parity).
  During 4b1 the port ships alongside as `root/bin/editk.bin`.
- `exec` generality beyond 4 args; `argv`-value lends (rejected approach 2); `spawn`/jobs.
- Editor UX improvements of any kind: the C behavior is the specification, quirks included.

## 4. Anti-goals

- "Close enough" parity: the definition of done is equal byte streams on the scripts, not a
  checklist. Unexplained diffs get fixed, not allow-listed. (A documented, reasoned
  nondeterminism carve-out is acceptable ONLY if proven identical-on-both-sides.)
- New value families or new check/emit machinery beyond: two pseudo-builtins, one new contract
  character (`E`, argv table), the M-family acceptance widening, and conditional preamble words.

## 5. Constraints

- **No kernel, loader or ABI changes** (parent goal 1). Facts already verified in-tree:
  `src/kernel/kernel.ino` `run()` pushes `argc`/`argv` before calling the program entry;
  `host_linux.c` mirrors it (`run(... argc, argv)`); `SYS_exec = 1` is
  `run_bin((char *)A(0), A(1), (char **)A(2))` on BOTH drivers; `SYS_sysinfo = 4`,
  `INFO_CONSOLE = 5`, host answers `80 | 24<<16` absent telnetd; `kbhit`/`getchar` read the
  console (host: stdin), so a scripted stdin drives both editors identically and EOF behaves
  the same on both sides of the diff.
- **Scripted-stdin quirks (builder-probed 2026-12-02, symmetric on both binaries):** the C
  editor's startup cursor-position probe (`ESC[6n` + a 500 ms wait) EATS THE FIRST PIPED BYTE
  when input is buffered at startup, and at EOF `getkey()` HANGS (POLLIN never fires on pipe
  EOF). Consequences are rulings, not findings: every script starts with a documented
  SACRIFICIAL first byte (builder picks the byte; convention in `check_edit.py`'s docstring);
  the harness enforces a per-run TIMEOUT and a timeout-kill on both sides is the defined EOF
  semantics (streams equal up to the kill, kills equal); scripts end with `^X` so EOF is only
  ever the guard. The Kiln port REPLICATES the probe bytes and the eaten-key quirk — byte
  equality forces it. Pacing stdin to dodge the probe is forbidden (500 ms x N breaks the
  seconds budget).
- **R1 — invisible unless used:** programs that never touch `argc`/`arg`/`exec` (every existing
  case) must emit EXACTLY today's preamble and image (argc/argv save words and the save
  instructions appear only when the program needs them, appended after the existing image).
  This keeps all 102 goldens and `check_ref` `different: 0` as pins.
- Bootstrap: `src/kiln/*.c` stay in the committed-`cc` subset; `make` is the proof; double build
  byte-identical; the phase's C changes rebuild through the board's cc too (4b2 re-verifies the
  board, but `make` already compiles all sources with committed cc every build).
- The port must be expressible in TODAY's Kiln (4a frozen surface) + this design's additions
  ONLY. If the port hits another gap, that is a finding: escalate, widen the design, don't
  hack the editor around the language.
- `pnum` stays reserved; batch-1 prelude surface stays frozen (the editor may use append_int/
  put_int/print freely — status line and `gotoxy`-style numerics are exactly `append_int`).

## 6. Approaches (owner picked 1)

1. **Contract-reuse surface (CHOSEN).** `argc: pseudo` + `arg: Mi-shape` + `sysinfo: ii` +
   `exec` with per-site baked argv tables. Zero new value kinds; every addition rides the
   existing table-string/contract grammar. Trade-off: `arg` copies instead of lends (the
   editor copies anyway), `exec` capped at 4 args (covers `basic <file>` and every current
   userland caller).
2. Literal-family `arg(i)` returning a runtime-length anonymous lend — more elegant at lend
   positions, but a new value family through check+emit for no editor gain. Rejected.
3. Edit-specific hardwiring — contradicts parent §9 and the deliberately-deferred `argc`/`arg`
   promise. Rejected.

## 7. The parity scripts (definition of done)

Each script = a file under `tests/edit/` (name, args, `.data` input files, `.keys` stdin) run
against BOTH binaries; every `.keys` starts with the sacrificial byte (§5 convention). Minimum
coverage, one or more scripts each: usage line (no args); usage for a DIRECTORY argument
(`edit: X is a directory` + exit 1 — in scope via `stat`);
open + type + `^O` + `^X`; `^S` save alias; dirty-`^X` quit-arm (first `^X` arms, second quits,
status line shows the arm); `^F` find + `^F` again + Enter next-match + no-match message; mark
/`^C` copy line-mode + repeated `^C` line collect/`^U` paste; `^B` block + `^K` cut block;
arrows/Home/End/PgUp/PgDn/Backspace/Del/Tab; Enter indentation-copy (incl. the not-while-pasting
rule); `^R` on a `.bas` — IF basic's output under the harness is byte-stable on the C side;
otherwise `^R` moves to 4b2's board session with an explicit note (builder decides by probing,
reports which). Status-line contents (name, dirty flag, row/col) must match because they ride
the same bytes. Window: scripts rely on `sysinfo(INFO_CONSOLE)` = 80x24 on both sides; no
cursor-position-report dependency (the C editor already falls back).

## 8. Decided how (controller calls, recorded so the builder doesn't re-decide)

- `argc`/`arg` are kiln-internal pseudo-builtins (no syscall number — the table string format
  has room; how to encode is the builder's pick). Preamble saves `argc` and the `argv` base to
  two appended `.Ldata` words when (only when) the program uses them (R1). `arg` emits a
  byte-copy loop from `argv[i]` into the target Buf's block, len-terminating at NUL, returning
  -1 for out-of-range `i` (no trap — the editor checks `argc()`; matches syscall-answer style),
  M-family fit trap on overflow.
- `exec`: contract char `E` for "baked argv-table slot" at emit; check-side accepts the same
  lend family literals satisfy (literal, static/let/borrow Buf names via their block pointers)
  at `E` positions, arity 2..5 args (path + 0..4), emits per-site slot fixups + `SYS_exec`.
  NULL termination of the table: match what `run_bin` actually dereferences (probe it; don't
  guess) — same answer on host_linux.
- The editor builds as `root/bin/editk.bin` via a Makefile rule (host `kiln` compiles it),
  `edit.bin` (C) untouched. Sources live at `src/kiln/apps/edit.kiln`.
- `stat` is a real-syscall builtin (`SYS_stat` numbering from `sys.h`), contracts `iM`: path at
  the `S`... exactly `open`'s string acceptance for arg 1, `M` acceptance for arg 2 extended to
  borrows of `[int; N]` region arrays with N >= 3 (compile-time fit, `does not fit` family). No
  new contract characters beyond the `E` for exec.
- **Golden-pin precedence (controller ruling, builder-check Q2):** the all-goldens-byte-identical
  gate is ABSOLUTE BY DEFAULT, but if a parity diff's root cause is a genuine defect in shared
  codegen, the FIX wins: existing goldens move with an honest re-bless, named in the commit
  message and loud in the task report, exactly as `litarg.s` moved for the 4a alignment fix under
  review. Never: silently bless a diff you don't understand (that's the §4 anti-goal).
- Harness: `tools/check_edit.py --pc` (flags documented in its docstring, like the other
  checkers); `make check` gains the leg; `docs/NOTES-kiln.md` + AGENTS triage table get the
  row (that file edit rides along at phase close like 4a's task 7 did).

## 9. Left to the builder

- Pseudo-builtin encoding in the table string; preamble save-shape details; the copy-loop and
  table-fixup emission shapes (follow the `emit_lit_hdr` / far-shape idioms already in emit.c).
- The port's internal structure (mirror `edit.c` function-for-function or reorganize — internal
  freedom, byte-stream equality is the contract). Gap-buffer capacity policy: size the region
  array from file size + slack; pick the slack and the too-big message so both sides print the
  SAME message on the oversized-file script (if they cannot match, that script is documented
  and dropped — a 1 MiB pool is the Kiln-side wall; the C editor's growth policy is the
  reference).
- EOF and the eaten startup-probe byte are RULED in §5 (sacrificial first byte per script,
  per-run timeout = EOF semantics, port replicates the quirk). The builder picks the byte, the
  timeout length, and the `check_edit.py` plumbing around them.
- Which scripts fold together for speed; total harness runtime should stay `make check`-friendly
  (seconds, not minutes).

## 10. Gates

Per-task: focused `--pc` cases; every existing kiln golden byte-identical (R1 pin); double build;
`make check` incl. the new `check_edit` leg. Phase head: full 4a-style list — `check_ref`
`different: 0`, ASAN/UBSAN + soup, `--bless` diff empty, AND the parity suite green; no board
runs in 4b1 (4b2 re-proves the fixed point at the merged head).

## 11. Carried minors that ride along

From the 4a ledger's 4b carry list, the ones 4b1 should absorb: none are required for the port;
the `board.py run --raw` fix belongs to 4b2 (board), the `putchar("x")`-at-`i` hole and wording
polishes stay on the list (absorb opportunistically only if a task is already in the code).
