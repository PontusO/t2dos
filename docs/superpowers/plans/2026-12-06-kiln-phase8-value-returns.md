# Kiln phase 8: value through return — implementation plan

**Spec:** `docs/superpowers/specs/2026-12-06-kiln-phase8-value-returns-design.md` (binding — read it first).

**Goal:** `-> T` becomes a checked law; `-> T` with T a struct means the call delivers an owned value (sret through a hidden destination word); borrow returns live only under `-> &T` and only for names that outlive the call (the dangling-address hole closes); struct-result calls sit only in binding positions (bind-first law); the deferred minors roll up. Every pre-phase program emits byte-identically — goldens do NOT move.

**Architecture:** the destination word travels above the arguments (`[sp, #4*nargs]` at the callee prologue, read BEFORE the pop-by-ret, parked in a hidden frame slot allocated only for struct-returning fns); bind sites bump for the struct's bytes and push that address as the last argument, and the value stays on the caller's frame as the binding's root. The checker owns the bind-first law (kind-tagged calls, refuse at the placement arms) and the poison-at-return.

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c`, `tests/edit/**`, the pre-existing `tests/kiln/golden/*.s` and `prelude.kiln`, `docs/` except phase records. `editk.bin` stays `227f09f8…` — no dogfood change expected; if the port needs one, STOP and report.
- The compiler is built by cc: cc-subset C in `src/kiln` (no switch, no `static`, no goto, no do-while, no float; declarations at function top; `?:` fine).
- No absolute addresses; `r9`-relative data; text symbols code offsets; no task switches added anywhere.
- Byte identity without `-O` (`check_ref.py` 38/0) and every pre-phase program emitting unchanged; the hidden slot changes `Llocaln` only for struct-returning fns.
- The pop-before-read order is fixed: the callee reads the destination at `[sp, #4*nargs]` in its PROLOGUE, before the first local slot and before any pop.
- Error wording is from the spec's text verbatim where quoted.
- Gates per commit: `python3 tools/check_kiln.py --pc` + `python3 tools/check_edit.py --pc`; at close-out add `python3 tools/check_ref.py` and `python3 tools/check_sh.py --pc`.
- Goldens do not move (the spec's promise). A pin that forces a golden to move means the task took a wider path than the spec allows — stop and report, do not roll the gate.
- Commit convention: `kiln: Task N (phase 8) - <summary>`, from the worktree.

## Review Focus (every task reviewer)

Value semantics end-to-end: the returned struct must behave EXACTLY like a literal bound at the same spot — same block ownership, same region close, same `&`/borrow/mv behavior, same free discipline (no extra free anywhere: neither the callee nor the caller frees the destination beyond frame unwind). A pin that copies the literal-path assertions is weak if it never reads the value back through the block or closes the region and reuses the bump. The poison-at-return must be visible as a use-after-move error with the return line as the mover. The bind-first refuses must fire at ALL four sites (statement, select, argument, if-expression).

## Reconstructed-plan note

This plan was rebuilt after an environment rollback destroyed the first plan commit and the kiln-8 worktree (tasks 1–4 re-executed from the record). Everything the first pass learned is baked into the tasks below: the `src_off` helper, the root paths a place-reach must cover (`NVar`, `NParamOwn`, `NField`, `NIndex`, `NRetrieval`, and call-bound roots), the `fit_tail` place-size rule with the `v`-chain product, the `regcheck` 63-vs-64 bound, the literal-pair reload discipline, and the `if/else` condition-kind trap (the condition is checked with `chk_arg = 1` — a struct call there must be refused with the bind-first wording, not the scalar one).

---

### Task 1: The return-type law at parse + the borrow/escape rules (checker)

**Files:** `src/kiln/parse.c` (fn header: keep the `-> T` token instead of skipping), `src/kiln/check.c` (NRet arm rewrite), `tests/kiln/check_kiln.py` (cases), `src/kiln/kiln.h` (if the fn struct needs a ret-type field).

**Interfaces:** Produces: parse validates `-> T` (`int`, `byte`, defined struct, `&struct`, bare `&` refused); the fn records its return type (struct pointer or kind code) so check/emit can read it; NRet checks: scalar-vs-T (`check_storable` for `-> byte`; struct-typed expression at a scalar T refused with "cannot return this as int"), the borrow law (no `&x` without `-> &T` — "cannot return a borrow: the region ends before the caller sees it"; `-> &T` accepts `return &name;` for a param or global only, callee-owned refused; `return name;` at `-> &T` refused "this fn returns a borrow - return &name"; `-> &T` fn whose returns are never borrows refused "this fn returns a borrow - return one"; a borrow whose struct type mismatches T refused), `return;` legal only with no declared type ("this fn returns a value - return one"), bare `&` refused at parse.

Steps. Write refuse-cases first (unknown type/bool/buf/array at parse; borrow law both directions; byte range; struct-as-int; unit-return law); implement the parse side (store type on the fn); implement the NRet rework reusing `check_storable`/`check_fit`; run `--pc`, grep passes; commit.

### Task 2: Struct return — the sret mechanism + bind-first law

**Files:** `src/kiln/emit.c` (call site with destination, callee prologue read, hidden slot; `return name;`/`return <lit>;` copies into the destination; new root paths for place reads), `src/kiln/check.c` (bind-first law at the placement arms; poison-at-return; `-> Point` refuses borrows), `tests/kiln/check_kiln.py` + `tests/sh/check_sh.py` (cases + executed trio), goldens unchanged (verify `git status` empty for them).

**Interfaces:** Produces: `-> Point` fns callable at `let p = mk();` / `let p = mk() in` / literal words / `return mk();`; the value is the root (reads, `&p`, borrow passing, mv, region close all work as for a literal); poison at `return name;`; bind-first refusals at statement/select/argument/if-expression (condition trap: the if-condition is checked with `chk_arg = 1`, so the argument-arm wording fires there — that is the spec's if-expression refuse, keep both honest).

Steps. The destination: at a bind site emit bump-for-size + push the dest word as the last argument; at the callee prologue read `[sp, #4*nargs]` into the hidden slot (allocated only when the fn returns a struct; `Llocaln` unchanged for every pre-existing program); `return name;` copies the SOURCE PLACE (root+offset through the place walk) into the parked destination, surviving r1 clobbers with reloads; `return <lit>;` reuses the two-phase literal build with the destination as base. Poison (checker) on the return path. Bind-first at every placement arm; a scalar call at `let` stays as-is. The place-reach paths a returned name may sit behind (NVar/NParamOwn/NField/NIndex/NRetrieval, and call-bound roots). Refuse-cases for every site first; pins reading the value back field-by-field, mutating only through the value's own region, and a use-after-return-move; executed sh programs. Run the goldens UNCHANGED + the suite + `check_edit.py --pc`. Commit.

### Task 3: The deferred-minor roll-up

**Files:** `src/kiln/emit.c` (1, 2, 3, 10), `src/kiln/check.c` (4, 5, 6, 8), `src/kiln/emit.c`+`parse.c` (7, struct statics), `tests/kiln/check_kiln.py` (pins).

**Interfaces:** Produces: the spec's "The deferred-minor roll-up" list 1–10 as specified there — each with a pin, behavior-preserving (goldens unchanged; if one moves, the task took a wider path than the spec allows: STOP and report).

Steps: work the list in order, one commit per coherent batch (1–4 hygiene, 5–8 correctness, 10 hardening), each with `--pc` + `--edit`; the fit_tail rule (5) is the place-size law from the spec — terminal `Sym *`, array-kind gate, product over `v`-chains, computed count → 4.

### Task 4: Close-out — gates, records, handover

**Interfaces:** none.

- Full gate set (`--pc` legs); `editk.bin` byte-identical (no dogfood expected); goldens unchanged vs plan-head.
- Spec correction (if needed), `docs/NOTES-kiln.md` Phase-8 block, HANDOVER `0t.` entry (deferred-minors list folded: items retired by Task 3 named), ledger record.

### Task 5: Dogfood — `edit.kiln` returns (only if the port gains one)

Expected to be a no-op (the port has no need for a struct return yet); if the close-out chooses one (e.g. a `-> &Buf` view), rerun `check_edit.py --pc` and re-record the sha; otherwise record "port unchanged" in the phase record.
