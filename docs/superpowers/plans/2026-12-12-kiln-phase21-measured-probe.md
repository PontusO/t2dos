# Kiln Phase 21 - The Measured Probe Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give kiln an opt-in `kiln -O` (a peephole post-pass mirroring cc's core `peep()` rules plus `trimframe`, over the captured emitted `.s`), build the twin-benchmark harness `tests/kbench/` + `tools/bench_kiln.py`, census the 19 unported C tools, and ship `docs/kiln-ladder.md` - the measured verdict on how far kiln is from C.

**Architecture:** `-O` diverts kiln's buffered writer into a growable capture buffer, indexes the text into a cc-shaped line array (`lkind`/`ltext`/`lpool`) with hard barriers at directives, data lines, calls and returns, runs the mirrored rewrite passes over per-function windows, and writes the result to the fd. Flag off, `emit_program` is untouched code. The bench pairs each workload as `NAME.c` + `NAME.kiln` twins printing `check`/`time` lines (bench.py's parsed contract), built four ways (cc plain/-O, kiln plain/-O). The census is a grep-and-compile-probe table over `src/userland/`.

**Tech Stack:** C in cc's own subset (`src/kiln/optk.c`, `main.c`, `emit.c`), kiln sources, Python 3 harnesses (`tools/check_ports.py`, new `tools/bench_kiln.py`), `qemu-arm` + `host_linux` for PC legs.

**Spec:** `docs/superpowers/specs/2026-12-12-kiln-phase21-measured-probe-design.md` (builder-checked, corrections folded inline) - the plan argues from it; read both.

## Global Constraints

- **Flag-off byte freeze:** every existing suite runs flag-off and must not move one byte: `check_kiln.py --pc` goldens (no `--bless`), `check_edit.py --pc`, `check_ports --pc`, `check_libs`, `make check`, `check_ref.py` identical: 38 / different: 0 (cc untouched). `root/bin/editk.bin` `227f09f8...`/37865 MUST NOT move (it is a port). `root/bin/kiln.bin` is the compiler itself: its sha MOVES when kiln source changes, restated at close-out with the forced committed-cc double-build proof (house pattern).
- **`-O` correctness law:** for every case, the `-O` build's stdout+stderr+rc are byte-identical to the plain build's, against the SAME committed goldens. A wrong `-O` rewrite is a bug, never a blessed difference.
- **Bootstrap:** `src/kiln/optk.c` and every touched file stay inside the committed cc's subset (no `static`, no `goto`, no `do/while`, no `sizeof` of types beyond the subset; `cc` built by itself must rebuild kiln byte-identically - the `--selfhost` rule). `Makefile` and `check_toolchain.py` glob their kiln lists; the ONE hand list is `Makefile.board:31`, where `optk.c` goes between `main.c` and `parse.c`.
- **Safety deviations from the cc mirror (spec Mechanism, binding):** keep ALL labels (never delete an unreferenced `kL`); directives and the `.data`/`.Ldata` image are a non-instruction kind - unmatchable, undeletable, hard barriers; every `bl`/`blx`/`bx lr`/`pop {r7, pc}` is a barrier and rewrite windows close at function boundaries; `movw #:lower16:X` + `movt #:upper16:X` are one indivisible unit; the capture diverts `oflush` itself (the 4 KB writer flushes mid-stream).
- **Board legs are owner-gated, one at a time.** Nothing in this plan runs against `/dev/ttyACM*` without the owner's go-ahead; the PC legs (`qemu-arm ./host_linux`) carry the gate weight.
- **Commits ban em dashes.** Records fold into commit messages; work notes live in `docs/NOTES-phase21.md` (create in Task 0).

**Phase-start commit:** branch `kiln-21` from main `abd207c`; the spec commit `0d986fd` is the plan's base. Freeze comparisons (emit.c diff, check.c literal multiset) compare to `0d986fd`.

## Review Focus

Each line gets a pinning leg in the owning task:

- **A rule firing across a function boundary miscompiles silently.** -> Task 2 pins a barrier unit case (two functions where a delete-able line sits right after `pop {r7, pc}` and a dead-store candidate right before a `bl`), Task 3 pins each mirrored rule's edge at a barrier.
- **The `.Ldata` image and trap-tail labels survive every pass** even with zero branch refs. -> Task 2/3 `--opt-asm` goldens on a program with an unused label, a string literal and a bounds trap.
- **`-O` output runs, not just assembles.** -> Task 3/4 `-O` A/B legs execute both binaries under qemu against the same goldens; `soup_kiln.py` grows an `-O` leg.
- **Capture fidelity:** the optimized text is the WHOLE file (mid-stream flushes captured). -> Task 1 pins a program whose `.s` exceeds 4 KB, plain vs `-O`-passthrough byte-equal.
- **Bench honesty:** `check` lines byte-equal across all four builds before any `time` is printed. -> Task 5 refuses to print a matrix on any check mismatch.

---

## Task 0: The fingerprint probe (measurement before code)

**Files:**
- Create: `tools/fingerprint_opt.py` (throwaway-styled but committed - the pass-list adjudication record)
- Create: `docs/NOTES-phase21.md` (goal / hypotheses / ruled out / next step, per AGENTS.md)
- Produce artifacts in `build/fp/` (gitignored)

**Steps:**
- [ ] Build `build/host/kiln` (`make`). Emit `.s` for the 16 ports (`kiln -S`) plus `edit.kiln`.
- [ ] `fingerprint_opt.py` reads cc's rule set from `src/compiler/opt.c` + `licm.c:510` (the peep driver) and, for each rule's match pattern (mnemonic sequences as text regexes), counts occurrences in the kiln `.s` corpus, reporting per-rule hits and the top instruction-mnemonic histogram.
- [ ] Also count: `push {rN}`/`pop {rM}` adjacency, dead `str`-then-overwrite pairs, `movw`+`cmp` shapes, `mov sp, r7`/`pop {r7, pc}` tails, unreferenced `kL` labels, `.word`/directive line share.
- [ ] Record the table in NOTES. **Adjudicate the spec's Stage A rule list against it:** rules with zero hits are dropped from the mirror (spec corrected inline, deviation noted in the close-out).

**Gate:** none beyond running clean; this task decides Task 3's content.

## Task 1: Capture plumbing + the `-O` flag (identity pass-through)

**Files:**
- Modify: `src/kiln/kiln.h` (extern `int optO;`)
- Modify: `src/kiln/main.c` (option chain before `main.c:352`; unknown-option wording untouched)
- Modify: `src/kiln/emit.c` (`oflush` diverts to a growable capture when `optO`; `emit_program` tail, when `optO`, calls the new `opt_pass()` from `optk.c` on the captured text and writes the result to the fd)
- Create: `src/kiln/optk.c` (v0: `opt_pass(char *text, int len)` returns the text unchanged; header comment states the barrier laws)
- Modify: `src/kiln/check.c` ONLY if the literal-multiset gate forces it (it should not: `-O` is main.c-only per the builder check)
- Modify: `Makefile.board:31` (insert `optk.c` between `main.c` and `parse.c`)
- Tests: `src/kiln/tests/opt_pass_through.kiln` (a >4 KB `.s` program) + goldened `--opt-asm` case wiring in `tools/check_kiln.py` (`-O` leg: compile with `--opt-asm` mode = `kiln -O -S`, golden under `tests/kiln/golden/`)

**Gate:** `check_kiln.py --pc`, `check_ports --pc`, `check_edit.py --pc`, `check_libs`, `make check`, `check_ref.py` all green with UNMOVED baselines; the identity pass-through golden shows `kiln -O -S` == `kiln -S` bytes; kiln.bin/editk.bin shas unmoved (rebuild via committed cc, `cmp`).

## Task 2: The line-array builder (kinds, barriers, labels)

**Files:**
- Modify: `src/kiln/optk.c` - parse captured text into `lkind`/`ltext`/`lpool` + `llab`/`lcond` (cc-shaped): kinds L_INS (recognized mnemonic), L_LAB (`kL%d:` and named function labels), L_DIR (any `.directive`), L_DAT (lines under `.data`/`.Ldata`), L_BAR (barrier instructions: `bl`, `blx`, `bx lr`, `pop {r7, pc}`) and the window boundaries at `.global`+NAME: labels; `kL` text<->int decode for branch targets.
- Tests: goldened `--opt-asm` identity cases (builder + identity pass must still be byte-exact re-emission: a round-trip pin) on the Task 1 program plus a two-function program with an unused `kL`, a literal, a bounds trap, and a delete-able line right after `pop {r7, pc}` (cross-boundary poison pin).

**Gate:** as Task 1 + the round-trip pins. Reviewer focus: classification completeness against emit.c's actual emitted line shapes (grep every `oput("\t..."` mnemonic family in emit.c and audit the classifier covers or barriers each).

## Task 3: Stage A - the mirrored peep rules

**Files:**
- Modify: `src/kiln/optk.c` - the driver loop (cc `licm.c:510` shape: rounds until no change) + the rules SURVIVING Task 0's fingerprint, mirrored from `opt.c` (`peep_push`, `peep_tor1`, `peep_r1fr`, dead-store deletion via a `dead()` mirror with the same call rule `reg <= 3 || reg == 12` dies at a call; unknown mnemonics default to opkind-4 barrier).
- Tests: per-rule goldened `--opt-asm` cases (a small program that triggers each rule, plus its barrier edge: rule must NOT fire across `bl`/function end/at `.Ldata`); `check_ports.py` grows the `-O` A/B leg (compile the port from `src/kiln/apps/` with `build/host/kiln -O`, stage the third binary per case - `--asm`-leg plumbing pattern - run under qemu vs the SAME goldens).

**Gate:** all Task-1 gates + `check_ports --pc` with `-O` legs green for all 16 ports + `san_kiln.sh` and `soup_kiln.py` with `-O` legs, 0 hits. Record the before/after `.s` byte-size table for the 16 ports (stage-A win, per app) in NOTES.

## Task 4: Stage B - trimframe mirror

**Files:**
- Modify: `src/kiln/optk.c` - the frame trim keyed on kiln's real shapes (`emit.c:2537-2540` prologue: `push {r7, lr}` / `mov r7, sp` / `imm2` pair / `sub.w sp, sp, r1`; tail `mov sp, r7` / `pop {r7, pc}`): shrink `sub.w` to `sub sp, #sz` (sz <= 508) or drop the frame when nothing reads r7-offset slots; the struct/buf hidden-slot park (`emit.c:2541-2546`) disables the trim for that function.
- Tests: goldened `--opt-asm` cases (a zero-local fn, a small-frame fn, a `-> buf` fn where the trim must NOT fire).

**Gate:** all Task-3 gates + updated per-app size table (stage A+B) in NOTES.

## Task 5: The kbench harness

**Files:**
- Create: `tests/kbench/NAME.c` + `NAME.kiln` twins x 5 (wordfreq, linecount, hexfmt, checksum, argwalk) - each prints `check <sum>` and `time <ms>` (bench.py contract: `startswith('check')`, `re.match(r'time (-?\d+)')`), kiln twins use the `millis` builtin; workloads are port-shaped (string walks, byte loops, argv+strcmp), fixtures under `tests/kbench/fixtures/` (a committed text file, sized so board runs stay < 30 s/leg).
- Create: `tools/bench_kiln.py` (`--pc|--board`, `--only NAME`, `--quick`): builds cc plain/-O (gcc -O0 native ref for check parity like bench.py) and kiln plain/-O; refuses the table on any check mismatch; prints rows x (cc plain, cc -O, kiln plain, kiln -O) ms and bytes.
- Modify: `Makefile` only if the fixtures need a build rule (prefer not).

**Gate:** `bench_kiln.py --pc` green end to end; numbers recorded in NOTES (qemu numbers are recorded, the report uses the board ones - board leg runs at close-out with the owner's go-ahead).

## Task 6: The census (19 unported tools)

**Files:**
- Create: `docs/kiln-census.md` - per tool: LOC, constructs used, classification (`language` / `libc` / `syscall` / `none`), and the one-line reason. Verified by grep PLUS a compile probe where cheap (write the smallest kiln shape that would carry the tool's core construct and compile it with `build/host/kiln -S`).
- Method note in the doc: `src/userland/` minus the 17 twins; blink/telnetd/wifi/reboot are kernel-surface-heavy, sh/make are the big two.

**Gate:** every row has a file:line or a compiled-probe citation - no opinions.

## Task 7: Close-out - the ladder report

**Files:**
- Create: `docs/kiln-ladder.md` - stage A/B size tables, the kbench matrix (board numbers once run, PC numbers in the interim), the census link, and the verdict: peephole-able noise vs emitter style vs language wall; the named follow-ups (`promote` mirror first, per the corrected spec) with the numbers that justify or kill each.
- Modify: `docs/HANDOVER.md` (the phase record: baselines, freezes, gates, the honest tail, PARKED list carried: `check_ports --asm` raw-archive upgrade, `emit.c:2760` `!libmode` gate, transport flush-before-handshake, `edit.kiln` libt2 migration - plus anything this phase parks).
- Modify: `README.md` (the kiln section learns `kiln -O`, one short paragraph - flag-off is the default and stays the contract).

**Gate:** full green matrix at the head, `git status` clean, branch merge-ready; board legs (`--selfhost` with optk.c in Makefile.board, `check_ports --board` incl `-O` legs, `bench_kiln.py --board`) run ONE AT A TIME only with the owner's go-ahead, receipted into the HANDOVER record before merge; merge needs the owner's word.
