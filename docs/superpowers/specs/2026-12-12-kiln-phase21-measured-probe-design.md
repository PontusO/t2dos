# Kiln phase 21 - the measured probe: `kiln -O` and the C-replacement ladder in numbers

## Intent and the why

The owner opened a new direction (this session, verbatim intent): "just for fun...
explore what can be done and where the bottlenecks appear. I want to know how far we
can take kiln, can it be a viable replacement for C!? If we get there we might even
replace C completely for this system as a development platform."

Asked where the fun ceiling sits, the owner picked **measure first**: build the
optimizer as the probe, bench the existing ports against their C twins, census the
unported tools - and let the numbers, not vibes, choose the next rung. Approach A
was chosen over sharing one optimizer with cc (bootstrap risk, and it would fuse two
numbers that must stay independent) and over emitter-style surgery (approach C),
which is named here as the follow-up a rung the census may or may not point at.

The ladder, counted at this head (2026-12-12):

| Rung | Now | The question it answers |
|---|---|---|
| 1. App ports | 17 ports, 2,377 lines of kiln (`src/kiln/apps/`: the sixteen `NAMEk` ports, 1,631 lines, plus `edit.kiln`, 746) | how close is a port to its C twin in speed and size, plain and `-O`? |
| 2. The other 19 C tools (2,623 lines of the 36 files / 3,598) | C only | what does each one need that kiln does not have - libc, syscalls, language, or nothing? |
| 3. The toolchain itself (cc ~7.5k lines, as, ld, binutils) | C, self-hosting through cc's subset | can kiln EXPRESS a 5k-line assembler - `switch`, float, pointer walks? |
| 4. The kernel | C++ on Arduino | out of scope by ruling. |

The libc appetite of all 36 tools, word-boundary grepped: `printf` 316, `strcmp` 73,
`strlen` 47, `sprintf` 35, `strchr` 21, `atoi` 19, `free` 11, `malloc` 8, `memcpy` 6,
`memset` 2. What exists on the kiln side is thin: the prelude exports `print`,
`append_int`, `put_int`, `put_chunk`; `libt2.a` (phase 20) adds the argv walk, int
digits/padding and one record-print helper; kiln's builtins have no printf and no
string functions at all - so the printf-family and strcmp/strlen/strchr/atoi/malloc
are absent everywhere, and the census's `libc` category is a real wall, not a low
one. cc's `-O` machinery is `opt.c` 437 + `licm.c` 548 + `regs.c` 1,137 lines of
line-array peephole over its own output; kiln's emitter writes the SAME assembly
dialect through the same kind of buffered writer (`emit.c:15` `obuf/opos/ofd`), so
every cc rule is same-dialect prior art, readable as a spec.

## Goals

### 1. `kiln -O` - a post-pass over the emitted assembly

- `main.c`'s option loop (the chain at `main.c:328`) learns `-O`: sets a flag, takes
  no argument, and rides before the unknown-option refusal at `main.c:352` - one
  `else if`, and nothing else: the builder check verified there is no driver-flag
  table anywhere (check.c's "legal face" at 3640 is about what symbols a `-c`
  library member may reference; `needsargs` is the argc/arg naming gate). A `-O`
  flag is purely a main.c matter. It works with `-S` (so the optimized `.s` is
  inspectable and goldens can pin it), with `-c` and with a link.
- A new source `src/kiln/optk.c`, written inside cc's own subset (kiln is built by
  the committed cc, so bootstrap applies - the same law as every `src/kiln/*.c`).
- Mechanism: when the flag is on, emission is captured in memory and optimized
  before a byte reaches the fd. The builder check fixed the inventory this has to
  respect:
  - the 4 KB writer flushes MID-STREAM (`emit.c:36-37`), so `-O` diverts `oflush`
    itself into a growable malloc-and-copy buffer (kiln has no realloc and no
    growable-text machinery - the AST arena is the precedent), not just the final
    call at `emit.c:2780`;
  - the captured text is indexed into a line array (`lkind`/`ltext`/`lpool`, the cc
    `opt.c` shape). Kiln emits labels only as `kL%d` TEXT (`labn`, `emit.c:16`) -
    the builder parses `kL` labels and branch targets back to integers, real work
    the first draft glossed over;
  - **directives and data are a line kind of their own** - `.syntax`, `.text`,
    `.data`, `.Ldata:` and its `.word`/image lines are never instructions: no rule
    matches them, nothing deletes them, and they act as hard barriers;
  - **every call and return is a barrier** (`bl`, `blx rX`, the `blx r8` tool-shape,
    `bx lr`, `pop {r7, pc}`) and each function's lines form a closed window:
    cc gets this for free from per-function arrays, and a whole-file pass without
    barriers could rewrite across a function boundary and miscompile;
  - **labels are KEPT, even unreferenced ones** - a deliberate deviation from the
    mirror (cc's peep deletes `L_LAB` lines with `labref == 0`, `licm.c:522`):
    kiln's `.globl`/`main` entry face and the trap-tail labels must survive, and
    keeping every label is the cheap sound rule;
  - **`movw #:lower16:X` / `movt #:upper16:X` pairs are one unit** resolved by ld
    (`emit.c:52-53, 72-73`): no rule may fold or delete one half; kiln has no
    PC-relative literal pools, so line deletion cannot shift pool distances - a
    real simplification over cc.
  Then the optimized text is written to the fd. Flag off, `emit_program` is
  untouched code: the byte-frozen face stays byte-frozen.
- Passes arrive in two stages, each with its own before/after table (the phase rule
  "you can tell which fix mattered" - land one stage at a time, measure each):
  - **Stage A**: cc's core `peep()` rule set mirrored - dead stores, `push {r0}` /
    `pop {r1}` to `mov`, the `movw`/`cmp` folds (`peep_push`, `peep_tor1`,
    `peep_r1fr` and friends, `opt.c:221+`).
  - **Stage B**: `trimframe`'s unused-frame-slot shrink, mirroring cc's frame trim
    (`regs.c:932`). The mirror keys on kiln's real shapes, which the builder check
    pinned: prologue `push {r7, lr}` / `mov r7, sp` / `imm2` pair / `sub.w sp, sp,
    r1` (`emit.c:2537-2540`), tail `mov sp, r7` / `pop {r7, pc}` (`emit.c:2553`).
- `promote` and `licm` are named NOT in this phase, and the builder check corrected
  why: `promote` is cc's **locals-in-registers allocator** (up to 5 word
  locals/params into r4-r6/r10/r11, `regs.c:1-15, 1041` - floats into s16-s31 is
  only its secondary face), so it is precisely the port-shaped win - but it
  rewrites r7-slot traffic into register traffic, which is emitter-side ownership
  work, not a peephole over finished text. It is the named lead candidate for the
  follow-up, with the bench table deciding how big the pot is. `licm` is the
  biggest pass for the least expected port-side win.
- **The fingerprint probe runs BEFORE the code** (the builder-check culture): a
  scripted count of which cc rule patterns actually occur in the ports' current
  `.s` output, and at what frequency (the peep driver loop itself lives in
  `licm.c:510`, worth reading as the whole mirror's skeleton). If a rule never
  fires on kiln's dialect it is
  not mirrored, and the spec's pass list is corrected inline before implementation -
  the design predicts, measurement adjudicates.
- Correctness contract: for every case in every suite, the `-O` build's stdout,
  stderr and exit code are byte-identical to the plain build's. The goldens do not
  move. `check_ports` grows an `-O` A/B leg per case: the harness runs COMMITTED
  `root/bin/*.bin` for the existing legs (verified), so the new leg compiles
  `src/kiln/apps/PORT.kiln` with the PC build `build/host/kiln -O` at run time and
  stages it as a third binary into the case's fresh root - the `--asm`/`--bless-asm`
  legs already shell out to `build/host/kiln`, and `--port X` already proves the
  one-case-set/many-binaries shape against the same C goldens. New goldened `-S`
  cases pin the optimizer's own output on a small program, blessed from the `-O`
  binary at bless time like every other golden.
- `kiln.bin` and `editk.bin` are built PLAIN (the flag is never used for them).
  `kiln.bin` is the compiler's own binary, so its sha MOVES when kiln's source
  changes (builder-check correction to this spec's first draft): the house law is
  the forced committed-cc double build proving byte determinism, and the phase
  restates the baseline at close-out. `editk.bin` (`227f09f8...`/37865) is a PORT
  and must not move. For `--selfhost`'s seven-tool list the builder check found only
  ONE list to edit: `Makefile:61` (`KILN_SRC = $(sort $(wildcard ...))`) and
  `check_toolchain.py:536` (`sorted(glob(...))`) pick a new file up free;
  `Makefile.board:31` is the single hand-written list, and `optk.c` lands between
  `main.c` and `parse.c` there.
- Compile-time honesty: `-O` must not make the on-card compile unusably slower; the
  selfhost leg times kiln plain vs kiln `-O`-ing-itself as a datapoint, not a gate.

### 2. The ladder harness - `tests/kbench/` and `tools/bench_kiln.py`

Program-owned timing is the house pattern (`tests/bench/crc.c`: `millis()` around the
work, `check <sum>` + `time <ms>` lines; `bench.py` parses them), and kiln already
has `millis` as a builtin - so each benchmark is a TWIN pair, `NAME.c` + `NAME.kiln`,
the same algorithm, and:

- the C twin is built by cc plain AND `-O` (the maturity yardstick, exactly the
  `-O`-law culture), the kiln twin plain and `-O` (the probe);
- the `check` lines must be byte-equal across all four builds (correctness before
  any speed claim), the `time` lines collected per build;
- `--pc` (qemu, fast iteration) and `--board` (the number that counts) like bench.py.

Workloads are port-like applications, not microkernels: word-frequency counting (the
`grep`/`wc` string wall), line and word counting over a fixture file, hex formatting
(the `hexdump` shape, `sprintf` appetite), a byte-checksum loop (the `edit.c` buffer
work), and argv-walk + string compare (the `argz` shape, `strcmp`/`atoi` heavy).
Each twin prints one `size <bytes>` line too, or the harness reads the file sizes -
plan detail; the table must carry bytes per build.

`tools/bench_kiln.py` (own tool; `bench.py` stays the cc-bench it is): builds the
matrix, runs the legs, prints ONE table - rows = twins, columns = cc plain / cc -O /
kiln plain / kiln -O, ms and bytes - and writes nothing until it is green.

### 3. The language-gap census

A table over the 19 unported C tools (`src/userland/` minus the 17 twins the ports
cover): per
tool, LOC, and a classification per construct it uses that kiln or libt2 cannot
serve today - `language` (the cc-subset facts both share, or a kiln law like no
`goto`), `libc` (a function no libt2 member has), `syscall` (a surface kiln has not
exported), or `none` (portable this week). The census is grepped and compiled-probe
verified (try to compile each tool's shape in kiln where cheap), not opinion. It
names the cheapest next 5 ports and where rung 3's wall actually is.

### 4. The report

`docs/kiln-ladder.md`: the stage-A and stage-B tables, the bench matrix (board
numbers), the census, and a closing verdict - which rung the bottlenecks say is next
(peephole-able noise vs the emitter's style vs a real language gap). This document
is the phase's deliverable; the optimizer is the instrument.

## Non-goals

- No change to cc, `as`, `ld`, the kernel or the syscalls.
- No `promote`/`licm` mirror (named follow-ups), no emitter-style surgery (approach
  C, the named follow-up phase), no new ports (the census names them, this phase
  does not write them).
- No `-O` on the selfhost or rootfs build paths: every committed binary is built
  plain this phase.
- The `edit.kiln` libt2 migration and the phase-20 parked list stay parked.

## Freeze list and gates

- Flag-off emission is byte-frozen: `make check`, `check_kiln.py --pc` (goldens
  unmoved, `--bless` adds nothing), `check_edit.py --pc`, `check_ports --pc` all
  green with the existing baselines intact; `check_ref.py` identical: 38, different:
  0 (cc untouched).
- The `-O` A/B legs are the new permanent surface: every ports case runs its port
  twice (plain, `-O`) and must answer the same bytes.
- `san_kiln.sh` and `soup_kiln.py` grow `-O` legs (the optimizer is new C code in
  the compiler and must survive the soup).
- Board legs at the head, one at a time, owner-gated as always: `--selfhost` seven
  tools IDENTICAL (with `optk.c` in the list), `check_ports --board` with the `-O`
  legs, `bench_kiln.py --board`.
- New selfhost baseline only if kiln.bin moves (it should not); if it moves, the
  double-build byte identity and the HANDOVER record follow the house pattern.
