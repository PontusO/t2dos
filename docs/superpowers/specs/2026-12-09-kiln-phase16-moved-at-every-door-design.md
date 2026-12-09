# Kiln phase 16: moved means moved — the move flag answers at EVERY door

## Summary

Since phase 3 a MOVED name must refuse further use, and since phase 14 the
refusal set has been law rather than opinion. But the law has been enforced
unevenly, and the asymmetry is ON RECORD: `tests/kiln/movedplain_write.kiln`
compiles and PRINTS THE MOVED BYTES (a `buf` moved into an owning parameter,
then read back through `write(1, b, 1)`), and HANDOVER `0z.` NOTICED names
"the `!chk_arg` moved-plain-name hole" while `0aa.` carries "the read doors
ignore the moved flag the write doors enforce". The bytes are memory-safe —
the moved-TO name owns the block and it still lives — but two live names
reading as one is exactly the aliasing the move law exists to forbid. This
phase closes the row: the contract loop's B/S/M NAME arms, which today gate
their use-check on `mv_borrowed(...)` (plain names are skipped — the guard
and the admitting comment are cited below), run the SAME `mv_use` for plain
owned names, and the move sentence answers BEFORE any form or flavour
sentence at those doors. Recon measured the whole phase as a REUSE play:
zero new sentences (the literal multiset of `check.c` must not move), zero
emit change, and a corpus-wide differential sweep under a sim fix over all
458 compilable files (every `tests/kiln/*.kiln`, `prelude.kiln`,
`edit.kiln`, `kilnown.kiln`) found EXACTLY ONE verdict flip —
`movedplain_write.kiln` itself, the pin that celebrates the hole — and ZERO
unrefusals. Nothing that compiles today stops compiling except the mistake
the phase exists to refuse.

## Design

### The law

1. **Moved means moved, at every door.** A plain owned name (compound:
   `buf`, struct) whose row is MOVED refuses at EVERY use position with the
   existing sentence — ONE sentence, printed from its two sites (`mv_use`,
   check.c:513; the place twin `mv_use_place` :695):
   `use of 'X' after it was moved (moved at line N)`.
   The phase adds NO new sentence: the literal-multiset audit against the
   parent must show zero added and zero removed.

2. **The doors that close are the byte-doors.** The holes are all the
   contract loop's NAME arms reached with `chk_arg = 1`: the NVar arm
   defers direct arguments to the contract loop
   (`if (!chk_arg && mv_use(nd, nd->sym)) return 1;` :2135) and the
   loop's NAME arms gate on borrow-rows only (`mv_borrowed(...)`
   :1017-1018, with the comment at :1054-1058 admitting "the hole for
   PLAIN names stays"). Concretely, measured HOLEs at head (recon's
   programs, all compile, the byte-doors print the moved bytes):
   `write(1, b, n)` / `read(0, b, n)` (B NAME), `reserve(b, n)`,
   `arg(i, b)` and the `builtin_num >= 200` family (bare M), `stat(...)`
   and `exec(...)` (S slots). Every OTHER door already refuses plain
   moved names with the move sentence and is UNTOUCHED law: NBorrow
   (`&b` / `&mut b` argument slots, unconditional :2148), `push` (:2274),
   `clear` (:2304), `NDot` (:2228/:2240), `NIndex` (:2375/:2445), owned
   and borrow parameters (:1398/:1309), the move doors themselves
   (`let y = b;`, `eat(b)`, struct-literal field, rebind, `return b;`),
   `clone` (its own sentence `clone wants a live value: 'b' was moved
   (line N)`), and `len`/`put` scalar doors.

3. **The dead row speaks the MOVE sentence, and speaks alone, and the
   death question comes FIRST** — phase 15's identity extended, not
   fought: a door's liveness question at a name position is "the row is
   LIVE" before ANY form or flavour test. The M arm already honours this
   shape (liveness before rights, `region_closed_s` consulted first);
   the B/S form checks (:1080/:1111) do NOT, and the naive drop therefore
   makes a MOVED STRUCT at `write` stack two sentences
   (`use of 'q' ...` + `B contract wants a string or a borrow`) —
   recon measured this as the phase's #1 risk. RULING: the B/S form tests
   ride a SILENT predicate for "this plain name is dead by move" (the
   `mvstate` lookup `mv_use` already performs, split the way
   `region_open`/`region_closed_s` were split in phase 15 — one
   decision, one speaking literal), so every closed door answers the
   move sentence exactly once, `## once` + `## never:`-pinned per door.
   3a. **The order at the widened arms is REGION, then MOVE, then
   FORM/FLAVOUR — and the region question must be asked EXPLICITLY
   there** (builder-check C, measured): a plain name's region death
   already SPEAKS at these doors — the argument walk's NVar arm
   `region_open` (:2134) is not `chk_arg`-guarded, so an after-close use
   is refused today even at a hole door (measured: honest speaks the
   region sentence ONCE). The new gate must test SILENT
   `region_closed_s` FIRST and say nothing when it is true (the walk has
   already spoken), exactly as the phase-15 borrow arm does at
   :1020-1024 ("REGION dies FIRST"). A gate that asks the MOVE question
   without first asking the region question DOUBLE-SPEAKS on every
   double-death shape (measured: naive gate = region sentence + move
   sentence), breaking every `## once` pin on after-close shapes. The
   outcome law 3 asserts is right; the transfer is NOT automatic — it
   is this clause.
   3b. **Measured side path, accepted (review 1):** the B/S form ride
   `&& !mv_dead_plain_s(arg->a->sym)` also reads the ROOT name of an
   `NBorrow` argument (the parser keeps `sym` there), so a dead name
   met THROUGH its borrow sigil at a B/S slot (the `open(&mut b, 0)`
   shape) also lost its stacked form sentence: parent spoke move+form,
   the fix speaks the move ALONE, and the double-death twin speaks the
   region ALONE (both measured old-vs-new by review and controller).
   The direction is law 3's own; the LIVE `&mut b` keeps its exact
   wording byte-identically. The carried "dead PLACE speaks twice"
   entry genuinely survives — a real place (`write(1, s.n, 4)` with
   moved `s`) still speaks move+form on both builds.
   Corollary (measured today): post-`return` statements already meet the
   moved check at most doors, but the hole doors answer them with the
   FORM sentence — `fn f(q buf) -> buf { return q; write(1, q, 1); }`
   says `B contract wants a string or a borrow` where its `len q` twin
   says the move sentence. After the fix the door answers the move
   sentence.

4. **A move performed inside the same statement is already a move at the
   outer door** (ruling, measured, pinned deliberately): the WHOLE
   argument walk (`check_stmts` at :1010) completes before the contract
   loop tests ANY slot, so
   `write(1, b, eat(b));` — where `eat(b)` MOVES `b` — is silent today
   (prints the moved bytes, measured) and REFUSES under the fix. The B
   slot here PRECEDES `eat(b)` in source and still refuses: that is the
   proof the walk-then-test shape carries law 4 (builder-check: a naive
   drop that tests slot-by-slot DURING the walk accepts this program —
   a second independent reason the door must live in the contract loop,
   not at the :2135 deferral). A compound name at the scalar `i` slot
   (`write(1, eat(b), b)`) is refused on form on both sides — no drift.

5. **The scope is plain OWNED compound names, and nothing else**
   (measured): arrays NEVER move (`arrays cannot be moved or assigned:
   use clone 'a' in r; to copy, or &a to borrow`); scalars do not move;
   borrow rows do not move (`cannot move 'c': a borrow does not move`)
   and already refuse at every argument door through the phase-14/15
   gate; and a MOVED STRUCT at a byte-door is refused by the SILENT
   predicate per law 3 where today its FORM sentence answers first (the
   struct never travelled a hole — the leaking doors are Buf-shaped —
   but the DEATH sentence must win where both apply).

6. **Rebirth is untouched law**: an assign-move FROM a live name INTO a
   moved name (`b = z;`) revives the row — builder-check: this PIN DOES
   NOT EXIST at head and is NEW here (test 7): the revived name must run
   at a widened byte-door on both builds. The SHAPE is `b = z;` only:
   `b = mkx();` is refused `bind the result first` first (unchanged law;
   the name stays dead and a later use speaks the move sentence again —
   per-use speaking is the carried phase-15 entry, no new pin leans on
   it); scalar/array re-bind revival pins stay green.

7. **The flip is honest** (the `borrowjoin_same` family, commit
   `8c61c5c`): `tests/kiln/movedplain_write.kiln` becomes an ERROR case.
   RULING: rewrite it IN PLACE (`M` + golden `D`) — the precedent
   RENAMED to `err_borrowjoin_same.kiln` and deleted the old file, which
   is the shape to use when the program's story changes; here the story
   is the same program telling the truth, and the harness treats both
   shapes identically (builder-check F, quoted: an error case never
   reaches the golden check, `--bless` ignores it, and there is NO
   orphan detector — so the golden's `git rm` is PROCEDURAL, enforced by
   the parity audit, not by the checker). The `## once:` line number is
   counted from the file's final shape — comment rewriting must keep the
   counted lines at their positions. No other accepting-case golden
   moves, and no error-case golden changes wording (the fix adds no
   sentences and changes no codegen).

### Implementation shape (builder-check-verified at `d1325fb`)

`mv_dead_plain_s(struct Sym *)` — silent, borrow-row-excluded
(`mv_borrowed` returns 0: the phase-14/15 gate owns those rows), placed
immediately before `mv_use` (:502); a 7-line gate in the contract loop
directly after `mbor = 0;` (:1016, BEFORE the `mv_borrowed` arm): for
`c ∈ {B,S,M}` with a plain-name `NVar` argument, SILENT
`region_closed_s` -> say nothing (already spoken by the walk), else
`mv_use` -> speaks the move sentence, each setting `mbor = 1` so the
flavour doors skip; and `&& !mv_dead_plain_s(arg->a->sym)` appended to
the S form condition (:1080) and the B form condition (:1111). Measured
on this exact shape: gcc and the committed `cc` both build it; `.bss`
69880 unmoved; zero literal movement; the 458-file sweep shows the one
flip, move sentence ALONE; the suite fails exactly once (the flip's
`## expect`); `editk.bin` byte-identical; `check_sh` 9 green.

### Codegen

ZERO new instructions, ZERO emit change (`git diff <parent> -- src/kiln/emit.c`
stays empty; the checker only refuses more — nothing that compiled and
ran before changes its bytes; the one corpus program that compiled stops
compiling). No new tables: the silent predicate reads the row `mv_use`
already reads. Host `.bss` must stay 69880 (this is checker logic, not
data — any growth is a finding to STOP on, per the phase-15 law).

### What must keep working

Every ALIVE name at every closed door, running (recon's `al_alive2.kiln`
shape compiles and runs under the sim unchanged); all 454 non-flipping
corpus files byte-identical in verdict (measured: the sim sweep's only
DIFF is the flip); the borrow-row arms of the same contract loop keep
their exact pinned wordings (the phase-14/15 gate sentences are frozen);
death ORDER at every widened door: REGION, then MOVE, then form/flavour
(law 3a) — the region sentence still wins an after-close use (the walk's
`region_open` speaks it and the new gate stays silent), the move sentence
outranks form and flavour for an in-life dead row, and the pinned
after-close shapes (`err_borrowmut_loopshadow_closed` family and its
plain-name analogue pin) record it.

## Testing

New pins (error cases, `## once` + `## never:` hooks; the `## never:` list
per door includes the door's own FORM sentence, law 3's teeth):

1. One pin per closed door per realistic channel — `write(1, b, n)` and
   `reserve(b, n)` get both channels (`let z = b;` and `eat(b)`); `arg`,
   `stat`, `exec`, `read` get the `let z = b;` channel: move sentence,
   once, form sentence never.
2. The stacking trap: moved STRUCT at `write` — move sentence ALONE
   (`## never: B contract`).
3. The post-return shape: `return q;` then `write(1, q, 1);` — move
   sentence ALONE (today the form sentence answers).
4. The same-statement ruling: `write(1, b, eat(b));` — move sentence
   (law 4, the flip from silent).
5. The branch-crossing shape: `if (1) { eat(b); } write(1, b, 1);` —
   move sentence (the join CARRIES the moved state today, only the door
   was blind).
6. The loop shape: moved name used after a `while` through a hole door —
   move sentence (rides the phase-15 `mvssav` exit-state, sound today
   for the checked doors).
7. The rebirth ACCEPT pin (NEW at this phase — law 6): `b = z;`
   assign-move INTO a moved name from a live one, then a widened
   byte-door use of the REVIVED name runs (guards over-tightening).
8. The live-parity ACCEPT pin: alive plain names at `write`/`reserve`/
   `arg`/`stat` all run (guards the doors did not close on the living).

Flips: `movedplain_write.kiln` (rewritten in place, golden deleted).
Review-found close-out pin: `err_moved_joinrevive_l` — `eat(b); if (t)
{ b = z; } write(1, b, 1);` refuses with the move sentence (revival on
ONE arm leaves the row dead on the untaken arm; the carried
MOVED-on-any-join law, measured compiling-and-running at the parent
because the door was blind — law 2's own reach, now pinned).
Suite arithmetic: 455 total stays, less new pins add up; accepting count
194 -> 193 + any new ACCEPT pins, goldens follow with the bless procedure
and the ZERO-`M` audit (the only golden-file movements: one `D`, plus new
`A` for new accepting cases).

## Gates

`make` bootstrap; `check_kiln.py --pc` green; goldens bless-audit (zero
`M` lines; the one `D` is `movedplain_write.s`); parity accepting<->goldens
both directions; `check_sh.py --pc` 9; `check_edit.py --pc` 14;
`sha256sum root/bin/editk.bin` UNCHANGED at `227f09f8` (edit.kiln is not
in the moving set — measured); `size build/host/kiln` `.bss` EXACTLY
69880; `git diff <parent> -- src/kiln/emit.c` empty; literal-multiset
audit of `check.c` vs parent EMPTY both directions (law 1: no new
sentences, none reworded); re-run of the 458-file differential sweep
against the parent build (exactly the one flip — if the real fix flips
ANY other file, STOP and report before committing); soup fuzz FRESH seed
>= 20261222 (state it); san pass. Board legs at close-out: `--selfhost`
(kiln.bin RE-BASELINES — checker code changed; the on-board cc must
rebuild the new kiln byte-identically) and `check_edit.py --board`, one
at a time.

## Out of scope (recorded with reasons)

- Dead place at M speaks twice (form sentence, flavour-blind) — carried,
  untouched: its second sentence is a FORM sentence about the PLACE
  shape, and law 3 rules the NAME doors; widening to places must be
  measured as its own phase.
- Per-use double-speak (a dead name used twice in one statement refuses
  twice, identically) — inherited, carried.
- Region/gate interplay for plain names: plain names are not tethered;
  the region law already answers them at the name doors — law 3a
  RESTATES that existing order at the new site (and requires it be
  re-implemented there explicitly), inventing no new order.
- The phase-15 carried list otherwise intact (join-slot unification,
  same-line rebirth, `rebind_region` depth family, table capacity
  economy, telnetd exposure, `b2a` leniency, string-fill twice-spoken,
  check_edit `>`-prompt gap).
