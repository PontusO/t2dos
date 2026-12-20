# NOTES-phase26: the speed probe - static hot-loop diff, both -O faces

Phase: kiln phase 26, speed probe. Spec:
`docs/superpowers/specs/2026-12-18-kiln-phase26-speed-probe-design.md`.
Probe: `tools/probe_speed26.py` (read-only; `make` stays a no-op; imports
`tools/bench_kiln.py` `build()` for the exact five-face build path and never
modifies it). Fixtures: `tests/probes/speed26/` (five classification pins,
plus sixteen synthetic split-gate pins under `splitcases/`, expects
hand-computed first).

Task 0 is PROBE-ONLY: it prices nothing (PRICE LAW - the tool counts
instructions per iteration and trip counts from the twin sources, never
time or cycles) and changes nothing under src/, root/ or tests/kbench/.

Two sources of truth, kept apart on purpose:
  - the curated loop table inside the tool (back edges read off the twin
    sources next to both -O faces, per face; a stale curation FAILS the run,
    it cannot pass quietly), and
  - the tagged instruction counts, which the tool derives from the listing.

Loops present on one face only (kiln `argcopy`, cc `isweep`/`strlen`) print
their span on that side and `-` on the other, with no class diff. Back edges
outside every named loop print as untracked rows with a curated kind
(runtime = linked helper region below wmain, setup = runs before
t0 = millis(), output = the check/time prints after the timed window); they
are reported, not attributed.

Byte-equal law (the NOTES-phase25 pattern): every fenced block below IS the
probe's printed output, byte for byte; regenerate with the command each
block prints and diff (proof recipe at the bottom). The `compilers:` line in
every static block stamps the sha12 of the host cc and kiln that built the
faces, and the `twin ...` line stamps the sha12 of the two face .bin files
the rows were read from.

Discovered classes (named by per-twin discovery order, NOT a fixed global
taxonomy): the numbers mean "first, second ... class discovered in THIS
twin block", so the same label can carry different content per twin.
DISCOVERED_1 is the stable-named class: the bounds-trap guard pair (cmp +
b.cc into the raise stub, run every iteration on the kiln side; phase 25
left the kbench sites wmain-refused, so they execute). DISCOVERED_2 is the
per-twin residual pool: whatever the seed matchers did not claim, and its
shape varies per twin - linecount/wordfreq/argwalk show the `ite eq /
moveq / movne` boolean remat plus `adds` recompute on the kiln side, while
hexfmt's stamped block shows the opposite direction (9/16 -7, a cc-side
address recompute of `add.w adds addw`). Each twin block prints its own
quoted signature lines; trust those, not the label.

Outer rows are net: a named loop's per-iteration count subtracts the slots
of every named nested child loop, so parent and child never double-count.

For the kernel-corpus task: key kernels on each twin block's quoted
signature (the printed mnemonics and example lines), not on the class
label alone.

## Fixtures (`python3 tools/probe_speed26.py --fixtures`)

```
addr      PASS addr kiln 0x0..0xa 6 cc 0x0..0x6 3 addr 2/0 +2 width_b 2/1 +1 tab 0/1 -1
disc      PASS disc kiln 0x0..0xe 7 cc 0x0..0xe 6 spill 1/0 +1 branch 2/1 +1 DISCOVERED_1 2/0 +2 DISCOVERED_2 1/4 -3
licm      PASS licm kiln 0x0..0x14 8 cc 0x0..0x6 4 licm 3/0 +3 branch 2/1 +1
mul       PASS mul kiln 0x0..0x6 3 cc 0x0..0x8 5 mul 1/2 -1
spill     PASS spill kiln 0x0..0x12 10 cc 0x0..0x4 3 spill 5/0 +5 branch 2/1 +1
fixtures: 5/5 PASS
```

## Static checksum (`python3 tools/probe_speed26.py --static --twin checksum`)

```
regenerate: python3 tools/probe_speed26.py --static --twin checksum
compilers: cc d581279434d1  kiln 1d39ee217963

twin checksum  kiln_O checksum_ko.bin 46cafd7d4aab  cc_O checksum_co.bin 0c5337349a0d
loop passes   trip C=2000 (checksum.c:31)                         kiln 0xaa4..0xb4a 18    cc 0xde..0x134 9       licm 3/2 +1 addr 1/0 +1 width_w 1/0 +1 spill 9/3 +6 branch 0/2 -2 DISCOVERED_1 2/0 +2
loop roll     trip per-byte (checksum.c:32)                       kiln 0xac0..0xb30 39    cc 0xee..0x12a 20      licm 6/4 +2 addr 1/0 +1 spill 21/5 +16 tab 0/1 -1 DISCOVERED_1 2/0 +2
untracked checksum_ko 0xee..0x104   8 slots (runtime, not attributed)
untracked checksum_ko 0x1aa..0x1c0   8 slots (runtime, not attributed)
untracked checksum_ko 0x1fc..0x236  22 slots (runtime, not attributed)
untracked checksum_ko 0x28e..0x2a4   8 slots (runtime, not attributed)
untracked checksum_ko 0x23a..0x30c  75 slots (runtime, not attributed)
untracked checksum_ko 0x4d0..0x4e6   8 slots (runtime, not attributed)
untracked checksum_ko 0x47e..0x542  74 slots (runtime, not attributed)
untracked checksum_ko 0x434..0x5aa 139 slots (runtime, not attributed)
untracked checksum_ko 0x852..0x85e   5 slots (runtime, not attributed)
untracked checksum_ko 0x88c..0x898   5 slots (runtime, not attributed)
untracked checksum_ko 0x966..0x9d0  37 slots (setup, not attributed)
untracked checksum_ko 0x8ee..0xa00  94 slots (setup, not attributed)
untracked checksum_ko 0x8ee..0xa4a 122 slots (setup, not attributed)
untracked checksum_ko 0xdae..0xdda  17 slots (output, not attributed)
untracked checksum_ko 0xde4..0xdfa  10 slots (output, not attributed)
untracked checksum_ko 0xe52..0xe68   8 slots (output, not attributed)
untracked checksum_co 0x56..0x9a  29 slots (setup, not attributed)
DISCOVERED_1 (first seen in loop passes): bounds trap guard run every pass (cmp + b.cc into the raise stub)
    0xaae: cmp      r1, r0
    0xab0: bge.w    0xb4e
```

## Static linecount (`python3 tools/probe_speed26.py --static --twin linecount`)

```
regenerate: python3 tools/probe_speed26.py --static --twin linecount
compilers: cc d581279434d1  kiln 1d39ee217963

twin linecount  kiln_O linecount_ko.bin 8b2a59482448  cc_O linecount_co.bin ea69e1a003db
loop passes   trip C=900 (linecount.c:29)                         kiln 0xac4..0xc4e 26    cc 0xe6..0x1b8 14      licm 6/5 +1 addr 1/0 +1 width_w 1/0 +1 spill 14/5 +9
loop scan     trip per-byte (linecount.c:31)                      kiln 0xb00..0xc34 112   cc 0x106..0x1ae 66     licm 15/7 +8 addr 2/0 +2 width_w 1/0 +1 spill 41/13 +28 tab 0/1 -1 branch 15/14 +1 DISCOVERED_1 2/0 +2 DISCOVERED_2 24/21 +3
untracked linecount_ko 0xee..0x104   8 slots (runtime, not attributed)
untracked linecount_ko 0x1aa..0x1c0   8 slots (runtime, not attributed)
untracked linecount_ko 0x1fc..0x236  22 slots (runtime, not attributed)
untracked linecount_ko 0x28e..0x2a4   8 slots (runtime, not attributed)
untracked linecount_ko 0x23a..0x30c  75 slots (runtime, not attributed)
untracked linecount_ko 0x4d0..0x4e6   8 slots (runtime, not attributed)
untracked linecount_ko 0x47e..0x542  74 slots (runtime, not attributed)
untracked linecount_ko 0x434..0x5aa 139 slots (runtime, not attributed)
untracked linecount_ko 0x852..0x85e   5 slots (runtime, not attributed)
untracked linecount_ko 0x88c..0x898   5 slots (runtime, not attributed)
untracked linecount_ko 0x966..0x9d0  37 slots (setup, not attributed)
untracked linecount_ko 0x8ee..0xa00  94 slots (setup, not attributed)
untracked linecount_ko 0x8ee..0xa4a 122 slots (setup, not attributed)
untracked linecount_ko 0xf1e..0xf4a  17 slots (output, not attributed)
untracked linecount_ko 0xf54..0xf6a  10 slots (output, not attributed)
untracked linecount_ko 0xfc2..0xfd8   8 slots (output, not attributed)
untracked linecount_co 0x58..0xa4  33 slots (setup, not attributed)
DISCOVERED_1 (first seen in loop scan): bounds trap guard run every pass (cmp + b.cc into the raise stub)
    0xb22: cmp      r0, r1
    0xb24: bcs.w    0xd94
DISCOVERED_2 (first seen in loop scan): residual shapes: adds ite moveq movne
    0xb56: adds     r0, r1, r0
    0xb7e: ite      eq
    0xb80: moveq    r0, #1
    (+21 more)
```

## Static hexfmt (`python3 tools/probe_speed26.py --static --twin hexfmt`)

```
regenerate: python3 tools/probe_speed26.py --static --twin hexfmt
compilers: cc d581279434d1  kiln 1d39ee217963

twin hexfmt  kiln_O hexfmt_ko.bin 79bfb98e2dd9  cc_O hexfmt_co.bin 1af3329add4c
loop passes   trip C=300 (hexfmt.c:35)                            kiln 0xd38..0x1026 22   cc 0x206..0x37e 11     licm 5/4 +1 addr 1/0 +1 width_w 1/0 +1 spill 11/3 +8 branch 0/2 -2 DISCOVERED_1 2/0 +2
loop fmt      trip per-byte (hexfmt.c:37)                         kiln 0xd64..0x100c 225  cc 0x21e..0x374 110    licm 43/26 +17 addr 12/7 +5 width_b 11/8 +3 width_w 1/0 +1 spill 107/31 +76 tab 0/6 -6 DISCOVERED_1 22/0 +22 DISCOVERED_2 9/16 -7
untracked hexfmt_ko 0xee..0x104   8 slots (runtime, not attributed)
untracked hexfmt_ko 0x1aa..0x1c0   8 slots (runtime, not attributed)
untracked hexfmt_ko 0x1fc..0x236  22 slots (runtime, not attributed)
untracked hexfmt_ko 0x28e..0x2a4   8 slots (runtime, not attributed)
untracked hexfmt_ko 0x23a..0x30c  75 slots (runtime, not attributed)
untracked hexfmt_ko 0x4d0..0x4e6   8 slots (runtime, not attributed)
untracked hexfmt_ko 0x47e..0x542  74 slots (runtime, not attributed)
untracked hexfmt_ko 0x434..0x5aa 139 slots (runtime, not attributed)
untracked hexfmt_ko 0x852..0x85e   5 slots (runtime, not attributed)
untracked hexfmt_ko 0x88c..0x898   5 slots (runtime, not attributed)
untracked hexfmt_ko 0x8c6..0x8d2   5 slots (runtime, not attributed)
untracked hexfmt_ko 0x900..0x90c   5 slots (runtime, not attributed)
untracked hexfmt_ko 0xbfa..0xc64  37 slots (setup, not attributed)
untracked hexfmt_ko 0xb82..0xc94  94 slots (setup, not attributed)
untracked hexfmt_ko 0xb82..0xcde 122 slots (setup, not attributed)
untracked hexfmt_ko 0x1332..0x135e  17 slots (output, not attributed)
untracked hexfmt_ko 0x1368..0x137e  10 slots (output, not attributed)
untracked hexfmt_ko 0x13d6..0x13ec   8 slots (output, not attributed)
untracked hexfmt_co 0x176..0x1c4  31 slots (setup, not attributed)
DISCOVERED_1 (first seen in loop passes): bounds trap guard run every pass (cmp + b.cc into the raise stub)
    0xd42: cmp      r1, r0
    0xd44: bge.w    0x102a
DISCOVERED_2 (first seen in loop fmt): residual shapes: add.w adds addw
    0x22a: addw     r2, r4, #1
    0x240: add.w    r1, r9, r1
    0x244: adds     r0, r1, r5
    (+13 more)
```

## Static wordfreq (`python3 tools/probe_speed26.py --static --twin wordfreq`)

```
regenerate: python3 tools/probe_speed26.py --static --twin wordfreq
compilers: cc d581279434d1  kiln 1d39ee217963

twin wordfreq  kiln_O wordfreq_ko.bin 64811021c15c  cc_O wordfreq_co.bin 7743ea0841db
loop passes   trip C=300 (wordfreq.c:38)                          kiln 0xcec..0x10b4 22   cc 0x156..0x30e 10     licm 4/3 +1 addr 2/0 +2 width_w 2/0 +2 spill 10/3 +7
loop cntinit  trip nt resets per pass (wordfreq.c:39)             kiln 0xd08..0xd50 25    cc 0x166..0x192 16     licm 5/2 +3 spill 12/4 +8 DISCOVERED_1 2/0 +2
loop scan     trip per-byte (wordfreq.c:41)                       kiln 0xd60..0x109a 95   cc 0x19a..0x304 57     licm 11/6 +5 addr 4/0 +4 width_w 3/0 +3 spill 33/12 +21 tab 0/1 -1 DISCOVERED_1 2/0 +2
loop table    trip nt slots per scan byte (wordfreq.c:52)         kiln 0xe3e..0xf0c 77    cc 0x21c..0x250 20     licm 10/1 +9 addr 1/0 +1 spill 24/6 +18 tab 0/1 -1 branch 13/10 +3 DISCOVERED_1 2/0 +2 DISCOVERED_2 19/1 +18
loop match    trip per matched byte (wordfreq.c:55)               kiln 0xf2c..0x108a 65   cc 0x25e..0x2fc 35     licm 12/5 +7 addr 4/3 +1 width_w 4/3 +1 spill 26/9 +17 tab 0/2 -2 branch 5/4 +1 DISCOVERED_1 6/0 +6
loop cntadd   trip per full match (wordfreq.c:57)                 kiln 0xf70..0x100c 55   cc 0x290..0x2ca 23     licm 8/2 +6 addr 3/0 +3 width_b 2/1 +1 width_w 1/0 +1 spill 23/11 +12 tab 0/1 -1 branch 5/4 +1 DISCOVERED_1 6/0 +6
untracked wordfreq_ko 0xee..0x104   8 slots (runtime, not attributed)
untracked wordfreq_ko 0x1aa..0x1c0   8 slots (runtime, not attributed)
untracked wordfreq_ko 0x1fc..0x236  22 slots (runtime, not attributed)
untracked wordfreq_ko 0x28e..0x2a4   8 slots (runtime, not attributed)
untracked wordfreq_ko 0x23a..0x30c  75 slots (runtime, not attributed)
untracked wordfreq_ko 0x4d0..0x4e6   8 slots (runtime, not attributed)
untracked wordfreq_ko 0x47e..0x542  74 slots (runtime, not attributed)
untracked wordfreq_ko 0x434..0x5aa 139 slots (runtime, not attributed)
untracked wordfreq_ko 0x88c..0x898   5 slots (runtime, not attributed)
untracked wordfreq_ko 0x8c6..0x8d2   5 slots (runtime, not attributed)
untracked wordfreq_ko 0x900..0x90c   5 slots (runtime, not attributed)
untracked wordfreq_ko 0x93a..0x946   5 slots (runtime, not attributed)
untracked wordfreq_ko 0x974..0x980   5 slots (runtime, not attributed)
untracked wordfreq_ko 0x9ae..0x9ba   5 slots (runtime, not attributed)
untracked wordfreq_ko 0x9da..0xae4  92 slots (setup, not attributed)
untracked wordfreq_ko 0xa60..0xac0  35 slots (setup, not attributed)
untracked wordfreq_ko 0xbae..0xc18  37 slots (setup, not attributed)
untracked wordfreq_ko 0xb36..0xc48  94 slots (setup, not attributed)
untracked wordfreq_ko 0xb36..0xc92 122 slots (setup, not attributed)
untracked wordfreq_ko 0x10cc..0x113c  39 slots (output, not attributed)
untracked wordfreq_ko 0x1496..0x14c2  17 slots (output, not attributed)
untracked wordfreq_ko 0x14cc..0x14e2  10 slots (output, not attributed)
untracked wordfreq_ko 0x153a..0x1550   8 slots (output, not attributed)
untracked wordfreq_co 0x32..0x46   8 slots (runtime, not attributed)
untracked wordfreq_co 0x4e..0x6e  14 slots (runtime, not attributed)
untracked wordfreq_co 0x40..0x82  25 slots (runtime, not attributed)
untracked wordfreq_co 0xc8..0x114  33 slots (setup, not attributed)
untracked wordfreq_co 0x31c..0x32e   7 slots (output, not attributed)
untracked wordfreq_co 0x32a..0x35e  18 slots (output, not attributed)
DISCOVERED_1 (first seen in loop cntinit): bounds trap guard run every pass (cmp + b.cc into the raise stub)
    0xd20: cmp      r0, r1
    0xd22: bcs.w    0x1216
DISCOVERED_2 (first seen in loop table): residual shapes: adds ite moveq movne
    0xe96: ite      eq
    0xe98: moveq    r0, #1
    0xe9a: movne    r0, #0
    (+16 more)
```

## Static argwalk (`python3 tools/probe_speed26.py --static --twin argwalk`)

```
regenerate: python3 tools/probe_speed26.py --static --twin argwalk
compilers: cc d581279434d1  kiln 1d39ee217963

twin argwalk  kiln_O argwalk_ko.bin 13b8bbafbd34  cc_O argwalk_co.bin 6120d57f8ee0
loop argv     trip C=250000 (argwalk.c:38)                        kiln 0xb2c..0xf1a 154   cc 0x278..0x416 10     licm 32/3 +29 addr 7/0 +7 mul 2/0 +2 width_b 3/0 +3 width_w 16/0 +16 spill 38/3 +35 branch 15/2 +13 DISCOVERED_1 6/0 +6 DISCOVERED_2 21/1 +20
loop isweep   trip words x passes (argwalk.c:39)                  kiln -                  cc 0x28c..0x2a0 8    
loop argcopy  trip per word, kiln copies each argv word (argwalk.kiln) kiln 0xb86..0xbd2 29    cc -                 
loop strlen   trip per word (argwalk.c:42)                        kiln -                  cc 0x2b2..0x2c4 8    
loop opt6     trip NT slots per word (argwalk.c:44)               kiln 0xc44..0xd84 61    cc 0x29a..0x40c 47     licm 9/12 -3 addr 2/3 -1 width_b 0/3 -3 width_w 2/0 +2 spill 26/12 +14 tab 0/3 -3 branch 6/5 +1 DISCOVERED_1 2/0 +2 DISCOVERED_2 9/3 +6
loop strcmp   trip per compared byte (argwalk.c:47)               kiln 0xc94..0xd22 51    cc 0x2e2..0x36c 50     addr 3/0 +3 mul 0/2 -2 width_b 2/1 +1 width_w 3/2 +1 spill 19/17 +2 tab 0/3 -3 branch 5/6 -1 DISCOVERED_1 6/0 +6
loop atoi     trip per digit-leading word (argwalk.c:54)          kiln 0xe20..0xebe 58    cc 0x3b4..0x3f0 25     licm 7/2 +5 width_w 2/0 +2 spill 25/10 +15 tab 0/1 -1 branch 7/6 +1 DISCOVERED_1 2/0 +2 DISCOVERED_2 9/3 +6
untracked argwalk_ko 0xee..0x104   8 slots (runtime, not attributed)
untracked argwalk_ko 0x1aa..0x1c0   8 slots (runtime, not attributed)
untracked argwalk_ko 0x1fc..0x236  22 slots (runtime, not attributed)
untracked argwalk_ko 0x28e..0x2a4   8 slots (runtime, not attributed)
untracked argwalk_ko 0x23a..0x30c  75 slots (runtime, not attributed)
untracked argwalk_ko 0x514..0x520   5 slots (runtime, not attributed)
untracked argwalk_ko 0x54e..0x55a   5 slots (runtime, not attributed)
untracked argwalk_ko 0x588..0x594   5 slots (runtime, not attributed)
DISCOVERED_1 (first seen in loop argv): bounds trap guard run every pass (cmp + b.cc into the raise stub)
    0xc10: cmp      r0, r2
    0xc12: bcs.w    0x10c0
    0xdac: cmp      r0, r2
    (+3 more)
DISCOVERED_2 (first seen in loop argv): residual shapes: adds ite moveq movge movgt movle movlt movne
    0xc24: ite      eq
    0xc26: moveq    r0, #1
    0xc28: movne    r0, #0
    (+18 more)
```

## Split harness (`python3 tools/probe_speed26.py --splits`)

Task 1 is instrument 2 and PROBE-ONLY in the same way as task 0: it prices
nothing (qemu is smoke; the card times in task 4), and its committed parts
are the generator, the gates and the pinned cases below.

Mechanical generation: `build/kb26/split/{twin}.{c,kiln}` are derived from
the read-only twins in `tests/kbench/` by inserting `pg_t_<loop> = millis();`
immediately before a whole hot loop and `pg_v2 = millis() - pg_t_<loop>;
pg_<loop> = pg_<loop> + pg_v2;` immediately after it. The twin's `check` and
`time` lines survive exactly (the time value only passes through a variable,
so `bench_kiln`'s `time (-?\d+)` regex still reads it), and the split twin
prints one extra `time <band> <ms>` line per phase after them. No twin,
golden or `tools/bench_kiln.py` byte moves; scratch is `build/kb26/` only.

Which loops get wrapped (whole source loops per dialect, chosen from the
Task 0 map, not blind table rows): checksum `roll` in `passes`, linecount
`scan` in `passes`, hexfmt `fmt` in `passes`, wordfreq `cntinit` and `scan`
in `passes`, argwalk `argv` only. wordfreq's `table`/`match`/`cntadd` and
argwalk's `opt6`/`strcmp`/`atoi`/`strlen`/`argcopy` ride inside their
ancestor's band: a wrap there would fire `millis()` per token or per word
per pass and price the instrument, not the loop. Band names are the Task 0
loop names so the attribution tool can tie a band to a loop's static classes.

Bands partition the split twin's own `time` line EXACTLY: each wrapped leaf
prints its total, a wrapped parent with wrapped children prints
`<parent>_net` (parent minus children), and `outside` = time minus the root
loop. If the bands ever stop summing to the `time` line the sums gate
refuses the face (`REFUSED sums ... entry refused consumable no`).

The three gates are pinned by sixteen synthetic cases in
`tests/probes/speed26/splitcases/` (expects hand-computed before any gate
worked; the `--splitcases` block is their byte-equal output):

  - digest: a split twin whose `check` differs from the reference (the gcc
    native build, the same referee `bench_kiln` uses) is REFUSED: nonzero
    exit, a refusal line, and the manifest entry is `status: refused` with
    nothing consumable under it. A split twin that changed behavior is
    never reported with a caveat.
  - coarse phases: a phase may only wrap a WHOLE loop - its anchor must
    match exactly one source line, that line must be a while/for header,
    and the span must close as one braced block or one statement. An
    anchor on a statement inside a loop body (which would call `millis()`
    per iteration) is refused at generation, and nested phases must nest:
    an inverted tree is refused too.
  - overhead: the phase totals must reproduce the unmodified twin's
    same-face time. Deviation = round(|sum-unmod| x 100 / unmod); more
    than 5% prints `OVERHEAD <twin>_<face> <pct>` and marks the twin
    suspect in the manifest, so the attribution inherits the flag (task
    4 enforces the card side). `unmod = 0` prints `SKIP`: no pct exists
    against zero. Hand-computed pins: 106/100 flags at 6, 105/100 passes
    at 5, 103/100 passes, 95/100 passes at -5, 94/100 flags at -6,
    80/100 flags at -20.

Refusal kinds, recorded per face in the manifest: `generation` (fine-grained
or stale anchor, tree violation), `build` (a compiler refused the scratch
source), `run` (nonzero exit under the harness), `gate` (digest or sums).
Any refusal makes the run exit nonzero; only `status: ok` entries are
consumable by LEG A.

Wrap budget, and why argwalk splits at `argv` only: every wrap pair costs
two `millis()` calls plus a handful of arithmetic ops, and the card's cost
per call becomes a measured number via the Kcal kernel (task 2). When the
qemu smoke still had `isweep` wrapped (250000 entries per run) every argwalk
face ran far over the 5% budget, with the surplus matching the predicted
wrap cost almost ms for ms; per-pass-level wraps (300 to 2000 entries) sat
inside noise on most faces. So the wrapped set never goes deeper than one
level under the main loop, and argwalk's in-sweep shapes get priced by the
microkernels instead - that is instrument 3's job, and an honest argv-vs-
outside split is still printed for argwalk. If a card leg still flags a
twin OVERHEAD the knob is mechanical: delete that wrap's row from the
tool's SPLITS table and regenerate; the manifest carries `wraps` per band
so LEG A can check each band against the calibrated `millis()` cost.

`--splits` builds all four faces per twin through `bench_kiln`'s exact build
path (imported read-only), then runs each split twin AND the unmodified twin
once under qemu-arm/host_linux with the standard argv and the fixture staged
at `/tmp/kb26`, asserts digest equality, and prints every timing line labeled
`SMOKE` - it claims nothing (CARD LAW). qemu single runs are noisy, so a
SMOKE run may legitimately print OVERHEAD (it flagged a few kiln faces on
one machine, best-of-3 on the card is the real test); no qemu table lands
in these NOTES.

Manifest schema, `build/kb26/split/manifest.json` (top level: `tool`,
`compilers` with cc and kiln sha256, `fixture_sha`, `twins` with each
twin's reference check, band list and smoke suspect flag, `entries`; the
LEG A journal keys on the entry `bin_sha`). Trimmed example - a sample,
not a stamped table:

```json
{
 "id": "wordfreq_co", "twin": "wordfreq", "face": "co", "kind": "split",
 "status": "ok",
 "src": "build/kb26/split/wordfreq.c", "bin": "build/kb26/split/wordfreq_co.bin",
 "bin_sha": "09f854d1240e4dbb...", "face_sha": "d581279434d14647...",
 "check": "check 643549",
 "phases": [{"band": "cntinit", "wraps": 300}, {"band": "scan", "wraps": 300},
            {"band": "passes_net", "wraps": 1}, {"band": "outside", "wraps": 0}],
 "smoke": {"time": 219, "unmod": 218,
           "bands": {"cntinit": 1, "scan": 217, "passes_net": 0, "outside": 1},
           "overhead": "OK wordfreq_co sum 219 unmod 218 pct 0"}
}
```

Regenerate everything the scratch holds (sources, all twenty binaries, the
manifest, the digest assertions): `python3 tools/probe_speed26.py --splits`.

## Split cases (`python3 tools/probe_speed26.py --splitcases`)

```
coarse_dup       PASS REFUSED coarse dup anchor matches 2 lines (not unique)
coarse_inverted  PASS REFUSED coarse argv parent 4-4 inside child 2-6
coarse_multiline_ok PASS WRAPS scan lines 2-5
coarse_nested_ok PASS TREE passes contains roll
coarse_ok        PASS WRAPS roll lines 3-3
coarse_stmt      PASS REFUSED coarse inner anchor is not a whole-loop header (fine-grained phase)
digest_mutated   PASS REFUSED digest synth_ko got check 999 want check 12345 entry refused consumable no
digest_ok        PASS ACCEPT synth_ko check 12345 win 100 sum 100 bands roll passes_net outside
overhead_minus20 PASS OVERHEAD synth -20 SUSPECT
overhead_minus5  PASS OK synth sum 95 unmod 100 pct -5
overhead_minus6  PASS OVERHEAD synth -6 SUSPECT
overhead_plus3   PASS OK synth sum 103 unmod 100 pct 3
overhead_plus5   PASS OK synth sum 105 unmod 100 pct 5
overhead_plus6   PASS OVERHEAD synth 6 SUSPECT
overhead_skip    PASS SKIP synth unmod 0
sums_mismatch    PASS REFUSED sums synth_ko phases 90 win 100 entry refused consumable no
splitcases: 16/16 PASS
```

## Byte-equality proof recipe

Each block is extracted with awk (independent of the injector) and diffed
against a fresh tool run. Every diff below printed nothing at write time:

```sh
for t in checksum linecount hexfmt wordfreq argwalk; do
    awk -v s="^## Static $t " '$0 ~ s {f=1;next} f&&/^```/{c++;next} f&&c==2{exit} f&&c==1' \
        docs/NOTES-phase26.md > /tmp/s.note
    python3 tools/probe_speed26.py --static --twin $t > /tmp/s.probe
    diff /tmp/s.note /tmp/s.probe || echo "MISMATCH $t"
done
awk '/^## Fixtures/{f=1;next} f&&/^```/{c++;next} f&&c==2{exit} f&&c==1' \
    docs/NOTES-phase26.md > /tmp/f.note
python3 tools/probe_speed26.py --fixtures > /tmp/f.probe
diff /tmp/f.note /tmp/f.probe
awk '/^## Split cases/{f=1;next} f&&/^```/{c++;next} f&&c==2{exit} f&&c==1' \
    docs/NOTES-phase26.md > /tmp/sc.note
python3 tools/probe_speed26.py --splitcases > /tmp/sc.probe
diff /tmp/sc.note /tmp/sc.probe
```

## Kernel corpus and the LEG A runner (Task 2, settled - do not re-derive)

Thirteen kernel pairs + two mutant pins live in
`tests/probes/speed26/kernels/`; digests were hand-derived (derive.py,
seed 31*argc+7 = 69) BEFORE any build and are pinned in the `.expect`
files. Rebuild + gate + manifest: `python3 tools/probe_speed26.py
--kernels` (green: 13 pairs parity-clean, Mfold and Mtrip refused). One
real catch: Kcall.kiln had trip 1000000 vs the .c 1200000 - the gate
caught it, corpus fixed. Kcal cycle stamps come from each face's own
curated disassembly block (co 6 instr/iter 0x36..0x42; ko 14 instr/iter
0x528..0x54e - kiln -O left the countdown in a stack slot, itself a
discovered-class datum) and ride in kernel-manifest under `kcal`.

LEG A session: `python3 tools/probe_speed26.py --leg-a` (real card - Task
4 runs it; Task 3 is the PC-side `--attrib`; NEVER run it from a probe
task), rehearsal `--leg-a --dry`
(no board, FakeRunner, PASS archived in build/kb26/dry/). Journal
/tmp/opencode/legA26.jsonl, one fsynced line per finished binary {id,
bin_sha, face_sha, runs[3], best_ms, ts, tag}; resume only on identical
bin_sha AND face_sha; torn tail dropped, that binary re-runs; interior
corruption refuses the whole journal; a refused kernel stops the session
before staging. Plan order: 10 baseline re-times, Kcal co/ko, then
kernels, then the split -O faces (46 timed faces; Task 1's split entries
carry no `timed` key, so plan() times split co/ko by default, and the dry
walk FAILS if a plan carries zero splits). Final step hashes only
/bin/{cc,kiln}.bin
against the shipped faces; a mismatch voids the leg. Unit tests:
`python3 tests/probes/speed26/test_lega26.py` (9, no board). After a
real session, copy the journal + results into build/kb26/ at once (the
/tmp path does not always outlive a process here).
