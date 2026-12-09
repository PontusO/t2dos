# Kiln phase 16 plan — moved means moved at every door

Spec: `docs/superpowers/specs/2026-12-09-kiln-phase16-moved-at-every-door-design.md`
(`d1325fb` + builder-check amendments `53bf0cf`). Branch `kiln-16` cut from main
`53bf0cf`. Recon `/tmp/opencode/sdd-kiln-16-recon/REPORT.md`; builder-check
`/tmp/opencode/sdd-kiln-16-build/` (four measured compilers: honest/proto/naive/n2135 —
the PROTO at `/tmp/opencode/sdd-kiln-16-build/proto/` is the verified shape).

Baselines: suite 455 (194 accept <-> 194 goldens); sh 9; edit-pc 14; `.bss` EXACTLY
69880; `editk.bin` sha256 `227f09f8…` 37865 B; `kiln.bin` RE-BASELINES (checker code
changes); soup seed >= 20261222; emit.c diff vs `03eeee7` stays empty; literal multiset
of `check.c` frozen BOTH directions.

## Task 1 — the doors, the pins, the flip (one commit)

1. Implement the spec's "Implementation shape" verbatim: `mv_dead_plain_s` before
   `mv_use` (:502); the 7-line gate after `mbor = 0;` (:1016, before the `mv_borrowed`
   arm) with SILENT `region_closed_s` FIRST (law 3a: say nothing when region-closed —
   the walk's `region_open` at :2134 already spoke), else `mv_use`; `&&
   !mv_dead_plain_s(arg->a->sym)` on the S form (:1080) and B form (:1111) conditions.
   Bootstrap: must compile with gcc AND the committed `./src/compiler/cc`.
2. Pins (spec Testing 1-8): per-door (`write`/`read` B slots; `reserve`/`arg` bare M;
   `stat`/`exec` S) x channels (`let z = b;`, `eat(b)` — write+reserve both channels,
   the rest the let-copy channel); moved-struct-at-`write` stacking trap (`## never:
   B contract`); post-return shape (move sentence, not the form sentence); same-statement
   `write(1, b, eat(b));`; branch-crossed `if (1) { eat(b); } write(1, b, 1);`; loop-
   crossed moved name at a hole door; the AFTER-CLOSE double-death shape (`## once:`
   region sentence, `## never:` the move sentence — law 3a's teeth); the rebirth ACCEPT
   pin (`b = z;` revival, widened-door use runs); the live-parity ACCEPT pin (alive names
   run at all closed doors). Every `## once:` line number counted from the file's FINAL
   shape.
3. Flip `tests/kiln/movedplain_write.kiln` IN PLACE: `## error:` + `## once:` +
   `## never: B contract`; rewrite the ON-RECORD comment to record the CLOSED hole and
   this phase; `git rm tests/kiln/golden/movedplain_write.s`.
4. Gates (spec Gates list, the non-close-out part): `make`; full suite green; goldens —
   bless audit must show ZERO `M`, the one `D` (movedplain_write.s), `A` only for new
   ACCEPT pins; parity both directions; sh 9; edit-pc 14; `editk.bin` byte-identical;
   `.bss` 69880; `git diff 03eeee7 -- src/kiln/emit.c` empty; literal-multiset audit vs
   parent EMPTY both directions; the 458-file differential vs a parent build in scratch —
   EXACTLY the one flip (any other DIFF = STOP and report); parent A/B: each new pin
   FAILS at the parent (build a parent `build/host/kiln` in scratch; crash-class note:
   capture rc directly, never through a pipe).
5. Commit (repo voice, law-shaped subject), push `kiln-16`.

## Task 2 — close-out (one commit, NO board)

Full battery from clean (`make clean && make`, `make host`, `make check`, `make ref` +
check_ref 38/0, kiln suite, sh, edit-pc); san pass (NOTES Phase-15 command shape); soup
FRESH seed >= 20261222 (STATE it); bless+audit re-run (zero `M`); receipts (`size`,
`editk`, `kiln.bin` new hash + cc-determinism `cmp`); records: `docs/NOTES-kiln.md`
Phase-16 block (law as built incl. 3a; defect/ledger of what the reviews found; deferred
list carried — per-use double-speak gains the new instance measured at the widened arms
if a pin leans near it, dead-place-at-M unchanged, everything else intact; process
lessons) and `docs/HANDOVER.md` entry `0ab.` ABOVE `0aa.` (state, gates, newcomer
clauses: the arms' order REGION-MOVE-FORM, `mv_dead_plain_s` excludes borrow rows, the
sentence has two print sites). One commit; push `kiln-16`.

## Close-out (controller)

Board legs, one at a time, `/dev/ttyACM2`: `check_toolchain.py --selfhost` (kiln.bin
re-baselines — the on-board cc must rebuild the new kiln byte-identically), then
`check_edit.py --board`. Integration menu -> owner's word.
