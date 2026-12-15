# NOTES-phase24: the size probe - three columns, one gate

Spec: docs/superpowers/specs/2026-12-15-kiln-phase24-size-probe-design.md.
Probe: tools/fingerprint_size24.py (the fingerprint_promote law: every table
below equals the probe's printed output byte-for-byte; regenerate with the
command each table prints). Corpus: build/fp24 -Os faces, 17 apps + 5 kbench
twins, digest `e390d186de4d33ac10a694246ff0f4f4d5c3470068a34f6fcc86528aba63f86e`
at this head.

## Goal

Measure before writing the pass: column 3 (park declines, sz==0 frame-pointer
pairs, peep_dce keep-or-drop) first; column 1 (licm mirror) and column 2
(trap census) land in later tasks on the same module seams (load_lines,
col3-style column fns, the fixtures harness at tests/probes/sz24/).

## Current hypothesis

Column 3's park item is EMPTY on the probe corpus and the dce item stays
parked; the sz==0 pair is the only live chore here. Measured at this head
(`python3 tools/fingerprint_size24.py --fixtures && python3
fingerprint_size24.py --emit && python3 tools/fingerprint_size24.py --column 3`):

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
  per-file exact. Each pair is 2 lines / ~20 bytes a function; a full
  frameless dismantle (the phase-21 parked item) would price against this.
- dce_firable TOTAL 0 (approx): peep_dce (id 9, co-aligned, so it already ran
  on -Os) is still UNOBSERVABLE - the engine fires id 9 ZERO times over the
  517-source case corpus, and the text approximation finds zero residue over
  the whole corpus too. The keep-or-drop question (phase 21's 0/224) stays
  parked: nothing is being left on the table by keeping the rule.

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
- Why the census is small on -Os: of the 79 loop regions containing an
  `addw rX, r9, #N` line, 34 bail whole on an it block in the body (cc's
  opkind!=0 skip, licm.c:182), most of the rest are call-locked (bl kills an
  r0-r3 destination at move time, licm.c:337) or stack-locked (cstack,
  licm.c:308); kiln's in-loop `movw+adds rX, r9, rY` chains never hoist under
  licm's own wmask law (the movw half reads no r9 and never marks, licm.c:297
  -315) - pinned by tests/probes/sz24/licmrefuse. Tor9 had already folded the
  rest: 1012 of the corpus's 1408 `addw r?, r9, #N` lines stand outside any
  loop at all.

## Ruled out

(nothing yet beyond the two empty items above: park-decline widening and
peep_dce are measured empty on the probe corpus at this head)

## Next

Column 2 (the trap-branch census) as Task 3; the column-1 and column-3 rows
above move into the phase ledger once all three columns print. The column-1
SIZE-gate conversation is the FOLDSET licensing question (back-to-owner fork,
spec Goals 1), not the static number.

## Column 2 - trap-branch census (Task 3)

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
(the register-bump and the hoisted-bound spellings), fresh_len 1, other 2;
its `bne.w kL2` fold-shape mimics are the negative pins: shape alone would
count 30 user branches per corpus run, the tail-label law is what separates
them). Regions: licm_regions (Task 2) - the spec's one authoritative region
law, and measured at this head the simpler head..last-back-edge law adds
ZERO trap sites over it (218 = 218). loop_bounded: the index is a register
the region writes only by constant-step bumps (no call inside), or a
FRAME-SLOT counter - kiln has no register allocation, so its loop counters
live in `[r7, #-N]` slots and the pure-register law reads ZERO sites on the
corpus; the census therefore recognizes kiln's canonical slot-bump lowering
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
  holds (the probe refuses a zero census): 497 equals the independent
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
  future EMITTER phase, it is not implementable as an -Os optk rule this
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
