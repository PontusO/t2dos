# Kiln Phase 2 (memory): delta design

Parent: `2026-11-30-kiln-language-design.md` (sections 5 and 8 own this
phase; nothing here reopens it). The phase boundary below was agreed with
the owner on 2026-11-30; the rest is builder calls, flagged as such.

## What lands in Phase 2

- `region name { ... }`: lexical, nestable, released in one go when the
  block closes (LIFO). Values are born in the innermost enclosing region.
- `Buf`: growable byte buffer living in a region. Ops: `len b`, `b[i]`,
  `b[i] = v`, `push b, v` (grows), `clear b`. Richer ops (insert/remove)
  are Phase 4's call, when the editor says what it needs.
- Fixed arrays `[byte; N]` / `[int; N]`, region-allocated, scalar
  elements only (spec), `a[i]` / `a[i] = v`.
- Statics: top-level scalars, arrays and `Buf`s, living in a program-wide
  region (depth 0). The escape rule must name globals anyway, and the
  editor needs them in Phase 4.
- Borrows `&x` / `&mut x` over literals, arrays and `Buf`s. Transient:
  valid only as a call argument with an address contract; cannot be
  stored, bound by `let`, or returned.
- The escape check: a value may be stored only where the storage's depth
  is inside the value's region. All regions are lexical, so this is a
  nesting-depth comparison in the check pass, never dataflow.
- Bounds checks: `b[i]`, `b[i] = v`, `a[i]`, `a[i] = v` compare the index
  at runtime; a violation prints index and length and exits nonzero
  (builder call: memory safety is the language's reason to exist; the
  spec's rule of relaxing with evidence applies if the editor's hot loop
  ever needs the unchecked form). `lit[i]` stays unchecked: literal
  indices are compile-time readable and the goldens pin today's shape.
- Builtin additions: `open:32`, `close:33`, `read:34`, `seek:36`;
  contract characters gain `B` (address of a borrow), and address-ish
  positions accept literal-or-borrow (`write` keeps working for
  Phase 1's literal calls).

## Explicitly not in this phase

Moves and use-after-move errors (the owner agreed: Phase 3), structs,
`clone`, the prelude, `argc`/`arg`, `spawn` argv synthesis, board runs
and `--selfhost` (Phase 4). Moving is *forbidden* now, not unsound:
assigning or passing a `Buf` or array by value is an error whose message
says it will move in a later phase and points at `&mut`.

## Approaches considered (builder's area; my picks marked)

1. Typing without a MIR (picked): the check pass computes an expression's
   kind (scalar / buf / array / borrow) and region depth from the AST,
   and `Sym` gains `kind` + `depth`. A typed-AST rewrite was rejected as
   more machinery than a nesting-depth invariant needs; the two-pass
   whole-file shape from Phase 1 stands.
2. Runtime: one bump arena per program (picked) — a fixed pool
   (`malloc` on the PC harness; the board story is Phase 4), region
   entry records the cursor, exit restores it, everything released
   between is a hole the next `push` may land in. Exhaustion is fatal
   with a named error (v1: no arena growth; measure with the milestone).
3. `Buf` = three region words `{len, cap, data}` (picked), grow =
   double `cap`, copy, leak the old block until the region closes. A
   grow-in-place top-of-stack trick was rejected: correct only when the
   `Buf` is the last thing allocated, which `push`-heavy loops break.
4. Borrows are never materialized (picked): a `B` argument emits the
   target's address the same way `var_addr`/`str_addr` do today; length
   stays an explicit scalar argument where the syscall wants one.

## Milestone and gates (all PC, per spec section 7)

- New `## error:` cases: escape (storing a borrow or a `Buf` past its
  region, message names both regions and lines per the spec's product
  rule), store into global from a shallower value, move-attempt refusal,
  borrow bound by `let`.
- A bounds trap case: out-of-range index prints and exits nonzero.
- The milestone case: create a file under `/tmp`, write bytes, close,
  read it back through an array borrow in a region, uppercase it, write
  it out, read and verify, exit 0 — hermetic under `host_linux`/qemu.
- A region-release loop case: `push` in a loop inside a re-opened region
  far past the pool size (proves release actually happens).
- Existing gates unchanged: 22 cases keep passing, goldens re-blessed,
  `kiln.bin` double-build byte-identical, `make check`, ASAN/fuzz pass.

## Left to the builder

Spellings (`region r {`, `let b = buf in r`, `let a = [byte; 64] in r`,
top-level declarations), error wording, pool size, the emitter's grow-copy
loop, contract-character generalization, checker pass order.
