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
   legal in exactly two shapes, only at a fresh materialization (the existing
   `chk_litfresh` flag - fresh let-build, `-> T` literal return, whole-place
   literal store):
   - a **`-> buf` call**: `P { n: 1, b: mk() }` - the phase-9 sret destination
     story, per-field;
   - a **bare LIVE owned Buf name**: `P { n: 1, b: q }` - q MOVES into the
     struct (`mv_move(q)`, poison cites the literal line); q was one word, the
     field takes that word.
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
5. **Statics and arrays-of-owning keep their walls.** A `static` whose def
   owns refuses at parse: `"a struct with Buf fields cannot be static: statics
   are program images"` (no image can name a region block). Array fields stay
   parse-refused (arrays never move - `check.c:1087-1091` - so they cannot live
   in a moveable value). Owning structs as ARRAY ELEMENTS are legal (elements
   are places, used through law 3; never whole-copied except via the refused
   clone).
6. **The fallen-off path must not hand out header address 0** (the phase-9
   zero-fill story breaks here: address 0 on the RP2350 is readable flash, so
   a zero-filled field word would answer `len` with a vector-table word and
   blow the copy math - NOT a trap). So at the sret bind site of an OWNING
   struct, after the size bump, the emitter seeds the destination: for every
   owning field (transitively) it bumps a zero-filled 12-byte header and
   stores its address into the field word. A fallen-off `-> P` then hands the
   caller P with `p.b` = the honest null Buf `{0,0,0}` - len 0, index reads
   trap, exactly phase 9's story, and a named return overwrites the seeded
   word as usual. Non-owning structs keep the bare zero-fill (byte-identical).

### Codegen (how the value travels)

- **Literal materialization** (`emit_fields` / `emit_pstore_words`): an owning
  field word comes from - call shape: `emit_bump(12)` destination, run
  `emit_args`+`bl` (the phase-9 sret call with the dest as last word), store
  the destination address at `[base, #off]` (the destination IS the header:
  same shape as `emit_sret_bind`, `emit.c:243-262`); moved-name shape: one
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
  the place form by substituting the existing `emit_src_addr` walk
  (`emit.c:197-225`: root via `var_base`, then `ldr [r0, #off]` chain, no
  final data load) - the result is the header address, which is exactly what
  `var_base` returns for a name. Check side: the NVar-only keys on those arms
  widen to an NDot place whose terminal Sym is `KBuf`; `mv_use`/`region_open`
  keep reading the root.
- **`&p.b` lend**: NBorrow's place law widens to "struct place or KBuf-field
  place"; the emit path is the existing Buf lend (load header address, read
  block word at `#8`, len word at `#0` for the fit tail's dyn path, which
  widens from whole-KBuf-names to KBuf places in the same stroke).
- **Bind-site seeding** (law 6): inside `emit_sret_bind`, when
  `retstruct && def_owns(retstruct)`, after the size bump walk the owning
  field offsets (transitive, nested included), `emit_bump(12)` per field and
  `str` the header address at `[dest, #off]`. Only owning structs pay it.
- **Nothing new in the runtime**: no new builtin, word, or entry. DCUR/DGROW
  stay the only two runtime words; the leak model is phase 9's (headers and
  blocks belong to the materializing region; grown blocks hang off DGROW).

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
  rides); clone refusals (owning struct, array of owning structs) vs owning-
  free struct clone still green; static refusal; array-of-owning element law
  (index-place use green, whole-element literal store green); the FALLEN-OFF
  seed pin: `-> P` that falls off hands `len p.b` == 0 and a trap on `p.b[0]`
  (executed, honest rc); poison-through-field (`use of 'p' after it was moved`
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
