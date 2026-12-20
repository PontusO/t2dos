# Kiln phase 26: the speed probe - where does kiln -O lose the 1.84x?

Date 2026-12-18. Branch `kiln-26` (from main `d0cac9a`). Owner ruling
2026-12-18: option 1 - PROBE ONLY. This phase measures and prices; it
ships no rules. The owner picked it over probe-and-fix so that a follow-up
speed phase can never waste itself on a refuted hypothesis, and so its
gate can be pre-registered from measured numbers the way phases 23..25
did.

## Why

The card says kiln `-O` runs the kbench twins in 1.84x cc `-O`'s time
(fresh baseline 2026-12-18, face `1549717f`/414263, digests equal across
all five builds): argwalk 2.36x, wordfreq 2.21x, hexfmt 1.84x, linecount
1.67x, checksum 1.59x; totals 83043 ms vs 45246 ms. Register allocation
is REFUTED as the cause - phase 23 shipped cc's promote law and the gap
did not blink (1.85x -> 1.83x, time-neutral on silicon). No other cause
has ever been measured. The ladder carries the gap as unprobed and
unpriced. The C-compiler phases showed what a measured gap buys: each
program's improvement, priced, before any rule was written.

## Goals

- A per-twin, per-cause price list, in card-measured cycles, that says
  where each twin's lost milliseconds are.
- An honest closure: per twin, the named causes' prices must cover at
  least 80% of the measured gap, or the residual ships as a NAMED
  unattributed line with its size.
- A ranked list of fix candidates: each with its measured win, a
  projected size cost, and the twins it would move.
- A proposed gate floor (a percentage-of-baseline number) for the
  follow-up speed phase, derived from these measurements, for the owner
  to pre-register or amend.
- All harnesses committed and re-runnable, so the next phase re-prices
  with one command per leg.

## Non-goals

- No new optimizer rule, no optk or cc change, no golden move. The
  shipping face does not move this phase.
- No size claims (the size gap has structural causes - linked runtime -
  and is not this probe's question).
- No qemu-based claims: qemu is smoke only; the card is the oracle.

## Anti-goals

- A number that cannot be re-measured. Every ms in the record carries
  its command, its build, its face hash.
- Tuning a twin to flatter a compiler, or blessing a price from a
  single run.
- Concluding a cause from instruction counting alone. Static diffing
  CLASSIFIES and generates candidate causes; only card measurement
  PRICES.

## The laws (binding on plan and execution)

1. PROBE-ONLY LAW. Zero changes to `src/`, `root/`, `tests/kbench/*`
   twins, goldens, or the Makefile build inputs. Committed additions are
   probe tools (`tools/`), microkernels + fixtures (`tests/` probe
   areas), and the records. Instrumented twin copies are scratch under
   `build/` (gitignored), print extra timing lines, and their digests
   must still equal the reference digest before their splits are trusted.
2. CARD LAW. Every claimed timing comes from the board (owner-gated
   legs, listed below). Best of 3 per binary where the harness allows;
   in-session baseline re-times are MANDATORY before any comparison
   against a recorded number (the phase-23 drift lesson is binding);
   record the board's `kiln.bin`/`cc.bin` hashes with every table.
   UNITS: milliseconds are the authoritative unit - the card's clock
   source is `millis()` and nothing on it measures sub-millisecond.
   Cycles are DERIVED and illustrative: LEG A carries a
   clock-calibration microkernel (a fixed known-cycle busy loop timed
   in ms) so the effective MHz is itself a card measurement, and every
   cycle figure states the calibration it came from. This keeps the
   anti-goal (no unmeasurable numbers) true for cycles too.
   STAMPS: the byte-equal stamp law covers the STATIC tables only;
   timing tables cannot be byte-stable, so they carry instead the
   command, the build hashes, the session, and the best-of-3 runs.
3. PRICE LAW. A cause's price is the card-measured ms (or cycles at the
   card clock) of twins or microkernels that differ ONLY in that cause.
   Where a cause cannot be isolated on either compiler side, it is
   reported as UNPRICED with its static evidence, never as a converted
   instruction count.
4. ATTRIBUTION LAW. Per twin: sum of attributed cause prices vs the
   measured gap is printed as coverage %. Coverage below 80% is allowed
   ONLY with a named, sized UNATTRIBUTED row. Zero silent slack, the
   same spirit as the phase-25 receipt equation. Where two priced causes
   interact (a price that exists only while another cause stands -
   ruling 2026-12-18), the interaction gets its OWN named INTERACTION
   row in the matrix, measured where a paired kernel can isolate it,
   never folded silently into UNATTRIBUTED.
5. CAUSE-CLASS LAW. Candidate classes are a starting checklist, not a
   cage: loop-variant addressing (the licm hunch - cc has `licm.c`,
   optk has no motion pass), multiply/strength-reduction gaps, addressing
   mode depth (extra `add`/`mov` per access), call vs inline for runtime
   helpers, byte-vs-word access width, spill/move density, table lookup
   shapes, and branch granularity. The probe must also report cause
   classes it finds that are NOT on this list (discovered classes are
   first-class results).
6. GATE-PROPOSAL LAW. The close-out carries the proposed floor for the
   follow-up speed phase in the owner's pre-registration shape: "the
   next speed rule must cut the card total by at least X% of the measured
   baseline, or the follow-up is killed", with X derived from the ranked
   list (top candidate's projected win, discounted), not from hope.

## Method - three instruments

Harness note (builder-check call): the probe rides NEW tools
(`tools/probe_speed26*.py` and kernel fixtures), never edits
`tools/bench_kiln.py` - that harness is the committed baseline's oracle
and this phase must leave it byte-unchanged (PROBE-ONLY LAW).

1. STATIC DIFF (prices nothing): for each twin, disassemble the kiln
   `-O` and cc `-O` build (both are committed-toolchain builds), find
   the hot loops (back edges; trip counts from the twin sources), and
   diff the per-iteration instruction profile loop by loop. Output: per
   twin, per hot loop, a list of candidate cause classes with their
   static deltas. This points the other two instruments.
2. PHASE SPLITS (locates the gap): scratch instrumented copies of each
   twin (digest still equal, extra `time <phase> <ms>` lines) timed on
   the card, both compilers, best of 3. Output: per twin, which phases
   hold the gap in ms. Cross-check: phase totals must reproduce the
   unmodified twin's time within single-run noise, or the instrument is
   the lie and gets fixed first.
3. MICROKERNEL PRICING (prices the causes): small committed kernels,
   one isolated shape each (per checklist class plus discovered ones),
   written in both dialects, same trip counts, card-timed best of 3.
   Each gives a cycles-per-iteration delta = that cause's price.
   Consistency check per twin: predicted price (microkernel delta x the
   twin's iteration counts) vs the phase-split delta, printed side by
   side; gross mismatches are reported and investigated, not averaged
   away.

## Board legs (owner-gated, one at a time, in this order)

Owner rulings 2026-12-18: LEG A is SIZED FOR UP TO ~2 HOURS of card
time - price the full checklist plus discovered classes in one session,
with room to spare; stage checkpoint-per-binary (every priced binary
records its put-hash, its runs, and its result the moment it finishes,
so a session that dies resumes where it stopped instead of re-paying);
and a hang-resume stays INSIDE the same leg as long as no compiler byte
changes between attempts (a new compiler byte would invalidate the
earlier prices, so it would need a fresh leg and fresh in-session
baselines). NO RULING STOP between the static diff and LEG A (the owner
waived the gate-menu pattern for this phase): the plan prices the full
checklist plus whatever the static diff discovers, in one go. The only
owner stops left are the LEG A go-ahead itself and LEG B if needed.

- LEG A: microkernel + instrumented-twin pricing suite on the card (the
  big one; sized per above for ~2 h, run as one session, everything
  staged, all binaries' digests checked on put/fetch).
- LEG B (only if the attribution needs it): any re-price or added kernel
  the close-out review demands.

Everything else (disassembly, classification, arithmetic) runs on the
PC. No board leg may start without the owner's go-ahead for that leg.

## Deliverables and acceptance

- `docs/NOTES-phase26.md`: the full record - static tables, splits,
  microkernel matrix (byte-equal stamped tables, the phase-24/25
  pattern), the attribution matrix with coverage %, the ranked fix
  list with projected wins and size costs, the UNATTRIBUTED/UNPRICED
  rows if any, and the gate-floor proposal.
- `tools/` probe harnesses with regenerate commands in every table.
- HANDOVER `0al.` close-out + ladder restatement of the gap entry
  (unprobed -> measured, causes and prices).
- ACCEPTANCE: per-twin coverage >= 80% or named sized residual; every
  price card-derived and command-reproducible; the ranked list and gate
  proposal delivered; whole freeze suite untouched and green as proof
  nothing shipped (`make check`, `check_ref` 38/0, `check_kiln --pc` +
  `--opt-asm` unchanged goldens, freeze hashes `227f09f8`/37865 and
  `c90178bb`/2874, `kiln.bin` still `1549717f`/414263).

## What stays parked for the owner after this phase

- The follow-up speed phase itself (build the top-ranked cause's rule),
  gated by the pre-registered floor.
- The emitter-knowledge trap slice (~2400 B size item, still queued).
- Phase 26's own first-touch bank: the ten carried minors from phase 25
  (docs nits + compiler hygiene) ride the NEXT builder phase's first
  touch, not this probe-only one (PROBE-ONLY LAW).
