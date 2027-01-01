# Kiln phase 38: immutable-length probe

## Goal

Check every `while` loop in `tests/kbench/argwalk.kiln`,
`tests/kiln/optcases/range41.kiln`, and `tests/kiln/optcases/range42.kiln`
against the narrow immutable-length shape before any optimizer change. The
temporary walk lived under `#ifdef LEN38_DEBUG` in `src/kiln/emit.c`, printed
one row per loop to stderr, and changed neither emission nor optimizer output.
It was removed before the commit.

## Probe commands

```sh
gcc -O0 -g -DLEN38_DEBUG -I . -I src/kiln -o /tmp/opencode/kiln-len38 src/kiln/*.c
/tmp/opencode/kiln-len38 -O -S -o /tmp/opencode/argwalk38.s tests/kbench/argwalk.kiln
/tmp/opencode/kiln-len38 -O -S -o /tmp/opencode/range41-38.s tests/kiln/optcases/range41.kiln
/tmp/opencode/kiln-len38 -O -S -o /tmp/opencode/range42-38.s tests/kiln/optcases/range42.kiln
```

All three compilations exited `0`. The probe binary's `-O` assembly for
argwalk matched the existing `build/host/kiln -O` assembly byte for byte.

## Actual rows

Each row is one `while` loop, in source order within its file.

```text
LEN38 main 33 bound=250000 source=- counter=p init=no-len-init between=0/0/0 writes=i,L,k,m,hits,v,j,c,total,p calls=1 borrows=0 aliases=0 nested=4 guards=0 latch=final/+1 cfg=refuse-bound-literal
LEN38 main 35 bound=n source=- counter=i init=counter-nonzero between=5/2/0 writes=t0,hits,total,p,L,k,m,v,j,c,i calls=3 borrows=0 aliases=0 nested=3 guards=0 latch=final/+1 cfg=refuse-bound-not-len
LEN38 main 40 bound=6 source=- counter=k init=no-len-init between=0/0/0 writes=m,hits,k calls=0 borrows=0 aliases=0 nested=1 guards=0 latch=final/+1 cfg=refuse-bound-literal
LEN38 main 43 bound=L source=fb counter=m init=ok between=3/0/0 writes=k,hits,m calls=0 borrows=0 aliases=0 nested=0 guards=1 latch=final/+1 cfg=ok
LEN38 main 56 bound=L source=fb counter=j init=ok between=1/0/0 writes=v,c,j calls=0 borrows=0 aliases=0 nested=0 guards=1 latch=final/+1 cfg=ok
```

```text
LEN38 main 15 bound=L source=fb counter=m init=ok between=0/0/0 writes=m calls=0 borrows=0 aliases=0 nested=0 guards=1 latch=final/+1 cfg=ok
```

```text
LEN38 main 15 bound=L source=fb counter=m init=ok between=0/0/0 writes=fb,m calls=0 borrows=0 aliases=0 nested=0 guards=1 latch=final/+1 cfg=refuse-length-change
```

How to read a row: `between=<writes>/<calls>/<borrows>` covers the path from
the bound/counter initializers to the loop, with the required counter
initializer left out. `writes` is the union of the between-path and loop-body
write sets. `between` excludes the required counter initializer; it is not the
same set as `writes`. `calls`, `borrows`, `aliases`, and `nested` count between
and in the loop body (nested is body only). `guards` counts body indexes of the
exact form `fb[counter]` with direct base and counter symbols. `cfg=ok` means
all checks passed.

## Per-loop decisions

| File | Line | Loop | Decision | Reason |
|---|---:|---|---|---|
| `argwalk.kiln` | 33 | `while (p < 250000)` | unsafe (refused) | Bound is the literal `250000`, not a `let L = len fb`; the loop also contains calls and nested loops. |
| `argwalk.kiln` | 35 | `while (i < n)` | unsafe (refused) | Bound `n` comes from `argc()`, not `len fb`; counter starts at `1`, not `0`; the body contains a call (`arg`) and nested loops. |
| `argwalk.kiln` | 40 | `while (k < 6)` | unsafe (refused) | Bound is the literal `6`, not a saved length; the body contains a nested loop. |
| `argwalk.kiln` | 43 | `while (m < L)` | **safe candidate** | `let L = len fb` on direct non-borrowed `KBuf` global `fb` dominates; `let m = 0` dominates; condition is `m < L`; one final latch `m = m + 1`; one guard `fb[m]`, dominated by the loop head and before the latch on every continuing path. No calls, borrows, aliases, nested loops, continue, counter/bound writes, or length changes. The between scalar writes `k` and `hits` cannot touch `L`, `m`, or `fb`. |
| `argwalk.kiln` | 56 | `while (j < L)` | **safe candidate** | Same direct `L = len fb`, `j = 0`, `j < L`, and final `j = j + 1` shape. One guard `fb[j]` in `let c = fb[j]` is before the latch on every continuing path. Body and between write only scalar locals `c`, `v`; no calls, borrows, aliases, nested loops, continue, or length changes. |
| `range41.kiln` | 15 | `while (m < L)` | **safe candidate** | Direct `buf fb`, `let L = len fb`, `let m = 0`, `m < L`, guard `fb[m]` before the final `m = m + 1` latch. No writes to `fb`/`L`/`m` except the latch, no calls, borrows, aliases, nested loops, or continue. |
| `range42.kiln` | 15 | `while (m < L)` | unsafe (refused) | `clear fb` inside the loop changes the live Buf length, so the saved `L` can differ from the guard's live length; guard must stay. |

## Counts

- Total loops: 7
- Safe candidates: 3 (`argwalk.kiln:43`, `argwalk.kiln:56`, `range41.kiln:15`)
- Refusals: 4 (`argwalk.kiln:33`, `argwalk.kiln:35`, `argwalk.kiln:40`, `range42.kiln:15`)
- Loops matching the direct `L = len fb` bound source: 4 (3 safe, 1 refused for length change)

The probe found safe candidates, so the gate passes. No optimizer, golden, or
runtime behavior was changed in this task.

## Implementation and review clarifications

Task 3 added the narrow emitter proof in `src/kiln/emit.c` at `94f158b`, with
the discovery fix at `c6c6f02`. It accepts only a straight-line shape with a
dominating saved `len fb`, a zero counter initializer, a matching loop head,
one final unit latch, and only the proved guard reads. Calls, branches,
conditional breaks, borrows, aliases, nested loops, length changes, and
non-matching indexes are refused. Task 4 changed no compiler code.

The Task 1 argwalk candidates at lines 43 and 56 contain conditional `break`
statements. Task 3's straight-line rule did not accept them. Argwalk's `-O`
assembly stayed byte-identical, so no argwalk candidate or golden exception
was accepted. The new `range43` fixture pins the accepted phase-38 shape;
`range41` remains a positive runtime pin, `range42`, `range44`, and `range45`
remain refusal or trap pins, and `range46` is compile-only.

The probe wording above now makes the two write sets explicit: `writes` is the
union of between-path and body writes, while `between` excludes the required
counter initializer.

## PC validation (2027-01-01)

Commands run from the repository root:

```sh
make
make ref
python3 tools/check_ref.py
make check
python3 tools/check_kiln.py --pc
python3 tools/check_kiln.py --opt-asm
python3 tools/check_kiln.py --bump27
python3 tools/check_kiln.py --asan
python3 tools/check_libs.py --pc
python3 tools/check_basic.py --pc
python3 tools/check_edit.py --pc
python3 tools/check_ports.py --pc --opt
```

Results:

- `make` and `make ref` exited 0. `check_ref` reported 38 identical, 4
  excluded for init code, 12 excluded for newer builtins, 1 excluded for
  static syntax, and 0 different.
- `make check` passed. Its final editor leg reported `ok: 14 case(s)` with the
  two documented board-only skips.
- `check_kiln.py --pc`: `ok: 516 case(s)`.
- `check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s), 32 opt case(s)`;
  app assembly size `616585 -> 434634` bytes, `-181951` (`-29.5%`).
- `check_kiln.py --bump27`: `ok: 14 bump27 fixture(s)`.
- `check_kiln.py --asan`: `PASS asan: 6 fixture(s)`, with no sanitizer report
  and every exit pin held.
- `check_libs.py --pc`: `ok: 12 case(s)`.
- `check_basic.py --pc`: `ok: 140 cases`; ASan reported no leaks or memory
  errors.
- `check_edit.py --pc`: `ok: 14 case(s)`; `bigfile` and `nawsresize` remain
  board-only skips.
- `check_ports.py --pc --opt` exited 1 with `ok: 448 case(s), 8 fail, 0
  signal death(s), 0 timeout(s)`. These are the known baseline failures only:
  `ls/dir-dates`, `ls/dir-mixed`, `ls/longname-1100`, and `ls/root-listing`,
  each on the plain and `-O` faces. The diffs are directory listing order on
  this mount, as recorded in `docs/NOTES-phase24.md` and
  `docs/NOTES-phase30.md`; no new port failure appeared.

## Argwalk check before timing

The saved pre-change compiler was `/tmp/opencode/t3/kiln-base`; the new
compiler was `build/host/kiln`. These commands produced the comparison:

```sh
/tmp/opencode/t3/kiln-base -O -S -o /tmp/opencode/task4/argwalk-base.s tests/kbench/argwalk.kiln
build/host/kiln -O -S -o /tmp/opencode/task4/argwalk-new.s tests/kbench/argwalk.kiln
cmp /tmp/opencode/task4/argwalk-base.s /tmp/opencode/task4/argwalk-new.s
sha256sum /tmp/opencode/task4/argwalk-base.s /tmp/opencode/task4/argwalk-new.s
```

`cmp` exited 0. Both assembly files had SHA256
`1277004cc4aa1cdf92c313eef937c8a300605df8c5fb5648936c74ed619b6f1f`.
The saved compiler needs the repo tools for a full binary build, so the runtime
builds used:

```sh
T2_TOOLS="$PWD/build/host" /tmp/opencode/t3/kiln-base -O -o root/tmp/task4/argwalk-base.bin tests/kbench/argwalk.kiln
T2_TOOLS="$PWD/build/host" build/host/kiln -O -o root/tmp/task4/argwalk-new.bin tests/kbench/argwalk.kiln
qemu-arm ./host_linux -r root /tmp/task4/argwalk-base.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
qemu-arm ./host_linux -r root /tmp/task4/argwalk-new.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
```

Both runs printed `check 758925`. Their one-run PC times were 225 ms and 227 ms;
these are observations, not a timing claim. No speed improvement is claimed.

## Board and self-host validation (2027-01-01)

The serial preflight was:

```sh
python3 tools/board.py run 'echo hi' 5
```

It returned `hi`; the port was free. After another `make` (up to date), the
focused board driver was:

```sh
python3 /tmp/opencode/task4/board_ranges.py
```

The driver built range41 through range46 on plain, `-O`, and `-Os`, put each
binary under its own `/tmp/kiln38-task4-PID` directory, and ran range41 through
range45 one at a time. All 18 builds exited 0. All 15 runs held their pins:
range41 exited 4, range42 and range44 exited 1 with
`kiln: index out of bounds: 1 (length 0)`, range43 and range45 exited 2, and
range46 remained compile-only. The full log is
`/tmp/opencode/task4/board-ranges.log`.

Then:

```sh
python3 tools/bench_kiln.py --board --only argwalk
python3 tools/check_toolchain.py --selfhost
```

The argwalk board bench passed with equal digests across all four builds. Its
one-run observations were cc 15899 ms, cc `-O` 5682 ms, kiln 16134 ms, and
kiln `-O` 5699 ms. These are not stable benchmark claims.

Self-host ended with `ok: selfhost`. All seven tools rebuilt byte-identically:
cc 230296 bytes, as 82356, ld 23777, ar 14603, nm 9453, objdump 41710, and
kiln 377365. Board-built `test4` through `test12` and `test15` all passed.

## Final validation after the borrow-alias fix (2027-01-01)

The final review found that a local `KBuf` bound to a `-> &buf` result could
escape the proof when its binding was before an `if` and outside the current
proof segment. Commit `43f688d` adds `len38_borrow_bound`, which walks the
whole function AST for a `borrow_call` binding and refuses that candidate.
Commit `f80940c` adds `range47.kiln` and its plain, `-O`, and `-Os` pre-change
goldens. Range47 must keep its guard, exit 133, and print one newline. No
compiler code was changed by this validation task.

The earlier Task 4 results at `08ecacc` are history, not the final counts. Its
32 opt cases, range41-range46 board run, and 377365-byte kiln self-host result
are superseded by the run below. The final opt-asm count is 33 cases, the board
run covers range41-range47, and the final kiln size is 377597 bytes.

Final PC commands and logs are under `/tmp/opencode/task4-final/`:

```sh
make
make ref
python3 tools/check_ref.py
make check
python3 tools/check_kiln.py --pc
python3 tools/check_kiln.py --opt-asm
python3 tools/check_kiln.py --bump27
python3 tools/check_kiln.py --asan
python3 tools/check_libs.py --pc
python3 tools/check_basic.py --pc
python3 tools/check_edit.py --pc
python3 tools/check_ports.py --pc --opt
```

- `make`, `make ref`, and `make check` exited 0. `check_ref` reported 38
  identical, 4 init-code exclusions, 12 newer-builtin exclusions, 1 static-
  syntax exclusion, and 0 different. The objdump corpus had 79 files and
  449796 instructions equal to GNU objdump, with 0 mismatches.
- `check_kiln.py --pc`: `ok: 516 case(s)`.
- `check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s), 33 opt case(s)`;
  app assembly size `616585 -> 434634` bytes, `-181951` (`-29.5%`).
- `check_kiln.py --bump27`: `ok: 14 bump27 fixture(s)`.
- `check_kiln.py --asan`: `PASS asan: 6 fixture(s)`, with no sanitizer report
  and every exit pin held.
- `check_libs.py --pc`: `ok: 12 case(s)`.
- `check_basic.py --pc`: `ok: 140 cases`; ASan reported no leaks or memory
  errors.
- `check_edit.py --pc`: `ok: 14 case(s)`; the two board-only skips remain.
- `check_ports.py --pc --opt` exited 1 with `ok: 448 case(s), 8 fail, 0
  signal death(s), 0 timeout(s)`. The eight failures are the same four `ls`
  ordering cases on plain and `-O`: `dir-dates`, `dir-mixed`, `longname-1100`,
  and `root-listing`. This is the documented mount baseline, not a pass and
  not a new phase-38 failure.

Final argwalk comparison used the saved pre-phase/base compiler
`/tmp/opencode/kiln38-review-base` (`2eae5da`) and the current `build/host/kiln`:

```sh
/tmp/opencode/kiln38-review-base -O -S -o /tmp/opencode/task4-final/argwalk/pre-base.s tests/kbench/argwalk.kiln
build/host/kiln -O -S -o /tmp/opencode/task4-final/argwalk/current.s tests/kbench/argwalk.kiln
cmp /tmp/opencode/task4-final/argwalk/pre-base.s /tmp/opencode/task4-final/argwalk/current.s
sha256sum /tmp/opencode/task4-final/argwalk/pre-base.s /tmp/opencode/task4-final/argwalk/current.s
T2_TOOLS="$PWD/build/host" /tmp/opencode/kiln38-review-base -O -o root/tmp/task4-final/argwalk/pre-base.bin tests/kbench/argwalk.kiln
T2_TOOLS="$PWD/build/host" build/host/kiln -O -o root/tmp/task4-final/argwalk/current.bin tests/kbench/argwalk.kiln
qemu-arm ./host_linux -r root /tmp/task4-final/argwalk/pre-base.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
qemu-arm ./host_linux -r root /tmp/task4-final/argwalk/current.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
```

`cmp` exited 0. Both assembly files had SHA256
`1277004cc4aa1cdf92c313eef937c8a300605df8c5fb5648936c74ed619b6f1f`.
Both runs printed `check 758925` and `time 225`; these are one-run
observations, not a timing claim. The alias fix caused no argwalk delta.

The serial preflight was `python3 tools/board.py run 'echo hi' 5`, which
returned `hi`. Another `make` was up to date. The focused board driver was:

```sh
python3 /tmp/opencode/task4-final/board_ranges.py
```

It built all 21 range41-range47 binaries on plain, `-O`, and `-Os`, staged
them under `/tmp/kiln38-final-3307689`, and ran them one at a time. All 18
runtime pins held: range41 exited 4; range42 and range44 exited 1 with
`kiln: index out of bounds: 1 (length 0)`; range43 and range45 exited 2; and
range47 exited 133 with exactly `b'\n'` on every face. Range46 was
compile-only on all three faces. The full log is
`/tmp/opencode/task4-final/board-ranges.log`.

Then:

```sh
python3 tools/bench_kiln.py --board --only argwalk
python3 tools/check_toolchain.py --selfhost
```

The argwalk board bench passed with equal digests across all four builds. Its
one-run observations were cc 15248 ms, cc `-O` 5704 ms, kiln 16092 ms, and
kiln `-O` 5768 ms. These are not stable benchmark claims.

Self-host ended with `ok: selfhost`. All seven tools rebuilt byte-identically:
cc 230296 bytes (27.9 s), as 82356 (7.5 s), ld 23777 (2.9 s), ar 14603
(1.7 s), nm 9453 (1.7 s), objdump 41710 (4.3 s), and kiln 377597 (246.2 s).
Board-built `test4` through `test12` and `test15` all passed. The complete log
is `/tmp/opencode/task4-final/check-toolchain-selfhost.log`.

## Final validation after the owner and call fixes (2027-01-01)

The last review found two more ways to hide an alias from the loop proof.
Commit `0a3a335` adds `len38_alias_form` and `len38_alias_risk`: a whole-function
AST walk refuses `NBorrow` and borrow-return calls, and borrowed `KBuf` or
`KStructB` parameters also refuse a candidate. Commit `d382428` adds
`len38_call_risk`: it refuses every non-builtin call, `pool` and `reserve`, and
builtins with an `S`, `B`, or `M` argument contract. Scalar-only builtins such
as `exit` and `putchar` remain allowed. Commit `69b9af6` pins range48 for the
owner-alias case and range49 for a bare owner passed to a shared `&` parameter,
with their plain, `-O`, and `-Os` pre-change goldens. No compiler code was
changed by this validation task.

The earlier 32/33/34 opt-case counts, the range41-range46 and range41-range47
board runs, and the 377365/377597-byte kiln self-host results are superseded by
this run. The current counts are 35 opt cases, range41-range49 board coverage,
and a 377973-byte kiln self-host result.

Final PC commands and logs are under `/tmp/opencode/task4-final2/`:

```sh
make
make ref
python3 tools/check_ref.py
make check
python3 tools/check_kiln.py --pc
python3 tools/check_kiln.py --opt-asm
python3 tools/check_kiln.py --bump27
python3 tools/check_kiln.py --asan
python3 tools/check_libs.py --pc
python3 tools/check_basic.py --pc
python3 tools/check_edit.py --pc
python3 tools/check_ports.py --pc --opt
```

- `make`, `make ref`, and `make check` exited 0. `check_ref` reported 38
  identical, 4 init-code exclusions, 12 newer-builtin exclusions, 1 static-
  syntax exclusion, and 0 different. The objdump corpus had 79 files and
  449938 instructions equal to GNU objdump, with 0 mismatches.
- `check_kiln.py --pc`: `ok: 516 case(s)`.
- `check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s), 35 opt case(s)`;
  app assembly size `616585 -> 434634` bytes, `-181951` (`-29.5%`). Range48
  and range49 are both `ok`.
- `check_kiln.py --bump27`: `ok: 14 bump27 fixture(s)`.
- `check_kiln.py --asan`: `PASS asan: 6 fixture(s)`, with no sanitizer report
  and every exit pin held.
- `check_libs.py --pc`: `ok: 12 case(s)`.
- `check_basic.py --pc`: `ok: 140 cases`; ASan reported no leaks or memory
  errors.
- `check_edit.py --pc`: `ok: 14 case(s)`; the two board-only skips remain.
- `check_ports.py --pc --opt` exited 1 with `ok: 448 case(s), 8 fail, 0
  signal death(s), 0 timeout(s)`. The eight failures are the same four `ls`
  ordering cases on plain and `-O`: `dir-dates`, `dir-mixed`, `longname-1100`,
  and `root-listing`. This is the documented mount baseline, not a pass and
  not a new phase-38 failure.

Final argwalk comparison used the saved pre-phase/base compiler
`/tmp/opencode/kiln38-review-base` (`2eae5da`) and the current `build/host/kiln`.
The comparison and execution commands were:

```sh
/tmp/opencode/kiln38-review-base -O -S -o /tmp/opencode/task4-final2/argwalk/pre-base.s tests/kbench/argwalk.kiln
build/host/kiln -O -S -o /tmp/opencode/task4-final2/argwalk/current.s tests/kbench/argwalk.kiln
cmp /tmp/opencode/task4-final2/argwalk/pre-base.s /tmp/opencode/task4-final2/argwalk/current.s
sha256sum /tmp/opencode/task4-final2/argwalk/pre-base.s /tmp/opencode/task4-final2/argwalk/current.s
T2_TOOLS="$PWD/build/host" /tmp/opencode/kiln38-review-base -O -o root/tmp/task4-final2/argwalk/pre-base.bin tests/kbench/argwalk.kiln
T2_TOOLS="$PWD/build/host" build/host/kiln -O -o root/tmp/task4-final2/argwalk/current.bin tests/kbench/argwalk.kiln
qemu-arm ./host_linux -r root /tmp/task4-final2/argwalk/pre-base.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
qemu-arm ./host_linux -r root /tmp/task4-final2/argwalk/current.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
```

`cmp` exited 0. Both assembly files had SHA256
`1277004cc4aa1cdf92c313eef937c8a300605df8c5fb5648936c74ed619b6f1f`.
Both runs printed `check 758925`; the one-run times were 224 ms for the base
and 225 ms for the current build. These are observations, not stable timing
claims. The owner-alias and call fixes caused no argwalk delta.

The serial preflight was `python3 tools/board.py run 'echo hi' 5`, which
returned `hi`. Another `make` was up to date. The focused board driver was:

```sh
python3 /tmp/opencode/task4-final2/board_ranges.py
```

It built all 27 range41-range49 binaries on plain, `-O`, and `-Os`, staged
them under `/tmp/kiln38-final2-3342967`, and ran them one at a time. All 24
runtime pins held: range41 exited 4; range42 and range44 exited 1 with
`kiln: index out of bounds: 1 (length 0)`; range43 and range45 exited 2; range47
and range48 exited 133 with exactly `b'\n'`; and range49 exited 133 with empty
stdout on every face. Range46 was compile-only on all three faces. The full log
is `/tmp/opencode/task4-final2/board-ranges.log`.

Then:

```sh
python3 tools/bench_kiln.py --board --only argwalk
python3 tools/check_toolchain.py --selfhost
```

The argwalk board bench passed with equal digests across all four builds. Its
one-run observations were cc 15193 ms, cc `-O` 5757 ms, kiln 16197 ms, and
kiln `-O` 5719 ms. These are not stable benchmark claims.

Self-host ended with `ok: selfhost`. All seven tools rebuilt byte-identically:
cc 230296 bytes (27.9 s), as 82356 (8.1 s), ld 23777 (2.9 s), ar 14603
(1.7 s), nm 9453 (1.7 s), objdump 41710 (4.3 s), and kiln 377973 (245.8 s).
Board-built `test4` through `test12` and `test15` all passed. The complete log
is `/tmp/opencode/task4-final2/check-toolchain-selfhost.log`.

## Final validation after the nested-loop fix (2027-01-01)

The last review found that a straight inner loop could still be accepted when
its outer loop was refused. Commit `22d3f14` adds a scan-only `len38depth`
counter, reset for each function. Only depth-zero loops are eligible for the
existing candidate proof; the counter is incremented around child walks so
every nested loop is discovered but refused. The outer loop still reaches the
existing body proof. No accepted rule, runtime state, or bounds check was
broadened. Commit `718f881` pins range50 for this nested shape, with plain,
`-O`, and `-Os` pre-change goldens. Range50 must keep the inner guard, exit 2,
and print nothing. No compiler code was changed by this validation task.

The earlier 32/33/34/35 opt-case counts, the range41-range46, range41-range47,
and range41-range49 board runs, and the 377365/377597/377973-byte kiln
self-host results are superseded by this run. The current counts are 36 opt
cases, range41-range50 board coverage, and a 378097-byte kiln self-host result.

Final PC commands and logs are under `/tmp/opencode/task4-final3/`:

```sh
make
make ref
python3 tools/check_ref.py
make check
python3 tools/check_kiln.py --pc
python3 tools/check_kiln.py --opt-asm
python3 tools/check_kiln.py --bump27
python3 tools/check_kiln.py --asan
python3 tools/check_libs.py --pc
python3 tools/check_basic.py --pc
python3 tools/check_edit.py --pc
python3 tools/check_ports.py --pc --opt
```

- `make`, `make ref`, and `make check` exited 0. `check_ref` reported 38
  identical, 4 init-code exclusions, 12 newer-builtin exclusions, 1 static-
  syntax exclusion, and 0 different. The objdump corpus had 79 files and
  449975 instructions equal to GNU objdump, with 0 mismatches.
- `check_kiln.py --pc`: `ok: 516 case(s)`.
- `check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s), 36 opt case(s)`;
  app assembly size `616585 -> 434634` bytes, `-181951` (`-29.5%`). Range50
  is `ok`.
- `check_kiln.py --bump27`: `ok: 14 bump27 fixture(s)`.
- `check_kiln.py --asan`: `PASS asan: 6 fixture(s)`, with no sanitizer report
  and every exit pin held.
- `check_libs.py --pc`: `ok: 12 case(s)`.
- `check_basic.py --pc`: `ok: 140 cases`; ASan reported no leaks or memory
  errors.
- `check_edit.py --pc`: `ok: 14 case(s)`; the two board-only skips remain.
- `check_ports.py --pc --opt` exited 1 with `ok: 448 case(s), 8 fail, 0
  signal death(s), 0 timeout(s)`. The eight failures are the same four `ls`
  ordering cases on plain and `-O`: `dir-dates`, `dir-mixed`, `longname-1100`,
  and `root-listing`. This is the documented mount baseline, not a pass and
  not a new phase-38 failure.

Final argwalk comparison used the saved pre-phase/base compiler
`/tmp/opencode/kiln38-review-base` (`2eae5da`) and the current `build/host/kiln`.
The comparison and execution commands were:

```sh
/tmp/opencode/kiln38-review-base -O -S -o /tmp/opencode/task4-final3/argwalk/pre-base.s tests/kbench/argwalk.kiln
build/host/kiln -O -S -o /tmp/opencode/task4-final3/argwalk/current.s tests/kbench/argwalk.kiln
cmp /tmp/opencode/task4-final3/argwalk/pre-base.s /tmp/opencode/task4-final3/argwalk/current.s
sha256sum /tmp/opencode/task4-final3/argwalk/pre-base.s /tmp/opencode/task4-final3/argwalk/current.s
T2_TOOLS="$PWD/build/host" /tmp/opencode/kiln38-review-base -O -o root/tmp/task4-final3/argwalk/pre-base.bin tests/kbench/argwalk.kiln
T2_TOOLS="$PWD/build/host" build/host/kiln -O -o root/tmp/task4-final3/argwalk/current.bin tests/kbench/argwalk.kiln
qemu-arm ./host_linux -r root /tmp/task4-final3/argwalk/pre-base.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
qemu-arm ./host_linux -r root /tmp/task4-final3/argwalk/current.bin -l 42runner notes.txt -warn -z 7 input.raw -nohex 987654 -q --fast-mode -verbose
```

`cmp` exited 0. Both assembly files had SHA256
`1277004cc4aa1cdf92c313eef937c8a300605df8c5fb5648936c74ed619b6f1f`.
Both runs printed `check 758925`; the one-run times were 225 ms for the base
and 226 ms for the current build. These are observations, not stable timing
claims. The nested-loop fix caused no argwalk delta.

The serial preflight was `python3 tools/board.py run 'echo hi' 5`, which
returned `hi`. Another `make` was up to date. The focused board driver was:

```sh
python3 /tmp/opencode/task4-final3/board_ranges.py
```

It built all 30 range41-range50 binaries on plain, `-O`, and `-Os`, staged
them under `/tmp/kiln38-final3-3371937`, and ran them one at a time. All 27
runtime pins held: range41 exited 4; range42 and range44 exited 1 with
`kiln: index out of bounds: 1 (length 0)`; range43, range45, and range50 exited
2 with empty stdout; range47 and range48 exited 133 with exactly `b'\n'`; and
range49 exited 133 with empty stdout on every face. Range46 was compile-only
on all three faces. The full log is
`/tmp/opencode/task4-final3/board-ranges.log`.

Then:

```sh
python3 tools/bench_kiln.py --board --only argwalk
python3 tools/check_toolchain.py --selfhost
```

The argwalk board bench passed with equal digests across all four builds. Its
one-run observations were cc 15208 ms, cc `-O` 5691 ms, kiln 16808 ms, and
kiln `-O` 5753 ms. These are not stable benchmark claims.

Self-host ended with `ok: selfhost`. All seven tools rebuilt byte-identically:
cc 230296 bytes (27.9 s), as 82356 (7.6 s), ld 23777 (2.9 s), ar 14603
(2.1 s), nm 9453 (1.7 s), objdump 41710 (4.3 s), and kiln 378097 (260.3 s).
Board-built `test4` through `test12` and `test15` all passed. The complete log
is `/tmp/opencode/task4-final3/check-toolchain-selfhost.log`.
