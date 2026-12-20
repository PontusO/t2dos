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
loop cntadd   trip per full match (wordfreq.c:56)                 kiln 0xf70..0x100c 55   cc 0x290..0x2ca 23     licm 8/2 +6 addr 3/0 +3 width_b 2/1 +1 width_w 1/0 +1 spill 23/11 +12 tab 0/1 -1 branch 5/4 +1 DISCOVERED_1 6/0 +6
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

## LEG A card session (legA26-20261220-033230, Task 4)

Commands, in this order, from a clean tree at cdfff62:
`python3 tools/probe_speed26.py --splits` (digest gate green, manifest
fresh), `python3 tools/probe_speed26.py --kernels` (13 pairs parity-
clean, 2 mutant pins refused, Kcal stamps fresh), then
`python3 tools/probe_speed26.py --leg-a` on the iLabs Challenger 2350.
46 timed faces, no hang, no resume needed; final step confirmed card
/bin/cc.bin d7257891/230296 and /bin/kiln.bin 1549717f/414263 match the
shipped faces, so the leg stands. Journal + results archived into
`tests/probes/speed26/legA26/` (raw copies also in build/kb26/legA/).

### In-session baselines and calibration

Machine-generated by `python3 tests/probes/speed26/legA-baseline-table.py`
from the archived journal; regenerate and diff printed nothing:

```
session legA26-20261220-033230
journal tests/probes/speed26/legA26/legA26.jsonl d21a3802ab81
results tests/probes/speed26/legA26/legA26-results.json 8d7a448aff95
card cc.bin d7257891/230296 B OK; card kiln.bin 1549717f/414263 B OK (end-of-leg hash check)
id            best_ms  runs
Kcal_co           4698  [4698, 4699, 4698]
Kcal_ko          12752  [12754, 12753, 12752]
base_argwalk_co    5660  [5661, 5660, 5661]
base_argwalk_ko   13486  [13486, 13487, 13486]
base_checksum_co   14640  [14641, 14641, 14640]
base_checksum_ko   23355  [23355, 23355, 23355]
base_hexfmt_co    8044  [8044, 8045, 8046]
base_hexfmt_ko   14879  [14879, 14880, 14880]
base_linecount_co   10761  [10762, 10764, 10761]
base_linecount_ko   17637  [17638, 17637, 17639]
base_wordfreq_co    6106  [6107, 6106, 6108]
base_wordfreq_ko   13396  [13397, 13396, 13397]
TOTAL cc -O 45211 ms; kiln -O 82753 ms; ratio x1.83
```

Against the 2026-12-18 recorded baseline (total 45246/83043, x1.84):
this session says 45211/82753, x1.83. Per twin x2.38/2.36 argwalk,
x1.60/1.59 checksum, x1.85/1.84 hexfmt, x1.64/1.67 linecount,
x2.19/2.21 wordfreq. Same machine, same faces, session-to-session
ratio drift <= 0.03. The wordfreq_ko smoke anomaly (qemu split face
ran -27..-31% FASTER than unmodified) does NOT reproduce on the card:
split ko 13406 vs baseline 13396 (+0.07%). The build-gate SUSPECT flag
is carried into the table honestly, and the card says the qemu swing
was qemu. One real instrument note: checksum co split ran -7.5% under
its own baseline (SUSPECT); digests equal, so behavior is unchanged -
band-window codegen/layout on the co face, worth remembering when
reading the checksum band deltas.

### Attribution table (full card run)

`regenerate: python3 tools/probe_speed26.py --attrib --journal
tests/probes/speed26/legA26/legA26.jsonl --results tests/probes/
speed26/legA26/legA26-results.json` (exit 1 by design - the GROSS rows
below); fresh run diffed byte-identical against this block:

```
regenerate: python3 tools/probe_speed26.py --attrib
attrib session legA26-20261220-033230 46 entries compilers cc d581279434d1 kiln 1d39ee217963
calib co 700000000 model cycles / 4698 ms = 149.000 MHz (instrs 6/iter iters 100000000 loop 0x36..0x42 face d581279434d1)
calib ko 1500000000 model cycles / 12752 ms = 117.629 MHz (instrs 14/iter iters 100000000 loop 0x528..0x54e face 1d39ee217963)
kernel Kaddr iters 1536000 co 342 ms ko 861 ms delta 519 ms = 0.000338 ms/iter, 32.8 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kaddrlicm iters 1536000 co 353 ms ko 893 ms delta 540 ms = 0.000352 ms/iter, 34.1 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kbranch iters 1152000 co 284 ms ko 735 ms delta 451 ms = 0.000391 ms/iter, 38.3 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kbyte iters 1408000 co 256 ms ko 720 ms delta 464 ms = 0.000330 ms/iter, 33.1 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kcall iters 1200000 co 741 ms ko 1220 ms delta 479 ms = 0.000399 ms/iter, 27.6 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kguard iters 2160000 co 396 ms ko 972 ms delta 576 ms = 0.000267 ms/iter, 25.6 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kguardlicm iters 1800000 co 343 ms ko 846 ms delta 503 ms = 0.000279 ms/iter, 26.9 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Klicm iters 2304000 co 404 ms ko 823 ms delta 419 ms = 0.000182 ms/iter, 15.9 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kmul iters 1000000 co 180 ms ko 261 ms delta 81 ms = 0.000081 ms/iter, 3.9 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kremat iters 1088000 co 372 ms ko 885 ms delta 513 ms = 0.000472 ms/iter, 44.7 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Kspill iters 320000 co 624 ms ko 1130 ms delta 506 ms = 0.001581 ms/iter, 124.8 cycles/iter @co d581279434d1 + ko 1d39ee217963
kernel Ktab iters 1152000 co 411 ms ko 873 ms delta 462 ms = 0.000401 ms/iter, 36.0 cycles/iter @co d581279434d1 + ko 1d39ee217963
gap argwalk co 5660 ko 13486 gap 7826 ms
price argwalk argv DISCOVERED_1 Kguard iters 250000 x 0.000267 ms/iter = 66.667 ms | 6404071 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv DISCOVERED_2 Kremat iters 250000 x 0.000472 ms/iter = 117.877 ms | 11184163 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv addr Kaddr iters 250000 x 0.000338 ms/iter = 84.473 ms | 8190165 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv branch Kbranch iters 250000 x 0.000391 ms/iter = 97.873 ms | 9579242 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv licm Klicm iters 250000 x 0.000182 ms/iter = 45.464 ms | 3972712 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv mul Kmul iters 250000 x 0.000081 ms/iter = 20.250 ms | 970286 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv spill Kspill iters 250000 x 0.001581 ms/iter = 395.312 ms | 31206712 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk argv width_b Kbyte iters 250000 x 0.000330 ms/iter = 82.386 ms | 8265040 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk argv width_w width_w 16/0 +16 (no kernel isolates this class)
price argwalk opt6 DISCOVERED_1 Kguard iters 18000000 x 0.000267 ms/iter = 4800.000 ms | 461093124 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk opt6 DISCOVERED_2 Kremat iters 18000000 x 0.000472 ms/iter = 8487.132 ms | 805259710 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk opt6 addr kernel Kaddr prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price argwalk opt6 branch Kbranch iters 18000000 x 0.000391 ms/iter = 7046.875 ms | 689705426 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk opt6 licm kernel Klicm prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price argwalk opt6 spill Kspill iters 18000000 x 0.001581 ms/iter = 28462.500 ms | 2246883293 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk opt6 tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED argwalk opt6 width_b kernel Kbyte prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED argwalk opt6 width_w width_w 2/0 +2 (no kernel isolates this class)
price argwalk strcmp DISCOVERED_1 Kguard iters 7250000 x 0.000267 ms/iter = 1933.333 ms | 185718064 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk strcmp addr Kaddr iters 7250000 x 0.000338 ms/iter = 2449.707 ms | 237514798 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk strcmp branch kernel Kbranch prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED argwalk strcmp mul kernel Kmul prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price argwalk strcmp spill Kspill iters 7250000 x 0.001581 ms/iter = 11464.062 ms | 904994660 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk strcmp tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price argwalk strcmp width_b Kbyte iters 7250000 x 0.000330 ms/iter = 2389.205 ms | 239686165 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk strcmp width_w width_w 3/2 +1 (no kernel isolates this class)
price argwalk atoi DISCOVERED_1 Kguard iters 2500000 x 0.000267 ms/iter = 666.667 ms | 64040712 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk atoi DISCOVERED_2 Kremat iters 2500000 x 0.000472 ms/iter = 1178.768 ms | 111841626 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk atoi branch Kbranch iters 2500000 x 0.000391 ms/iter = 978.733 ms | 95792420 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk atoi licm Klicm iters 2500000 x 0.000182 ms/iter = 454.644 ms | 39727122 cycles @co d581279434d1 + ko 1d39ee217963
price argwalk atoi spill Kspill iters 2500000 x 0.001581 ms/iter = 3953.125 ms | 312067124 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED argwalk atoi tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED argwalk atoi width_w width_w 2/0 +2 (no kernel isolates this class)
UNPRICED argwalk argv interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED argwalk opt6 interaction addr+licm: constituent addr is carried lighter while the interaction prices kiln-lighter: the shapes disagree
UNPRICED argwalk argv interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED argwalk opt6 interaction guard+licm: constituent licm is carried lighter while the interaction prices kiln-lighter: the shapes disagree
UNPRICED argwalk atoi interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
INTERACTION argwalk negative-coherence -67349.054 ms (isolated prices 75175.054 overshoot the gap 7826; attribution capped at the gap)
attributed argwalk 7826.000 of gap 7826 ms coverage 100.0%
split argwalk co 5639 ko 13354 delta 7715 predicted 75175.054 mismatch 874.4%
GROSS argwalk predicted 75175.054 vs split delta 7715 mismatch 874.4% over the 25% gross threshold: report and investigate, never averaged away
band argwalk argv co 5639 ko 13353 delta 7714 predicted 75175.054 mismatch 874.5%
GROSS argwalk band argv predicted 75175.054 vs delta 7714 mismatch 874.5% over the 25% gross threshold: report and investigate, never averaged away
band argwalk outside co 0 ko 1 delta 1 predicted - (no priced rows)
gap checksum co 14640 ko 23355 gap 8715 ms
price checksum passes DISCOVERED_1 Kguard iters 2000 x 0.000267 ms/iter = 0.533 ms | 51233 cycles @co d581279434d1 + ko 1d39ee217963
price checksum passes addr Kaddr iters 2000 x 0.000338 ms/iter = 0.676 ms | 65521 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED checksum passes branch kernel Kbranch prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price checksum passes licm Klicm iters 2000 x 0.000182 ms/iter = 0.364 ms | 31782 cycles @co d581279434d1 + ko 1d39ee217963
price checksum passes spill Kspill iters 2000 x 0.001581 ms/iter = 3.163 ms | 249654 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED checksum passes width_w width_w 1/0 +1 (no kernel isolates this class)
price checksum roll DISCOVERED_1 Kguard iters 55076000 x 0.000267 ms/iter = 14686.933 ms | 1410842494 cycles @co d581279434d1 + ko 1d39ee217963
price checksum roll addr Kaddr iters 55076000 x 0.000338 ms/iter = 18609.664 ms | 1804326207 cycles @co d581279434d1 + ko 1d39ee217963
price checksum roll licm Klicm iters 55076000 x 0.000182 ms/iter = 10015.991 ms | 875204392 cycles @co d581279434d1 + ko 1d39ee217963
price checksum roll spill Kspill iters 55076000 x 0.001581 ms/iter = 87088.925 ms | 6874963568 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED checksum roll tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED checksum passes interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED checksum roll interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED checksum passes interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED checksum roll interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
INTERACTION checksum negative-coherence -121691.249 ms (isolated prices 130406.249 overshoot the gap 8715; attribution capped at the gap)
attributed checksum 8715.000 of gap 8715 ms coverage 100.0%
OVERHEAD checksum co split 13545 baseline 14640 pct -7.5 SUSPECT
split checksum co 13545 ko 23770 delta 10225 predicted 130406.249 mismatch 1175.4% SUSPECT
GROSS checksum predicted 130406.249 vs split delta 10225 mismatch 1175.4% over the 25% gross threshold: report and investigate, never averaged away
band checksum roll co 13524 ko 23753 delta 10229 predicted 130401.514 mismatch 1174.8%
GROSS checksum band roll predicted 130401.514 vs delta 10229 mismatch 1174.8% over the 25% gross threshold: report and investigate, never averaged away
band checksum passes_net co 21 ko 16 delta -5 predicted 4.735 mismatch 194.7%
GROSS checksum band passes_net predicted 4.735 vs delta -5 mismatch 194.7% over the 25% gross threshold: report and investigate, never averaged away
band checksum outside co 0 ko 1 delta 1 predicted - (no priced rows)
gap hexfmt co 8044 ko 14879 gap 6835 ms
price hexfmt passes DISCOVERED_1 Kguard iters 300 x 0.000267 ms/iter = 0.080 ms | 7685 cycles @co d581279434d1 + ko 1d39ee217963
price hexfmt passes addr Kaddr iters 300 x 0.000338 ms/iter = 0.101 ms | 9828 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED hexfmt passes branch kernel Kbranch prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price hexfmt passes licm Klicm iters 300 x 0.000182 ms/iter = 0.055 ms | 4767 cycles @co d581279434d1 + ko 1d39ee217963
price hexfmt passes spill Kspill iters 300 x 0.001581 ms/iter = 0.474 ms | 37448 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED hexfmt passes width_w width_w 1/0 +1 (no kernel isolates this class)
price hexfmt fmt DISCOVERED_1 Kguard iters 8261400 x 0.000267 ms/iter = 2203.040 ms | 211626374 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED hexfmt fmt DISCOVERED_2 DISCOVERED_2 9/16 -7 cc-side address recompute (add.w/adds/addw): the kiln side is LIGHTER here and no kernel isolates the cc-side recompute shape (curated shape the kernel corpus does not isolate)
price hexfmt fmt addr Kaddr iters 8261400 x 0.000338 ms/iter = 2791.450 ms | 270648931 cycles @co d581279434d1 + ko 1d39ee217963
price hexfmt fmt licm Klicm iters 8261400 x 0.000182 ms/iter = 1502.399 ms | 131280659 cycles @co d581279434d1 + ko 1d39ee217963
price hexfmt fmt spill Kspill iters 8261400 x 0.001581 ms/iter = 13063.339 ms | 1031244535 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED hexfmt fmt tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price hexfmt fmt width_b Kbyte iters 8261400 x 0.000330 ms/iter = 2722.507 ms | 273123211 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED hexfmt fmt width_w width_w 1/0 +1 (no kernel isolates this class)
UNPRICED hexfmt passes interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED hexfmt fmt interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED hexfmt passes interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED hexfmt fmt interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
INTERACTION hexfmt negative-coherence -15448.444 ms (isolated prices 22283.444 overshoot the gap 6835; attribution capped at the gap)
attributed hexfmt 6835.000 of gap 6835 ms coverage 100.0%
split hexfmt co 7994 ko 14664 delta 6670 predicted 22283.444 mismatch 234.1%
GROSS hexfmt predicted 22283.444 vs split delta 6670 mismatch 234.1% over the 25% gross threshold: report and investigate, never averaged away
band hexfmt fmt co 7990 ko 14663 delta 6673 predicted 22282.734 mismatch 233.9%
GROSS hexfmt band fmt predicted 22282.734 vs delta 6673 mismatch 233.9% over the 25% gross threshold: report and investigate, never averaged away
band hexfmt passes_net co 4 ko 1 delta -3 predicted 0.710 mismatch 123.7%
GROSS hexfmt band passes_net predicted 0.710 vs delta -3 mismatch 123.7% over the 25% gross threshold: report and investigate, never averaged away
band hexfmt outside co 0 ko 0 delta 0 predicted - (no priced rows)
gap linecount co 10761 ko 17637 gap 6876 ms
price linecount passes addr Kaddr iters 900 x 0.000338 ms/iter = 0.304 ms | 29485 cycles @co d581279434d1 + ko 1d39ee217963
price linecount passes licm Klicm iters 900 x 0.000182 ms/iter = 0.164 ms | 14302 cycles @co d581279434d1 + ko 1d39ee217963
price linecount passes spill Kspill iters 900 x 0.001581 ms/iter = 1.423 ms | 112344 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED linecount passes width_w width_w 1/0 +1 (no kernel isolates this class)
price linecount scan DISCOVERED_1 Kguard iters 24784200 x 0.000267 ms/iter = 6609.120 ms | 634879122 cycles @co d581279434d1 + ko 1d39ee217963
price linecount scan DISCOVERED_2 Kremat iters 24784200 x 0.000472 ms/iter = 11685.933 ms | 1108762095 cycles @co d581279434d1 + ko 1d39ee217963
price linecount scan addr Kaddr iters 24784200 x 0.000338 ms/iter = 8374.349 ms | 811946793 cycles @co d581279434d1 + ko 1d39ee217963
price linecount scan branch Kbranch iters 24784200 x 0.000391 ms/iter = 9702.842 ms | 949655401 cycles @co d581279434d1 + ko 1d39ee217963
price linecount scan licm Klicm iters 24784200 x 0.000182 ms/iter = 4507.196 ms | 393841976 cycles @co d581279434d1 + ko 1d39ee217963
price linecount scan spill Kspill iters 24784200 x 0.001581 ms/iter = 39190.016 ms | 3093733606 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED linecount scan tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED linecount scan width_w width_w 1/0 +1 (no kernel isolates this class)
UNPRICED linecount passes interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED linecount scan interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED linecount scan interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
INTERACTION linecount negative-coherence -73195.347 ms (isolated prices 80071.347 overshoot the gap 6876; attribution capped at the gap)
attributed linecount 6876.000 of gap 6876 ms coverage 100.0%
split linecount co 10812 ko 17574 delta 6762 predicted 80071.347 mismatch 1084.1%
GROSS linecount predicted 80071.347 vs split delta 6762 mismatch 1084.1% over the 25% gross threshold: report and investigate, never averaged away
band linecount scan co 10803 ko 17569 delta 6766 predicted 80069.456 mismatch 1083.4%
GROSS linecount band scan predicted 80069.456 vs delta 6766 mismatch 1083.4% over the 25% gross threshold: report and investigate, never averaged away
band linecount passes_net co 9 ko 4 delta -5 predicted 1.891 mismatch 137.8%
GROSS linecount band passes_net predicted 1.891 vs delta -5 mismatch 137.8% over the 25% gross threshold: report and investigate, never averaged away
band linecount outside co 0 ko 1 delta 1 predicted - (no priced rows)
gap wordfreq co 6106 ko 13396 gap 7290 ms
price wordfreq passes addr Kaddr iters 300 x 0.000338 ms/iter = 0.101 ms | 9828 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq passes licm Klicm iters 300 x 0.000182 ms/iter = 0.055 ms | 4767 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq passes spill Kspill iters 300 x 0.001581 ms/iter = 0.474 ms | 37448 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED wordfreq passes width_w width_w 2/0 +2 (no kernel isolates this class)
price wordfreq cntinit DISCOVERED_1 Kguard iters 2400 x 0.000267 ms/iter = 0.640 ms | 61479 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq cntinit licm Klicm iters 2400 x 0.000182 ms/iter = 0.436 ms | 38138 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq cntinit spill Kspill iters 2400 x 0.001581 ms/iter = 3.795 ms | 299584 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq scan DISCOVERED_1 Kguard iters 8261400 x 0.000267 ms/iter = 2203.040 ms | 211626374 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq scan addr Kaddr iters 8261400 x 0.000338 ms/iter = 2791.450 ms | 270648931 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq scan licm Klicm iters 8261400 x 0.000182 ms/iter = 1502.399 ms | 131280659 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq scan spill Kspill iters 8261400 x 0.001581 ms/iter = 13063.339 ms | 1031244535 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED wordfreq scan tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED wordfreq scan width_w width_w 3/0 +3 (no kernel isolates this class)
price wordfreq table DISCOVERED_1 Kguard iters 11664000 x 0.000267 ms/iter = 3110.400 ms | 298788344 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq table DISCOVERED_2 Kremat iters 11664000 x 0.000472 ms/iter = 5499.662 ms | 521808292 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq table addr Kaddr iters 11664000 x 0.000338 ms/iter = 3941.156 ms | 382120359 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq table branch Kbranch iters 11664000 x 0.000391 ms/iter = 4566.375 ms | 446929116 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq table licm Klicm iters 11664000 x 0.000182 ms/iter = 2121.188 ms | 185350861 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq table spill Kspill iters 11664000 x 0.001581 ms/iter = 18443.700 ms | 1455980374 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED wordfreq table tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price wordfreq match DISCOVERED_1 Kguard iters 5270400 x 0.000267 ms/iter = 1405.440 ms | 135008067 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq match addr Kaddr iters 5270400 x 0.000338 ms/iter = 1780.819 ms | 172661792 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq match branch Kbranch iters 5270400 x 0.000391 ms/iter = 2063.325 ms | 201945749 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq match licm Klicm iters 5270400 x 0.000182 ms/iter = 958.463 ms | 83751130 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq match spill Kspill iters 5270400 x 0.001581 ms/iter = 8333.820 ms | 657887428 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED wordfreq match tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
UNPRICED wordfreq match width_w width_w 4/3 +1 (no kernel isolates this class)
price wordfreq cntadd DISCOVERED_1 Kguard iters 1122300 x 0.000267 ms/iter = 299.280 ms | 28749156 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq cntadd addr Kaddr iters 1122300 x 0.000338 ms/iter = 379.215 ms | 36767291 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq cntadd branch Kbranch iters 1122300 x 0.000391 ms/iter = 439.373 ms | 43003133 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq cntadd licm Klicm iters 1122300 x 0.000182 ms/iter = 204.099 ms | 17834300 cycles @co d581279434d1 + ko 1d39ee217963
price wordfreq cntadd spill Kspill iters 1122300 x 0.001581 ms/iter = 1774.637 ms | 140093173 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED wordfreq cntadd tab kernel Ktab prices the kiln-heavier direction, this loop carries it lighter: the shapes disagree
price wordfreq cntadd width_b Kbyte iters 1122300 x 0.000330 ms/iter = 369.849 ms | 37103418 cycles @co d581279434d1 + ko 1d39ee217963
UNPRICED wordfreq cntadd width_w width_w 1/0 +1 (no kernel isolates this class)
UNPRICED wordfreq passes interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq scan interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq table interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq match interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq cntadd interaction addr+licm: the paired kernel costs less than its isos (-0.000168 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq cntinit interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq scan interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq table interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq match interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
UNPRICED wordfreq cntadd interaction guard+licm: the paired kernel costs less than its isos (-0.000169 ms/iter): sub-additive, no synergy to price
INTERACTION wordfreq negative-coherence -67966.527 ms (isolated prices 75256.527 overshoot the gap 7290; attribution capped at the gap)
attributed wordfreq 7290.000 of gap 7290 ms coverage 100.0%
OVERHEAD wordfreq ko carried: the split build gate flagged it SUSPECT
split wordfreq co 6116 ko 13406 delta 7290 predicted 75256.527 mismatch 932.3% SUSPECT
GROSS wordfreq predicted 75256.527 vs split delta 7290 mismatch 932.3% over the 25% gross threshold: report and investigate, never averaged away
band wordfreq cntinit co 0 ko 4 delta 4 predicted 4.871 mismatch 21.8%
band wordfreq scan co 6110 ko 13396 delta 7286 predicted 75251.026 mismatch 932.8%
GROSS wordfreq band scan predicted 75251.026 vs delta 7286 mismatch 932.8% over the 25% gross threshold: report and investigate, never averaged away
band wordfreq passes_net co 6 ko 5 delta -1 predicted 0.630 mismatch 163.0%
GROSS wordfreq band passes_net predicted 0.630 vs delta -1 mismatch 163.0% over the 25% gross threshold: report and investigate, never averaged away
band wordfreq outside co 0 ko 1 delta 1 predicted - (no priced rows)
```

### What the card session says (Task 4 record)

- Localization (instrument 2): the gap lives in the Task-0 hot loop,
  nearly all of it. Band deltas: argwalk argv 7714 (twin split delta
  7715), checksum roll 10229 (10225), hexfmt fmt 6673 (6670),
  linecount scan 6766 (6762), wordfreq scan 7286 (7290). Everything
  else (passes_net, outside) is within +-5 ms. Split totals reproduce
  the unmodified baselines inside the gates (checksum co -7.5% is the
  one flagged exception above).
- Pricing (instrument 3): every twin is GROSS - summing each carried
  class's isolated kernel ms/iter over the loop trips predicts 234 to
  1175 percent of the measured band delta. An isolated kernel measures
  what its shape costs full and alone; a twin loop carrying five to
  seven shapes pays some instructions twice from the kernels' view
  (one instruction serves two shapes), so the sum is an UPPER BOUND
  per shape, never a share. The cap law holds every twin's books at
  the gap and prints the excess as a sized negative-coherence row
  (argwalk -67349 ms, checksum -121691 ms, hexfmt -15448 ms, linecount
  -73195 ms, wordfreq -67967 ms). Honest reading: the corpus prices
  per-shape upper bounds and localizes the loop; per-cause shares
  inside a loop need marginal pricing (shape variants: loop pairs
  that differ by REMOVING one shape from the same body) and width_w
  still has no kernel at all. That is the LEG B proposal, for the
  owner's word; the follow-up speed phase can act on the bounds alone
  (kill any carried shape and you save UP TO its bound).
- Interactions: both pairs price sub-additive across the corpus
  (addr+licm -0.000168, guard+licm -0.000169 ms/iter), so the positive-
  residual law refused every interaction row on the real twins. No
  positive synergy exists to price here.
- Kcal datum: co calib 149.000 MHz (6 instr/iter, loop 0x36..0x42);
  ko calib 117.629 MHz (14 instr/iter, 0x528..0x54e, countdown in a
  stack slot) - the same model loop under kiln -O runs at 79 percent
  of the effective rate before any twin loop starts.
- After the session all six pre-session NOTES blocks re-diffed byte-
  clean (the builds did not move, as required).

Block extract recipe (printed nothing at write time):

```sh
awk '/^### In-session baselines and calibration/{f=1;next} f&&/^```/{c++;next} f&&c==2{exit} f&&c==1' \
    docs/NOTES-phase26.md | diff - <(python3 tests/probes/speed26/legA-baseline-table.py)
awk '/^### Attribution table/{f=1;next} f&&/^```/{c++;next} f&&c==2{exit} f&&c==1' \
    docs/NOTES-phase26.md | diff - <(python3 tools/probe_speed26.py --attrib \
    --journal tests/probes/speed26/legA26/legA26.jsonl \
    --results tests/probes/speed26/legA26/legA26-results.json 2>&1)
```

## Ranked fix list (close-out; all prices are UPPER BOUNDS, card ms)

The probe's central datum: an isolated kernel's ms/iter is a shape's
full standalone cost, and on the real twins every per-shape bound over-
prices its loop's whole measured band delta, so the table ranks WHO
COULD WIN AT MOST, not who owns a share. Sum of all bounds can never
beat the gap; the gap itself (37542 ms, 45.4 percent of the 82753 ms
kiln -O baseline) is the hard ceiling for the follow-up phase. Static
size costs are rough static estimates (bytes per firing on the emitted
face), never card numbers. LEG B later priced what each shape ADDS in
a shared body net of cc's own cost (the excess column of the LEG B
card section): that ranking, not this bounds ranking, is what a fix
phase should work from.

| rank | cause (kernel) | bound ms | bound % of baseline | rule shape it implies | static B/site | twins |
|---|---|---|---|---|---|---|
| 1 | spill (Kspill 124.8 cyc/iter) | 225242 | 272.2 | keep loop-carried values in registers in hot loops (emitter-knowledge allocation; approach C line) | +2..+8 per promoted slot, minus per-use far refs | all 5 |
| 2 | addr (Kaddr 32.8) | 41203 | 49.8 | strength-reduce loop addressing: hoist invariant base walks, kill per-iter adds recompute | ~0 rewrite, <=+4 per hoist | all 5 |
| 3 | guard DISCOVERED_1 (Kguard 25.6) | 37985 | 45.9 | extend rule 18 deadness from const_idx to loop-derivable bounds (induction var vs known length) | -4..-8 (shrinks) | all 5 |
| 4 | remat DISCOVERED_2 (Kremat 44.7) | 26969 | 32.6 | iterate-wise CSE of flags: stop remat of ite/moveq/movne + adds when operands invariant | ~0 | argwalk linecount wordfreq |
| 5 | branch (Kbranch 38.3) | 24895 | 30.1 | branch granularity peeps: fuse cmp+cond, wide-branch shrink, ite fold | -2..-6 | argwalk linecount wordfreq |
| 6 | licm (Klicm 15.9) | 21313 | 25.8 | hoist invariant loads into a region | +4 per hoisted slot | all 5 |
| 7 | width_b (Kbyte 33.1) | 5564 | 6.7 | byte RMW to word RMW where alignment is provable | ~0 | argwalk hexfmt wordfreq |
| - | mul (Kmul 3.9) | 20 | 0.0 | NO RULE: kiln already matches cc here | - | - |
| - | width_w | UNPRICED | - | no kernel isolates it (LEG B candidate kernel) | - | argwalk hexfmt wordfreq |

Bounds come from `price` rows in the attribution table above summed
per class (recompute: grep '^price' the block, group by class column).

## Gate floor proposal (GATE-PROPOSAL LAW; owner may amend)

- Phase-23 prediction-vs-realized, both numbers (HANDOVER 0ai.): the
  promote gate claimed -16.7% against a recorded baseline; the same-
  session causal re-time realized -0.35% (time-neutral). Realized /
  predicted = 0.35 / 16.7 = 0.021.
- Top candidate's projected win: the spill bound (272.2 percent) is
  saturated and meaningless as a projection; the binding cap is the
  whole gap, 45.4 percent of baseline (no single rule can take more
  than every cause at once).
- Floor: 45.4 x 0.021 = 0.95, rounded up: THE NEXT SPEED RULE MUST CUT
  THE CARD TOTAL BY AT LEAST 1.0 PERCENT OF THE MEASURED BASELINE
  (~830 ms of the 82753 ms legA26 kiln -O total, re-timed in-session
  per the drift law) OR THE FOLLOW-UP IS KILLED.
- Honest caveat stated for the owner: with a 0.021 discount the floor
  is only honest for PROJECTION-based rules. A rule aimed at the Kcal
  datum itself (kiln -O's own model loop runs at 79 percent of the cc
  -O effective rate before any shape is carried) attacks the gap's
  floor, not one shape's bound, and may deserve a higher owner-set
  floor; the probe cannot say.

## LEG B marginal pairs (Task 6, PC side, owner go-ahead "Leg b")

Instrument, not a result: the corpus and runner that price what a shape
ADDS inside a hot-loop-shaped body (LEG A's isolated kernels are upper
bounds: every one GROSSed its band). The card leg (--leg-b) is the
controller's to run; nothing here timed a board.

- Corpus tests/probes/speed26/marginals/, 8 pairs (guard addr licm spill
  remat branch width_b width_w): shared scalar-scan body (fold acc+7,
  j-walk +7 wrap 90, PASSES x 90 iters), S = B + ONE source trigger.
  Data-shape law: every addend is 7 (G/H/A uniform), so B and S fold
  identical values and all 16 faces print (69 + 7*603000) mod 1000003 =
  221057 (derive.py mscan, asserted). PASSES 6700 (rule 3 floor: B_co
  25 slots x 603000 / 149.000 MHz = 101 ms; the max face Swidthw_ko
  91 slots / 117.629 MHz = 467 ms runs past the ~400 soft cap, ruled:
  the floor binds, LEG A precedent ran 1106 ms).
- Gates (--marginal-kernels, all green, rc 0): digest parity through
  gate_parity across native/cc/cc -O/kiln/kiln -O (Mfold2 mutant refused
  naming the mismatch: kiln faces 216069 vs referee 189069), and the
  static proof per pair from the .expect pins (hot-loop span pinned =
  drift refusal, exact pattern counts): S_ko carries (guard 1, addr 2,
  licm 10, slot 20, ite 6, cbranch 4, strb 1, strnf 1), B_ko provably
  does not (0, 0, 9, 17, 0, 3, 0, 0). Mshape mutant passes parity and
  is refused by the SHAPE gate (claims guard, its 52-slot loop has no
  b.cc-out - the read moved out of the loop).
- Shape discovery worth keeping: kiln's ite/moveq/movne (DISCOVERED_2)
  comes from a comparison USED AS A VALUE (the linecount `a == 32 ||
  a == 9` chain); the plain `let q = 0; if (c) { q = 1; }` spelling
  compiles to cmp + b.cc even at -O (Kremat's own loop shows it) - it
  does NOT prove the class. Sremat's trigger is the ||-chain for that
  reason.
- Session furniture: marginal manifest build/kb26/marginal/manifest.json
  carries the SAME 10 baseline + 2 Kcal entries copied from the kernel
  manifest (identical bin_sha), so LEG B's baselines stay comparable to
  LEG A's. --leg-b reuses run_session/read_journal/trim_torn/resume/
  face-hash-end untouched (journal /tmp/opencode/legB26.jsonl, results
  legB26-results.json, plan baselines -> Kcal -> B_co S_co B_ko S_ko
  class-major). dry walk: PASS (44 jobs, 10 baseline + 2 cal first, 32
  marginal last, resume proved); the zero-marginal manifest FAILs the
  walk naming the zero (test_legb26.py 12 pins, 0 FAIL).
- EXCESS LAW (fix round 1, found against the real legB26 card data): the
  share table sums SIGNED EXCESS per carried class, kiln_marginal -
  cc_marginal, never the raw kiln marginals. A band delta is a
  kiln-MINUS-cc quantity and the co-side band time already pays cc's
  cost of the same source trigger (every class showed cc_marginal > 0 on
  the card, the NOT-ISOLATING finding), so a shape can own only its
  excess over cc; raw sums book cost cc pays as if the gap owed it (raw
  sums put checksum roll at -98% and linecount scan at -196% of their
  bands). A negative excess rides signed, report never average, never
  clamp. CAUTION (negative residual) now names both honest causes: the
  pairs BUNDLE shared trigger work - Sguard carries the addr recompute
  and Swidth carries guard+addr, so co-carried classes can double-count
  it - or a presence flag the loop does not actually carry.
- Analysis --marginals (pins: --marginalcases 3/3 hand-computed, RED
  shown against a stub core first, re-pinned by hand under the excess law
  in fix round 1): per class kiln/cc ms/iter + cycles
  through the session's own Kcal, NOT-ISOLATING when cc pays > 25% of
  the kiln marginal; per twin the hot band delta (from the ARCHIVED
  legA26-results.json bands only) vs sum of the carried classes'
  EXCESS (kiln - cc, EXCESS LAW above) x trips, signed residual +
  uniform cyc/iter estimate,
  negative residual CAUTION, rc 1 on any flag. Static slot estimates
  say guard/remat (and maybe licm/spill/branch) will print
  NOT-ISOLATING on the card: the triggers cost cc real slots too (that
  is what the honesty control is FOR - the instrument reports, the
  card rules).

## LEG B card session (legB26-20261220-114627, Task 6 card leg)

Commands, in this order, from a clean tree at 62860d2:
`python3 tools/probe_speed26.py --marginal-kernels` (8 pairs parity-
clean and static-proved, 2 mutant pins refused, manifest fresh), then
`python3 tools/probe_speed26.py --leg-b` on the iLabs Challenger 2350.
44 timed faces, no hang, no resume needed; final step confirmed card
/bin/cc.bin d7257891/230296 and /bin/kiln.bin 1549717f/414263 match the
shipped faces, so the leg stands. Journal + results archived into
`tests/probes/speed26/legB26/` (raw copies also in build/kb26/legB/).
The share-law fix round (cab3fdc, EXCESS LAW) re-ran the analysis
PC-side over this archive only; the card was not re-timed.

### In-session baselines and calibration

Machine-generated by `python3 tests/probes/speed26/legB-baseline-table.py`
from the archived journal; regenerate and diff printed nothing:

```
session legB26-20261220-114627
journal tests/probes/speed26/legB26/legB26.jsonl a27bf2ac067b
results tests/probes/speed26/legB26/legB26-results.json 0ecb559c6e13
card cc.bin d7257891/230296 B OK; card kiln.bin 1549717f/414263 B OK (end-of-leg hash check)
id            best_ms  runs
Kcal_co           4698  [4698, 4698, 4698]
Kcal_ko          12777  [12778, 12779, 12777]
base_argwalk_co    5661  [5661, 5661, 5661]
base_argwalk_ko   13529  [13529, 13529, 13529]
base_checksum_co   14650  [14650, 14650, 14650]
base_checksum_ko   23393  [23394, 23394, 23393]
base_hexfmt_co    8076  [8076, 8076, 8076]
base_hexfmt_ko   14902  [14902, 14902, 14904]
base_linecount_co   10770  [10772, 10770, 10771]
base_linecount_ko   17662  [17662, 17667, 17663]
base_wordfreq_co    6117  [6118, 6118, 6117]
base_wordfreq_ko   13402  [13403, 13402, 13403]
TOTAL cc -O 45274 ms; kiln -O 82888 ms; ratio x1.83 (legA same session pair: 45211/82753 x1.83)
```

Drift between the legs: cc side +63 ms (0.14%), kiln side +135 ms
(0.16%), Kcal co identical at 149.000 MHz, Kcal ko 117.398 vs LEG A's
117.629 MHz (0.2%). Same card, same compilers, same session furniture:
the two legs are comparable, and the share table reads LEG A band
deltas with the legB26 marginals for exactly that reason.

### Marginal prices and the share table (full card run)

`regenerate: python3 tools/probe_speed26.py --marginals --journal
tests/probes/speed26/legB26/legB26.jsonl --results tests/probes/
speed26/legB26/legB26-results.json` (exit 1 by design - the CAUTION
rows below); fresh run diffed byte-identical against this block:

```
regenerate: python3 tools/probe_speed26.py --marginals
session legB26-20261220-114627
compilers: cc d581279434d1 kiln 1d39ee217963
calib co 700000000 model cycles / 4698 ms = 149.000 MHz (instrs 6/iter loop 0x36..0x42 @ada5072db4a5)
calib ko 1500000000 model cycles / 12777 ms = 117.398 MHz (instrs 14/iter loop 0x528..0x54e @4c5270a0bad0)
marginal addr kiln 0.000201 cc 0.000081 ms/iter | 23.558 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 40.5%)
marginal branch kiln 0.000048 cc 0.000028 ms/iter | 5.646 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 58.6%)
marginal guard kiln 0.000095 cc 0.000040 ms/iter | 11.097 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 42.1%)
marginal licm kiln 0.000020 cc 0.000013 ms/iter | 2.336 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 66.7%)
marginal remat kiln 0.000141 cc 0.000101 ms/iter | 16.549 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 71.8%)
marginal spill kiln 0.000053 cc 0.000015 ms/iter | 6.230 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 28.1%)
marginal width_b kiln 0.000240 cc 0.000073 ms/iter | 28.230 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 30.3%)
marginal width_w kiln 0.000252 cc 0.000093 ms/iter | 29.593 cyc/iter co-cal ada5072db4a5 ko-cal 4c5270a0bad0 | NOT-ISOLATING (cc 36.8%)
share argwalk argv band 7714.000 ms iters 250000 carried guard,remat,addr,branch,licm,spill,width_b,width_w sum 151.327 residual +7562.673 uniform 3551.385 cyc/iter
share checksum roll band 10229.000 ms iters 55076000 carried guard,addr,licm,spill sum 12056.438 residual -1827.438 uniform -3.895 cyc/iter
CAUTION checksum roll: the carried excess overshoots the band by 1827.438 ms - a band carries no negative excess: either the pairs bundle shared trigger work (Sguard carries the addr recompute, Swidth carries guard+addr, so co-carried classes double-count it) or a presence flag the loop does not actually carry; report never average
share hexfmt fmt band 6673.000 ms iters 8261400 carried guard,addr,licm,spill,width_b,width_w sum 4507.464 residual +2165.536 uniform 30.773 cyc/iter
share linecount scan band 6766.000 ms iters 24784200 carried guard,remat,addr,branch,licm,spill,width_w sum 10850.794 residual -4084.794 uniform -19.349 cyc/iter
CAUTION linecount scan: the carried excess overshoots the band by 4084.794 ms - a band carries no negative excess: either the pairs bundle shared trigger work (Sguard carries the addr recompute, Swidth carries guard+addr, so co-carried classes double-count it) or a presence flag the loop does not actually carry; report never average
share wordfreq scan band 7286.000 ms iters 8261400 carried guard,addr,licm,spill,width_w sum 3123.713 residual +4162.287 uniform 59.148 cyc/iter
```

### What the LEG B card session says

- EVERY one of the eight classes printed NOT-ISOLATING: cc pays
  28.1-71.8% of what each trigger costs kiln. No named shape's trigger
  is kiln-only source-level work: the gap is not "kiln fires the guard
  trap" or "kiln rematerialises flags", because cc runs the same
  source shapes and pays for them too. What a shape can own of the gap
  is its EXCESS, and that is what the share table sums.
- The excess ranking (kiln - cc ms/iter, derived by subtraction from
  the table above, so it reads at the table's 6-decimal precision):
  width_b 0.000167, width_w 0.000159, addr 0.000120, guard 0.000055,
  remat 0.000040, spill 0.000038, branch 0.000020, licm 0.000007.
  Net of cc's own cost the byte/word RMW widths and loop addressing
  carry the most, and spill - LEG A's top GROSS bound (272.2%) -
  drops near the bottom: most of its standalone cost was work cc pays
  as well. A fix phase works from this column, not the bounds column.
- Three twins undershoot: after pricing every carried class's excess,
  argwalk keeps +7563 ms, hexfmt +2166 ms, wordfreq +4162 ms of their
  band deltas. The two honest conversions are hexfmt 30.8 and
  wordfreq 59.1 cyc/iter uniform - the same order as LEG A's Kcal
  per-iteration gap (ko's model loop at 14 instrs ran 117.4 vs
  149.0 MHz). The uniform-overhead finding now has card ms behind it,
  measured by subtraction from real band deltas instead of estimated
  from one calibration loop.
- argwalk's uniform 3551.385 cyc/iter is a CONVERSION ARTIFACT, not
  an overhead: its band delta is 7714 ms over only 250000 recorded
  iters (the argv loop steps arguments, not bytes), so dividing any
  residual by that iters count yields enormous cyc/iter by
  construction. Read argv's residual in ms only.
- Two CAUTIONs survive the excess law: checksum roll -1827 ms and
  linecount scan -4085 ms. They are the two most class-heavy loops
  (5 and 7 carried), consistent with the pairs BUNDLING shared trigger
  work and double-counting it (Sguard carries the addr recompute,
  Swidth carries guard+addr); an over-flagged presence is the other
  named cause. The probe cannot separate the two. If a later phase
  needs a sharper cut the lever is splitting the Sguard/Swidth
  triggers into disjoint pairs - a new corpus and a new card leg, not
  a new formula.
- What LEG B did NOT move: the close-out synthesis stands. Even the
  undershooting twins price only part of their bands (hexfmt 4507 of
  6766 ms, wordfreq 3124 of 7286), so no shape set explains the gap
  and the named target stays the uniform per-iteration overhead; the
  gate floor (>=1.0% of the card total) is unchanged.

## CLOSE

- PROBE-ONLY audit: `git diff --name-only main..kiln-26` outside
  tools/probe_speed26*, tests/probes/speed26 and docs: exactly
  AGENTS.md (the owner ruling). src/, root/, tests/kbench/, goldens,
  tools/bench_kiln.py, Makefile: zero lines. `make` a no-op throughout;
  every NOTES table regenerates byte-identically (recipes above).
- Stamp audit (Review Focus 5): every timing line in this file carries
  its command and hashes - static/fixture/splitcases blocks their
  regenerate + compiler + face sha12s; the LEG A baseline block the
  journal/results sha12s + end-of-leg face hashes; the attrib table
  its regenerate command, session id, compiler sha12s, and every price
  and calib line its face sha12s. Nine blocks, all re-diffed clean at
  6d0d584.
- LEG B addendum (this stamp): the legB26 baseline block and the
  marginals block join the audit - eleven blocks, every one re-diffed
  byte-identical against its regenerate command (the marginals one
  pinned to the ARCHIVED tests/probes/speed26/legB26/ journal and
  results). The LEG B end-of-leg hash check re-proved the freeze on
  the card: /bin/cc.bin d7257891 and /bin/kiln.bin 1549717f still the
  shipped faces.
- Acceptance receipts (head 6d0d584, all green): make no-op; check_ref
  identical: 38 different: 0; make check rc 0; check_kiln --pc ok: 495;
  --opt-asm ok: 17 apps 199 goldens 24 opt; bench_kiln --pc ok: 5
  twins digests equal; check_edit --pc ok: 14; check_basic --pc ok:
  140 (ASan clean); check_libs ok: 12; check_ports --pc ok: 224 with
  exactly the 4 known ls readdir-order fails on this mount (documented
  class, clean-copy receipt, NOT re-blessed).
- Freeze receipt: root/bin/kiln.bin 1549717f/414263 and build/lib/
  libt2.a c90178bb/2874 byte-unchanged all phase; the card still runs
  the unchanged shipping face (end-of-LEG A hash check).
- Nothing shipped: kiln, cc and every face are untouched. The probe is
  the deliverable.
