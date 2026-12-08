# Kiln phase 14: borrowed, held - what a caller may DO with a returned borrow

## Summary

A function may hand back a borrow (`-> &T`, `-> &buf`); the escape law
already guarantees the borrowed-from thing outlives the callee (a param
or a static). But the caller has never been given a way to USE the
result: it lands as an untyped int - bindable as a number, comparable as
a number, and refused at every typed door (`len` :2210, index :2026,
field :1597, the B/M contracts :625/:654, passing it on :769). The
deferral ruling `bedefea` kept this hole visible and asked for ONE law
for both kinds, later. This is that law, and it is almost embarrassingly
simple: **a `-> &` call result is a value with a kind, not a number -
binding it gives you exactly a read-only `buf`/struct NAME whose lifetime
is tethered to the arguments of the call that made it.** The word it
carries is the ordinary word such a name holds (header address for a
buf, block base for a struct), so every existing door - `len`, index
read, field read, the B/S slots, lending `&c` onward - opens by
COMPOSITION, unchanged: those doors already know how to read a name of
that kind. What is new is only the tether: the binding remembers which
arguments of the call were borrowed (`&g`, `&mut g`, ... - all of them,
because the callee may borrow-return any; a zero-param callee provably
borrows a static, which never dies), and the name DIES when any tether
moves, rebinds, or region-closes, and at any branch join where the arms
did not borrow the same thing. Two soundness prerequisites land with it:
the returned `-> &buf` word becomes the HEADER ADDRESS (the emit ships
a block pointer today - a doc/code contradiction the recon measured at
this head: `len` through a typed binding sees the raw address of the
bytes), and a bound borrow is READ-ONLY (the signature cannot tell the
caller whether writing back would violate someone's shared `&` - no body
facts are exported - so writes through a returned borrow stay refused,
and the writable flavour is explicitly deferred). No other phase has
this shape: almost all of it is the checker's type stamp + one tether
column; emit changes are one load removed and one slot shape added.

## Design

### The law (what happens)

1. **A returned borrow has a kind.** `expr_kind` of a call to a
   `RETBorrow` fn is `KBuf` (for `-> &buf`) or `KStruct` + its `sdef`
   (for `-> &T`) - not `KScalar`. Consequences that need NO new code:
   arithmetic and `int` positions refuse it with the EXISTING sentences
   ("arithmetic wants scalars" ...), storing it into an `int` struct
   field or an array stops laundering the address into an `int`
   (measured today: `p.x = idp(&o)` compiles and runs), and the accept
   pins that exist ONLY to watch addresses as ints (`retborrow`,
   `retownparam` AND `retelem` - [builder-check L1, accepted: the THIRD
   pin, `retelem.kiln:38-39`, compares two `-> &T` binds with `!=` and
   the stamp moves its verdict too, measured in a full 340-case sweep]
   ) are REWRITTEN to read through the borrow instead - `retownparam`'s
   own comment ("Reading a field back through the returned binding ...
   has no surface") predicts this phase. **The stamp alone does NOT
   close builtin `i` positions** - [builder-check L2, ruling: CLOSE
   this phase]: `putchar(idp(&o))` still launders the address as an int
   (measured: ACCEPT before and after the stamp), because the builtin-`i`
   rule (:723) fires on `is_compound_value` (:1026-1029) and never reads
   the kind (a USER-fn scalar param does refuse, measured). The closure
   is a clause there (a borrow-call result is a compound value) plus an
   executed refuse pin; corpus-free, no other verdict moves.
2. **Binding gives a tethered name.** `let c = lent(&g);` binds `c` as a
   live read-only `buf` (or struct) name. Its tether set is EVERY
   `&`/`&mut` argument of that call (all of them: a callee with several
   lends may borrow-return from any; tethering all is the sound
   conservative), plus no entry for by-value owning arguments (their
   blocks were bumped in the CALLER's regions - the depth law already
   owns their lifetime), plus one permanent `{static}` entry when the
   callee has no params at all (escape law + no params = the referent is
   provably a static; statics never move - check.c already says so).
3. **The tether is the lifetime.** At every typed USE of `c`, each
   tether must still be alive: not MOVED, not REBOUND (identity re-read:
   the tether stores the referent's (NAME, row, BIND-LINE) triple and
   resolves it at use - [builder-check L5, accepted: the bind-line
   column DOES NOT EXIST today (`mvline` is the MOVE line, forced 0 for
   live rows; `Sym.line` is KConst-only), and Sym slots are reused after
   pop, so a stored `Sym *` is unsound; the triple rides the 16x64
   snapshot pattern as NEW columns] so a popped-and-reborn same-name
   neighbour cannot impersonate it), and its region still open.
   [builder-check Q3, ruling: the TETHER is the lifetime, not the
   binding's own birth region] a borrow name bound inside a region and
   used after it with every tether alive ACCEPTS - `isborrow` joins the
   `isparam || isstatic` exemption at :1050 - and is pinned both ways
   (accept with live tethers, refuse when one closed). Any tether dead => `c` dead, refuse with the
   liveness family ("borrow ... " + naming `c` AND the dead tether -
   wording in the family of "use of 'x' after it was moved"). This
   kills the recon's reproduced danglings: read-after-the-referent-was
   MOVED (b04: `let c = idp(&o); let p2 = o;` today reads 9 through the
   dead referent; b12: passing `o` into an owning param then reading
   through the borrow), the rebind scenario (b05), and the region case
   the depth rule does NOT cover (borrow bound outside, tether bound
   inside a region that closes). The region case the depth rule DOES
   cover stays as is (bind in `r`, use after `r` refuses today).
   [review-fix F1, Task 2 review CRITICAL, re-measured: laundering
   `out=[33]`, a lie `out=[9]`] the tether's REGION channel compares
   region IDENTITY, not depth: a dead tether must refuse also when the
   use is wrapped in a FRESHLY OPENED region or a SIBLING region (the
   depth compare passed both - a monotonic open-region generation,
   recorded at tether capture and compared at use, is the identity
   signal; the lend door's region channel takes the same fix).
   [review-fix F2, CRITICAL, re-measured: `out=[3]` after the referent
   moved] tether liveness is TRANSITIVE: a tether that is itself a bound
   borrow name is alive only if its OWN tether set is alive (walk the
   chain at use - finite and cycle-free: a tether is born before the
   name that tethers it).
   [review-fix F5, MAJOR, re-measured: SIGSEGV when the loop never ran]
   a borrow BORN inside a loop body is dead outside it: the `if` one-arm
   edge refuses, and a while-body is the same edge - loop nesting
   recorded at bind, a use at outer nesting refuses (short
   borrow-flavoured sentence; a never-born name is never readable).
4. **Merges kill what they cannot equal.** Branch join: if `c` is a
   borrow name and the arms did not bind it with the SAME tether set, or
   an arm skipped the binding, `c` dies at the join ("a borrow must
   borrow the same thing on every path" family) - the tether column
   rides the SAME stash/pop snapshot machinery as the name and dep
   columns (`mvnsnap`/`mvdsnap`), because the recon PROVED the merge
   hole is real: the two-arm different-referent binding checks clean
   today and segfaults (b11). This is deliberately stricter than the
   pre-existing b2a one-arm leniency: general names keep today's
   leniency (still deferred); borrow names do not get it.
   [review-fix F4, MAJOR, ruling: the kill is ABSOLUTE, re-measured:
   the equal-tether accept SEGFAULTS on the then-path] Merges kill
   EVERY borrow name - SAME tethers included: the both-arms bind shares
   the join SLOT mechanism, measured broken for ANY bound name (a plain
   sret-name join reads a slot only the else arm wrote and SIGSEGVs on
   the then-path AT THE PARENT TOO - pre-existing, the review's j7).
   The law will not stand on a broken mechanism: same-tether survival
   is DEFERRED with join-slot unification (named on the deferred list);
   the both-sides merge gets the same borrow-row kill guard as the
   one-arm points, and the tether COMPARE at the join is gone - borrows
   simply do not cross a branch.
5. **What the name can DO** - exactly a name of its kind, minus writes,
   minus moves: `len c`, `c[i]` read, field reads `c.x`, `write(1, c,
   n)` at the B slot, lending it onward `takes(&c)` (the NBorrow path
   reads a name slot exactly right - no `&`-of-a-borrow special refusal
   is needed, and no new emit: the header/base word rides today's name
   paths; the recon's patched compiler executed all of this with ZERO
   emit change once the word convention is fixed). Refused, in existing
   wordings where they exist: `clone c` ("clone wants an owned value"),
   `let d = c;` ("cannot move 'c': a borrow does not move" - the same
   sentence family borrow PARAMS already speak), reassigning the name
   `c = anything` (new sentence, short, borrow-flavoured: a bound borrow
   keeps its target), and any WRITE through it - `push c, 65`, `c[0] =
   65`, and the pseudo-builtin `M` family ([builder-check Q4, ruling:
   the `isborrow` guard EXTENDS to the M marks - `m_is_copy_target`
   accepts any `KBuf` name, so `reserve(c, n)` would rewrite the
   referent's header/cap THROUGH a shared lend; the guard covers M
   targets and the movable-Buf marks, and `&c`-at-M rides the same
   refusal] - refused in the family of "push wants a &mut borrow: this
   parameter is &" (a returned borrow is a SHARED lend: the signature
   exports no mutability, so writing back could violate a lender's `&`;
   the writable flavour needs `-> &mut` returns - OUT OF SCOPE, deferred
   with the reason). [builder-check L4, accepted] the B/M NAME slots
   skip `mv_use` today (check.c:1525 `!chk_arg`) - a MOVED name already
   compiles at a `write` there (measured) - so the tether/liveness check
   needs its own call in the contract loop's B/S mark arms, not just
   `mv_use`.
6. **The direct-result B/S slot (the `bedefea`-visible door).**
   `write(1, lent(&g), 3)` - a `-> &` call result standing at a B/S
   contract position - ACCEPTS: it is a one-shot lend, no name exists to
   outlive anything, the escape law covers the referent, and the word
   for the bytes is reachable from the header by today's own B-name
   shape. This FLIPS `err_bufamp_contract` from refuse to accept - the
   pin that has carried the deferral's visibility since phase 10.
   [builder-check L3, accepted] it is NOT free after the stamp: the B
   rule (:622-623) admits `KBuf` only through `NVar` and the S rule
   (:610) only `NStr`/`NVar KBuf` (measured: the stamp alone leaves the
   refusal), so the accept is an EXPLICIT new accept+mark in the
   contract loop plus the `emit_args` arm - and check arm, emit arm and
   the word fix are ATOMIC: pre-fix an unmarked push carried bytes (the
   old block word), post-fix the same unmarked push would write the
   header's bytes.
   Every other direct-result door keeps its current refusal (a call
   result is not itself a binding; read `let c = ...` first).
7. **The prerequisite word fix.** A `-> &buf` return must travel the
   HEADER ADDRESS, both forms (bare `&b`, field `&p.b`): today's
   NBorrow emit ends in `ldr r0, [r0, #8]` (the block pointer) at both
   arms (emit.c :1319-1320 field, :1341-42 root) because EVERY other
   NBorrow position is a lend (lends travel bytes - correct there and
   UNTOUCHED). The return position is distinct and takes the load out;
   this matches what the checker's own comments have always claimed
   ("the word that travels is a Buf's header") - the phase fixes the
   code to the law, not the other way. Consequence measured in advance:
   `bufamplend`'s return-leg golden MOVES (legitimate: the fix), and
   `tests/sh/kilnown.kiln`'s `lent` return leg re-emits while
   `kilnown.out` MUST stay byte-identical (its `lent(&q);` discards -
   the value reaches no reader; a changed `.out` = this law is wrong =
   STOP).
8. **Discards stay legal.** `lent(&q);` as a statement (what `kilnown`
   and `bufamplend` do) keeps compiling - `bind_first` is NOT widened;
   a caller who wants the value binds it, one who does not discards it.

### Codegen (how it lands)

- Emit: remove the block load on the RETBorrow-buf RETURN path only
  (both arms), keeping every lend position's block shape; add the
  call-result-at-B/S arm in `emit_args` (header -> bytes, the same load
  the B-NAME shape makes - the recon's hack executed the shape).
- Check: the `expr_kind` stamp; the bind-time tether capture (arguments
  are syntactically right there: `NCall -> args -> NBorrow -> sym` -
  bind-site IS call-site, which is exactly the information phase 12
  proved unreachable mid-flow - the phase-12 difference is stated here
  for the record); the tether columns (name/row/bind-line + a borrow
  flag) ride the 16x64 flat snapshot pattern as NEW columns beside
  `mvnsnap`/`mvdsnap` [builder-check L5: the realistic board BSS delta
  is ~3-4x the recon's 4 KiB estimate - precedent: phase 11's 8 KiB
  snapshot family was accepted; there is no size assert, the empirical
  gate is `--selfhost`; record the real number at close-out]; the
  use-site liveness walk; the join rule;
  the write/move refusals. No checker VERDICT moves except: the
  `err_bufamp_contract` flip, the `int`-laundering closures (store into
  int field / int positions - all toward refuse, none pinned as
  accepts), and the three accept pins rewritten per law 1.
- Rows: each bound borrow takes one mv row (measured idiom peak is 6 of
  64 - comfortable); tether lists are capped small (a fn's borrow args
  fit any sane cap; if a cap fires it cites the binding line honestly -
  pin only if the cap is reachable in a test-sized program).

### What must keep working (byte identity and the moving set)

- Moving set, MEASURED against the recon and the builder-check at this
  head: goldens of `bufamplend` (word fix - measured to be the ONLY
  golden the word fix alone moves), `retborrow` + `retownparam` +
  `retelem` (rewritten pins), `err_bufamp_contract` (flips to an
  accept pin), plus every new pin's golden (A). `kilnown.kiln` stays git-diff EMPTY and
  `kilnown.out` byte-identical (the return leg re-emits, the output
  cannot change). Every OTHER golden cmp-identical: any other `M`, any
  `kilnown.out` byte, any refuse-wording drift outside the new
  sentences = wider-than-spec = STOP and report.
- The refuse set stays otherwise EXACTLY: the escape law (:2384), the
  return-shape law (:2377 "return &name"), and every RETURN-side err pin
  (`err_bufamp_escape`, `err_bufamp_struct`, `err_ret_bufamp`,
  `err_ret_borrow*`, `err_borrowret_bufplace`, `err_travel_borrowret`)
  are untouched - this phase governs CONSUMPTION, not returns.
- `edit.kiln` contains ZERO `-> &` (grep-measured): `editk.bin` stays
  `227f09f8`. Prelude/kernel/cc/tests-edit frozen as ever.
- Bootstrap: kiln.bin grows (checker changes) - new hash recorded;
  `check_ref` 38/0 unchanged (kiln is not in its set).

## Testing

- Executed accepts: bind + `len`/index read/field read (both kinds);
  B slot through the bound name (`write(1, c, n)` after churn); lend
  it onward `takes(&c)` and chain through two calls; the static form
  (`glob()` zero params) bound and read - reads fine forever; multi-lend
  callee bound and read; by-value-argument callee (`f(o)` owned) bound,
  read inside the region; the direct-result B slot (the ex-err pin's
  program, now printing truth); the read-after-churn discipline
  throughout.
- Executed refuses (each captured against the pre-phase compiler where
  it refuses today, and against the head where new): the referent
  MOVED (b04/b12 shapes), the referent REBOUND, the referent's REGION
  CLOSED under a borrow bound outside it, the two-arm DIFFERENT-referent
  bind used after the join (the b11 shape - checks clean today, must
  refuse), one-arm-born borrow name used after the `if` (stricter than
  the b2a leniency - pinned as the deliberate exception), `push`/index
  STORE through a bound borrow, `let d = c;`, `clone c`, reassigning
  the borrow name, arithmetic/int-position/int-field-store (laundering
  closed).
- Discard statements still compile (both kinds).
- Goldens/gates per the norm: `make` first; 340 + deltas; sh 9 with the
  kilnown proof; edit 14; bless audit EMPTY + parity; close-out adds
  `make check`, `check_ref` (fresh `make ref`), san, soup FRESH seed
  (>= 20261220), board legs (`--selfhost` of the grown compiler,
  `check_edit.py --board`).

## Out of scope (recorded with reasons)

- Writable returns (`-> &mut`): needs a signature-exported mutability
  and a callee-side "return &mut only borrows your &mut params/statics"
  law - a real sub-phase, deferred as the natural next step of this one.
- Transitive forwarding `fn wrap(...) -> &Point { return id(&o); }`:
  the return-shape law (:2377) reads `&name` only; wrapping is a
  return-side expressiveness gap, untouched here (stays refused).
- Bindings of plain lends (`let q = &x;`): still refused ("borrow wants
  a call argument") - opening it means the same tether law for argument
  positions; the bound RESULT already gives the motivating power.
- The general b2a one-arm leniency and the pre-existing silent-alias
  family stay as recorded; borrow names merely do not inherit the
  leniency.
- Join-slot unification ([review-fix F4]: a name - sret OR borrow -
  bound in BOTH arms of a branch reads a slot only the else arm writes
  and crashes on the then-path; measured at the PARENT commit for sret
  names, so its fix is its own phase and the join survival law for both
  families waits on it).
- Same-line loop rebirth ([Task 2 review NOTE]: a reborn name at the
  SAME source line is indistinguishable by the (name, row, bind-line)
  triple - reads alias the newer object, no dangling; recorded, not
  chased).
- The standing deferred list carried forward: table capacity economy,
  `check_telnetd` exposure, the b2a leniency, the twice-spoken
  string-fill refusal, and any new notes from these reviews.
