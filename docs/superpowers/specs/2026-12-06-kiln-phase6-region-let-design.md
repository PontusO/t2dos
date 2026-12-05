# Kiln phase 6 — region-`let`: reuse a name once its region closes

Date: 2026-12-06. Status: draft for owner approval.
Branch will be `kiln-6`, cut from main at approval. Base work: phases 1–5 closed
(HANDOVER `0a`–`0q`); this is the last item on `0m`'s friction list.

## Problem (measured, not remembered)

One gate refuses all name reuse: `parse.c:609`, `sym_find(curfn, nm)` →
*"redefinition of a name in this function"*. Three different situations fall
through it (all verified on the current compiler):

1. `region a { let b = buf in a; }` twice in sibling regions — the first `b`'s
   region is *provably closed*, yet the name stays dead forever.
2. `if (1) { let t = 1; }` in two sibling blocks — same, for plain scalars.
3. `let t = 1; if (1) { let t = 2; }` — shadowing a **live** binding.

The language already has real lifetimes (`region r { }`, `buf in r`, the move
checker's *"this name's region is closed"*), but the name table ignores them:
one flat set per function. The cost shows in `edit.kiln` (`s0`/`s1`, `on2`,
five regions) and in every program that wants the same helper name in the next
branch. (Recorded truth: `on` is a static at `edit.kiln:45`, and statics are
*already* shadowable — that scar was readability, not the gate; the gate scars
are rows 1–2 above.)

## Decision (owner-ratified 2026-12-06: Approach A)

**Closed-region reuse — a lifetime rule, not lexical scoping.** One *live*
binding per name per function; a name becomes reusable once the block or
region that bound it has lexically closed. Row 3 above (shadowing a live
binding) stays refused: kiln keeps "a local shadows nothing", diagnostics never
ask *which* `b` you mean, and the phase-3 move invariants are respected rather
than rewritten. Scope ratified with the approach: **all `let` kinds** (scalar,
`buf in r`, array, struct, string), **loop bodies allowed** (a fresh binding
each pass — this matches the existing loop re-own rule in `mv_bind`, whose
comment already calls reviving a name at a loop body's top "the loop rule").
Rejected alternative B: full lexical shadowing — it collides with the
name-keyed move table, slot allocation, and every region diagnostic.

## Semantics (complete)

- A `let` of name N is refused iff a binding of N is **live** at that point:
  parameters (live until the function ends — `let x` shadowing a parameter
  stays refused), or a `let` whose enclosing block/region is still open —
  including the function body itself, so **same-block redefinition stays
  refused** with the existing message, unchanged (error goldens pin it).
- Closing a block or region **closes** every value binding made inside it
  (`KMark` region-name cells are already not values and stay as-is).
- **All resolution stays textual, no ambiguity:** a use of N means the *most
  recently linked* binding of N (a use before any `let` still fails as today).
  Consequences, both deliberate:
  - The pre-existing looseness is **kept**: reading a scalar `let` from a
    closed sibling block after the block still compiles (it resolves to that
    closed binding, exactly today's behavior — closing a binding does not
    *ban* resolving it, it only frees the name for the gate).
  - A **compound** use after its region closed still gets the good
    *"this name's region is closed"* diagnostic: resolution lands on the
    closed binding's cell, and the move table (name-keyed, walked in source
    order) is still `CLOSED` there — reuse does not resurrect it.
- Two live paths may each bind the same name in their own branch; each use
  resolves to its own branch's binding. A use after the branches picks the
  later-written one — no program can do this today (the gate refuses), so this
  is new-surface semantics, documented here, nothing moves.
- Statics shadowing: unchanged (already allowed). A `let` may change kind
  between bindings (`buf` region, later an `int`) — each binding is its own
  cell with its own kind; old uses type-check against theirs.

## Mechanism (three changes, all in `parse.c` + one field)

1. **`sym_find` scans `locals` from the tail** (newest first, still skipping
   `KMark`), then `params`. For every program that compiles today there are no
   duplicate names, so newest == the one match == today's answer: **every
   resolution is provably unchanged**. Emit never calls `sym_find` (it reads
   `nd->sym` pointers the parser stamped), so bytes cannot move.
2. **Block-close stamping.** `parse_block` (or its callers) remembers the
   locals tail on entry; on exit it stamps every value cell linked inside as
   closed (new `Sym` field, e.g. `int closed`, `kiln.h` is internal — do NOT
   overload `kind`: old AST pointers read the cell's `kind` for type-checking
   and must see the real kind). Applies to `if`/`else`/`while` bodies and
   `region` bodies (the region arm already brackets `curdepth` — the stamp
   walk replaces nothing, it just adds the flag). Function-body cells are
   never stamped (they close with the function). Parameters are never visited
   (stamping walks `locals` only).
3. **The `let` gate** (`parse.c:609`) asks a **live-only** lookup (newest
   match skipping closed cells *and* marks): refusal iff one exists. All other
   name reads (uses, borrows, assignments, `clear`, `len`) keep the plain
   tail-scan `sym_find`, which may resolve to a closed binding exactly where
   today's head-scan did.

No `check.c` change is expected: `mv_bind` already re-owns a name (`mvstate =
LIVE`, `mvline = 0` — the operation today's rebind statements use), and the
move table's name keying is safe because siblings never interleave in the
checker's source-order walk — that is the phase-3 invariant this design
leans on instead of bending. If the check pass turns up a name-uniqueness
assumption in `check.c` that bites, that is a design finding to bring back,
not a license to start shadowing.

## Byte-identity (the standing anti-goal)

Every old program: no duplicates → tail-scan ≡ head-scan; closed flags gate
only new `let`s; `nd->sym` pointers identical → `check`/`emit` see identical
ASTs. **Goldens must not move at all** — `tests/kiln/golden` diff empty,
`tests/edit/golden` empty, `editk.bin` sha unchanged. `kiln.bin` itself moves
(its source did): expect a new sha and a `--selfhost` obligation at
integration (the 4c rule).

## Tests (new `tests/kiln/*.kiln` cases; error cases pin stderr)

Reuse accepted: sibling regions (`buf in r`); sibling `if` blocks (ints);
after-loop reuse and `let` inside a loop body (re-own per pass); `if`/`else`
both binding the same name; kind change (`buf` then `int`); array and struct
reuse; a reuse case that also exercises a move inside the first region (the
re-own clears poison — `mv_bind`'s `mvline = 0`).
Still refused (message pinned): live nested shadow; same-block redefinition;
parameter shadowing; compound use after closed region → *"region is closed"*
with a later same-name binding existing (the resolution-priority pin);
region `buf in r` naming a closed region (existing wording).
Unchanged behavior: scalar read after its closed block (still compiles,
stream pin); static shadow (still compiles).

## Gates (phase standard)

`check_kiln.py --pc` (new cases + all old) · `check_edit.py --pc` + `--kiln`
· `make check` · `check_ref.py` (untouched compiler: 38/0) · `san_kiln.sh` ·
`soup_kiln.py` with a genuinely fresh seed (burned: 20261205/07/08) ·
goldens audit base..HEAD (must show new goldens only if a new case needs a
`.s` golden — expected: yes for the reuse happy-paths, never a modification).
Board legs on integration with owner's go-ahead: `check_edit.py --board` and
`--selfhost` SEVEN IDENTICAL (mandatory: `src/kiln/**` changed).

## Out of scope

Lexical shadowing of live names (rejected B); tightening scalar reads after
closed blocks (kept loose on purpose — tightening would break programs that
compile today); frame-slot compaction for closed bindings (each binding keeps
its slot; frames grow only for new-style programs); `region` name rules
(unchanged — already reusable); static/parameter shadowing rules (unchanged).
