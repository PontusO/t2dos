# Kiln phase 6 — region-`let` name reuse: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A `let` name becomes reusable once the block/region that bound it has lexically closed; shadowing a live binding stays refused; everything that compiles today emits identical bytes.

**Architecture:** Three parser changes (newest-match `sym_find`, block-close `closed` stamping, live-only redefinition gate) plus one checker change (clear a stale `MOVED` entry when a re-binding takes a name the move table still thinks is moved). Resolution stays sequential and pointer-driven; the move checker is untouched except for that clear.

**Tech Stack:** C (kiln compiler: `src/kiln/`), kiln's own language for test programs (`tests/kiln/*.kiln`), Python checkers (`tools/check_*.py`), qemu-arm for runs.

**Spec:** `docs/superpowers/specs/2026-12-06-kiln-phase6-region-let-design.md` — read it first; it carries the semantics table, the mechanism rationale, and the builder-check corrections. This plan argues from it; do not re-decide anything it decided.

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c`, `tests/edit/golden/**`, and every EXISTING `tests/kiln/golden/*.s` (a diff on any of these is a Critical finding; new files may be ADDED by `--bless` for new cases).
- Byte-identity anti-goal: `python3 tools/check_kiln.py --pc --bless` must leave every existing golden byte-identical (`git status --porcelain -- tests/kiln/golden | grep -v '^??'` empty), and `root/bin/editk.bin` must keep sha256 prefix `227f09f8` at every task's end. `root/bin/kiln.bin` WILL move (kiln's source changes) — that is expected, not a violation.
- Bootstrap subset: kiln sources must compile with the committed cc (`make` builds `root/bin/kiln.bin` with it): no `switch`, no `static`, no `goto`, no `do-while`, no floating point (kiln.h:8-11). Plain forward pointer-walks are fine — `sym_find` itself is one.
- Zero error-message wording changes anywhere: all 124 existing suite cases (including every `## error:` pin) pass with their current expected strings.
- Run `make` before any checker; `python3 tools/check_kiln.py --pc` is the kiln suite (green today at `ok: 124 case(s)`).
- Board runs (`--selfhost`, `--board`) need the owner's explicit go-ahead (single serial port; never disturb a `screen`).
- `soup_kiln.py` seeds burned in prior gates: 20261205, 20261207, 20261208 — use a fresh one.
- Commit messages: `kiln: ` prefix, imperative, says what and why.

## Review Focus

Failure modes no single task's happy-path test exercises — each line is pinned by the named task:

1. Re-binding a name the move table still has `MOVED` (closed region, moved buf, later same-name SCALAR/ARRAY let) must compile, not cry "after it was moved" — Task 2's `reuse_movedscalar.kiln`.
2. A compound use after its region closed must keep saying *"this name's region is closed"* even when the program later re-binds the same name — Task 1's `err_closeduse.kiln` (if the gate change degraded it to "not found", this pins it).
3. Both `if`/`else` arms binding the same name: a read after the branches resolves to the LATER-IN-SOURCE cell; when the then-path ran that slot is garbage (documented new-surface, spec "Semantics") — Task 1's `reuse_branch.kiln` pins the deterministic else-ran value.
4. Every existing pinned error string survives the gate/scan rewrite verbatim — Task 1 runs the whole suite for it; Task 3 re-runs everything.
5. Programs that never reuse stay byte-identical — the golden/editk-sha checks in every task's gate steps; Task 3's goldens audit over the whole branch range.

---

### Task 1: Parser — newest-match lookup, block-close stamping, live-only gate

**Files:**
- Modify: `src/kiln/kiln.h` (struct Sym: add one field)
- Modify: `src/kiln/parse.c` (`sym_find` :45-53; new helper; `parse_block` prototype :587 + body :739 + five callers :594/:673/:674/:684/:727 and the no-stamp caller :880; the `let` gate :609)
- Create: `tests/kiln/reuse_region.kiln`, `reuse_if.kiln`, `reuse_loop.kiln`, `reuse_branch.kiln`, `reuse_kind.kiln`, `reuse_arr.kiln`, `reuse_struct.kiln`, `reuse_poison.kiln`, `reuse_readclosed.kiln`, `shadowstatic.kiln`, `err_shadowlive.kiln`, `err_paramlet.kiln`, `err_closeduse.kiln`, `err_bufclosed.kiln`

**Interfaces:**
- Consumes: nothing from other tasks.
- Produces: `struct Sym` has `int closed` (0 = live; kiln's `amalloc` zero-fills, no init code). `sym_find(f, nm)` = newest MATCH (closed allowed, `KMark` skipped, then params). `sym_live(f, nm)` = newest match that is NOT closed (parse.c-internal, used only by the gate). `parse_block(int close)` — TRUE at the five statement callers, FALSE at the function body. Task 2 depends on these names and on the gate line reading `if (sym_live(curfn, nm))`.

- [ ] **Step 1: Write the three red pins** (full text; corpus style: `## expect:`/`## error:` headers, `write(1, &b, len b)` to stream, `exit(0)`):

`tests/kiln/reuse_region.kiln`:
```
## expect: AB
fn main() -> int {
  region a { let b = buf in a; push b, 65; write(1, &b, len b); }
  region a { let b = buf in a; push b, 66; write(1, &b, len b); }
  exit(0);
}
```

`tests/kiln/reuse_if.kiln` (sibling `if` blocks AND sibling bare blocks — the bare block is the caller `parse.c:594` must also stamp):
```
## expect: 346
fn main() -> int {
  if (1) { let t = 3; putchar(t + 48); }
  if (1) { let t = 4; putchar(t + 48); }
  { let u = 5; }
  { let u = 6; putchar(u + 48); }
  exit(0);
}
```

`tests/kiln/err_shadowlive.kiln`:
```
## error: redefinition
fn main() -> int {
  let t = 1;
  if (t) { let t = 2; }
  exit(0);
}
```

- [ ] **Step 2: Verify red.** `make 2>&1 | tail -1` then compile each directly: `build/host/kiln -o /tmp/opencode/r.bin tests/kiln/reuse_region.kiln` must fail with `redefinition of a name in this function` at the second `let b`.

- [ ] **Step 3: Implement the parser change.**
  1. `kiln.h` struct Sym, after the `int ismut;` line: `int closed;` with a one-line comment (`a binding whose block closed: frees the name for reuse, never the slot`).
  2. `sym_find` (parse.c:45): forward-scan `f->locals` remembering the LAST cell whose `kind != KMark && !strcmp(name)`; return it if found; else the existing params scan unchanged. (Closed cells ARE valid resolution targets — only the gate excludes them.)
  3. New `struct Sym *sym_live(struct Fn *f, char *nm)` directly below `sym_find`: same shape but additionally skipping `s->closed` in both loops (params have no closed cells — the flag is let-only — but keep the walk uniform). Comment: the gate's question is "is a binding LIVE here", not "was this name ever used".
  4. `parse_block` (prototype :587, body :739) gains `int close`. On entry, snapshot the locals tail: walk `curfn->locals` to the last cell (`0` when empty). Before returning after the closing `}`, when `close` is TRUE: `s = tail ? tail->next : curfn->locals; while (s) { if (s->kind != KMark) s->closed = 1; s = s->next; }`. (Nested blocks stamped theirs already; restamping is harmless. The region `KMark` cell is linked BEFORE `parse_block` is entered — parse.c:720 — so the walk starts past it; inner blocks' region marks are skipped by the `KMark` test.)
  5. Callers: `parse_block(1)` at :594 (bare block), :673/:674 (if/else), :684 (while), :727 (region); `parse_block(0)` at :880 (fn body).
  6. Gate :609: `if (sym_find(curfn, nm))` → `if (sym_live(curfn, nm))`, keep the message verbatim; adjust the two-line comment above it (the scope is no longer "flat" — it is one LIVE binding per name; a closed one frees the name).
  7. `grep -n parse_block src/kiln/` — every prototype and caller updated (it is parse.c-file-scope; if a kiln.h declaration exists, update it too).

- [ ] **Step 4: Green the pins.** Re-run the two reuse compiles: exit 0, and under qemu `qemu-arm ./host_linux -r root /tmp/opencode/r.bin` prints `AB` (copy the .bin where host_linux can see it or use check_kiln). `err_shadowlive` still fails with the pinned message.

- [ ] **Step 5: Write the remaining eleven cases** (one small file each; copy idioms: arrays `[byte; 4] in r` from `arr.kiln`, structs `Point { 1, 2 } in r` from the struct corpus, moves = pass by value `fn take(b buf) -> int` per `err_arrmove.kiln`'s shape):
  - `reuse_loop.kiln` — `let w` inside a `while` body (scalar, rebound each pass, stream one char per pass), plus `region` + `let b = buf in r` inside the loop; and after the loop, a fresh sibling-block `let w` — expect a deterministic string.
  - `reuse_branch.kiln` — `if (c) { let v = 1; } else { let v = 2; }` with `c` from a runtime-false condition (e.g. a flag set at run time), read `v` after the branches: pins the else cell's value 2 (Review Focus 3; comment in the case: with the THEN path the same read is garbage — new-surface, spec-documented).
  - `reuse_kind.kiln` — `region a { let x = buf in a; push x, 65; write(1, &x, len x); }` then a sibling `{ let x = 66; putchar(x); }` — expect `AB`: the same name as compound then scalar.
  - `reuse_arr.kiln` — two sibling regions each `let a = [byte; 4] in r`, write through `a[0]`, stream distinct bytes.
  - `reuse_struct.kiln` — two sibling regions each `let p = Point { n, n } in r`; pass one to `fn take(p Point) -> int` in the first, reuse the name fresh in the second; stream the sum.
  - `reuse_poison.kiln` — region one binds `let b = buf in r`, MOVES it (`take(b)` by value); sibling region re-binds `let b = buf in r` (via `mv_bind`'s re-own, which clears `mvline`) and uses it — expect the stream. (Compiles WITHOUT Task 2: the compound path re-owns. This case locks that.)
  - `reuse_readclosed.kiln` — `if (1) { let t = 5; } putchar(t + 48);` — today's looseness, still compiles, pin `5` (Review Focus: the pre-existing behavior the spec keeps).
  - `shadowstatic.kiln` — `int g;` + `fn f() -> int { let g = 3; return g; }` main sets `g = 4`, streams `putchar(g + 48)` (static, 4) then `putchar(f() + 48)` (local, 3): `## expect: 43`, pinning the sequential resolution.
  - `err_paramlet.kiln` — `## error: redefinition` — `fn f(int x) -> int { let x = 1; return x; }`.
  - `err_closeduse.kiln` — `## error: region is closed` — region closes, a `push b, 1;` on the old `b`, and a LATER sibling `region a { let b = buf in a; }` exists after it (the resolution-priority pin, Review Focus 2).
  - `err_bufclosed.kiln` — `## error: innermost region` — `region r { }` closes, then `{ let b = buf in r; }`: naming a CLOSED region keeps today's exact refusal (verified 2026-12-06: `'r' is not the innermost region here`; same substring `err_regname` pins — the reuse gate must not have opened this door).

- [ ] **Step 6: Suite green + byte-identity.**
  - `python3 tools/check_kiln.py --pc 2>&1 | tail -3` → `ok: 138 case(s)` (124 + 14).
  - `python3 tools/check_kiln.py --pc --bless` then `git status --porcelain -- tests/kiln/golden | grep -v '^??'` → EMPTY (only NEW `reuse_*.s`/`shadowstatic.s` untracked additions); `git status --porcelain -- tests/edit/golden` → EMPTY.
  - `make 2>&1 | tail -1` (regenerates `root/bin/*` with the changed kiln) then `sha256sum root/bin/editk.bin | cut -c1-8` → `227f09f8`.
  - `python3 tools/check_edit.py --pc 2>&1 | tail -1` → `ok: 14 case(s)`; `python3 tools/check_edit.py --kiln 2>&1 | tail -1` → `ok: 14 case(s)`.
  - `make check 2>&1 | tail -1` and `python3 tools/check_ref.py 2>&1 | tail -1` → rc 0 / `different: 0` (compiler untouched — must stay 38/0).

- [ ] **Step 7: Commit** everything (new goldens included): `kiln: reuse a let name once its region or block closed - live-only gate, newest-match lookup`.

### Task 2: Checker — a re-binding clears a stale MOVED entry

**Files:**
- Modify: `src/kiln/check.c` (the NLet arm of `check_expr1`, ~:1094: the `NArrNew` path and the plain-scalar tail — the paths that do NOT reach `mv_bind`)
- Create: `tests/kiln/reuse_movedscalar.kiln`

**Interfaces:**
- Consumes: Task 1's parser (the case cannot parse before it). `mv_find(name)` / `mvstate[]` / `mvline[]` / `mvdep[]` / `regchkn` are existing check.c machinery.
- Produces: nothing for later tasks beyond behavior.

- [ ] **Step 1: Write the red pin.** `tests/kiln/reuse_movedscalar.kiln` (the Review Focus 1 shape — the post-rebind read MUST be non-argument; argument positions skip the `mv_use` read check and would pin nothing. Both re-binding paths that skip `mv_bind` are pinned: the scalar tail on the second line, the `NArrNew` path on the third region):
```
## expect: 7A
fn take(b buf) -> int { return 0; }
fn main() -> int {
  region a { let b = buf in a; push b, 1; take(b); }    # b moves: stale MOVED entry
  { let b = 7; let n = b; putchar(n + 48); }            # scalar re-binding compiles
  region a { let b = [byte; 2] in a; b[0] = 65; write(1, &b, 1); }  # array too
  exit(0);
}
```

- [ ] **Step 2: Verify red.** `build/host/kiln -o /tmp/opencode/m.bin tests/kiln/reuse_movedscalar.kiln` fails: stderr contains `after it was moved`.

- [ ] **Step 3: Implement the clear** in check.c's NLet arm: wherever an NLet path completes WITHOUT calling `mv_bind` — (a) the `NArrNew` binding path and (b) the plain-scalar tail after `check_expr(nd->a)` — do:
```c
i = mv_find(nd->sym->name);
if (i >= 0) { mvstate[i] = LIVE; mvline[i] = 0; mvdep[i] = regchkn; }
```
  (one shared helper `mv_reset(struct Sym *s)` in check.c if both sites need it — name it `mv_reset`, comment: a fresh binding revives the NAME; the old value is gone with its region, the table must not still mourn it). Do NOT touch `mv_bind` itself, and do NOT clear on any path a program legal today already reaches with an entry (scalar/array lets never created entries before this phase — the clear is unreachable for old programs).

- [ ] **Step 4: Green + control.** The case compiles, runs, prints `7A`. Control unchanged: `python3 tools/check_kiln.py --pc 2>&1 | tail -2` → `ok: 139 case(s)` with every existing `## error: ...moved` case (err_clonemoved, err_arrmove, err_contmove, err_breakdeep) still refusing — a use of the OLD moved name without re-binding must still error.

- [ ] **Step 5: Byte-identity gate** (same three checks as Task 1 Step 6's tail: bless-diff empty except tracked files, `editk.bin` `227f09f8`, `check_edit --pc` + `--kiln` 14/14).

- [ ] **Step 6: Commit**: `kiln: a re-binding clears a stale MOVED entry - the scalar/array NLet paths revive the name`.

### Task 3: Close-out — full gates, hygiene sweeps, docs

**Files:**
- Modify: `docs/NOTES-kiln.md` (append `## Current state (Phase 6 complete)` block)
- Modify: `docs/HANDOVER.md` (new `0r.` entry ABOVE `0q.`, house style: spec/plan/ledger/branch/commits header, findings, gates with numbers, honest tail)

**Interfaces:**
- Consumes: Tasks 1-2 final state.
- Produces: the integrated, gated phase.

- [ ] **Step 1: Full hygiene set, all from the phase head:**
  - `make 2>&1 | tail -1`; `python3 tools/check_kiln.py --pc 2>&1 | tail -1` (139); `python3 tools/check_edit.py --pc 2>&1 | tail -1`; `python3 tools/check_edit.py --kiln 2>&1 | tail -1`; `make check 2>&1 | tail -1`; `python3 tools/check_ref.py 2>&1 | tail -1` (`identical: 38, different: 0`).
  - `bash tools/san_kiln.sh 2>&1 | tail -1` (expect hits: 0; run count grows with the new cases — record it).
  - `python3 tools/soup_kiln.py --seed 20261210 2>&1 | tail -1` (fresh; 0 hits 0 timeouts).
  - Goldens audit over the branch: `git diff --stat <base>..HEAD -- tests/kiln/golden tests/edit/golden` → additions only (`reuse_*.s`, `shadowstatic.s`, `reuse_movedscalar.s`); zero `M` lines; `sha256sum root/bin/editk.bin` still `227f09f8`; record `sha256sum root/bin/kiln.bin | cut -c1-8` (moved — expected) and both binary sizes.

- [ ] **Step 2: Docs.** NOTES block and HANDOVER `0r.` entry: the rule in one sentence (one LIVE binding per name; closing a block frees the name; shadowing live stays refused), the four mechanism changes incl. the builder-check catch (the stale-MOVED clear — call it out as the one prediction the design got wrong), the kept-looseness decision (scalar read after closed block; branch-join garbage documented), gate numbers with their values, and the honest tail (region names already reusable; `0m`'s friction list now empty).

- [ ] **Step 3: Commit docs**: `kiln: phase 6 close-out - region-let reuse lands, 0m's friction list is empty`.

- [ ] **Step 4: Board legs — ONLY on the owner's explicit go-ahead** (single serial port; `fuser /dev/ttyACM2` free first, never disturb a `screen`): `python3 tools/check_toolchain.py --selfhost` → SEVEN IDENTICAL incl. kiln (mandatory: `src/kiln/**` changed), and `python3 tools/check_edit.py --board` → FULL 16/16. Record both in the ledger and amend the docs commit if numbers changed.

- [ ] **Step 5: Hand to finishing-a-development-branch** with the evidence table (base = the commit `kiln-6` was cut from; note main locally carries the two spec commits `ff9ce71`/`47a13b0` as ancestors of the branch — the merge is a fast-forward and the push delivers spec + plan + phase together).
