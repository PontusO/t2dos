# Kiln phase 34: the index copies in front of bounds checks

Branch `kiln-34`, on top of phase 33. Goal: close the speed gap of the two
twins still behind `cc -O` on the board (argwalk 1.17x, hexfmt 1.08x).

## What the argwalk inner loop looked like

23 instructions a turn against about 8 for `cc -O`. Three things stood out:

- A register index was copied to `r0` before every bounds check
  (`mov r0, r5 ; cmp r0, #6 ; bhs trap ; ... lsl r0, r0, #2`). Rule 22 (the
  copy rule) refused these because the trap block reads `r0`: it prints the
  failing index.
- `fb[m]` built the buf's address and read two words through it
  (`addw r1, r9, #N ; ldr r2, [r1] ; ... ; ldr r3, [r1, #8]`). Rule 31 only
  takes an address that is read once.
- `toff[k]` and its bounds check are redone on every turn of the `m` loop
  though `k` does not change there. Not touched in this phase.

## What went in (all in `optk.c`)

**Rule 36, the relay (`-O` only).** When the copy rule meets a bounds check
whose trap reads the copy, the check now branches to a relay,
`kLrN: mov r0, r5 ; b trap`, and the hot path reads `r5` direct. The relays
of a function are set down after its last line (in front of the next
function's `.global` line or the `.data` line). One relay serves every check
with the same trap and the same pair of registers. It is `tidy_copy` itself
with `relay_on` set, run once more by `relay_pass` after the size pass and
before the loop turn. A relayed branch names `kLrN`, a named label with no
line of its own (`llab` -1), so later walks answer "unknown" for it; only the
loop turn reads branches after that, and it refuses a label it cannot find.
It costs a few bytes a relay, so `-Os` leaves it alone.

**Rule 35, an `r9` address read more than once (`-O` only).** `addw rX, r9,
#N` followed by up to four loads or stores through `[rX]` or `[rX, #K]`
becomes direct `[r9, #N+K]` accesses. The walk passes bounds checks whose
trap does not read `rX` and labels nobody branches to. On the size face it
was no gain with two accesses and a loss with three (the wide `[r9, #N]`
forms), so it is `-O` only.

## Results

argwalk inner loop: 23 to 20 instructions a turn.

PC (qemu): `kiln -O` against `cc -O` 1.07x to 1.04x, digests equal.
Linked code of the 17 apps: `-O` 74100 to 74202 B (+102 B for the relays),
`-Os` 72964 B unchanged. (These totals link every app with `-lt2o`; the
phase 33 notes counted another way, so compare only within one phase.)

Board (one run each, ms and code bytes):

```
             cc ms  cc-O ms  kiln ms   k-O ms     cc B   cc-O B   kiln B    k-O B
argwalk      15017     5660    15941     6418     2318     1192     5262     2712
checksum     26012    14652    28241    12739      764      430     4470     2532
hexfmt       16462     8046    18103     8084     1826     1016     6146     3300
linecount    20437    10768    21612     7228     1186      646     4982     2748
wordfreq     15812     6112    17029     5482     2058      984     6698     3588
total        93740    45238   100926    39951     8152     4268    27558    14880
kiln/cc 1.08x  kiln-O/cc-O 0.88x  kiln-O/cc 0.43x
```

`kiln -O` total 41147 to 39951 ms, 0.91x to 0.88x of `cc -O`; digests equal.
argwalk 1.17x to 1.13x, hexfmt 1.08x to 1.00x: argwalk is the one twin
still behind. `check_ports.py --board --opt`: 178 A/B cases ok, 50 skipped.
`check_toolchain.py --selfhost`: seven tools IDENTICAL, kiln.bin 348597 B
(sha256 `15e09eeb0639f239`), rebuilt on the board in 213.3 s.

## Checks

PC: `make check`, `check_kiln.py --pc` 514 (new case `relay34`: a buf read
by a register index, then a register index run off the end of an array, so
the trap is reached through a relay and must print the right index),
`--opt-asm`, `--bump27` 14, `--asan` 6, `check_edit.py --pc`,
`check_libs.py --pc`, `check_ports.py --pc --opt` (only the four old `ls`
failures), plain against `-O` on all cases (241 agree). All 48 app, twin and
trap fixture files at `-O` and `-Os` assemble to the same bytes with
`build/host/as` and GNU as.

Moved with it: all `-O` goldens, the 14 rule 19 fixtures (the pinned lines
now read `cmp r5, #6` and the like), new golden
`tests/kiln/golden-opt/preludestatics.os.s` (its `-O` and `-Os` output
differ now).

## Still open

- `toff[k]` style work that does not change inside a loop is redone every
  turn. Moving it out needs a real loop pass, not a peephole.
- `lsl r0, r5, #2 ; ldr r1, [r0, r1]` could be one load with a shifted
  index, but `build/host/as` does not take `[r1, r5, lsl #2]` today
  ("missing ]"), so that needs an assembler change first.
- The pool of five registers is full in argwalk's `main`; the outer loop
  variables and the table pointers stay on the stack.
