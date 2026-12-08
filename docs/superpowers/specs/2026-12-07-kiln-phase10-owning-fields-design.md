# Kiln phase 10: owning fields - a Buf inside a struct is a word the struct moves with

## Summary

Phase 9 made `-> buf` real: a fn builds a Buf in the caller's region and hands
the header over. Phase 10 lets a **struct own Bufs**: `struct Line { int n; buf b; }`
parses, and a Buf field is exactly one word - **the header address** - the same
slot shape every Buf reader already goes through (`var_base` is one load, then
`[r1]/[r1,#4]/[r1,#8]`, kiln.h + `emit.c:119-123`; a `buf` param's word is
already the header address, `emit.c:299-302`). The struct owns that header (and
through it the block), the **struct moves and the field rides** - whole-name
moves, returns and assigns stay the phase-8 machinery they already are, because
poison is what keeps a header unique, not the copy shape - and the only ways to
fill the field are the fresh producers: a `mk()` `-> buf` call at a literal
(check-time `chk_litfresh` already gates exactly that position) or a **moved**
live Buf name. Field-splitting moves (`own(p.b)`, `let z = p.b;`) stay out: the
mv table roots are names, and "the struct moves, not the field" is the law that
keeps them so. Arrays-as-fields, struct clone with owning fields, and owning
statics refuse honestly. This is the region-owning-fields story HANDOVER `0u.`
deferred; nothing about DGROW, the runtime words, or the kernel changes.

## Design

### The law (what compiles)

1. **`buf` parses as a field type** (`parse.c:364-367` lifts `buf` out of the
   refusal - the message stays for everything else, e.g. `byte[4]` fields). The
   field Sym is `KBuf`, **size 4** (the header-address word; the triple itself
   is NOT embedded - embedding would break every one-load `var_base` consumer
   and gain nothing). Struct size math is unchanged (`off += 4`); a new helper
   `def_owns(d)` answers "does this struct own a Buf", transitively through
   nested struct fields (a struct-array's element def included).
2. **Filling the field at a literal.** A literal word at an owning field is
   legal in exactly two shapes (the builder-check corrected the draft's claim
   that the whole-place store is an existing fresh position: `chk_litfresh`
   is set ONLY at the fresh let-build and the `-> T` literal return):
   - a **`-> buf` call**: `P { 1, mk() }` (fields are positional) - the phase-9 sret destination
     story, per-field - legal ONLY at the two `chk_litfresh` materializations
     (fresh let, literal return): store positions have no call arm, by law
     not by accident;
   - a **bare LIVE owned Buf name**: `P { 1, q }` - q MOVES into the
     struct (`mv_move(q)`, poison cites the literal line); q was one word, the
     field takes that word. The moved-name shape ALSO fills a whole-name
     rebind or whole-place literal store (`s = P { 1, q };`) - the word
     rides `emit_pstore_words` like any word field; the refilled old header
     and block leak, the documented model.
   Anything else at an owning field - a scalar, a string literal, a borrow
   (`&q`), a struct name, a moved-from name - refuses once:
   `"this field owns a Buf - its word is a fresh call or a moved Buf name"`.
   And the field-splitting refusals (one family, same wording):
   `"a struct owns its Buf fields - the struct moves, not the field"` at
   `let z = p.b;`, at `p.b` as an owned-param argument, at `return p.b;`, and
   at `clone p.b` (which today cannot even check, `check.c:1118-1119`).
   Borrowing a field is NOT splitting: `&p.b` is legal wherever `&b` is (see
   law 4).
3. **Using the field.** A live struct with a Buf field answers, through the
   place, everything a live Buf name answers: `len p.b`, `p.b[i]` read and
   write, `push p.b, c`, `reserve p.b, n`, `clear p.b`, and `&p.b` at a
   syscall/borrow position (bytes lend through the field's header; `&p.b` is a
   lend, not a move). Each such use is `mv_use` on the ROOT (the law NDot
   already follows, `check.c:1156` - "the region and move rules read the
   root"). Region law: the name's region closes the name, fields included
   (`region_open` unchanged).
4. **Moving the struct is all moving there is.** Whole-name moves (`let q = p;`,
   `q = p;`, owned-param argument, `-> P` named return + poison) are the
   existing machinery UNCHANGED - the slot/block word travels, the field word
   travels inside the block, and poison leaves exactly one live owner, which is
   what already makes phase-8's word-copies of struct blocks safe. `clone` of a
   struct with `def_owns` refuses:
   `"no clone of a struct that owns Bufs - move it"` (a word-copy would name
   one header from two live blocks, and poison does not cover clone); likewise
   `clone` of an array whose element type owns.
5. **Statics and arrays keep their walls.** A `static` whose def owns refuses
   at parse: `"a struct with Buf fields cannot be static: statics are program
   images"` (no image can name a region block; the `.Ldata` builder itself is
   a generic zero-span and needs no change). Array fields stay parse-refused
   (arrays never move - `check.c:1087-1091` - so they cannot live in a
   moveable value). And an OWNING struct as an ARRAY ELEMENT refuses
   (`P[10]` with `P` owning): the builder-check proved nothing can legally
   fill an element - whole-element stores carry no call arm and field stores
   carry no Buf arm - so the honest wording is
   `"a struct that owns Bufs does not live in an array yet: nothing fills its
   elements"`. Arrays of non-owning structs are untouched.
6. **The fallen-off path must not hand out header address 0** (the phase-9
   zero-fill story breaks here: address 0 on the RP2350 is readable flash, so
   a zero-filled field word would answer `len` with a vector-table word and
   blow the copy math - NOT a trap). And the bind site is NOT the only place
   an owning def is born zero-filled (builder-check): the fresh struct-literal
   bump, and a nested `-> G` call whose destination is a slot INSIDE the outer
   block (`let v = P { mk2(), 1 };` for `P { G g; int n; }` with `G` owning and `mk2` falling off),
   carry the same violation. So the emitter seeds - for every owning field
   transitively, bump a zero-filled 12-byte header (which claims 16: the pool
   bumps on an 8-byte quantum) and store its address into the field word - at
   EVERY zero-fill materialization of an owning def: the sret bind
   destination, the fresh-literal bump at BOTH of its emit sites (the bind
   path's `emit_alloc` bump and the separate `NStructNew` bump a struct
   literal rides at a call-argument position - the close-out review's fifth
   site), a whole-place literal store into an owning place, and BEFORE the
   `bl` of every literal-nested sret call arm (before, so a normal return
   overwrites the seed and a fallen-off one leaves it). A fallen-off `-> P` then hands `p.b` = the honest null Buf
   `{0,0,0}` - len 0, index reads trap, exactly phase 9's story. Only owning
   defs pay; non-owning structs keep the bare zero-fill (byte-identical).

### Codegen (how the value travels)

- **Literal materialization** (`emit_fields` / `emit_pstore_words`): an owning
  field word comes from - call shape (order corrected by the builder check:
  `emit_args` clobbers r0, so the args run BEFORE the destination bump): run
  `emit_args`, then `emit_bump(12)` for the destination, push it and `bl` (the
  phase-9 sret call with the dest as last word), reload the destination from
  `[sp]` and store its address at `[base, #off]` (the destination IS the
  header: same order and shape as `emit_sret_bind`, `emit.c:243-262`); moved-name shape: one
  load + one store (the name's slot word is the header address). The two-phase
  push-then-pop discipline holds: the bump/`bl` clobber r0-r3 but never the
  stack, which is the whole point of pushing first (phase-8 lesson, quoted at
  `emit_sret_bind`).
- **`chk_litfresh` hole fix (mandatory, phase 9 review flagged it)**:
  `check.c:881-884` must key on `sret_call(...)->ret` - `RETStruct` fills a
  struct field's `fd`, `RETBuf` fills an OWNING field - so a `-> buf` call at
  a non-owning field speaks the honest field-kind wording instead of the
  incidental "wants a value of type", and a struct call at an owning field
  refuses cleanly; the double-report path (`bind_first` at 883 plus 887) is
  resolved in the same arm. Its emit twin `emit.c:388` is RETBuf-BLIND today
  (`g` is used without checking `g->ret`) - it must branch on `g->ret`:
  `RETBuf` at an owning field takes the new store-address arm (never a 12-byte
  write at a 4-byte slot), `RETStruct` keeps the write-into-slot arm.
- **Field use**: every mutator/reader that today starts from `var_base(1,
  nd->sym)` (push, clear, reserve, index, len, the fit tail's dyn path) gains
  the place form via a header-address helper: the `emit_src_addr` walk alone
  is ONE LOAD SHORT for this job (the builder-check: for an NDot terminal it
  deliberately omits the final load - it answers `&field`, and the header
  ADDRESS is the field word's CONTENTS), so the helper is the walk PLUS the
  final `ldr`, yielding exactly what `var_base` returns for a name. Handing
  a field Sym to `var_addr`'s local fallback instead would silently read a
  wrong frame slot (`emit.c:113`) - never do that. Parse side: `push`,
  `clear`, `len`, `reserve` and the push-index forms resolve their operand
  Sym AT PARSE and refuse to parse a place (`parse.c:495-525, 799-825`) -
  the grammar widens to an NDot chain operand. Check side: the NVar-only
  keys on those arms widen to an NDot place whose terminal Sym is `KBuf`
  (and `expr_kind` must STAMP `KBuf` for an NDot over a KBuf field - today
  it answers KScalar, so `let x = p.b;` compiles as a silent int leak of the
  header word; the split-refusals and "one mistake speaks once" depend on
  the stamp). `mv_use`/`region_open` keep reading the root.
- **`&p.b` lend**: NBorrow's place law widens to "struct place or KBuf-field
  place", and at a KBuf terminal the borrow LOADS the field word to lend the
  HEADER address (the existing header/bytes keying walks the root's kind plus
  a skipped load, `emit.c:900-919` - for a KBuf field that shape would lend
  `&field` where the callee/syscall expects the header: wrong, not loud). The
  fit tail's dyn-len path widens from whole-KBuf names to KBuf places in the
  same stroke. A BARE `p.b` at a builtin's B/S contract position or a marked
  argument (`emit_args`, `emit.c:1060-1063`) REFUSES - "a field lends through
  a borrow: &p.b" - the marked-name machinery stays name-keyed.
- **Bind-site seeding** (law 6): inside `emit_sret_bind`, when
  `retstruct && def_owns(retstruct)`, after the size bump walk the owning
  field offsets (transitive, nested included), `emit_bump(12)` per field and
  `str` the header address at `[dest, #off]`. Only owning structs pay it.
- **Nothing new in the runtime**: no new builtin, word, or entry. DCUR/DGROW
  stay the only two runtime words; the leak model is phase 9's (headers and
  blocks belong to the materializing region; grown blocks hang off DGROW).
  For an OWNING factory the model, measured by the executed pin
  `tests/kiln/ownleak.kiln`: **312 bytes per `let p = mkp()` bind** in the
  caller's region = 8 (bind destination) + 16 (the seed bump: 12 requested on
  the 8-byte quantum) + 16 (the fresh call's field-header bump) + 272 (the
  `-> buf` literal return's header 16 + block 256, phase 9's number); 400
  turns leak exactly 124800 and **the region close reclaims it in full** -
  proven by a 1040000-byte bump fitting afterwards (124800 + 1040000 >
  1048576 without the reclaim) and by the line being linear (100 turns leave
  1017376).

### What the existing paths must keep doing

- Every pre-phase program emits byte-identically: no pre-existing struct owns
  anything (`buf` fields did not parse), so `def_owns` is false everywhere,
  seeding never runs, and the widened arms are new-shape-only. Goldens do NOT
  move (phase-8/9 law; a pin that forces a move = wider-than-spec: STOP).
- Non-owning struct literal/return/clone/param paths emit unchanged (the
  `off += 4` arms, `emit_wcopy`, `emit_pstore_words` word counts).
- `check_ref` 38/0; frozen surfaces (kernel, cc, edit.c) untouched.

## Testing

- `tests/kiln/check_kiln.py`: parse law (`buf` field accepted; `byte[4]` field
  still refuses; nested `def_owns` transitively owned is "owning"); literal
  law (fresh `mk()` field; moved-name field with poison citing the literal
  line; scalar/string/borrow/name-of-wrong-kind/moved-name refuse once with
  the exact wording; the `chk_litfresh` hole pins: `mk()` at a SCALAR field and
  at a struct-typed field both speak field-kind truth once, and a struct call
  at an OWNING field refuses once); split-field refusals (let/param/return/
  clone of `p.b`); use law (len/index r+w/push/reserve/clear/`&p.b` lend
  executed through a field, values right at each step, through a MOVED-to name
  too); move law (whole-struct `let q = p;`, `q = p;`, owned-param, `-> P`
  named return + poison, and consumption of `q.b` after each - the field
  rides); clone refusal (owning struct) vs owning-free struct clone still
  green; static refusal; the array refusal (owning element refuses with its
  wording, array of non-owning elements untouched); a bare `p.b` at a
  contract/marked-arg position refuses ("a field lends through a borrow:
  &p.b"); the FALLEN-OFF seed pin: `-> P` that falls off hands `len p.b` == 0
  and a trap on `p.b[0]` (executed, honest rc), AND the nested seed pin
  (`let v = P { mk2(), 1 };` with `mk2` falling off: `v.g.b` is the null Buf
  too, executed); poison-through-field (`use of 'p' after it was moved`
  at `p.b` reads after `p` moved).
- `tests/sh/check_sh.py`: end-to-end program (struct that owns a line Buf:
  factory fills it, shell prints field-wise, pushes grow it, syscall lends
  `&p.b`).
- Goldens: pre-existing cases emit UNCHANGED (ZERO M); new cases bless.
- `check_ref.py` 38/0, `check_edit.py --pc` 14, `editk.bin` stays `227f09f8`
  (no invented use).
- Board: `check_toolchain.py --selfhost` and `check_edit.py --board` all legs;
  bless audit EMPTY over every accept case (phase-9 lesson: a case without a
  golden silently does not pin).

## Out of scope

- **Field-splitting moves** (`let z = p.b;`, `own(p.b)`, `return p.b;`) and any
  per-field mv state - if ever, a later phase with a place-keyed move table.
- Arrays as fields (arrays never move); clone-deep of owning structs; statics
  that own.
- `-> &buf` borrows (unchanged), multi-field niceties beyond the law above,
  map/iterator sugar.
- Any runtime/DGROW/kernel change.
