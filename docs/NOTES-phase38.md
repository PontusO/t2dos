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
initializer left out. `writes` lists the names written between and in the
loop body. `calls`, `borrows`, `aliases`, and `nested` count between and in
the loop body (nested is body only). `guards` counts body indexes of the exact
form `fb[counter]` with direct base and counter symbols. `cfg=ok` means all
checks passed.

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
