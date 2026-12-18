# Kiln phase 25 design: the dead trap checks go away (optk rule 18)

Date 2026-12-17. Branch `kiln-25` from main `1606809`. Axes: SIZE, graded
on `-Os`, owner-set 2026-12-17. No time claims (phase-24 law: any quoted ms
re-times its baseline in the same session; this phase quotes none).

## Why

Phase 24's probe measured the size pots on the `-Os` face and banked the
prices (docs/NOTES-phase24.md, column 2). The biggest one is the bounds /
syscall-fit / OOM check idiom: a compare plus a conditional branch into a
raise tail placed after the function's return. 497 sites, ~6.10 B per site
of check+branch text (measured from the corpus). Of those, **97 sites are
provably dead from the text alone** (the `const_idx` class: both sides of
the compare reduce to literals along the straight-line path, and the branch
condition can never hold - all 97 verified dead, none live, none unknown).
Their check+branch text is ~592 B (0.11% corpus; ~268 B and 0.05% on the
17-apps ledger side), and each dead site also owns a raise tail that is
pure dead weight once its only branch is gone (tails not yet priced).
Killing dead checks pays on BOTH axes: fewer bytes and fewer executed
compares. This phase ships the class text can prove and prices the rest.

## Goals

  - A probe extension (`tools/fingerprint_traps25.py`, reusing the column-2
    recognizers of `tools/fingerprint_size24.py`) that, BEFORE any compiler
    change: re-counts the const_idx sites at the current face, re-checks
    dead/live/unknown per site with a FRESH polarity table (the phase-24
    "all 97 dead" was verified independently at the pre-rule-17 head; the
    fresh print governs - see the task-0 law), and measures the orphan-tail
    bytes by the SAME law the rule will ship: per tail BLOCK, never per
    site (tails are shared, `trap_fit`), counted only when every brancher
    into the block is a dead site and the block's surviving head passes the
    fallthrough guard. Also prices the freed loader pair (a `movw`/`movt`
    feeding ONLY the deleted compare - the committed probe priced
    check+branch only, so this is new pricing, not a banked number).
    Prints a per-file table, an apps /
    kbench split, and the % of the current `-Os` apps ledger (555043 B at
    this head). Fixtures pin the tail-reachability and fallthrough laws.
    NOTES tables stay byte-equal to the prints (phase-24 law).
    TASK-0 LAW: the fresh print governs the gate menu, and task 0 never
    self-kills - whatever the re-check returns (fewer dead sites, live or
    unknown ones, smaller tail runs than the banked forecast), it prints
    honestly and the phase still stops at the owner gate with those
    numbers. The owner GOes or kills on the fresh table, not on the
    banked one.
    FACE LAW (settled after the builder check): the phase-24 census is the
    `-Os` corpus only (497/97 there; the `-O` face carries a different
    count, 455/93 at the recorded `5797e706`/393803 face), and the rule fires on BOTH faces,
    so the probe prints BOTH censuses. `-Os` is authoritative for the gate;
    the `-O` census is printed so both faces' expected moved-pin counts
    exist BEFORE any code moves a golden.
  - OWNER GATE: the phase stops at the owner with the printed numbers. The
    pre-registered size gate is **0.03% of the apps `-Os` ledger (~167 B)**,
    owner-set 2026-12-17: the shipped rule must show at least that many
    apps-byte deletions with every moved pin attributed to a named firing,
    or the phase closes as a measured kill (nothing shipped).
    GATE UNIT LAW (settled after the builder check; phase-24's convention,
    made explicit): the ledger is `.s` bytes, but the gate number is
    ENCODING bytes removed at fired sites on the `-Os` APPS face (cmp +
    branch + freed loader + deleted tail body, each line counted at its
    instruction encoding size) - the same unit as phase 24's "83 B apps,
    encodings" gate and the ~268 B apps forecast the owner's 0.03% was set
    against. The shipped `.s` ledger delta (both faces) is reported beside
    it as the size face for the ladder, but the gate grades encodings,
    `-Os`, apps only.
  - After a GO: optk **rule id 18** deletes, per fired site, the compare
    pair (or single compare) and its never-taken branch into the tail, and
    then the tail block itself when no remaining branch names the tail
    label. Fires in the SIZE set: `-Os` AND `-O`, never plain.
  - Attribution law (rule-17 ritual, unchanged): every moved golden line on
    both optimized faces attributes to a `KOPTFIRE 18` firing; head and
    tail counts reconcile; zero residuals; goldens re-blessed from the
    reference face only. RECEIPT EQUATION per face: moved lines = the sum
    over firings of their site lines (compare + freed loader + branch) +
    the lines of every tail block, each tail block counted ONCE under the
    firing that deleted its last brancher.
  - The shipped face is restated and certified PC-side (committed-cc double
    build of kiln.bin; freeze hashes held). Board legs are NOT part of this
    phase: they stay owner-gated, one at a time.

## Non-goals

  - The `loop_bounded` and `fresh_len` classes (93+ sites): text-side
    recognition sees ceilings only; they need the emitter-side knowledge
    channel (`@prom`-style, proven portable in phase 23). That is the NEXT
    phase, priced by this one's receipts.
  - Emitter-side changes of any kind: `src/kiln/emit.c` does not move.
  - Any speed/time claim, any `-O1`/`-O2` naming, any change to what `-O`
    and `-Os` mean (axes law: a size rule lands in the SIZE set, which both
    optimized faces share).
  - Rule 17 interactions: no re-ordering of fp17 and rule 18 to chase
    follow-on firings. If rule 18's deletions make a frame-pointer window
    r7-clean, that win is banked as a note, not chased.

## Anti-goals

  - Deleting a check that CAN fire. The dangerous direction is wrong code,
    not lost bytes: the refusal law must fail closed like fp17's - any
    label, branch, barrier, unknown line kind, or non-literal operand
    anywhere in the proof path = refuse the site.
  - A rule that ships under the gate without the owner's explicit waiver
    (phase-24 pattern: STOP and report, the owner rules).
  - Notes/docs quoting numbers that drift from the probe prints.

## Constraints (standing law)

  - Plain face byte-frozen: `check_ref` 38/0; `root/bin/editk.bin`
    `227f09f8`/37865 B; plain `build/lib/libt2.a` `c90178bb`/2874 B.
    The PLAIN TRAP (found by the builder check, binding): plain is NOT
    structurally barred from `opt_pass` - `emit.c:2937` calls
    `opt_opens/end` and `opt_pass(text, 0)` UNCONDITIONALLY, and the plain
    run enters with all-zero stage masks (`optk.c:2730`); rule 17 is safe
    only because `rule_face(17)` answers 0 there. So: id 18 lands in all
    four stage masks of `opt_pass` (a pass that skips its mask never reaches
    `rule_face` - no free ride), AND its firing is gated on the real
    `-O`/`-Os` flag state (`optO`-style, plumbed however the plan likes -
    parameter or state), never on the stage mask alone. Plain cannot fire
    twice-guarded this way; the plain receipts prove it.
  - `optk.c` stays inside the committed cc's C subset (bootstrap). Proof:
    the forced committed-cc double build of kiln.bin, `cmp` clean (ref cc
    cannot compile optk.c at any recent head - documented constraint).
  - Self-contained firing, no new post-pass sweep seam (phase-24 spec's
    license boundary stays): the tail-deletion decision reads text the
    firing can already see (scan the window/file's line array for other
    branch refs to the tail label before deleting it).
  - Behavior faces: `check_ports --pc` 228/0 and `--pc --opt` 456/0;
    `check_edit --pc` 14; `check_basic --pc`; `check_libs`; `bench_kiln
    --pc` digests equal across all five builds (digest equality is the
    behavior proof: removing a never-taken check must not change a single
    output byte on any corpus program).
  - `make` before checkers; `make ref` before `check_ref`. No board runs
    without the owner's word.

## Approaches

  1. **Text-side optk rule (CHOSEN).** The deadness proof for const_idx is
     pure emitted text: compare operands that reduce to literals along a
     straight-line run, branch polarity fixed by the condition. The probe
     already carries this law, every site, and the fail-closed walks, and
     rule 17 just proved the ship machinery (SIZE set, KOPTFIRE, bless
     ritual) end to end. Cheapest path, zero emit.c risk.
  2. Emitter-side: kiln never emits the dead check. Reaches farther (the
     ceiling classes), but moves the big freeze zone (emit.c) and re-builds
     a proof the text already answers. Right home for the NEXT phase's
     classes, wrong cost for this one.
  3. Both now: one phase, two proofs, two attribution runs. Rejected: the
     axes law says ship what is measured, and the emitter slice has its own
     unknowns that should not hold the measured slice hostage.

## The rule's law (binding shape; the plan may tighten, never loosen)

  - A site is: a `cmp`/`subs` whose two operands each reduce to a literal
    by the probe's walk (register written exactly once by a literal loader
    - `movw`/`movt` pair or small `mov` - with no label, branch, barrier,
    call or re-write crossed; an immediate is its own literal), followed by
    a conditional branch whose target label is DEFINED AFTER the window's
    epilogue drain (the trap-tail discriminator, phase-24 proven), and the
    condition's polarity says the branch is never taken for those literal
    values (signedness folded: `bhs` after a TST/CMP pair evaluated per the
    probe's table).
  - Fire deletes: the compare (1 or 2 lines - a `movw/movt` feeding ONLY
    that compare goes too, priced by the probe, refused when anything else
    reads the register) and the branch (1 line).
  - Then, in the same firing: tail-block deletion, with TWO guards, both
    pure text. Guard 1, no refs: no remaining branch in the FILE targets
    the tail label (file-wide is the sound scope: label numbers are
    file-global, `labn` at `emit.c:27` has no per-function reset, so a
    label is never reused and a missed ref cannot hide in another window).
    Guard 2, no fallthrough IN: a tail body has no textual terminator, and
    a still-live earlier tail can fall through into it (verified corpus
    shape: kL19's body runs into kL10's in `hexdumpk.s`; it is harmless
    today only because the raise path ends in the exit syscall, a kernel
    fact that is NOT text and no firing may lean on). So a tail block may
    be deleted only when the nearest SURVIVING line above it is the
    epilogue drain (`pop {r7, pc}`) or an unconditional `b`/`bx` - and a
    run of adjacent dead tails deletes as one block judged by that run's
    surviving head, never tail by tail. Anything else above = keep the
    whole run. Refusing costs bytes, never meaning.
  - SHARED TAILS (the text truth the first draft got wrong): `emit` shares
    one tail per distinct bound per function (`trap_fit`, `emit.c:2439`),
    so N checks can branch to one tail (hexdumpk: 22 checks into kL19).
    A tail orphans only when EVERY brancher into it is a dead site this
    rule deletes; a tail with any live brancher keeps its body. The
    deletion is performed by the firing that removes the LAST brancher
    (after that deletion, guard 1 holds at that moment); `KOPTFIRE 18`
    names it, and every tail-body pin attributes to exactly that one
    firing - never counted twice, never orphans by committee.
  - Refuse (fail closed, fp17 style): anything unexpected in the proof path
    or between the branch and the drain that could reach the tail; unknown
    line kinds; labels inside the def-to-use span; a tail label targeted by
    any branch the firing did not delete; `wmain`; a window with unresolved
    relocations through the compared register.
  - `KOPT_TRACE` gains the id-17-style line for id 18; `rule_face(18)` lives
    in the SIZE set (fires `-Os` and `-O`); the `in_speed_set` list must NOT
    contain 18 (and the stale comment enumerating 17 there is fixed by this
    phase's first-touch commit below).

## First touch (carried, from the phase-24 final review; first commit of this branch)

One docs/comment/fixture commit on `kiln-25`: the attribution-split
parenthetical in HANDOVER `0aj.` + NOTES CLOSE (true split: 18 sources,
21 `-O` / 11+10 shared `-Os` firings); the `in_speed_set` header reword
(17 is a trim-arm id, not a peep kfire); and the sz24fp sp-belt `moved`
case if the dialect can spell a frame-0 body push (all four fp17 refusals
then each have a small labeled case). No compiler logic; kiln.bin must not
move. (The `docs/kiln-census.md` filename refs were already restored on
main by `1606809`.)

## What is left to the builder

The stage placement of rule 18 inside `opt_pass` (constraint: after the
folds and trim, so sites are counted on near-final text, and the
interaction with rule 17's trim arm is a no-change); the exact probe
column/flag naming; fixture shapes for the dead-site classes and the
tail-reachability refusals; the KOPTFIRE wiring; golden re-bless mechanics;
the receipts table (rule-17 checklist reused, plus a fresh `--column 2` /
traps25 print after shipping: fired sites drop to 0 fired + justified
refusals, other columns unmoved, new corpus digest recorded); NOTES and
HANDOVER records.

## Gate menu recap (owner answered 2026-12-17)

Orphan-tail deletion: YES, in scope. Size gate: 0.03% of the apps `-Os`
ledger (~167 B), graded in ENCODING bytes at fired sites plus deleted tail
blocks COMBINED (apps, `-Os`), measured with every pin attributed, before
or as the ship decision. Fold licensing stays REFUSED (phase-24 ruling
stands). The gate is pre-registered on the probe's printed numbers; the
owner's GO after the task-0 print is what unlocks implementation. If the
fresh task-0 table shows the combined apps number cannot clear ~167 B
under the shipping law, the phase still stops there and the owner rules on
the fresh table (task-0 law).
