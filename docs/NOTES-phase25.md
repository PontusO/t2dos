# NOTES-phase25: the dead-trap pricing probe - both faces, one gate menu

Phase: kiln phase 25, dead trap removal. Spec:
`docs/superpowers/specs/2026-12-17-kiln-phase25-dead-trap-removal-design.md`.
Probe: `tools/fingerprint_traps25.py` (read-only over the corpora; `make`
stays a no-op; imports `fingerprint_size24` and never modifies it).
Fixtures: `tests/probes/traps25/` (seven pins, expects hand-computed first).

Corpora (phase-24 corpus law, both faces, this head):
  - `-Os`: all 17 `src/kiln/apps/*.kiln` + 5 `tests/kbench/*.kiln` through
    `build/host/kiln -Os -S` into `build/fp24`, digest `8ca19deb525e4a2a990e18cb16477f25b0ee51fce252b4e8acc6e5df4bb6670c`. AUTHORITATIVE
    for the gate (the owner-set axis).
  - `-O`: the same sources through the same emit path with `-O` into
    `build/fp25o`, digest `6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a`. Printed beside it (FACE LAW): the -O goldens
    move with any rule change, so its counts exist before code moves.

Byte-equal law (the fingerprint_promote pattern): every fenced block below IS
the probe's printed output, byte for byte; regenerate with the command each
block prints and diff (proof recipe at the bottom).

What the probe prices (ceiling, not promise): dead const_idx trap sites
(fresh polarity table, `taken()`: bhs is >= unsigned, bhi is > unsigned,
bge..ble signed), their literal loaders (freed ONLY if the site's cmp is the
register's single reader across the WHOLE window, opinfo masks, fail closed
- the literal controller ruling), and shared raise-tail blocks (counted ONCE
per block; orphan only when every brancher is dead AND the nearest surviving
line above the run is the drain pop, an unconditional b, or a bx). Every
deleted line at its encoding size, cross-checked against the GNU assembler
oracle; a block with an uncovered line shape is REFUSED to price, never
guessed. Consecutive all-dead blocks merge into one run judged by the run
head. Refusal law like fp17: fail closed, concrete reason per site and block.

## Fixtures (the law pins, `--fixtures`)

```
dead         PASS  traps25: fns=1 sites=1 dead=1 live=0 unknown=0 site_bytes=6 loader_bytes=12 tail_blocks=1 tail_orphanable=1 tail_bytes=36 unpriced_blocks=0 unpriced_lines=0
fall         PASS  traps25: fns=1 sites=1 dead=1 live=0 unknown=0 site_bytes=6 loader_bytes=8 tail_blocks=1 tail_orphanable=0 tail_bytes=0 unpriced_blocks=0 unpriced_lines=0
live         PASS  traps25: fns=1 sites=1 dead=0 live=1 unknown=0 site_bytes=0 loader_bytes=0 tail_blocks=0 tail_orphanable=0 tail_bytes=0 unpriced_blocks=0 unpriced_lines=0
loader       PASS  traps25: fns=1 sites=1 dead=1 live=0 unknown=0 site_bytes=6 loader_bytes=4 tail_blocks=1 tail_orphanable=1 tail_bytes=36 unpriced_blocks=0 unpriced_lines=0
polarity     PASS  traps25: fns=1 sites=3 dead=2 live=1 unknown=0 site_bytes=12 loader_bytes=12 tail_blocks=2 tail_orphanable=2 tail_bytes=72 unpriced_blocks=0 unpriced_lines=0
shared       PASS  traps25: fns=1 sites=4 dead=3 live=1 unknown=0 site_bytes=18 loader_bytes=12 tail_blocks=1 tail_orphanable=1 tail_bytes=36 unpriced_blocks=0 unpriced_lines=0
unpriced     PASS  traps25: fns=1 sites=1 dead=1 live=0 unknown=0 site_bytes=6 loader_bytes=12 tail_blocks=1 tail_orphanable=0 tail_bytes=0 unpriced_blocks=1 unpriced_lines=18
fixtures: 7/7 PASS
```

## Column 1 - fresh deadness re-check and pricing, per file, both faces

Fresh re-check of the phase-24 column-2 claim at THIS head, plus the site /
loader / tail pricing. TAILS counts all-dead candidate blocks, ORPHAN those
that passed both guards and priced; UNP/UNP_L are refused-to-price blocks and
their line counts. Both faces, one table each:

```
traps25 column 1: fresh deadness re-check and pricing per file
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 1
face -Os  AUTHORITATIVE for the gate (owner-set axis)
corpus 8ca19deb525e4a2a990e18cb16477f25b0ee51fce252b4e8acc6e5df4bb6670c
FILE               SITES  DEAD LIVE UNK  SITE_B  LOAD_B  TAILS ORPHAN  TAIL_B  UNP UNP_L
apps/catk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cmpk.s            1     1    0   0       6       0      1      1      88    0     0
apps/cpk.s             1     1    0   0       6       0      1      1      84    0     0
apps/echok.s           0     0    0   0       0       0      0      0       0    0     0
apps/edit.s            2     2    0   0      12       0      1      1      88    0     0
apps/freek.s           0     0    0   0       0       0      0      0       0    0     0
apps/grepk.s           1     1    0   0       6       0      1      1      88    0     0
apps/headk.s           1     1    0   0       6       0      1      1      84    0     0
apps/hexdumpk.s       16    16    0   0      96       0      0      0       0    0     0
apps/lsk.s            15    15    0   0      90       0      1      1      84    0     0
apps/mkdirk.s          2     2    0   0      12       0      1      1      84    0     0
apps/mvk.s             0     0    0   0       0       0      0      0       0    0     0
apps/rmdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/rmk.s             1     1    0   0       6       0      1      1      84    0     0
apps/tailk.s           1     1    0   0       6       0      1      1      84    0     0
apps/wck.s             3     3    0   0      18       0      1      1      84    0     0
apps/writek.s          0     0    0   0       0       0      0      0       0    0     0
apps TOTAL            44    44    0   0     264       0     10     10     852    0     0
kbench (5 files)      53    53    0   0     318       0      0      0       0    0     0
TOTAL                 97    97    0   0     582       0     10     10     852    0     0
live const_idx sites: none (0)
unknown const_idx sites: none (0)
unpriced blocks: none (0) - every line of every candidate block is covered by the encoding law

traps25 column 1: fresh deadness re-check and pricing per file
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 1
face -O  printed beside it (FACE LAW, expected moved-pin counts before goldens move)
corpus 6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a
FILE               SITES  DEAD LIVE UNK  SITE_B  LOAD_B  TAILS ORPHAN  TAIL_B  UNP UNP_L
apps/catk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cmpk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cpk.s             1     1    0   0       6       0      1      1      84    0     0
apps/echok.s           0     0    0   0       0       0      0      0       0    0     0
apps/edit.s            2     2    0   0      12       0      1      1      88    0     0
apps/freek.s           0     0    0   0       0       0      0      0       0    0     0
apps/grepk.s           0     0    0   0       0       0      0      0       0    0     0
apps/headk.s           0     0    0   0       0       0      0      0       0    0     0
apps/hexdumpk.s       16    16    0   0      96       0      0      0       0    0     0
apps/lsk.s             0     0    0   0       0       0      0      0       0    0     0
apps/mkdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/mvk.s             0     0    0   0       0       0      0      0       0    0     0
apps/rmdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/rmk.s             0     0    0   0       0       0      0      0       0    0     0
apps/tailk.s           0     0    0   0       0       0      0      0       0    0     0
apps/wck.s             0     0    0   0       0       0      0      0       0    0     0
apps/writek.s          0     0    0   0       0       0      0      0       0    0     0
apps TOTAL            19    19    0   0     114       0      2      2     172    0     0
kbench (5 files)      16    16    0   0      96       0      0      0       0    0     0
TOTAL                 35    35    0   0     210       0      2      2     172    0     0
live const_idx sites: none (0)
unknown const_idx sites: none (0)
unpriced blocks: none (0) - every line of every candidate block is covered by the encoding law

```

## Column 2 - tail blocks, guards, bytes, and the concrete refusals

One row per tail block a dead site branches into (kept rows name blocks that
still have a live or non-site brancher, like hexdumpk kL19's 22 branchers).
Then the concrete per-block refusals and the per-site loader refusals, every
one naming the line that blocks the deletion:

```
traps25 column 2: tail blocks with dead branchers, guards, bytes and the concrete refusals
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 2
face -Os  AUTHORITATIVE for the gate (owner-set axis)
corpus 8ca19deb525e4a2a990e18cb16477f25b0ee51fce252b4e8acc6e5df4bb6670c
A block orphans when every brancher is a dead site (guard 1) and the nearest
surviving line above the run is the drain pop, an unconditional b or a bx (guard 2).
Consecutive all-dead blocks share one run, judged by the run head, never tail by tail.
FILE               TAIL    LINE  BR DEAD RUN-HEAD  ABOVE          STATUS       BYTES
apps/cmpk.s        kL32      526   1    1 kL32      pop	{r7, pc}   orphan          88
apps/cpk.s         kL27     1120   1    1 kL27      pop	{r7, pc}   orphan          84
apps/edit.s        kL509    8715   2    2 kL509     pop	{r7, pc}   orphan          88
apps/grepk.s       kL132    2386   1    1 kL132     pop	{r7, pc}   orphan          88
apps/headk.s       kL86     1264   1    1 kL86      pop	{r7, pc}   orphan          84
apps/hexdumpk.s    kL19      949  22   16 -         -              kept             0
apps/lsk.s         kL66     1894   3    3 kL66      pop	{r7, pc}   orphan          84
apps/lsk.s         kL79     1931  14   12 -         -              kept             0
apps/mkdirk.s      kL39      742   2    2 kL39      pop	{r7, pc}   orphan          84
apps/rmk.s         kL68     1518   1    1 kL68      pop	{r7, pc}   orphan          84
apps/tailk.s       kL86     1537   1    1 kL86      pop	{r7, pc}   orphan          84
apps/wck.s         kL56     1670   3    3 kL56      pop	{r7, pc}   orphan          84
kbench/argwalk.s   kL41     1589  26   25 -         -              kept             0
kbench/argwalk.s   kL67     1626  14   12 -         -              kept             0
kbench/hexfmt.s    kL46     1426  18   16 -         -              kept             0
block refusals (concrete, per block):
  apps/hexdumpk.s kL19: a live or non-site brancher still reaches it
  apps/lsk.s kL79: a live or non-site brancher still reaches it
  kbench/argwalk.s kL41: a live or non-site brancher still reaches it
  kbench/argwalk.s kL67: a live or non-site brancher still reaches it
  kbench/hexfmt.s kL46: a live or non-site brancher still reaches it
per-site loader refusals (single-reader law across the whole window):
  apps/cmpk.s line 396 bhs.w	kL32: loader for r0 kept, line 310 `str	r0, [r7, #-4]` reads r0 too
  apps/cmpk.s line 396 bhs.w	kL32: loader for r1 kept, line 315 `movt	r1, #0` reads r1 too
  apps/cpk.s line 335 bhs.w	kL27: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/cpk.s line 335 bhs.w	kL27: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7888 bhs.w	kL509: loader for r0 kept, line 7559 `movt	r0, #16` reads r0 too
  apps/edit.s line 7888 bhs.w	kL509: loader for r1 kept, line 7549 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7967 bhs.w	kL509: loader for r0 kept, line 7559 `movt	r0, #16` reads r0 too
  apps/edit.s line 7967 bhs.w	kL509: loader for r1 kept, line 7549 `str	r1, [r3]` reads r1 too
  apps/grepk.s line 1625 bhs.w	kL132: loader for r0 kept, line 962 `movt	r0, #16` reads r0 too
  apps/grepk.s line 1625 bhs.w	kL132: loader for r1 kept, line 952 `str	r1, [r3]` reads r1 too
  apps/headk.s line 920 bhs.w	kL86: loader for r0 kept, line 306 `movt	r0, #16` reads r0 too
  apps/headk.s line 920 bhs.w	kL86: loader for r1 kept, line 297 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/lsk.s line 1266 bhs.w	kL66: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1266 bhs.w	kL66: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1290 bhs.w	kL66: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1290 bhs.w	kL66: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1304 bhs.w	kL66: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1304 bhs.w	kL66: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1593 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1593 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1604 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1604 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1620 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1620 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1637 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1637 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1668 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1668 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1679 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1679 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1695 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1695 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1712 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1712 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1732 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1732 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1743 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1743 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1759 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1759 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/lsk.s line 1776 bhs.w	kL79: loader for r0 kept, line 1170 `str	r0, [r7, #-4]` reads r0 too
  apps/lsk.s line 1776 bhs.w	kL79: loader for r1 kept, line 1173 `movt	r1, #0` reads r1 too
  apps/mkdirk.s line 407 bhs.w	kL39: loader for r0 kept, line 13 `mov	r1, r0` reads r0 too
  apps/mkdirk.s line 407 bhs.w	kL39: loader for r1 kept, line 15 `cmp	r1, r0` reads r1 too
  apps/mkdirk.s line 596 bhs.w	kL39: loader for r0 kept, line 13 `mov	r1, r0` reads r0 too
  apps/mkdirk.s line 596 bhs.w	kL39: loader for r1 kept, line 15 `cmp	r1, r0` reads r1 too
  apps/rmk.s line 933 bhs.w	kL68: loader for r0 kept, line 755 `str	r0, [r7, #-4]` reads r0 too
  apps/rmk.s line 933 bhs.w	kL68: loader for r1 kept, line 758 `movt	r1, #0` reads r1 too
  apps/tailk.s line 925 bhs.w	kL86: loader for r0 kept, line 306 `movt	r0, #16` reads r0 too
  apps/tailk.s line 925 bhs.w	kL86: loader for r1 kept, line 297 `str	r1, [r3]` reads r1 too
  apps/wck.s line 693 bhs.w	kL56: loader for r0 kept, line 181 `movt	r0, #16` reads r0 too
  apps/wck.s line 693 bhs.w	kL56: loader for r1 kept, line 172 `str	r1, [r3]` reads r1 too
  apps/wck.s line 721 bhs.w	kL56: loader for r0 kept, line 181 `movt	r0, #16` reads r0 too
  apps/wck.s line 721 bhs.w	kL56: loader for r1 kept, line 172 `str	r1, [r3]` reads r1 too
  apps/wck.s line 879 bhs.w	kL56: loader for r0 kept, line 181 `movt	r0, #16` reads r0 too
  apps/wck.s line 879 bhs.w	kL56: loader for r1 kept, line 172 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 598 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 598 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 610 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 610 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 622 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 622 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 634 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 634 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 646 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 646 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 658 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 658 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 670 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 670 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 682 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 682 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 694 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 694 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 706 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 706 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 718 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 718 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 730 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 730 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 742 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 742 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 754 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 754 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 766 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 766 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 778 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 778 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 790 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 790 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 802 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 802 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 814 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 814 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 826 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 826 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 838 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 838 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 850 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 850 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 862 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 862 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 874 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 874 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 886 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 886 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 898 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 898 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 911 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 911 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 924 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 924 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 937 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 937 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 950 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 950 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 963 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 963 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 976 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 976 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 989 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 989 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1002 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1002 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1015 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1015 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1028 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1028 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1041 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1041 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 687 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 687 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 699 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 699 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 711 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 711 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 723 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 723 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 735 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 735 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 747 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 747 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 759 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 759 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 771 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 771 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 783 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 783 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 795 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 795 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 807 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 807 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 819 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 819 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 831 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 831 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 843 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 843 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 855 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 855 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 867 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 867 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too

traps25 column 2: tail blocks with dead branchers, guards, bytes and the concrete refusals
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 2
face -O  printed beside it (FACE LAW)
corpus 6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a
A block orphans when every brancher is a dead site (guard 1) and the nearest
surviving line above the run is the drain pop, an unconditional b or a bx (guard 2).
Consecutive all-dead blocks share one run, judged by the run head, never tail by tail.
FILE               TAIL    LINE  BR DEAD RUN-HEAD  ABOVE          STATUS       BYTES
apps/cpk.s         kL27     1120   1    1 kL27      pop	{r7, pc}   orphan          84
apps/edit.s        kL509    8606   2    2 kL509     pop	{r7, pc}   orphan          88
apps/hexdumpk.s    kL19      949  22   16 -         -              kept             0
kbench/hexfmt.s    kL46     1423  18   16 -         -              kept             0
block refusals (concrete, per block):
  apps/hexdumpk.s kL19: a live or non-site brancher still reaches it
  kbench/hexfmt.s kL46: a live or non-site brancher still reaches it
per-site loader refusals (single-reader law across the whole window):
  apps/cpk.s line 335 bhs.w	kL27: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/cpk.s line 335 bhs.w	kL27: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7782 bhs.w	kL509: loader for r0 kept, line 7453 `movt	r0, #16` reads r0 too
  apps/edit.s line 7782 bhs.w	kL509: loader for r1 kept, line 7443 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7861 bhs.w	kL509: loader for r0 kept, line 7453 `movt	r0, #16` reads r0 too
  apps/edit.s line 7861 bhs.w	kL509: loader for r1 kept, line 7443 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 684 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 684 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 696 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 696 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 708 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 708 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 720 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 720 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 732 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 732 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 744 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 744 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 756 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 756 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 768 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 768 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 780 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 780 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 792 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 792 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 804 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 804 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 816 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 816 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 828 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 828 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 840 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 840 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 852 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 852 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 864 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 864 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too

```

## Column 3 - gate arithmetic, the loader law tally, reconciliation

The apps `-Os` split and the pre-registered 0.03% gate floor arithmetic, the
loader single-reader tally with its clearly-labeled SENSITIVITY line, the
reconciliation against the phase-24 banked numbers (digest e390d186), and the
GNU-oracle footnote on phase 24's `subs` pricing:

```
traps25 column 3: gate arithmetic, the loader law tally and the phase-24 reconciliation
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 3
corpus 8ca19deb525e4a2a990e18cb16477f25b0ee51fce252b4e8acc6e5df4bb6670c    (face -Os, the fp24 digest law)
corpus 6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a    (face -O)

-Os (AUTHORITATIVE): 97 const_idx trap sites, 97 dead, 0 live, 0 unknown
  sites 582 B + loaders 0 B + orphan tails 852 B (10 blocks) = 1434 B ceiling
  apps split: sites 264 B + loaders 0 B + tails 852 B = 1116 B; kbench split: 318 B
  apps -Os .s ledger 555043 B (pinned); ceiling 0.2011% of the ledger; pre-registered gate floor 0.03% = 167 B
  these are ceilings, not promises: the shipping rule (Task 3) may name extra refusals (wmain, relocations) and delete less.

-O (printed beside it, FACE LAW): 35 const_idx trap sites, 35 dead, 0 live, 0 unknown
  sites 210 B + loaders 0 B + orphan tails 172 B (2 blocks) = 382 B ceiling; apps 286 B on a 551628 B ledger (0.0518%)

loader law tally (single reader across the WHOLE window, the literal controller ruling):
  -Os frees 0 loaders (0 B); 194 concrete loader refusals are listed in column 2
  -O frees 0 loaders (0 B); 70 concrete loader refusals
  SENSITIVITY (NOT counted above; phase-24 fiction-column precedent): if readers outside
  a loader's own lifetime (its line up to its cmp) did not block deletion, the law
  would free 194 register loaders / 1164 B on -Os and 70 / 420 B on -O.

reconciliation against the phase-24 banked numbers (NOTES-phase24 column 2,
banked digest e390d186):
  banked: 497 trap sites, of which 97 const_idx dead, avg 6.10 B, about 592 B
  fresh -Os at this head: 497 trap sites of all classes, 97 const_idx, 97 dead
  site bytes: 582 B measured vs 592 B forecast (the forecast rounded the 6.10 B/site average up)
  apps bytes: 264 B sites, 1116 B with the orphan tails vs the banked about 268 B
  the banked 97-dead claim: fresh counts say CONFIRMED, all 97 sites dead, zero live, zero unknown
  -O face: banked 455 sites / 93 const dead at the pre-rule-17 head; fresh 35 /
  35 at this head - rule 17 rewrote the -O face, so its moved-pin count moves too.

footnote (GNU oracle): phase-24 idiom pricing treats a 3-register `subs rX, rY, rZ`
as 4 B; arm-none-eabi-as encodes the all-lo8 form as 2 B. No const_idx site has
that shape (every corpus site is `cmp rN, rM` or `cmp rN, #imm`), so no number here
moves; only `other`-class site counts would differ from the phase-24 bank.

This probe only prices: it does not conclude the phase. The gate call is the
owner's, and Task 2/3 decide whether any byte actually moves.

```

## Reading the gate menu (plain English)

- All 97 banked dead const_idx sites are dead again at this head with the
  fresh polarity table: zero live, zero unknown. The bank holds.
- Sites alone are 582 B (apps 264 B). The new money in this phase is the
  orphaned tails: 10 whole raise blocks, 852 B, all in apps. Combined apps
  ceiling 1116 B = 0.2011% of the 555043 B apps ledger, well over the 167 B
  floor the owner pre-registered - as a ceiling only: the shipping rule may
  name extra refusals and delete less.
- Loaders free nothing: under the literal single-reader-across-the-window
  ruling every compared register is read elsewhere (the column-2 refusals
  name each line). The SENSITIVITY line shows what a lifetime-scoped reader
  rule would say; it is a what-if, counted nowhere.
- The -O face keeps 35 const_idx dead sites and 2 orphan tails (apps 286 B):
  rule 17 rewrote that face since phase 24 banked 455/93, so its moved-pin
  counts are these, not the banked ones.
- This probe prices; it does not conclude the phase. The gate call is the
  owner's and Tasks 2/3 decide whether any byte actually moves.

## Byte-equality proof recipe (independent of how the blocks were injected)

Extraction uses awk on the fenced blocks and diff against fresh probe runs;
no line is retyped and the extractor shares no code with the injector (each
command prints nothing when the block matches the probe):

    awk '/^## Column 1/{f=1;next} f&&/^```/{c++;next} f&&c==2{exit} f&&c==1' \
        docs/NOTES-phase25.md > /tmp/c1.note
    python3 tools/fingerprint_traps25.py --column 1 > /tmp/c1.probe
    diff /tmp/c1.note /tmp/c1.probe

(the same three lines for `## Column 2`, `## Column 3` and `## Fixtures`
with `--fixtures` in place of `--column N`).

## Gate menu (Task 2): the numbers, the choices, what GO buys

The gate the owner pre-registered for this phase: the apps `-Os` saving,
graded in ENCODING bytes at fired sites plus deleted tail blocks combined,
must reach 0.03% of the apps ledger = 167 B, or the phase is killed with its
measured numbers. The probe prints (column 3, verbatim, digests 8ca19deb /
6a2a674b):

```
-Os (AUTHORITATIVE): 97 const_idx trap sites, 97 dead, 0 live, 0 unknown
  sites 582 B + loaders 0 B + orphan tails 852 B (10 blocks) = 1434 B ceiling
  apps split: sites 264 B + loaders 0 B + tails 852 B = 1116 B; kbench split: 318 B
  apps -Os .s ledger 555043 B (pinned); ceiling 0.2011% of the ledger; pre-registered gate floor 0.03% = 167 B
  these are ceilings, not promises: the shipping rule (Task 3) may name extra refusals (wmain, relocations) and delete less.

-O (printed beside it, FACE LAW): 35 const_idx trap sites, 35 dead, 0 live, 0 unknown
  sites 210 B + loaders 0 B + orphan tails 172 B (2 blocks) = 382 B ceiling; apps 286 B on a 551628 B ledger (0.0518%)
```

The fresh deadness re-check confirmed the bank: all 97 const_idx sites dead,
zero live, zero unknown, so the gate menu carries no re-check surprise.

What the 1116 B ceiling can still lose before anything ships (all of it must
be attributed in the Task-3 receipt, nothing silently dropped):
  - the shipping rule may refuse shapes the probe cannot see (probe-invisible
    sites, wmain-class functions, relocation edges);
  - tail deletion needs BOTH guards at rule level (no branch into the block
    file-wide + no fallthrough-in, nearest surviving line above the dead run
    is the epilogue drain or an unconditional b/bx), re-checked on the rule's
    own line model, which may group runs differently than the probe;
  - loaders stay 0 B: 194 named refusals under the window-scope single-reader
    law; the lifetime-scoped what-if (1164 B) is counted nowhere per the
    ledger ruling.

Choices for the owner:
  1. GO: build rule 18 per the spec on `-Os` and `-O` (sites, shared orphan
     tails with the double guard, no loaders). Task 3 must end with the gate
     arithmetic recomputed from its OWN attributed KOPTFIRE lines: if the
     attributed apps total lands under 167 B the rule is killed by its own
     receipt, not shipped on the probe's promise.
  2. KILL: measured kill. The tables above go to HANDOVER as the closing
     record and rule 18 does not ship.

Waiting for the owner's ruling. Nothing in Tasks 3-4 happens without it.

## After rule 18: the probe re-run over the shipped compiler (2026-12-18)

Rule 18 shipped (`558f11c` + goldens `7260071`, gate report `3d6fccb`), so the
probe was re-run fresh: `--emit` regenerated BOTH faces' corpora with the
shipped kiln and every column below is byte-equal to the fresh print, stamped
at the new digests. The sections above stay exactly as the gate stamped them:
they are the pre-rule record at digests `8ca19deb...` / `6a2a674b...` and
were never rewritten.

New corpus digests (the after-state):
  - `-Os` (build/fp24): `fe2270fd641999856444047092828558f850dd78f76a7143c89c1ba434c9532e`
  - `-O` (build/fp25o): `6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a`,
    unchanged from the gate era: rule 18 fires nothing on `-O` on today's
    corpus, so the whole `-O` corpus is byte-for-byte what it was.

Fixtures still PASS 7/7 with the same numbers (the law they pin is unchanged).

The apps `-Os` `.s` ledger moved 555043 -> 552766 B (-2277 B), as the Task-3
gate report measured. The full probe run therefore stops at column 3's
ledger pin (`552766 B is not the pinned 555043 B`): the pin is the designed
tripwire, not a bug to re-pin away. Column 3's floor arithmetic belongs to
the pinned gate-era ledger, and the gate was already graded there (454 B of
attributed encodings vs the pre-registered 167 B floor). Columns 1 and 2 are
the after-state oracle and are stamped below.

What the after-state shows (`-Os` face; the rule fired 19 sites + 4 tails):
  - The four fired files are at zero: `cmpk` (1 site + tail kL32), `lsk`
    (15 + tail kL66), `mkdirk` (2 + tail kL39), `rmk` (1 + tail kL68). Their
    column-1 rows, their four orphan tails, the `lsk` kL79 kept-row (all 12
    of its dead branchers fired) and 38 loader-refusal lines (19 sites x 2
    registers) are gone from the new corpus; loader refusals 194 -> 156.
  - The surviving probe-dead sites are exactly the 25 apps sites the shipping
    run refused by name: cpk 1 (main->kL27), edit 2 (main->kL509), grepk 1
    (main->kL132), headk 1 (main->kL86), hexdumpk 16 (main->kL19), tailk 1
    (main->kL86), wck 3 (main->kL56). Every one is refused by the `wmain`
    guard: their trap checks sit in the entry window `main`, which the spec
    names as a valid refusal. The scratch `-DKOPT_TRACE` build prints a
    `KREF18 wmain <tail>` line for every candidate in `main`, all 25
    probe-dead sites included.
  - The six surviving `orphan` rows (cpk, edit, grepk, headk, tailk, wck)
    are orphanable under the probe's law but kept by the rule for the same
    wmain reason: a tail only dies with its last brancher, and those
    branchers all stand in `main`.
  - live 0, unknown 0 on both faces: unmoved, no live or unknown count
    moved anywhere.

The kbench split, the honesty check (the pre-rule split had 53 dead sites):
the kbench twins define `main` only (hexfmt's `extern fn argz` is a library
reference, not a window in the file), so every one of their 53 dead sites
sits in the entry window and rule 18's wmain guard refuses it. The after
state shows the twins unmoved, per file (the before column is the gate-era
column-2 DEAD census):

| file | -Os dead before | -Os dead after | named refusal |
|---|---|---|---|
| kbench/argwalk.s | 37 | 37 | `KREF18 wmain 41` x 26 lines (covers all branchers incl. the 25 probe-dead) and `KREF18 wmain 67` x 14 (12 dead), all in `main` |
| kbench/hexfmt.s | 16 | 16 | `KREF18 wmain 46` x 18 lines (16 probe-dead), all in `main` |
| checksum, linecount, wordfreq | 0 | 0 | no sites |

The trace build prints zero `KOPTFIRE 18` lines on all five twins: no kbench
site class survives without a named refusal and none fired. The `-O` face
likewise: 19 apps + 16 kbench dead sites (cpk 1, edit 2, hexdumpk 16,
hexfmt 16), all in `main` windows, the corpus digest itself unmoved.

Two banked probe-side minors folded in here (they move no number): the
column-2 bytes column is labeled `RUN-BYTES` (every member row of a merged
orphan run prints the full run bytes, so summing the column would
double-count), and the unreachable DIR/DAT `break` in the guard walk is
deleted (the loop condition alone ends the walk on a DIR/DAT line, which is
never in the deleted set). And one reader note for the Fixtures table above:
the `loader` row pins the two loader shapes apart, a lone `movw` loader
(4 B) that feeds nothing but its cmp and prices free, versus a `movw`/`movt`
pair (8 B) that a second compare also reads, which the single-reader law
refuses whole.

### After rule 18, column 1 (byte-equal to the fresh `--column 1` print)

```
traps25 column 1: fresh deadness re-check and pricing per file
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 1
face -Os  AUTHORITATIVE for the gate (owner-set axis)
corpus fe2270fd641999856444047092828558f850dd78f76a7143c89c1ba434c9532e
FILE               SITES  DEAD LIVE UNK  SITE_B  LOAD_B  TAILS ORPHAN  TAIL_B  UNP UNP_L
apps/catk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cmpk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cpk.s             1     1    0   0       6       0      1      1      84    0     0
apps/echok.s           0     0    0   0       0       0      0      0       0    0     0
apps/edit.s            2     2    0   0      12       0      1      1      88    0     0
apps/freek.s           0     0    0   0       0       0      0      0       0    0     0
apps/grepk.s           1     1    0   0       6       0      1      1      88    0     0
apps/headk.s           1     1    0   0       6       0      1      1      84    0     0
apps/hexdumpk.s       16    16    0   0      96       0      0      0       0    0     0
apps/lsk.s             0     0    0   0       0       0      0      0       0    0     0
apps/mkdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/mvk.s             0     0    0   0       0       0      0      0       0    0     0
apps/rmdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/rmk.s             0     0    0   0       0       0      0      0       0    0     0
apps/tailk.s           1     1    0   0       6       0      1      1      84    0     0
apps/wck.s             3     3    0   0      18       0      1      1      84    0     0
apps/writek.s          0     0    0   0       0       0      0      0       0    0     0
apps TOTAL            25    25    0   0     150       0      6      6     512    0     0
kbench (5 files)      53    53    0   0     318       0      0      0       0    0     0
TOTAL                 78    78    0   0     468       0      6      6     512    0     0
live const_idx sites: none (0)
unknown const_idx sites: none (0)
unpriced blocks: none (0) - every line of every candidate block is covered by the encoding law

traps25 column 1: fresh deadness re-check and pricing per file
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 1
face -O  printed beside it (FACE LAW, expected moved-pin counts before goldens move)
corpus 6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a
FILE               SITES  DEAD LIVE UNK  SITE_B  LOAD_B  TAILS ORPHAN  TAIL_B  UNP UNP_L
apps/catk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cmpk.s            0     0    0   0       0       0      0      0       0    0     0
apps/cpk.s             1     1    0   0       6       0      1      1      84    0     0
apps/echok.s           0     0    0   0       0       0      0      0       0    0     0
apps/edit.s            2     2    0   0      12       0      1      1      88    0     0
apps/freek.s           0     0    0   0       0       0      0      0       0    0     0
apps/grepk.s           0     0    0   0       0       0      0      0       0    0     0
apps/headk.s           0     0    0   0       0       0      0      0       0    0     0
apps/hexdumpk.s       16    16    0   0      96       0      0      0       0    0     0
apps/lsk.s             0     0    0   0       0       0      0      0       0    0     0
apps/mkdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/mvk.s             0     0    0   0       0       0      0      0       0    0     0
apps/rmdirk.s          0     0    0   0       0       0      0      0       0    0     0
apps/rmk.s             0     0    0   0       0       0      0      0       0    0     0
apps/tailk.s           0     0    0   0       0       0      0      0       0    0     0
apps/wck.s             0     0    0   0       0       0      0      0       0    0     0
apps/writek.s          0     0    0   0       0       0      0      0       0    0     0
apps TOTAL            19    19    0   0     114       0      2      2     172    0     0
kbench (5 files)      16    16    0   0      96       0      0      0       0    0     0
TOTAL                 35    35    0   0     210       0      2      2     172    0     0
live const_idx sites: none (0)
unknown const_idx sites: none (0)
unpriced blocks: none (0) - every line of every candidate block is covered by the encoding law

```

### After rule 18, column 2 (byte-equal to the fresh `--column 2` print)

```
traps25 column 2: tail blocks with dead branchers, guards, bytes and the concrete refusals
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 2
face -Os  AUTHORITATIVE for the gate (owner-set axis)
corpus fe2270fd641999856444047092828558f850dd78f76a7143c89c1ba434c9532e
A block orphans when every brancher is a dead site (guard 1) and the nearest
surviving line above the run is the drain pop, an unconditional b or a bx (guard 2).
Consecutive all-dead blocks share one run, judged by the run head, never tail by tail.
FILE               TAIL    LINE  BR DEAD RUN-HEAD  ABOVE          STATUS      RUN-BYTES
apps/cpk.s         kL27     1120   1    1 kL27      pop	{r7, pc}   orphan             84
apps/edit.s        kL509    8715   2    2 kL509     pop	{r7, pc}   orphan             88
apps/grepk.s       kL132    2386   1    1 kL132     pop	{r7, pc}   orphan             88
apps/headk.s       kL86     1264   1    1 kL86      pop	{r7, pc}   orphan             84
apps/hexdumpk.s    kL19      949  22   16 -         -              kept                0
apps/tailk.s       kL86     1537   1    1 kL86      pop	{r7, pc}   orphan             84
apps/wck.s         kL56     1670   3    3 kL56      pop	{r7, pc}   orphan             84
kbench/argwalk.s   kL41     1589  26   25 -         -              kept                0
kbench/argwalk.s   kL67     1626  14   12 -         -              kept                0
kbench/hexfmt.s    kL46     1426  18   16 -         -              kept                0
block refusals (concrete, per block):
  apps/hexdumpk.s kL19: a live or non-site brancher still reaches it
  kbench/argwalk.s kL41: a live or non-site brancher still reaches it
  kbench/argwalk.s kL67: a live or non-site brancher still reaches it
  kbench/hexfmt.s kL46: a live or non-site brancher still reaches it
per-site loader refusals (single-reader law across the whole window):
  apps/cpk.s line 335 bhs.w	kL27: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/cpk.s line 335 bhs.w	kL27: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7888 bhs.w	kL509: loader for r0 kept, line 7559 `movt	r0, #16` reads r0 too
  apps/edit.s line 7888 bhs.w	kL509: loader for r1 kept, line 7549 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7967 bhs.w	kL509: loader for r0 kept, line 7559 `movt	r0, #16` reads r0 too
  apps/edit.s line 7967 bhs.w	kL509: loader for r1 kept, line 7549 `str	r1, [r3]` reads r1 too
  apps/grepk.s line 1625 bhs.w	kL132: loader for r0 kept, line 962 `movt	r0, #16` reads r0 too
  apps/grepk.s line 1625 bhs.w	kL132: loader for r1 kept, line 952 `str	r1, [r3]` reads r1 too
  apps/headk.s line 920 bhs.w	kL86: loader for r0 kept, line 306 `movt	r0, #16` reads r0 too
  apps/headk.s line 920 bhs.w	kL86: loader for r1 kept, line 297 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/tailk.s line 925 bhs.w	kL86: loader for r0 kept, line 306 `movt	r0, #16` reads r0 too
  apps/tailk.s line 925 bhs.w	kL86: loader for r1 kept, line 297 `str	r1, [r3]` reads r1 too
  apps/wck.s line 693 bhs.w	kL56: loader for r0 kept, line 181 `movt	r0, #16` reads r0 too
  apps/wck.s line 693 bhs.w	kL56: loader for r1 kept, line 172 `str	r1, [r3]` reads r1 too
  apps/wck.s line 721 bhs.w	kL56: loader for r0 kept, line 181 `movt	r0, #16` reads r0 too
  apps/wck.s line 721 bhs.w	kL56: loader for r1 kept, line 172 `str	r1, [r3]` reads r1 too
  apps/wck.s line 879 bhs.w	kL56: loader for r0 kept, line 181 `movt	r0, #16` reads r0 too
  apps/wck.s line 879 bhs.w	kL56: loader for r1 kept, line 172 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 598 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 598 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 610 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 610 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 622 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 622 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 634 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 634 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 646 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 646 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 658 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 658 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 670 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 670 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 682 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 682 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 694 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 694 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 706 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 706 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 718 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 718 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 730 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 730 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 742 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 742 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 754 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 754 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 766 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 766 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 778 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 778 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 790 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 790 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 802 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 802 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 814 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 814 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 826 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 826 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 838 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 838 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 850 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 850 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 862 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 862 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 874 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 874 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 886 bhs.w	kL41: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 886 bhs.w	kL41: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 898 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 898 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 911 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 911 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 924 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 924 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 937 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 937 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 950 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 950 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 963 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 963 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 976 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 976 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 989 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 989 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1002 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1002 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1015 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1015 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1028 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1028 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/argwalk.s line 1041 bhs.w	kL67: loader for r0 kept, line 461 `movt	r0, #16` reads r0 too
  kbench/argwalk.s line 1041 bhs.w	kL67: loader for r1 kept, line 452 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 687 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 687 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 699 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 699 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 711 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 711 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 723 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 723 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 735 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 735 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 747 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 747 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 759 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 759 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 771 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 771 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 783 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 783 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 795 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 795 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 807 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 807 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 819 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 819 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 831 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 831 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 843 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 843 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 855 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 855 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 867 bhs.w	kL46: loader for r0 kept, line 462 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 867 bhs.w	kL46: loader for r1 kept, line 453 `str	r1, [r3]` reads r1 too

traps25 column 2: tail blocks with dead branchers, guards, bytes and the concrete refusals
regenerate: python3 tools/fingerprint_traps25.py --emit && python3 tools/fingerprint_traps25.py --column 2
face -O  printed beside it (FACE LAW)
corpus 6a2a674bfa1232a117b396776fcba3a80269e21ebc6c20fa01a6a08992f3dc3a
A block orphans when every brancher is a dead site (guard 1) and the nearest
surviving line above the run is the drain pop, an unconditional b or a bx (guard 2).
Consecutive all-dead blocks share one run, judged by the run head, never tail by tail.
FILE               TAIL    LINE  BR DEAD RUN-HEAD  ABOVE          STATUS      RUN-BYTES
apps/cpk.s         kL27     1120   1    1 kL27      pop	{r7, pc}   orphan             84
apps/edit.s        kL509    8606   2    2 kL509     pop	{r7, pc}   orphan             88
apps/hexdumpk.s    kL19      949  22   16 -         -              kept                0
kbench/hexfmt.s    kL46     1423  18   16 -         -              kept                0
block refusals (concrete, per block):
  apps/hexdumpk.s kL19: a live or non-site brancher still reaches it
  kbench/hexfmt.s kL46: a live or non-site brancher still reaches it
per-site loader refusals (single-reader law across the whole window):
  apps/cpk.s line 335 bhs.w	kL27: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/cpk.s line 335 bhs.w	kL27: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7782 bhs.w	kL509: loader for r0 kept, line 7453 `movt	r0, #16` reads r0 too
  apps/edit.s line 7782 bhs.w	kL509: loader for r1 kept, line 7443 `str	r1, [r3]` reads r1 too
  apps/edit.s line 7861 bhs.w	kL509: loader for r0 kept, line 7453 `movt	r0, #16` reads r0 too
  apps/edit.s line 7861 bhs.w	kL509: loader for r1 kept, line 7443 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 282 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 294 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 306 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 318 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 330 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 342 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 354 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 366 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 378 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 390 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 402 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 414 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 426 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 438 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 450 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r0 kept, line 20 `movt	r0, #16` reads r0 too
  apps/hexdumpk.s line 462 bhs.w	kL19: loader for r1 kept, line 11 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 684 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 684 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 696 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 696 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 708 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 708 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 720 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 720 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 732 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 732 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 744 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 744 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 756 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 756 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 768 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 768 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 780 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 780 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 792 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 792 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 804 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 804 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 816 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 816 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 828 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 828 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 840 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 840 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 852 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 852 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too
  kbench/hexfmt.s line 864 bhs.w	kL46: loader for r0 kept, line 459 `movt	r0, #16` reads r0 too
  kbench/hexfmt.s line 864 bhs.w	kL46: loader for r1 kept, line 450 `str	r1, [r3]` reads r1 too

```

## CLOSE receipt run (2026-12-18, head `3d6fccb`)

```
make                                   -> make: Nothing to be done for 'all'.
make check                             -> ok: 14 case(s)   (suite end, all green)
make ref && python3 tools/check_ref.py -> identical: 38, excluded (init code): 4,
                                          excluded (newer builtins): 12,
                                          excluded (static syntax): 1,
                                          different: 0 (rc 0)
python3 tools/check_kiln.py --pc       -> ok: 495 case(s)
python3 tools/check_kiln.py --opt-asm  -> ok: 17 app(s), 199 golden(s), 24 opt case(s)
                                          app .s size: 616585 -> 551628 bytes
                                          (-64957, -10.5%)
python3 tools/check_ports.py --pc        -> ok: 224 case(s), 4 fail (repo mount)
python3 tools/check_ports.py --pc --opt  -> ok: 448 case(s), 8 fail (repo mount)
python3 tools/check_edit.py --pc       -> ok: 14 case(s)
python3 tools/check_basic.py --pc      -> ok: 140 cases + asan: 140 cases, no leaks
python3 tools/check_libs.py            -> ok: 12 case(s)
python3 tools/bench_kiln.py --pc       -> ok: 5 twins, digests equal across all
                                          builds (qemu, best of 3 runs each)
```

The 4 `--pc` fails and their 8 `-O`-face twins are exactly the known ls
cases (dir-dates, dir-mixed, longname-1100, root-listing): listing-ORDER
diffs only, this mount's ext4 directory order against the bless machine's
(ladder register item 13, unchanged; NOT re-blessed). Full-matrix receipts
at this head from the clean copy at `/tmp/opencode/t2-clean` (rsync of this
tree, same `build/host/kiln`): `check_ports.py --pc`
`ok: 228 case(s), 0 fail, 0 signal death(s), 0 timeout(s)` and
`check_ports.py --pc --opt`
`ok: 456 case(s), 0 fail, 0 signal death(s), 0 timeout(s)`.

Re-verified faces and the bootstrap receipt:

```
./src/compiler/cc -I src/kiln -o k1.bin $(src/kiln/*.c)   (twice)
cmp k1.bin k2.bin && cmp k1.bin root/bin/kiln.bin -> identical (committed-cc double build)
sha256sum root/bin/kiln.bin -> 1549717f... (full: 1549717ff7f3b38d63abae3167a8d373da51a
                          15977de98189adc22f58811a441), 414263 B (the shipped face)
sha256sum root/bin/editk.bin -> 227f09f8... 37865 B (frozen, unmoved)
sha256sum build/lib/libt2.a  -> c90178bb... 2874 B  (frozen, unmoved)
```

Byte-equality proof for the two After-rule-18 blocks (same awk recipe as
above, independent of how the blocks were injected; each command prints
nothing):

    awk '/^### After rule 18, column 1/{f=1;next} f&&/^```/{c++;next} \
         f&&c==2{exit} f&&c==1' docs/NOTES-phase25.md > /tmp/n1
    python3 tools/fingerprint_traps25.py --column 1 > /tmp/p1
    diff /tmp/n1 /tmp/p1
    (the same three lines for `### After rule 18, column 2` with --column 2)

The Fixtures block above still diffs clean against a fresh `--fixtures` run
(7/7, same numbers), so the only tables that needed re-stamping are the two
stamped in the After section. `git diff` over this close-out shows ZERO
removed lines in this file: the gate-era sections are byte-identical records.

The probe minors folded in this pass (label `RUN-BYTES`, dead `break`
deleted, fixtures reader note): they move no number, and the After tables
are stamped from the post-minor prints. The remaining deferred minor from
the ledger (the "final review:" label wording in NOTES-phase24/HANDOVER
0aj. and the sz24fp header comment) is NOT in this close-out's scope and
goes to the whole-branch final review.

Board legs stay owner-gated and are NOT part of this phase's plan.
