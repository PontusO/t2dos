# Kiln phase 39 — immutable length in context — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Widen the len38 emitter proof so argwalk's hot loops 43/56 — nested inside other loops, inside `if` arms, with calls elsewhere in the same function — drop the runtime bounds check on the proved `fb[m]` guard, with the length-capture rule, the guard recording, and every refused shape unchanged.

**Architecture:** All compiler changes land in the len38 proof block of `src/kiln/emit.c` (constants 1605-1627, helpers 1629-1763, `len38_cand` 1765-1827, collection 1829-1885, scan 1887-1892, guard match 1901-1913, elision site 2519-2534, scan hook 3703). The proof grows from a straight-line window to a path window: the scan becomes two-phase (discover the whole function first, then validate each loop against the window law W1-W6 of the spec), because the law's re-entry and sibling-arm cases need events that come after the candidate in walk order. New fixtures under `tests/kiln/optcases/` pin each widening: positives are `## opt: bless-plain` cases whose blessed `-O` golden shows the elision; negatives are `## opt: plain` cases whose three faces must stay byte-identical. The argwalk digest (`check 758925`, `tools/bench_kiln.py`) is the behavior gate.

**Tech Stack:** C (the kiln compiler: host build `build/host/kiln` via gcc, bootstrap build `root/bin/kiln.bin` via `src/compiler/cc`), Python harnesses (`tools/check_kiln.py`, `tools/bench_kiln.py`), qemu-arm + `host_linux`, emitted ARM assembly.

**Spec:** `docs/superpowers/specs/2027-01-01-kiln-phase39-immutable-length-in-context-design.md` (read it first; the plan argues from it, including its "Corrections during planning" section).

## Global Constraints

- `src/kiln/*.c` must stay inside the subset the committed cc compiles: `make` builds `root/bin/kiln.bin` with `src/compiler/cc` (Makefile:58-64), and `check_toolchain.py --selfhost` must keep the seven tools byte-identical. No new syntax; plain C in the existing file's style.
- The elision is -O only (`len38_scan` runs under `optO && optSpeed`, emit.c:3703). Plain and -Os faces keep their pinned bytes; every new negative fixture uses the `## opt: plain` contract.
- Guard recording invariant: `len38_guard` (1901) matches only the exact node recorded at proof time — base sym `== len38base[c]`, index sym `== len38counter[c]`, pointer identity. Nothing in this phase widens it.
- Length-capture invariant: `L` must come from a `let L = len fb` in the window, `fb` a direct non-param `KBuf`. Loops 33/35/40 of argwalk (literal or `argc()` bounds) and the existing refusal fixtures must stay refused.
- Fixture numbers: `range50` is taken (phase-38 nested-refusal pin — Task 2 flips it); new cases are `range51`..`range58` (verified free 2027-01-01). Optcases carry `## opt: plain|bless|bless-plain`; a missing contract header is a harness error.
- Elision fingerprint: the non-elided guard site emits `ldr r2, [r1]` + `cmp r0, r2` + `blo.w` + the trap `b.w`; the elided site emits only `ldr r3, [r1, #8]` / `adds r0, r0, r3` / `ldrb r0, [r0]` (emit.c 2522-2534). Attribute every golden delta against this.
- Plain English in commit messages and docs (owner ruling 2026-12-19). The commit hook stamps the model trailer automatically — never hand-edit it.
- Board legs run automatically once the work they check is done, but one at a time on the single serial port; never kill the user's `screen` session.
- No merge and no push without the owner's explicit word.
- Baselines (Task 1 re-measures all of them in-session; never compare against an old table — phase-23 drift lesson): `check_kiln.py --pc` all-ok (516 cases at phase-38 close), `check_kiln.py --opt-asm` all-ok, argwalk digest `check 758925`, `check_ports.py --pc --opt` has 8 documented `ls`/`dir` failures (not a regression).

## Review Focus

The five failure modes most likely to bite, each pinned by the test named:

1. **Sibling-arm hazard:** an `if` arm off the candidate's path whose join reaches the head without re-passing `let L = len fb`, holding a length-changing event (e.g. `clear fb`) — must refuse, or the elided guard reads out of bounds. Pinned by `range51` (Task 2, `## opt: plain`).
2. **A call hidden in a `while`/`if` condition on the window path:** today's function-wide scan catches it; the window-local scan must too, or dropping the function-wide scan is a soundness regression. Pinned by `range53` (event form, Task 3) plus the throwaway condition-form check in Task 3 step 4.
3. **Over-fire on refused shapes or on the wrong faces:** plain and -Os must stay byte-identical wherever the rule refuses; a `plain`-contract case whose -O bytes differ is a fail. Pinned by every task's `--opt-asm` run plus the `plain` contracts of range51/53/55/58.
4. **A real trap going silent:** a loop whose guard index can exceed the length must keep its bounds check. Pinned by `range35` (runtime trap pin, every `--pc` run), `range58` (asm-level wrong-counter index, Task 5), and the existing `range42`/`range44`/`range45` refusal pins staying green.
5. **Digest drift:** argwalk's `check` line must stay `758925` across all five builds. Pinned by `bench_kiln.py --pc --only argwalk` in Tasks 1 and 6.

---

### Task 1: Probe — the real gate stack (read-only)

**Files:**
- Modify (temporarily, reverted before commit): `src/kiln/emit.c` (`len38_cand` 1765, `len38_collect_stmt` 1846)
- Create: `docs/NOTES-phase39.md`

**Interfaces:**
- Consumes: nothing (first task).
- Produces: the gate-stack table in `docs/NOTES-phase39.md` that Tasks 2-6 argue from; the in-session baseline numbers (case counts, argwalk digest + times); the go/no-go ruling.

- [ ] **Step 1: Build and record the in-session baselines**

Run: `make` — Expected: exit 0.
Run: `python3 tools/check_kiln.py --pc 2>&1 | tail -2` — Expected: `ok: 516 case(s)` (record the actual count; if it differs from 516, record what it is — the suite must not gain failures at any later step).
Run: `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2` — Expected: all-ok line; record the app/golden/opt-case counts.
Run: `python3 tools/bench_kiln.py --pc --only argwalk 2>&1 | tail -10` — Expected: every build prints `check 758925`; record the kiln/kiln -O ms values as the timing baseline (qemu timings are noisy — record all three runs' spread if `--verbose` is used).

- [ ] **Step 2: Add the probe instrumentation**

In `src/kiln/emit.c`, add a `#ifdef LEN38_PROBE` block that prints one line per loop from `len38_cand`'s refusal points and from `len38_collect_stmt`'s eligibility test: the loop's line, the head's bound sym, and the first refusing gate in the code's own order — `eligible` (1773, with the `straight`/`prefix_bad`/`depth` values), `head-shape` (1773-1777), `direct-scalar` (1780), `li/mi` (1781-1795, with the prefix event count and `prebase`), `alias-risk` (1796), `prefix-event` (1802-1812), `latch` (1815-1816), `body-bad` (1817-1818, with `len38tmpn`/`len38clatch_seen`). Use `fprintf(stderr, ...)`. Same style as the repo's `CC_DEBUG` convention (AGENTS.md).

Build the probe binary manually (do not change the Makefile):
`gcc -O2 -w -I . -I src/kiln -DLEN38_PROBE -o /tmp/kiln39-probe src/kiln/*.c`

- [ ] **Step 3: Run the probe over the targets**

Run `/tmp/kiln39-probe -O -S -o /dev/null tests/kbench/argwalk.kiln 2>&1 | grep LEN38` (or however the probe line is tagged) and record the first refusing gate per loop: 33, 35, 40, 43, 56. Expected from the committed code's own order: loop 33 refuses at `head-shape` (top level, so eligible passes; the literal bound 250000 refuses it). Loops 35/40/43/56 refuse at `eligible` first — all are nested (`len38depth > 0`) and 40/43/56 also sit in `if` arms (collected with `straight = 0`, 1863-1864) — so the gates behind eligible (head-shape, li/mi, alias-risk) never run for them. The spec's "alias-risk is gate 1" holds only for a straight top-level candidate: confirm it with a throwaway probe run (a top-level `let L = len fb` loop plus one user call must show `alias-risk`, with `arg`'s `M` contract and the prelude `put_int`/`print` calls behind it). Record the truth per loop — the plan's task order does not change, but NOTES must.
Also run the probe over `tests/kiln/optcases/range50.kiln` and `range41.kiln` (the nested and straight phase-38 pins) and record their gates.

- [ ] **Step 4: Confirm the alias-risk causes and count window events**

Confirm from `src/kiln/main.c:61` that `arg` is builtin 201 with contract `iM` (the `M` trips `len38_call_risk`, emit.c:1650), and from `src/kiln/prelude.kiln` that `put_int`/`print` are user fns (`builtin_num < 0`, emit.c:1645). Count the prefix events each argwalk candidate would collect if eligibility and collection were widened (the probe's prefix count at the refusal point, plus a manual count of the window from `let L = len fb` at argwalk.kiln:37 to each head) against `LEN38PREMAX` (64). Expected: well under 64; if any window exceeds 48, note it — Task 2 raises `LEN38PREMAX` to 128 in the same commit.

- [ ] **Step 5: Remove the instrumentation and verify the build is clean**

Revert the `LEN38_PROBE` edits; `git diff --stat src/kiln/emit.c` must be empty. Rebuild: `make` — Expected: exit 0, `build/host/kiln` and `root/bin/kiln.bin` fresh.

- [ ] **Step 6: Write `docs/NOTES-phase39.md`**

Sections: goal; the baseline numbers from Step 1; the gate-stack table (loop, line, first refusing gate, the gates behind it, causes); the alias-risk confirmation; the window-event counts; the go/no-go ruling. The go/no-go rule (spec exit criteria): if any gate cannot be widened without weakening the capture rule or the guard recording, write the finding and STOP — later tasks are not started. Otherwise: "GO" with the per-gate widening notes Tasks 2-5 need.

- [ ] **Step 7: Commit**

```bash
git add docs/NOTES-phase39.md
git commit -m "kiln: phase 39 probe - the real gate stack for argwalk's hot loops"
```

---

### Task 2: Two-phase window collection (nested and branched candidates)

**Files:**
- Modify: `src/kiln/emit.c` — `len38_scan` (1887), `len38_collect*` (1829-1885), `len38_cand` (1765-1827), constants (1605-1627)
- Modify: `tests/kiln/optcases/range50.kiln` (header comment only)
- Modify (blessed): `tests/kiln/golden-opt/range50.s`, `tests/kiln/golden-opt/range50.os.s`
- Create: `tests/kiln/optcases/range51.kiln`
- Modify: `docs/NOTES-phase39.md` (what landed)

**Interfaces:**
- Consumes: Task 1's gate-stack table and baseline numbers.
- Produces: a two-phase `len38_scan` — phase 1 discovers every `while` loop in the function (walk order) and records each loop's position in the event array; phase 2 validates each discovered loop through a new function `int len38_window_ok(struct Fn *f, struct Node *loop)` implementing W1-W5 over the completed walk. The external contract is unchanged: `len38_scan` still fills `len38loop[]`/`len38base[]`/`len38counter[]`/`len38guards[]`/`len38ng[]` and returns the candidate count; `len38_find`/`len38_guard`/`emit_loop` (3585-3610)/the elision site (2519-2534) are untouched. Tasks 3-5 hook into `len38_window_ok` and the body/expression grammars it calls.

The window law, pinned (spec W1-W5; the mechanism below is the recommended shape — the fixtures and the law decide behavior):

- **Forward slice:** the events after the last `let L = len fb` (`li`) up to the candidate's position in walk order, plus the conditions of every `while`/`if` node whose span contains part of the path. Events before `li` are exempt — the window restarts at every `L` init (this is what exempts argwalk's `arg(i, fb)` at argwalk.kiln:36, which runs before `let L = len fb` at :37 on every path).
- **Quiet whitelist (W3):** the window walk is its own small grammar, wider than Task 5's body grammar on purpose (a store value's operators cannot change a length; calls, borrows and length-changes refuse in both). Accept: `NInt`; `NVar` direct scalars; all six comparisons `TEq`/`TNe`/`TLt`/`TGt`/`TLe`/`TGe` (argwalk needs `TEq`: `fb[0] == 45` and `tlen[k] == L` are on loop 43's path); `TAnd`/`TOr`; scalar arithmetic `TPlus`/`TMinus`/`TMul`/`TDiv`/`TPercent` (a div/mod-by-zero trap is emitted by ordinary codegen and the elision never removes it); reads — `NIndex` whose base passes `len38_direct_read` (index walked recursively); stores and lets whose target is quiet — a direct non-param scalar, or an index into a direct non-param buf/array (contents change, the length word does not) — with index and value walked recursively; the two required inits (`li`, and the counter's `let m = 0`, which re-entry paths re-run); the unit latch. Refuse: every other store to `L` or `m`; `NCall`, `NBorrow`, `NPush`, `NClear` (length-changing); unknown kinds. The window walk records no guards — guard recording stays in `len38_expr`/`len38_body_stmt` only. The phase-38 comment's post-index-writeback danger (optk.c:4592: a post-index load writes its base) is covered: no writeback spelling is on the list.
- **Sibling absorption (W5):** an `if` arm not on the candidate's path is absorbed — its events exempt — iff every path from its join back to the head re-passes `L`'s init. Sound structural rule: absorbed iff some loop enclosing the fork has `li` inside its body (then every exit from the arm reaches the head only through that loop's back-edge → body top → `li` again). Not absorbed → the arm's subtree must pass the quiet whitelist (recursively).
- **Re-entry catch-all (W4):** a candidate whose `li` lies outside every loop enclosing the candidate (the range51 shape) must also pass the whitelist over the events after it up to the segment end — its re-entry path does not re-pass `li`.
- **Do NOT use the naive flat rule** "every event after `li` must be quiet": the `total = (total + v) % 1000003` store at argwalk.kiln:62 falls after `li` — inside the candidate's own arm for loop 56 (its re-entry path passes it before re-passing `li` via loop 35's body top) and inside the sibling arm for loop 43. The forward slice plus absorption exempt both; the flat rule would refuse both. (`TPercent` itself is fine on the whitelist — the flat rule is about WHERE events are judged, not which operators are allowed.)
- Eligibility: drop `!len38depth` from the test at 1852; keep `prefix_bad` as a hard stop. The `straight` parameter becomes obsolete for eligibility (the path walk replaces it); keep the `len38_collect_child` save/restore discipline for whatever events remain.
- `LEN38MAX` stays 8; raise `LEN38PREMAX` to 128 only if Task 1 Step 4 says a window needs it.

- [ ] **Step 1: Write the two fixtures and confirm the failing state**

Create `tests/kiln/optcases/range51.kiln` (the sibling-arm negative — it must refuse before and after this task):

```
# opt case: phase 39 negative - a sibling arm with a path back to the
# candidate head that skips L's re-init. The candidate sits in the else
# arm; the then arm clears fb. L's init is outside the outer loop, so no
# path from the then arm's join back to the candidate head re-passes
# let L = len fb, the arm is not absorbed, and its clear fb is a
# length-changing event on a multi-trip path: the window law refuses and
# the guard must stay on every face.
buf fb;

fn main() -> int {
  region s {
    push fb, 0;
    push fb, 0;
    let L = len fb;
    let outer = 0;
    let total = 0;
    while (outer < 3) {
      if (outer == 1) {
        clear fb;
      }
      else {
        let m = 0;
        while (m < L) {
          total = total + fb[m];
          m = m + 1;
        }
      }
      outer = outer + 1;
    }
    exit(total);
  }
}
## exit: 1
## opt: plain
```

(`m` is scoped to the else block, so the exit reads `total` only. When run, the kept check traps at outer==2 — fb is empty after `clear fb`, the guard reads `fb[0]`, exit 1 — but optcases are never executed by the harness: the binding pin is the byte-level `## opt: plain` contract. A misfire that elides the guard would read out of bounds and exit with a garbage code instead.)

Confirm the current state: `build/host/kiln -O -S -o /tmp/r51.s tests/kiln/optcases/range51.kiln` — Expected: compiles; `grep -c 'blo' /tmp/r51.s` shows the guard's bounds check present (no elision — the depth gate refuses).

- [ ] **Step 2: Implement the two-phase scan and the window check**

Restructure `len38_scan` per the Interfaces block: phase 1 discovers loops (a new `struct Node *len38disc[]` list, cap 64 — overflow skips discovery beyond it, which is safe: a missed candidate is a refusal), phase 2 runs `len38_window_ok` per discovered loop, then the existing head/body/latch/guard checks and recording. Phase 1 must record statements AND `if`/`while` conditions unconditionally, in walk order, with their loop/arm attribution — today 1872 records straight-line statements only and 1861-1866 record neither conditions nor arm events, and the window walk needs both. Move the prefix-event checks of `len38_cand` (1802-1812) into the window check's whitelist walk. Keep `len38_pure`, `len38_latch`, `len38_counter_init`, `len38_final_latch`, the body walk, and the guard recording as they are — Task 2 changes eligibility and windowing only, not the grammars.

- [ ] **Step 3: Confirm the positive flip on range50 and attribute the delta**

Run: `build/host/kiln -O -S -o /tmp/r50.s tests/kiln/optcases/range50.kiln && diff /tmp/r50.s tests/kiln/golden-opt/range50.s` — Expected: the diff removes exactly the elision fingerprint (`ldr r2, [r1]`, `cmp r0, r2`, `blo.w`, the trap `b.w`, the `kL` label) at the single `fb[m]` guard site, and nothing else. Every remaining conditional branch in the loop must have its own `cmp` in front of it (note any that does not for Task 6).
Run: `python3 tools/check_kiln.py --opt-asm 2>&1 | grep -A2 range50` — Expected: FAIL "kiln -O -S differs from .../range50.s" (the golden still pins the refused shape) — this is the failing test proving the rule now fires. (range50 is an optcase, so its contract leg runs under `--opt-asm`, not `--pc`.)
Run: `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2` — Expected: range51 passes its `plain` contract (still refuses); range50 is the only failure; no other opt case changed.

- [ ] **Step 4: Flip range50's pin and bless**

Edit `tests/kiln/optcases/range50.kiln`'s header comment: it is now the phase-39 nested positive pin (the inner candidate fires on -O; the outer loop with the literal bound stays refused). The contract stays `## opt: bless-plain`.
Run: `python3 tools/check_kiln.py --bless-optasm` — Expected: rewrites `range50.s`/`range50.os.s` (and anything else that changed — see Step 5).
Run: `git status --short tests/kiln/golden-opt/ tests/kiln/golden/ tests/ports/optasm/` — Expected: only `range50.s` and `range50.os.s` (plus range51 has no golden — `plain` contract). Any other golden moved means the rule fired somewhere unexpected: stop, attribute it, and either fix the rule or record why the fire is correct before blessing anything else.

- [ ] **Step 5: Full green run**

Run: `python3 tools/check_kiln.py --pc 2>&1 | tail -2` — Expected: `ok: <baseline> case(s)`, zero FAIL.
Run: `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2` — Expected: all-ok, opt-case count = baseline + 1 (range51).
Run: `make` — Expected: exit 0 (this also builds `root/bin/kiln.bin` with the committed cc — the bootstrap proof that the emit.c changes stay in subset).
Run: `python3 tools/bench_kiln.py --pc --only argwalk 2>&1 | grep -c 'check 758925'` — Expected: 5 (all five builds still agree; argwalk itself is still unoptimized — its loops refuse at the alias gate until Task 3).

- [ ] **Step 6: Record and commit**

Append to `docs/NOTES-phase39.md`: what landed (two-phase scan, window check, absorption rule), the range50 delta attribution, the new counts.

```bash
git add src/kiln/emit.c tests/kiln/optcases/range50.kiln tests/kiln/optcases/range51.kiln tests/kiln/golden-opt/range50.s tests/kiln/golden-opt/range50.os.s docs/NOTES-phase39.md
git commit -m "kiln: phase 39 - window collection through nested and branched contexts"
```

---

### Task 3: Window-local call gate (replace the function-wide alias scan)

**Files:**
- Modify: `src/kiln/emit.c` — `len38_alias_risk`/`len38_alias_form`/`len38_call_risk` (1641-1676), the gate at `len38_cand` 1795-1796, the window check from Task 2
- Create: `tests/kiln/optcases/range52.kiln`, `tests/kiln/optcases/range53.kiln`
- Modify (blessed): `tests/kiln/golden-opt/range52.s`, `tests/kiln/golden-opt/range52.os.s`, `tests/kiln/golden-opt/range52.plain.s`
- Modify: `docs/NOTES-phase39.md`

**Interfaces:**
- Consumes: Task 2's `len38_window_ok` (the whitelist walk it performs over path events and conditions).
- Produces: `int len38_fn_borrow_risk(struct Fn *f)` — the function-wide scan that remains: `NBorrow` anywhere in the body refuses (borrow lifetimes are not locally provable), and a `KBuf`/`KStructB` param refuses (an alias from the caller). The function-wide CALL scan (`len38_alias_form`'s `NCall` arm) is gone; call/borrow quietness inside the window is the whitelist walk's job — it must cover every node on the path, including `while`/`if` conditions (a call in a condition was caught by the function-wide scan today; the window scan must catch it too, or dropping the scan is a soundness regression).

- [ ] **Step 1: Write the two fixtures and confirm the failing state**

Create `tests/kiln/optcases/range52.kiln` (positive — a user call before the window):

```
# opt case: phase 39 positive - a user call before the window. touch() is
# not a builtin, so the phase-38 function-wide alias scan refused the whole
# function. The window law exempts it: the call runs before let L = len fb,
# so it is on no path from the last L init to the guard, and the -O face
# may elide the guard.
fn touch(int x) -> int {
  return x;
}

buf fb;

fn main() -> int {
  region s {
    let z = touch(0);
    push fb, 0;
    push fb, 0;
    let L = len fb;
    let m = 0;
    let total = 0;
    while (m < L) {
      total = total + fb[m];
      m = m + 1;
    }
    exit(m + total + z);
  }
}
## exit: 2
## opt: bless-plain
```

Create `tests/kiln/optcases/range53.kiln` (negative — a call inside the window):

```
# opt case: phase 39 negative - a call inside the window. touch() runs
# after let L = len fb, on the path to the guard, so the window-local
# call gate refuses: the guard must stay on every face.
fn touch(int x) -> int {
  return x;
}

buf fb;

fn main() -> int {
  region s {
    push fb, 0;
    push fb, 0;
    let L = len fb;
    let z = touch(0);
    let m = 0;
    let total = 0;
    while (m < L) {
      total = total + fb[m];
      m = m + 1;
    }
    exit(m + total + z);
  }
}
## exit: 2
## opt: plain
```

Confirm the current state: `build/host/kiln -O -S -o /tmp/r52.s tests/kiln/optcases/range52.kiln` — Expected: the guard's bounds check present (the function-wide scan refuses on `touch`).

- [ ] **Step 2: Implement the split**

Replace the `len38_alias_risk(f)` call at 1795-1796 with `len38_fn_borrow_risk(f)` (the two staying parts: the param scan and an `NBorrow`-only form scan). The window walk refuses every `NCall`/`NBorrow` node on the path (W3: "any call, any borrow") — there is no exempt-builtin list in this phase; `arg` is exempt only by being outside every window. With the function-wide call scan gone, `len38_call_risk`'s builtin-contract logic (1641-1656) and `len38_alias_form`'s `NCall` arm have no callers: delete them in this commit and note the deletion in NOTES.

- [ ] **Step 3: Confirm both fixtures**

Run: `build/host/kiln -O -S -o /tmp/r52.s tests/kiln/optcases/range52.kiln` — Expected: the elision fingerprint gone at the `fb[m]` site (the guard elided; `grep -c 'blo' /tmp/r52.s` drops by one versus the pre-change count).
Run: `build/host/kiln -O -S -o /tmp/r53.s tests/kiln/optcases/range53.kiln` — Expected: the guard's bounds check present (refused).
Run: `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -3` — Expected: range53 passes `plain`; range52 fails only for the missing golden (Step 4 blesses it).

- [ ] **Step 4: The condition-form check (throwaway, not committed)**

Create `/tmp/r52c.kiln` (throwaway, not committed): a top-level candidate with a call in an `if` condition between `let L = len fb` and the loop — the condition is on the window path, so the candidate must refuse:

```
fn touch(int x) -> int { return x; }
buf fb;
fn main() -> int {
  region s {
    push fb, 0;
    push fb, 0;
    let L = len fb;
    let m = 0;
    let total = 0;
    if (touch(0)) { total = total + 0; }
    while (m < L) {
      total = total + fb[m];
      m = m + 1;
    }
    exit(m + total);
  }
}
```

Compile it: `build/host/kiln -O -S -o /tmp/r52c.s /tmp/r52c.kiln` — Expected: the `fb[m]` guard's bounds check PRESENT (the condition's call is on the window path → refuse). The arm body is a whitelisted scalar store, so the refusal is attributable to the condition's call alone. This pins the regression the function-wide scan used to cover. Delete the throwaway after.

- [ ] **Step 5: Bless, full green run, record, commit**

Run: `python3 tools/check_kiln.py --bless-optasm` then `git status --short tests/kiln/golden-opt/` — Expected: only range52's three goldens added.
Run: `python3 tools/check_kiln.py --pc 2>&1 | tail -2` and `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2` — Expected: zero FAIL; opt-case count = previous + 2.
Run: `make` — Expected: exit 0.
Run: `python3 tools/bench_kiln.py --pc --only argwalk 2>&1 | grep -c 'check 758925'` — Expected: 5. Argwalk's digest holds, but argwalk is still unoptimized (its loops refuse at the remaining gates — the body/expression grammars, Tasks 4-5); timing may be unchanged. Record it.

Append to `docs/NOTES-phase39.md`, then:

```bash
git add src/kiln/emit.c tests/kiln/optcases/range52.kiln tests/kiln/optcases/range53.kiln tests/kiln/golden-opt/range52.s tests/kiln/golden-opt/range52.os.s tests/kiln/golden-opt/range52.plain.s docs/NOTES-phase39.md
git commit -m "kiln: phase 39 - window-local call gate replaces the function-wide alias scan"
```

---

### Task 4: Break-only `if` arms in the proved body

**Files:**
- Modify: `src/kiln/emit.c` — `len38_body_stmt` (1730-1744), `len38_body_list` (1746-1752)
- Create: `tests/kiln/optcases/range54.kiln`, `tests/kiln/optcases/range55.kiln`
- Modify (blessed): `tests/kiln/golden-opt/range54.s`, `tests/kiln/golden-opt/range54.os.s`, `tests/kiln/golden-opt/range54.plain.s`
- Modify: `docs/NOTES-phase39.md`

**Interfaces:**
- Consumes: Tasks 2-3 (window; the suite must stay green regardless of nesting).
- Produces: `len38_body_stmt` accepts exactly one new shape — an `NIf` with no else (`st->c == 0`), a then-list of exactly one cell whose `a` is `NBreak` (and `b == 0`), and the condition walked through the CURRENT `len38_expr` (Task 5 widens it — range54's condition is a bare `fb[m]` read, accepted today, so this task is isolated from the grammar). Everything else refuses: a second statement in the arm, an `else`, a nested `if`, `continue` (NCont stays refused), a break arm whose condition the grammar refuses. The latch must still be the last body statement (`len38_final_latch` unchanged); guard recording before the latch is unchanged (`len38clatch_seen` logic at 1715 stays).

- [ ] **Step 1: Write the two fixtures and confirm the failing state**

Create `tests/kiln/optcases/range54.kiln` (positive):

```
# opt case: phase 39 positive - the break-only if arm. The condition is a
# bare fb[m] read, inside the phase-38 expression grammar, so this pins the
# body-grammar widening alone: a single-break if arm is the proved shape,
# the guard is recorded and elided, and the break branch stays.
buf fb;

fn main() -> int {
  region s {
    push fb, 0;
    push fb, 5;
    let L = len fb;
    let m = 0;
    let total = 0;
    while (m < L) {
      if (fb[m]) { break; }
      total = total + fb[m];
      m = m + 1;
    }
    exit(m + total);
  }
}
## exit: 1
## opt: bless-plain
```

Create `tests/kiln/optcases/range55.kiln` (negative — the arm holds a second statement):

```
# opt case: phase 39 negative - the break arm holds a second statement.
# The body grammar accepts a break-only arm; an arm with anything after
# the break is not the proved shape, so the guard must stay on every face.
buf fb;

fn main() -> int {
  region s {
    push fb, 0;
    push fb, 5;
    let L = len fb;
    let m = 0;
    let total = 0;
    while (m < L) {
      if (fb[m]) {
        break;
        total = total + 1;
      }
      total = total + fb[m];
      m = m + 1;
    }
    exit(m + total);
  }
}
## exit: 1
## opt: plain
```

Confirm the current state: `build/host/kiln -O -S -o /tmp/r54.s tests/kiln/optcases/range54.kiln` — Expected: the guard's bounds check present (`NIf` body → `len38cbad`).

- [ ] **Step 2: Implement the body rule**

Extend `len38_body_stmt` with the `NIf` acceptance above. `NBreak` carries no children (parse.c:869-875), so the condition is the only expression to walk: `len38_expr(st->a)`. A break arm is not the latch and records no guard of its own beyond the condition's reads.

- [ ] **Step 3: Confirm the fixtures and the runtime behavior**

Run: `build/host/kiln -O -S -o /tmp/r54.s tests/kiln/optcases/range54.kiln` — Expected: the elision fingerprint gone at the `fb[m]` sites (both the condition read and the `total = total + fb[m]` read are recorded guards — count: `grep -c 'blo' /tmp/r54.s` drops by the number of elided `fb[m]` sites versus plain: `build/host/kiln -S -o /tmp/r54p.s ...` for the plain count).
Run: `build/host/kiln -O -S -o /tmp/r55.s tests/kiln/optcases/range55.kiln` — Expected: refused (bounds check present).
Runtime pin (the optcases legs never execute; do this manually): `mkdir -p root/tmp/kiln39 && build/host/kiln -O -o root/tmp/kiln39/range54.bin tests/kiln/optcases/range54.kiln && qemu-arm ./host_linux -r root /tmp/kiln39/range54.bin; echo "exit $?"` — Expected: `exit 1` (the break fires at m=1: fb=[0,5], `fb[1]` is truthy). If `host_linux` does not start in this sandbox (AGENTS.md warns it may), record that and lean on the argwalk digest in Task 6 — do not fake the result.

- [ ] **Step 4: Bless, full green run, record, commit**

Run: `python3 tools/check_kiln.py --bless-optasm` then `git status --short tests/kiln/golden-opt/` — Expected: only range54's goldens.
Run: `python3 tools/check_kiln.py --pc 2>&1 | tail -2`, `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2`, `make` — Expected: zero FAIL; opt-case count = previous + 2; exit 0.
Run: `python3 tools/bench_kiln.py --pc --only argwalk 2>&1 | grep -c 'check 758925'` — Expected: 5.

Append to `docs/NOTES-phase39.md`, then:

```bash
git add src/kiln/emit.c tests/kiln/optcases/range54.kiln tests/kiln/optcases/range55.kiln tests/kiln/golden-opt/range54.s tests/kiln/golden-opt/range54.os.s tests/kiln/golden-opt/range54.plain.s docs/NOTES-phase39.md
git commit -m "kiln: phase 39 - break-only if arms in the proved body"
```

---

### Task 5: Expression grammar widening

**Files:**
- Modify: `src/kiln/emit.c` — `len38_expr` (1704-1728), a new read-base helper beside `len38_direct_buf` (1633)
- Create: `tests/kiln/optcases/range56.kiln`, `tests/kiln/optcases/range57.kiln`, `tests/kiln/optcases/range58.kiln`
- Modify (blessed): `tests/kiln/golden-opt/range56.s`, `tests/kiln/golden-opt/range56.os.s`, `tests/kiln/golden-opt/range56.plain.s`, same for range57
- Modify: `docs/NOTES-phase39.md`

**Interfaces:**
- Consumes: Task 4's break-arm rule (the conditions below live in break arms).
- Produces: `len38_expr` accepts, on top of today's `NInt`/scalar `NVar`/exact-`fb[m]`/`TPlus`: `NBin` with `TNe`, `TLt`, `TGt`, `TLe`, `TGe`, `TAnd`, `TOr`, `TMinus`, `TMul` (operands walk `len38_expr` recursively), and read-only `NIndex` reads per the read rule below. Still refused: `TNot`, `TEq` (window conditions take comparisons through the whitelist walk, not this grammar — the body grammar follows the spec's exact operator set), `TDiv`, `TPercent`, all bitwise/shift ops, unary ops, every call/borrow. New helper `int len38_direct_read(struct Sym *s)` — 1 when `s->kind` is `KBuf` (1), `KArrByte` (2), or `KArrInt` (3) and non-param (same directness check as `len38_direct_buf`, 1633; region arrays are never static) (spec "Corrections during planning": argwalk's `tb`/`toff` are region arrays, kinds 2/3, so a KBuf-only read rule cannot reach loop 43; `KArrStruct`/`KConst` (the colliding kind 11) stay refused).
- The read rule for `NIndex` in `len38_expr`: base must be a bare `NVar` with `len38_direct_read(base)`. If base is the proved buf (`len38cb`) and the index is exactly `NVar == len38cm` → the existing guard-recording path (1711-1717, caps and `len38clatch_seen` logic unchanged). If base is the proved buf and the index is anything else → refuse (range58). Any other direct base → a read: walk the index expression through `len38_expr` recursively, record nothing (the read keeps its own runtime bounds check — only the proved `fb[m]` guard elides).

- [ ] **Step 1: Write the three fixtures and confirm the failing state**

Create `tests/kiln/optcases/range56.kiln` (positive — the loop-43 mini shape: `TNe` plus a region-array read whose index is itself an array read):

```
# opt case: phase 39 positive - the loop-43 mini shape. The break
# condition compares the guard fb[m] against a region-array read whose
# index is itself an array read (tb[toff[m]]). The tb/toff reads keep
# their own bounds checks - only the proved fb[m] guard elides. Region
# arrays are KArrByte/KArrInt, not KBuf: the read rule's kinds (spec
# Corrections) are what makes this shape reachable.
buf fb;

fn main() -> int {
  region s {
    let tb = [byte; 4] in s;
    let toff = [int; 2] in s;
    tb[0] = 65;
    tb[1] = 5;
    toff[0] = 0;
    toff[1] = 1;
    push fb, 65;
    push fb, 5;
    let L = len fb;
    let m = 0;
    let total = 0;
    while (m < L) {
      if (fb[m] != tb[toff[m]]) { break; }
      total = total + fb[m];
      m = m + 1;
    }
    exit(m + total);
  }
}
## exit: 72
## opt: bless-plain
```

Create `tests/kiln/optcases/range57.kiln` (positive — the loop-56 mini shape: `TOr` of two comparisons, `TMul`/`TMinus` in the accumulator):

```
# opt case: phase 39 positive - the loop-56 mini shape: a digit parse.
# The break condition is a logical or of two scalar comparisons, and the
# accumulator store uses TMul and TMinus. All of it is side-effect-free
# scalar work; the only recorded guard is fb[j].
buf fb;

fn main() -> int {
  region s {
    push fb, 49;
    push fb, 50;
    push fb, 120;
    let L = len fb;
    let j = 0;
    let v = 0;
    while (j < L) {
      let c = fb[j];
      if (c < 48 || c > 57) { break; }
      v = v * 10 + (c - 48);
      j = j + 1;
    }
    exit(v + j);
  }
}
## exit: 14
## opt: bless-plain
```

Create `tests/kiln/optcases/range58.kiln` (negative — an index on the proved base with the wrong counter):

```
# opt case: phase 39 negative - an index on the proved base with the
# wrong counter. fb[k] is not the guard fb[m]: its bounds cannot reuse
# the head's saved L, so the read refuses and nothing fires. All three
# faces must agree.
buf fb;

fn main() -> int {
  region s {
    push fb, 0;
    push fb, 0;
    let L = len fb;
    let m = 0;
    let k = 0;
    let total = 0;
    while (m < L) {
      total = total + fb[k];
      m = m + 1;
    }
    exit(m + total + k);
  }
}
## exit: 2
## opt: plain
```

Confirm the current state: `build/host/kiln -O -S -o /tmp/r56.s tests/kiln/optcases/range56.kiln` — Expected: refused (`TNe` and the `tb[...]` read are outside today's grammar).

- [ ] **Step 2: Implement the grammar and the read rule**

Extend `len38_expr` per the Interfaces block; add `len38_direct_read` beside `len38_direct_buf`. Keep the guard-recording path byte-for-byte as it is (1711-1717).

- [ ] **Step 3: Confirm the fixtures**

Run for range56/57: build both faces — `build/host/kiln -O -S -o /tmp/rNN.s tests/kiln/optcases/rNN.kiln` and `build/host/kiln -S -o /tmp/rNNp.s tests/kiln/optcases/rNN.kiln` — and diff them. Expected: the only removed lines are the `fb[m]`/`fb[j]` guard pairs (`ldr r2, [r1]` / `cmp r0, r2` / `blo.w` / the trap `b.w` / its `kL` label); the `tb`/`toff` reads and every other check are identical on both faces (do NOT count absolute `blo` lines — range56's pre-loop `tb[0] = 65;`-style stores carry their own bounds checks on both faces).
Run for range58: Expected: refused (all three faces identical).
Runtime pins (manual, as Task 4 Step 3): range56 under -O → `exit 72`; range57 under -O → `exit 14`. Record if qemu is unavailable.

- [ ] **Step 4: Bless, full green run, record, commit**

Run: `python3 tools/check_kiln.py --bless-optasm` then `git status --short tests/kiln/golden-opt/` — Expected: only range56/57's goldens.
Run: `python3 tools/check_kiln.py --pc 2>&1 | tail -2`, `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2`, `make` — Expected: zero FAIL; opt-case count = previous + 3; exit 0.
Run: `python3 tools/bench_kiln.py --pc --only argwalk 2>&1 | tail -10` — Expected: `check 758925` on all five builds. Argwalk's loops 43/56 should now be admitted — check the probe-free evidence: `build/host/kiln -O -S -o /tmp/argwalk.s tests/kbench/argwalk.kiln && grep -c 'blo' /tmp/argwalk.s` versus the Task 1 baseline count for the same file: the two hot loops' `fb[m]`/`fb[j]` guard sites drop out. Record the count change. Timing may move; record it (Task 6 does the formal comparison).

Append to `docs/NOTES-phase39.md`, then:

```bash
git add src/kiln/emit.c tests/kiln/optcases/range56.kiln tests/kiln/optcases/range57.kiln tests/kiln/optcases/range58.kiln tests/kiln/golden-opt/range56.s tests/kiln/golden-opt/range56.os.s tests/kiln/golden-opt/range56.plain.s tests/kiln/golden-opt/range57.s tests/kiln/golden-opt/range57.os.s tests/kiln/golden-opt/range57.plain.s docs/NOTES-phase39.md
git commit -m "kiln: phase 39 - comparisons, arithmetic and array reads in the proved body"
```

---

### Task 6: Flag-dead re-check, full validation, handover

**Files:**
- Modify: `src/kiln/emit.c` — the proof comment block (1596-1604)
- Modify: `docs/NOTES-phase39.md`, `docs/HANDOVER.md`

**Interfaces:**
- Consumes: Tasks 2-5 (the branched bodies now exist; the comment block still describes the straight-line proof).
- Produces: the corrected proof comment (W6 rewritten for branched bodies), the final validation record, the HANDOVER entry.

- [ ] **Step 1: Rewrite the proof comment (W6)**

Replace the straight-line comment at 1596-1604 with the in-context statement: the window law (cite the spec), the two-phase validation, the absorption rule, and the flag-dead argument — the elision removes the bounds-check load+cmp+trap-branch as a contiguous pair (emit.c 2522-2534), and every remaining conditional branch sets its own flags: `emit_if` always emits `cmp r0, #0` before its branch (3566-3567), the loop head emits its own `cmp` (3595-3596), and comparison operators emit their own compares — so nothing consumes the removed pair's flags. Keep the comment's existing terse style.

- [ ] **Step 2: The flag-dead attribution pass over the branched goldens**

For each of `range50.s`, `range52.s`, `range54.s`, `range56.s`, `range57.s` in `tests/kiln/golden-opt/`: inspect the candidate loop's body in the `-O` bytes — every conditional branch (`blo`, `beq`, `bne`, and any other conditional) must be immediately preceded by its own `cmp` (the `emit_if` `cmp r0, #0` pattern or a comparison operator's cmp). Record any branch without a preceding cmp — there must be none; if one appears, the elision is unsound there: stop and fix before going on.
Runtime spot check: `python3 tools/check_kiln.py --pc range35` — Expected: PASS (the runtime trap pin: the index-writing loop keeps its check and traps at 7).

- [ ] **Step 3: The full suite, PC**

Run, in order, recording each tail: `make`; `make ref`; `python3 tools/check_kiln.py --pc 2>&1 | tail -2` (zero FAIL; count = Task 1 baseline + 0 runtime cases — all new fixtures are optcases); `python3 tools/check_kiln.py --opt-asm 2>&1 | tail -2` (zero FAIL; opt-case count = baseline + 8: range51..58); `python3 tools/check_edit.py --pc 2>&1 | tail -2` (baseline parity); `python3 tools/check_toolchain.py --selfhost 2>&1 | tail -5` (seven tools IDENTICAL — this is also the bootstrap proof for the emit.c changes).

- [ ] **Step 4: The argwalk comparison, PC**

Run: `python3 tools/bench_kiln.py --pc --only argwalk 2>&1 | tail -12` — Expected: `check 758925` on all five builds. Compare the kiln -O ms against Task 1's in-session baseline. Report the delta honestly (qemu timings are noisy — bench.py's own words); a neutral result is reported as found, not hidden (spec exit criteria).

- [ ] **Step 5: The board legs, one at a time**

The board is one serial port — one leg at a time, in this order, each only after the previous finishes:
1. `python3 tools/bench_kiln.py --board --only argwalk 2>&1 | tail -12` — Expected: `check 758925` everywhere; record the kiln/kiln -O ms versus the PC table (the board is where the elision's per-iteration saving should show: the header-length load, the compare, and the trap branch gone per guard read).
2. `python3 tools/check_edit.py --board 2>&1 | tail -5` — Expected: 16/16 (phase-38 baseline).
3. `python3 tools/check_toolchain.py --selfhost --board 2>&1 | tail -8` — Expected: seven tools IDENTICAL, board tests pass.
If the board hangs on the switchable hub: `uhubctl -l 3-1.4 -p 4 -a cycle -d 3`, exactly, and expect the next command to be misread as no answer (AGENTS.md). If the port is busy, stop and ask — never kill the user's `screen`.

- [ ] **Step 6: NOTES close-out and HANDOVER entry**

`docs/NOTES-phase39.md`: the final gate stack (what refused what before/after), every fixture and what it pins, the golden attributions, the PC and board timing tables, the flag-dead attribution result, and the negative-result statement if the probe had one (it should not — Tasks 2-5 landed).
`docs/HANDOVER.md`: add the phase-39 entry in the 0au-0ba pattern (what the proof now accepts: nested + branched + window-local calls + break arms + the widened grammar; what it still refuses: `continue`, `else` arms, nested `if`, calls on the window path, `TPercent`/`TNot`/bitwise in bodies, `KArrStruct` read bases), and update the state/backlog sections if anything moved.

- [ ] **Step 7: Commit**

```bash
git add src/kiln/emit.c docs/NOTES-phase39.md docs/HANDOVER.md
git commit -m "kiln: phase 39 - flag-dead recheck, full validation, handover note"
```

Then report to the owner: the probe table, what landed per task, the golden attributions, the PC and board timings versus the in-session baseline, and anything that stayed refused and why. Merge and push wait for the owner's word.