# Kiln phase 27: the speed rule - strength-reduce hot-loop addressing, or die at the gate

## Why

Phase 26 (merged at `da5e734`) priced the 1.83x card gap between
`kiln -O` and `cc -O` and left a standing mandate (HANDOVER `0al.`,
GATE-PROPOSAL LAW): the next speed rule must cut the card total by at
least 1.0 percent of the measured baseline (~830 ms of the 82753 ms
legA26 kiln -O total, re-timed in-session) or the phase is killed.

The probe's EXCESS column says what kiln pays per iteration that cc
does not, net of cc's own cost of the same source shape. The loop
addressing class carries excess 0.000120 ms/iter and is present in
every twin's hot loop with the highest trip counts (checksum roll
55.1M iters, linecount scan 24.8M, hexfmt/wordfreq 8.3M). The static
diff shows the mechanism plainly: cc keeps the loop cursor and the
array base in registers and does one indexed access per iteration,
while kiln rebuilds the address every pass - recompute `index *
stride`, rebuild the base, read-modify-write the index through a
stack slot - plus its bounds-trap guard. A prior phase would have
projected a win from instruction counts; phase 23's promote is the
cautionary tale (-16.7 percent predicted size-as-speed, -0.35 percent
realized: machine drift). This phase therefore ships behind a card
measurement, not a projection.

The other levers are ruled out before the start, not after a failure:
- More register allocation (approach C): the ladder's own verdict
  after phase 26 is "a fresh causal probe, not more allocation";
  phase 23 shipped promote and it measured time-neutral. Rule 19
  IS that fresh causal probe; register residency of its cursor is
  delivery, scoped by law 10's carve-out and the pinned decisions
  of every pre-existing slot.
- licm hoisting: phase 24's measured KILL (hoisting grows text; cc's
  own licm is dead code).
- Trap-guard deadness at loop bounds: needs loop-region and IV-bound
  analysis that neither optk's text windows nor this phase's budget
  honestly carries; it stays parked as a size-flavored follow-up.
- Width classes (byte/word RMW): highest excess per iteration but no
  honest mechanism at source or emitter level - kiln's RMW shape is
  the store semantics, not removable work.

## Goals

1. A new speed-set rule (id 19, "bump") in kiln that strength-reduces
   array addressing in counted loops: a compiler-synthesized cursor
   slot holds the ACCESS ADDRESS (base + index*stride), initialized
   once at loop entry with the same arithmetic the in-loop access
   used, and bumped by `step*stride` per iteration beside the index
   update. The per-iteration multiply (stride > 1) and the base
   reload / address rebuild (every stride, including the byte-array
   scans that dominate the twins' hot loops) collapse to one
   register-indirect access. The bounds-trap guard does NOT move to
   the cursor: it keeps comparing the element index against the
   element count exactly as today, and the trap tail still prints
   the index. The cursor is read only on accesses the guard let
   through.
2. Trap-equivalence: for every input, the rule fires or aborts on
   exactly the same access as before (the bump chain equals the
   product mod 2^32 by induction, so the guard sees identical bits;
   this must be tested with loops that deliberately walk out of
   range, on both faces).
3. Digest-equality on all five kbench twins (the digest gate law:
   changed behavior is refused, never reported).
4. The gate: an in-session card session that re-times the baseline,
   rebuilds the twins with the rule, and re-times - the kiln -O
   total must drop by >= 1.0 percent (>= ~830 ms) or the rule does
   not ship: it is killed, recorded, and the phase closes with
   nothing shipped and a full account of where the ms actually went.
5. Attribution: per-loop band deltas (phase 26 split harness) before
   and after, so the record says which loops got faster by how much;
   every moved golden line attributed to the rule's firings.

## Non-goals

- No change to `cc` (the C compiler), the kernel, or the syscall
  surface.
- No new loop analysis framework: the rule lives where kiln already
  knows loops (the emitter, which sees the parse tree) - optk stays
  a text post-pass with its straight-line windows.
- No promote/reattr changes EXCEPT the one carve-out law 10 allows:
  admission of rule-19-synthesized cursor slots to the existing
  promote channel, with every existing scalar's promote decision
  pinned byte-identical (proof: -O outputs of every app where rule
  19 fires zero times are byte-identical to before). This is not
  the banned "more allocation": the ban was on widening the pool of
  pre-existing slots (phase 23's lesson); here allocation is only
  the delivery vehicle for one named causal lever, scoped to slots
  that do not exist unless rule 19 creates them. No -Os changes
  (the rule is speed-set only, like ids 13/14/15/16).
- No attempt to price the uniform 30-59 cyc/iter residue beyond
  reporting what the rule's win leaves behind.

## Anti-goals

- Shipping on a projection. The phase-23 lesson is the law: only a
  same-session, same-card re-time counts as a win.
- A rule that gambles when it is unsure. Every refusal condition is
  fail-closed: if the loop does not match the shape exactly, emit
  today's code unchanged, byte-identical.
- Touching the plain faces. `root/bin/editk.bin` `227f09f8`/37865,
  plain `build/lib/libt2.a` `c90178bb`/2874, plain `.s` goldens,
  `check_edit` parity: byte-unchanged or the phase is wrong.
- Optimizing the kbench twins specifically. The rule shape comes
  from the twins because that is where the gap was measured, but it
  must fire (or refuse) by the source-level shape, not by a twin
  fingerprint.

## The laws (binding on plan and execution)

1. GATE LAW (inherited, GATE-PROPOSAL LAW): the realized win is the
   kiln -O card total drop, best-of-3 per face, baseline re-timed in
   the SAME session on the SAME card before the new faces run, floor
   1.0 percent. Below the floor, the rule is killed: optk/emit revert
   to the shipped bytes, the goldens revert, and the phase ships
   records only. No owner stop is needed for a kill; a kill IS the
   gate working. (An above-floor win still needs the owner's merge
   word as always.)
2. TRAP-EQUIVALENCE LAW: the bounds trap must fire on exactly the
   same access for every input. This holds BY CONSTRUCTION, not by
   induction on the guard: the guard, its compare, its constant/count
   source and its trap tail are UNCHANGED emission checking the real
   index; the cursor only ever forms the address of accesses the
   guard let through, and cursor_k = base + index_k * stride
   (mod 2^32) by induction, so a passing guard sees the identical
   address bits today's rebuild computed. No input can distinguish
   the faces - including the wrap cases (huge or negative indices)
   that a cursor-guard variant would get wrong. Proof obligations:
   the invariant stated with the firing conditions, PLUS a built
   test: a program whose index crosses the count threshold mid-loop
   AND a program with a wrapping index, run on both faces, same
   output bytes, same raise/exit behavior, at the PC/qemu level and
   in the on-card leg.
3. DIGEST LAW (phase 21/26 house law): all five kbench twins,
   `kiln -O` with the rule vs without, digests equal, checked before
   any timing is believed.
4. PLAIN FREEZE: rule fires only on the speed face (`optSpeed`); the
   plain and `-Os` emission and every frozen digest named above stay
   byte-identical; plain `.s` goldens and `check_edit --pc` untouched.
5. BOOTSTRAP LAW: emit.c/optk.c changes stay inside the committed
   cc's C subset; the committed cc must build the new kiln byte-
   deterministically (double build), and `check_ref` stays green
   (cc itself untouched).
6. FAIL-CLOSED LAW: the rule ships with a named refusal list, each
   refusal covered by a test case that pins byte-identical output:
   index written anywhere but the single +step latch; stride or step
   not a compile-time constant; the access base expression not
   loop-invariant (base pointer written in the loop); accesses on
   the buf/runtime-length or dyntrap paths the shape does not cover;
   multiple loops sharing the index variable; nested loops;
   loop-entry not a straight fall-through (label in between); limit
   forms the shape does not cover - refuse. Unknown is refuse.
7. ATTRIBUTION LAW: every moved line in `tests/kiln/golden-opt/`
   and `tests/ports/optasm/` goldens is attributed to a named firing
   (app, loop, site); a moved line with no firing is a bug, a firing
   with no moved line is a bug. The kbench band deltas (split
   harness) localize the win before/after; report per-loop ms, never
   an average across loops.
8. CARD LAW (phase 26, unchanged): ms only from the card, cycles
   only via the session's own Kcal echo, one program on the serial
   port at a time, board legs one at a time, digests checked on
   put/fetch.
9. SIZE HONESTY: strength reduction may ADD bytes (init + bump per
   firing vs removed mul/rebuild per access). The apps -Os ledger
   must not move (rule is -O only); the -O apps `.s` ledger is
   reported before/after; a net -O size blow-up beyond +0.5 percent
   of the -O apps text total is a KILL condition beside the speed
   gate.
10. PRE-PROBE LAW (cheap-kill, added by builder check): the win in
   the byte-array loops that carry the gate (~96M hot iters with no
   multiply to remove) exists ONLY IF the cursor ends up in a
    register. Before any card time is spent, a PC pre-probe must
   show, on the twins' hot loops, that a rule-19 cursor slot wins a
   promote channel (first under existing promote law unchanged; if
   existing law declines it, after applying the cursor-admission
   carve-out in Non-goals). If the cursor still does not win a channel, the
   phase KILLs on the PC with the emission evidence recorded - no
   card session runs. The pre-probe's emit listings and promote
   fire lines are stamped into NOTES either way.

## Method - where the rule lives

The emitter, not the text. Rationale: kiln's loop, index, array base
and element stride are known at emit time from the parse tree; optk
has no loop model and inventing one in a post-pass is how phase 22
died. The emitted shape (skeleton):

```
loop entry:  <today's address arithmetic once>          -> cursor slot
per access:  guard on the INDEX vs COUNT, unchanged emission (today)
access:      ldr/str [cursor]                           (no mul, no rebuild)
latch:       idx += STEP ; cursor += STEP*stride        (both kept)
```

The guard emission (compare, count source, polarity, raise target,
trap-tail printing the index) is byte-for-byte today's; only the
address the passing access uses comes from the cursor. The cursor is
a compiler-synthesized frame slot, so the existing reattr (id 13)
and promote (id 14) machinery sees it like any other scalar; law 10
governs whether it wins a channel. Multiple distinct
(base, stride) accesses on one index get one cursor each, capped;
over the cap, refuse. The exact emitter mechanics (where the cursor
slot is allocated, how the @prom channel is told) are the builder's
call, recorded in NOTES.

The rule id is 19; it joins `in_speed_set()` so it fires under -O
only; `rule_face(19)` never fires on plain or -Os.

## Measurement plan (the gate session)

PRE-PROBE first, on the PC only (law 10): build the twins with the
rule at -O, show the hot-loop emission and the promote fire lines,
and prove the cursor wins a register channel; if it cannot, KILL on
the PC with the evidence, no card session.

Then one card session, checkpoint-journaled (reuse the phase 26
`run_session` machinery, new group tag `rule27`, own journal):
1. Baseline leg: the 5 twins, kiln -O and cc -O, current faces,
   best-of-3, plus Kcal co/ko (drift law).
2. Rule leg: same 5 twins built with the rule on, digests verified
   on put (digest law), best-of-3.
3. Band leg: the digest-gated split faces before/after, per-loop ms
   (attribution law) - this names WHERE the ms moved.
4. Trap leg: the out-of-range index test and the wrapping-index test
   on the new -O face and the plain face: same output bytes, same
   trap point (law 2).
5. End-of-leg face-hash check as in both phase 26 legs.
If step 2's total misses the floor: KILL path per law 1 (records,
revert, close). If it clears: continue to the shipping legs below.

Shipping legs (only on a cleared gate, run automatically one at a
time per the conduct ruling): `check_toolchain.py --selfhost`
RE-BASELINED at the new kiln.bin face (seven tools byte-identical on
card); `check_ports --board --opt`; `bench_kiln --board` final
confirmation beside the session baseline.

## Deliverables and acceptance

- Spec (this file), plan, NOTES-phase27.md with stamped tables
  (regenerate recipes + hashes, house style).
- Rule 19 in emit/optk with the refusal list; tests: PC cases per
  refusal (byte-identical pins), the trap-equivalence program,
  firing-count report per app (attribution law).
- Goldens re-blessed via `--bless-optasm` / `--bless` restricted to
  the -O sets, every moved line attributed; plain goldens provably
  unmoved (diff empty).
- `make check`, `check_kiln --pc` (+`--opt-asm`), `check_edit --pc`
  14, `bench_kiln --pc` digests equal, `check_ref` 38/0, bootstrap
  double build - all green.
- The gate session record: baseline total, rule total, drop percent,
  per-loop band deltas; PASS (>= 1.0 percent) or KILL (revert +
  records). Both outcomes write HANDOVER `0am.` and a kiln-ladder
  line - a kill is a first-class result here, phrased like phase
  24's licm KILL.
- On PASS only: selfhost re-baseline receipt, check_ports receipt,
  freeze receipt (plain faces byte-unchanged on the card at session
  end).

## What stays parked for the owner after this phase

- Whether to re-run LEG A/LEG B pricing at a new face to update the
  excess table (card time; only meaningful after a shipping rule).
- The loop-bound guard-deadness analysis (rule 18 extension) as a
  proper analysis pass with its own size ledger.
- The uniform 30-59 cyc/iter residue: if the gate passes, the band
  deltas show how much of it survives; if the gate fails, this phase
  itself showed the addr excess was not cashable - narrowing where
  the residue lives either way.
- cc's dead licm livo guards (cc-side finding, untouched here).
