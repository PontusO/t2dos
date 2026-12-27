# Kiln phase 33: size work on the `-O` and `-Os` output

Branch `kiln-33`. Goal: make kiln programs smaller. Phase 30 left `-Os`
larger than `-O`, and small kiln programs about 4.5 times the size of their
`cc -O` twins.

## Where the bytes were (measured first)

The checksum twin at `-O` was 3344 B of code against 430 B for `cc -O`:

- prelude code every program that prints gets: `print` 146 B, `append_int`
  586 B, `put_int` 172 B, together about 900 B;
- library members (`argz` and what it pulls in): about 1 KB;
- `main`: 1366 B for 35 lines of source.

Inside `main`, and across the 17 apps, the repeated costs were:

- the stack dance around every kernel call (553 sites in the apps, 16 B each);
- every branch spelled `.w`, 4 B, where most reach with 2 B;
- `movw rX, #n` (4 B) for small constants where `movs` (2 B) does;
- `addw rX, r9, #N` then a load or store through `[rX]`.

Still there, not touched in this phase: 1949 `push {r0}` lines in the apps
(the expression stack) and the 900 B of prelude code.

## What changed

All in `src/kiln/optk.c` unless said. Plain output is unchanged.

1. **Promote on both faces.** `in_speed_set` is empty again: reattr, promote
   and the harvest folds (13 to 16) now run under `-Os` too, and `emit.c`
   writes the `@prom` channel on both faces. They were speed-only since
   phase 23, but they shrink the code. What still separates `-O` from `-Os`:
   rule 19 (the `b27` cursors in `emit.c`) and the loop turn (30).
2. **Rule 31, `tidy_r9`** (tidy sweep): `addw rX, r9, #N` then
   `ldr/str/ldrb/strb rY, [rX]` becomes the direct `[r9, #N]` access, for any
   scratch register, when rX is the loaded register or is dead after. Rule 8
   only knew r0 and stopped at labels.
3. **Rule 32, the shared kernel-call helper** (`fin_stub` in `fin_pass`):
   the five lines before `blx r8` and the two after move into one helper per
   file, `kLsys`, placed in front of the `.data` line. A site keeps its
   argument lines and does `bl kLsys`. 16 B off a site, 18 B for the helper.
4. **Rule 33, `fin_movs`:** `movw rX, #n` with rX in r0 to r7, n up to 255
   and the flags dead after becomes `movs rX, #n`. Not next to a `movt`, not
   inside an IT block. The loop turn now also accepts a `movs` lead line.
5. **Rule 34, `fin_narrow`:** every `bCC.w kLn` loses its `.w` in the
   finished text. The assembler picks the 2 B branch where the target is in
   reach and grows the others (`as.c`, the same way GNU as does).

`fin_pass` runs after the tidy sweep and before the loop turn; `fin_narrow`
runs on the finished text because the loop turn splices lines no line table
knows.

Rule firings over the 17 apps at `-O`: 31: 513, 32: 553, 33: about 2300
`movs` lines in the output, 34: 5528 branches without `.w`.

## Results (PC)

| | before | after |
|---|---|---|
| apps, linked code, `-O` | 97624 B | 79188 B (-18.9%) |
| apps, linked code, `-Os` | 101918 B | 78054 B (-23.4%) |
| apps, assembly text, `-O` | 490674 B | 435562 B |
| apps, assembly text, `-Os` | 499849 B | 428712 B |
| twins, code, `-O` | 19338 B | 14860 B |

`-Os` is now the smaller face again. Speed on qemu is unchanged within
noise (`kiln -O` over `cc -O` 1.07x, was 1.06x): the helper adds a call and
return to each kernel call, nothing in a hot loop.

`kiln.bin` itself: 337465 B to 341693 B.

## Checks

PC: `make` (kiln.bin builds with cc), `make check` 14, `check_kiln.py --pc`
513, `--opt-asm` (17 apps, 202 goldens, 24 opt cases), `--bump27` 14,
`--asan` 6, `check_edit.py --pc` 14, `check_libs.py --pc` 12,
`bench_kiln.py --pc` digests equal. Every case built plain, `-O` and `-Os`
and compared (241 agree, plus the known false `promcall` link error).
`check_ports.py --pc --opt`: 448 cases, the same four `ls` cases fail as
before this work.

Narrow branches against GNU as: all 17 apps and 5 twins, `-O` and `-Os` (44
files, outside calls given dummy targets, `.global` lines removed so GNU as
resolves local calls), assemble to the same text bytes with `build/host/as`
and `arm-none-eabi-as`.

Board (one run each, ms and code bytes):

```
             cc ms  cc-O ms  kiln ms   k-O ms     cc B   cc-O B   kiln B    k-O B
argwalk      15087     5700    16075     6649     2318     1192     5262     2708
checksum     26023    14652    28242    12739      764      430     4470     2520
hexfmt       16463     8048    18102     8660     1826     1016     6146     3312
linecount    20439    10769    21610     7400     1186      646     4982     2740
wordfreq     15809     6111    17028     5699     2058      984     6698     3580
total        93821    45280   101057    41147     8152     4268    27558    14860
kiln/cc 1.08x  kiln-O/cc-O 0.91x  kiln-O/cc 0.44x
```

`kiln -O` total 42873 to 41147 ms, 0.95x to 0.91x of `cc -O`; digests equal
across all builds. argwalk is now 1.17x (was 1.24x) and hexfmt 1.08x, the two
still behind. `check_ports.py --board --opt`: 178 A/B cases ok, 50 skipped.
`check_toolchain.py --selfhost`: seven tools IDENTICAL, kiln.bin 341693 B
(sha256 `6cdbc2aecbb71c4d`), rebuilt on the board in 208.4 s.

## What had to move with it

- All `-O` goldens (`tests/kiln/golden-opt/`, `tests/ports/optasm/`) and the
  14 rule 19 fixtures (`tests/kiln/bump27/*.expect`), re-pinned.
- `tools/check_kiln.py`: the branch matchers accept the spelling without
  `.w`; the prom fixture check now wants the `@prom` trace under `-Os` too
  (it used to refuse it).
- `tests/kiln/optcases/tiny.kiln`: was the one `## opt: plain` case ("`-O`
  answers the plain bytes when no rule fires"). Every program has a kernel
  call for rule 32 to take, so no such program exists any more; the case now
  pins its blessed `-O` bytes like the others.

## Not done

- The expression stack (`push {r0}` around every operand) and the prelude's
  900 B are the next size targets.
- argwalk (1.24x) and hexfmt (1.08x) against `cc -O`: not looked at yet.
- Widening rule 19, compound base pointers as promote candidates.
- `check_edit.py --board` and `check_ref.py` were not run.

## Tried and dropped: deleting unused labels

About 38% of the `kL` labels in the `-O` output have no branch to them (1853
of 4913 over the apps). A pass that deleted them before the tidy sweep, so
the rules could read across, gained 2 B on the twins and nothing on speed:
the rules do not stop at those labels in any shape that matters. Not kept;
law 1 (all labels stay) stands.

## Next for speed (argwalk 1.17x, hexfmt 1.08x on the board)

Read from the argwalk inner loop (23 instructions per turn against about 8
for `cc -O`):

- A promoted index is copied to `r0` before every use (`mov r0, r5; cmp r0,
  #6; ... lsl r0, r0, #2`). Using the register directly saves 2 to 3
  instructions per turn.
- `fb[m]` reloads the buf's length and data pointer on every turn (`addw r1,
  r9, #N; ldr r2, [r1]; ... ldr r3, [r1, #8]`). Rule 31 does not fire because
  `r1` is read twice; letting it take both reads saves one more.
- `toff[k]` and its bounds check sit inside the `m` loop though `k` does not
  change there: six instructions that could move out of the loop.
- The pool (five registers) is full in `main`, so `i`, `n`, `p` and the three
  table pointers live on the stack.

