# Kiln phase 4a: the editor's language surface and the prelude — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Land `const`, struct statics, the two verified string-literal holes, and the embedded prelude (mechanism + batch-1 helpers), closing with the `termprog.kiln` milestone and the full phase gate list.

**Architecture:** All language work stays in the four-file compiler (`parse.c` → `check.c` → `emit.c`, `main.c` driver). The prelude is a Kiln source (`src/kiln/prelude.kiln`) converted to a committed C byte array by a PC-only generator and checked by the driver as an implicit first source file; emission then drops prelude functions the user program never reaches. No new files in the compiler itself.

**Tech Stack:** C in the committed-`cc` subset; Python 3 for `tools/`; the repo's `as`/`ld`; qemu-arm + `host_linux` for tests; the RP2350 board for the final fixed point.

**Spec:** docs/superpowers/specs/2026-12-02-kiln-phase4a-prelude-design.md (owner-approved 2026-12-02 — read it with this plan; where they differ, the spec wins and the plan is fixed)

## Global Constraints

- `src/kiln/*.c` stay inside the committed-`cc` subset: plain globals, `int`/`char *` returns only, one pointer per declaration line, no `a->b->c` chains, no `static`, no multi-dimensional arrays. `make` rebuilding `root/bin/kiln.bin` is the proof; the board rebuild repeats it.
- All 77 existing suite cases keep passing; all existing goldens stay **byte-identical** (a perturbed golden means new code changed old emission — fix the code). New positives bless only their own `.s`.
- Every `## error:` case must fail BOTH `kiln` and `kiln -S`; `## error:` matches a stderr substring; kerr prefixes stderr with the source name — a case's substring must not collide with its own filename.
- Pinned messages (character-exact): `'<n>' is a const: it cannot be assigned to`, `'<n>' is not defined before this const`, `cannot mutably borrow a string literal` (substring `string literal`), `no such struct 'Point'` for a pre-definition `Point o;` (existing wording), prelude error lines begin `prelude:`.
- Before every commit that touches `src/kiln/`: focused case, full `python3 tools/check_kiln.py --pc`, `root/bin/kiln.bin` double build byte-identical (force it: remove the target before both builds, `cmp`), `make check` green.
- Git: work on `kiln-p1`; never merge to `main`, never push (owner, standing). Board runs are owner-authorized; one program per port; `$T2DOS_PORT`/by-id rules and stop-and-report on hangs per AGENTS.md.

## Review Focus

Failure classes the spec implies that no single task's happy path tests — each line gets its pin in the named task:

1. A region `Buf` bound from a literal must be a **copy**, not an alias of `.Ldata` — pushing to it must never rewrite the program's literal image (Task 3 pushes into a bound literal).
2. A program that calls **no prelude function** must emit byte-identically to the same program with no prelude at all — every existing golden is this pin (Task 4); the reachability drop must not become a reachability *rewrite*.
3. Prelude statics and user statics must **share the static area without collision** — `parse_program`'s `statoff = 8` reset must only run on the prelude pass' successor not re-zeroing (Task 4 pins with a user-static + called-prelude case against its golden).
4. `const` folding must be invisible to the move table and assignment paths — assignment reports the const message, not a scalar-store success (Task 1).
5. A struct static must read **zero-initialised before any store** (the `.Ldata` image must carry its words) (Task 2).
6. `append_int` must handle `0` and negatives in one place every digit loop shares (Task 5 pins both).

---

### Task 1: `const` — folded integer definitions

**Files:**
- Modify: `src/kiln/lex.c` (`const` joins the soft-word/reserved handling — it is a hard keyword here: add to `reserved()` in parse.c's reserved word set and lex as TId with a name check, matching how `len`-family words are handled today)
- Modify: `src/kiln/parse.c` (file-scope `const` parse in `parse_program`'s top loop, before `stat_type()` consults the next token; fold of the init expr; `KConst` into the static table with `val` + `line`)
- Modify: `src/kiln/check.c` (NVar resolution folds `KConst` to `NInt` via `amalloc`; `NAssign` target check refuses a const BEFORE resolution folds it away; forward-reference refusal compares use line vs const line)
- Test: `tests/kiln/constok.kiln`, `tests/kiln/err_constassign.kiln`, `tests/kiln/err_constfwd.kiln`, `tests/kiln/err_constredef.kiln`

**Interfaces:**
- Consumes: nothing from other tasks.
- Produces: `KConst` Sym kind (`kiln.h`, next free kind number) with `val` = folded value, `line` = definition line; a const name resolves ONLY through the fold — `check.c` and `emit.c` never see `KConst` in expressions. Task 6's `termprog.kiln` uses consts for key codes.

- [ ] **Step 1: RED** — `constok.kiln`: `const UP = 1000; const DOWN = UP + 1; const NEG = 0 - 5;` a `fn` returning `UP % 10 - (0 - NEG)` (folds to 5) and a `while` guarded by a const; print via `putchar(48 + n)`; `## expect: 5\n`. Error cases: `err_constassign.kiln` (pin `is a const`, `UP = 2;`), `err_constfwd.kiln` (pin `not defined before this const`, use `LATER` in a fold BEFORE its definition), `err_constredef.kiln` (pin `redefinition`, `const X = 1; const X = 2;`). Run `python3 tools/check_kiln.py --pc const` — all four must FAIL (today `const` is a parse error at file scope).
- [ ] **Step 2: Implement** — parse: at file scope, TId `const` → `const NAME = <fold expr>;` where the expr is int literals, already-defined const names, `+ - * / %` and parentheses, folded at parse (a later const is NOT yet in the table — the CHECK-side forward message needs the use to survive to check, so record the forward name as a fold-pending `NVar` instead of erroring at parse); division by a zero-valued fold → perr `cannot divide by zero in a const`. `reserved()` gains `const` (all name positions: params, let, statics — the checks that read like `!strcmp(pn, "len")`).
- [ ] **Step 3: Check-side** — in the NVar arm, a `KConst` sym produces a fresh folded `NInt` (clone its value, line preserved); before that fold, the `NAssign` target path refuses `KConst` with `'<n>' is a const: it cannot be assigned to`; the fold reports `'<n>' is not defined before this const` when `sym->line > nd->line`; a const name meeting `in`-less region syntax stays the existing parse error.
- [ ] **Step 4: GREEN** — `--pc const` passes; full suite green; existing goldens byte-identical; `constok.s` blessed as the only new golden.
- [ ] **Step 5: Gates + commit** — double build byte-identical, `make check`; commit `kiln: const definitions, folded before the checker`.

### Task 2: Struct statics

**Files:**
- Modify: `src/kiln/parse.c` (file-scope: a TId naming a declared struct begins `<T> name;` — `stat_type()` gains a `ty == 3` struct case via `def_find`; unknown-uppercase-name-before-def keeps producing the struct-named message: `no such struct '<T>'` when `def_find` misses AND the name is not `int`/`byte`/`buf`; bump `statoff` by `4 * nfields`)
- Modify: `src/kiln/emit.c` (the `.Ldata` image must carry the struct static's zero words — extend wherever static slots are emitted today)
- Modify: `src/kiln/check.c` (only what fresh eyes force: the NBorrow target and owned-param arms already handle `isstatic` by kind — verify `&o`/`&mut o` reach `KStructB`-style lending; extend a guard ONLY where a struct static trips the buf-shaped check)
- Test: `tests/kiln/structstat.kiln`, `tests/kiln/err_statstructnodef.kiln`

**Interfaces:**
- Consumes: Task 1 only as a neighbor (same parse loop).
- Produces: static `KStruct` Syms with `off` = `.Ldata` slot (4 words for a 2-field struct, zero-initialised); borrows of them (`&o`, `&mut o`) work at `&Point`/`&mut Point` params exactly like region-bound structs. Task 6 stores editor state through this.

- [ ] **Step 1: RED** — `structstat.kiln`: `struct Cursor { int r; int c; }`; `fn bump(&mut Cursor p) -> int { p.c = p.c + 1; return p.c; }`; static `Cursor cur;`; main prints `cur.r` (0 — proves zero init), `bump(&mut cur)` twice printing the result (1, 2), then `peek(&cur)` (read-only fn) printing `cur.c` (2); `## expect: 0 1 2 2\n`-style via `putchar` + spaces. `err_statstructnodef.kiln`: `Point o;` BEFORE `struct Point {...}` — pin `no such struct`. Expect both to FAIL today (the pre-definition case today says `is not a type here` — update that pinned substring honestly: the file-scope message names the struct now).
- [ ] **Step 2: Implement parse** — struct static as above; whole-struct moves/assigns of statics stay refused by the phase-3 rules unchanged (`static values do not move` at owned params; field-by-field for whole assigns).
- [ ] **Step 3: Emit zeros** — one `.word 0` per field in the static image (follow the existing static-buf image code path).
- [ ] **Step 4: GREEN + regression** — both cases pass. Static-struct borrows reach through regions: extend `structstat.kiln` to call `bump(&mut cur)` from inside a nested `region` as well (positive pin — probe verified statics at borrow params are legal from any region depth; there is no let-bound-borrow syntax, so no escape error is reachable). Whole-struct static move refusal: create `err_staticstructmove.kiln` (`grow(cur);` to a `Point`-owning param, pin `static values do not move`). Full suite; existing goldens byte-identical.
- [ ] **Step 5: Gates + commit** — double build, `make check`; commit `kiln: struct statics, zero-initialised and borrowable`.

### Task 3: String literals — bind and lend

**Files:**
- Modify: `src/kiln/parse.c` (`parse_stat`'s let path: `TStr` initialiser may be followed by `in Name`; a bare `NStr` at an argument position already parses)
- Modify: `src/kiln/check.c` (let-with-literal: bind `KBuf`, region rule via the `NLet` buf path (innermost region), size = literal's `val` for fit; the borrow-param loop: bare `NStr` arg at a `&` param → legal, non-moving, callee sees a string-borrow (index + `len` work); at a `&mut` param → `cannot mutably borrow a string literal`; at a scalar or owned param → the wants/this-is family mismatch)
- Modify: `src/kiln/emit.c` (let-with-literal: `emit_alloc`'s standard 256-byte fresh buf, copy the literal's bytes from `.Ldata` (the literal is already registered by the pre-walk), header `len` = byte count; borrow-arg: materialise `str_addr` — the existing literal-address path)
- Test: `tests/kiln/litbind.kiln`, `tests/kiln/litarg.kiln`, `tests/kiln/err_litmut.kiln`, `tests/kiln/err_litowned.kiln`

**Interfaces:**
- Consumes: nothing from Tasks 1–2.
- Produces: `KStr` answers at borrow params (kind exists since phase 1); `let b = "text" in r;` yields a normal `KBuf` (cap 256, `len` set) — pushable, indexable, `len`-able. Task 5's `print`/status-line idiom and Task 6's milestone call this.

- [ ] **Step 1: RED** — `litbind.kiln`: `region r { let b = "hi" in r; putchar(b[0]); putchar(48 + len b); push b, '!'; putchar(b[2]); putchar(48 + len b); }` → `## expect: h 2 ! 3\n` (exact spacing via putchar(32); proves copy-not-alias by pushing). `litarg.kiln`: `fn first(&s) -> int { return s[0]; }` + `fn sz(&s) -> int { return len s; }`; `putchar(first("A")); putchar(48 + sz("abc"));` → `A 3\n`. `err_litmut.kiln`: `fn add(&mut s) -> int { return 0; }` + `add("x");` → pin `string literal`. `err_litowned.kiln`: `fn eat(b buf) -> int { return 0; }` + `eat("x");` → pin the wants/this-is wording (write the expected substring from the message the implementation prints — pick a family member that does not occur in the filename). All four FAIL today (litbind: parse error; litarg: `pass & or &mut`; errs: not refused).
- [ ] **Step 2: Implement parse** (let-literal-`in`) **and check** (all four arms) **and emit** (copy + address). Escape rule: a literal is depth 0 — the borrow-arg check must not consult `region_open` for it; no move bookkeeping (`mv_use` is name-keyed, so it is already silent — verify).
- [ ] **Step 3: GREEN** + full suite + existing goldens byte-identical + bless the two new goldens.
- [ ] **Step 4: Gates + commit** — double build, `make check`; commit `kiln: string literals bind to region Bufs and lend at & params`.

### Task 4: Prelude mechanism — image, first pass, `prelude:` prefix, reachability

**Files:**
- Create: `tools/genprelude.py` (reads `src/kiln/prelude.kiln`, writes `src/kiln/prelude_img.c`: `char prelude_img[] = {<decimal bytes incl. trailing 0>};` — deterministic, one constant per line-group the C compilers can swallow; PC-only, never runs on the board)
- Create: `src/kiln/prelude.kiln` (seeded with batch-1 `print` ONLY: `fn print(&s) -> int { return write(1, s, len s); }` — Task 5 adds the rest)
- Create: `src/kiln/prelude_img.c` (committed generated file)
- Modify: `Makefile` (rule: regenerate `prelude_img.c` from `prelude.kiln`; add `src/kiln/prelude_img.c` to the host-kiln AND board `root/bin/kiln.bin` source lists; `make check` gains a leg: regenerate to a temp copy and diff against the committed file — the goldens' discipline)
- Modify: `src/kiln/kiln.h` (`extern char prelude_img[];`)
- Modify: `src/kiln/main.c` (before the user file: point `srcp` at `prelude_img`, reset the lexer line counter, run parse+check with the error source name set so prelude diagnostics start `prelude:`; a prelude error is FATAL for the whole run)
- Modify: `src/kiln/parse.c` (`statoff = 8` reset must not clobber prelude statics — reset only before the FIRST parse_program call; same question for any other reset-on-entry state the prelude pass legitimately claims: the literal chain, fn list chaining via `prevfns`)
- Modify: `src/kiln/emit.c` (mark-and-sweep from the user `main` by name through direct calls — user and prelude fns alike; emit only marked fns; user fns are always reachable from main or dead like today)
- Test: `tests/kiln/printcall.kiln` (a user program that prints a literal via the prelude — the golden shows `print`'s code present; and its own `.Ldata` offsets correct); reuse every existing case as the drop-the-whole-prelude pin

**Interfaces:**
- Consumes: Task 3's bare-literal-at-`&` (that is how `print("...")` compiles).
- Produces: the prelude pass (`prelude:` prefixed errors), `prelude_img`, reachability — Task 5 adds helpers into the seeded file with zero mechanism changes; a user fn colliding with a prelude name hits the existing redefinition path naturally.

- [ ] **Step 1: Mechanism spike check** — confirm `readfile`'s buffer contract (srcp, line) is the lexer's whole state; note kerr's source-name site (it exists — the file prefix in messages) and set it per pass.
- [ ] **Step 2: Write the generator + generated file + Makefile rule**, and verify `make` rebuilds `root/bin/kiln.bin` with the committed `cc` (bootstrap proof for the byte array initializer).
- [ ] **Step 3: RED** — `printcall.kiln`: `fn main() -> int { print("ok\n"); exit(0); }` — must compile only after the mechanism exists (today: `no such name 'print'`). `err_preldcollide.kiln`: a user `fn print(x) -> int { return 0; }` hitting the prelude's name — pin `redefinition` (the existing fn-redefinition path, both fns live in one list). Expect both to FAIL first.
- [ ] **Step 4: Implement** the driver pass, the `statoff`-reset guard, and reachability. Prelude pass order: parse → check (functions visible to the user pass); emission runs once over the merged fn list. One contract check the `print` body needs: `write(1, s, len s)` inside `print` passes a **borrow param** to the builtin's B/S position — verify that acceptance today (existing builtin-contract tests use literals/arrays); if the KRef var is refused, widen the builtin contract acceptance to a live string/array borrow var (bytes+len lending, same shape as the Task-3 literal arg) and pin it in `printcall`.
- [ ] **Step 5: GREEN + the invisible-prelude pins** — full suite green with EVERY existing golden byte-identical (that is the reachability proof for non-callers); `printcall.s` blessed showing `print` emitted exactly once; add a `## error:` pin for prelude errors to the report by breaking `prelude.kiln` locally, running `make && build/host/kiln` on any case, capturing the `prelude:` line, then reverting (TDD evidence, not a committed case — a broken committed prelude would fail the whole toolchain); `make check` green including the new regenerate-diff leg.
- [ ] **Step 6: Statics coexistence pin** — a case with a user static AND a prelude call (e.g. `buf log;` + `print("x")` + use of `log`): its golden shows distinct `.Ldata` offsets (Review Focus 3). If the prelude has no statics yet, still commit the case — Task 5's `put_int` static makes it real, and the golden diff will guard it.
- [ ] **Step 7: Gates + commit** — double build (including through the new Makefile rule), `make check`; commit `kiln: the embedded prelude - generated image, first pass, reachable-only emission`.

### Task 5: Batch 1 — `append_int`, `put_int`

**Files:**
- Modify: `src/kiln/prelude.kiln` (add `append_int(&mut b, n)` — decimal digits appended through the `&mut` Buf borrow, handling `n == 0` and negatives (leading `-`); `put_int(n)` — static `Buf pnum;`, `clear pnum;`, `append_int(&mut pnum, n)`, `write(1, pnum, len pnum);`)
- Test: `tests/kiln/appendint.kiln`, `tests/kiln/putint.kiln`, `tests/kiln/preludeall.kiln`

**Interfaces:**
- Consumes: Task 4's mechanism and statics coexistence; Task 3's bound-literal Buf; phase-2 `clear`/`push`/index.
- Produces: `append_int(&mut b, n) -> int` and `put_int(n) -> int` as frozen 4b surface; `preludeall.s` golden pinning all three helpers' emission and the reachability drop of an uncalled one (a case calling ONLY `print` keeps the Task-4 `printcall.s` as that pin).

- [ ] **Step 1: RED** — `appendint.kiln`: `let b = "row " in r;` then `append_int(&mut b, 42);` then print all `len b` bytes → `row 42\n`; second call appends `0 - 7` → `row 42-7\n`. `putint.kiln`: `put_int(0); put_int(0 - 9);` → `0-9\n`. Both FAIL today (`no such name`).
- [ ] **Step 2: Implement both helpers** in Kiln (digit extraction `% 10` + `/ 10`; note Kiln's `%`/`/` sign behaviour on negatives is what the tests pin — normalise signs BEFORE the loop, never inside it).
- [ ] **Step 3: GREEN + `preludeall.kiln`** (calls all three helpers; golden blessed) + full suite; existing goldens byte-identical (the uncalled-helper drop is already pinned by their unchanged bytes).
- [ ] **Step 4: Gates + commit** — double build, `make check`; commit `kiln: prelude batch 1 - append_int and put_int`.

### Task 6: Milestone `termprog.kiln`, runner data files, carried minors

**Files:**
- Create: `tests/kiln/termprog.kiln` + `tests/kiln/termprog.data` (the transform input)
- Modify: `tools/check_kiln.py` (if a case has a sibling `<name>.data`, copy it into the run tmp dir before the qemu run — the runner's cwd mapping already places `RUNTMP` inside the root, follow `file.kiln`'s pattern)
- Modify: `src/kiln/check.c` (carried minors, cheap-only: the second walk's `nerr` skip to per-body granularity IF it is a save/restore around the body walk — otherwise leave the function-granular version and its comment; one NOTES sentence that the second walk models the real union join; the NOTES-kiln.md two-long-lines wrap tidy)
- Test: the milestone case itself

**Interfaces:**
- Consumes: Tasks 1–5 everything: consts, struct statics, literal bind + `print`/`append_int`/`put_int`, region Bufs and the array pattern `file.kiln` uses for `read` (the M contract wants an array, not a Buf — copy the verified pattern).
- Produces: `termprog.s` golden; the editor's primitive set demonstrated in one program; `--pc` gains the data-file capability 4b's editor legs will reuse.

- [ ] **Step 1: Write `termprog.kiln`** — `const UP = 1000; const DOWN = 1001;` (unused-but-declared is fine — they document the key-code idiom; add a tiny `fn keyname(k int) -> int { if k == UP { return 1; } if k == DOWN { return 2; } return 0; }` so the fold is exercised); `struct Cursor { int r; int c; }` + static `Cursor cur;`; main: `print("\x1b[H");`-style clear written with `print` + `append_int` into a literal-bound `Buf` (ANSI ESC as `push b, 27;` — no hex-escape dependency); read `termprog.data` with `open`/`read` into a region array (file.kiln's pattern), uppercase ASCII `a..z` by index (`a[i] = a[i] - 32;` inside the range test), write it back to a second fd, `close` both; then `cur.r = 2;` `put_int(keyname(DOWN) + cur.r);` (prints `4`); exit 0. `## expect:` the exact stdout: clear-escape bytes + transformed data + `4` (build the expect string byte-exactly; keep `termprog.data` small, e.g. `abcZ\n` → `ABCZ\n`).
- [ ] **Step 2: Runner leg** — sibling `.data` copy; run `--pc termprog`: RED only on the runner plumbing (the program should compile+run once Tasks 1–5 exist — verify each element compiles before touching check.c further).
- [ ] **Step 3: Carried minors** in `check.c` (per Files block: fix, comment, or ledger-record why not) + the NOTES edits; full suite green; bless `termprog.s` (the ONLY new golden this task).
- [ ] **Step 4: Gates + commit** — double build, `make check`; commit `kiln: the termprog milestone - the editor's primitives in one program`.

### Task 7: Phase gates and the board fixed point

**Files:**
- Modify: `docs/NOTES-kiln.md` (current-state line: phase 4a done, gate evidence one-liner, the new board source-order string INCLUDING `prelude_img.c` — the sorted trap now reads check.c emit.c lex.c main.c parse.c prelude_img.c state.c)
- Modify: `docs/HANDOVER.md` (new newest-first entry for phase 4a, 0j-style per the file's lettering; name the on-hardware evidence and the prelude trap: editing `prelude.kiln` without `make` leaves the committed image stale, and `make check` catches it)

**Interfaces:**
- Consumes: everything; commits nothing but docs unless a gate fails small-fixably.

- [ ] **Step 1: PC gate list at the head** — `check_kiln.py --pc` green; `--bless` diff empty; forced double build byte-identical; `make check`; `make ref` then `check_ref.py` → `different: 0`; ASAN/UBSAN over the full suite (both compile paths) + the 3000-case soup (leaks off), fresh seed.
- [ ] **Step 2: Board fixed point** — port sanity; push `src/kiln/*.c` INCLUDING `prelude_img.c` + `kiln.h`; board cc rebuild in the NEW sorted order; `cmp` the fetched binary against `root/bin/kiln.bin` — byte-identical; board-built kiln compiles AND runs `shapes.kiln` (`5 6 9`) and `termprog.kiln` (push `termprog.data` first; expect the same stdout as qemu). Stop-and-report on any port oddity per AGENTS.md.
- [ ] **Step 3: Docs + commit** — NOTES + HANDOVER entries with the actual hashes/evidence; commit `kiln: phase 4a gates - embedded prelude self-hosts, termprog on hardware`.
