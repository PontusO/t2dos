# Kiln phase 17: a dead PLACE speaks once — the one-sentence law reaches places

## Summary

Phases 15-16 made ONE mistake speak ONE sentence at every door for plain NAMES: death
(REGION, then MOVE) speaks before any form/flavour sentence, alone (`mv_dead_plain_s` +
`mv_use` ride the contract loop's form conditions). The records carry three leftovers,
and recon measured all three (~370 runs; controller re-measured the load-bearing cells).
TWO of them are not violations at all and this phase CLOSES THEM BY RULING (zero code):
the twice-spoken string-fill is once per FIELD (two wrong fills, two sentences — the pin
`fillstrlit` already documents that choice verbatim), and the same-statement double MOVE
is once per USE (`write(1, b, len b)` contains TWO illegal uses; per-use speaking is the
load-bearing law `err_move` pins across statements). Ruling evidence against a
"per-statement memory" fix: the sim's line-keyed memory SILENCES the second of two
SEPARATE statements sharing one source line (measured: `write(1, b, 1); write(1, b, 2);`
on one line — head refuses twice, the memory-sim refuses ONCE; a line cannot delimit a
statement, and a correct memory needs statement identity the walk does not have).

ONE leftover IS the phase. A dead PLACE — `s.n`, `bb[i]` whose root is moved or
region-closed — still meets a SECOND sentence at every contract door family: the walk
speaks the death (region-first, single site `region_open`/`mv_use` at the NDot arm), then
the contract loop's FORM test answers on SHAPE, because phase 16's ride `mv_dead_plain_s`
sees only `NVar` NAMES. Measured at head: `write(1, s.n, 4)` with moved `s` speaks MOVE +
`B contract wants a string or a borrow` (controller-verified). The same stacking hits the
S forms, the generic M arm, the LEND door, and the user-fn borrow-param forms, for roots
dead by MOVE and by REGION alike; and a dead STRUCT-flavoured borrow met BARE at a B/S
slot stacks the gate's own death sentence with the form sentence (the exclusion's
`tk==KBuf` half hides it only for buf flavours) — the same disease, one ride away.
Recon's sims silence ALL of it with ONE new silent predicate and ZERO storage, and move
ZERO pins across 473 files (controller re-swept simAC: 473 files, 0 DIFFs, edit.kiln and
kilnown.kiln included). Zero new sentences, zero emit change, `.bss` 69880 EXACT.

## Design

### The law

1. **A dead PLACE speaks its death, ALONE, at every contract door.** When a place
   argument's ROOT row is dead (by move or by the tether gate) or its root's region is
   closed, or (split poison) the terminal place's OWN row is dead, the contract loop's
   FORM/FLAVOUR tests for that slot say NOTHING — the walk's death sentence at the
   NDot/NIndex arm has already spoken, REGION before MOVE (the existing single site,
   :2277-2278 family). The surviving sentence is the DEATH, never the form: the sigil
   forms of the same dead place ALREADY answer death alone (measured: `write(1,&s.b,4)`
   with dead `s` -> MOVE only — the law-3b family), so bare forms saying more than sigil
   forms for the same dead place is the inconsistency this clause removes; and the
   followable-advice law forbids the form after death (its advice — pass a string/borrow
   — is unfollowable for a dead name: phase 16 law 3's own argument, verbatim).

2. **The ride is ONE silent predicate over the existing form conditions** (builder-check
   may refine the site list): `place_root_dead_s(sym) || place-own-row dead` riding the
   S form, the B form, the LEND door, the generic M arm, and the user-fn borrow-param
   form conditions — the place twins of phase 16's `&& !mv_dead_plain_s(...)` rides. The
   predicate is SILENT (one decision, one speaker — the walk's `mv_use`/`mv_use_place`
   print the sentence; nothing here prints). It EXCLUDES nothing by flavour any more than
   law 3 excluded: it asks the row, not the type. For a BORROW root the predicate asks
   the phase-15 gate's SILENT question (is the gate going to refuse?) — the gate KEEPS
   its speaking role and its frozen wordings for the USE; only the contract-loop FORM
   falls silent behind it. This closes the bare dead struct-borrow-at-B/S double (recon
   §1's new leak) by the same single ride; the `mv_dead_plain_s` NAME ride and the two
   gates themselves are UNTOUCHED (newcomer clause: do not unify the gates).

3. **RULING (closes the carried fill entry):** once per FIELD is once per MISTAKE.
   `T { 7, "ABC", "Z" }` has TWO wrongly-filled owning fields: TWO mistakes, TWO
   sentences — per-mistake speaking, exactly as `err_move` refuses per USE across
   statements. `fillstrlit`'s own comment already recorded this as the law ("refuses
   ONCE PER FIELD ... NO ## once: pin here"). The deferral was a misreading; NO code,
   the pin stays byte-identical, the NOTES/HANDOVER entries close as ruled.

4. **RULING (closes the carried per-use entry):** per-use speaking IS the law — one
   mistake = one illegal USE, and a statement containing two illegal uses of a dead name
   contains TWO mistakes. Identical text on one line is an artifact of two uses sharing
   a line, not double-speech about one mistake. A "speak once per statement" memory is
   REJECTED, not merely deferred: the line-keyed implementation mis-silences two
   separate statements on one line (measured, above); a correct one needs per-statement
   identity the walk does not carry — machinery for a bug that is not a bug. The new pin
   `moved_peruse_l` EXECUTES the ruling (`write(1, b, len b)` refuses twice, no `##
   once:`, comment cites this clause), following the `fillstrlit` pattern.

### Implementation shape (builder-check to confirm/refine)

Recon's sims (gcc-built, `/tmp/opencode/sdd-kiln-17-recon/sim/`) are the reference:
simA2's `place_root_dead_s` predicate (root row dead OR root region closed, plus the
terminal's own row for split poison) rides four contract-loop conditions
(:1115/:1122/:1158/:1229 family); zero storage, zero literals, `.bss` 69880 unmoved,
473-file sweep ZERO flips (controller re-swept simAC identically). The open refinement
(recon open Q4): extend the predicate's borrow arm so the BARE dead struct-flavour
borrow double closes too — a SILENT gate question must already exist in the tether
machinery (builder-check to cite the function; if only a speaking version exists, derive
the silent question WITHOUT touching the speaker); simA did NOT cover this cell and
neither did any sweep here — the phase's sim must re-run the corpus with it included.
Bootstrap: gcc AND the committed `cc` must build the final `check.c` (sims were
gcc-only; the implementer owes the cc run).

### Codegen

ZERO new instructions, ZERO emit change (`git diff 03eeee7 -- src/kiln/emit.c` stays
empty). No accepting case moves: the fix only silences SECOND error lines on programs
that ALREADY refuse — every affected corpus file is an error case (measured 0 flips).
Literal multiset of `check.c` frozen BOTH directions (canonical audit: the phase-15/16
`grep -oE '"[^"]*"'` multiset — recon's 267/149 is a comment-stripped count of the SAME
file; the audit is before-vs-after under ONE canonical method, and it must be empty).

### What must keep working

LIVE places keep every form sentence byte-identically (simA2 was built exactly to
preserve them; the LEND advice for live rows is followable and pinned — `err_borrowmut_
ret_advice`-family, `adopt*`); live borrow wordings frozen (the gate's speaking role and
every `err_borrow*` sentence); `read`'s M form for LIVE bare bufs (`M contract wants
&mut`) untouched; the sigil forms that already speak once stay once; the two GATES stay
separate (`mv_dead_plain_s` keeps its borrow exclusion — law 2 rides NEXT to it, not
inside it); every dead-place cell still REFUSES (rc 1) — this phase silences second
sentences, never first ones: every pin's `## once:` is the proof.

## Testing

New error pins (all `## once:` the ONE surviving sentence, `## never:` the silenced
form; numbers from the final file shape): dead struct root at `write` (B form), at
`reserve` (generic M — recon measured MOVE + `the M contract wants a live Buf name`),
at `open`/`stat` (S form), at `read` (the `&mut` form), at a bare user borrow-param and
a `&`-borrow-param (both stack today); a REGION-closed root place (region sentence once,
form never); a split-poison terminal at `write` (the `use of 'p.b'` death once, the
LEND advice never — sp-shape, the THIRD-line stack recon measured); the bare dead
STRUCT borrow at `write` (gate sentence once, form never — law 2's new cell; construct
per recon's §1 quote). Ruling pin `moved_peruse_l` (doubles, NO `## once:`, comment
cites ruling 4). Live-parity ACCEPT pin: live places earning their LEND/form advice
still print it (guards the silence from eating the living). Parent A/B: every
`## once:` pin FAILS at the parent (it refuses TWICE there — `## once:` means exactly
one) — the cleanest A/B of any phase so far; pin 471-suite stays green; goldens ZERO.

## Gates

`make` (bootstrap cc builds `src/kiln/*.c` — the sims skipped this, the phase may not);
suite green (471 + new pins); bless audit ZERO golden change (no accepting case moves —
measured); parity both directions (195/195); sh 9; edit-pc 14; `editk.bin` byte-identical
`227f09f8`; `.bss` EXACTLY 69880 (this phase adds NO storage — any growth is a STOP);
`emit.c` diff vs `03eeee7` empty; literal multiset empty both directions; the full
corpus differential vs parent (the 473 denominator INCLUDING `edit.kiln`, `kilnown.kiln`,
and prelude-refused standalone quoted honestly): expect ZERO verdict flips — every
change is a SECOND LINE disappearing on already-refusing files; report the count of
files whose STDERR shortens (recon's sims: ZERO among the corpus files at simA/A2/C;
the pins are new files) and name each; san pass; soup FRESH seed >= 20261223 (state
it); board legs at close-out (`--selfhost` re-baselines `kiln.bin`; `check_edit.py
--board`), one at a time.

## Builder-check amendment (measured at `3039a5e`, controller-verified)

The simD builder-check (`/tmp/opencode/sdd-kiln-17-bc/`, controller re-swept 473 files:
ZERO verdict flips, ZERO stderr changes, ZERO bin diffs; `.bss` 69880 EXACT; literal
multiset empty BOTH directions; committed `cc` builds it, rc 0) refined the site list
from simA's four rides to NINE, because two conditions the spec named split under
measurement:

  - the user-param bare form is `:1346` (`this parameter borrows`) AND `:1350` (`&mut`
    arm — silencing :1346 alone lets :1350 speak INSTEAD: measured, a dead place at a
    `&mut` param stacks `this parameter is &mut, pass &mut`);
  - the buf-borrow family rides `!nborrow_target_dead_s(a2)` (the question asked of the
    borrow node's TARGET, since a dead root aborts the walk before the field-stamp):
    `:1375` (`&mut only`), `:1394` (KStructB kind mismatch — the measured EXTRA cell:
    dead twin speaks gate + `wants a G, this is a S`, rides; live twin keeps its line),
    `:1405` (`borrows a Buf`).

The borrow arm of `place_root_dead_s` is a NEW silent `mv_bgate_dead_s`, derived
condition-for-condition from `mv_borrow_gate`'s refusal arms over the SAME rows (its
silent half, `bth_alive`, already exists); the speaker is untouched, zero literals, zero
storage; `mv_dead_plain_s` stays separate, rides sit NEXT to it. `:1354` needs NO ride
(`mv_use` already short-circuits bare names there).

STOP RULING (the spec reserved it): the `dbor2` shape — `let cs = held(g, &mut s);` with
a BY-VALUE `g`, then `let z = g;` then `write(1, cs.b, 4)` — speaks TWO lines and stays
TWO. It is not a double-speak: the lines cite different lines about different mistakes
(`:9` use-after-move of `g`; `:10` the LEND advice for a BORROW THAT IS ALIVE — verified:
the gate answers `cs` live there, bare `write(1, cs, 4)` speaks only the B form, and the
`:10` sentence is byte-identical to the frozen live-row advice). Closing the underlying
question — a borrow RETURNED from a by-value argument is not tethered to that argument's
liveness (`mv_tether_capture` is NBorrow-only, a frozen capture law; recording by-value
aliasing needs new state per row) — is a soundness/aliasing question, not a double-speak
one: DEFERRED, recorded. Similarly carried (not this law's disease): a dead bare
compound name at a `&mut` user param speaks ONLY the form sentence at head (death never
speaks there); silencing would SUBSTITUTE content, out of scope.

Audit trap for the implementer: the canonical literal-multiset grep counts `"` inside
COMMENTS — the new predicate comments must contain NO `"` characters (the reference sim
failed 291!=290 exactly that way until reworded).

## Out of scope (recorded with reasons)

- Fill per-field and per-use doubles: CLOSED BY RULING (laws 3-4 above) — with the
  rejected-memory evidence recorded, so the entry does not re-accrue.
- The walk's own place machinery (`mv_use_place`, the stamp) — untouched: it already
  speaks death once; the fix is entirely on the contract-loop FORM side.
- A per-STATEMENT identity for the walk (needed for any future "once per statement"
  idea) — ruled out by law 4's evidence, not deferred.
- Everything else the phase-16 deferred list carries (join-slot unification, same-line
  loop rebirth, `rebind_region` family, b2a leniency, table capacity, telnetd exposure,
  check_edit `>`-prompt gap, the `mv_pop` guard-bit watch item) — untouched, carried.
