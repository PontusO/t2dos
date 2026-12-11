# Kiln Phase 20 — Library Linkage Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give kiln `extern fn` declarations and a `kiln -c` compile-only mode so the 16 port apps link one shared archive (`libt2.a`) for `argz`/`rec`/`msg`/`digits`/`pad` instead of carrying 48 duplicated helper bodies.

**Architecture:** kiln gains a bodiless `extern fn name(sigs) -> t;` declaration, a `kiln -c` mode that emits one `.o` per library file with non-prelude functions exported `.globl` and the prelude left UNDEFINED, and a driver that links `.o`/`.a` inputs through the existing `ld`. The argv save slots become named link symbols the app image defines and libraries reference; the app owns the single prelude copy (force-marked whenever an archive is linked). Migration replaces each port's inline copies with extern declarations, linking `libt2.a`, with stdout goldens byte-frozen throughout.

**Tech Stack:** C (the kiln compiler in `src/kiln/`), kiln source (`.kiln`), GNU-make, Python 3 harnesses (`tools/check_kiln.py`, `tools/check_ports.py`, `tools/check_link.py` idiom), the T2DOS `as`/`ld`/`ar`, `qemu-arm` + `host_linux` for runs.

**Spec:** `docs/superpowers/specs/2026-12-12-kiln-phase20-library-linkage-design.md` — the plan argues from it; read both.

## Global Constraints

- **Port byte law (unchanged, spec Constraints):** every port's stdout+stderr+rc stays byte-identical to its C twin; goldens are blessed from the C tool ONLY. Migration changes how a port computes bytes, never which bytes.
- **Quiet invariant (spec Anti-goal):** a program that names NO `extern fn` and links NO archive emits `.s` byte-identical to today. The 198 `tests/kiln/golden/*.s` (single-file, no extern) must not move by one byte across the whole phase.
- **Four places for argv:** argc/argv demand is decided in `check.c` `needsargs` (currently check.c:1056, set when a program NAMES `argc`/`arg`); the save slots are laid out in `emit.c` under `needsargs` (emit.c:2679-2684, offsets `argcoff`/`argvoff`); the entry save is `emit_arg_save` (emit.c:2368), emitted in `main` (emit.c:2485). The library argv glue (emit.c:1703-1731) reads them via `r9_addr(reg, argcoff/argvoff)`.
- **Every function is `.global` today** (emit.c:2483) and `ld` refuses a second global definition (ld.c:186-201) — so `-c` MUST NOT define the prelude; its names (`print`, `append_int`, `put_int`, `put_chunk`) stay undefined text symbols resolved from the app image.
- **Cross-object data is already solved:** `ld` resolves an undefined data symbol to "its object's data base + value, relative to r9" (ld.c:9); a data symbol is defined in a `.s` with `.global NAME` + `NAME:` under `.data`, referenced from another object by name in an `r9_addr`-style operand. `cc` relies on this for C globals; the argv slot symbols use the SAME mechanism. No `ld` change is expected (probe in Task 4; a needed `ld` change is a reviewed exception that pulls `make check` and `check_link.py --pc` into the gate).
- **Freezes restated at phase start, not broken mid-pass (spec Constraints):** (1) the 290-string check.c literal multiset re-baselines with a per-literal reviewed DELTA (recorded in Task 2's commit body); (2) `emit.c` diff-vs-`03eeee7` freeze point is restated to the phase-start commit.
- **`.a` is a build-time artifact only** — build to `build/lib/libt2.a`; nothing new lands in `root/`.
- **Bootstrap:** committed `cc` still builds `kiln` byte-identically; `kiln.bin` changes this phase, so the selfhost baseline `834dd25a…/272647` is restated at close-out (Task 11).

**Phase-start commit (the two freeze restatements):** record the SHA you branch from as `PHASE_START`; `emit.c` freeze compares to `PHASE_START`, the multiset compares to `PHASE_START`'s `src/kiln/check.c`.

## Review Focus

Each line gets a pinning test in the owning task:

- **No-extern single-file program** compiled after this phase still emits byte-identical `.s` (the change must be inert when no archive is linked). → Task 3 (the 198 goldens stay green under `check_kiln.py --pc` with no `--bless`).
- **Library that names argv linked into a preamble-less image** must fail LOUD at `ld`, never silently read garbage argv. → Task 6 (`check_libs.py`, constructed deliberately).
- **A `msg`-only port must not drag dead `rec`/argz weight** into its bin via an all-or-nothing archive member — measure per-bin and split if visible. → Task 7.
- **`pad`'s call to prelude `put_int` and the static `pnum`** must resolve from the app image (not be re-emitted in the member), or every link is `ld: duplicate symbol` on `print`. → Task 4 (duplicate-symbol refusal) and Task 5 (`pad` links and runs).
- **A `-c` library that tries to allocate for itself** (`region`, a `buf`/Buf-creating declaration, `pool`/`reserve`) is refused; but `push b, 0` on a caller-owned Buf is ALLOWED (that is how all 14 `argz` lift verbatim). → Task 4.

---

## Task 1: Port `.s` baseline before any migration

Establishes the diff baseline migration is reviewed against (spec Goal: none exists today — `check_ports.py` has no `-S` leg, `tests/ports/asm/` is absent).

**Files:**
- Create: `tests/ports/asm/<app>.s` for the 16 apps in `src/kiln/apps/` EXCEPT `edit.kiln` (edit is deferred, spec Non-goals) — so `echok wck catk headk tailk cmpk writek hexdumpk grepk cpk mvk rmdirk freek mkdirk rmk lsk`
- Modify: `tools/check_ports.py` (add an `--asm` mode and `--bless-asm`)

**Interfaces:**
- Consumes: `build/host/kiln` as it exists today.
- Produces: `check_ports.py --asm` → compiles each `src/kiln/apps/<app>.kiln` with `kiln -S` and diffs vs `tests/ports/asm/<app>.s`; `check_ports.py --bless-asm` rewrites them. Task 8+ re-bless a single app's asm against this baseline.

- [ ] **Step 1: add the asm mode** to `tools/check_ports.py`. Reuse the existing `APPS`/port discovery already in the file; `--bless-asm [app]` runs `build/host/kiln -S -o tests/ports/asm/<app>.s src/kiln/apps/<app>.kiln` for each app (or ONE `app` when named, so migration re-blesses a single port); `--asm [app]` runs the same to a temp file and byte-compares, exiting 1 with a diff on any mismatch. `edit.kiln` is excluded (deferred).
- [ ] **Step 2: bless the baseline.** Run `python3 tools/check_ports.py --bless-asm`.
- [ ] **Step 3: verify it is a true baseline.** Run `python3 tools/check_ports.py --asm` → expect `ok: 16 app(s)`. Then `git diff --no-index` is N/A — instead confirm the committed `.s` match today's compiler by re-running `--asm` (must stay green) and that no `.s` shows a diff.
- [ ] **Step 4: commit.** `git add tools/check_ports.py tests/ports/asm/` → `git commit -m "phase20 t1: pre-migration port .s baseline (16 apps) + check_ports --asm/--bless-asm"`.

---

## Task 2: `extern fn` — parse + check

Adds the bodiless declaration and its type-checked callable. No emit change (a program that only declares-and-never-links stays compile-clean but unlinkable; emit lands Task 3).

**Files:**
- Modify: `src/kiln/parse.c` (recognize `extern fn <sig>;` — reuse the existing `fn` signature parser; a `{` body where `;` belongs is a refusal; register the fn with a no-body marker)
- Modify: `src/kiln/check.c` (call-path finds extern entries and reuses existing call-site checks; `needsargs` is NOT set by an extern declaration; refuse extern beside a defined `fn`/builtin — extend the redefinition vocabulary)
- Modify: `src/kiln/kiln.h` (the extern flag on the fn record)
- Create: `tests/kiln/extern_ok.kiln`, `tests/kiln/extern_body.kiln`, `tests/kiln/extern_dup.kiln`
- Re-baseline: the check.c literal multiset (constraint above) — record the DELTA of added/refused strings in the commit body.

**Interfaces:**
- Consumes: existing signature grammar (`int`, `byte`, `&`-Buf, `&mut` array).
- Produces: `extern fn name(&a, int n) -> int;` parses and checks; callable sites type-check like a defined `fn`; a call to a name with no extern and no definition still hits `no such function` (check.c:1376, authority unchanged).

- [ ] **Step 1: failing test — accept.** Create `tests/kiln/extern_ok.kiln`: header `## error:` absent, `## expect:` a fixed string it prints; body `extern fn helper(int x) -> int;` then `fn main() -> int { print("x"); return 0; }` (declares but does not call, so it compiles and runs without a definition). Run `python3 tools/check_kiln.py --pc extern_ok` → expect FAIL (parser rejects `extern`).
- [ ] **Step 2: implement parse + check** for `extern fn <sig>;`. No body allowed. Register the fn as extern (no `f->body`); checker treats a call to it as a normal typed call; a duplicate (extern×2, or extern beside a defined `fn` or a builtin) is refused; a no-body extern does NOT set `needsargs`.
- [ ] **Step 3: run accept test.** `python3 tools/check_kiln.py --pc extern_ok` → expect PASS.
- [ ] **Step 4: failing tests — refusals.** `tests/kiln/extern_body.kiln` header `## error: extern` + `## once:` the refusal sentence, body `extern fn h(int x) -> int { return x; }`. `tests/kiln/extern_dup.kiln`: `extern fn h(int x) -> int;` twice (or beside `fn h`), `## error:` the redefinition wording. Run both → verify they FAIL before the refusal wording is right, then PASS after Step 2.
- [ ] **Step 5: full suite green + multiset re-baseline.** `python3 tools/check_kiln.py --pc` → `ok: 49x case(s)`, 0 fail. Confirm the added strings are the reviewed delta only; the existing 290-literal set for UNCHANGED check.c lines is intact.
- [ ] **Step 6: commit** with the literal-delta in the body: `git add -A && git commit -m "phase20 t2: extern fn parse+check (bodiless, typed calls, dup refusal); multiset re-baseline DELTA: <strings>"`.

---

## Task 3: `extern fn` call → emit to an undefined global text symbol

An `extern fn` CALL compiles exactly as today's internal call, aimed at a link symbol left undefined.

> **Harness fact that shapes this task:** `check_kiln.py` COMPILES **and RUNS** every non-`## error` case (it only ever compiles a single `.kiln`, no link inputs). A positive extern CALL case has an undefined symbol and cannot link/run, so it does NOT live in `tests/kiln/` — positive/`-c`/multi-input proofs live in `tools/check_libs.py` (created here, grown in Task 6). Only mode-independent REFUSALS (Task 2) are `tests/kiln` cases.

**Files:**
- Modify: `src/kiln/emit.c` (when the callee is extern, emit the call to its NAME as a global text symbol left undefined; argument order/popping unchanged — kiln's internal convention already IS the machine convention).
- Create: `tools/check_libs.py` (first version — `--pc` runner over `tests/libs/NAME/`; this task adds the **asm-diff** case kind: each case is `NAME.kiln` + `NAME.expected.s`, compiled with `build/host/kiln -S` and byte-compared to the expected `.s`; no link, no run. `--bless-asm` rewrites expected files. Task 6 grows it with run + error/link case kinds, mirroring `check_link.py`.)
- Create: `tests/libs/extern_call/NAME.kiln` + `NAME.expected.s`.

**Interfaces:**
- Consumes: Task 2 extern fn records.
- Produces: `check_libs.py --pc [NAME]` with an asm-diff case kind; an extern call emits `bl <name>` (or today's call form) to `<name>` with NO local `NAME:` definition; internal calls byte-for-byte unchanged.

- [ ] **Step 1: scaffold `tools/check_libs.py`** (docstring + `--pc`/`--bless-asm`, asm-diff kind only). `tests/libs/extern_call/extern_call.kiln`: `extern fn helper(int x) -> int;` + `fn main() -> int { return helper(1); }`. Bless it (`--bless-asm`) then hand-check the emitted `.s`: contains a call to `helper`, a `.global helper` reference, and NO `helper:` label. Confirm a plain `--pc` currently FAILS only because the emit isn't wired (no call emitted / symbol wrong) — if bless would capture wrong output, instead write `NAME.expected.s` by hand from the target form first, then watch `--pc` fail.
- [ ] **Step 2: implement** extern-call emit (target is the extern NAME, left as an undefined global text symbol).
- [ ] **Step 3: pass + quiet invariant.** `python3 tools/check_libs.py --pc extern_call` → PASS. Then `python3 tools/check_kiln.py --pc` (NO `--bless`) → all pass with the 198 goldens UNMOVED (proves inert for no-extern programs — Review Focus line 1).
- [ ] **Step 4: commit** `git commit -am "phase20 t3: extern fn call emits to undefined global text symbol; new check_libs.py asm-diff harness + extern_call case"`.

---

## Task 4: `kiln -c` library mode — compile a `.kiln` to `.o`, prelude undefined, allocation refused

**Files:**
- Modify: `src/kiln/main.c` (add `-c`: compile the ONE source + implicit prelude, emit `.s`, run `as` to a `.o`, STOP — no `main` required, no `ld`). `-o` with `-c` needs exactly one input (mirror cc.c:265).
- Modify: `src/kiln/emit.c` (`-c` mode: emit every NON-prelude defined function `.globl`-ed; emit NONE of the prelude functions (their names stay undefined text symbols); no entry glue, no pool; the argv/argc glue references the slot SYMBOLS `kargc`/`kargv` instead of baked r9 offsets).
- Modify: `src/kiln/check.c` (`-c` refusals: `region`/Buf-creating declarations and `pool`/`reserve` in a LIBRARY source are refused; `push` onto a caller-owned Buf is ALLOWED). Add the two refusal strings to the multiset DELTA.
- Modify: `tools/check_libs.py` (add a **`-c` symbol-table** case kind: `NAME.kiln` + `NAME.expected.symbols` = the `nm` symbol lines the object must expose — `T` defined, `U` undefined. These cases run `kiln -c`, not the normal compile+run, and are `## error`-style refusals compiled with `-c`.)
- Create under `tests/libs/`: `lib_ok/` (`-c` positive), `lib_pad/` (`pad`→`put_int`, `pnum` undefined), `lib_alloc/` (`-c` refusal: `region`/Buf-create), `lib_pool/` (`-c` refusal: `pool`/`reserve`).

**Interfaces:**
- Consumes: Tasks 2–3.
- Produces: `kiln -c -o x.o x.kiln`. In `x.o`: `argz`/`rec`/`msg`/`digits`/`pad` are defined + `.globl`; `print`/`append_int`/`put_int`/`put_chunk` and the argv slots `kargc`/`kargv` are UNDEFINED references; no `main`. `check_libs.py` gains the `-c` symbol-table case kind.

- [ ] **Step 1: probe (Step-1 discipline).** Write a scratch `.s` with a `.global kargv` + `kargv:` under `.data` in one file and an `r9_addr`-style reference in a second; assemble+link with `build/host/{as,ld}` and confirm `ld` resolves the r9 data global (ld.c:9). Record the exact working `.s` operand form in `docs/NOTES-phase20.md` — the emit wiring copies that form. Expect: it resolves; if `ld` refuses, that is the reviewed-exception branch (add `ld` support, then `make check` + `check_link.py --pc` join every later gate).
- [ ] **Step 2: failing `-c` positive.** `tests/libs/lib_ok/lib_ok.kiln`: `fn twice(int x) -> int { return x + x; }` (+ a `push` onto a caller `&mut` Buf to pin Review Focus line 5). `expected.symbols`: `twice` = `T`, no `main`. Add the `-c` symbol-table kind to `check_libs.py`, run `--pc lib_ok` → FAIL (no `-c` yet).
- [ ] **Step 3: implement `-c`** in main.c (stop after `as`) and emit.c (define non-prelude `.globl`, leave prelude undefined, no main/pool/entry glue, argv glue → `kargc`/`kargv` symbols).
- [ ] **Step 4: `-c` positives pass**, incl. `lib_pad` (`fn pad(...) { ... put_int(...) }`): `nm` shows `pad` `T`, `put_int` `U`, and NO `print`/`put_int` DEFINED in the object (Review Focus line 4 — the app owns them).
- [ ] **Step 5: `-c` refusals.** `lib_alloc` uses `region`/a Buf-creating decl; `lib_pool` uses `pool`/`reserve`; each `expected.symbols` names the exact refusal stderr. Verify they fail→pass; `lib_ok`'s `push` (Step 2) confirms `push` is NOT refused.
- [ ] **Step 6: quiet invariant** `python3 tools/check_kiln.py --pc` (no bless) green, 198 goldens unmoved (flag off for every existing case).
- [ ] **Step 7: commit** `git commit -am "phase20 t4: kiln -c library mode (non-prelude .globl, prelude undefined, argv slot symbols, allocation refused) + check_libs -c symbol cases"`.

---

## Task 5: app-side runtime face — argv slots as symbols, full prelude force-mark when linking

Makes the APP image the single owner of the argv slots and the prelude whenever a build links an archive, resolving `ld: duplicate symbol` and the silent-argv hazard.

**Files:**
- Modify: `src/kiln/emit.c` (when the compile is told "links an archive": force-mark the WHOLE prelude (all four fns + `pnum`/`wscratch`) not just what `mark_fn` reaches; export the argv save slots as the named symbols `kargc`/`kargv` the members resolve; the entry save `emit_arg_save` writes those symbols).
- Modify: `src/kiln/kiln.h` (the "links archive" compile-time flag).
- Modify: `src/kiln/main.c` (MINIMAL here: scan inputs — if any ends in `.o`/`.a`, set the archive flag before emit, so `kiln -S app.kiln tiny.a` emits the full-prelude face and stops at `.s`. Full linking is Task 6.)
- Create: `tools/check_libs.py` **asm-with-archive** case kind (`NAME.kiln` + a sibling `tiny.a`/`tiny.s` + `NAME.expected.s`): compiles `kiln -S NAME.kiln tiny.a`, byte-diffs vs expected. Case: `tests/libs/app_face/`.

**Interfaces:**
- Consumes: Task 4 slot symbol names `kargc`/`kargv`.
- Produces: an app compiled with an archive input (archive flag on) emits the full prelude and defines `kargc`/`kargv`; an app WITHOUT an archive input is byte-identical to today (flag off ⇒ no force-mark, argv offsets unchanged, 198 goldens safe).

- [ ] **Step 1: failing face test.** `tests/libs/app_face/app_face.kiln` (uses argv via `arg`) + a trivial `tiny.s` archive/`object`; the `check_libs.py` asm-with-archive kind compiles `kiln -S app_face.kiln tiny.o` → expected `.s` shows `put_int`/`append_int`/`put_chunk`/`print` all emitted (even ones `main` does not reach) and `kargc:`/`kargv:` defined in `.data`. Verify FAIL first.
- [ ] **Step 2: implement** the archive-flag scan (main.c) + force-mark + slot-symbol export (emit.c).
- [ ] **Step 3: pass + quiet invariant.** Face test passes; `python3 tools/check_kiln.py --pc` (no bless) keeps 198 goldens unmoved (flag off for every existing case — none pass an archive).
- [ ] **Step 4: commit** `git commit -am "phase20 t5: app owns argv-slot symbols + full prelude when linking an archive"`.

---

## Task 6: driver — link `.o`/`.a` inputs, `-l`, retire the one-source refusal

**Files:**
- Modify: `src/kiln/main.c` (accept object/archive inputs beside the one `.kiln`; `-l NAME` → `NAME.a`; set the archive flag when any archive is present; drop the `nin != 1` refusal (main.c:275) for the source count while keeping ONE `.kiln` source; assemble+link via `as`/`ld` to `-o out`; the `kiln: one source file per program (no separate compilation)` string leaves the multiset — record the DELTA).
- Modify: `tools/check_libs.py` (add the **run** case kind — link the app, run under `qemu-arm host_linux`, compare to `NAME.expected` = stdout+`exit N`; and the **error/link** case kind — link fails, `errors/NAME.expected` = exact `ld` message and no output file — mirroring `check_link.py`).
- Create: `tests/libs/hello_lib/` (positive end-to-end link+run), `tests/libs/argv_missing/` (a `-c` lib naming argv + an app with NO archive flag → `ld` refusal) and `tests/libs/argv_ok/` (same lib + archive-flag app → runs).

**Interfaces:**
- Consumes: Tasks 4–5.
- Produces: `kiln [flags] app.kiln [objs/archives...] [-l NAME] -o out.bin`. Linking any archive sets the app runtime face (Task 5).

- [ ] **Step 1: extend `tools/check_libs.py`** with the run + error/link case kinds (`--pc` runner over `tests/libs/NAME/`, each `NAME.kiln`+link inputs, `NAME.expected` or `errors/NAME.expected`), mirroring `check_link.py`. The asm/symbol kinds from Tasks 3–5 stay.
- [ ] **Step 2: failing end-to-end positive.** `tests/libs/hello_lib/`: app declares+calls an `extern fn` defined in a second `.kiln`; expect the linked `.bin` to run and print the pinned output. Verify FAIL (driver refuses two inputs).
- [ ] **Step 3: implement driver linking** + archive-flag setting; `-l` resolves against `build/lib/`.
- [ ] **Step 4: positive passes** (`hello_lib` runs).
- [ ] **Step 5: argv hazard refused (Review Focus line 2).** `argv_missing` case: a `-c` lib that names argv linked into a NON-archive-flag app image → `ld` refusal on the missing `kargv`/`kargc`, `errors/argv_missing.expected` pins it; `argv_ok` (archive-flag app) runs. Verify both.
- [ ] **Step 6: quiet invariant + multiset.** `check_kiln.py --pc` green, 198 unmoved; the removed driver string is the only multiset removal (DELTA recorded).
- [ ] **Step 7: commit** `git commit -am "phase20 t6: driver links .o/.a + -l; retires one-source refusal; argv-symbol loud-refusal test"`.

---

## Task 7: `libt2.a` source + Makefile archive build

**Files:**
- Create: `src/kiln/lib/argz.kiln` (`argz`, lifted VERBATIM from the 14 proven-identical bodies), `src/kiln/lib/rec.kiln` (`rec`+`msg`), `src/kiln/lib/digits.kiln` (`digits` sign-aware superset + `pad`).
- Modify: `Makefile` (build `build/lib/libt2.a` from the three via `kiln -c` + `as` + `ar`; one member per file; a rebuild triggers whenever ANY of the three lib sources changes — Review Focus line for stale archives is guarded by this dependency).
- Create: `tests/libs/member_split/` (bin uses `msg` only → assert `argz` bytes NOT in the image).

**Interfaces:**
- Produces: `build/lib/libt2.a` with members `argz`, `rec`, `digits`; `-lt2` links them.

- [ ] **Step 1: write the three lib files.** Lift `argz`/`rec`/`msg` verbatim; `digits` = `while (t <= -1 || t >= 10)` superset; `pad` uses `digits`+`put_int`.
- [ ] **Step 2: Makefile archive rule** with a dependency on all three sources; build it. `build/host/nm build/lib/libt2.a` → `argz/rec/msg/digits/pad` defined `T`, `print/put_int/kargc/kargv` undefined `U`.
- [ ] **Step 3: end-to-end contract test** in `check_libs.py`: a toy app LINKED against `libt2.a` produces output byte-identical to an inline-copy twin (the spec's contract test). Add `tests/libs/twin/`.
- [ ] **Step 4: unused-member-not-in-image (Review Focus line 3).** `member_split`: app uses `msg` only; assert `objdump`/`nm` shows `argz` NOT in the linked image; if `rec` dead-weight is visible with `msg`, split the `rec`+`msg` member and re-measure. 
- [ ] **Step 5: commit** `git commit -am "phase20 t7: src/kiln/lib/{argz,rec,digits}.kiln + build/lib/libt2.a + twin contract + member-split tests"`.

---

## Tasks 8–11: migration (cheapest proof first; one stage per task)

Common to every migrated port: drop the inline copies it shares; add `extern fn` declarations for them; build the port with `-lt2`; prove `python3 tools/check_ports.py --pc` byte-green with `tests/ports/golden/` UNTOUCHED (`git status --porcelain tests/ports/golden` empty); re-bless ONLY that port's `tests/ports/asm/<app>.s` against the Task 1 baseline and review the diff (expected: inline bodies gone, calls now external, `kargc`/`kargv`/prelude from the app face); `check_kiln.py --pc` still green (the 198). If any port's stdout changes, STOP — that is a byte-law break, not a re-bless.

### Task 8: `mvk`, `rmdirk` (smallest proof pair)
- [ ] **Step 1:** edit `mvk.kiln` + `rmdirk.kiln`: remove inline `argz`/`rec`/`msg` copies, add the extern declarations.
- [ ] **Step 2:** `make root/bin/mvk.bin root/bin/rmdirk.bin` builds with `-lt2`; `python3 tools/check_ports.py --pc mv` and `--pc rmdir` → both `ok:`, 0 fail.
- [ ] **Step 3:** `git status --porcelain tests/ports/golden` empty.
- [ ] **Step 4:** re-bless `tests/ports/asm/mvk.s tests/ports/asm/rmdirk.s`; `git diff` the two — confirm the diff is bodies→extern-calls only.
- [ ] **Step 5:** commit `git commit -am "phase20 t8: migrate mvk, rmdirk to libt2.a (stdout byte-frozen, .s diff reviewed)"`.

### Task 9: `rmk`, `mkdirk`
As Task 8 for `rmk` (argz+rec+msg+the one-off `scmp cpys joinf rm1` stay inline — only the three shared helpers move) and `mkdirk` (`argz rec msg` move; its `mkp` stays inline). Verify `--pc rm`, `--pc mkdir` green, goldens untouched, `.s` diffs reviewed.

### Task 10: `lsk`, `freek`
`lsk` (argz+rec+msg+digits+pad move; `zpad stamp file_line dir_line list` stay inline), `freek` (digits+pad move). `--pc ls`, `--pc free` green. **Watch:** `lsk`'s `digits` is the sign-aware copy — confirm the library `digits` superset renders `lsk`'s pinned sizes byte-identical (the 2 GiB sign face from phase 19 stays correct).

### Task 11: the ten wave-1 ports + close-out records
- [ ] Migrate `echok wck catk headk tailk cmpk writek hexdumpk grepk cpk` (each drops its inline `argz`/`rec`/`msg`/`digits`/`pad` copies, declares externs, links `-lt2`); `check_ports.py --pc` → `ok: 228 case(s), 0 fail`; goldens untouched; each `.s` re-blessed + diffed.
- [ ] Restate freezes for close-out: record the check.c multiset FINAL count+md5 vs `PHASE_START`; the `emit.c` diff-vs-`PHASE_START`; per-bin rootfs byte delta measured + reported (flat-to-up expected, spec Goal).
- [ ] New selfhost baseline: rebuild `root/bin/kiln.bin`, record its new SHA256+size (replaces `834dd25a…/272647`; re-proven on hardware at the merge, not this plan).
- [ ] Re-measure every phase-19 gate at this head (`check_ref` 38/0, `make check`, san, soup FRESH seed, bless audits inert, `check_ports --asm` green).
- [ ] Update `docs/kiln-ports.md` gap 4 (48 copies → 5 library files) and `docs/HANDOVER.md`; commit `phase20 t11: migrate wave-1 ports; close-out records + restated freezes + new selfhost baseline`.

## Self-Review

**1. Spec coverage:** Goal bullets → T1 (`.s` baseline), T2–3 (`extern fn`), T4 (`-c`), T5 (argv face + full prelude), T6 (driver + argv hazard), T7 (archive + twin + member-split), T8–11 (full migration + gates). All "The how" items 1–9 have an owning task. Non-goals (C-facing, allocation, `.a` off-rootfs) are enforced as refusals in T4/T6, not built.

**2. Step scan:** each step is one write/run/commit action; refusals and quiet-invariant runs are their own steps.

**3. Type consistency:** symbol names `kargc`/`kargv` used identically in T4 (referenced), T5 (defined), T6 (hazard test); library members `argz`/`rec`+`msg`/`digits`+`pad` consistent in T4/T7/T8–11; `check_libs.py` case format consistent T6/T7.

**4. Review Focus:** line 1 → T3 Step 3; line 2 → T6 Step 5; line 3 → T7 Step 4; line 4 → T4 Step 4; line 5 → T4 Step 5. All pinned.

**5. Proportion:** plan is ~1.5× the spec; steps are signatures/commands/assertions, no bodies.
