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
    closed binding's cell, and the checker's depth rule (`region_open` on the
    cell's `depth`, check.c:597–602) fires before any move-table read — reuse
    does not resurrect it. (The move table has only LIVE/MOVED; the
    diagnostic is the depth rule's, never the table's.)
- Two live paths may each bind the same name in their own branch; each use
  resolves to its own branch's binding. A use after the branches picks the
  cell later-*written-in-source* (the else-arm's) — and if the then-path ran,
  that slot was never written: the read is garbage, exactly like every
  may-never-have-run scalar read today (the prologue zeroes no slots). No
  program can do any of this today (the gate refuses), so this is
  new-surface semantics, documented here, nothing moves.
- Statics shadowing: unchanged (already allowed). A `let` may change kind
  between bindings (`buf` region, later an `int`) — each binding is its own
  cell with its own kind; old uses type-check against theirs.

## Mechanism (four changes, two files, one new field)

1. **`sym_find` resolves to the newest match.** `locals` is singly-linked
   head→newest (`sym_link` appends), so this is a **forward scan remembering
   the last match** (still skipping `KMark`), then `params` as today. For
   every program that compiles today there are no duplicate names, so newest
   == the one match == today's answer: **every resolution is provably
   unchanged**. Emit never calls `sym_find` (it reads `nd->sym` pointers the
   parser stamped), so bytes cannot move. (Back-links are the alternative; if
   taken, every `sym_link` call site — parse.c:652/:720/:820/:859 — must
   maintain them. The forward scan is the default.)
2. **Block-close stamping.** `parse_block` (parse.c:739 — the single block
   routine, six callers) remembers the locals tail on entry; on exit it
   stamps every value cell linked inside as closed (new `Sym` field, e.g.
   `int closed` — `amalloc` zero-fills, no init code; `kiln.h` is internal —
   do NOT overload `kind`: old AST pointers read the cell's `kind` for
   type-checking and must see the real kind). A new flag param on
   `parse_block`: TRUE at all five statement callers — bare block (:594),
   `if`/`else` (:673/:674), `while` (:684), `region` (:727) — FALSE only at
   the function-body call (:880), whose cells close with the function. The
   region's `KMark` cell is linked *before* entry (parse.c:720) and skipped
   by the walk either way. Parameters are never visited (stamping walks
   `locals` only).
3. **The `let` gate** (`parse.c:609`) asks a **live-only** lookup (newest
   match skipping closed cells *and* marks): refusal iff one exists. All other
   name reads (uses, borrows, assignments, `clear`, `len`) keep the plain
   newest-match `sym_find`, which may resolve to a closed binding exactly
   where today's unique-match scan did.

4. **`check.c`: one stale-entry clear.** `mv_bind` already re-owns a name
   (`mvstate = LIVE`, `mvline = 0` — the operation today's rebind statements
   use) and the move table's name keying is safe because siblings never
   interleave in the checker's source-order walk — the phase-3 invariant this
   design leans on instead of bending. But the NLet arm reaches `mv_bind` only
   on its COMPOUND paths: a re-binding with a *scalar* or *array* initializer
   leaves a stale `MOVED` entry from the earlier same-name compound binding,
   and the fresh binding then falsely reports *"use of 'b' after it was
   moved"*. Fix: on the NLet paths that do not call `mv_bind` (the scalar
   path via `check_expr`, and `NArrNew`), clear an existing entry —
   `i = mv_find(nd->sym->name); if (i >= 0) { mvstate[i] = LIVE; mvline[i] =
   0; mvdep[i] = regchkn; }`. Unreachable for any program legal today (names
   are unique), so goldens cannot move.

Everything else in the check pass audited name-clean (builder-check):
`regchk`/`regchkn` is a stack of *open* region cells keyed per-node,
`lit_in_region` matches only open regions, and `mvesc`/`mvbody`/`mvssav` are
entry-indexed and restored by the loop's second walk. Anything further that
bites is a design finding to bring back, not a license to start shadowing.

## Byte-identity (the standing anti-goal)

Every old program: no duplicates → newest-match ≡ unique match; closed flags
gate only new `let`s; `nd->sym` pointers identical → `check`/`emit` see
identical ASTs (emit's frame prologue iterates no locals list — it just
`sub sp` — and does no per-slot zeroing). **Goldens must not move at all** — `tests/kiln/golden` diff empty,
`tests/edit/golden` empty, `editk.bin` sha unchanged. `kiln.bin` itself moves
(its source did): expect a new sha and a `--selfhost` obligation at
integration (the 4c rule).

## Tests (new `tests/kiln/*.kiln` cases; error cases pin stderr)

Reuse accepted: sibling regions (`buf in r`); sibling `if` blocks and sibling
bare blocks `{ }` (ints); after-loop reuse and `let` inside a loop body
(re-own per pass); `if`/`else` both binding the same name (with a
read-after-branches stream pin documenting WHICH cell it reads — the
else-arm's, garbage when the then-path ran, so the semantics is on record,
not discovered later); kind change (`buf` then `int`); array and struct
reuse; a reuse case that also exercises a move inside the first region (the
re-own clears poison — `mv_bind`'s `mvline = 0`); and the **stale-MOVED pin**
(the mechanism-4 shape): compound moved inside a closed region, a later
same-name SCALAR `let`, then a NON-ARGUMENT read (`let n = b;` or `b + 1` —
argument positions skip the `mv_use` check, so an argument use would pin
nothing) — refuses "after it was moved" before the clear, compiles after.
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
