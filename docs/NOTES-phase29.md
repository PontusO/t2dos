# NOTES: kiln phase 29, the direct-store assignment

Branch `kiln-29`, 2026-12-25. One emitter change on the `-O` and `-Os` faces.
Plain output is untouched.

## What was wrong

`emit_assign` wrote every scalar `x = expr` as: slot address, push, evaluate,
pop, store. optk can fold that back to a direct store only when the right side
is simple. If the right side has an array index, the bounds-check branch sits
inside the push/pop window and the fold is refused. The address shape then
stays in the output, and promote drops any slot whose address is still taken.

So in every twin benchmark the hot-loop variables (`h = (h + out[j]) % M` and
friends) stayed in frame slots while `cc -O` had them in registers. This is
why phase 23's promote showed no time change on the board, and why phase 26
ranked spill near the bottom: promote never reached the hot variables.

## The change

`src/kiln/emit.c`, the tail of `emit_assign`, under `optO`: evaluate the right
side first, then store straight to the slot (`str r0, [r7, #-N]`). Statics,
parameters and slots past 255 bytes take the address in r1 after the value and
store through it. A name's address is r7 or r9 plus a constant, so no right
side can change it and the order swap is safe.

## Numbers

Board, `bench_kiln.py --board`, one run each, digests equal on all 20 builds:

| twin | cc -O ms | kiln -O ms |
|---|---|---|
| argwalk | 5678 | 12664 |
| checksum | 14643 | 21075 |
| hexfmt | 8043 | 13507 |
| linecount | 10771 | 16296 |
| wordfreq | 6110 | 12254 |
| total | 45245 | 75796 |

`kiln -O` over `cc -O` is 1.68x. Phase 27's gate run measured the `kiln -O`
total at 81406 ms, so this is about 6.9 % faster. That is a comparison across
two sessions, not a same-session A/B.

qemu (`bench_kiln.py --pc --quick`): `kiln -O` total 2000 ms, was about 2730.
qemu overstates the gain; the board is the number to trust.

Size, the 17 apps' assembly:

  - `-O`: 552264 B to 532112 B (3.6 % smaller)
  - `-Os`: 552766 B to 538847 B (2.5 % smaller)

`root/bin/kiln.bin` is now 438999 B, sha256 `d218cd5c7e0e65b8...`.

## Checks run

PC:

  - `make check`: ok
  - `check_kiln.py --pc`: 509 cases, plain goldens unmoved
  - `check_kiln.py --opt-asm`: 17 apps, 200 goldens, 24 opt cases (after
    `--bless-optasm`, 240 goldens moved)
  - `check_kiln.py --bump27`: 14 fixtures (pinned windows re-pinned, see below)
  - `check_kiln.py --asan`: 6 fixtures
  - `check_edit.py --pc`: 14 cases
  - `check_libs.py --pc`: 12 cases
  - `check_ports.py --pc --opt`: all pass except four `ls` cases (`dir-dates`,
    `dir-mixed`, `longname-1100`, `root-listing`). The same four fail on plain
    binaries with `check_ports.py --pc`, which this change cannot touch: the
    directory listing order on this machine differs from the goldens.
  - A scratch A/B of every runnable case in `tests/kiln`, `optcases` and
    `bump27`: 239 cases give the same stdout and exit code plain, `-O` and
    `-Os`.

Board:

  - `bench_kiln.py --board`: table above
  - `check_ports.py --board --opt`: 178 A/B cases pass, 50 skipped, 1 card-path
    disclosure (the same counts as phase 27)
  - `check_toolchain.py --selfhost`: seven tools byte-identical, ok

Not run: `check_edit.py --board`. It grades the plain `editk.bin`, and plain
output did not move.

## What had to move with it

  - `tests/kiln/golden-opt/` and `tests/ports/optasm/`: every `-O` golden with
    a scalar assignment. 24 new `.os.s` files appear because promote now fires
    in more functions, so the `-O` and `-Os` faces differ in more files.
  - `tests/kiln/bump27/*.expect`: the pinned windows spelled the old park
    shape. Re-pinned from the new output; all 14 still fire or refuse as before.
  - `tools/check_kiln.py`: the trap-tail shape matchers looked for the exact
    line `pop {r7, pc}`. Promote grows that list (`pop {r4, r7, pc}`), so they
    now accept a grown list. The `-O` shape pins for `parkhand`, `parkrefuse`
    and `parkrmw` changed: those cases pinned a kept or folded store park, and
    a scalar assignment no longer makes one under `-O`. They now pin the grown
    save list. Their plain-face pins are unchanged.

## Out of date after this change

`tools/attrib27.py` and `tests/probes/speed27/test_gate27.py` build their
baseline from `emit.c` at commit `90a42e4` and expect only rule 19 to differ
from it. Any later change to `-O` output breaks that, so both now fail. They
are phase 27 records, not part of `make check`. Left as they are.

Reattr's park fold and its refusals now see far fewer parks on the `-O` face.
`bigframe` still pins one fold. The plain-face shape pins still cover the
emitter side.

## Next, in order

1. Promote picks the wrong variables. In `main` of the twins only r4, r10 and
   r11 are free (r5 and r6 are refused because of the extern `argz` call), and
   the weights hand them to the cold file-load loop. The `calllive` rule also
   refuses loop variables that are not live across a call. Fixes: lift
   `calllive` for loop variables, get r5/r6 back where the callee keeps them,
   and let two variables whose lifetimes do not overlap share a register.
2. Cheap peephole rules (counts over the 17 apps before this change):
   `mov r1, r0; movw r0, #n; adds/subs/cmp` with the constant used directly
   (494 sites), the dead `movt rX, #0` after `movw` (219 sites, 117 of them
   fold into one `cmp rX, #n`), and `subw rX, r7, #n; ldr rX, [rX]` as one
   `ldr` (106 sites).
3. New after this change: dead register writes such as `movw r4, #0` right
   before `movw r4, #7`, and frames that keep `sub sp, #16` with no slot left
   in use.
4. Then widen rule 19 to nested and multi-latch loops. Re-measure first: the
   phase 26 prices were taken with the loop variables in memory.
