# Kiln phase 13: literal truth - the by-name field fill keeps its place

## Summary

A struct literal fills its fields left to right with a running offset -
except the moved-NAME arm of `emit_fields`, which stores its word and
then `continue`s past the increment every other arm performs (emit.c:591
-594; the increment lives inside the fresh-CALL arm at :606, the nested
arm pays at :618, the scalar arm at :637). So after one by-name fill the
offset stops advancing: that fill **and every later field** store onto
the SAME word, the last store wins, and the buf fields that should hold
the earlier names keep their seeded-null header. Three by-name fields
print `2 0 0 Q` - field a wears the LAST field's header; a scalar after
the stuck word is dereferenced as a header address (SIGSEGV). The recon
proved the checker is right and emit is wrong: the fill is a MOVE
(`check_owning_field` poisons the source name, cites the literal's line;
`x` after `T { 7, x, y }` refuses with "use of 'x' after it was moved"),
the poison fires, the words just land in the wrong place. This is a pure
emit bug, one statement deep, found by the phase-12 review and pinned in
NOTES as phase-13 candidate #1. The fix: every KBuf field fill advances
`off` by 4 - hoist the increment out of the call arm to the end of the
KBuf branch so both arms pay it exactly once. The corpus exposure is
measured ZERO (no `.kiln` anywhere fills an owning field by name in a
non-last position; no `.out` or golden encodes the wrong behavior), so
the fix moves NO golden and changes NO verdict - it just makes the shape
that always should have worked, work. The phase is the fix, a pin set
covering every distinct wrong signature, and the discipline that nothing
else moves.

## Design

### The law (what happens)

1. **The bug, pinned as motivation.** Every distinct wrong signature
   becomes an EXECUTED pin printing truth where it printed corruption:
   two names (`t.a` wears the next field's header, `t.z` the seed -
   `7 1 0 Z` before, `7 3 1 A Z` after); three names (LAST wins:
   `2 0 0 Q` -> `3 1 2 A Z Q`); name-then-call (the call overwrites the stuck
   word); a scalar after a name fill (used to be read as a wild header
   address - SIGSEGV rc 139 - now a plain field with its value); the
   per-literal property (a nested literal with its own stuck counter
   inside an outer correct one); the three bugged codegen paths (let
   build, literal return - including under a region, where the phase-12
   adoption leg faithfully deep-adopts the WRONG headers into committed
   ground, silently - and whole-NAME rebind `t = T { 7, x, y } in r`).
2. **The fix.** `emit_fields`' KBuf branch: `off = off + 4` fires once
   per owning field fill, whichever arm filled it. Implementation
   shape: hoist the increment from the call arm (emit.c:606) to the end
   of the KBuf branch (before `c = c->b;` at :611) - one statement, both
   arms, no new instruction ever emitted (only the `#imm` of stores that
   were already there changes, and only for programs that hit the bug).
   `emit_pstore_words`/`emit_pstore` (the true NDot/NIndex whole-PLACE
   path, offset-free and correct - recon-probed) is NOT touched; a
   "consistency" refactor there would move pstore goldens for nothing.
   `emit_fstore` (field store `t.a = x;`) is correct and untouched.
3. **No law, no verdict, no message changes.** The checker was always
   right: by-name fills MOVE (source poisoned, citing the literal line)
   and that stays exactly as is - `check.c` is untouched, ZERO new
   refusals, zero removed. This phase's only contract: emit writes what
   the checker already adjudicated.
4. **Byte identity is the shape of the phase.** The corpus contains no
   program that hits the bug (recon measured: the only multi-arg
   literals with bare names are `P { v, b }` shapes with the name LAST
   and single buf field - correct today - and two-int `Point` structs),
   so EVERY existing golden must stay cmp-identical, all 323 verdicts
   unchanged, `kilnown.kiln`/`kilnown.out` untouched, and `editk.bin`
   byte-identical at `227f09f8` (edit.kiln has no name-filled owning
   literal - recon grep, re-verified at close-out). The moving set is
   EMPTY by measurement, not by hope: any `M` on an existing golden is
   wider-than-spec = STOP and report.
5. **The immune shapes are kill-list pins.** Single name (name fills the
   last field - correct today), call-then-name (the call advanced `off`,
   the name is last), nested literal with a name-last inner, the true
   whole-PLACE store `q.p = P2 { 7, x, y };` (immune path), `t.a = x;` -
   each pinned as a correct-today-stays-correct case, asm cmp-identical
   where the recon proved it (c1/c4/c5b .s byte-identical pre/post).

### Codegen (how it lands)

- One site: `src/kiln/emit.c` `emit_fields` KBuf branch. No new helpers,
  no new labels, no register changes, no frame changes - the two arms
  keep their exact instruction sequences; only the loop bookkeeping
  changes. cc-subset safe by inspection (an `off = off + 4;` statement;
  the recon's patched copy built with the committed cc clean).
- All four `emit_fields` users heal together by construction: let build
  (`emit_alloc`), literal return (`emit_ret_value`'s NStructNew arm),
  bare-literal expr/call argument (`emit_expr` NStructNew), nested
  recursion - plus whole-NAME rebind, which routes to `emit_alloc`
  (emit.c:1193-1195).

### Interaction notes (measured, not assumed)

- The phase-12 adoption leg needs NO change: it runs after the
  destination words are final, so fixing the fill fixes its input. Pre-
  fix it baked the wrong block into committed ground silently (rc 0) -
  the literal-return-under-region pin doubles as this interaction's
  evidence: post-fix it deep-adopts the RIGHT blocks.
- Phase-11 place rows: revival-by-literal rebinds revive rows whose
  words were wrong pre-fix; the table logic itself was honest (no
  double-live rows - the poison fired). Post-fix the revival is
  faithful. No checker or table change.
- The seeded-null/`clear` laws: seeding precedes every fill; the stuck-
  word bug left later fields at the seed - which is exactly why the
  phase-12 header-skip rule then SKIPPED them during adoption (recon's
  c10b evidence). Fixed fills make that path correct-by-composition.

## Testing

- Pins (executed, values read after churn where the shape can churn):
  the wrong-signature set of law 1 - two-name, three-name (LAST-wins),
  name-then-call, scalar-after-name, nested-per-literal, whole-NAME
  rebind, literal-return under a region (adoption-leg interaction);
  the immune kill-list of law 5; refuse pins already answered by the
  checker (same name twice `T { 7, x, x }`, use-after-fill, string
  fills - all refuse today with the move law's wording and must keep
  the SAME wording; the string-fill refusal speaks once per field -
  pin it ONCE-per-statement only if trivially observable, else record
  as an honest note, do NOT change check.c).
- Goldens: new pins add goldens; ZERO existing golden moves (STOP rule);
  bless audit EMPTY after, accept<->golden parity both directions.
- Gates: `make` first (stale-build landmine); `check_kiln.py --pc`
  (323 + new pins); `check_sh.py --pc` (9; kilnown.kiln AND kilnown.out
  git-diff EMPTY); `check_edit.py --pc` (14); editk.bin `227f09f8`
  rebuild-identical; kiln.bin hash CHANGES (compiler source changed -
  record old+new, phase-12 style); bootstrap via the committed cc.
  Close-out adds `make check`, `make ref` + `check_ref` 38/0, san, soup
  FRESH seed (burned through 20261218 -> use 20261219+), bless audit,
  board legs (standing go-ahead): `check_toolchain.py --selfhost` (the
  board's cc rebuilds the fixed compiler byte-identical) and
  `check_edit.py --board`. NEVER run the c6 (scalar-after-stuck-word)
  shape pre-fix on the board - host-side SIGSEGV maps to a board crash;
  post-fix it is a benign program (still run it only under qemu at the
  task stage; the board legs run only the suite, which never contained
  that shape).
- Builder-check SKIP (controller ruling): the recon prototyped the fix
  in /tmp, ran the full suites green with ZERO golden movement, proved
  asm byte-identity of the immune shapes, and verified the committed-cc
  bootstrap - every load-bearing spec claim here is a MEASURED fact
  already. The adversarial load rides the task review instead.

## Out of scope

- Any `check.c` change (the checker was right; the string-fill's twice-
  spoken refusal is a cosmetic checker nit, recorded as an honest note,
  NOT fixed here).
- `emit_pstore_words`/`emit_pstore`/`emit_fstore` "unification" (they
  are correct; touching them moves goldens for nothing).
- The c9 finding (top-level `let x = "..."` without a region is refused
  by the binding law - the bug is simply unrealizable at top level for
  bufs; documented, no pin, no law).
- The deferred list carried forward: returned-borrow consumption law
  (&buf + &T, ruling `bedefea`), table capacity economy,
  `check_telnetd` console exposure, b2a one-arm leniency, plus any new
  notes the reviews raise.
