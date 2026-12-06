# Kiln phase 7 design — aggregates: nested structs and arrays of structs (value semantics)

Revised after the builder check: it refuted two mechanism sketches (the NArrNew
`s` stamp — `parse_let` overwrites `s` with the region name; the "byte/int-only"
`val` marker — it is live sizing math at check.c:1142 and emit.c:186), deleted a
phantom change (`emit_bounds` already counts elements), caught the parse gaps
for `a[i].x` / `&place` / chained stores, and named nested-literal CONSTRUCTION
as the semantic requirement — execution then showed the PARSE needed no change
(Task 1's parse step was a NO-OP: bare literals already parsed at argument
positions), so the CHECK/EMIT recursion was the real work.
Those rulings are folded below; the rest of its site audit verified true.

## Purpose

Take up `0k`'s "deliberately later" line: grow the struct/array type model so a
struct field can BE another struct, and an array can hold structs. Owner's
decision up front, binding: **value semantics only** — a struct stays a byte
range inside its owner's allocation, copied by words. A struct field NEVER owns
region memory: `buf`/array/string fields are refused with a diagnostic that
says why. Arrays of structs are contiguous fixed-size elements; a struct's
size is the sum of its field sizes. The `edit.kiln` dogfood retune (phase 6's
region-`let` renames, now expressible) rides as the tail task.

Chosen from three build approaches (A generalize the byte-range model, B a
parallel wide-struct path, C nested-only-now); the owner picked **A**: one
representation with richer numbers, no duplicated rules.

Syntax ground truth (the builder check pinned it): literals are
`Name { v1, v2 }`, with the ` in r` region suffix only where a `let` binds a
fresh value; whole-NAME rebind `p = P { 3, 4 } in r;` is legal today and stays
exactly as today. `clone` refuses non-name operands at parser AND checker —
the Non-goal below holds.

## Non-goals (on record)

- **Region-owning fields** (`buf b;` or array-typed members): an ownership
  phase, refused here with its own diagnostic.
- **Binding a name to a sub-place**: `let p = r.inner;`, `let p = a[0];` are
  REFUSED with wording pointing at fields and `&` (NOT at `clone` —
  `clone <place>` does not exist; the refusal wording must not promise it).
- **Packing**: layout is word-granular. A `byte` field keeps occupying a full
  word exactly as today — sizes stay multiples of 4, copy loops stay word-wise,
  every existing struct's layout is unchanged by construction.
- **`clone <place>`** (`clone a[i] in r`, `clone r.inner in r`): considered,
  deferred; covered by literal place-stores and field copies.
- Whole-NAME store: exists today (`p = P { ... } in r;`), untouched. The NEW
  shape is whole-PLACE stores (fields, elements) from a **bare** literal with
  no `in` — there is no name to bind, the value is written into the place.

## Semantics

1. **Field types.** A struct field's type is `int`, `byte`, or the name of an
   ALREADY-DEFINED struct (definition-order, like statics; resolved with the
   existing `def_find`). `buf`/array types and not-yet-defined struct names
   get one message: a struct field holds values - int, byte or an
   already-defined struct.
2. **Layout.** Field offsets and struct size are byte numbers computed once at
   definition time: a scalar field is 4 bytes at the running offset; a nested
   field is its struct's size; `SDef.size` is the sum. For every struct legal
   today these numbers equal the hardcoded `4 * index` / `4 * nfields` — this
   identity IS the byte-identity argument. (Field Sym `off` is dead today —
   stamped at parse.c:364, read by nothing; `field_index` counts positions —
   so remeaning it as byte offset is safe. NDot's `Node.sym` is likewise free.)
3. **Field paths.** A field access is legal off a struct NAME (today), off
   another field access (`r.inner.x`), or off an index of a struct array
   (`a[i].x`). Every path resolves to (root symbol, byte offset): region
   checks and `mv_use` run on the ROOT name; reads/stores address
   `[base, #offset]`. A path ending in a nested field or a struct element is a
   PLACE of struct type: further dots, whole-place literal store (4), or `&`
   borrow (7); in any scalar position (arithmetic, `let` value, `put_int`,
   call arg by value) it is refused - this is a struct, take a field of it.
4. **Whole-place stores.** `r.inner = P { 3, 4 };` and `a[i] = P { 3, 4 };`
   (bare literal, no `in`): literal arity/type rules as for `let`, `sdef`
   identity required, word copy into the place. Scalar field/element stores
   (`r.inner.x = 5;`) chain through today's store arm.
5. **Struct arrays and the element-size model.** `let a = [P; 8] in r;`.
   NArrNew's `val` generalizes from {1,4} to the **element byte size** — byte
   arrays 1, int arrays 4, struct arrays `d->size` — stamped at parse; the
   element type name rides NArrNew **`s2`** (`s` stays the region name:
   `parse_let` :655-659 stamps `s` after the literal, so `s` is unusable; `s2`
   is free on NArrNew). The binding symbol gets `kind = KArrStruct (11)` and
   `sdef` at the let-stamp site. `size` stays the ELEMENT COUNT (`len`,
   bounds); byte size is always `size * val`, never stored — which is exactly
   how the pool fit (check.c:1141-1142 let, :1164 array-clone) and the region
   alloc (emit.c:186) already compute, so those sites need NO struct case.
   Element type must be an already-defined struct.
6. **Element `a[i]`** of a struct array is a struct place: same rules as a
   nested field (dots, place store, borrow; refused as scalar and as `let`
   value). `len` counts elements; bounds checks stay element-count.
7. **Borrows of places.** `&r.inner`, `&r.inner.x`, `&a[i]` at `&` params:
   the TRef arm grows past the bare TId to a postfix place chain; the NBorrow
   resolver, call-arg fit, and borrow emit gain a place case (base + offset;
   `var_base` for the root). `sdef` identity as today; the immutability rule
   already reads `ismut` off the resolved base Sym and is reused unchanged.
   Scalars: `&r.x` at a *scalar* reference stays what it is today (refused —
   no scalar-address surface this phase).
8. **Statics, params, returns**: unchanged in kind. Nested-struct statics size
   through `SDef.size`; struct params size through `SDef.size` (both replace
   the old product with its own value — byte-identical).
9. **Moves.** Unchanged law: names move, arrays never do, a struct array is an
   array (`err_arrmove`'s law already covers it). The mv table only knows
   ROOT names — a path never binds, mourns, or revives an entry.
10. **Nested literals.** A literal with nested struct fields takes nested
    BARE literals as those field values: `Outer { Inner { 1, 2 }, 5 } in r`.
    Arity per `nfields` as today; a struct-typed field wants a literal of its
    exact `sdef` (today's "struct field wants an int" refusal grows to
    "struct field wants a value of this type" wording for the struct case);
    a scalar field keeps today's rule verbatim. Construction without a
    literal stays legal too: zeroed statics + place/field stores.
11. **Existing element kinds**: `byte`/`int` array behavior is untouched; the
    `KArrByte`/`KArrInt` kind switches gain a `KArrStruct` case wherever an
    element size or place rule is read.

## Mechanism

Parser (`src/kiln/parse.c`):
- Struct-definition loop (:352-369): a TId field type resolving through
  `def_find` (:211-style global lookup — reuse, do not add `sdef_find`);
  everything else refuses with Semantics 1's one message. Stamp each field
  Sym: `kind` (scalar today; `KStruct` + `sdef` nested), `off` = running BYTE
  offset, `size` = field bytes; set `d->size` at the closing brace.
- Array literal `[` (:399-415): a defined-struct TId as element type; stamp
  `nd->val = d->size` and `nd->s2 =` name. The refusal (:401-403) grows its
  message. `parse_let`'s stamp (:676-678): `v->s2 ?` → `kind = KArrStruct`,
  `s->sdef = def_find(v->s2)`; byte/int cases unchanged.
- Postfix chains: today dots are parsed in `parse_primary` (:490-498) and `[`
  in `parse_un` (:538-547) AFTER dots, so `a[i].x` fails to parse. Restructure
  so a postfix position keeps accepting `[` and `.` until neither follows
  (one loop; same node kinds, same order of consumption).
- TRef arm (:388-396): `&` takes a postfix PLACE chain, not a bare TId (emit
  and the NBorrow checker still receive what they recognize today for names;
  the new shapes are new to them, next bullet families).
- Literals at call/let/store positions: inside a literal's argument list (and
  as a place-store RHS), a TId naming a defined struct followed by `{` parses
  a nested BARE literal (no `in`). Execution showed the PARSE already handled
  this — bare nested literals parsed at argument positions too, not only at
  binding positions — so the parser needed no change here; the CHECK/EMIT
  recursion over the literal is the work (Mechanism check/emit bullets).
- Statics sizing (:176-177) and struct params (:863/:896): `d->size`.

Checker (`src/kiln/check.c`):
- `NDot` (:885-900): base kinds grow to NVar (as today) | NDot | NIndex over
  `KArrStruct`; resolve the field through the base's `sdef`, stamp
  `nd->sym` = field Sym (offset reads `sym->off`; `nd->val = i` index stamp
  stays for the store arm's reuse if the plan wants it, but emit reads the
  Sym). Result type: field's type (scalar today; struct kind + `sdef` when
  nested). Region + `mv_use` run on the ROOT symbol of the path (walk to the
  base NVar; check.c-internal helper is fine).
- `NIndex` (:1089-1108): `KArrStruct` joins the base kinds (:1099-1101); the
  result is a struct place (kind + `sdef` from the array symbol).
- Scalar-place refusal: a struct-typed place reaching a scalar consumer
  (arithmetic, comparison, `put_int`/call arg-by-value, `let` value) reports
  Semantics 3's message; the `let`-value wording points at fields and `&`.
- Store arm (:930-968): root resolution walks NDot/NIndex chains (today
  :932/:938 require the store base to be a bare NVar — hence `p.x.y = 6`
  today misreports `no such name`); the second field stamp (:950) generalizes
  to the chain; :953's scalar-value rule grows: struct-typed place + matching
  bare NStructNew = whole-place store (arity/`sdef` via `check_struct_lit`),
  anything else keeps today's refusal.
- `check_struct_lit` (:642-): arity unchanged; :654-656 grows per Semantics
  10 (struct-typed field wants a nested literal of its `sdef`, checked
  recursively; scalar fields keep today's `KScalar` rule verbatim).
- Borrows: NBorrow arm (:849-864) resolves place chains (today: bare name);
  arg fit (:427-533) takes the place's `sdef` for `KStructB` params; `ismut`
  already reads off the base Sym — reuse.
- Sizes/limits: :1136 `sym->size = d->size`; the element-size sites
  (`len` :1206-1218, borrow `lim` :380-386, syscall lend check side) gain the
  `KArrStruct` case reading `sdef->size`; pool fits (:1141-1142 let, :1164
  clone) and `expr_kind`'s NArrNew case (:562) work through `val`/`s2` per
  Semantics 5 (the `val == 1 ? KArrByte : KArrInt` choice grows its struct
  case keyed on `s2`).

Emitter (`src/kiln/emit.c`):
- Field addressing: store (:236) and load (:537) read the byte offset off the
  stamped field Sym — emitted strings TEXTUALLY identical for old structs
  (`4*i` formats the same through the same `ol1 "%d"`/`[rN,#imm]` form; the
  goldens are the proof).
- Index scaling: load path (:539 arm, scaling at :560) and store path (:271)
  multiply the index by the element byte size (`val`/`sdef->size`); the NStr
  byte fallback (:567) is untouched. `emit_bounds` (:266/:1284) is
  element-count and needs NO change (builder-check correction).
- Allocs: literal alloc :184 (`d->size`); :186 works unchanged via `val`;
  struct-literal emit :529 (`d->size`); clone `sz` (:400-401) struct-array
  case = `size * val`; syscall lend (:1221) `lim * 4` → `lim * esize` with
  the struct case.
- `emit_fields` (:159-173): per-field BYTE size (not `off + 4`), and a
  struct-typed field's nested literal emits its words at `[base, #off]`
  (recursive literal build — the same words-into-memory story).
- Whole-place stores: the field-store (:231-237) and index-store (:433
  dispatch, emit_ixstore) paths gain the struct-value case — copy the
  literal's `d->size` bytes into the place (word loop, as clone).
- NBorrow emit (:521-524): place = `var_base` + byte offset (addw form).
- `KArrStruct` joins every kind switch that lists `KArrByte`/`KArrInt`
  (audit list from the builder check: check.c :231 :273 :609 :842 :855 :873
  :982 :1161; emit.c :412 :556-562 — each judged, not blind-added: a switch
  that is a refusal-list says NO to struct arrays with the right words).

`src/kiln/kiln.h`: `KArrStruct 11`; `struct SDef` gains `int size;`. cc
subset (kiln.h:8-11) binds all new C — no switch/static/goto/float.
`prelude.kiln` untouched.

## Byte-identity

Old programs: field offsets `4*i`, struct sizes `4*nfields`, element scaling
`val` 1/4 — every computed value equals the replaced constant, every emitted
string is textually unchanged; no pre-existing program reaches a
`KArrStruct` case or a struct-place refusal. `root/bin/editk.bin` keeps
sha256 prefix `227f09f8`; existing `tests/kiln/golden/*.s` unmoved
(`--bless` diff additions-only); `check_ref` stays 38/0 (cc untouched);
`src/kernel/**`, `src/compiler/**`, `src/userland/edit.c` frozen;
`src/kiln/**` changed makes `--selfhost` SEVEN IDENTICAL mandatory at
integration, board legs owner-gated as always.

## Tests

New `tests/kiln/*.kiln` (goldens via `--bless`; refuse-cases pin expect-
substrings), minimum inventory:

- `nested_read` / `nested_write`: 2-level struct with a nested LITERAL
  (`Outer { Inner { 1, 2 }, 5 } in r`), scalar field read/store, printed.
- `nested_deep`: 3-level chain incl. a chained store `r.inner.x = 6;`; a path
  into a CLOSED region still refuses (root-based checks).
- `nested_static`: file-scope static of a nested struct, field-writable.
- `nested_param`: `&r.inner` at a `KStructB` param; immutability from root.
- `nested_place_store`: `r.inner = Inner { 7, 8 };` then print fields.
- `arrstruct_basic`: `let a = [P; 4] in r;`, element field read/write, `len`.
- `arrstruct_store`: `a[i] = P { 3, 4 };`.
- `arrstruct_place`: `&a[i]` at a borrow param.
- `arrstruct_clone`: clone of a struct array; printed copied values.
- Bounds pin under qemu: out-of-range index on a struct array.
- Refusals: `err_fieldkind` (buf/array field), `err_fieldfwd`
  (not-yet-defined field type), `err_arrstructfwd` (same for elements),
  `err_elemlet` (`let p = a[0];` — wording points at fields/`&`, never
  promises `clone`), `err_structscalar` (place in arithmetic),
  `err_litfield` (scalar field given a literal / struct field given a
  scalar / wrong-sdef nested literal), `err_sdefmismatch` (place-store
  literal type ≠ place type).
- Tail task: `edit.kiln` dogfood retune (phase-6 region renames); parity as
  in phase 5: C `edit.bin` and `editk.bin` goldens byte-equal, `--kiln`
  byte-equal, board legs at integration.

Suite 143 → +goldened cases; refuses on top. Hygiene at head: `check_kiln
--pc`, `check_edit --pc/--kiln`, `make check`, `check_ref`, `san_kiln.sh`,
`soup_kiln.py` fresh seed (20261205/07/08/10/11 burned), goldens audit
additions-only over the phase base.

## Deliberate asymmetries / watch-list

- `clone <place>` deferred (Non-goals); refusal wording must not promise it.
- `&scalar-field` not extended: struct places only.
- The mv table never learns about places — root names only (Semantics 9).
- Phase-6 deferred minors (lookup-loop duplication, alias silent-0, dead
  snapshot walk, `mvesc` asymmetry) stay parked for the roll-up candidate.
- Today `p.x.y = 6` misreports `no such name` (store arm :938); the chain
  fix (:930-968) makes it a real store — pin that its refusal siblings
  (`err_*` store cases) keep their exact wording.
