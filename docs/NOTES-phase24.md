# NOTES-phase24: the size probe - three columns, one gate

Spec: docs/superpowers/specs/2026-12-15-kiln-phase24-size-probe-design.md.
Probe: tools/fingerprint_size24.py (the fingerprint_promote law: every table
below equals the probe's printed output byte-for-byte; regenerate with the
command each table prints). Corpus: build/fp24 -Os faces, 17 apps + 5 kbench
twins, digest `e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e`
at head `7fd1e26`. The gate's ledger (spec Goal 3): the 17-app `.s` byte
total on `-Os`, 555091 B at this head, measured from the emitted corpus -
the same `-Os` ledger phase 23 banked, the face has not moved since. Sign
law for every byte number in this file: delta = final - initial, so a
NEGATIVE number is a shrink, a good one.

## Goal

Measure before writing the pass: column 3 (park declines, sz==0 frame-pointer
pairs, peep_dce keep-or-drop) first; column 1 (licm mirror) and column 2
(trap count) land in later tasks on the same module seams (load_lines,
col3-style column fns, the fixtures harness at tests/probes/sz24/). The
verdict section below closes the probe; the phase stops at the owner gate.

## Column 1 - licm mirror (Task 2)

Regenerate: `python3 tools/fingerprint_size24.py --emit && python3 tools/fingerprint_size24.py --column 1`
(corpus digest e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e).
Sign law: every byte projection is delta = final - initial; + is growth, - is
shrink. Totals over the 17-app + 5-kbench `-Os` corpus, the cc licm.c law
mirrored with one named exclusion: the livo guards at licm.c:319-324 and
342-344 are deliberately NOT mirrored; review independently confirmed that
as committed they reject the marks pass 2 itself places, so committed cc
licm hoists nothing and column 1 prices that dormant law, not cc behavior.
The rest is law-for-law (c..b region, outl[] entry fixpoint failing closed,
wmask/cstack/call/branch walks, one line moved per round bottommost-first):

The probe's printed table, byte for byte:

```
name                     hoists   static   reachable
apps/catk.s                   0       +0          +0
apps/cmpk.s                   0       +0          +0
apps/cpk.s                    1       +4          -4
apps/echok.s                  0       +0          +0
apps/edit.s                   0       +0          +0
apps/freek.s                  0       +0          +0
apps/grepk.s                  0       +0          +0
apps/headk.s                  0       +0          +0
apps/hexdumpk.s               0       +0          +0
apps/lsk.s                    0       +0          +0
apps/mkdirk.s                 1       +4          -4
apps/mvk.s                    0       +0          +0
apps/rmdirk.s                 0       +0          +0
apps/rmk.s                    2       +8          -8
apps/tailk.s                  0       +0          +0
apps/wck.s                    0       +0          +0
apps/writek.s                 0       +0          +0
kbench/argwalk.s              0       +0          +0
kbench/checksum.s             0       +0          +0
kbench/hexfmt.s               0       +0          +0
kbench/linecount.s            0       +0          +0
kbench/wordfreq.s             1       +4          +0
TOTAL                         5      +20         -16
FICTION fic_r4r6 (hoists into callee-saved r4-r6, call-clobber law waived, 4 B/function prologue included; never in the TOTAL above):
  fic_r4r6: hoists=24 bytes=-8
FICTION fic_r7 (frame base r7 instead of r9, 4 B/function prologue included; never in the TOTAL above):
  fic_r7: hoists=57 bytes=+188
FOLDSET (folds reachable assumes licensed onto -Os, one entry per line):
  hsrc(15) peep_hsrc, optk.c:1088: after a licm hoist the readers of the
    hoisted pool base fold to the direct LD/ST r?, [r9, #N] form (the
    harvest arm, speed-set today; the rewrite shape is tor9's rendering,
    optk.c:956)
  tohi(16) peep_tohi, optk.c:1114: the hoisted base write folds into its
    consumers the same way (harvest arm, speed-set today)
  dce(9) peep_dce grammar, optk.c:990-995: a materialization whose readers
    have all folded is dead and dies, body line and hoisted copy; the
    strict grammar is mov-only, the projection extends it to the hoisted
    addw/mov line
corpus e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e
```

- hoists TOTAL 5, static TOTAL +20 B (hoist law alone is pure growth: licm
  keeps the body line and adds a copy above the head).
- reachable TOTAL -16 B, only with the printed FOLDSET (hsrc 15 / tohi 16 /
  dce-9 grammar) licensed onto -Os: readers of the hoisted base fold to direct
  `LD/ST r?, [r9, #N]` and the dead materialization dies (2 line widths off
  per hoist). The 5 hoists are the multi-reader tor9 refuses; per-hoist
  reachable is -4 where the folded [r9,#N] stays 2-byte narrow (cpk, mkdirk,
  rmk x2) and 0 where the far pool offsets widen both readers (wordfreq
  #1044). Back-to-owner fork territory: the column is KILLED by static (+20)
  unless the owner licenses the FOLDSET folds onto -Os.
- FICTION (never in the totals above): fic_r4r6 hoists 24 bytes -8 (call-
  clobber law waived, 4 B/function prologue term included, charged 0 B here:
  every corpus function's push lists mention an r4-r6 somewhere, and every
  prologue already pushes r7, so the term never fires on this corpus);
  fic_r7 hoists 57 bytes +188 (frame-base variant; 52 of its 57 candidates
  are `subw rX, r7, #N`, for which no fold spelling is modeled).
- Why the count is small on -Os: of the 79 loop regions containing an
  `addw rX, r9, #N` line, 34 bail whole on an it block in the body (cc's
  opkind!=0 skip, licm.c:182), most of the rest are call-locked (bl kills an
  r0-r3 destination at move time, licm.c:337) or stack-locked (cstack,
  licm.c:308); kiln's in-loop `movw+adds rX, r9, rY` chains never hoist under
  licm's own wmask law (the movw half reads no r9 and never marks, licm.c:297
  -315) - pinned by tests/probes/sz24/licmrefuse. Tor9 had already folded the
  rest: 1012 of the corpus's 1408 `addw r?, r9, #N` lines stand outside any
  loop at all.

## Column 2 - trap-branch count (Task 3)

Regenerate: `python3 tools/fingerprint_size24.py --emit && python3 tools/fingerprint_size24.py --column 2`
(corpus digest e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e).

The law: a site is a `cmp`/`subs` line with a conditional `b<cc>.w` directly
after it whose target is a TRAP label, recognized in the text as a label
defined after the window's epilogue pop - exactly where kiln emits the
bounds/fit/dyn/OOM tails (emit.c:2712-2800). The emit sites mirrored:
emit_bounds (:2455), the Buf-len arms (:1032, :1576, :1592), the syscall-fit
arms that read the count from the just-pushed stack slot (:2390-2409), the
pool bump/fit tests (:303-316, :560-573). emit.c writes the trio
check + `blo.w ok` + `b.w trap` + ok label; peep_br (id 1, co-aligned, fires
on -Os, optk.c:872) folds it to check + inverted conditional into the trap
label, the orphan ok label kept (kiln's label law) - so that IS the -Os
text shape. An unconditional `b.w` into a tail (11 corpus sites, all the
argv-copy fit throw after `mov r2, r5`, emit.c:1928) is a raise with no
check to prove and does not count. Sites are classified text-side ONLY,
pinned by tests/probes/sz24/traps.s (total=6: const_idx 1, loop_bounded 2
(kL6 keeps the register-bump spelling; kL8 pins the frame-slot-bump
spelling, a copy of the live cmpk.s site - the check at cmpk.s:1588-1592
and the bump at cmpk.s:1792-1796), fresh_len 1, other 2;
its `bne.w kL2` fold-shape mimics are the negative pins: shape alone would
count 30 user branches per corpus run, the tail-label law is what separates
them). Regions: licm_regions (Task 2) - the spec's one authoritative region
law, and measured at this head the simpler head..last-back-edge law adds
ZERO trap sites over it (218 = 218). loop_bounded: the index is a register
the region writes only by constant-step bumps (no call inside), or a
FRAME-SLOT counter - kiln has no register allocation, so its loop counters
live in `[r7, #-N]` slots and the pure-register law reads ZERO sites on the
corpus; the count therefore recognizes kiln's canonical slot-bump lowering
(`ldr slot / mov / movw #k / adds / str slot`) as the brief's allowed
text-side recognition, documented here and in the module. The bound must be
a literal the straight-line walk from the check reaches, crossing the
region head's label line only.

The probe's printed table, byte for byte:

```
name                    total  const_idx  loop_bounded  fresh_len  other
apps/catk.s                 6          0             0          3      3
apps/cmpk.s                21          1             3          3     14
apps/cpk.s                 22          1             0          4     17
apps/echok.s                2          0             0          0      2
apps/edit.s                60          2             0          7     51
apps/freek.s               12          0             0          9      3
apps/grepk.s               27          1             1          5     20
apps/headk.s               21          1             0          5     15
apps/hexdumpk.s            29         16             0          3     10
apps/lsk.s                 39         15             0         10     14
apps/mkdirk.s              20          2             0          0     18
apps/mvk.s                  4          0             0          0      4
apps/rmdirk.s               2          0             0          0      2
apps/rmk.s                 26          1             0          0     25
apps/tailk.s               28          1             0          8     19
apps/wck.s                 22          3             0          3     16
apps/writek.s              10          0             0          3      7
kbench/argwalk.s           53         37             0          2     14
kbench/checksum.s          12          0             0          4      8
kbench/hexfmt.s            40         16             8          4     12
kbench/linecount.s         12          0             0          4      8
kbench/wordfreq.s          29          0             0          4     25
TOTAL                     497         97            12         81    307
ceiling = TOTAL (every trap check the -Os text keeps); the text-provable slice is const_idx alone: 97 of 497 sites.
needs-emitter-channel (fixed table): const_idx no | loop_bounded yes | fresh_len yes | other yes
trap idiom measured from the corpus text (a constant for the verdict): avg check+branch = 6.10 B/site over 497 sites (cmp/subs T1/T2 2-4 B + the .w branch 4 B).
corpus e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e
```

- ceiling = TOTAL 497: every trap check the -Os text keeps. Sanity law
  holds (the probe refuses a zero count): 497 equals the independent
  count of conditional branches into after-epilogue labels.
- The text-provable slice is const_idx ALONE (97 sites): both operands are
  literal materializations in the text (e.g. `movw r0, #1` against
  `movw r1, #3` + `movt r1, #0`), so a future rule decides with no emitter
  help. The value decision from those literals: all 97 sites evaluate
  idx < bound at this head (checked independently), so every const_idx
  site is a dead trap - the one priced item that needs no emitter
  confirmation. needs-emitter-channel: const_idx no | loop_bounded yes |
  fresh_len yes | other yes - the other three classes need entry values,
  trip counts, aliasing or slot freshness ACROSS control flow, exactly
  what the `@prom`-style channel carries (spec Goal 1b): column 2 PRICES a
  future EMITTER phase, it is not implementable as an -Os rule of this
  phase.
- loop_bounded 12 (cmpk 3, grepk 1, hexfmt 8): Buf-scan loop checks whose
  counter is a frame slot bumped only by the canonical `+1` lowering in a
  licm region, against a literal bound (`movw r1, #2048`/`movt r1, #0`).
- fresh_len 81: mostly the syscall-fit `ldr r0, [sp, #0]` shape (the count
  read from the stack slot a just-prior `push {r0}` wrote - catk.s:230-236,
  the site the fixture mirrors) and Buf-len `ldr r2, [r1]` reads with a
  proven just-prior `str` to the same slot.
- Measured from the corpus text (the constant the verdict multiplies):
  avg check+branch = 6.10 B/site over 497 sites (cmp/subs T1/T2 2-4 B plus
  the always-.w conditional branch, 4 B). Column 2 prints no byte
  projections: that framing is the verdict's (Task 4).
- Honest limit, restated as printed: every number above is a TEXT-SIDE
  CEILING - a counted site is an idiom a proof MIGHT reach, not one a rule
  can fire; the real proof for the channel classes needs the emitter
  channel, and no -Os rule of this phase consumes this column.

## Column 3 - chores (Task 3)

Regenerate: `python3 tools/fingerprint_size24.py --emit && python3 tools/fingerprint_size24.py --column 3`
(the fixture law: `python3 tools/fingerprint_size24.py --fixtures`;
corpus digest e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e).

The probe's printed table, byte for byte:

```
name                   park_decline  sz0_pairs  dce_firable (dce is an approx text count)
apps/catk.s                       0          0            0
apps/cmpk.s                       0          0            0
apps/cpk.s                        0          0            0
apps/echok.s                      0          0            0
apps/edit.s                       0         17            0
apps/freek.s                      0          1            0
apps/grepk.s                      0          4            0
apps/headk.s                      0          0            0
apps/hexdumpk.s                   0          0            0
apps/lsk.s                        0          1            0
apps/mkdirk.s                     0          0            0
apps/mvk.s                        0          0            0
apps/rmdirk.s                     0          0            0
apps/rmk.s                        0          0            0
apps/tailk.s                      0          0            0
apps/wck.s                        0          0            0
apps/writek.s                     0          0            0
kbench/argwalk.s                  0          2            0
kbench/checksum.s                 0          2            0
kbench/hexfmt.s                   0          2            0
kbench/linecount.s                0          2            0
kbench/wordfreq.s                 0          2            0
TOTAL                             0         33            0
corpus e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e
```

- park_decline TOTAL 0 over the 22-file corpus. This is a restatement, not a
  regression: the app + kbench corpus defines NO RETStruct/RETBuf function, so
  no hidden-slot park exists to decline the trim. The trace (a -DKOPT_TRACE
  build run over the corpus) fires id 12 exactly ZERO times here too, on both
  -O and -Os. The phase-21 figure of 121 declines (docs/NOTES-phase21.md:410)
  was counted over the 228-source corpus (apps + goldened cases + optcases).
  Restated at this head over today's full case corpus (517 sources
  tests/kiln/ + optcases): the engine fires id 12 123 times, and the probe's
  text mirror agrees on EVERY source (123 = 123, per-file, zero mismatches) -
  the mirror recognizes all three folded park shapes and declines exactly what
  trim_fn declines. So a SHRINK+park law buys nothing on the app corpus; its
  price/fit story has to be argued on the case corpus, if at all.
- sz0_pairs TOTAL 33 (edit 17, grepk 4, the five kbench twins 2 each, freek
  and lsk 1 each): the frame-pointer pair kept by decision after the sz==0
  trim DROP. Cross-check at this head: the engine's id 11 DROP fires 225 times
  over the 517-source case corpus and the mirror counts 225 pairs there,
  per-file exact. Each pair is 2 text lines of exactly 12 B each (measured on
  the emitted corpus: `mov r7, sp` / `mov sp, r7`) = 24 B of `.s` per
  function; the machine encodings behind the two lines are 2 + 2 B. A full
  frameless dismantle (the phase-21 parked item) prices against this.
- dce_firable TOTAL 0 (approx): peep_dce (id 9, co-aligned, so it already ran
  on -Os) is still UNOBSERVABLE - the engine fires id 9 ZERO times over the
  517-source case corpus, and the text approximation finds zero residue over
  the whole corpus too. The keep-or-drop question (phase 21's 0/224) stays
  parked: nothing is being left on the table by keeping the rule.

## Ruled out

The two empty column-3 items: park-decline widening and peep_dce are
measured empty on the probe corpus at this head (tables above). Column 1 is
killed by its own static number unless the owner licenses the FOLDSET (see
the verdict). Nothing else on the probe's menu survives as a size item of
this phase.

## Verdict (Task 4) - what each column buys

Units, once. The ledger the gate grades on is the 17-app `.s` total:
555091 B at this head. The columns price their items in machine encodings
(the bytes a rule actually deletes from the linked text; the probe's own
constants, 6.10 B/site, 2+2 B/pair, 4 B per hoist line). A rule's `.s`
lines and its encodings move together, so the percent numbers below are a
fair projection onto the ledger; where the two units differ by more than
rounding (column 3) both are printed. Sign law: negative = shrink = good.

### Column 1 - licm mirror: KILL, unless the owner opens the one named fork

- static TOTAL +20 B = +0.004% of the ledger. The hoist law alone GROWS the
  text: licm keeps the body line and adds a copy above the head. By the
  spec this static number is on its own a valid column-1 KILL finding.
- reachable TOTAL -16 B = -0.003% of the ledger, and only with the printed
  FOLDSET (peep_hsrc rule 15, peep_tohi rule 16, and the peep_dce grammar
  extension) licensed onto `-Os`. All -16 B sits in the 17 apps (cpk -4,
  mkdirk -4, rmk -8); wordfreq's hoist folds to 0 there.
- THE ONE owner-only fork, plainly: licensing the FOLDSET members onto
  `-Os` reopens the phase-23 axes ruling (rules 15/16 are speed-set by it)
  and peep_dce's parked keep-or-drop. Column 1's -16 B is unreachable
  without that license. And even WITH it the win is -0.003% of the ledger,
  priced from a law that is DORMANT in cc today: committed cc licm hoists
  nothing (its livo guards reject its own marks), so the column prices a
  dormant law, not cc behavior. The FICTION lines (fic_r4r6 24 hoists -8 B,
  fic_r7 57 hoists +188 B) stay labeled fictions and are in no total.
- Verdict: KILL. -16 B is three orders of magnitude under any sane size
  gate, and the price of entry is reopening the axes ruling for a rule that
  does not fire in the reference compiler. Live only if the owner grants
  the fork AND accepts a sub-0.01% target.

### Column 2 - trap checks: the biggest pot on the probe, but it is a FUTURE phase's price, not this phase's rule

Priced with the probe's own constant (6.10 B per site, check + branch
encodings). Corpus numbers use the printed TOTAL; the ledger is apps-only,
so the apps split (17 apps hold 351 of the 497 sites) is given beside it.

- Ceiling: 497 sites x 6.10 B = ~3032 B, 0.55% of the ledger (apps-only:
  ~2141 B, 0.39%). This is every trap check the `-Os` text keeps - the most
  a perfect prover could ever delete, not what any rule can reach today.
- The channel-free slice, const_idx: 97 sites = ~592 B, 0.11% of the ledger
  (apps-only: 44 sites, ~268 B, 0.05%). All 97 evaluate `idx < bound` from
  their literal operands, so every one is a provably DEAD trap and the
  proof needs no emitter channel. Caveat: 6.10 B/site counts the check and
  its branch only - deleting a dead trap can also orphan its raise tail,
  and those tail lines are not priced in the constant (the tail is worth
  more, so this slice is a floor too).
- The ceiling-only classes: loop_bounded 12 sites ~73 B (0.01%; apps 4),
  fresh_len 81 sites ~494 B (0.09%; apps 63), other 307 sites ~1873 B
  (0.34%; apps 240). These are idioms a proof MIGHT reach; the slot laws
  cannot see writes through aliased pointers, so the emitter channel must
  re-prove every one of them. Together, 400 of the 497 sites.
- Verdict: LIVE as a price tag, KILLED as this phase's winner. The spec
  puts all of column 2 outside this phase: it prices a future EMITTER
  phase. The channel-free const_idx slice (0.11% corpus / 0.05% apps) is
  the one item an owner could lift out and implement without a channel,
  and that lifting is the owner's call, not the builder's.

### Column 3 - chores: the only live item this phase, and it is small

- park_decline 0 on the 22-file corpus (no source there defines a
  hidden-slot function; the old 121/123 figures were counted over the
  228/517-case corpora, recognizer engine-checked exact). A SHRINK+park
  law buys nothing on the app corpus. KILL.
- dce_firable 0: peep_dce's keep-or-drop stays parked; keeping the rule
  leaves nothing on the table. KILL (stays parked).
- sz0_pairs 33: the live item. 23 of the 33 pairs stand in the 17 apps
  (edit 17, grepk 4, freek 1, lsk 1); the five kbench twins hold 2 each.
  - Floor, machine encodings: each kept pair is `mov r7, sp` + `mov sp, r7`
    = 2 + 2 B, so 33 pairs = 132 B, 0.024% of the ledger (apps-only: 23
    pairs = 92 B, 0.017%).
  - Floor, `.s` ledger text: each pair is 2 lines x 12 B = 24 B, so 33
    pairs = 792 B of the ledger, 0.14% (apps-only: 552 B, 0.099%).
  - Honest label: FLOOR, and small. A real dismantle also needs the
    frame-pointer removal per function (the phase-21 parked frameless
    item), so 4 B of encoding per pair is the win floor with a per-function
    rewrite as the cost; nothing about it is free.
- Verdict: LIVE, whether it clears the gate depends only on the % the owner
  pre-registers: it is worth 0.017-0.099% of the ledger (apps, encoding vs
  `.s` unit).

### Phase bottom line

Nothing measured on this corpus reaches even a quarter of a percent as an
implementable this-phase item: the best live candidate is the sz==0 pair
dismantle at 0.017% (encoding) to 0.099% (`.s`) of the ledger, and the
column the probe says is biggest (column 2, ceiling 0.55%) is by the spec a
future emitter phase. The honest phase options are: ship column 3 if the
owner's threshold is under ~0.1%, license the column-1 fold fork for a
-0.003% prize, or close the phase as a measured NO-GO the way phase 22 did.

## Gate menu (the owner answers in one line)

(a) Which projection wins the phase: the column-3 sz==0 pair dismantle
    (0.017% encodings / 0.099% `.s` of the ledger, apps), or the
    channel-free const_idx dead-trap slice of column 2 IF the owner lifts
    the spec's this-phase ban (0.05% apps, 0.11% corpus, plus unpriced
    orphan tails), or neither (phase closes as a measured kill).
(b) The size gate as a percent of the 555091 B `-Os` ledger. Note for the
    choice: no measured this-phase item reaches 0.11%, so any threshold
    above ~0.1% kills every column today.
(c) Grant or refuse the column-1 FOLDSET licensing onto `-Os` (peep_hsrc
    15 + peep_tohi 16 + the peep_dce extension; reopens the phase-23 axes
    ruling and peep_dce's keep-or-drop; the prize is -16 B = -0.003% of the
    ledger from a law that is dormant in cc today).

## Next

STOP at the owner gate (spec Goal 3: the SIZE gate is pre-registered on the
probe's printed numbers, and the phase implements the winning column only
after that). Record the ruling here as `OWNER GATE (date): ...` and commit.
No code changes were made by the probe phase through this task.

## OWNER GATE (2026-12-15)

Ruling by the owner, answered through the gate menu above:

- (a) Column 3's sz==0 frame-pointer pair dismantle SHIPS as the phase's
  implementation. Column 1 is a measured kill: no implementation, and the
  column-2 emitter-phase ban stands (its price stays banked for a future
  phase).
- (b) Size gate: 0.015% of the 555091 B `-Os` ledger (83 B apps,
  encodings). The probe forecast 92 B apps (0.017%); if the shipped rule
  cannot show that win with every moved pin attributed, the phase closes
  as a measured kill after all.
- (c) FOLDSET licensing onto `-Os` is REFUSED. Rules 15/16 and the
  peep_dce extension stay speed-set; the phase-23 axes ruling stands.

## OWNER GATE 2 (2026-12-15)

The gate's 83 B floor fired before any code went in. The task-5 audit ran
on the probe's own recognizers BEFORE coding, over all 33 pair windows: 30
of 33 read parameters through r7 (`ldr [r7, #8+]` or `addw rX, r7, #N`) and
must keep the pair - the keep-decision law at optk.c:1234-1236 exists for
exactly those windows. 3 windows were r7-clean; one of them (edit.s
`resized`) also moves sp mid-body, and the fail-closed belt refuses it. The
true win was 12 B (3 clean pairs x 4 B encodings) against the 83 B floor,
so the gate's kill clause fired: nothing was committed and the finding went
back to the owner.

Ruling by the owner, option (b): SHIP the strict rule under an explicit
waiver of the 83 B floor. The win is 2-3 firings (~12 B); the waiver is
explicit and full attribution is required: every moved golden line names
its firing (KOPTFIRE 17), zero residuals.

## CLOSE (2026-12-15)

The phase closes with rule 17 shipped under that waiver and two measured
kills banked: column 1 (licm mirror, killed by its static +20 B with the
FOLDSET refused) and the two empty column-3 chores (park_decline 0,
dce_firable 0). Column 2 stays a priced future emitter phase. Axis law all
phase: spend on SIZE, graded on `-Os`; no time claim is written anywhere.

What shipped: optk rule 17 (`fp17`, the trim DROP arm, SIZE set - fires on
`-Os` AND `-O`, never plain; plain cannot fire structurally since opt_pass
is entered only under -O/-Os). It deletes the head `mov r7, sp` and the
tail `mov sp, r7` only when the window is r7-clean AND sp-balanced: any
call, any other r7 use, any mid-body sp change refuses. Ride-through of
calls is NOT implemented - it is named as a priced future extension that
needs an owner call and its own attribution run. Commits `62bff29` (RED
fixtures sz24fp + shape detectors + pre-rule goldens), `eeb2b03` (the rule
+ 24 re-blessed goldens + 2 new sz24fp goldens), `16700f9` (comment-truth
fix from review).

Attribution: 32 pins moved = 16 sources x 2 faces (final review: 18 sources:
8 both-face + 10 one-face; 21 firings `-O`, 11+10 shared `-Os`); every moved
line is a pair deletion; head count = tail count = the KOPTFIRE 17 count (21
firings a face); zero residuals. edit.s `tlen` + `sels` fire; plain fires zero.
Probe re-check: sz0_pairs 33 -> 31 (edit.s alone), columns 1 and 2 unmoved,
corpus digest `e390d186...` ->
`8ca19deb525e4a2a990e18cb16477f25b0ee51fce252b4e8acc6e5df4bb6670c`. The
app win: 2 pair firings = 8 B of machine encodings and 48 B of `.s` text a
face; the ledgers move with edit.s alone, `-Os` 555091 -> 555043 B and
`-O` 551676 -> 551628 B (the `-O` number is measured by
`check_kiln --opt-asm`).

kiln.bin restated (the bootstrap law, forced committed-cc double build):
`./src/compiler/cc -I src/kiln -o /tmp/.../kiln.b1.cbin src/kiln/*.c`
twice, `cmp` clean and equal to make's binary; sha256
`3232829e8f6fa79a1fbb2f1ed67edcae6af802bf8141eb49661bc8db9829b7b9`,
396211 B. `root/bin` is gitignored - this section is the receipt.

## CLOSE receipt run (2026-12-15, head `16700f9`, clean tree)

```
make                                   -> make: Nothing to be done for 'all'.
make check                             -> ok: 14 case(s)   (suite end, all green)
make ref && python3 tools/check_ref.py -> identical: 38, excluded (init code): 4,
                                          excluded (newer builtins): 12,
                                          excluded (static syntax): 1,
                                          different: 0 (rc 0)
python3 tools/check_kiln.py --pc       -> ok: 495 case(s)
python3 tools/check_kiln.py --opt-asm  -> ok: 17 app(s), 199 golden(s), 23 opt case(s)
                                          app .s size: 616585 -> 551628 bytes
                                          (-64957, -10.5%)
python3 tools/check_ports.py --pc        -> ok: 224 case(s), 4 fail (repo mount)
python3 tools/check_ports.py --pc --opt  -> ok: 448 case(s), 8 fail (repo mount)
sha256sum root/bin/editk.bin  -> 227f09f8... 37865 B (frozen, unmoved)
sha256sum build/lib/libt2.a   -> c90178bb... 2874 B  (frozen, unmoved)
sha256sum root/bin/kiln.bin   -> 3232829e8f6fa79a... 396211 B
```

The 4 `--pc` fails and their 8 `-O`-face twins are exactly the known ls
cases (dir-dates, dir-mixed, longname-1100, root-listing): listing-ORDER
diffs only, this mount's ext4 directory order against the bless machine's
(reproduced at the gate commit with byte-identical binaries, C leg == port
leg on every failing case; the goldens are NOT re-blessed here - they are
correct on the bless machine, see the parked item 7). Full-matrix receipts
at this head from a detached worktree on the sandbox's other ext4 partition
(`/tmp/opencode/wt24` at `16700f9`, `make` + `make host` run there):
`check_ports.py --pc` `ok: 228 case(s), 0 fail, 0 signal death(s),
0 timeout(s)` and `check_ports.py --pc --opt` `ok: 456 case(s), 0 fail,
0 signal death(s), 0 timeout(s)`.

Board legs stay owner-gated and are NOT part of this phase's plan.

## PARKED (phase 24 close)

1. Column-2 emitter-phase on-ramp: an `@prom`-style channel, with the
   channel-free const_idx dead-trap slice first (97 sites, all provably
   dead traps, ~592 B banked at 6.10 B/site, plus unpriced orphan tails);
   loop_bounded 12, fresh_len 81 and other 307 need the channel.
2. cc's licm is dead code: its livo guards (licm.c:319-324, 342-344)
   reject the marks pass 2 itself places, so committed cc hoists nothing.
   A cc-side finding worth its own look; kiln phase 24 found it by
   mirroring.
3. fp17 ABI call ride-through (let calls pass the r7-clean window on the
   ABI's word, a callee restoring r7 and sp behind its own pair): a priced
   future extension; owner call + its own attribution run. The shipped rule
   refuses calls (pin: parkrmw's probe2, commit `16700f9`).
4. peep_dce stays parked: 0/224 (phase-21 mutation probe) and 0 corpus
   firings twice over (engine id 9 zero times over the 517-source case
   corpus, probe text count 0).
5. The full frameless dismantle (rewrite the r7 reads sp-relative, cc's
   branch-to-pop form): the only road past the pair win on this item;
   phase 21's parked frameless item (ladder register item 4).
6. `check_ports --board --opt` flag trap (the `--board` path short-circuits
   before the `--opt` branch): documented at the phase-23 close, unchanged.
7. The ls goldens pin the bless machine's ext4 dir order: the 4
   `check_ports --pc` ls fails on this sandbox mount are that dependence
   (reproduced at the gate commit with byte-identical binaries; NOT
   re-blessed). Possible papercut: sort `ls` output, owner's call.
8. `build/ref/cc` cannot compile `src/kiln/optk.c` at any recent head (the
   kiln C dialect postdates the ref dialect; it fails identically on the
   untouched file at the ref commit). The bootstrap proof for kiln is the
   committed-cc double build + `check_ref` 38/0, not the ref cc.

Record honesty: task 5 ran without a written brief - its branch depended on
the owner-gate answer, so the dispatch text carried the requirements. Kept
here so the record says so.

## Next phase first touch (from the final whole-branch review, 2026-12-16)

Three wording/coverage nits, none merge-gating, to land as one small
docs/comment commit on top of the merge:

- HANDOVER 0aj. and NOTES CLOSE: "32 pins = 16 sources x 2 faces" - the
  true split is 18 sources (8 both-face + 10 one-face), 21 firings on
  `-O`, 11 on `-Os`; add the split so nobody re-derives it painfully.
- optk.c `in_speed_set` header: the inserted "pair dismantle 17" sits in
  a sentence enumerating peep()'s kfire numbers; 17 is a trim-arm id with
  its own KOPTFIRE line - reword the list.
- sz24fp.kiln: the sp-belt refusal (the `resized` shape) has no small
  labeled case of its own (pinned only inside the edit port golden);
  add a `moved` fn if the dialect can spell a frame-0 body push, so all
  four refusals (r7 reader, call, drain-not-on-return, sp traffic) each
  have a small labeled case.


