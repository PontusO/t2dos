# Kiln phase 3: structs and move semantics

Delta spec over `2026-11-30-kiln-language-design.md` (sections 4-5), following
phase 2 (`2026-11-30-kiln-phase2-memory-design.md`). Parent-spec decisions are
not relitigated here; phase boundaries and rulings from the phase 2 ledger
apply unless this doc changes them (the changes are named in "Changed phase 2
rulings"; two of them need owner sign-off, see there).

## Why

The language's deal is "no silent copies of owning values". Phase 2 refused
moves outright; phase 3 makes them real, and adds structs so programs can
group scalars and pass them around as owned records. Milestone (parent spec
section 8): a multi-struct program that the checker rejects on double use.

## Goals (v1)

- Struct declarations at top level with named scalar fields; struct literals,
  field read/store, owned and borrowed struct parameters.
- Moves: `let q = p;`, `p = q;` and call arguments move owned compounds
  (`Buf`, structs). Using a moved name is a compile error that names the
  value and the line it moved on. Re-owning (`b = <new value>;`) revives it.
- Move analysis is branch-sensitive (`if`/`else` paths tracked; a name
  moved on any path reaching the join is moved after it) and conservative
  at loops (a name moved in a loop body is invalid after the loop unless
  the body re-owns it unconditionally at top level - see Checker).
- `clone x in r;` deep-copies a `Buf`, struct or array into the named region
  and yields a fresh owned value. The only copy that exists.
- Milestone: `tests/kiln/shapes.kiln` (multi-struct, runs) and its
  double-use sibling rejected (`err_shapesdouble.kiln`).

## Non-goals (v1, per parent spec unless noted)

- No compounds inside arrays or struct fields (fields and array elements are
  `int`/`byte` only). No nested structs. No whole-array moves or array types
  in parameters - arrays are borrowed or cloned, never owned by name.
  (Phase 2's "arrays do not move yet (next phase)" wording becomes a
  permanent, clone-pointing message: one phase-2 promise quietly retired.)
- No user destructors or drop glue. A move is a check-pass name fact; no
  runtime invalidation, no runtime copy, emitted code for moves is nothing.
- No moves through returns (escape rule already forbids returning compounds),
  no `move` keyword (moves are implicit, as the parent spec pins).
- Structs: fields are 4-byte slots (a `byte` field occupies an `int` slot,
  consistent with the phase-2 `byte` static ruling; revisit in a later phase).

## Statics rule

Statics never move and never invalidate: the escape rule already forbids
storing a compound into one, and `&log` keeps working. A bare static name is
not a use-after-move candidate; assigning to a static compound remains the
phase-2 error. A static name at an *owned* parameter is therefore refused
(it would be a second live owner of one block): `cannot move 'log': static
values do not move`. Struct-typed statics are not in this phase: static and
parameter type positions accept `int`, `byte` and `buf` as in phase 2; a
struct word there is an error naming the word.

## Language surface

    struct Point { int x; int y; }        # top level, after statics' grammar
                                          # slot; fields scalar-only; names
                                          # scoped to the struct

    let p = Point { 3, 4 } in r;          # positional, declaration order;
                                          # 'in' must name the innermost
                                          # region (the array/buf rule)
    p.x = p.x + 1;                        # field read/store; p.x is an int
    let q = p;                            # MOVE: p invalid from here
    draw(p);                              # argument to an owned parameter
                                          # moves it
    let keep = clone p in r;              # deep copy, fresh owned value
    send(&p);                             # borrows never move; unchanged
    let a2 = clone a in r;                # array clone binds a NEW array
                                          # name (static length from the
                                          # source); arrays are still never
                                          # moved or assigned: clone or
                                          # borrow only
    draw(Point { 1, 2 });                 # anonymous compound values are
                                          # legal at argument position;
                                          # only names carry move facts

    fn draw(p Point) -> int { ... }       # owned parameter: caller moved it
                                          # in; callee's own name table
    fn peak(&Point p) -> int { return p.x; }  # borrowed struct parameter
    fn grow(b buf) -> int { ... }         # owned Buf parameter (new: phase 2
                                          # refused compounds as values)
    fn probe(&b) -> int { ... }           # phase 2 Buf-borrow spellings stay

Parameter shapes after the change (the parser reads two identifiers where
phase 2 read `int n`, and `&`/`&mut` prefixes as before):

- `n`, `int n` - scalar (unchanged; `int` stays decorative for scalars).
- `&b`, `&mut b` - borrow a Buf (phase 2 spellings, unchanged).
- `buf b` - own a Buf (the caller moved it in).
- `Point p` - own a struct. `&Point p`, `&mut Point p` - borrow it. After
  `&`/`&mut`, two identifiers mean `&Type name`; one means the phase 2 Buf
  form. A type word that is neither `Buf` (as `buf`) nor a declared struct
  is a parse error naming the word.

`clone` is an allocation form like `buf in r` and `[byte; n] in r`: it takes
an owned, live (not moved) compound name - `Buf`, struct or array - and must
name the innermost open region. Clone of a borrow or a moved name is an
error. Cloning across functions is cloning the callee's view - it always
copies to the named region afresh.

Structs are declare-before-use: the parser resolves a type word against the
structs seen so far in source order (`no such struct X` otherwise), so
structs interleave freely with `fn`s at top level but must precede their
first parameter or literal.

## Checker: the move rule

Per function, one table of owned names (locals bound by `let` to `Buf`,
struct, and by phase 2 semantics arrays stay out - only `Buf`/struct bind
movable names; borrow and owned parameters are live for the callee's body,
owned parameters are "owned", borrow parameters are never moved sources).
Each entry: live / moved, and the line the move happened on.

- `let name = <new compound value>` binds (re-owns) `name` in the current
  region. `<owned name> = <expr>` re-owns; assigning to an owned name
  abandons its old block: no free, the bytes stay in the region until it
  closes (the documented leak model, same as growth).
- Argument at an owned parameter: moves the argument name, everywhere it
  appears (including inside a `return` statement's call). Move state never
  crosses function boundaries - each function has its own table, and the
  escape rule already forbids returning compounds. Arguments at borrow
  parameters, `&x`/`&mut x`, never move.
- Any other use of a moved name - read, index, field, `len`, `push`, `clear`,
  `clone`, borrow, second move - is an error:
  `use of 'b' after it was moved (moved at line N)`.
- Branch sensitivity (owner ruling 2026-12-01; join tightened to a union
  after builder check): on entering `if`/`else` the checker snapshots the
  table; each arm is checked against its own copy. At the join an entry is
  moved iff moved on ANY arm that reaches the join; an arm that exits
  (`return`/`break`/`continue`) reaches no join and contributes nothing. A
  conditional move therefore poisons the name after the `if`:
  `if c { take(p); } ... p` is a use-after-move (an all-paths join would
  accept it, yet the arm that moved then uses a moved name - the exact
  double use this checker exists to reject). A re-own in one arm cannot
  rescue the others.
- Loops: the body (and condition) is checked once against the entry state.
  At the loop exit an entry is live iff the body never moved it OR
  re-owns it at the body's top statement level (not inside an `if`);
  `while c { take(p); p = clone q in r; }` keeps `p` live,
  `while c { take(p); } ... p` does not. `break`/`continue` points are
  covered by the same rule - a body move invalidates wherever it sits.
- Compound assignment (`p = q`, `p = <literal or clone>`) must be written
  in the region `p` was bound in, and a bare-name RHS must have been bound
  in that same region: a block allocated in a deeper region dies before the
  name does, and phase 2's escape error says so (`does not live long
  enough`). Joined move entries cite the first move's line.
- Self-move (`p = p`) is an error: `cannot move 'p' into itself`. A borrow
  name (parameter or otherwise) cannot be assigned to at all:
  `borrow 'b' cannot be assigned to` (phase 2's bind rule extended).
- Anonymous compound values (struct literal, `clone`, `buf`) are legal
  wherever a compound value is expected: `let`, argument position, compound
  assignment RHS. Only names carry move facts; an anonymous value is owned
  by whoever receives it and never needs invalidating.

## Emission

- Struct layout: 4 bytes per field in declaration order, base = the let's
  arena block (8-aligned as phase 2 allocates). Field access: `var_base +
  4*index` - the same addressing path as array elements. Struct literal:
  `emit_alloc` the block, then store the evaluated field values in order
  (evaluation order left to right; no traps needed, no bounds).
- `&struct` at a builtin B/M position lends the struct's bytes; the phase 2
  fit check gets a compile-time limit of `4*nfields`. A borrow struct
  parameter slot holds the struct's base address (no header - fields are
  compile-time offsets); a `Buf` borrow parameter keeps lending the header.
  Owned struct/Buf parameters hold what the caller passed (base/header) and
  the callee's own table starts live.
- `clone`: bump the same amount (`cap` for a Buf's fresh header+block, `4*n`
  for a struct, element bytes for an array), copy old live content into it
  (Buf: byte loop of `len` bytes into a fresh header with the source's `cap`,
  so the clone can grow on its own; struct/array: word loop; byte arrays:
  byte loop), store the new base/header. A Buf clone's block comes from
  `DGROW` like push growth (it must outlive the inner regions the same way).
  An array clone binds a new `let` name carrying the source's static length;
  an anonymous literal or clone at argument position allocates in the
  caller's current region like any fresh value.
- Moves emit nothing.
- Region/unwind machinery, the two-cursor pool, bounds and fit traps:
  unchanged from phase 2.

## Error catalogue additions

- `use of 'b' after it was moved (moved at line N)` (substring: moved).
- `no such struct X` / `redefinition of struct X` / reserved struct or field
  names (same list as other names).
- `struct 'Point' takes 2 fields, this literal gives 3`
- `struct field wants an int` (non-scalar field expr), `no field 'z' in 'Point'`
- `cannot index or borrow this` for `.` on non-structs and `[` misuse (keep
  phase 2 messages where they already speak)
- `clone wants a buf, struct or array` / `clone wants a live value: 'b' was
  moved (line N)` / clone's `in` reuses "not the innermost region here".
- `argument N of 'f': wants a Point, this is a Buf` (and mirror messages for
  type mismatches at typed parameters; a struct word where only
  `int`/`byte`/`buf` fit - a static's type - errors naming the word).
- `cannot move 'log': static values do not move` / `cannot move 'p' into
  itself` / `borrow 'b' cannot be assigned to`.
- `struct 'E' needs at least one field` / `redefinition of field 'x'`;
  struct-name collisions reuse the existing `redefinition of 'X'`.
- Arrays keep a permanent message: `arrays cannot be moved or assigned: use
  clone 'a' in r; to copy, or &a to borrow` (replaces the phase 2 "next
  phase" wording for the array case; the Buf move message retires entirely -
  bare Buf names are moves now).
- Phase 2 catalogue cases that pinned the old Buf move refusal flip to
  positive move tests; everything else keeps its wording.

## Changed phase 2 rulings

1. Bare compound names are legal: they *move* (phase 2: error "does not move
   yet"). `err_move.kiln` keeps its pinning role by becoming the double-use
   case itself (a legal move followed by a use); positive move cases are new
   files.
2. `push`/`clear`/index on a *moved* name are now move errors (phase 2 had
   no such state). Read-only-`&` rules, escape, depth, fit and bounds
   messages are unchanged.
3. The phase-2 promise that arrays "will move in a later phase" is retired:
   the refusal becomes permanent wording pointing at `clone`/borrow (flagged
   for owner sign-off).
4. The phase-2 deferral of board runs to phase 4 is pulled back in: this
   phase's gates include the board byte-identity rebuild and `shapes.kiln`
   on hardware (flagged for owner sign-off).

## Gates (same list as phase 2)

`check_kiln.py --pc` (every case runs under qemu; error cases also fail
`-S`), goldens + `--bless`, `root/bin/kiln.bin` double build byte-identical,
`make check`, ASAN/UBSAN over every case plus the 3000-case token soup, and
the board: the board cc rebuilds `kiln.bin` byte-identically at the phase
head (sorted source order - the Makefile's `$(sort ...)`, the phase 2 board
note), plus `shapes.kiln` runs on hardware. Bootstrap discipline unchanged:
committed-cc subset, one pointer per line, no triple `->` chains, no
`static`.

## Left to the builder

Internal names (move table struct, node kinds), message polish within the
pinned substrings, test case names beyond the milestone pair, whether the
snapshot is a copied flag array or an undo log, exact `struct`/`clone`
lexer tokens (new keyword tokens vs soft keywords read in `parse_primary`
like `len` - soft is the phase 2 pattern), and how `NDot` shares code with
`NIndex`.
