# NOTES-phase23 - kiln phase 23: promote with emitter knowledge

## Goal

Make kiln's `-O` keep hot scalar locals in registers. The ruling on record
splits promote into two steps: 3a, a flag-gated reattribution of the
emitter's own park idioms (the `subw rA,r7,#N` address materializations the
emitter emits for scalar slots), then 3b, the phase-22 law port with the
side channel replacing law 1. Task 0 is the GATE 1 population probe run
BEFORE any compiler code: count, over the committed `kiln -O -S` text (which
pre-split IS the future `-Os` face), which scalar slots become promotable
once the park idioms are reattributed (the ELIGIBLE column) versus under the
strict phase-22 law (the STRICT column). No `src/` change; probe + verdict
only.

## GATE 1 VERDICT: PASS

    GATE 1: mean 3.036 >= 1.0 AND share 83.2% >= 30% -> PASS

Both thresholds clear with a large margin, on the literal (strict) reading
of the park law. The phase continues to Task 1 (the `-Os`/`-O` flag split).

## Command and determinism

    python3 tools/probe_promote23.py > /tmp/p23.txt && sort -k1 /tmp/p23.txt | md5sum

Run twice at head (kiln-23, `make` first): md5
`a02207d7679a8d5621964f0a0f09b831` both times, and the unsorted outputs are
byte-identical. The probe re-emits the corpus (`kiln -O -S`, deterministic)
into `build/probe23/` on every run; the full per-function table and the
per-function slot list (the cross-check input for Task 5) regenerate with
that one command.

## Corpus

`fingerprint_promote.py`'s emit convention for the app population: the 17
`src/kiln/apps/*.kiln` port apps plus the five kbench twins
`tests/kbench/*.kiln`, each emitted `kiln -O -S`. (`tests/ports/` turned out
to hold only the C ports' asm/cases/golden/optasm trees, no `.kiln` sources,
so the brief's "tests/ports app sources" reads onto `src/kiln/apps`.) The
emitted windows include the prelude functions an app keeps after `-O`
(print, append_int, put_int, ...); their frame layouts are parsed from
`src/kiln/prelude.kiln`, so 112/112 windows map to a source layout
(unknown-fn count: 0).

## Definitions used (both columns unless stated)

- Frame-cell layout mirrors emit.c `var_addr`: local k (every `let` AND every
  `region` KMark cell, parse.c:884) at `r7 - 4*(k+1)`, parameter p at
  `r7 + 8 + extra + 4*(nparams-1-p)`, `extra` 4 for `-> buf`/`-> struct`
  returns. All 112 windows mapped every observed slot (unmapped: 0, far: 0).
- Scalar means the declaration is a plain `let x = <expr>` (not
  `[byte; N]`/`[int; N]`, not `buf`, not a ` in region` binding, not
  `clone`) and the name never appears as `&name`/`&mut name` in the function
  (the source spell-check of the brief's "not `: B`/`: S`-passed": kiln
  spells the B/S-marked argument exactly as `&name`, and `&&` is not a
  borrow). Non-scalar cells (arrays, region bufs, KMark cells, borrow
  params) are vetoed out of both columns.
- ELIGIBLE (the new 3a-side law, on text): a slot's only address
  materializations are plain `ldr/str rV,[r7,#off]` accesses, or the idioms
  (i) `subw rA,r7,#N` then `ldr/str rV,[rA]`, (ii) the `mov rB,rA` handoff
  with no intervening write to A or B, or (iii) the park
  `subw rA,r7,#N ; push {rA} ; X ; pop {rB} ; ldr/str rV,[rB]` with X
  locally safe: every push inside X matched by a pop inside X, no bare
  `[sp`/`[sp,#N]` reference inside X, and no barrier line between the push
  and the pop. "Barrier" here is read literally as the build_lines K_BAR
  class (bl, blx including the `blx r8` syscall leg, bx, the epilogue pop).
  Any other use of a materialized address (pointer arithmetic, storing or
  pushing the address itself, an unclosed or unaccessed park) marks the slot
  strict-only.
- STRICT (the phase-22 ruling's column): the law-1 mirror from
  `tools/fingerprint_promote.py` - a slot dies on ANY subw/addw naming it,
  candidates are the plain-only slots. Cross-check: before vetoes the probe
  counts 188 such slots corpus-wide; `fingerprint_promote.py`'s own
  `weights()` mirror counts 188 candidates on the same emitted text. The
  mirror is exact, not approximate. The same scalar vetoes are then applied
  so the two columns are comparable (140 after vetoes).
- Selection column `sel`: law 5 weights (1 per access x8 per while-nest
  level, cc's cap), law 6b (first plain reference is a load), the calllive
  mirror (law 4), pool variant B, top 5, cc order. `sel` is informational
  for the gate (the gate counts eligible slots).
- Access share = (accesses on ELIGIBLE slots, park-idiom accesses included)
  / (plain `[r7,#off]` accesses corpus-wide). Since the numerator's idiom
  traffic never appeared as a plain line, a group's share can exceed 100%
  (kbench: 100.9%): the parks are net-new traffic the strict law simply
  loses.

## Corpus totals (the two-column table)

Per-function rows and the per-slot list: regenerate with the command above
(112 rows + 589 slot lines; classes: 200 eligible, 140 strict (plain-only,
eligible by construction), 99 escaped, 150 non-scalar cells).

    group apps   fns=92   sc=345  sl=113  el=260  pacc=1595  eacc=1251  mean 2.826 slots/fn, 78.4% of plain accesses
    group kbench fns=20   sc=94   sl=27   el=80   pacc=433   eacc=437   mean 4.000 slots/fn, 100.9% of plain accesses

    fns=112 bail=0 scalar_slots=439 strict=140 eligible=340 eligible*=367 pacc=2028 eacc=1688 eacc*=1811 iacc=369 sacc=445 sel=156 unmapped=0 far=0 parks_refused=149

    STRICT   column: mean 1.250 slots/fn, 21.9% of plain accesses
    ELIGIBLE column: mean 3.036 slots/fn, 83.2% of plain accesses
    SENSITIVITY (park across syscall leg): mean 3.277 slots/fn, 89.3%
    GATE 1: mean 3.036 >= 1.0 AND share 83.2% >= 30% -> PASS

The STRICT column is the phase-22 ruling's sensitivity on record: strict
alone would sit at 1.250 slots/fn and 21.9% of accesses - share already
under the 30% bar - which is exactly why the 3a reattribution step is the
phase's core rather than a refinement.

## Reading the numbers

- The park idioms are the emitter's own shape, not source noise: of the 340
  eligible slots, 369 accesses ride idioms, and 149 parks are refused by
  the literal park law: 122 because X crosses a call or syscall leg (the
  `let fd = open(...)`-style result parks - fd, rd, t0, ca, cb, written:
  the address is parked so the callee result can be stored through it
  afterwards) and 27 because X references `[sp` (parks around hand-built
  argument blocks).
- SENSITIVITY column (`el*`, `eacc*`): if the park law's "no barrier" is
  read as "no bl" (the syscall leg preserves r4-r11 and is not a call for
  calllive per the phase-22 law 3), 27 more slots and 123 more accesses
  become eligible (mean 3.277, 89.3%). The gate PASSES on both readings, so
  Task 3a can pick either law without touching the verdict; the strict
  literal reading is the probe's default and the one recorded for the gate.
- 99 scalar slots stay escaped under the literal park law (72 under the
  sensitivity reading): real address escapes like `&name` at a call plus
  the pointer-walking idioms the law must not touch, and 150 non-scalar
  cells (arrays, region bufs, region KMark cells, borrow params) are out
  by the source law.
- `sel=156` says the top-5 pool, law 6b and calllive thin the 340 eligible
  down to ~1.4 selected registers per function on average - enough for the
  promote leg to pay for its prologue, and the shape of what 3b should
  hand out.

## Flag split (Task 1): the `-Os`/`-O` axes

The axes landed with the speed set EMPTY, so both faces emit identically and
the existing `tests/kiln/golden-opt/` goldens now pin BOTH faces. What is in
place for Tasks 4/5 to hang promote and the reattribution off:

- `main.c` flag parse: `-O` sets `optO` and `optSpeed`; `-Os` sets `optO`
  only. `-O` wins when both appear (order-free: both set `optO`, only `-O`
  ever sets the speed bit; verified both orders emit the pinned bytes).
  `optSpeed` is a plain global (main.c) externed in `kiln.h`.
- `optk.c` flag-axes section: `in_speed_set(id)` (answers 0 for every id -
  the speed set is empty at the split) and the gate `rule_face(id)` reading
  `if (in_speed_set(id) && !optSpeed) return 0;`. Every `peep()` dispatch arm
  rides `rule_face(N)` with its kfire id (1 br, 2 push, 4 r1fr, 5 ite, 6
  astore, 7 ld, 8 tor9, 9 dce); the trim sweep asks ids 10/11 together since
  trim_fn answers SHRINK or DROP from inside. A speed-leaning rule joins by
  listing its id in `in_speed_set` and never otherwise; the `-Os` face then
  keeps answering these goldens forever.
- Harnesses: `check_kiln --opt-asm` compiles every app, goldened case and opt
  case with `kiln -O -S` AND `kiln -Os -S` and grades each face against the
  same golden/contract bytes (both faces: 17 apps, 199 goldens, 12 opt
  cases). `check_ports --pc --opt` stages and grades the WHOLE matrix once
  per face (16 port binaries per face, 456 = 2 x 228 case-legs, same plain
  goldens); both faces link the same `libt2o.a` (ruling: the archive is not
  this axis, no `libt2s`). `stage_opt_bins(cases, flag)` is the per-face
  builder and the grading loop is the extracted `grade_cases()` so every
  face runs the identical matrix.
- Freeze evidence: flag-off byte-frozen (`check_ref` identical 38 / different
  0; `make check`, `check_kiln --pc` 495, `check_edit --pc` 14,
  `check_ports --pc` 228/0, `check_libs` 12 all green); `editk.bin`
  227f09f8/37865 and plain `libt2.a` c90178bb/2874 unmoved; the committed cc
  builds `root/bin/kiln.bin` from the new sources (byte-identical to a
  standalone whole-corpus `src/compiler/cc` link). `build/ref/cc` refuses
  `src/kiln/optk.c` at its pre-existing line 216 on the UNCHANGED baseline
  too (ref predates kiln syntax; kiln's subset gate is the committed cc).

## Next

Task 2: the escape flags and the `@prom` side channel (strip verified first).
