# Kiln phase 7 (aggregates: nested structs, arrays of structs) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Struct fields may BE already-defined structs and arrays may hold structs (`[Point; 8]`), under pure value semantics: word-granular byte ranges, copied by words, never owning region memory.

**Architecture:** One type model with richer numbers, no parallel paths: field Syms gain byte offsets/sizes and `SDef` a computed `size`; a struct place is (root symbol, byte offset) everywhere; NArrNew's `val` becomes the element BYTE size (1 / 4 / `d->size`) so the sizing sites need no new cases. Parser, checker and emitter each gain the `KArrStruct` / struct-place cases.

**Tech Stack:** C (the kiln compiler, `src/kiln/`), its own test corpus (`tests/kiln/`), python checkers (`tools/`), qemu-arm harness (`host_linux`).

**Spec:** `docs/superpowers/specs/2026-12-06-kiln-phase7-aggregates-design.md` — binding authority; it already carries the builder-check corrections. Read it fully before starting; the Semantics numbering below refers to it.

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c`, `tests/edit/golden/**`, every EXISTING `tests/kiln/golden/*.s`. `src/kiln/prelude.kiln` untouched. Only `src/kiln/{kiln.h,parse.c,check.c,emit.c}` + `src/kiln/apps/edit.kiln` (Task 5) + `tests/kiln/**` + docs change across the phase.
- Byte-identity: no emitted byte moves for programs legal before this phase. Proven per task: `--bless` diff shows goldens ADDITIONS only; `root/bin/editk.bin` keeps sha256 prefix `227f09f8` (until Task 5 legitimately changes it); `python3 tools/check_ref.py` stays `identical: 38, different: 0`.
- Every change to `src/kiln` must survive the committed cc: `make` rebuilds `root/bin/kiln.bin` (bootstrap check). New C stays in the cc subset (`kiln.h:8-11`): no switch, no static, no goto, no do-while, no floating point; declarations at function top.
- Existing error wording is untouched; new refusals get NEW messages per the spec's wordings. Refuse-cases pin `## error:` substrings; goldened cases pin `## expect:`.
- No existing case's expected string changes. If a case seems to need one, the change is wrong - stop and report.
- Line anchors below are from main `50fc525`/spec `36b84df`; re-find by the quoted code, anchors drift as tasks land.
- Suite at phase start: `python3 tools/check_kiln.py --pc` -> `ok: 143 case(s)`.
- Board legs (`--selfhost`, `--board`) are NOT part of any task: controller-run, owner-gated.

## Review Focus

- A program legal before the phase must emit identical asm - every task's bless-diff and `editk.bin` sha pins it (most likely bite: field offset `4*i` vs byte-offset formatting drift).
- A dot/index path must NOT bypass region or move checks: a field path into a CLOSED region, or through a MOVED struct root, refuses with today's wording - pinned by `nested_deep` and the untouched `reuse_poison`/moved-refusal controls.
- Refusal wording must not promise `clone` of places (it does not exist): `err_placelet`'s message is pinned to the fields/`&` wording verbatim.
- Struct arrays must compute with BYTE sizes - pool fit, region alloc, clone width, syscall lend: pinned by `arrstruct_clone` (copied data intact) and `err_arrbig` (a too-large struct array refused by the fit check that today divides by `val`).
- The postfix restructure must change no existing parse: every existing `arr.kiln`/buf golden unmoved, and `a[i].x` parses only via the new chain.

---

### Task 1: Nested fields - layout, literals, reads

**Files:**
- Modify: `src/kiln/kiln.h` (KArrStruct + SDef.size), `src/kiln/parse.c`, `src/kiln/check.c`, `src/kiln/emit.c`
- Create: `tests/kiln/nested_read.kiln`, `tests/kiln/nested_static.kiln`, `tests/kiln/err_fieldkind.kiln`, `tests/kiln/err_fieldfwd.kiln`, `tests/kiln/err_litfield.kiln`, `tests/kiln/err_structscalar.kiln`, `tests/kiln/err_placelet.kiln` (+ goldens for the two run cases)

**Interfaces:**
- Consumes: nothing from other tasks.
- Produces: `struct SDef { ...; int size; }`; field Syms with `kind` (`KStruct` + `sdef` when nested), `off` = BYTE offset, `size` = byte size; `nd->sym` on NDot = the field Sym (emit reads `sym->off`); struct literals construct nested values; refuse messages (Semantics 1, 3, 10) whose substrings the err-cases pin. Task 2 chains stores and borrows onto the same NDot resolution; Task 3 adds `KArrStruct 11` uses of the same `SDef.size`.

- [ ] **Step 1: Write the failing cases.** Two run cases (goldened) and five refuse cases. Programs per the spec's Tests section; exact syntax: literals are `Name { v1, v2 }` (+ ` in r` only where a `let` binds). `nested_read.kiln`: `struct Inner { int x; int y; }` and `struct Outer { Inner i; int n; }`, `let o = Outer { Inner { 1, 2 }, 5 } in r;`, print `o.i.y` and `o.n` (deterministic `## expect:` digits/letters via `put_int`/`putchar`). `nested_static.kiln`: file-scope `Outer g;` static, read its fields (zeroes), store via Task-less scalar reads only IF legal - reads only, stores land in Task 2. Refuses with pinned substrings: `err_fieldkind` (`buf b;` field - substring from Semantics 1's wording: `already-defined struct`), `err_fieldfwd` (field type named before its struct is defined - same wording), `err_litfield` (scalar field given `Inner { 1, 2 }`, a second leg gives a struct field a bare `3` - wording from Semantics 10: struct field wants a value of its type; pin a stable substring), `err_structscalar` (`put_int(o.i)` - Semantics 3 wording, pin `take a field of it`), `err_placelet` (`let q = o.i;` - SAME family but the wording must point at fields and `&` and must NOT contain the word `clone`; pin an exact substring you read from your implementation's message, and keep the wording in the case's comment).
- [ ] **Step 2: Red.** `make && python3 tools/check_kiln.py --pc` - the seven new cases fail at PARSE (`a struct field wants int or byte` / `cannot take a field of this` era). Paste the tails.
- [ ] **Step 3: kiln.h.** `#define KArrStruct 11` (next free after `KStructB 10`; Task 3 uses it, stamp it now with a comment naming struct arrays). `struct SDef` gains `int size;` - one member per declaration rules don't apply to SDef (it's not `Node`), plain add.
- [ ] **Step 4: parse.c struct definitions.** In the struct-def loop (anchor: `a struct field wants int or byte`, ~:355): a TId field type resolving via the existing `def_find` (kiln.h ~:211) to an SDef is legal; refuse everything else with ONE grown message (Semantics 1 wording). Stamp each field Sym as it links: scalars keep kind 0-ish today - set `size = 4`; nested: `kind = KStruct`, `sdef = d2`, `size = d2->size`; `off` = running byte offset for every field (replace the index in `sym_link(d->fields, name, d->nfields, 0)` with the running byte offset; `field_index` counts positions and must NOT change). Set `d->size` before the closing brace; `nfields` stays arity truth.
- [ ] **Step 5: parse.c sizes.** Statics (anchor `s->size = 4 * d->nfields;` ~:176) and both struct-param sites (~:863, ~:896): `d->size`. (For old structs the values are equal - byte-identity is Task-step-proven.)
- [ ] **Step 6: Nested literal parse.** Where literal ARGS are parsed (find by the `Name {` literal production feeding NStructNew): an argument that is a TId resolving to an SDef followed by `{` parses recursively as a BARE nested literal (no ` in`). Same node shape as the outer literal minus the region name.
- [ ] **Step 7: check.c NDot resolution.** NDot arm (anchor `cannot take a field of this`, ~:885): base may be NVar (as today) OR NDot (nested chain); resolve the field's Sym through the base's sdef (`field_index` to locate, then take the FIELD SYM - walk `d->fields` to the index, or grow `field_index` to return the Sym via a second function matching the house pattern of adjacent lookup loops); region + `mv_use` run on the ROOT symbol (walk `nd->a` down through NDot to the NVar); stamp `nd->sym` = field Sym (keep `nd->val = i` as-is for the store arm). Result type: the field's - struct fields make the NDot's `tk` KStruct with `sdef` reachable via `nd->sym->sdef` (check how `expr_kind` computes from nodes and extend consistently).
- [ ] **Step 8: Scalar-place + let-value refusals.** A struct-typed expression reaching a scalar consumer reports Semantics 3's message (`... take a field of it`); the `let`-value position reports the fields/`&` wording of Semantics Non-goals (no `clone` in it). Put the checks where scalar-ness of a value is enforced (arithmetic/arg site(s) the `expr_kind` result feeds; the NLet value path ~:1119+) - refuse, don't coerce.
- [ ] **Step 9: check_struct_lit nested.** Anchor `struct field wants an int` (~:654-656): a STRUCT-typed field's value must be an NStructNew whose sdef equals the field's (recursive `check_struct_lit` on it); scalar fields keep today's `KScalar` rule verbatim; arity (:647) unchanged. Set the NStructNew's own `sdef`/size where literal kinds are judged (anchor `check_struct_lit` callers, `nd->sym->sdef = d` at ~:1136).
- [ ] **Step 10: check.c size site.** `nd->sym->size = 4 * d->nfields` (~:1136): `d->size`.
- [ ] **Step 11: emit.c.** Field load (anchor `ldr r0, [r0, #%d]` with `4 * e->val`, ~:537): byte offset from `e->sym->off` (fall back to today's path if `sym` is null - it must not be; a `sym`-less NDot reaching emit is a checker gap: refuse loudly, do not silently fall back). Literal alloc `emit_bump(4 * d->nfields)` (~:184) and struct-literal emit (~:529): `d->size`. `emit_fields` (anchor the `off = off + 4` loop ~:159-173): advance by the field's byte size; a struct-typed field's nested literal emits its words AT `[base, #off]` (recursive call with the base register and field offset - the same words-into-memory pattern as today's per-field `str`).
- [ ] **Step 12: Green.** `make && python3 tools/check_kiln.py --pc` -> `ok: 150 case(s)`; new goldens exist for the two run cases and run correct under qemu.
- [ ] **Step 13: Tripwires.** `--bless` moves NO tracked golden (additions only); `sha256sum root/bin/editk.bin | cut -c1-8` == `227f09f8`; `python3 tools/check_edit.py --pc` and `--kiln` (ok: 14 each); `make check` rc 0; `python3 tools/check_ref.py` 38/0.
- [ ] **Step 14: Commit** `kiln: nested struct fields - byte-offset layout, nested literals, paths read through the root`

### Task 2: Writes reach through paths - stores, place stores, borrows

**Files:**
- Modify: `src/kiln/check.c`, `src/kiln/emit.c`
- Create: `tests/kiln/nested_write.kiln`, `tests/kiln/nested_deep.kiln`, `tests/kiln/nested_param.kiln`, `tests/kiln/nested_place_store.kiln` (+ goldens)

**Interfaces:**
- Consumes: Task 1's NDot resolution (`nd->sym` = field Sym, root-based region/mv), `SDef.size`, byte-offset fields.
- Produces: chained stores (any depth), whole-place stores (`place = Name { ... };` - bare literal), `&`-of-place parsing+checking+emit. Task 3 reuses ALL of it for `a[i]` places: the borrow/store paths must take their (root, offset) from the SAME resolution Task 1/2 use, not from NVar-only assumptions.

- [ ] **Step 1: Failing cases** (5 files: 4 goldened + 1 refuse -> suite 155). `nested_write.kiln`: 2-level, `o.i.x = 7;` then print. `nested_deep.kiln`: 3-level chain (`struct C { int v; }` first, then `B { C c; }`, then `A { B b; }` - definition order rule), chained store through 2 dots, print; plus a comment-documented (NOT asserted) note that a path into a closed region refuses (today's wording - Task 1's root resolution owns it). `nested_param.kiln`: a borrow param of struct type called as `show(o, &o.i);`, prints through it - copy the `&` param syntax from an existing borrow case in tests/kiln (grep for `&` in a fn signature). Its `## error:` twin `err_borrowstore.kiln`: a fn with the immutable `&` param stores through `&i` - pin the EXISTING immutability refusal wording (grep check.c's immutability message first; do NOT invent new wording). `nested_place_store.kiln`: `o.i = Inner { 7, 8 };` (bare literal), print both fields.
- [ ] **Step 2: Red** (tails pasted): the dot-chain store cases die today with `no such name` (store arm requires NVar base - anchor ~:932-938); `&o.i` dies at TRef parse (`expected ')', got '.'`).
- [ ] **Step 3: TRef parse.** TRef arm (anchor the bare-TId `&name` production ~:388-396): after the TId, accept the same postfix dot-chains `parse_primary` uses (call the existing dot-suffix loop - do NOT restructure `[` yet; Task 3 generalizes). Node shape unchanged (NBorrow/whatever today's `&` produces, with the chain beneath).
- [ ] **Step 4: Store arm chains.** Store/assign arm (anchor ~:930-968, requires NVar at :932): resolve ROOT like the NDot read (Task 1's resolution - reuse the same code path/helper); field offset for the FINAL dot comes off the stamped field Sym (keep/extend the `nd->b->val` stamp if the plan's Task-1 fallback made that simpler; either way emit reads byte offsets); struct-typed place: RHS must be a bare NStructNew with matching `sdef` (reuse `check_struct_lit` arity+types), stamped for emit; scalar place: today's rules verbatim; every pre-existing refusal (non-place targets, moved names, immutability) keeps its exact wording and still fires first where it fired before.
- [ ] **Step 5: Borrow checking.** NBorrow resolver (anchor ~:849-864, resolves by name string): accept a resolved place chain; base `sdef` for `KStructB` arg-fit (:427-533) comes from the path's field; immutability reads off the ROOT Sym (already the resolved base - verify a path's root is what the existing `ismut` reads use).
- [ ] **Step 6: Emit.** Field store (anchor `str r0, [r1, #%d]` + `4 * nd->b->val`, ~:236): byte offset off the stamped Sym - emitted TEXT must be identical for old flat structs (goldens prove). Whole-place store: word-copy the literal's `d->size` bytes into `[base, #off]` (reuse the clone/emit_fields word-copy shape; source = the literal emitted into... choose the literal's construction site - simplest coherent: emit the literal's fields directly at the DESTINATION place (emit_fields already takes a base); no temp bump needed unless the checker demands otherwise, document what you chose). NBorrow emit (anchor `var_base` only, ~:521-524): base + `addw` offset.
- [ ] **Step 7: Green** -> `ok: 155 case(s)`.
- [ ] **Step 8: Tripwires** (Task 1 step 13 list, same values).
- [ ] **Step 9: Commit** `kiln: writes reach through paths - chained stores, whole-place literal stores, borrows of places`

### Task 3: Arrays of structs

**Files:**
- Modify: `src/kiln/parse.c`, `src/kiln/check.c`, `src/kiln/emit.c`
- Create: `tests/kiln/arrstruct_basic.kiln`, `tests/kiln/arrstruct_store.kiln`, `tests/kiln/arrstruct_place.kiln`, `tests/kiln/arrstruct_clone.kiln`, `tests/kiln/err_arrstructfwd.kiln`, `tests/kiln/err_elemlet.kiln`, `tests/kiln/err_sdefmismatch.kiln`, `tests/kiln/err_arrbig.kiln` (+ goldens for the four run cases)

**Interfaces:**
- Consumes: Task 1 (SDef.size, field-Sym offsets, place resolution), Task 2 (store/borrow/emit place machinery).
- Produces: `KArrStruct` symbols (`kind 11`, `size` = ELEMENT COUNT, `sdef`); element places as (root, offset) chains - everything downstream (mv, region, len, bounds) already speaks this by Tasks 1-2.

- [ ] **Step 1: Failing cases.** `arrstruct_basic.kiln`: `let a = [P; 4] in r;` (P = 2-word struct), write `a[1].x = 3;`, read fields back, `len(a)` -> 4. `arrstruct_store.kiln`: `a[i] = P { 3, 4 };` via a RUNTIME `i` (phase-6 non-foldable pattern: `let i = 0; i = i + 2;`), print through `a[i].y` with the SAME `i`. `arrstruct_place.kiln`: `&a[1]` at a P-borrow param, prints. `arrstruct_clone.kiln`: a region binds+writes a `[P; 3]`, then re-binds via the array-CLONE path (`reuse_clonearr.kiln` pins its shape - follow that case's actual clone syntax) in a fresh region; print copied values from the clone (proves the clone's byte width uses struct sizes - a 4-vs-8-byte bug shows here). Refuses: `err_arrstructfwd` (`[Later; 2]` before `Later` is defined - the grown element-type message family), `err_elemlet` (`let p = a[0];` - SAME fields/`&` wording as err_placelet, pinned), `err_sdefmismatch` (a `P` literal stored into a `Q`-typed slot - pin the sdef-refusal wording your Task-2 store arm produces), `err_arrbig` (the pool-fit refusal `does not fit the pool`: read POOL in kiln.h and pick a `[P; N]` count whose BYTE size exceeds it - today's fit divides POOL by `val`, so this case proves `val` became the struct's byte size).
- [ ] **Step 2: Red** tails.
- [ ] **Step 3: Postfix chains.** `a[i].x` fails today (`expected ';', got '.'` - the `[` loop lives in `parse_un` ~:538-547 AFTER `parse_primary`'s dots): restructure the postfix handling so after `[` a `.` (and after `.` a `[`) can follow until neither does. Same node kinds and same consumption order as today for existing programs (existing goldens are the proof; `a[i]`-alone and every buf/array case must parse identically). Extend the TRef arm's postfix acceptance to `&a[i]` / `&a[i].x` the same way.
- [ ] **Step 4: parse.c `[` arm.** Element-type position (anchor `an array wants byte or int` ~:401-403): a TId resolving via `def_find` = element struct; stamp `nd->val = d->size` (Semantics 5: `val` is now the element BYTE size - byte 1, int 4, struct `d->size`) and `nd->s2 =` the type name (`s` stays the region name; `parse_let` overwrites `s` at ~:655-659). The NArrNew-let symbol stamp (anchor `v->val == 1 ? KArrByte : KArrInt` ~:676-678 and check.c expr_kind ~:562): when `s2` is set, `kind = KArrStruct`, `s->sdef = def_find(v->s2)`; byte/int unchanged. Grown message for undefined struct names (err_arrstructfwd).
- [ ] **Step 5: check.c places.** NIndex arm (anchor `cannot index this` kind gate ~:1099-1101): `KArrStruct` joins; the result is a struct place - same resolution shape as NDot (root + byte offset: index*`sdef->size` + field off), region/mv on the root. Store/borrow paths from Task 2 accept it wherever they take a place (they must need only the (root, offset) extension). Element as `let` value / scalar: Task 1's refusals (err_elemlet pins the array wording path).
- [ ] **Step 6: check.c sizes/limits.** The builder-check audit list - judge each, KArrStruct case where an element size is read: len arm (:1206-1218), borrow `lim` (:380-386), the array-clone fit (:1164, works via `val`/`sdef` - VERIFY, do not blind-edit), pool fit :1141-1142 (same), the KArrByte/KArrInt switch sites check.c :231 :273 :609 :842 :855 :873 :982 :1161 - each gets EITHER a real struct case OR an explicit refusal with the right words (a refusal-list stays a refusal-list saying NO with today's message unless Semantics demands otherwise; document each judgement in the report).
- [ ] **Step 7: emit.c.** Index load scaling (anchor the `* 4` in the NVar NIndex arm ~:539-560) and index STORE scaling (~:271): element byte size (`val`/`sdef->size`) - int arrays still x4, byte x1 (existing goldens prove). `emit_bounds` UNTOUCHED (element count). Clone `sz` (anchor `sz = s->size; if (s->kind == KArrInt) sz = 4 * s->size;` ~:400-401): struct arrays `size * sdef->size`. Syscall lend `lim * 4` (~:1221): `lim * esize`. emit switch sites :412 :556-562 judged as Step 6's list.
- [ ] **Step 8: Bounds pin.** Extend `arrstruct_basic` (or add a line): an out-of-range read pinned via `## expect:` with the `kiln: index out of bounds: N (length 4)` line (arr.kiln precedent: the trap prints to stdout).
- [ ] **Step 9: Green** -> `ok: 163 case(s)` (4 goldened incl. the bounds pin + 4 refuses).
- [ ] **Step 10: Tripwires** (same list).
- [ ] **Step 11: Commit** `kiln: arrays of structs - element byte sizes, element places, clone and lend at struct width`

### Task 4: Close-out - gates and docs

**Files:**
- Modify: `docs/NOTES-kiln.md`, `docs/HANDOVER.md`

**Interfaces:**
- Consumes: everything above. Produces: the phase record; no code.

- [ ] **Step 1: Full hygiene at head** (paste every tail): `make`; `check_kiln.py --pc`; `check_edit.py --pc` (2 board-only SKIPs are normal); `check_edit.py --kiln`; `make check`; `check_ref.py` 38/0; `san_kiln.sh`; `soup_kiln.py` with a FRESH seed (20261205/07/08/10/11 burned); goldens audit over the whole phase base `36b84df..HEAD`: `tests/kiln/golden` additions ONLY, zero `M`, `tests/edit/golden` EMPTY; shas: `editk.bin` == `227f09f8` (still - Task 5 hasn't run), `kiln.bin` new value + size recorded.
- [ ] **Step 2: NOTES-kiln.md** `## Current state (Phase 7 complete)` block after the Phase-6 block (structure per that block: what-landed bullets with commits, gates-at-head with real numbers, deferred-minors tail carried forward + anything this phase noticed, bench-state tail).
- [ ] **Step 3: HANDOVER.md** new `0s.` entry ABOVE `0r.` in 0r's style: spec/plan/branch/commits header, the rule in one sentence (value-semantics aggregates: struct fields are byte ranges; a struct place is (root, offset); arrays carry element byte size), the builder-check story (what it refuted and the fixes: `s2`/`val`=byte-size/emit_bounds-untouched/nested-literals-in), the full gate line, honest tail (board legs pending owner go-ahead; deferred minors incl. this phase's new ones).
- [ ] **Step 4: Commit** `kiln: phase 7 close-out - value-semantics aggregates land`

### Task 5: Dogfood - edit.kiln retune

**Files:**
- Modify: `src/kiln/apps/edit.kiln` ONLY
- Test: existing parity checkers only; NO new cases.

**Interfaces:**
- Consumes: phase-6 region-`let` reuse (the retune's whole point) - no phase-7 language needed.
- Produces: `root/bin/editk.bin` REBUILT from retuned source; new sha recorded. `tests/edit/golden/**` and `src/userland/edit.c` remain FROZEN truth.

- [ ] **Step 1: Inventory the renames.** `grep -n 'let s0\|let s1\|on2\|[a-z][0-9] *=' src/kiln/apps/edit.kiln` (adjust the pattern) - list every sibling-region rename phase 6 forced (the `0m`/`0r` notes name `s0`/`s1`, `on2`, five regions).
- [ ] **Step 2: Retune.** Reuse the natural names once their region closed; behavior and structure otherwise unchanged; keep the file inside the language subset the board's cc compiles.
- [ ] **Step 3: Parity.** `make` (bootstrap rebuild) then `python3 tools/check_edit.py --pc` (ok: 14, the 2 SKIPs normal) AND `--kiln` (ok: 14, byte-equal streams). `tests/edit/golden` untouched; C `edit.bin` untouched. Record the NEW `editk.bin` sha+size (it moves - expected, unlike Tasks 1-3; the phase's byte-identity claim covers PROGRAMS that don't use new syntax, and editk.bin's stream parity is what guards this one).
- [ ] **Step 4: Commit** `kiln: edit.kiln dogfood retune - closed regions free their names`

## After the plan (controller, not a task)

Owner-gated board legs at final head: `check_toolchain.py --selfhost` -> SEVEN IDENTICAL (mandatory, `src/kiln` moved), `check_edit.py --board` full sweep twice; then docs' gate lines refreshed with board numbers and the integration menu.
