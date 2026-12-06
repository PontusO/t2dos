# Kiln phase 8: value through return - `-> T` means something, structs return by value

## Summary

Phase 3 left the return type as decoration - the parser skipped everything after
`->` and `-> banana` compiled - and `check.c`'s `NRet` arm refused every compound:
"cannot return a Buf, struct or array: return a scalar or a borrow". A borrow
return was checker-LEGAL and unpinned, so `return &localStruct;` compiles today:
the address dies with the callee's region and the caller inherits a dangling
word. Phase 8 makes `-> T` a checked law and makes `T` a struct mean what it
means in every other language: the call delivers an owned value - the sret
mechanism that phase 7 deferred closes the hole by making the honest thing the
built thing. Region-owning fields (Bufs inside structs) stay a later phase;
`Buf` stays forbidden as a return type. The deferred-minor list folds in as
Task 5.

## Design

### The law (what compiles)

1. **The return type is checked at parse.** `fn f(...) -> T` names `int`, `byte`,
   a defined struct, or `&T` (T a defined struct - the borrow-return); `T` must
   be one of those or parse refuses: `f: unknown return type banana`. Omitting
   `-> T` keeps today's default (`int`). bool and Buf are refused with their own
   honest message ("no bool return - return int 0/1"; "cannot return a Buf -
   Bufs are owned by their region" - the ownership phase owns them). A struct
   defined LATER in the file stays illegal (source-order law, spec 1); forward
   use is an honest refuse, not a second pass.
2. **Scalar returns are checked against `T`.** `-> int` takes any scalar
   arithmetic expression (phase-6/7 scalar kinds stay untyped; a struct-typed
   borrow is refused where `int` is declared - "cannot return this as int").
   `-> byte` takes a byte expression only, and `return` from `-> byte` reuses
   phase 6's `check_storable` - a const or in-range literal stores, anything
   else refuses "the byte range is 0-255" (same wording and range law as every
   other byte store; a negative literal is out of range).
3. **Borrow returns live under a declared `-> &T` only.** With `-> int`, `-> byte`
   or no return type, `return &x;` is refused with the honest reason: "cannot
   return a borrow: the region ends before the caller sees it". With `-> &T`
   declared, `return &name;` is legal exactly when the named binding can outlive
   the call: a function parameter or a global - a callee-OWNED name is refused
   with that wording (the borrow's owner dies at the rts). `-> &T` with no
   borrow return is a checker error, and so is `return name;` (unaddressed) from
   a `-> &T` fn: "this fn returns a borrow - return &name". The returned borrow
   must fit the declared struct (type name match, and the borrow's compile-time
   fit bound agrees with `-> &T`'s 4*nfields).
4. **Struct returns are value moves.** `-> Point` (a defined struct) means the
   call materializes an owned root. The law:
   - `return name;` - name resolves to an OWNED struct binding (the function's
     own locals/parameters; an array is not a struct binding and stays refused
     by 5): checker-poisons the source on that path exactly as a move poisons
     (mv_mark, loop-escape aware), emits a copy from the source's place into the
     destination area, then the standard tail. A borrow expression at `-> Point`
     is refused ("cannot return a borrow as Point - return an owned name"). A
     name that is a borrowed parameter is refused too (it cannot move).
   - `return <literal>;` - `return Point 1 2;` builds the literal straight into
     the destination area (reuse the two-phase literal mechanism).
   - `return;` from a unit fn (no return type declared - the old default) stays
     legal and emits the plain tail. From `-> int`/`-> byte`/`-> Point`/`-> &T`
     a bare `return;` is refused ("this fn returns a value - return one");
     there is no implicit zero (the checker does not see control flow).
5. **Arrays and Bufs stay out.** `-> int[8]` refuses at parse ("no array return -
   pass a Buf or a struct"), and so does `-> buf`. A scalar `return` of an
   array's element (`return a[i];`) is just an expression and stays legal.

### Where a struct call may sit (the binding law)

A struct-typed call (`-> Point` fn) materializes only in a **binding position**:

- legal: `let p = mk();` (fresh name, top level, closed immediately), `let p =
  mk() in body`, `let o = Point (mk()) (mk());` (each call becomes an element
  literal word feeding the outer build - phase-7's element rule, and struct
  elements copy their block), and `return mk();` (copy forward into the caller's
  destination).
- refused, at check: a bare struct call as a statement (result would be dropped:
  "bind the result first"), a field/index select on it (`mk().x` - no temporaries
  in the model: "bind the result first"), a struct call passed as a function
  argument (`f(mk())` - "bind the result first"), and a struct call in a literal
  word at the ROOT level is allowed, but nested inside another call's ARGUMENT
  list follows the previous refuse.
- the binding must be FRESH: `let mk`'d names only. Rebinding an existing name
  from a struct call ("p = mk()" form) stays illegal as always.
- a struct-typed call inside an `if`/`match` EXPRESSION is refused for now
  (branches materialize different blocks - honest refuse "bind the result
  first"), same family, one line.

A scalar-typed call stays exactly where it is today everywhere (statement-drop,
selects, arguments, literal words in `int` fields): this phase touches only the
struct kind's placements.

### Codegen (how the value travels)

- **Call site (bind time).** Struct-arg push stays as-is (owned bases push their
  base word, borrows push raw addresses). After the args, the materializing site
  bumps for the struct's byte size and pushes the destination address as the
  LAST stack item; then the `bl`. After the `bl` returns, the destination IS the
  result block - the binding's root word - and nothing is popped (the value sits
  on the caller's frame exactly like the literal pair does today).
- **Callee entry.** The destination address is one word ABOVE the last argument.
  The return sequence pops the arguments before `bx lr` (spec 1); the
  destination is the next word, and the callee reads it (and must) BEFORE that
  pop - at the callee's prologue it reads `[sp, #4*nargs]` and parks it in a
  frame slot (a hidden local above `Llocaln`, like phase 7's temp area: the
  hidden slot is allocated exactly when the fn has a struct return - `Llocaln`
  stays byte-stable for every pre-existing program).
- **`return name;`/`return <literal>;` at `-> T` struct.** Emit into the parked
  destination: literals reuse `emit_pstore`'s two-phase build with r1 pointed at
  the destination; a named return copies the source PLACE (root + offset,
  phase-7's place law) into the destination - a word loop like the materialize
  copy (r1 survives: reload discipline per phase 7's fix). Poisoning (checker)
  rides the same walk.
- **Scalar `return expr;`** evaluates the expression and jumps to the fn's
  standard tail (the `;`-statement path). Today's NRet emit reaches the tail the
  same way; the only change is the type check above it. A `return` from a
  `-> byte` fn reuses the byte-fit check; the value path is unchanged.
- **Borrow `return &param;`** emits today's borrow path (the address in r0) - no
  new code, only the law that makes it safe.
- The runtime needs no new entry: the destination bump uses the existing alloc
  words (the block is caller-allocated and caller-freed by frame unwind - the
  same lifetime shape as a root literal).

### What the existing paths must keep doing

- Every pre-phase program emits byte-identically: old fns (no `->` or `-> int`)
  take unchanged paths, `Llocaln` unchanged, the hidden destination slot exists
  only for struct-returning fns, and scalar calls keep every placement.
- The hidden slot's offset is a compile-time constant per fn (arguments are
  positional), so the pop-before-read rule is a fixed `ldr r0, [sp, #4*nargs]`
  at the prologue; it never moves again (frame slots are compile-time constants,
  spec 1).
- The materialize copy reaches through places (root+offset), survives computed
  words clobbering r1 (reload discipline, phase 7's fix), and frees its temp
  area (sub sp) like every other sequence.
- Escape (mv) checks for a returned owned name poison the source on the return
  path; a return after a move is a normal use-after-move error.

### The deferred-minor roll-up (folded in, one task)

1. `FNeg`'s dead `bne`/`nel` (emit.c's BNEL label) - delete.
2. Bounds check const-folded away when the index is a literal inside range.
3. `NModU` unsigned modulo emit arm (checker's unsigned `->` already needs it).
4. `regcheck`'s 63-vs-64 off-by-one on `regchkn`.
5. The fit tail's silent truncation - size the PLACE, not the root (terminal
   `Sym *`), gated by array kind, product over `v`-chains, computed count falls
   back to 4. (The phase-7 ledger's deferred item "fit_tail size is root-width,
   not place-width" is THIS one; it is not a new bug.)
6. A warning channel for unused locals (printed once, stderr, `file:line: warn:`
   wording, never fails a build).
7. Struct-typed globals/statics: a `let G = Point 1 2;` at global scope with
   `dim`, zero-init stays as-is; the ask is a struct static that is
   LITERAL-initialized lands its words in `.Ldata` (follow the phase-7 static
   machinery's list).
8. Parse: type-position words (`int`, `byte`, struct names) as a keyword set -
   a binding name may not shadow a type word; refuse with the honest wording.
9. The `return &calleeOwned` hole closes with Task 1's borrow rule (pin + refuse,
   with tests) - it is a law, so it lives in Task 1, not here.
10. `kerr`'s 512-byte line buffer gets a hard bound check (truncate, never
    overflow).

Each gets a pin (a case or an existing case extended); goldens do not move - the
roll-up is behavior-preserving by construction (1 is dead code; 2-3 are new
emits on new paths; 4-10 fix edges that no pre-existing program exercises). If
implementation proves otherwise, same-phase goldens may move (phase 7's ruling) -
record it, do not silently roll gates.

## Testing

- `tests/kiln/check_kiln.py` cases: the parse law (`-> banana`, `-> bool`,
  `-> buf`, `-> int[4]`, `-> &Point`, omitted `->`), borrow-return law both ways
  (refuse a callee-owned name, refuse `&x` at `-> int`, accept `&param` at
  `-> &Point`, refuse unaddressed `return name` at `-> &Point`), scalar
  assignment law (`-> byte` range via `check_storable`, borrow-as-int refuse),
  struct return (fresh binding, `in`-form, literal return, named return + poison,
  use-after-return-move, every bind-first refusal site: statement/select/
  argument/if-expression, rebinding refuse), unit `return;` law, arrays stay out,
  and the end-to-end trio: build → run → output.
- `tests/sh/check_sh.py` programs: the same families executed (a struct-returning
  factory consumed field-by-field, a returned value mutated only through its own
  region, `-> &param` reads, poison across a returned move).
- Goldens: every pre-existing case and every golden `.s` emits unchanged - the
  goldens do NOT move this phase.
- `check_ref.py` 38/0, `check_edit.py --pc` 14/14 (edit.c frozen), and the
  `edit.kiln` port rebuilds byte-identically at close-out (no port change is
  expected - no construct this phase adds is needed by `edit.kiln`).
- Board: `check_toolchain.py --selfhost` (kiln rebuilds byte-identical) and
  `check_edit.py --board` (all legs).

## Out of scope

- Bufs inside structs and every region-owning-field question - the ownership
  phase owns them. `Buf` is not a return type yet.
- Returning arrays (never travel), `-> bool` (the int-0/1 story), bool-returning
  fns.
- Borrowing a returned struct (values are owned by their binding's region;
  `&p` where p was bound from a call is the normal borrow path and just works).
- Multiple return values, tuple returns, optional/unit result types.
- Moving a returned struct out past the binding's own region close (that is
  still "moved out of its region").
