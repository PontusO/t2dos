# Kiln phase 9: returned regions - `-> Buf` means the fn builds a Buf in the caller's region

## Summary

Phase 8 made `T` in `-> T` mean a value for scalars, structs and borrows; `Buf`
stays refused at parse - "cannot return a Buf - Bufs are owned by their region"
(`parse.c:925`, written by phase 8 as the honest placeholder). Phase 9 lifts
exactly that refusal and makes it true: `fn read_line() -> Buf` builds a Buf
during its body and hands it over as an owned value. The region story needs no
new machinery: `DCUR` is ONE global word and a region is just a mark slot
holding a saved `DCUR` (`kiln.h:125-133`, `emit.c:1650-1657`), so the callee is
already bumping in the caller's region - the only thing that ever killed the
payload is the return's `emit_unwind(0)` rewinding `DCUR` below everything the
fn bumped. The rule therefore is: **a `-> Buf` return does not rewind** - the
fn's bumps become part of the caller's region, the caller's region close
releases them, and the header (the triple `{len, cap, block}` the whole Buf
surface reads through) is copied into a caller-bumped destination slot exactly
the way phase 8's sret copies struct words. Region-owning FIELDS (Bufs inside
structs) stay phase 10; nothing about struct blocks changes here.

## Design

### The law (what compiles)

1. **`-> buf` parses** (lowercase type word, the house spelling) as a new
   return kind `RETBuf`. All other parse-side return laws are unchanged
   (`-> &buf` keeps refusing - a borrow return wants a struct; `main -> buf`
   refuses like `main -> struct`: it is the exit code).
2. **A `-> buf` fn must actually return one** - the whole-fn witness law,
   same shape as `-> &T`'s ("this fn returns a Buf - return one"), reported
   only when the body walked clean (house pattern).
3. **`return <buf-name>;`** - the name must resolve to a LIVE owned Buf
   (fn-local `let`-bound Buf, or an owned `buf` param - `KBufOwn`); borrows
   refuse ("cannot return a borrow as a Buf - return an owned name"); arrays
   keep their own laws. A `buf` STATIC refuses (builder-check refuted the
   draft's "statics are out of the model" claim: `parse.c:166-171` gives one
   a live header and a 1024-byte program-lifetime block, and `mv_move` no-ops
   silently for names never `mv_bind`-ed - so the arm needs an EXPLICIT
   `isstatic` guard) with the existing family wording "cannot move 'S': static
   values do not move": the static owns its block forever, a second name for
   it is exactly what poison cannot protect. The source is POISONED on that
   path exactly as a move poisons (`mv_move`, return line as the mover, loop
   stickiness rides along): a Buf never copies, so the return IS a move.
   Spelling note: the canonical token is the lowercase type word - `-> buf`
   (capitalized `Buf` in prose names the type; examples below follow the
   lowercase law).
4. **`return <string-literal>;`** - `return "";` builds the standard fresh
   Buf (the `let b = "" in r;` machinery: bump header + 256 block, copy the
   literal's bytes) at the return point - the bump lands in the caller's
   region by law 6's no-rewind rule. This is the only literal shape; a bare
   name, `clone`-as-expression and every other shape keep their existing
   laws or refuse honestly ("this fn returns a Buf - return a Buf name").
5. **`return f();` forward** - a `-> Buf` call inside another `-> Buf` fn's
   return forwards the destination (phase 8's forward shape), poisoning
   nothing (the inner fn's own returns already poisoned theirs).
6. **The binding law** (where a `-> Buf` call may sit) - exactly the struct
   call's family, one wording ("bind the result first"): legal at a FRESH
   top-level `let b = mk();`, at the `in`-form init (`let b = mk() in r;` -
   `in r` optional, the call law from phase 8 stands), and at a `-> Buf`
   fn's `return`. Refused: bare statement, field/index select, call argument,
   re-binding an existing name, if/while tests. The bound name behaves exactly
   like a literal-bound Buf from that spot: `len`, index, `push`, `reserve`,
   syscall lends through the standard header-read shape, `&`/`&mut` borrow
   laws, `clone`, move-into-owned-param, region close closing the name.
7. **What the value owns** - the returned Buf's header lives in the CALLER's
   region (bumped at the bind site, phase 8's `emit_sret_bind` shape). Its
   block is wherever the fn left it (the caller's region, if the fn built it
   with bumps; the `DGROW` area, if `push`/`reserve`/`clone` relocated it -
   the documented leak model: those blocks already outlive every region by
   law, unchanged). When the caller's region closes, header and region-borne
   block are rewound together - the same lifetime shape as a literal-bound
   Buf. A grown block keeps leaking exactly like a clone's does today.

### Codegen (how the value travels)

- **Bind site**: the phase-8 sret plumbing reused with the RET* key widened:
  `emit_sret_bind` bumps 12 bytes (header) instead of the struct size; the
  destination travels as the last word and parks in the hidden frame slot
  (the `+1 word` frame and the `extra = 4` param shift extend from
  `RETStruct` to `RETStruct || RETBuf` - pre-existing programs keep byte-exact
  frames because no old fn returns a Buf). After the `bl`, the destination
  word is the header address and lands in the let's slot (the slot always
  holds a header address - so every downstream Buf reader - fit tail, push,
  index, len - needs ZERO changes).
- **Callee prologue**: identical park (`[r7, #8]` -> hidden slot,
  `emit.c:1849-1854`).
- **`return name;`**: load the source's header (three words via the name's
  slot), copy to the parked destination; `mv_move` (checker) poisoned the
  source; then **`emit_unwind` is SKIPPED** and the plain tail runs - that
  single omission is the whole "allocate in the caller's region" story. Same
  for literal and forward returns.
- **The no-rewind law and its leak model**: a `-> Buf` return leaves `DCUR`
  where the fn left it - every bump the fn made (its own regions, temporaries,
  the returned Buf's block) stays claimed until the CALLER's innermost region
  closes (or program end hands everything back, the kernel's per-program
  reclaim). Loops inside a `-> Buf` fn still close their own regions
  (fallthrough unwinds are untouched - only the RETURN skips the rewind);
  a bind inside a loop leaks per iteration exactly like a struct sret bind
  does today. Honest wording goes in the fn's emit comment and in the docs.
- **The fallen-off path**: the checker sees no control flow (phase 8's ruling),
  so a RETBuf fn that returns on one branch can still fall off the end. That
  path hands over the destination as bumped - and `emit_bump` ZERO-FILLS
  (`emit.c:145-148`), so the caller receives the honest null Buf `{len 0, cap
  0, block 0}`: `len` says 0, any read/write through `block` traps at once.
  This is the same unreachable-value story phase 8 shipped for structs (zero-
  filled words), and it is memory-safe: no wild address can come out of a
  RETBuf fn. A pin asserts the null-Buf shape from a fallen-off call.
- **Nothing new in the runtime**: no new builtin, no new entry, no new word.
  `DCUR`/`DGROW` stay the only two runtime words.

### What the existing paths must keep doing

- Every pre-phase program emits byte-identically: the frame `+1` and param
  shift key on the return kind, the no-rewind exists only at RETBuf returns,
  `emit_sret_bind` behaves identically for `RETStruct` (bump size parameterized).
- `emit_unwind` at fallthrough, at `break/continue`, at region exits: all
  unchanged (only NRet in RETBuf fns changes).
- `check_ref` 38/0 and the frozen surfaces (kernel, cc, edit.c) untouched.

## Testing

- `tests/kiln/check_kiln.py`: parse law (`-> buf` now accepted where it
  refused - that case's `## error` header moves with the law; `-> &buf` still
  refuses; `main -> Buf` refuses), whole-fn witness law, return law (named
  move + poison + use-after-return-move cites the return line, literal build,
  forward, borrows/statics/arrays/scalars refuse), the bind-first family at
  every position, and the consumption pins: bound Buf survives and behaves
  (len/index/push/print), `reserve` after return, a grown Buf returned (block
  via DGROW still consistent), the leak-model pin (call a `-> Buf` factory in
  a loop, then prove the caller's region close returns the space: bump-and-
  fit checks after close, like the existing reuse pins).
- `tests/sh/check_sh.py`: the end-to-end trio (factory consumed field-wise;
  factory that pushes until growth; poison across a returned move).
- Goldens: every pre-existing case and golden `.s` emits UNCHANGED - the
  goldens do NOT move this phase (same law as phase 8; a pin that forces a
  move is a wider-than-spec path: STOP and report).
- `check_ref.py` 38/0, `check_edit.py --pc` 14/14, `editk.bin` stays
  `227f09f8...` (the port needs no returned Buf; if the close-out finds an
  honest use, it is a separate decision, not this spec).
- Board: `check_toolchain.py --selfhost` (kiln rebuilds byte-identical) and
  `check_edit.py --board` all legs.

## Out of scope

- **Region-owning fields** - Bufs (or arrays) inside structs: phase 10, the
  move-only value-semantics surgery. `struct` definitions keep refusing `buf`
  fields (`parse.c:367`) untouched by this phase.
- `-> Buf` on `main`; `-> &buf` borrows; returning arrays.
- Any DGROW/reclaim change (no-free stays; the kernel's exit reclaim is the
  backstop) and any second runtime word.
- Multi-value returns; `Buf` in literal word positions (no struct Buf fields
  exist to fill).
