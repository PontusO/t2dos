# NOTES: kiln phase 30, the tidy sweep and the loop turn

Branch `kiln-30`. Follows `docs/NOTES-phase29.md`, which left four items:
cheap peephole rules, dead register writes and unused frames, the argwalk
loop, and widening rule 19. This phase does the first three. Rule 19 is not
touched (see "Not done").

## What was wrong

Phase 29 put the hot-loop variables in registers. The code around them was
still the emitter's stack-machine shape: copy to r1, constant into r0,
compare, turn the result into 0/1, compare that with 0, branch. The existing
peephole rules could not clean it up, for one reason: `dead()`, the "is this
register still needed" test, answers "yes" at every label. A loop body starts
and ends at a label, so nearly nothing inside a loop ever folded.

Three more things turned up on the way:

1. `dead()` and `fdead()` walked straight through a branch that an earlier
   rule had rewritten. `pset()` files a rewritten line under `L_INS`, and the
   walks only knew `L_BR`, so the taken side of such a branch was never
   looked at. Fixed: both walks now treat those lines as branches. No test
   showed a wrong program from this, but folds were being allowed on luck.
2. `dead()` has an arm for "both sides of an `ite` write the register". It
   reads `opn` after the inner `opinfo()` calls have cleared it, so it never
   fires. Left as it is in `dead()` (changing it moves the first sweep's
   output); the new walk has the arm working.
3. Rule 18 (dead traps) never fired in a function with promoted registers.
   It finds the trap tails by the function's epilogue line, and only knew
   `pop {r7, pc}`. A promoted function's epilogue is `pop {r4, ..., r7, pc}`.
   Since phase 29 that is most hot functions. Fixed in `t18_epop()`.

## The changes

All in `src/kiln/optk.c` unless noted.

**`xdead()`**: the same question as `dead()`, answered by following every
path: through labels, down both sides of a conditional branch, around loops.
A line already seen on the same query is not walked again. It gives up
("alive") at the same places `dead()` does: a window edge, a branch with no
known target, a `bx`, a line the classifier could not read. The first peep
sweep still uses `dead()`, so the text reattr, promote and trim read is the
same as before. The sweeps after promote use `xdead()` (`pxd`, `kdead()`).

**The tidy sweep**: one more `peep()` run at the very end of `opt_pass`,
after the dead traps, with `ptidy` set. Its rules only delete lines or make
them shorter, so `-O` and `-Os` both run it.

| id | rule |
|---|---|
| 20 | `movw rX, #n ; movt rX, #0`: the `movt` goes (not in the prologue's frame trio) |
| 21 | `movw rB, #n ; cmp/adds/subs` with rB: the constant moves into the instruction (n up to 255) |
| 22 | `mov rD, rS ; ...`: the readers of rD read rS and the copy goes. Walks past a bounds check when rD is not read at the trap, and past a label nobody jumps to |
| 23 | 0/1 made by `ite`, then `cmp r0, #0` and a second `ite ne`: the second one goes |
| 24 | `movs r0, #0 ; b L` where L is `cmp r0, #0 ; beq M`: jump straight to M (same for 1 and `bne`) |
| 25 | a write nobody reads (`mov`, `movw`, `movs`, `ldr`, `ldrb`) |
| 26 | `str rX, [r7, #N] ; ldr rX, [r7, #N]`: the reload goes |
| 27 | `adds rT, rA, rB ; LD/ST rX, [rT]`: one access `[rA, rB]` |
| 28 | `push {r0} ; X ; pop {r1}`: the word rides in r2 or r3 when X leaves that register alone. X may hold bounds checks, which is where `peep_push` stops |
| 29 | `sub sp, #N` after `mov r7, sp`: goes when no line reaches below r7 any more (not in `main`) |

In the late sweeps the old rules also do more: `peep_ite`, `peep_dce`,
`peep_hsrc` and `peep_tohi` use `xdead()`; `peep_tohi` also folds a copy into
r0-r3; `peep_br` and `peep_ite` accept branches an earlier rule rewrote;
`peep_ite` reads across a label nobody jumps to; `peep_br` drops a
conditional branch to the very next label.

**The loop turn** (`turn_loops()`, id 30, `-O` only): a `while` loop comes
out as test at the top, jump back at the bottom, so every trip takes two
branches. The jump back becomes a copy of the test with the condition turned
around, branching to a new label at the top of the body. One taken branch a
trip. It copies at most three plain loads or moves plus the `cmp`, and only
fires where the exit label sits right after the jump back. It costs bytes, so
`-Os` does not run it. It runs last: the new label and the copied lines are
spliced into existing line texts, which no rule could read afterwards.

**`src/kiln/emit.c`**, under `-O` and `-Os` only (plain output is unchanged):

- `var_base()` loads a compound local's base with one `ldr rd, [r7, #-N]`
  where it used to form the address first (`subw` then `ldr`).
- `emit_arg()` (the inline copy behind `arg()`) uses r0-r3 and r12 with
  indexed byte accesses. The old shape named r5 and r6, and a function that
  names them cannot promote into them, so every caller of `arg()` lost two of
  its five registers.

## Numbers

qemu, `bench_kiln.py --pc`, best of three:

| twin | cc -O ms | kiln -O ms, phase 29 | kiln -O ms, phase 30 |
|---|---|---|---|
| argwalk | 207 | 404 | 283 |
| checksum | 240 | 318 | 214 |
| hexfmt | 161 | 289 | 212 |
| linecount | 331 | 368 | 287 |
| wordfreq | 221 | 336 | 233 |
| total | 1160 | 1715 | 1229 |

`kiln -O` over `cc -O` on qemu: 1.06x (1.51x before). qemu overstated the
gain last phase, so the board table below is the one that counts.

Board, `bench_kiln.py --board`, one run each:

```
             cc ms  cc-O ms  kiln ms   k-O ms     cc B   cc-O B   kiln B    k-O B
argwalk      15193     5696    16081     7039     2318     1192     5262     3470
checksum     26019    14655    28247    13122      764      430     4470     3344
hexfmt       16464     8049    18105     8719     1826     1016     6146     4292
linecount    20441    10778    21612     8098     1186      646     4982     3608
wordfreq     15813     6112    17030     5895     2058      984     6698     4624
total        93930    45290   101075    42873     8152     4268    27558    19338
```

`kiln -O` total: 63142 ms (phase 29) to 42873 ms, 0.95x `cc -O` (was 1.40x).
Three of the five twins now beat `cc -O`; argwalk (1.24x) and hexfmt (1.08x)
are still behind.

Size, the 17 apps' assembly: `-O` 528949 B to 490674 B, `-Os` 538847 B to
499849 B. `-Os` is now larger than `-O` because it does not promote. Twin
binaries, `kiln -O` total: 21626 B to 19338 B.

Firings over the 17 apps (KOPT_TRACE build): rule 20: 202, 21: 660, 22: 463,
23: 100, 24: 70, 25: 91, 26: 6, 27: 246, 28: 40, 29: 36, loop turn: 211.

Compile time: the optimizer stage does about 1.7 times the work it did
(`edit.kiln -O` on the PC, user time). Not measured on the board.

## Checks run

PC, all passing: `make`, `make check`, `check_kiln.py --pc` (511 cases),
`--opt-asm` (17 apps, 202 goldens, 24 opt cases), `--bump27` (14),
`--asan` (6), `check_edit.py --pc` (14), `check_libs.py --pc` (12),
`bench_kiln.py --pc` (digests equal on all builds), and a scratch run of
every case built plain, `-O` and `-Os` with the three outputs compared (241
agree). `check_ports.py --pc --opt`: 448 cases, the same four `ls` cases fail
as before this work (they fail on the plain build too, on this machine).

Board: bench digests equal across all builds; `check_ports.py --board --opt`
178 A/B cases pass (50 skipped, 1 card-path disclosure, as before);
`check_toolchain.py --selfhost` all seven tools identical. `kiln.bin` (still the plain build in that run) was
473215 B, sha256 `a13c296175000536...` (was 442679 B: the new rules add about
30 KB to the compiler itself).

## kiln.bin is built with `cc -O` from here on

The new rules took `kiln.bin` to 473215 B, of which 377538 B is code that
has to sit in SRAM (the other 95657 B is data and goes to PSRAM). `free` on
the board shows 312504 B of SRAM free at the prompt, so that was too close.
`kiln.bin` was the plain `cc` build; it is now built with `cc -O`:

| build | file | code (SRAM) | data (PSRAM) |
|---|---|---|---|
| plain `cc` | 473215 B | 377538 B | 95657 B |
| `cc -O` | 337377 B | 241700 B | 95657 B |

135838 B of code saved (36%). `-mshort-data` changes nothing. `kiln.bin` is
337377 B, sha256 `dc066293a9250841...`; that is the size to watch while the
optimizer grows.

The flag sits in four places that must agree: the `kiln.bin` rule in
`Makefile`, the `/src/kiln.bin` line in `Makefile.board`, `SELFHOST_FLAGS` in
`tools/check_toolchain.py` and the plan fixture in `tools/check_make.py`.

Checks with the `-O` build: under qemu it gives the same assembly as the PC
kiln on every kiln test and app, plain, `-O` and `-Os` (1584 compiles);
`check_kiln.py --pc` 511, `check_edit.py --pc` 14, `check_make.py --pc` 57,
`make check` pass. Board: selfhost rebuilds all seven tools identically,
`check_make.py --board --tools kiln` passes, and the new `kiln.bin` run from
`/tmp` on the board builds and runs `tidy30` and compiles `edit.kiln` at `-O`
(11 s) and `-Os` (9 s) to the same bytes as the PC.

Price: rebuilding kiln on the board takes 204.6 s (about 20 s plain), so the
selfhost cap for kiln went from 120 s to 900 s. The owner said the longer
rebuild is fine. The card's own `/bin/kiln.bin` is still an older build
(438611 B, phase 28); the checks do not update it.

## What had to move with it

- All `-O` goldens under `tests/kiln/golden-opt/` and `tests/ports/optasm/`.
  Many cases got a `.os.s` file for the first time: the two faces now differ
  in most files (the loop turn is `-O` only).
- The pinned windows in `tests/kiln/bump27/*.expect`, re-pinned from the new
  output. The scan loop in `bump_scan1` went from 26 instructions to 11.
- Shape pins in `tools/check_kiln.py`: `itefold` (all four tests fold now,
  no `ite` left; the pins are the `bge.w` and `ble.w` branches), `pushfold`
  and `promselect` (the copy rule folds the `mov` those pins looked for),
  `shrink` (rule 29 drops the `sub sp, #8`).
- New case `tests/kiln/tidy30.kiln`.

## Not done

- **Base pointers of compound locals in registers.** `var_base()` now reads
  them with a plain load, which is the shape promote needs, but the emitter
  only lists scalar slots as candidates and the store that binds the slot
  still goes through an address. In the twins all five registers are already
  taken by loop variables, so this would not pay there.
- **Widening rule 19** to nested and multi-latch loops. Not looked at. The
  loops it would serve are now much shorter, so its phase 26 prices need to
  be taken again before deciding.
- `mov r0, rP ; cmp r0, #n ; bhs trap` keeps its copy: the trap tail prints
  the index from r0.
- `tools/attrib27.py`, `tests/probes/speed27/test_gate27.py`,
  `tools/fingerprint_promote.py` and `tools/probe_promote23.py` were already
  out of date after phase 29 and are further off now.

## Next

1. Take the rule 19 prices again on the new code, then decide on widening.
2. Compound base pointers as promote candidates, for functions with spare
   registers.
3. The trap tails read the index from r0. Passing it another way would let
   the bounds check compare the promoted register directly.
