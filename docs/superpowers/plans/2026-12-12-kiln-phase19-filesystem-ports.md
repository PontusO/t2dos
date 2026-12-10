# Kiln phase 19 (command ports wave 2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give kiln the seven filesystem builtins, port `mv rm mkdir rmdir ls free`
byte-identically beside their C twins, and land `check_ports --board` as an on-card
A/B leg.

**Architecture:** Table-entry ABI in `src/kiln/main.c` + one checker-arm generalization
in `src/kiln/check.c` (no emitter change), six `.kiln` ports graded by the phase-18
`check_ports` harness (goldens blessed from C legs only), plus two new case directives
(`## mkdir:`, `## mtime:`) and a telnet A/B leg in `tools/check_ports.py`.

**Tech Stack:** C (kiln compiler, cc-subset for bootstrap), kiln itself (ports),
Python 3 (harness), qemu-arm + `host_linux` (oracle runner), the RP2350 board (legs).

**Spec:** `docs/superpowers/specs/2026-12-12-kiln-phase19-filesystem-ports-design.md`
(with the amendment `bcf100f` folded in — read both; the spec rules, this plan sequences).

## Global Constraints

- Parent for all gates: `bcf100f`. Suite baseline 487; ports 159 cases 0 fail;
  `.bss` EXACTLY 69880; check.c literal multiset 290=290 BOTH directions vs parent;
  `emit.c` diff vs `03eeee7` EXACTLY empty; `editk.bin` `227f09f8`/37865 B unchanged;
  `check_ref` 38/0; parity 197↔197 (one ACCEPTED move allowed: the ABI round-trip pin,
  stated at close-out).
- `src/kernel/**`, `host_linux.c`, `sys.h`, `src/compiler/**`, `src/userland/*.c`,
  `prelude.kiln`, and every pre-existing golden/case are FROZEN. The wave touches:
  `src/kiln/main.c`, `src/kiln/check.c`, `src/kiln/apps/`, `tests/kiln/`,
  `tests/ports/` (new dirs only), `tools/check_ports.py`, `Makefile`,
  `docs/kiln-ports.md`, `docs/HANDOVER.md`.
- Port law (phase 18, carried): byte-identical stdout+stderr+rc vs the C twin; goldens
  ONLY by `check_ports.py --bless` from C legs (never hand-written); `argz`, `rec`/`msg`
  and string helpers are PER-PORT INLINE — never the prelude; kernel printf record =
  1023 printable bytes, one `printf` call = one record, re-derived per port from the C
  source; every argv Buf `reserve`d to 131072 (word + NUL); `clear` after `reserve`
  where `push` writes.
- Checker edits: new comments carry NO double-quote character; the multiset gate is a
  sorted multiset of extracted literals, so no string may gain a second physical home.
- Cases whose argv exceeds the kernel spawn budget (>15 args, >256 bytes total, or
  words in the 1022+ family) and cases using `## mtime:` carry a
  `# board: UNSUPPORTED - <reason>` comment from creation.
- Board legs need NOTHING from builders (the controller runs them); builders NEVER
  touch the serial port.

## Review Focus

1. **Fixed-write M fit by REUSE, not duplication** — a second `sprintf` of the
   `%d byte target` string passes every pin and still fails the 290-multiset: the
   Task 1 restructure must physically MOVE the 1329 print into a shared tail, leave
   the stat arm's own print untouched, and the multiset is checked AT THIS COMMIT.
2. **Bless-from-C honesty** — a golden hand-tweaked to make a port pass; the Task
   batches each end with a bless audit naming what moved (only NEW tools' goldens).
3. **Mask honesty on `ls`** — port renders UTC, C renders zone; ONLY the masked date
   field may differ; the sentinel and every other byte must be graded UNMASKED
   (mtime: cases run masked — the sentinel faces print `----------`, not a date, and
   the mask cannot touch them: pin that).
4. **dirent tail carry-over** — host `readdir` rewrites `name` by NUL-termination, so
   bytes past the new name are the PREVIOUS entry's; a port that ignores the first NUL
   (the strlen world, phase-18 gap 2) prints a longer name on leg 2 of one directory —
   Task 5 cases two entries of different lengths in one dir.
5. **Record-cap placement** — `mkdir: %s failed` and `rm: path too long: %s/%s` carry
   names inside ONE printf = ONE 1023-byte cap; `mv failed` and `rmdir` rc semantics
   do NOT take a name everywhere; each port caps exactly where ITS C source prints.

---

### Task 1: The seven names + the readdir fit rule + suite pins

**Files:**
- Modify: `src/kiln/main.c:42` (the `builtins` string) and its comment block
- Modify: `src/kiln/check.c` (the fixed-write M arm ~1286-1333, the shared print tail)
- Create: `tests/kiln/readdir_fit_l.kiln`, `tests/kiln/readdir_buf_l.kiln`,
  `tests/kiln/fspath_roundtrip_a.kiln` (+ blessed golden)

**Interfaces:**
- Produces: builtin names/contracts `unlink:38:S rename:39:SS mkdir:40:S rmdir:41:S
  opendir:42:S readdir:43:iM closedir:44:i` (spellings exact, from `sys.h`);
  refusal render `argument 2 of 'readdir': <lent> bytes does not fit the 76 byte
  target`; stat's render `... does not fit the 12 byte target` byte-identical.

- [ ] **Step 1: Write the failing pins.** `readdir_fit_l.kiln`: an `[int; 18]`
  (72 bytes) borrowed to `readdir` → `## error: does not fit the 76 byte target`
  AND `## once:` the FULL rendered line including `72 bytes`. A second program body
  (second case `readdir_ok_l`... one program per case — keep the ACCEPT half inside
  `fspath_roundtrip_a`). `readdir_buf_l.kiln`: a live `buf` name at readdir's M →
  `## error: a Buf is not a read target`. `fspath_roundtrip_a.kiln`: mkdir a path,
  mkdir a second nested path, write a file through `open`+`write` (already names),
  `opendir` THE DEDICATED dir (never a shared one: its listing must hold exactly
  the one created file or `## expect:` is not deterministic), loop `readdir(d,
  &arr)` over a `static arr [byte; 76]`, decode name = bytes until first 0 (write
  them with `write(1, &arr, k)`), size = little-endian words at 64/65/66/67, print
  `<name> <size>` lines, `closedir`, `rename` the file, `unlink` it, `rmdir` the
  dedicated dir — `## expect:` the exact bytes, executed under qemu-arm by the
  suite's accept path (paths live under `tmp/` with a case-unique dir name, and
  the program CLEANs everything up so the case is rerunnable).
- [ ] **Step 2: Run them to verify they fail** —
  `python3 tools/check_kiln.py --pc 2>&1 | grep -E 'readdir|fspath'` — expect the
  fit/buf cases fail with `no such function readdir` (not yet the fit sentence)
  and the round trip refuse `no such function mkdir`.
- [ ] **Step 3: Table + arm.** Append the seven entries to `builtins` (space-
  separated, contract chars per Interfaces; add them to the comment block above
  the table naming the wave and the readdir-76 rule). In the fixed-write M arm:
  keep the `num == 37` branch and its OWN sprintf exactly as-is; make the
  `num == 43` case compute `lim < 76` and reach the `%d byte target` print by
  SHARING it with the counted arm — restructure so the 1329 `sprintf` physically
   moves to one tail both arms fall into (an overshoot value, a target size,
   and a DEDICATED hit flag set ONLY when a violation fires - never a value
   guard: `ov != 0` swallows the 0-byte borrow at readdir (overshoot 0, the
   worst case) and `need != 0` would swallow the counted arm at a 0-byte
   target; counted sets `ov = count, need = lim`; readdir sets `ov = lim,
   need = 76`; the hit flag prints). No new literal, no string duplicated,
   new comments quote-free.
- [ ] **Step 4: Gate this commit before anything else.** Suite green at 490
  (487 + 3 pins; the accept pin blesses its golden via `check_kiln.py --bless` —
  bless audit names ONLY the new `_a` golden); multiset 290=290 both directions
  vs `bcf100f` (the grep-based audit in `docs/NOTES-kiln.md` around :2490; if it
  reads 291, hunt the SECOND physical string or a quoted comment); `.bss` 69880;
  `git diff 03eeee7 -- src/kiln/emit.c | wc -l` = 0; bootstrap: committed cc and
  `build/ref/cc` build kiln (`make ref` once if absent); stat's 9 quoting pins
  green unedited.
- [ ] **Step 5: Commit** `kiln phase 19 abi: seven filesystem names + readdir rides the shared fit print (multiset 290 holds at this commit)`.

### Task 2: Case vocabulary — `## mkdir:` and `## mtime:` + C-only pins

**Files:**
- Modify: `tools/check_ports.py` (HDR at :97, Case parsing ~:110-130, `fresh_tree`
  :137-145, docstring header grammar block)
- Create: `tests/ports/cases/rmdir/empty.case`, `tests/ports/cases/ls/stale-mtime.case`,
  `tests/ports/cases/ls/future-mtime.case` (+ goldens; the `mtime:` ones carry
  `# board: UNSUPPORTED - no clock or mtime knob on the card`)

**Interfaces:**
- Produces: `## mkdir: PATH` (repeatable; `os.makedirs` in the fresh tree BEFORE
  `fresh_tree` hands off — same on both legs) and `## mtime: PATH SECONDS`
  (repeatable; `os.utime` after staging; a PATH that is not in the tree is a harness
  ERROR, never silent); goldens for these three cases bless with `## port: none`
  (both legs C — the existing C-behavior-pin mode, so this task lands GREEN before
  any wave-2 port exists and re-grades unchanged when the port arrives).

- [ ] **Step 1:** Extend the HDR alternation, parse both directives into the Case,
  stage them in the fresh tree, document both in the docstring.
- [ ] **Step 2:** The three cases above. `rmdir/empty`: `## mkdir: tmp/void` +
  `## args: tmp/void` (rmdir's rc-0 silence, gradeable at last). `ls/stale-mtime`:
  `## mtime: hello.txt 100` (≤ MTIME_UNKNOWN → sentinel `----------  ` UNMASKED);
  `ls/future-mtime`: `## mtime: hello.txt 2147483647` (the ceiling face). NO mask on
  these two: a date rendering that erases the sentinel fails the bless.
- [ ] **Step 3:** `make` (builds C tools), `python3 tools/check_ports.py --bless
  rmdir/empty ls/stale-mtime ls/future-mtime` — goldens must show the rc-0 empty
  receipt and the sentinel line byte-visible; then un-blessed run: 3/3 green; the
  FULL ports suite 162 cases 0 fail (the 159 untouched — a movement there means the
  directive staging changed fresh_tree behavior for everyone: stop and fix).
- [ ] **Step 4: Commit** `check_ports vocabulary: ## mkdir: and ## mtime: stage empty dirs and stamps, three C-only pins grade rmdir silence and the ls sentinel`.

### Task 3: Ports batch 1 — `freek`, `rmdirk`, `mvk` (+ cases, goldens)

**Files:**
- Create: `src/kiln/apps/{freek,rmdirk,mvk}.kiln`, `tests/ports/cases/{free,rmdir,mv}/*`
  (new cases; the dir `free/` exists), Makefile rules (the `Xk.bin` ride, Makefile:79
  pattern) + entries in the `all:` line
- Consumes: Task 1 names; Task 2 directives.

- [ ] **Step 1:** Write `mvk.kiln` (the `echok` of the wave: `arg`×2 → `argz` copies →
  `rename`, `mv failed` name-free, usage line via `rec`), `rmdirk.kiln` (argv loop,
  `argz`, `rmdir` door, `msg` for the named `(not empty?)` sentence), `freek.kiln`
  (no argv: `sysinfo`×5 + `digits`/`pad` per wck + the three record lines, exact
  labels and `%8d` widths from `free.c`).
- [ ] **Step 2:** Cases, ≥ per tool: mv — renamed file reads at the new path (follow
  with a C `cat` case pair or assert via a later ls case), missing src, usage 0/3
  args, long-name word 900 B (record-capped usage path... `mv` prints NO name — cap
  only the usage line face), rename over a directory. rmdir — empty (upgrade
  `rmdir/empty` from `## port: none` to `## port: rmdirk` IN THIS TASK), non-empty
  (fixture dir), missing, multi-path stops at first fail (rc + partial receipts),
  the named sentence over a 1100-byte word → cap face + `# board:` marker, `-p`-is
  -not-an-option face (C rmdir has no options: `-p` is a path → fails).
- [ ] **Step 3:** Cases for free — `free/digits.case` is PRE-EXISTING and FROZEN (it
  stays the C-on-both-legs mask proof): add a NEW masked case `free/port-masked`
  (`## port: freek`, `## mask: free-digits` — the mask's first ride by a port) and
  one UNMASKED case `free/strict`, REQUIRED here (impossible on the board) because
  host mocks the numbers constant: it proves byte-identity of the digits themselves
  on this runner.
- [ ] **Step 4:** `make`; bless ONLY the new tools' goldens; bless audit: wave-1
  159 goldens cmp CLEAN; full ports suite green with the count stated; three ports
  each pass the record-cap spot probe (900-byte argv word A/B byte-identical).
- [ ] **Step 5: Commit** `kiln phase 19 ports batch 1: mvk rmdirk freek byte-green, N new cases (mv name-free, rmdir named-cap, free strict+masked)`.

### Task 4: Ports batch 2 — `mkdirk`, `rmk` (+ cases, goldens)

**Files:**
- Create: `src/kiln/apps/{mkdirk,rmk}.kiln`, `tests/ports/cases/{mkdir,rm}/*`,
  Makefile rules + `all:` entries
- Consumes: Task 1 names; Task 2 `## mkdir:`.

- [ ] **Step 1:** `mkdirk.kiln` — option run per `mkdir.c`, `-p` walk: argv →
  `argz` → copy into a working Buf with `reserve`+index writes (writek scheme),
  the 200-byte cap by ARITHMETIC on the copied length (mirror the C exactly, no
  buffer reliance), trailing-slash strip, interior-`/` NUL-and-restore, `stat` +
  `isdir` skip, two capped sentences (`mkdir: %s failed`, `path too long: %s`).
- [ ] **Step 2:** `rmk.kiln` — the wave's grepk: option-run (`-rf` fused runs per
  C), inline `strlen/strcmp/strcpy`-family helpers (gap-4 tally +1, comment it),
  `rm1` recursion over `&mut` Buf parameters (grepk's shape), stat-first (the
  host opendir-on-file divergence), non-dir → `unlink`, dir+`-r` → rescan loop
  (`opendir`, first `readdir`, `closedir`, spin guard on previous name, join with
  C's 200-byte arithmetic + ONE-record `path too long: %s/%s` over BOTH names),
  `rmdir` last, all rc classes.
- [ ] **Step 3:** Cases. mkdir: plain, nested `-p`, existing-dir tolerance, file-in-
  the-way names the FAILING PREFIX, trailing slashes, empty-name faces, `-p` + multi,
  usage/bad option, a 201-byte word (cap by arithmetic — gradeable on the card, NO
  board skip) and a 900-byte word (board skip). rm: single file, missing (rc 1 +
  sentence), `-f` silence, dir without `-r`, `-r` on a fixture tree, `-r` on an empty
  subtree (`## mkdir:`), fused+bad option chars, join-too-long via a long existing
  dir name IF expressible under the host quirk else an argv-path face with `# board:`
  marker, multi-path mixed.
- [ ] **Step 4:** `make`; bless new goldens only; bless audit 159+Task-3 goldens
  CLEAN; full ports suite green, count stated; rmk `-r` tree case diffed against the
  C leg BY HAND once (order of deletion receipts).
- [ ] **Step 5: Commit** `kiln phase 19 ports batch 2: mkdirk and rmk byte-green - rescan-recursion, spin guard and the -p walk in kiln`.

### Task 5: Port `lsk` — dirent decode + the UTC stamp + ls cases

**Files:**
- Create: `src/kiln/apps/lsk.kiln`, `tests/ports/cases/ls/*` (upgrade the Task-2
  pins from `## port: none` to `## port: lsk`; new listing cases), Makefile rule
  + `all:` entry
- Consumes: Task 1 (opendir/readdir/closedir), Task 2 (`mtime:`/`mkdir:`).

- [ ] **Step 1:** `lsk.kiln` — `static ent [byte; 76]`; `stat`-first single-file
  face; `stamp()` as pure kiln math over the raw dirent mtime (the Hinnant chain,
  the C bounds EXCLUSIVE: `<= 315532800` or `>= 2147483647` → `----------  `);
  `%8d` + two-printf record split per line (stamp and the line are SEPARATE caps);
  name printed to its FIRST NUL (gap-2 rule; carry-over is then structurally
  impossible); dirs `   <dir>  %s/` face; per-name `msg` caps; `ls: %s: not found`;
  multi-arg `NAME:` prefix line as its own record; totals line.
- [ ] **Step 2:** Cases — dir listing (fixtures dir: file+subdir order both legs),
  empty dir (`## mkdir:`), file arg, missing (cap face + `# board:` on the 1100-B
  word), multi-arg prefixes, the TWO-LENGTHS-IN-ONE-DIR carry-over pin (a dir with
  `a_very_long_name...` then a shorter one — `## mkdir:` + staging can't make two
  files in a new dir... use the FIXTURE dir which already holds varied names; if
  the fixture order cannot guarantee long-then-short, ADD a fixture pair — fixture
  FILES are new-in-wave, allowed, they move no golden), sentinel cases UPGRADED to
  the port (still unmasked), and one MASKED normal listing (`mask: ls-mtime`) so
  the mask path itself is cased with a real port.
- [ ] **Step 3:** `make`; bless ls goldens; bless audit CLEAN for all pre-existing;
  full suite green, count stated; sentinel goldens VISUALLY confirmed to contain
  `----------` (a date in a sentinel golden = the mask or stamp math is wrong).
- [ ] **Step 4: Commit** `kiln phase 19 port lsk: dirent decode + civil-date math in kiln, sentinel graded unmasked, ls-mtime mask cased`.

### Task 6: `check_ports --board` — the on-card A/B leg

**Files:**
- Modify: `tools/check_ports.py` (replace the :179 UNSUPPORTED stub; reuse
  `tools/board.py`/`tdsession.py` per `check_edit.py --board`'s precedent)
- Consumes: everything above.

- [ ] **Step 1:** Implement `--board`: for each case NOT skipped — re-stage the
  fixture tree on the card (`rm -r` the run dir + `put` each fixture file; fixture
  trees are small — if any file is binary-hostile to `put`, that case skips loudly),
  run the C tool then the port with identical argv/stdin=devnull, capture the three
  receipts, compare byte-for-byte. Skips, each LOUD with reason: `# board:`-marked
  cases, `## mtime:` cases, `## stdin:` cases, and any case whose port is `none`.
  Report: run/skipped counts per reason class, failures list. Console rc convention
  mirrors `check_edit --board`.
- [ ] **Step 2:** PC-side test: `python3 tools/check_ports.py --board --dry-run`
  (a new flag: prints the full run/skip decisions for the whole matrix, runs
  nothing) — every `# board:`/stdin/mtime/port-none case listed with its reason;
  the run list contains all six new tools' non-carved cases. The dry-run matrix is
  the artifact the close-out board session is budgeted against.
- [ ] **Step 3: Commit** `check_ports --board: on-card A/B vs the C twin with per-leg restaging, loud skips (stdin, mtime, carve-outs), dry-run matrix`.

### Task 7: Close-out records

**Files:**
- Modify: `docs/kiln-ports.md` (wave-2 section + gap-4 tally to 14), `docs/HANDOVER.md`
  (entry `0ae.`), the rootfs if the six bins are not yet shipped by the wave (they are:
  Makefile `all:` already lands them — state the headroom number)

- [ ] **Step 1:** Full gate sweep at the head: `make` clean rebuild, kiln suite
  (count + parity stated), ports full count, `make check`, `check_ref`, sh 9,
  edit-pc 14 + editk hash, multiset 290=290, emit 0, `.bss` 69880, bless audits,
  san suite + soup with a FRESH seed ≥ 20261225 (state it), rootfs bytes before/after,
  kiln.bin hash + size for the selfhost re-baseline (main.c table entry = the stated
  reason; the hash VERIFIES on hardware at the controller's `--selfhost` leg, not here).
- [ ] **Step 2:** Gap doc: six new rows in the wave-1 table style (what kiln lacked,
  what the port paid — L-vs-C counts measured from the committed files), the wave-2
  named gaps (argz now 14 copies; the new `## mkdir:`/`## mtime:` vocabulary; the
  record-cap faces this wave found), and what wave 3 inherits (zone names; retiring
  the ls-mtime mask's zone half).
- [ ] **Step 3: Commit** `kiln phase 19 close-out: records at the measured head - N cases, gate table, wave-2 gap rows, selfhost re-baseline stated`.

---

## After the tasks (controller, not builders)

Two adversarial review rounds (fresh subagents vs the merged diff, byte-checks against
the C oracle, boundary fuzz on the caps), fixes with controller re-proofs, then board
legs ONE AT A TIME: `check_toolchain.py --selfhost` (re-baselines kiln), `check_edit
--board`, `check_ports --board` (Task 6's leg, first full-card ports run — expect the
dry-run matrix to budget it), then the owner menu (merge/push needs the owner's word).
