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
