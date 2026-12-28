# Kiln phase 35: finishing argwalk

Branch `kiln-35`, on top of phase 34. Goal: argwalk was the one twin still
behind `cc -O` on the board (1.13x after phase 34).

## Where the time went

Counting instructions per pass over the argv list (69 bytes of words, 7 of
the 12 words start with `-`):

- `arg(i, fb)`: the scan for the NUL ran 7 instructions with two taken
  branches a byte (`cmp ; blo at ; at: ldrb ; cmp ; beq ; add ; b scan`).
- The `k` loop over the six option slots was not turned (rule 30 refused
  it) and still made two bounds checks a turn against the constant 6, the
  same constant the loop counts to.
- The `m` loop repeats work that does not change inside it. Not touched.

## What went in

**The `arg()` scan, `emit.c` (the `-O` variant only, same size).** The
below-cap scan now falls through and the at-cap block sits after the jump
back. That makes the scan a plain loop, so the loop turn takes it under
`-O`: `ldrb ; cmp ; beq ; add ; cmp ; blo`, one taken branch a byte.

**The loop turn accepts a moved exit (rule 30, `optk.c`).** A loop that
ends an if arm is followed by `L: b M`, and the thread rule had already
sent the head's exit branch straight to `M`. The turn wanted the exit label
right after the jump back; it now also takes a jump to that label there.

**Rule 37, the counting loop (`range_pass`, both `-O` faces).** For

```
    movs rP, #v
  H:
    cmp  rP, #C
    bge  out
    ...             nothing writes rP
    adds rP, rP, #1
    b    H          the only branch to H
```

`rP` stays in `[v, C)` inside, so `cmp rP, #K ; bhs trap` with `K >= C` can
never trap and both lines go (also when the check reads a copy made on the
line before; rule 22 then drops the copy in the sweep that follows). It is
refused when a line of the function cannot be read, when a branch from
outside lands inside the loop, or when a line inside writes `rP`. It runs
after the tidy sweep, and the sweep runs once more when it fired.

## Results

argwalk at `-O`: `k` loop 11 to 7 instructions a turn, `m` loop 20 to 18,
the `arg()` scan 7 to 6 with one taken branch less.

PC (qemu): argwalk 1.35x to 1.11x of `cc -O`; all five twins together
1.04x to 1.00x; digests equal. Twin code at `-O` 14880 to 14876 B.

Board (one run each, ms and code bytes):

```
             cc ms  cc-O ms  kiln ms   k-O ms     cc B   cc-O B   kiln B    k-O B
argwalk      15017     5661    15942     5805     2318     1192     5262     2700
checksum     26013    14653    28241    12739      764      430     4470     2534
hexfmt       16464     8049    18102     8083     1826     1016     6146     3302
linecount    20436    10772    21613     7227     1186      646     4982     2750
wordfreq     15810     6113    17029     5483     2058      984     6698     3590
total        93740    45248   100927    39337     8152     4268    27558    14876
kiln/cc 1.08x  kiln-O/cc-O 0.87x  kiln-O/cc 0.42x
```

argwalk 6418 to 5805 ms, 1.13x to 1.03x of `cc -O`; total 39951 to
39337 ms, 0.87x; digests equal. `check_toolchain.py --selfhost`: seven
tools IDENTICAL, kiln.bin 352013 B (sha256 `16079bed70480587`), rebuilt on
the board in 218.0 s.

`check_ports.py --board --opt`: 177 of 178 A/B cases ok on the full run.
The one failure, `grep/dot-case`, was reported at the step that copies
`tests/ports/fixtures/data/empty.txt` to the board ("restage put"), before
the program ran. A rerun of the grep cases alone passed all 40, `dot-case`
among them. Read as a one-off copy failure, not a code fault; the full
178 were not run a second time.

## Checks

PC: `make check`, `check_kiln.py --pc` 515 (new case `range35`: a counted
loop whose checks go, a loop inside an if arm, and a loop that writes its
index in the body and must still trap at the right index), `--opt-asm`,
`--bump27` 14, `--asan` 6, `check_edit.py --pc`, `check_libs.py --pc`,
`check_ports.py --pc --opt` (only the four old `ls` failures), plain
against `-O` on all cases (242 agree). 52 app, twin and test files at `-O`
and `-Os` assemble to the same bytes with `build/host/as` and GNU as.

Moved with it: all `-O` goldens. The 14 rule 19 fixtures needed no change.

## Still open

- Work that does not change inside a loop is redone every turn (the `m`
  loop reloads the buf's length and data word, the table pointers and
  `toff[k]`). Needs a loop pass.
- Rule 37 only knows constant limits. `while (m < L)` against `len fb`
  keeps its check.
- A shifted index load needs `as` to take `[r1, r5, lsl #2]`.
