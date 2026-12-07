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
  Task 2 fix wave CORRECTION: the two select shapes refuse at different passes,
  mechanisms named honestly - the FIELD-select shape (`mk().x`) refuses at PARSE
  (the call atom takes no postfix chain: "expected ';', got '.'"), while the
  INDEX-select shape (`mk()[0]`) reaches check and refuses there with "bind the
  result first". Both refused; the NDot check arm's sret_call guard was the dead
  half of the old sentence and was deleted with it.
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
- **Callee entry.** The destination address is one word ABOVE the last argument,
  and the callee reads it (and must) FIRST - at the prologue, before anything
  could take it - and parks it in a frame slot (a hidden local above `Llocaln`,
  like phase 7's temp area: the hidden slot is allocated exactly when the fn
  has a struct return - `Llocaln` stays byte-stable for every pre-existing
  program). [CLOSE-OUT CORRECTION, measured at `051a4ea`: this bullet read the
  wrong end of the ABI - it said the return sequence pops the arguments before
  `bx lr` and the prologue reads `[sp, #4*nargs]`, inconsistent with the
  CALLER-POP ABI spec 1 keeps. The built truth (emit.c, the RETStruct prologue
  arms): the callee pops nothing but its own frame (`mov sp, r7` /
  `pop {r7, pc}` is the whole tail; the CALLER reclaims the argument words);
  the destination, pushed last, sits directly above the saved lr and is read
  at `[r7, #8]` right after `push {r7, lr}` / `mov r7, sp` - before any pop.]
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
  positional), so the read-first rule is a fixed `addw r0, r7, #8` +
  `ldr r0, [r0]` at the prologue (CLOSE-OUT CORRECTION: this read
  `ldr r0, [sp, #4*nargs]`, the same caller-pop inconsistency - see the
  Callee entry bullet); it never moves again (frame slots are compile-time
  constants, spec 1).
- The materialize copy reaches through places (root+offset), survives computed
  words clobbering r1 (reload discipline, phase 7's fix), and frees its temp
  area (sub sp) like every other sequence.
- Escape (mv) checks for a returned owned name poison the source on the return
  path; a return after a move is a normal use-after-move error.

### The deferred-minor roll-up (folded in, one task) — CORRECTED

(This section was rebuilt from memory after the environment rollback and named
items this codebase does not have - no `FNeg`/BNEL pair, no `NModU`, `regchkn`
already bounds at 64. The binding list is the record's: HANDOVER `0s`'s
"Deferred minors to the roll-up list" plus the `0r` carry-overs it names.)

RETIRED by this task (each gets a pin or a byte-identity proof; goldens do not
move - any retirement that moves one took a wider path than the spec allows):

 1. Diagnostic order on doubly-wrong place stores: report the sdef/type mismatch
    before the `in`-form note.
 2. The `o.i = q;` wording: "wants a value of type" while holding one - the real
    law is literal-only; say that.
 3. Dead `var_base` call before `emit_eaddr` (the value path computes the base
    twice; prove zero emitted bytes for the removal).
    CLOSE-OUT CORRECTION - STAYED, NOT retired: dead on the NIndex-terminating
    path but NOT byte-free - the `subw`/`ldr` pair it feeds lives INSIDE
    `tests/kiln/golden/arrstruct_place.s` (measured at Task 3: skipping the
    call moves that golden, and the reviewer's skip-mutant moved exactly its
    4 lines). Removal moves a golden and the no-golden-move law outranks the
    retirement - it joins the STAY list below, deferred to the golden-moving
    era of a later phase.
 4. The `len (expr)` wording quirk.
 5. The `a[i][j]` store "no such name" misreport family: honest wording.
 6. The final review's trio: (a) `&a[i].t` at a syscall lend with a COMPUTED
    count rests on inspection - pin it like `&a[i]` is pinned; (b) the
    clone-refusal two-family wording (parse's "clone wants a name to copy" vs
    check's - one honest wording); (c) a place at a call-argument position is
    unpinned - pin it (Task 2's bind-first law touches this exact position).
 7. `parse_block`'s dead snapshot walk when `close == 0` (the `0r` carry-over) -
    delete, prove byte identity.

STAY deferred, with this spec recording the ruling (no code): the place-only-
vs-whole-name literal-length asymmetry (unifying moves the `oobint`/`ooblen`
runtime-trap pins - stays by decision); the whole-name-under-length stat-M gap
(arrays-only rule); kind-11 doubling as a documented footgun (`isconst` guards,
no renumber); `sym_live`/`sym_find` loop duplication (house pattern per `0r`);
the refused array-alias `let`'s silent-0 follow-up noise (pre-existing).

The `return &calleeOwned` hole closes with Task 1's borrow rule (pin + refuse,
with tests) - it is a law, so it lives in Task 1, not here.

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
