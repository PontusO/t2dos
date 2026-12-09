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
   existing sentence, which exists exactly once in `check.c` (`mv_use`,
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
   Corollary (measured today): post-`return` statements already meet the
   moved check at most doors, but the hole doors answer them with the
   FORM sentence — `fn f(q buf) -> buf { return q; write(1, q, 1); }`
   says `B contract wants a string or a borrow` where its `len q` twin
   says the move sentence. After the fix the door answers the move
   sentence.

4. **A move performed inside the same statement is already a move at the
   outer door** (ruling, measured, pinned deliberately): the argument
   walk runs callees in source order, so
   `write(1, b, eat(b));` — where `eat(b)` MOVES `b` — is silent today
   (prints the moved bytes) and REFUSES under the fix, because the outer
   B slot is tested after `eat`'s move has happened. Evaluation order is
   the checker's order; the law judges after the callee returns.

5. **The scope is plain OWNED compound names, and nothing else**
   (measured): arrays NEVER move (`arrays cannot be moved or assigned:
   use clone 'a' in r; to copy, or &a to borrow`); scalars do not move;
   borrow rows do not move (`cannot move 'c': a borrow does not move`)
   and already refuse at every argument door through the phase-14/15
   gate; and a MOVED STRUCT at a byte-door is refused by the SILENT
   predicate per law 3 where today its FORM sentence answers first (the
   struct never travelled a hole — the leaking doors are Buf-shaped —
   but the DEATH sentence must win where both apply).

6. **Rebirth is untouched law**: an assign-move INTO a moved name revives
   the row (`rb_assign_rebirth` prints `hey` at head and must after the
   fix); scalar/array re-bind revival pins stay green.

7. **The flip is honest** (`borrowjoin_same` precedent):
   `tests/kiln/movedplain_write.kiln` becomes an ERROR case — header
   rewritten from `## expect: A` to the move sentence with `## once` and
   `## never:` pins, its ON-RECORD comment rewritten to record the CLOSED
   hole and this phase's commit; its golden
   `tests/kiln/golden/movedplain_write.s` is DELETED (accepting-case
   goldens move ZERO for any other file, and no error-case golden changes
   wording — the fix adds no sentences and changes no codegen).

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
death ORDER at every widened door: the move sentence outranks form and
flavour at these doors because these rows are not borrow rows and the
region/gate machinery answers for borrow rows — where a plain name is
BOTH dead-by-move and region-dead, the name doors' existing order rules
(phase 15: after-close uses speak the region sentence) and the pin
records it.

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
7. The rebirth ACCEPT pin: reassign-move into a moved name, then a
   byte-door use of the REVIVED name runs (guards over-tightening).
8. The live-parity ACCEPT pin: alive plain names at `write`/`reserve`/
   `arg`/`stat` all run (guards the doors did not close on the living).

Flips: `movedplain_write.kiln` (rewritten in place, golden deleted).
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
  the region law already answers them at the name doors — no new order
  is invented here beyond law 3's death-before-form at the widened
  contract arms.
- The phase-15 carried list otherwise intact (join-slot unification,
  same-line rebirth, `rebind_region` depth family, table capacity
  economy, telnetd exposure, `b2a` leniency, string-fill twice-spoken,
  check_edit `>`-prompt gap).
