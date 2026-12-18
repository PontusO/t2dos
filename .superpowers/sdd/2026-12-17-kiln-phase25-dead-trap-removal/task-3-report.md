# Task 3 report: rule 18 - delete provably dead trap checks and orphan raise tails

## Status: DONE, gate passed with margin

`dead_traps()` landed in `src/kiln/optk.c` (stage E, swept late in `opt_pass`
after `trim_frames` and the harvest peep), gated `if (optO && rule_face(18))`
in both optimized faces; 18 is not in `in_speed_set`; emit.c untouched.

## What fires

Apps corpus (17 apps, both faces), attribution run against the probe corpora
(`build/fp24/apps` = -Os at the pinned ledger 555043 B, `build/fp25o/apps` =
-O), with the new kiln's own `-Os`/`-O` output as the post-rule bytes:

face  fired sites            tails deleted   encB
-Os   cmpk 1, lsk 15,        cmpk kL31,      454
      mkdirk 2, rmk 1        lsk, mkdirk, rmk
-O    (none)                 (none)          0

Opt cases: retbuf_reuse fires 1 site + 1 tail (90 B, and its faces re-co-align
so the single `.s` pin stands again); retelem fires 4 sites (24 B per face,
the `.os.s` sibling stays). deadtrap's hand-pinned golden is byte-exact for
both faces and needs no restatement.

Census numbers beside the fired counts (probe `fingerprint_traps25`, unchanged
law): -Os corpus 97 const_idx sites / 10 orphan tail blocks, apps split 44
sites / 10 blocks -> fired 19 sites / 4 blocks. -O corpus 35 sites / 2 blocks,
apps 19 / 2 -> fired 0 / 0 (every -O apps dead site sits in `main`, below).
Loader deletions: 0 fired, matching the probe's law (movt counts as a read, so
no corpus loader is single-reader).

## Named refusals (every probe-dead site that did not fire)

-Os: 25 sites - cpk 1 (main->kL27), edit 2 (main->kL509), grepk 1
(main->kL132), headk 1 (main->kL86), hexdumpk 16 (main->kL19), tailk 1
(main->kL86), wck 3 (main->kL56). -O: 19 sites - the same windows (hexdumpk
16, edit 2, cpk 1). Every one is refused by the `wmain` guard: the site's trap
check stands inside the entry window `main`, which the spec names as a valid
refusal. The scratch `-DKOPT_TRACE` build prints a `KREF18 <reason> <target>`
line per refused candidate and the attribution run reconciles each refused
probe-dead site with a KREF18 line for its target; no site is unaccounted.
Six probe-orphan tail blocks (cpk kL27, edit kL509, grepk kL132, headk kL86,
tailk kL86, wck kL56) are kept because their branchers all stand in `main`
and never fire - the tail only dies with its last brancher.

## Attribution receipt (the controller's law)

Two scripts graded both faces: apps + kbench-corpus files against the probe
corpora, and the goldened opt cases against their HEAD goldens. For every
file: expected removals = each fired site's cmp + branch (+ freed loaders,
none priced) + each tail run whose branchers all fired (label lines and body,
runs counted once, judged by the run's surviving head) - and actual removals
came from a difflib line diff. Result: `ALL REMOVED LINES ATTRIBUTED, NOTHING
MISSING` on both faces for all 17 apps and all three cases. Zero unattributed
residuals; zero expected-but-kept lines.

## Gate arithmetic (attributed lines only)

apps -Os: 454 encoding bytes freed (19 site pairs + 4 deleted tail blocks,
priced with the probe's `line_bytes` law) vs the pre-registered floor of
167 B (0.03% of the pinned 555043 B ledger). 454 >= 167: PASS, 2.7x the
floor. The .s text shrinks by 2277 B on the -Os face (ledger -> 552766 B).
-O apps stay at 0 (all refusal sites sit in main) - the rule is gated and
correct there, it just has nothing to take on today's corpus.

## Suites and pins

- check_kiln --opt-asm: 240/240 (17 apps, 199 goldens, 23+1 opt cases), deadtrap green
- check_kiln --pc: 495 cases PASS
- make ref + check_ref: identical 38, different 0
- check_edit --pc: 14 cases PASS
- check_basic --pc: 140 cases PASS + ASan clean
- check_libs: 12 cases PASS
- check_ports --pc: 228/0 and --pc --opt: 456/0 from the clean-partition copy
  at /tmp/opencode/t2-clean; from the dev mount the same runs fail exactly the
  4 known `ls` readdir-order cases (dir-dates, dir-mixed, longname-1100,
  root-listing) - the mount ls-order tax, unrelated to this rule
- bench_kiln --pc: 5 twins, digests equal across all five builds
- editk.bin 227f09f8 / 37865 B and libt2.a c90178bb / 2874 B unchanged (plain
  builds, rule never runs)
- committed-cc bootstrap: ./src/compiler/cc builds the new kiln sources twice,
  `cmp` clean, and equals the Makefile kiln.bin: sha256 1549717f... , 414263 B

## One fixture correction

The RED commit's deadtrap shape list promised "a function boundary right
after a pop {r7, pc}" in the -O answer. Reality: pick's live raise tail (kL2)
stands right below the drain pop where the deleted kL6 tail's neighbours were
(the raise tails end in `add sp, #N`, never at a boundary), so no pop ever
sits above a `.global`. The byte golden already pins every deletion; the
wrong extra promise was removed from the shape list (comment now tells why).
No golden was re-blessed to hide anything: the 7 restated goldens are exactly
the attributed firing lines (cmpk/lsk/mkdirk/rmk `.os.s`, retbuf_reuse `.s`
with faces re-co-aligned, retelem `.s` + `.os.s`).

## Concerns

- Rule 18 is inert on the -O face for today's corpus (all -O dead sites are
  wmain). Kept gated on -O per spec; if main's checks should ever become
  eligible, the refusal is one guard deep.
- The 6 kept probe-orphan tails (852 B of the old ceiling) hinge entirely on
  the wmain refusal; lifting wmain later would need main's epilogue law.
