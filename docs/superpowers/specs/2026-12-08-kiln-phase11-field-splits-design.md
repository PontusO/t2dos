# Kiln phase 11: field splits - the move table learns places, and the struct's fields become doors the root no longer owns

## Summary

Phase 10 drew the wall at "the struct moves, not the field": `let z = p.b;`
refused, because the mv table keyed whole names only. Phase 11 lifts the wall
the right way: **the table keys places too**. The key is a string - `"p.b"`,
`"o.g.b"` - in the SAME 64-entry table (`mv_find` is `strcmp` over
`mvname[]`, `check.c:101-106`; identifiers cannot contain `.`, so the two
namespaces cannot collide; the index-keyed consumers - the loop exit rule
and the shadow walk - ride it, but the builder-check proved with concrete
unsound programs that the BRANCH machinery must LEARN keys: the stash
snapshots the name and dep columns beside state and line, `mv_pop` truncates
`mvn` to the arm level, and the join merges arm-appended entries BY NAME
(law 4b - "zero edits" was the draft's overreach). With the table
place-keyed, the four split
refusals flip to accepts (`let z = p.b;`, `z = p.b;`, `own(p.b)`,
`return p.b;`), the field store becomes a revival (`p.b = q;` with a live
name), `clone p.b` deep-copies one Buf, clone-deep lands for owning structs
(`clone p in r;` copies fields into fresh headers and blocks), `-> &buf`
returns a borrowed field or Buf, and the deferred operand wording lands. The
one law the recon proved mandatory: **a whole-struct move carries its dead
field entries** - otherwise `let z = p.b; let w = p;` would hand `w.b` a
fresh-live entry over the header `z` already owns. Arrays-as-fields stay out,
argued and worded (no poison model can cover a block-pointer field). The
phase opens with the `check_edit.py` harness fix as a warm-up commit (reclaim
the console on the error path - the phase-10 ghost that ate three sweeps).
Nothing about the runtime words, DGROW, or the kernel changes.

## Design

### The law (what compiles)

1. **The table keys places.** `mv_bind`/`mv_use`/`mv_move` gain place-keyed
   forms taking the compound key; the key is arena-saved (`nsave`,
   `parse.c:16` - `mvname[i] = nm` stores the pointer, `check.c:116`, so a
   stack buffer would dangle) and built with the existing speller
   `place_name` (`check.c:858-871`: `"p.b"`, `"o.g.b"`). Poison wording
   prints the key: `"use of 'p.b' after it was moved (moved at line N)"`.
   When the ROOT is moved, the root's `mv_use` at the NDot arm keeps firing
   FIRST (`check.c:1293`) and keeps naming the root - a whole-struct move
   cites the root's line even at a field door (the phase-10 pin holds);
   field poison is only what the root check cannot see.
2. **Split moves are moves.** `let z = p.b;` stamps z `KBuf`, binds z
   (`mv_bind(z, regchkn, line)` - z's poison is an ordinary root entry,
   fully independent of p), and poisons `"p.b"` citing the let. `z = p.b;`
   (rebind) rides `rebind_region` with the place's ROOT as the src entry -
   the law mirrors the name rebind `z = p;` EXACTLY (a field's block belongs
   to the root's region: `in r { z = p.b; }` with p bound outside r refuses,
   same as splitting a param's field inside a region) - plus the poison and
   the revive of z.
   `own(p.b)` at an owned parameter moves it in (the 643-646 shape: use +
   move + poison). `return p.b;` in a `-> buf` fn poisons and returns the
   header word (the phase-9 RETBuf machinery unchanged; a static root is
   unconstructible - owning statics parse-refuse - but the isstatic-guard-
   first family precedent still applies). Everywhere the moved operand must
   be LIVE: reading a dead field speaks once, per law 1.
3. **The field store revives.** `p.b = q;` with q a live owned Buf name
   MOVES q into the field (the `check_owning_field` force, `mv_move(q)`
   citing the store line) and REVIVES `"p.b"` (bind it LIVE). `p.b = mk();`
   STAYS refused - a store position has no call arm, by law not by accident
   (`own_field_want`, `chk_litfresh == 0`). No other value shape is legal at
   a field store. A dead field being revived is how a field comes back to
   life; there is no other way short of law 4.
4. **A whole-struct move carries the dead field entries; a rebind-to-fresh
   revives them.** Absence of an entry means LIVE, so only DEAD fields are
   in the table. The mechanism carries one hard rule the builder-check
   forced: **`mvname[]` is immutable once inserted** - no entry is renamed
   or removed. (Renaming is unsound: `mv_pop` restores state and line by
   INDEX and never saved names, so a re-key inside a branch arm would
   permanently rewrite the outer key - after a conditional `let w = p;`,
   `mv_find("p.b")` misses, reads LIVE from absence, and `let z2 = p.b;`
   silently double-owns z's header.) So:
   - `let w = p;` / `w = p;` (whole-struct moves): the destination's dead
     fields are CARRIED BY COPY-BIND - for every `"p."`-prefixed entry that
     is MOVED, bind the destination's key (`"w.b"`) MOVED carrying state,
     line and dep; the source entry stays MOVED as a permanent TOMBSTONE
     (its door really is dead). Before carrying, every `"w."`-prefixed
     entry is REVIVED in place - the destination's old block leaked per the
     documented model and its doors are moot. Without the carry,
     `let z = p.b; let w = p; let y = w.b;` double-owns one header -
     CRITICAL.
   - `p = P { ... };` (rebind to a fresh literal) and `p.g = G { ... };`
     (whole-PLACE literal store - emit already seeds there): every entry
     prefixed with the materialized place (`"p."` / `"p.g."`) is REVIVED in
     place - NEVER deleted (table compaction would misalign the still-live
     snapshot/join rows, which pair by index). The new block is born whole,
     all doors live. A whole-PLACE literal store is the THIRD fresh-call
     position (controller ruling at Task 1): a literal there materializes a
     COMPLETELY new block on the stack whose field slots are the call's own
     destinations - the same safety story as the fresh let and the literal
     return - so `p.g = G { 1, mk() };` fills, while a bare rebind
     (`q = mk();`) and a DIRECT field store (`p.b = mk();`) stay refused.
     The phase-10 sentence "store positions have no call arm" narrows to
     exactly that: direct field stores and bare-name rebinds.
   - nested chains ride the same prefix rules (`"o.g.b"` carries under
     `let v = o;` as `"v.g.b"`).
   - tombstones are one-way: a program that splits and moves often
     approaches the shared 64-cap; the honest "too many owned values" error
     stands. CLOSE-OUT MEASUREMENT (instrumented kiln copy, `mvn`
     high-water per fn, run over every pin): the prelude occupies 0 rows;
     the split/revival idiom peaks at 3 rows with 1 tombstone (`splitlet`,
     `splitdepth2`, `splitrebind`, `placestore`, `rawlend_dead`, `moves`:
     `peak=3 tomb=1`); clone-deep adds LIVE rows and no tombstones
     (`deepclone`/`splitclone` `peak=3 tomb=0`); the deepest accept pin is
     `revival_travel` `peak=6 tomb=3` - 58 rows below the cap. The cap
     pins fill the table EXACTLY: `capcarry` runs `final=64 peak=64
     tomb=2 live=62` and its 65th bind - a whole-struct carry - cites the
     MOVING statement (`capcarry.kiln:80: too many owned values in one
     function to track moves`, never `kiln:0`); `err_toomany` runs 64 live
     rows and the plain 65th let speaks at `:71`. No accept program of
     this suite got near the cap; capacity stays a later phase's call.
4b. **The branch machinery learns keys** (builder-check: `mv_pop` does NOT
   truncate `mvn`, so an entry BORN in the then arm poisoned the else arm,
   and the join reads stale flat rows for appended indices). Laws:
   - `mv_stash` snapshots the NAME and DEP columns for the row beside state
     and line (new flat `mvnsnap`/`mvdsnap` rows, the established 16x64
     pattern); `mv_pop` restores them and TRUNCATES `mvn` to the arm level,
     so the else arm never sees an entry the then arm bore. CLOSE-OUT
     MEASUREMENT: the two new columns are `char *mvnsnap[1024]` +
     `int mvdsnap[1024]` (`check.c`) - 8192 B of checker BSS on the board
     build (4 B x 1024 x 2), riding inside the 32 KiB budget the toolchain
     selfhost check proves every phase.
   - The join merges arm-appended entries BY NAME (a walk over the stashed
     appended row): a key found on both sides joins MOVED-on-ANY with the
     earliest line; a key from one side only joins with that side's state
     (a name bound AND moved in one arm must stay dead after the if -
     today's name behavior, no regression); merged entries are re-appended
     once. Entries below the arm level keep the index-join UNCHANGED (names
     immutable, so index alignment is always valid).
   - The loop second-walk already drops shadow-appended entries with `mvn`
     and needs nothing new. Splits and revivals INSIDE while bodies (the
     drain-a-field idiom) must work, and the branch shapes must not regress
     names.
4c. **A struct with a dead field door does not travel.** A whole-struct
   move or borrow - owned-parameter argument, named `-> T` return, `&p` /
   `&mut p` borrow argument, borrow return - REFUSES while any prefixed
   MOVED entry exists: "'p' cannot travel: field 'p.b' was moved (line N)"
   (liveness family, `place_name`). The builder-check proved the hole:
   struct values pass the SHARED block word and the callee's table is fresh
   - `let z = p.b; f(p);` would let the callee's absent-thus-LIVE "p.b"
   split the header z owns, and `&mut` params can even push through the
   stale word. The scan is ONE helper, shared with law 6's clone refusal.
   Raw-byte syscall lends of `&p` STAY legal: the field word crosses as
   bytes, and no ownership operation (push/len/index/clone/move) is
   possible through raw bytes - a number leak the lend law already
   permits.
5. **Clone of a field deep-copies one Buf.** `clone p.b in r;` (it parses
   today - phase 10 widened the operand path) requires the field LIVE, uses
   the existing Buf recipe with the place's header address as the source,
   and leaves the field live (clone is a USE, never a move - `check.c:1245`
   stands). The BINDING arms are keyed strictly on `NVar` and bind NOTHING
   for a place operand (builder-check: `let y = clone p.b in r;` would
   silently leave y unstamped - a silent hole, not an error), so the let arm
   (~1731), the rebind arm (~1528) and the clone-at-owned-param arm (~649)
   all WIDEN to the place operand, mirroring the name law exactly (stamp
   KBuf, `mv_bind`, the same `lit_in_region`/rebind law). `own(clone p.b in
   r);` ACCEPTS - the fresh deep copy moves in, the source stays live, no
   alias minted - and so does `own(clone p in r);` under clone-deep. The
   dead-field scan (law 6) runs at EVERY clone path through the one helper
   of law 4c.
6. **Clone-deep: owning structs clone.** `clone p in r;` where p's def owns
   is now ACCEPTED (the phase-10 refusal `no clone of a struct that owns
   Bufs - move it` retires): the clone bumps a fresh block and, for every
   owning field (transitively, nested owning structs included), deep-copies
   the field's Buf - fresh header + fresh DGROW block + the bytes - exactly
   the Buf recipe applied per field. Fields of a NON-owning nested struct
   ride the word copy. Aliasing: a deep clone mints no alias at all (every
   block fresh). DEAD fields kill the clone: if any table entry keyed
   `"p."`-prefixed is MOVED, refuse with the liveness wording naming the
   field - `clone wants a live value: 'p.b' was moved (line N)` (the key
   itself is the printed name). Why refuse rather than copy-null: the dead
   field's WORD still holds a valid header address - the block its split
   destination owns - so a byte-copy would silently duplicate `z`'s live
   buffer through a door the checker calls dead, minting exactly the alias
   clone must never create. Leak model: one fresh header + one fresh block
   per owning field, the documented model grows accordingly. The
   `def_owns` refusal for STATICS and ARRAY ELEMENTS stands unchanged (five
   other guards read `def_owns`; only the clone arm flips).
7. **`-> &buf`.** Parse (`parse_ret`, the `!strcmp(nm, "buf")` arm at
   974-978) accepts `-> &buf` and records a borrow return of Buf flavour
   (`RETBorrow` with `retstruct == 0` and a marker bit - EVERY reader of
   `f->ret`/`retstruct` is enumerated and audited: the phase-9 lesson is
   that a widened family leaves latent NULL derefs). The RETBorrow arm keeps
   its shape law, its `chk_arg` walk, the phase-8 escape law
   (`isparam || isstatic` - a field's block lives in the root's region, so
   the root's lifetime IS the field's lifetime) and the witness; only the
   identity test swaps to the place form (`&p.b` for `-> &buf`, name-or-
   place for `-> &T`). Emit rides the generic borrow path - the NBorrow arm
   already loads a KBuf field word. A returned `&buf` lets the caller push
   through a field it does not own: the same grant `&p.b` already gives at a
   call, no new law. DEFERRAL (Task 1 review): what a CALLER may DO with a
   returned borrow - the consumption/binding law for `-> &buf` results - is
   NOT part of this phase: it is the same open hole as phase 9's `-> &T`
   (a B/S contract refuses a returned borrow), and the two kinds want ONE
   law in a later phase. Today a returned borrow is honest at the escape
   law, the identity law and as a raw lend argument; pins record the
   refusal so the deferral is visible. Fix the known wording bug on the way: `return &p.b;`
   in a `-> &P` fn must not print `wants a P, this is a P` (place_sdef
   answers 0 for a KBuf terminal and the fallback names the ROOT).
8. **Walls that stay, argued.** Arrays-as-fields stay parse-refused (an
   array field would hold a block pointer with NO poison model possible -
   arrays are poisoned nowhere, every struct word-copy would silently
   multiply it, and the field's element count has no home in the Sym). The
   message keeps saying so honestly. Owning statics and arrays-of-owning
   keep their refusals. Field-splitting an ARRAY-typed place stays out with
   arrays.
9. **Operand wording (the deferred minor).** `parse.c:531` ("len wants a
   string literal or a name") understates the accepted set; the bare
   `perr_at(TId)` at push (`:835`) and clear (`:857`) names nothing about
   the statement. Honest fix: family sentences there ("len wants a string, a
   buf or a buf field", "push wants a buf name or a buf field", clear
   alike); retarget the check-side len sentence to name the field too.
   Wording only - the check side already adjudicates every place with its
   own sentence.
10. **Warm-up (harness).** `tools/check_edit.py`: every board-leg failure
    path reclaims the console (`board_reclaim`, the blind `^X^X` + prompt
    wait) before the error propagates - the original failure still fails
    loudly and exactly once, and a reclaim failure appends to the message
    rather than replacing it; plus a best-effort pre-sweep reset that never
    fails the sweep over a foreign program. The phase-10 ghost: a BoardWait
    left the editor holding the shared console and ate three sweeps.

### Codegen (how the value travels)

- **Splits need almost no new emit**: z after a split is a plain KBuf name.
  `let z = p.b;` / `z = p.b;` = `emit_hdr_addr` (the walk + final `ldr`,
  `emit.c:249`) into z's slot. `own(p.b)` passes the header address - not
  free: a BARE `NDot`-KBuf in `emit_expr` is the internal belt
  (`emit.c:1084`), so this leg is an `emit_args` place branch. `return p.b;` = the phase-9
  `emit_ret_buf` with the header address from the place instead of the slot.
  `p.b = q;` = one load + one field store (`emit_fstore` shape at the
  header-address word).
- **Clone-deep**: factor the Buf recipe out of `emit_clone` (`emit.c:827-
  872` - it hardcodes `var_base` twice and writes into its own bump) into a
  helper parameterized by (source header address, destination); the struct
  arm walks `d->fields` at emit time exactly like `emit_seed_def` recurses
  (`emit.c:278-295`), deep-copying `KBuf` fields and recursing into owning
  nested structs; per-field DGROW fit test and label budget; the seed-first
  discipline (a zero field word is header address 0 = readable flash).
- **`-> &buf`** rides `emit_expr(st->a)` (the generic borrow return) - no
  new emit path.
- **Nothing new in the runtime**: no new builtin, word, or entry.

### What the existing paths must keep doing

- Every pre-phase program emits byte-identically: place entries exist only
  for programs that split, carries fire only for moves of structs with dead
  fields, and clone-deep is a new arm - goldens do NOT move (a pin that
  forces a move = wider-than-spec: STOP).
- The phase-10 pins that STAY refusals keep their exact wording and
  once-ness: lend law (`&p.b` is the lend spelling at B/S contracts),
  `p.b = mk();`, owning statics, arrays-of-owning, the root-poison-at-field
  door (`use of 'p' after it was moved` cites the ROOT's line).
- The `## once:` harness, the loop second-walk, and `rebind_region` are
  unchanged machinery the new keys ride; the BRANCH stash/pop/join gains
  the name/dep columns and the appended-entry merge (law 4b) and must keep
  every pre-existing name case green.
- `check_ref` 38/0; frozen surfaces (kernel, cc, edit.c, prelude) untouched;
  `editk.bin` stays `227f09f8` (no invented use).

## Testing

- `tests/kiln/check_kiln.py`:
  - split accepts executed: `let z = p.b;` (z's full Buf surface works,
    `p.b` reads refuse citing the split line, `p.b = q;` revives and both
    doors work); depth-2 `let z = o.g.b;`; `z = p.b;` rebind (poison cites,
    region law on the place); `own(p.b)` (callee owns, caller's door dead);
    `return p.b;` in `-> buf` (caller consumes, poison cites, the
    isstatic-guard note);
  - the CARRY LAW pins (the CRITICAL family): `let z = p.b; let w = p;
    let y = w.b;` REFUSES (w.b is dead - it rode from p) citing z's split
    line, executed; revival under `w` works (`w.b = q;` revives, `let y =
    w.b;` then refuses citing the carry); `let v = o; let u = v.g.b;` after
    `let t = o.g.b;` refuses; rebind-to-literal revives (`p = P { 1, mk() };`
    then `let z2 = p.b;` ACCEPTS), and so does the whole-place literal store
    (`p.g = G { 1, mk() };` revives `"p.g.b"`); a destination that already
    split its own field revives first (`let u = w.b; let w2 = w; let y =
    w2.b;` behaves per law 4);
  - the BRANCH pins (law 4b), the builder-check's programs executed:
    `if c { let s = p.b; } else { push p.b, 1; }` is CLEAN on the else path
    (no phantom poison) while the post-if `let z2 = p.b;` REFUSES (dead on
    ANY arm); the name no-regression pin `if c { let s = clone b in r;
    own(s); } own(s);` REFUSES; both-arms-split merges with the EARLIEST
    line; nested ifs, and an if inside a while, keep every row aligned
    (executed values after each construct);
  - the BOUNDARY pins (law 4c): `let z = p.b; f(p);` REFUSES naming 'p.b';
    `&mut p` at a fn and a named `return p;` refuse the same way; after
    revival (`p.b = q;`) every door travels again (executed); the raw
    `write(1, &p, n)` lend of a struct with a dead door STAYS legal
    (executed - bytes, not ownership);
  - the LOOP pins: split-drain inside a while body (the idiom), re-bound at
    body top each pass, outer state unchanged after the loop (executed
    values);
  - poison naming: field poison says `'p.b'`; root move at a field door
    still says `'p'` citing the root line (the phase-10 pin retargeted ONLY
    if wording moved - prefer unchanged);
  - clone: `clone p.b in r;` (both doors live after, values right, grown
    source copies grown - DGROW-borne); `clone p in r;` deep (fresh block
    + fresh header per field, mutating the clone leaves the source's bytes
    and length untouched, nested owning struct deep-copied, non-owning
    nested struct word-copied); dead-field clone refuses naming `'p.b'`;
    clone of a non-owning struct unchanged; clone-at-owned-param still
    moves the fresh copy in;
  - `-> &buf`: executes through a borrow-param field and a KBufOwn param;
    escape law refuses a callee-owned root; the identity-wording bug pin
    (`-> &P` + `return &p.b;` names the field honestly);
  - walls: array field / owning static / array-of-owning still refuse with
    their wording; `p.b = mk();` refuses; bare `p.b` at a contract refuses;
  - wording: retargeted operand messages (once-ness preserved).
  The six phase-10 `err_split_*` cases retarget: five flip to executed
  accepts (new goldens), the `p.b = mk()` leg stays a refusal case.
- `tests/sh/check_sh.py`: end-to-end - owning struct in, field split out
  and consumed, revived, cloned deep, `-> &buf` lend.
- Goldens: pre-existing cases emit UNCHANGED (ZERO M); new cases bless;
  bless audit EMPTY with accept<->golden parity both directions.
- `check_ref.py` 38/0, `check_edit.py --pc` 14, `editk.bin` stays `227f09f8`.
- Harness warm-up: injected BoardWait shows reclaim + clean prompt + next
  sweep starts clean; a sweep launched into a deliberately left ghost editor
  goes 16/16.
- Board: `check_toolchain.py --selfhost` and `check_edit.py --board` all
  legs, one at a time.

## Out of scope

- Arrays-as-fields (law 8, argued); field-keyed poison for anything but
  KBuf terminals.
- Splitting through borrows in new positions (`&p.b` at a contract stays
  the only bare-field lend).
- Table capacity growth (64 shared, the honest "too many owned values"
  error stands; tombstones are never reclaimed and a 3-Buf-field struct
  triples its entries - if a dogfood case needs more, that is a later
  phase's call, not a silent bump).
- `check_telnetd.py`'s count-and-continue exposure (it reboots near the end
  of its own sweep; noted, not fixed).
- Any runtime/DGROW/kernel change.
