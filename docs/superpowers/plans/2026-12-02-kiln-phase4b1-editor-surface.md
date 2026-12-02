# Kiln phase 4b1: editor syscall surface, port, differential parity — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add `argc`/`arg`/`sysinfo`/`stat`/`exec` to Kiln's builtin surface, port `src/userland/edit.c` to `edit.kiln`, and make key-for-key parity mechanically checkable by diffing both editors' byte streams under `host_linux`.

**Architecture:** Every extension rides the existing builtin-table + contract-character grammar (`S`/`M` acceptance widened, one new `E` character for exec's argv slot); programs that don't use the new builtins emit exactly today's preamble and image (rule R1, pinned by all 102 goldens). The port is a normal Kiln program (4a frozen surface + these five builtins); the harness runs C `edit.bin` and Kiln `editk.bin` through the same scripts and demands equal stdout and exit code.

**Tech Stack:** Kiln compiler (`src/kiln/`), python checkers (`tools/`), `host_linux` + qemu-arm test substrate.

**Spec:** `docs/superpowers/specs/2026-12-02-kiln-phase4b1-editor-surface-design.md` (binding; rulings in its §5/§8 for stdin quirks, `stat` shape, golden-pin precedence).

## Global Constraints

- Bootstrap: `src/kiln/*.c` stay in the committed-cc subset (one pointer/decl line, no `static`, no triple `->`, int/char* returns); `make` is the proof.
- R1: zero emission change (preamble, image, goldens) for programs not touching the new builtins; `check_ref` must stay `different: 0` (its programs don't touch them).
- No kernel/loader/ABI changes; the builtin contract strings in `main.c` `builtins` and the `sys.h` numbers are the only syscall interface.
- Golden-pin precedence (spec §8): existing goldens byte-identical ABSOLUTELY BY DEFAULT; a justified shared-codegen fix may move them, named in the commit and loud in the report; never bless an unexplained diff.
- Board OFF-LIMITS all phase (4b2 owns hardware); everything runs `--pc`.
- Every error case fails BOTH `kiln` and `kiln -S`; per task: focused `--pc`, full suite, `--bless` delta only the named new goldens, double build byte-identical (remove targets before both), `make check` green.
- `edit.bin` (C) stays untouched and shipped; the port ships as `root/bin/editk.bin` from `src/kiln/apps/edit.kiln`.
- Suite count and doc counters update honestly wherever a task adds cases.

## Review Focus

1. **R1 invisibility**: a program using none of the five new builtins must emit byte-identical preamble/image/goldens — pinned by ALL existing goldens staying put in every task.
2. **`arg` boundaries**: `arg(0)` is the program name; `arg(argc())` and beyond return `-1` (no trap); overflow of the target `Buf`'s live cap traps in the M family. Pinned in Task 1.
3. **exec's child sees the EXACT table**: verify by execing `/bin/echo.bin` with two args (child stdout is the witness) on the host, and probe whether `run_bin` derefs NULL-terminates or counts by argc on BOTH drivers before choosing the table shape — a wrong guess = garbage child args. Task 3.
4. **stdin-quirk equality**: the startup `ESC[6n` probe eating the first piped byte and the EOF hang are REPLICATED, not worked around — pinned by every script's sacrificial first byte and by the timeout-EOF script in Task 7.
5. **Port byte replication**: probe bytes, status line contents, the 4000-byte output flush boundary, the eaten-key quirk — all pinned by the parity scripts (Tasks 5–7), none by unit-style assertions.

---

### Task 1: `argc` / `arg` + argv save preamble + runner program args

**Files:**
- Modify: `src/kiln/main.c` (builtins string: pseudo-builtin entries — encoding per spec §8, e.g. numbers outside `sys.h`'s range), `src/kiln/check.c` (arity + contracts: `argc` 0 args; `arg` 2 args, `i` + M-target acceptance INCLUDING Buf names at the M position — the acceptance Task 4 of 4a built for `B`; return int both), `src/kiln/emit.c` (preamble: when used, two appended `.Ldata` words saving `argc` and the `argv` base from the entry stack, then a per-call copy loop for `arg`: load `argv[i]` ptr, `ldrb` until NUL into the Buf's block, cap-bound, `-1` for out-of-range, M-family trap message on overflow), `src/kiln/kiln.h` (needs-flag for the two words, house pattern)
- Modify: `tools/check_kiln.py` (`## args:` header line, split on spaces, appended to the qemu-arm command)
- Test: `tests/kiln/argcarg.kiln`, `tests/kiln/err_argkind.kiln` (e.g. an int at the Buf position — wants family)

**Interfaces:**
- Produces: kiln source spells them `argc()` and `arg(i, b)` where `b` is a Buf name (any live Buf: static, let-bound, borrow param — same family `write`'s `B` accepts after 4a). Return `int`. Pinned semantics: `arg(0, b)` = program name; `-1` out of range; copies without NUL, returns byte count.

- [ ] **Step 1: RED** — `argcarg.kiln`: `## args: hello -x`; main: `put_int(argc());` then `arg(1, fb)` into a static Buf and print its bytes + `len`, then `put_int(arg(9, fb));` (`-1`); expect `2hello-1` + newline (compose exactly; verify against the run). `err_argkind.kiln`: `arg(1, 5);` pin `wants`.
- [ ] **Step 2: Implement**; `arg`'s copy loop follows `emit_lit_hdr`'s register discipline; preamble save reads the values the kernel pushed before entry (`src/kernel/kernel.ino` `run()` comment; `host_linux.c` `run()` — read both, one comment in emit.c citing them).
- [ ] **Step 3: GREEN + R1 pin**: full suite; ALL pre-existing goldens byte-identical.
- [ ] **Step 4: Gates + commit** `kiln: argc and arg - program arguments reach Kiln`.

### Task 2: `sysinfo` + `stat`

**Files:**
- Modify: `src/kiln/main.c` (two real-syscall entries, `sys.h` numbers: `sysinfo` 4, `stat`'s from the enum), `src/kiln/check.c` (`sysinfo: ii` trivial; `stat: iM` — arg 1 the `open`-style string acceptance, arg 2 M acceptance extended to borrows `&a` of `[int; N]` region arrays, compile-time fit `N >= 3`, `does not fit` family wording), `src/kiln/emit.c` (plain syscalls, `&a` at M already lends the array base)
- Modify: `tools/check_kiln.py` (`## mkdir:` header — create a named subdir under the run dir before the qemu run; the program stats it as `/tmp/kilntest/<name>`)
- Test: `tests/kiln/sysinfostat.kiln` + `tests/kiln/sysinfostat.data` (exact 7-byte content), `tests/kiln/err_statsmall.kiln` (`[int; 2]` target, pin `does not fit`)

**Interfaces:**
- Produces: `sysinfo(k)` → int (`sysinfo(5)` = `80 | 24 << 16` under the harness); `stat(path, &a)` where `a` is `[int; 3]`: `a[0]` size, `a[1]` isdir, `a[2]` mtime, return `-1` when the path does not exist. Both `int`-returning.

- [ ] **Step 1: RED** — `sysinfostat.kiln`: `## args: sysinfostat.data` + `## mkdir: d`; print `sysinfo(5) % 65536`, `sysinfo(5) / 65536` (no bitwise ops in Kiln — spec §9; `%`/`/` it is); stat the data file → size `7`, isdir `0`; stat `d` → isdir `1`; stat `nope` → `-1`. `err_statsmall.kiln` pins `does not fit`.
- [ ] **Step 2: Implement** both builtins.
- [ ] **Step 3: GREEN + full suite + goldens pinned.**
- [ ] **Step 4: Gates + commit** `kiln: sysinfo and stat - the console size and the file probe`.

### Task 3: `exec` + the `E` contract (baked argv table)

**Files:**
- Probe first (report evidence, both drivers): `run_bin`'s argv handling — does it stop at NULL or trust argc? (`src/kernel/kernel.ino` `run_bin`, `host_linux.c` `run_bin`)
- Modify: `src/kiln/main.c`, `src/kiln/check.c` (new contract character `E` at positions 2..5; acceptance = the literal-lend family (literals, static/let/borrow Buf names via block pointers); arity 2..5 total; return int), `src/kiln/emit.c` (per-call-site `.Ldata` table: path + arg pointers (+ NULL iff probed required) as per-site slots, r9-fixed at the call exactly like `emit_lit_hdr`; then `SYS_exec`)
- Test: `tests/kiln/execargs.kiln`, `tests/kiln/err_execscalar.kiln`

**Interfaces:**
- Produces: `exec(path, a0, ..., up to a3)` → child's exit code; `E` positions accept what `&`-lending accepts for reads (literals and Buf names); scalars refused (`wants`, family).

- [ ] **Step 1: Probe** `run_bin` on both drivers; write the table-shape decision into the report and a code comment.
- [ ] **Step 2: RED** — surface is `exec(path, a0, a1, ...)`: the table IS the args after `path`, in order (the child's `argv[0]` is whatever the caller passes first — matching how C callers use it: `edit.c` passes `{"basic", fname}`). Witness test: read `src/userland/echo.c`'s arg convention, then `execargs.kiln` calls `exec("/bin/echo.bin", "echo", "one", "two")` (adjust to the probe) and its child stdout + exit code go into `## expect:` byte-exactly — the child's own output PROVES the table arrived. Also `put_int(...)` the returned exit code. `err_execscalar.kiln`: `exec("/bin/echo.bin", 5);` pin `wants`.
- [ ] **Step 3: Implement + GREEN** + full suite + goldens pinned.
- [ ] **Step 4: Gates + commit** `kiln: exec - child programs from Kiln, table baked per site`.

### Task 4: the differential harness `check_edit.py` + C baselines

**Files:**
- Create: `tools/check_edit.py`, `tests/edit/` corpus + `tests/edit/golden/`
- Modify: `Makefile` (`check` leg calls it; it must also pass BEFORE any editor port exists — C-side-only mode), `docs/NOTES-kiln.md` (harness row; suite counters untouched — different checker)

**Interfaces:**
- Produces (Tasks 5–7 consume it): script format under `tests/edit/`: each case `NAME.txt` with headers `## args:` (program args, `FILE` placeholder expands to the case's copied data files), `## keys:` raw key script (first byte sacrificial BY CONVENTION — document in docstring; `\x..` escapes allowed, `qemu`-independent raw bytes), `## timeout:` seconds (default 10); sibling `.data` files copied into the run dir fresh PER BINARY PER RUN (save scripts mutate them); golden pair `golden/NAME.out` (raw stdout bytes) + `golden/NAME.rc`. Modes: `--pc` re-verifies `edit.bin` reproduces the goldens AND, if `root/bin/editk.bin` exists, requires it byte-equal on the same runs; `--bless` (re)writes goldens from the C editor; `--kiln` runs only the port. Exit nonzero on any diff, printing the first differing offset + context.
- Also produces: the `^R` decision (spec §7): run the `runbasic` script twice on the C side; byte-stable across runs ⇒ stays in the corpus; flaky ⇒ mark the file `## skip-4b2:` and note it in the report.

- [ ] **Step 1: Write the harness**; run it C-only over an initial corpus (usage; dir-error (`edit: X is a directory` + exit 1 via `## mkdir:`); type+^O+^X; dirty-^X quit-arm; cursors+PgDn over a 40-line file; find+next+nomatch; mark/cut/copy/paste line+block; tab; Enter indentation; oversized-input? no (spec §9 wall) — skip; runbasic per probe) — bless all C goldens; TWO bless runs back-to-back must agree (stability gate for the corpus).
- [ ] **Step 2: Wire `make check`**; `make check` green with no `editk.bin` present.
- [ ] **Step 3: Commit** `kiln: check_edit - keystroke scripts, byte-stream parity as the definition of done`.

### Task 5: port core — startup, buffer, screen, basic input

**Files:**
- Create: `src/kiln/apps/edit.kiln`
- Modify: `Makefile` (rule `root/bin/editk.bin: src/kiln/apps/edit.kiln` via host kiln; add to the default `all`? YES — `make check`'s check_edit leg then auto-grows to full parity mode)
- Test: nothing new; the Task-4 corpus IS the test (usage, dir-error, type+save+quit, quit-arm, cursors, PgDn scroll, tab)

**Interfaces:**
- Consumes: everything shipped so far (`argc`/`arg`/`stat`/`sysinfo`/`seek`/`read`/`write`/`open`/`close`, prelude `print`/`append_int`/`put_int`, region array gap buffer, statics, borrows, `clone` for the clipboard later).
- Produces: `editk.bin` matching C goldens for the core scripts; structure (function names/layout) free per spec §9; the port REPLACES the `ESC[6n` probe path with the same bytes and the same eaten-first-byte behavior.

- [ ] **Step 1: Port core** mirroring `edit.c`'s behavior (main startup: usage via `argc()<2`, `stat` dir error, read via open/seek-size/read loop into the gap array; gap move/insert/delete; draw with the same ANSI + status bytes; one-write flush; load/save loop; core key set). Iterate `python3 tools/check_edit.py --kiln` until every core case matches its C golden.
- [ ] **Step 2: `check_edit.py --pc` fully green** (both sides, core cases; non-core cases still C-only until Tasks 6–7 make them symmetric — keep them passing C-side; the harness mode rule from Task 4 keeps diffs honest).
- [ ] **Step 3: kiln suite gates** (compiler untouched this task UNLESS a gap surfaces — then it's a finding: escalate per spec §5, don't hack the editor around the language) + double build + `make check`.
- [ ] **Step 4: Commit** `kiln: edit port core - startup, gap buffer, screen, input`.

### Task 6: port find + clipboard + indentation

**Files:**
- Modify: `src/kiln/apps/edit.kiln`
- Test: Task-4 corpus (find/next/nomatch, mark/cut/copy/paste line+block-collect, Enter indentation incl. not-while-pasting)

- [ ] **Step 1: Port** `^F` (prompt-on-status edit semantics identical — same bytes), `^B/^K/^C/^U` (line vs block mode, `cliplines` behavior; clipboard may be a static Buf or region array — internal choice), Enter's indent-copy. Iterate `--kiln` green for those scripts; `--pc` all green.
- [ ] **Step 2: Suite + `make check`** green.
- [ ] **Step 3: Commit** `kiln: edit port find and the clipboard - byte-identical to C`.

### Task 7: port resize + `^R` + EOF/timeout parity

**Files:**
- Modify: `src/kiln/apps/edit.kiln`; `tests/edit/` (add `eofkeys` timeout-EOF script: keys WITHOUT `^X` — both sides must timeout-kill with equal streams; `resizewatch`? resize itself is 4b2 (needs a real resize) — pin only the `sysinfo`-poll loop's presence via the idle path: script idles ~2 s then quits — streams equal)
- Test: full corpus.

- [ ] **Step 1: Port** `^R` (save, then `exec("/bin/basic.bin", "basic", fname)` — exactly `edit.c`'s `rargv` table; restore screen + `conctl(CON_COLOR, 7, 0)` same bytes; any-key-return) and the resize-poll loop shape (`sysinfo` compare in the idle wait like C).
- [ ] **Step 2: Full `check_edit.py --pc` green** — every non-skipped script byte-equal both sides, exit codes equal, timeout script equal-under-kill.
- [ ] **Step 3: Suite + double build + `make check`** green.
- [ ] **Step 4: Commit** `kiln: edit port complete - run, resize-poll, EOF; full parity green`.

### Task 8: phase gates + docs

**Files:**
- Modify: `AGENTS.md` (triage-table row: `edit.kiln` / `check_edit.py` — "what you changed, what to run"), `docs/NOTES-kiln.md` (current state: 4b1 done, evidence line), `docs/HANDOVER.md` (new lettered entry 0m, 0l-style dense, newest-first: the five builtins + `E` + R1 + parity harness + ^R decision + deliberately-later 4b2 board/manual/selfhost + carry-list notes it should know)

- [ ] **Step 1: PC gate list at the head** — kiln suite green; `--bless` diff empty; `check_edit.py --pc` green twice (stability); forced double build byte-identical (new sha recorded); `make check`; `make ref` + `check_ref.py` → `different: 0`; ASAN/UBSAN over the suite both paths + 3000-soup fresh seed.
- [ ] **Step 2: Docs** with real hashes/counts; commit `kiln: phase 4b1 gates - the editor speaks Kiln, byte for byte`.
