# Kiln phase 36: the shifted index, and a phase 27 bug

Branch `kiln-36`. Two things: a small rule that folds the index shift of an
int array access into the load or store, and a fix for a wrong-code bug in
the pointer-stepping pass (rule 19, phase 27) that the new test case turned
up.

## The bug (fixed)

`b27_cls` in `emit.c` sorts an index tree against the loop counter `i`:
0 for "does not change", 1 for "moves with `i`". For a minus it added the
two sides, so `c - i` came out as 1, "moves with `i`". It moves against it.
The stepped pointer then walked the wrong way:

```
while (k >= 0) { t[k] = t[7 - k] + 1; k = k - 1; }
```

Under `-O` both pointers stepped by -4 a trip, where the one for `t[7 - k]`
has to step by +4. Plain and `-Os` were right (rule 19 is speed face only).
The values read were still inside the array here, so no trap, just wrong
numbers: the case printed `2` where `21` is right.

Fix: the loop counter on the right side of a minus is refused
(`if (t->val == TMinus) return b ? -1 : a;`). Such a loop keeps its plain
indexed accesses.

No shipped app and no existing case had the shape: the fix moved no golden
and no rule 19 fixture. The bug has been there since phase 27.

## What went in

1. `src/assembler/as.c`: the memory operand takes `[rn, rm, lsl #0..3]` for
   `ldr ldrb ldrh ldrsb ldrsh str strb strh` (the 32-bit register form with
   imm2). A written shift keeps the wide form, `lsl #0` too, as GNU as does.
   Two new error lines: `shift out of range`, `lsl expected`.
2. `src/binutils/objdump.c`: `dec_ldst` prints the shift.
3. `src/kiln/optk.c`, rule 38 `fin_shift`, both `-O` faces:

   ```
   lsl r0, r4, #2 ; ldr r2, [r0, r1]   ->   ldr r2, [r1, r4, lsl #2]
   ```

   `lsl rA, rB, #S` (S 1 to 3) right in front of a load or store through
   `[rA, rC]` or `[rC, rA]`, when rA is not read again (a load into rA
   itself ends it anyway). Not inside an IT block, registers r0 to r12.
   One instruction less, never more bytes (4 for 2+2 or 4+2).
4. Rule 38 runs after the relay pass and before the loop turn. The rules
   before it match `[rX, rY]` by its exact text, and the relay (rule 36)
   first has to take the index copy away (`mov r1, r4` in front of a bounds
   check), or the fold reads the copy.
5. `xdead` now follows a relay branch (`relay_of`): a `bCC.w kLrN` line
   reads the relay's source register, writes its target, then goes on at
   the trap. Before, such a branch answered "alive" for everything, which
   kept rule 38 from firing inside any loop with a relayed check. The relay
   tables moved up in the file for this.

## Results

Fold count over the 17 apps, 5 twins and the three newest cases: 56 sites
at `-O`, 63 at `-Os`. Int array accesses are rare in this code (byte
accesses outnumber them about ten to one), so the gain is small:

- linked apps, 17 summed: `-O` 154321 to 154263 B (-58), `-Os` 153039 to
  152989 B (-50)
- twin code at `-O`: 14876 to 14820 B

Board, `bench_kiln.py --board`:

```
             cc ms  cc-O ms  kiln ms   k-O ms     cc B   cc-O B   kiln B    k-O B
argwalk      15018     5661    15941     5791     2318     1192     5262     2668
checksum     26016    14654    28240    12739      764      430     4470     2532
hexfmt       16464     8049    18104     8080     1826     1016     6146     3296
linecount    20440    10769    21611     7228     1186      646     4982     2748
wordfreq     15811     6113    17028     5511     2058      984     6698     3576
total        93749    45246   100924    39349     8152     4268    27558    14820
kiln/cc 1.08x  kiln-O/cc-O 0.87x  kiln-O/cc 0.42x
```

Speed is level with phase 35 (39337 to 39349 ms): argwalk 14 ms faster,
wordfreq 28 ms slower, the rest unmoved. The twins' hot loops walk bytes,
so there was little for the rule to take. No speed claim for this phase.

Cost: `root/bin/kiln.bin` 352013 to 355317 B (+3304).

`check_toolchain.py --selfhost`: seven tools IDENTICAL, kiln.bin 355317 B
(sha256 `48430023bd5f49c2`), rebuilt on the board in 221.6 s.

`check_ports.py --board --opt`: 176 of 178 A/B cases ok on the full run.
The two failures, `grep/nul-dollar` and `mv/missing-src`, are the same
fault as phase 35's `grep/dot-case`, and this time the cause showed: for
the 0-byte fixture `empty.txt` the board answers `ok, 0 bytes`, and that
answer sometimes comes split over two serial reads (`o`, then
`k, 0 bytes`). `tools/board.py` `put` looked at each read on its own and
called it a failure. It now looks at both together. With that
fix a rerun of the grep and mv cases passed all 40 and all 8. The full 178
were not run a second time.

## Checks

PC: `make check` (the new `as` forms in `tests/asm/core.s` against GNU as
and GNU objdump, two new error cases), `check_kiln.py --pc` 516 (new case
`shift36`: int array loads and stores through the shifted form, the
`t[7 - k]` loop of the bug above, and an out-of-bounds read that must still
trap with the right index), `--opt-asm`, `--bump27` 14, `--asan` 6,
`check_edit.py --pc`, `check_libs.py --pc`, `check_ports.py --pc --opt`
(only the four old `ls` failures, on each face), plain against `-O` on all
cases (244 agree). 50 app, twin and test files at `-O` and `-Os` assemble
to the same bytes with `build/host/as` and GNU as.

Moved with it: 45 `-O` goldens and 3 rule 19 fixtures (`bump_scan4` and
`trap_wrap`: a pinned store took the shifted form; `bump_twoarr`: an index
copy in front of a relayed check went, now that `xdead` reads relays).

Also done at the start of this round: the full `check_ports.py --board
--opt` on the phase 35 build, 178 of 178 (the one-off `grep/dot-case` copy
failure of phase 35 did not come back). `check_edit.py --board` was not run
then: it needs telnet and the board was not on WiFi.

Run after the merge, 2026-12-31, once the board was rebooted back onto
FarmNet (192.168.1.150): `ok: 16 case(s)`, zero fails, and not one case
needed the harness's retry-before-a-divergence. That matters more than usual
on this round: every case stages its data through `board.py` `put`, so this is
the first real exercise of the split-answer fix in (5), which the round itself
had hit twice.

## Still open

- Work that does not change inside a loop is redone every turn. Needs a
  loop pass.
- Rule 37 only knows constant limits.
- Rule 19 could take `c - i` properly, with a negative stride, instead of
  refusing it.
- `kiln.bin` keeps growing (355317 B); the two-executable split is not
  started.
