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

## Ruled out

(nothing yet beyond the two empty items above: park-decline widening and
peep_dce are measured empty on the probe corpus at this head)

## Next

Column 1 (the licm mirror over the same -Os text, static + reachable
projections + the labeled fictions) as Task 2; the column-3 rows above move
into the phase ledger once all three columns print.
