# Kiln Phase 3 (structs + moves) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give Kiln structs (declaration, literals, fields, owned and borrowed struct parameters), real move semantics with a branch-aware use-after-move checker, and `clone` as the only copy — ending with the milestone: `shapes.kiln` (multi-struct, runs) and its double-use sibling rejected.

**Architecture:** The pipeline (lex -> parse -> check -> emit `.s`) is unchanged. The parser learns `struct` and `clone` as soft words (the phase-2 `len` pattern) and `.` as a token. The checker gains a per-function table of owned names (live/moved + line + binding depth, flat parallel arrays) checked with snapshot copies at `if`/`else` (union join) and a conservative exit rule at loops. Emission: structs are 4-byte-slot blocks from the existing region bump; `clone` copies into a fresh bump block (Buf data from `DGROW` like push growth); a name-to-name move copies the base-address word and nothing else.

**Tech Stack:** C in the committed-`cc` bootstrap subset; emitted Thumb assembly for the repo's `as`/`ld`; tests via `python3 tools/check_kiln.py --pc` under `qemu-arm`/`host_linux`; board via `tools/board.py`.

**Spec:** `docs/superpowers/specs/2026-12-01-kiln-phase3-moves-design.md` (delta) on `2026-11-30-kiln-language-design.md` + the phase-2 delta. Where the spec's error wording and this plan differ, this plan is exact.

## Global Constraints

- `src/kiln/*.c` stay inside the committed-`cc` subset: plain globals, `int`/`char *` returns only, no `static`/`const`/`goto`/struct assignment/function pointers; one pointer per declaration line; no `a->b->c` chains; no multi-dimensional arrays (flatten them). `make` rebuilding `root/bin/kiln.bin` with the committed `cc` is the proof, every commit.
- Without `-O`, `root/bin/kiln.bin` rebuilds byte-identically; goldens pin `kiln -S` output (`--bless` moves them).
- Every `## error:` case must fail both `kiln` and `kiln -S` and write no output; `## error:` matches a stderr substring, and one case may carry several failing lines only when they share that substring.
- No absolute addresses; data is `r9`-relative, locals `r7`-relative; compound names keep living as "frame slot holds the base address" (`var_base` stays the one access path; statics resolve to `r9 + off`).
- Move entries and error messages are pinned by this plan: `use of '<n>' after it was moved (moved at line <N>)` (substring `moved`), `cannot move '<s>': static values do not move`, `cannot move '<p>' into itself`, `borrow '<b>' cannot be assigned to`, `arrays cannot be moved or assigned: use clone '<a>' in r; to copy, or &a to borrow`, `'<p>' does not live long enough: rebind it in its own region`, `clone wants a buf, struct or array`, `clone wants an owned value`, `clone wants a live value: '<b>' was moved (line <N>)`, `no such struct <X>`, `redefinition of struct '<X>'` / `redefinition of field '<x>'` (share `redefinition`), `struct '<E>' needs at least one field`, `struct '<P>' takes <n> field(s), this literal gives <m>`, `no field '<z>' in '<P>'`, `struct field wants an int`, `'<T>' is not a type here`, `cannot take a field of this`, `arithmetic wants scalars`, `cannot return a Buf, struct or array`.
- Kiln comments are `#`. Reserved-name checks (`len push clear` today) extend to `struct clone`.
- The board ledger dir for this phase is `.superpowers/sdd/2026-12-01-kiln-moves/progress.md`; `docs/NOTES-kiln.md` gets a line whenever a ruling closes. Board runs need sorted source order (`check.c emit.c lex.c main.c parse.c state.c`).

## Review Focus

Failure modes the spec implies that no single happy-path test would catch:

- A conditional move poisons, an exiting branch does not: `if c { take(p); } ... p` is an error, `if c { take(p); return; } ... p` is not — pinned by `err_movebranch.kiln` and `branchok.kiln` (Task 3).
- The loop reuse idiom stays live while a bare body move poisons: `while c { take(p); p = clone q in r; } ... p` compiles, `while c { take(p); } ... p` does not — `loopreown.kiln` / `err_loopmove.kiln` (Task 3).
- A rebind from a deeper region is refused (the block would die before the name): `p = clone q in inner;` inside `region inner` naming an outer `p` errors — `err_rebinddeep.kiln` (Task 3).
- Use-after-move fires at every use site, not just reads: index, `push`, `clear`, `len`, field, `clone` operand, borrow, second move — lines in `err_move.kiln` (Task 2).
- A `clone`d `Buf` grows on its own: pushing to the clone past the source's old capacity leaves the source's bytes and `len` untouched — inside `clone.kiln` (Task 4).

---

### Task 1: Structs — declaration, literals, fields, typed parameters

**Files:**
- Modify: `src/kiln/kiln.h` (token `TDot`; node kinds `NStructNew NDot NClone`; kinds `#define KBufOwn 8` / `KStruct 9` / `KStructB 10` / `KStructRef 11`; `struct SDef { char *name; struct Sym *fields; int nfields; struct SDef *next; };` global `extern struct SDef *deflist;` + prototype `struct SDef *def_find(char *nm);` and `struct Sym *field_find(struct SDef *d, char *nm);`; `struct Node` gains `char *s2;` — `NStructNew`: `s` = struct name, `s2` = `in`-region name, `a` = field expressions; `NDot`: `a` = base, `s` = field name, `val` = field index after check; `NClone`: `a` = the operand `NVar`, `s` = region name)
- Modify: `src/kiln/lex.c` (`.` lexes as `TDot`)
- Modify: `src/kiln/parse.c` (top level: `TId "struct"` -> read the def (`struct Name { int x; byte y; }`, fields separated by `,` or `;`, `int`/`byte` type words only, name checks like any name: `redefinition of struct`, `struct 'E' needs at least one field`, `redefinition of field 'x'`); the param loop in `parse_program` (line ~498): after `&`/`&mut`, two identifiers mean `&Type name` (kind `KStructB`, `ismut` = m); bare `Type name` where `def_find(tn)` -> `KStruct`, `"buf"` -> `KBufOwn`, `"int"` -> scalar as today, any other type word -> `perr` `'%s' is not a type here`; in the top-level loop a file-scope `Name n;` whose word is a declared struct (where `stat_type()` comes up empty) -> the same `'%s' is not a type here` perr (struct-typed statics are deferred — the word must name itself, not fall through to `expected fn`); `parse_primary`: `TId` + `def_find(nm)` + `TLBrace` -> `NStructNew` (positional expr list, then optional `in Name`); `TId "clone"` -> `NClone` (operand must come back `NVar`, then `in Name`); after the id/name case, a postfix loop: `TDot` + id -> `NDot`; add `clone`/`struct` to the reserved-word tests (params ~507/525, `let`, statics); the statement-assignment path that today accepts `NVar`/`NIndex` targets accepts an `NDot` target too, producing `NAssign` with `b` = the `NDot`)
- Modify: `src/kiln/check.c` (`NStructNew`: `def_find` or `no such struct X`; field count vs literal (`struct '%s' takes %d field(s), this literal gives %d`); each field expr must be `KScalar` (`struct field wants an int`); the `in` region must be the innermost open one — the exact `NLet`-with-`NArrNew` block at check.c ~296-313 extends to `NStructNew` (and `NClone` in Task 4); `let` binding a struct literal gets `Sym.kind = KStruct`, `size = 4*nfields`; `NDot`: base kind `KStruct`/`KStructB` else `cannot take a field of this`, `field_find` or `no field '%s' in '%s'`; field stores arrive as `NAssign` with `b` = the `NDot` (mirror the existing index-store arm ~246-263: mut rule, scalar value); `NBorrow` on a struct name is legal (kind joins the allowed set ~219); `check_call`: a `KStructB` param wants an `NBorrow` argument (`&mut` when `p->ismut`, mirroring lines 113-129 — and `is_ref_param` becomes `(kind == KBuf || kind == KStructB) && isparam`); a `KStruct`/`KBufOwn` param accepts a matching bare compound or anonymous value (type mismatch: `argument %d of '%s': wants %s, this is %s`; scalar arg: drop the old `is_compound_name` exemption so `this parameter wants a scalar` fires); `NBin`/`NUn` operands: `tk != KScalar` -> `arithmetic wants scalars`; `NRet` compounds -> `cannot return a Buf, struct or array`)
- Modify: `src/kiln/emit.c` (`emit_alloc`: `NStructNew` sizes `4*nfields` (no header); after the alloc, evaluate each field expr left to right and `str` it at `#4*i` off the base; `NDot` reads `var_base` + `ldr r0, [r0, #4*val]`, field store the mirror; a bare compound or `NStructNew` at an owned-param argument emits its base address (the `NBorrow` off=0 path already does this); a `KStructB` parameter's argument slot gets the struct's base (NOT the header — the `off = 1` header rule stays `KBuf`-only); `NBorrow` of a struct at a builtin `B`/`M` position lends the bytes with the static fit limit `4*nfields` (the `get_fit` path))
- Test: `tests/kiln/struct.kiln`, `tests/kiln/err_nodef.kiln`, `tests/kiln/err_fields.kiln`, `tests/kiln/err_nofield.kiln`, `tests/kiln/err_structdef.kiln`, `tests/kiln/err_stype.kiln`

**Interfaces:**
- Consumes: phase-2 pipeline (`var_base`, `emit_alloc`, `emit_len_check`, `get_fit`, contracts `i/S/B/M`, `regchk[]/regchkn`, `kerr`).
- Produces: `deflist`/`def_find`/`field_find` (parse.c); kinds `KBufOwn/KStruct/KStructB/KStructRef`; the `NDot`/`NStructNew`/`NClone` node contracts (Task 2-4 read them); `is_ref_param` covering `KStructB`; `KStructRef` is declared now for the borrow-expression kind of a `&struct` if the checker wants it, otherwise `NBorrow` keeps answering `KRef/KRefMut` as today (builder's call, one place).

- [ ] RED: `struct.kiln` — `## expect: 7 3 7 4\n`: `struct Point { int x; int y; }`; `fn peak(&Point p) -> int { return p.x; }`; `fn bumpit(&mut Point p) -> int { p.x = p.x + 4; return 0; }` (field store through `&mut`); `fn first(p Point) -> int { return p.x; }` (owned parameter); `main`: `region r`, `let p = Point { 3, 4 } in r;`; print `p.x + p.y` (7), `peak(&p)` (3), then `bumpit(&mut p)` and `p.x` (7), then `first(Point { 4, 0 })` (4) — the anonymous struct literal at an owned-parameter argument (the mechanism Task 2's moves ride on); four numbers and spaces via `putchar(48 + n)`; exit 0. Expect FAIL (parse error at `struct`).
- [ ] RED error cases (one substring each): `err_nodef.kiln` (`no such struct`: `Point` used as a param type and as a literal, two lines); `err_fields.kiln` (`takes` : literal with 3 fields for a 2-field struct); `err_nofield.kiln` (`no field`: `p.z = 1;`); `err_structdef.kiln` (`redefinition`: a second `struct Point` and a duplicate field in one struct); `err_stype.kiln` (`not a type`: param `Wing w` with an undeclared word, and a file-scope `Point o;` after a declared `Point` — both messages name the word).
- [ ] Implement per the Files list.
- [ ] GREEN: `check_kiln.py --pc struct` plus all five error cases; full suite green; `--bless` the new golden (`struct.s`); double build byte-identical; `make check`.
- [ ] Ledger the task; commit `kiln: struct declarations, literals, fields and typed parameters`.

### Task 2: The move table — straight-line moves, use-after-move

**Files:**
- Modify: `src/kiln/check.c` (the table: flat globals `char *mvname[64]; int mvn; int mvstate[64]; int mvline[64]; int mvdep[64];` (state `LIVE 0`/`MOVED 1`, line = first move, dep = binding `regchkn` at bind/let), reset per function in the `check_program` loop; `mv_bind(name, dep)`/`mv_find`/`mv_use(nd, s)`/`mv_move(s, ln)` helpers; entries for: `let` of a `NBufNew`/`NStructNew` (dep = `regchkn` at the let), owned params (`KBufOwn`/`KStruct`, dep 0); borrows and statics get no entry. `NVar` bare-compound arm (check.c ~200-214): `mv_use` for table names (`use of '%s' after it was moved (moved at line %d)`); arrays keep a bare-name rejection with the permanent `arrays cannot be moved or assigned...` message; statics pass (they were never table entries). Move sites: `NLet` with bare-name init (old name MOVED with its line, new name bound at the let's region), `NAssign` compound rebind and call arguments at `KBufOwn`/`KStruct` params (Task 2 accepts them from the table; Task 3 adds the region rule). `use` sites: every arm that reads a compound name today (`NPush`, `NClear`, `NLen` name base, `NIndex`/index-store base, `NBorrow` target, `NDot` base) calls `mv_use` next to the existing `region_open` call. Static name at an owned param: `cannot move '%s': static values do not move`. Self-move (`p = p`, and `let q = q` where `q` is the same name): `cannot move '%s' into itself`. Compound assignment targets: borrow params -> `borrow '%s' cannot be assigned to`; statics keep the phase-2 element-by-element message; arrays -> the permanent message; owned names re-own (old block abandoned, documented leak model). Delete the phase-2 `does not move yet` messages and update `err_move.kiln`'s role.)
- Modify: `src/kiln/emit.c` (`NLet` with a bare compound init: copy the base word (`var_base` src, `str` into the new slot); `NAssign` to a compound sym: RHS already leaves the base in r0 (`NStructNew`/`NClone`/`var_base` for a bare name), store it into the target slot)
- Test: `tests/kiln/moves.kiln`, `tests/kiln/err_move.kiln` (rewritten), `tests/kiln/err_movestatic.kiln`, `tests/kiln/err_selfmove.kiln`, `tests/kiln/err_borrowassign.kiln`, `tests/kiln/err_arrmove.kiln`

**Interfaces:**
- Consumes: Task 1 kinds and node contracts.
- Produces: the move table and the four helpers (Task 3 wraps them in snapshots; every name check routes through `mv_use`/`mv_move`); the positive case `moves.kiln`.

- [ ] RED: `moves.kiln` — `## expect: AB 6 9\n`: a Buf `p` with 65, 66 pushed, `let q = p;` (move), `putchar(q[0]); putchar(q[1]);` — the alias shares the block (`AB`); `struct Point` moved into `fn first(p Point) -> int { return p.x; }` on a `Point { 6, 1 }`, printing the result (6); a moved struct name revived by the rebind `p = Point { 9, 1 } in r;`, printing `p.x` (9). No `clone` lines (Task 4). Expect FAIL (phase-2 move refusal).
- [ ] RED: rewrite `err_move.kiln` as `## error: moved` — a moved name then used at: index, `push`, `clear`, `len`, field (`s.x`), `&x` borrow, a second move (seven lines, one substring; a buf and a struct each, region-wrapped).
- [ ] RED: `err_movestatic.kiln` (`static values do not move` — `grow(log);` with top-level `buf log;` and `fn grow(b buf)`); `err_selfmove.kiln` (`into itself` — `p = p;`); `err_borrowassign.kiln` (`cannot be assigned to` — inside `fn f(&mut b) -> int { let t = buf in r; b = t; return 0; }`... `r` is not in scope in a callee: use a region wrapper `region rr { ... }` around the two lines — a bare-name RHS parses today, `clone` does not exist yet); `err_arrmove.kiln` (`arrays cannot be moved or assigned` — `let a2 = a;` on an array, and `take(a);` to a `buf`-param fn).
- [ ] Implement; re-bless any golden whose phase-2 wording moved (`bparam.s` etc. only if emission changed; error cases have no goldens).
- [ ] GREEN full suite; double build; `make check`; ledger; commit `kiln: move tracking and the use-after-move error`.

### Task 3: Branches, loops and the rebind region rule

**Files:**
- Modify: `src/kiln/check.c` (snapshot machinery: `int mvsp; int mvsnap[1024];` (16 levels x 64) with push/pop around `NIf` arms — copy `mvstate` in, check then-arm, stash its `mvstate` aside (a scratch `mvsave[64]`), restore the snapshot, check the else-arm, union at the join: `mvstate[i] = thenMoved || elseMoved` (an absent else is the entry state on the skip path — which the union already covers). Exiting arms contribute nothing (the spec's rule): an arm counts as exiting only when control provably does not reach the join — its top-level statement list ENDS in `return`/`break`/`continue`, or ends in an `if`/`if`-`else` whose arms all recursively exit; anything else conservatively contributes its end state (so a mid-arm `return` followed by more statements still poisons — document that conservatism in a code comment and a NOTES line). Loops: before the body record `mvbody[64]` zeroed; global `int chk_ifn` (arms entered, +1/-1 around `NIf` arms) and `int chk_top` (1 while checking the loop body's direct statement list, 0 inside any arm or nested control); a move sets `mvbody[i]`; a rebind at `chk_top && !chk_ifn` clears `mvstate[i] = LIVE; mvbody[i] = 0`; at loop exit `mvstate[i] = MOVED` where `mvbody[i]`. Rebind region rule in the compound `NAssign` path: current `regchkn` must equal `mvdep` of the target (and of the RHS bare name); violation: `'%s' does not live long enough: rebind it in its own region`)
- Test: `tests/kiln/branchok.kiln`, `tests/kiln/loopreown.kiln`, `tests/kiln/err_movebranch.kiln`, `tests/kiln/err_loopmove.kiln`, `tests/kiln/err_rebinddeep.kiln`

**Interfaces:**
- Consumes: Task 2's table and helpers.
- Produces: the final join/loop rules (the spec's Checker section, end to end); milestone-ready semantics for Task 4's `shapes` cases.

- [ ] RED: `branchok.kiln` — `## expect: 4\n`: `let c = 1;` and `if c` (the checker is static: a literal condition is still a branch): an arm that moves a struct into `fn take(p Point) -> int` then `return`s does not poison the name after the `if`; a second struct survives both arms re-owning it (`p = Point { 2, 1 } in r;` in each) and prints `p.x + p.y` (4) after the join. Expect FAIL (no snapshots yet: the first arm's move poisons today).
- [ ] RED: `loopreown.kiln` — `## expect: 3\n`: `while c > 0 { take(p); p = Point { 3, 1 } in r; c = c - 1; } putchar(48 + p.x);` — the top-level rebind keeps `p` live after the loop. Expect FAIL on the current checker (no loop rule; the body move poisons line-by-line today).
- [ ] RED: `err_movebranch.kiln` (`moved` — `if c { take(p); } ... putchar(len p)`); `err_loopmove.kiln` (`moved` — body moves, use after the loop); `err_rebinddeep.kiln` (`live long enough` — outer `region outer` binds `p`, `region inner` writes `p = Point { 1, 2 } in inner;`).
- [ ] Implement; the condition of an `if`/`while` is checked against the entry state before any snapshot.
- [ ] GREEN full suite (phase-2 positives unaffected: `err_useafter.kiln` and friends keep firing); `--bless` if emission of any case shifted (it should not — moves emit words only); double build; `make check`; `docs/NOTES-kiln.md` line for the union-join + exiting-arm conservatism ruling; ledger; commit `kiln: branch joins, loop rules, the rebind region rule`.

### Task 4: `clone` — the only copy — and the milestone

**Files:**
- Modify: `src/kiln/check.c` (`NClone`: operand resolved `NVar` (parse did it), `clone wants a buf, struct or array` for scalars/borrows-as-kinds; `clone wants an owned value` for a borrow parameter or static target; `mv_use` first (`clone wants a live value: '%s' was moved (line %d)` for the moved case — via `mv_use`-adjacent special wording); `in` names the innermost region (the NArrNew block); `NLet` with `NClone` init binds kind = source kind (arrays: copy `size`, `size * elemsize` fit-check like `NArrNew`'s pool check); `NClone` at an argument position is legal (checked through the owned-param path))
- Modify: `src/kiln/emit.c` (`emit_clone(nd)`: sizes — Buf: fresh header 12 bytes from `DCUR` + a block of the source's `cap` from `DGROW` (never rewound, like push growth; OOM-check the DGROW bump against `DCUR` the way `emit_alloc` does the other direction), word-copy `len` bytes' worth rounded up plus header `{len, cap, block}`; struct/array-of-int: word loop of `4*n`; byte array: byte loop; leave the new base/header in r0 (so `let`, argument, and rebind positions all ride the existing stores); register the clone copy loops per-function like `emit_push`'s blocks)
- Test: `tests/kiln/clone.kiln`, `tests/kiln/shapes.kiln` (the milestone), `tests/kiln/err_shapesdouble.kiln`, `tests/kiln/err_clonemoved.kiln`, `tests/kiln/err_clonekind.kiln`

**Interfaces:**
- Consumes: the move table (Tasks 2-3), struct emission (Task 1).
- Produces: the milestone pair; `clone` end to end.

- [ ] RED: `clone.kiln` — `## expect: ABAB 3 9\n`: a Buf with `A B` pushed, `let c2 = clone b in r;` then `push c2, 65` past the clone's own list — assert the source still reads `A B` at `len 2` (review-focus line 5: independent growth) and the clone reads `A B A`; a struct clone with one field changed; `let a2 = clone a in r;` on `[byte; 4]`, print `a2[3]` and `len a2` (9 = 48+... keep the expect literal to what runs). Expect FAIL (`clone wants`/not parsed).
- [ ] RED: `shapes.kiln` (the milestone) — `## expect: 10 24 7\n` style: three structs (`Point`, `Size`, `Tag`), literals, fields computed, `fn area(s Size, &Point origin) -> int`, a Buf of labels moved into a printer `fn emit(t Tag, out buf) -> int`, a clone feeding a second use, regions nested two deep — a program using everything phase 3 adds, printing deterministic sums. `err_shapesdouble.kiln` — `## error: moved`: the same shape, then `emit(t, out); ... putchar(t.w);` (double use through a field read).
- [ ] RED: `err_clonemoved.kiln` (`moved` — `clone p in r;` after `p` moved); `err_clonekind.kiln` (`clone wants` — `clone n in r;` on an int local).
- [ ] Implement.
- [ ] GREEN full suite; `--bless` (new goldens `clone.s shapes.s`); double build byte-identical; `make check`; ASAN/UBSAN over every case plus the 3000-case token soup (the phase-2 driver, leaks off); ledger; commit `kiln: clone, the only copy, and the shapes milestone`.

### Task 5: Phase gates — self-hosting identity and the board

**Files:**
- No source changes unless a gate fails; docs: `docs/NOTES-kiln.md`, `docs/HANDOVER.md` (the phase-3 entry replacing 0j's "next: phase 3"), `docs/architecture.md` (a Kiln line for the move-table invariant if the review says it earns one), ledger final.

- [ ] PC gates at the phase head, all of them, in order: full `check_kiln.py --pc`; `--bless` with an empty diff (goldens settled); `root/bin/kiln.bin` double build byte-identical; `make check`; `make ref` + `check_ref.py` (the phase-1 byte-identity of `cc` is untouched but the triage table demands it after compiler-adjacent work); ASAN/UBSAN + soup once more.
- [ ] Board (owner pre-authorized; `$T2DOS_PORT`/`tools/board.py`, one program on the port): push `src/kiln/*.c` + `kiln.h` to `/src/kiln`, rebuild with the board cc in the Makefile's **sorted** source order (`cc -I /lib -I /src/kiln -o /src/kiln2.bin /src/kiln/check.c /src/kiln/emit.c /src/kiln/lex.c /src/kiln/main.c /src/kiln/parse.c /src/kiln/state.c`), `fetch` and `cmp` against `root/bin/kiln.bin` — byte-identical is the self-hosting fixed point; then compile `shapes.kiln` on the board and run it, expect the same output as qemu.
- [ ] Whole-phase review package (range = phase-3 commits only) and ledger close; commit `kiln: phase 3 gates - byte-identical self-host and shapes on hardware`.

## Self-review notes (what later phases own, deliberately absent here)

Struct-typed statics and `argc`/`arg` prelude (phase 4 editor), moves through returns (still refused — the escape rule forbids the value anyway), arrays-of-structs and compound fields (refused by construction), nested structs, runtime poisoning, dataflow refinements of the loop rule, unchecked-index relaxation, PSRAM placement.
