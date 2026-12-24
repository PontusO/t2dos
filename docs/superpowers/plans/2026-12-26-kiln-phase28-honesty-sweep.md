# Kiln Phase 28 (the honesty sweep) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix the nine verified compiler bugs from `Claude-review.md` as refusals and cures — lexed numbers and strings that cannot exist are refused, the compiler's own name space is guarded, three crash sites are sized, folds wrap like the machine, errors name their own lines, a failure leaves no corpse — with every accepted program's bytes frozen.

**Architecture:** All work is in the kiln compiler (`src/kiln/lex.c`, `parse.c`, `check.c`, `emit.c`, `main.c`), the fixtures (`tests/kiln/*.kiln`), and the checker (`tools/check_kiln.py`). No emission for accepted programs moves at all (golden freeze); every change is on the refuse/crash/diag path. TDD: each law gets a fixture pinned with its exact expected message before the fix (RED), then goes green.

**Tech Stack:** C (the host gcc build AND the board's `cc` bootstrap subset — kiln sources must stay inside it), `tools/check_kiln.py`, qemu-arm + `host_linux`, ASan host builds.

**Spec:** `docs/superpowers/specs/2026-12-26-kiln-phase28-honesty-sweep-design.md`

## Global Constraints

- GOLDEN FREEZE at every task close: `python3 tools/check_kiln.py --pc` all green (goldens byte-identical), `--opt-asm` 17/199/24, `root/bin/editk.bin` sha256 `227f09f8`/37865, plain `build/lib/libt2.a` `c90178bb`/2874. A golden that moves is a bug, except the ONE pre-registered re-pin: `tests/kiln/intmax.kiln` (Task 1, law 1).
- `check_ref` 38/0 must hold at every task close (nothing here touches `cc.c`; it is the silent-break check).
- Bootstrap: every edited `src/kiln/*.c` must still compile with the committed `build/host/cc` — `make root/bin/kiln.bin` runs the board-style build and must stay byte-identical to a double build.
- Error-case fixture syntax (see existing cases): first line `## error: <substring>` (the checker tests SUBSTRING against kiln's stderr), optional `## exit: <n>` pins the exact exit code (a crash shows as a negative/signal rc — pin `## exit: 1` where the law promises a clean refusal).
- Message wordings are pinned: `number does not fit an int`, `string literal too long`, `fn name collides with a compiler label`, `cannot use a builtin or prelude word as a name` (existing family), `too many locals in one function`. Law 1's message MUST keep the substring `does not fit` (fixture `err_bigarr.kiln` pins it).
- REFUSED programs never reach the back end, so refusals are byte-safe by construction; the fold cure (law 6) may only change a value that today crashes the compiler.
- Never touch PSRAM/flash/board state beyond normal tool use; board legs run one at a time on the single serial port.
- Commit per task with a `kiln:` prefixed message naming the laws.

## Review Focus

1. Boundary numbers: `2147483647` keeps its value, `2147483648` carries INT_MIN, `2147483649` and `9999999999` refuse — a one-digit error either way ships a wrong constant or refuses legal code.
2. Boundary strings: a literal of exactly `STRMAX - 1` = 4095 bytes still compiles and prints whole; 4096 refuses. Cutting at the wrong side of the comparison silently truncates real programs.
3. Boundary names: an identifier of exactly `NAMEMAX - 1` = 255 chars behaves exactly as today (it is cut by the lexer, legal); only the three internal shapes (`kL`+digits, `kargc`, `kargv`) and builtin/prelude words newly refuse, and nothing else does — the corpus (all `src/kiln`, `tests/`, apps) must still compile.
4. A failed compile leaves NOTHING: no file at the `-o` path, no file at the `-S` path, no `kiln*.s` temp surviving — and the checker proves it per error case, not by hope.
5. Accepted programs stay silent: kiln prints nothing new to stderr and keeps byte-identical emission for the whole corpus (the goldens plus `make` rebuilding every `*k.bin` unchanged).

---

### Task 1: Lexer honesty (laws 1 + 4)

**Files:**
- Modify: `src/kiln/lex.c` (number branch ~:92-103, string branch ~:140-158), `src/kiln/kiln.h` (export the two flags), `src/kiln/parse.c` (where `parse_primary` accepts `TInt` and `TStr`)
- Create: `tests/kiln/err_bignum.kiln`, `tests/kiln/err_strlong.kiln`
- Modify: `tests/kiln/intmax.kiln` (the ONE pre-registered re-pin)

**Interfaces:**
- Produces: globals `int numbad;` and `int strbad;` (kiln.h externs, lexed-source flags the parser reads right after receiving a `TInt`/`TStr` token); the INT_MIN literal idiom: the digit text `2147483648` lexes to value `-2147483648`; `intmax.kiln`'s new expect (used by Tasks 3-4 when reading goldens).

- [ ] **Step 1: Write the failing fixtures.**

`tests/kiln/err_bignum.kiln`:
```
## error: number does not fit an int
fn main() -> int {
  put_int(9999999999);
  exit(0);
}
```

`tests/kiln/err_strlong.kiln` — build it with python so the literal is exact (4096 `x` characters):
```bash
python3 - <<'EOF'
open('tests/kiln/err_strlong.kiln', 'w').write(
    '## error: string literal too long\nfn main() -> int {\n'
    '  puts("' + 'x' * 4096 + '");\n  exit(0);\n}\n')
EOF
```

Also a boundary keep: add to `tests/kiln/intmax.kiln` (which Task 1 re-pins anyway) a line `put_int(2147483648);` + `putchar(10);` expecting `-2147483648`, and a 4095-byte string case `str4095.kiln` that prints its length and must equal 4095 (build with python like `err_strlong`; a `## expect:` pin on `len` suffices — check `check_kiln.py`'s run flow for how stdout is compared).

- [ ] **Step 2: Re-pin `intmax.kiln`.** Drop the sentinel use (`put_int(9999999999)` and its expect entry — the sentinel dies with this law; its text lives in `err_bignum.kiln` now), add the `2147483648` INT_MIN line from Step 1, rewrite the header comment (it currently documents the sentinel as by-design — say instead: past INT_MAX refuses, `2147483648` is the INT_MIN idiom), and update the `## expect:` line to the new output order. Record the re-pin in the SDD ledger.

- [ ] **Step 3: Run to verify RED.**
`python3 tools/check_kiln.py --pc 2>&1 | tail -20` — expect FAILs on `err_bignum`, `err_strlong` (today they compile) and the changed `intmax` (the sentinel still prints 200000000). Everything else unchanged.

- [ ] **Step 4: Implement law 1 in `lex.c`.** In the number branch keep the existing overflow guard shape but replace the sentinel: save a `char *digits` pointer before the loop; on overflow, the literal is accepted ONLY if its digit text is exactly `2147483648` (compare the span against that string, so `02147483648` and `21474836480` refuse), with value `-2147483648`; every other overflow sets `numbad = 1` (token stays `TInt`, value meaningless — the parser refuses before anything reads it). Update the branch comment: array counts now cannot reach the pool at all, which is what the old sentinel comment wanted.

- [ ] **Step 5: Implement law 4 in `lex.c`.** In the string branch, when `n` passes `STRMAX - 1` set `strbad = 1` (keep scanning to the closing quote so the rest of the file still lexes; drop the silent clamp). No other length changes.

- [ ] **Step 6: Refuse in `parse.c`.** Where `parse_primary` accepts a `TInt`, `if (numbad) { perr("number does not fit an int"); return 0; }`; where it accepts a `TStr`, `if (strbad) { perr("string literal too long"); return 0; }`. `perr` already prints `kiln: <file>:<line>: error: ...` — verify the reported line is the literal's line for a literal on a later line (add a padding line to `err_bignum.kiln` if you want the line pinned; substring matching makes this optional).

- [ ] **Step 7: Verify GREEN.** `python3 tools/check_kiln.py --pc 2>&1 | tail -5` → all green including the new fixtures; `err_bigarr` still passes on its `does not fit` substring (the lexer now refuses that literal — note it in the ledger as exemption-2 riding). `make root/bin/kiln.bin` twice → byte-identical (bootstrap). `python3 tools/check_ref.py 2>&1 | tail -2` → 38/0.

- [ ] **Step 8: Commit** `git add -A && git commit -m "kiln phase 28 task 1: the lexer refuses what it cannot hold (laws 1 + 4), intmax re-pinned"`.

### Task 2: Name refusals (laws 2 + 3)

**Files:**
- Modify: `src/kiln/parse.c` (`parse_program`'s fn-name gate; the `extern fn` declaration path), helper near `reserved()`
- Create: `tests/kiln/err_fnlabel.kiln`, `tests/kiln/err_fnbuiltin.kiln`

**Interfaces:**
- Consumes: `reserved()` (`parse.c:117`), the builtin string table.
- Produces: the fn-name gate (used by Task 3's long-name fixtures: they must NOT trip it — long ordinary names stay legal).

- [ ] **Step 1: Write the failing fixtures.**

`tests/kiln/err_fnlabel.kiln` (the review case 5a verbatim in spirit):
```
## error: fn name collides with a compiler label
extern fn kL1() -> int;
fn main() -> int {
  exit(0);
}
```
plus a second variant compiled in the same file is impossible (one file one case): create `tests/kiln/err_fndef.kiln` as well with `fn kL2() -> int { return 0; }` and the same `## error:` line.

`tests/kiln/err_fnbuiltin.kiln`:
```
## error: cannot use a builtin or prelude word as a name
fn exit(int code) -> int {
  return 0;
}
fn main() -> int {
  exit(0);
}
```

- [ ] **Step 2: Verify RED** — `python3 tools/check_kiln.py --pc 2>&1 | tail -20`: all three compile today (5a even links clean); expect failures on exactly them.

- [ ] **Step 3: Implement the gate.** Add near `reserved()` an `int internal_name(char *nm)` matching exactly `kL` + one-or-more digits (no other shape — `kLab` stays legal) or the exact strings `kargc`/`kargv`. In `parse_program`, at EVERY place a source-level function name enters (the `fn` definition branch and the `extern fn` branch — grep for them), refuse with `perr("fn name collides with a compiler label")` when `internal_name(name)`, and with the existing `perr("cannot use a builtin or prelude word as a name")` when `reserved(name)` (law 3 — the same gate `let`s use, `parse.c:162`'s message family). Names arriving from library headers (`.kc` loads) are NOT re-gated: their own compiles refused them at the source (note this in the code comment).

- [ ] **Step 4: Verify GREEN** — fixtures pass; full `--pc` green (no corpus fn trips the gate); `make root/bin/kiln.bin` double-build byte-identical; `check_ref` 38/0.

- [ ] **Step 5: Commit** `git commit -am "kiln phase 28 task 2: fn names pass the reserved gate and stay out of the compiler's label space (laws 2 + 3)"`.

### Task 3: Crash cures (laws 5 + 6)

**Files:**
- Modify: `src/kiln/parse.c` (`parse_ret`'s `cm` buffer ~:957; `fold` in the `parse_unfold` chain ~:298), `src/kiln/check.c` (`check_expr1`'s `pk`/`fk`/`w3` ~:2205-2210 and every sprintf site the audit finds)
- Create: `tests/kiln/err_longname.kiln`, `tests/kiln/err_longmove.kiln`, `tests/kiln/constintmin.kiln`
- Modify: `tools/check_kiln.py` (the new `--asan` leg)

**Interfaces:**
- Produces: `build/kiln-asan` (an ASan host build driven by `check_kiln.py --asan`); honest messages + `## exit: 1` pins for the two long-name cases.

- [ ] **Step 1: Write the failing fixtures.** Port review case 7 verbatim into `tests/kiln/err_longname.kiln` (250-char fn name + 230-char return-type name), first lines `## exit: 1` and `## error:` pinned AFTER you see the honest message the sized buffers produce (Step 3) — for the RED run the case fails on rc (today rc 134). Same for `err_longmove.kiln` from case 7b (structs `a...a`/`b...b`/`c...c` at 250 chars, `move f.c; put_int(f.a.b.c)`) — after the fix it exits 1 with its real message. `tests/kiln/constintmin.kiln` (law 6):
```
## expect: -2147483648\n0\n
# the fold wraps like the machine: INT_MIN / -1 is INT_MIN, INT_MIN % -1 is 0
fn main() -> int {
  put_int((0 - 2147483647 - 1) / -1);
  putchar(10);
  put_int((0 - 2147483647 - 1) % -1);
  putchar(10);
  exit(0);
}
```

- [ ] **Step 2: Verify RED.** Today: the two long-name cases SIGABRT (rc 134 under the glibc fortifier), `constintmin` SIGFPE (negative rc). Record exact rcs in the ledger.

- [ ] **Step 3: Size the buffers.** `parse_ret`: `char cm[2 * NAMEMAX + 80];`. `check_expr1`: `w3`, `pk`, `fk` must hold the WORST spelled place a message can print — audit every `sprintf` into each (grep the function): a three-part place `o.a.b` is `3 * (NAMEMAX - 1) + 2`, so size them `3 * NAMEMAX + 128` (or, if the audit shows a place can grow longer, bound the names when formatting instead — the review's arithmetic: 767 bytes into 576/320). Then AUDIT THE FILES: `grep -n "sprintf" src/kiln/check.c src/kiln/parse.c` and for every destination whose content comes from names, check size vs worst case; fix the same class everywhere (the review found three sites; there may be more siblings).

- [ ] **Step 4: Fix the fold.** In the `*`/`/`-fold arm, before evaluating `l % r` / `l / r`, handle the INT_MIN/-1 pair the way the runtime does: when `r == -1`, `/` yields `0 - l` (host wrap gives INT_MIN for INT_MIN) and `%` yields `0`; the plain `/` and `%` stay for every other divisor. No message, no refuse — the machine wraps, so the fold wraps.

- [ ] **Step 5: Add the ASan leg to `tools/check_kiln.py`.** Mirror `check_basic.py`'s ASan pattern: a `--asan` flag that builds `build/kiln-asan` with `gcc -g -fsanitize=address` over `src/kiln/*.c` (same defines/includes as the `build/host/kiln` rule), then runs the crash fixtures (`err_longname`, `err_longmove`, `constintmin`, plus `err_bignum`/`err_strlong`/`err_fnlabel` cheaply) through the same compile flow and fails if ANY output contains `AddressSanitizer` or `runtime error`, or if an `## exit:` pin breaks. Keep the default (`--pc`) flow untouched.

- [ ] **Step 6: Verify GREEN** — `python3 tools/check_kiln.py --pc 2>&1 | tail -5` all green (new fixtures exit 1 with their pinned honest messages); `python3 tools/check_kiln.py --asan 2>&1 | tail -5` clean (no sanitizer report on any crash fixture); goldens unmoved; `make root/bin/kiln.bin` double-build identical; `check_ref` 38/0.

- [ ] **Step 7: Commit** `git commit -am "kiln phase 28 task 3: message buffers sized to what names can spell, the fold wraps like the machine (laws 5 + 6), ASan leg added"`.

### Task 4: Errors and residue (laws 7 + 8 + 9)

**Files:**
- Modify: `src/kiln/parse.c` (the statement parser: `NLet`/`NBreak`/`NCont` line stamps), `src/kiln/emit.c` (`edie` ~:2832, the `subw r7` frame sites `var_addr` ~:308, ~:366, ~:3030), `src/kiln/main.c` (only if a write-error path still `exit()`s from the emit chain)
- Create: `tests/kiln/letline.kiln`, `tests/kiln/breakline.kiln`, `tests/kiln/err_farslots.kiln`
- Modify: `tools/check_kiln.py` (every `## error:` case must leave no output file)

**Interfaces:**
- Consumes: `edie`'s callers already propagate non-zero to `emit_program`, and `main.c:436` already unlinks the output when it returns non-zero — the fix is that `edie` must RETURN instead of `exit(1)`.
- Produces: `too many locals in one function` refusal; honest line numbers; the checker's no-residue assertion (used by Task 5's receipts).

- [ ] **Step 1: Write the failing fixtures.**
`tests/kiln/letline.kiln` — port review case 8a: the `## error:` substring must include the LINE, e.g. `## error: :3:7: cannot use` (check kiln's actual stderr shape with `./build/host/kiln /tmp/t.kiln -o /tmp/t.bin 2>&1` first and pin the real prefix form; today it reports `4:6`).
`tests/kiln/breakline.kiln` — port review case 8b the same way (pin the break's own line, today off by one).
`tests/kiln/err_farslots.kiln` — generate with python: `let a = [byte; 1023] in r` inside a region plus more than 1023 further `let` int locals (say 1100, `let v0 = 0;` ... ) and a use of `a` that forces its slot address to be emitted; `## error: too many locals in one function` and `## exit: 1`.

- [ ] **Step 2: Verify RED** — the two line fixtures report the wrong line today (substring misses); `err_farslots` today dies inside `as` with a negative rc or an assembler error naming a deleted temp.

- [ ] **Step 3: Law 7.** In the statement parser, capture `int ln = tkline;` at statement start (BEFORE the branch `lex()`es the keyword away) and stamp `nd->line = ln` on the `NLet`, `NBreak` and `NCont` nodes (the branches at `parse.c:~804/:830`). Pure diagnostics: no emit reads change.

- [ ] **Step 4: Law 9 first (so law 8 can ride it).** `edie`: print via `kwrite2` and `return 1` — delete `exit(1)`. Then grep `src/kiln/emit.c src/kiln/main.c` for any other `exit(` inside the emit/write paths (the review names the `oflush`/`oput` write-error paths) and make them set an error and return so `main` reaches its `cleanup()`/`unlink` path. `main.c:436` already unlinks the output on emit failure — confirm by test, not by reading.

- [ ] **Step 5: Law 8.** Add one guard used at every `subw rN, r7, #4*(off+1)` site that takes a Sym/region offset (`var_addr` ~:308, the slot sites ~:366 and ~:3030): when `4 * (off + 1) > 4095` return `edie("kiln: too many locals in one function\n")` — the same shape as the `>= 32` lengths and `>= 64` regions refusals (keep the wording's substring exactly `too many locals in one function`).

- [ ] **Step 6: Checker no-residue assertion.** In `check_error_case` (`tools/check_kiln.py:256`): after the normal `-o .bin` run it already asserts no `.bin` was written; add a second leg — run the SAME case through `-S` (`compile_case(case, spath, asm=True)`) and assert the returncode is nonzero AND no file exists at `spath` (the review's half-written-buy.s case). If a case's expected error cannot survive a `-S` compile flow for a legitimate reason, skip that leg explicitly with a comment.

- [ ] **Step 7: Verify GREEN** — fixtures pass; `--pc` all green; run one emit-failure case by hand (`./build/host/kiln -S -o /tmp/x.s tests/kiln/err_farslots.kiln; ls -la /tmp/x.s; echo rc=$?` → rc 1, no file); goldens unmoved (`editk.bin` `227f09f8`); double-build identical; `check_ref` 38/0; `--asan` leg still clean.

- [ ] **Step 8: Commit** `git commit -am "kiln phase 28 task 4: let/break/continue name their own line, far frame slots refuse in kiln, a failed emit leaves no corpse (laws 7 + 8 + 9)"`.

### Task 5: Close-out (records, face, board)

**Files:**
- Modify: `docs/HANDOVER.md` (new top entry `0an.`, fold the phase story, update the standing table: kiln.bin face MOVES — new sha256 + size; `Claude-review.md` answer status), `docs/LADDER.md` (phase 28 row), `docs/NOTES-phase28.md` (create: law-by-law state), `docs/superpowers/specs/...phase28...md` (only if a ruling changed)

- [ ] **Step 1:** Run the whole PC gate one last time and paste the tails into `docs/NOTES-phase28.md`: `python3 tools/check_kiln.py --pc`; then `--asan err_longname err_longmove err_fnlabel err_bignum err_strlong` (that leg takes case names); `--opt-asm` (a separate flag, on its own); `check_edit --pc`; `check_basic --pc`; `check_ref`; `make check`; `make` clean rebuild with every `root/bin/*k.bin` byte-identical (face-check listing before/after); `bench_kiln --pc` digests equal.
- [ ] **Step 2:** `root/bin/kiln.bin` restatement: build it twice with the committed `cc`, confirm byte-identical, record sha256+size in HANDOVER (`0an.` and the standing table) as the NEW face; put the new `kiln.bin` on the card.
- [ ] **Step 3:** Board leg (controller, one leg, conduct ruling: runs automatically): `python3 tools/check_toolchain.py --selfhost` re-baselined at the new face → all tools byte-identical on the board, including kiln. Archive receipts under `tests/probes/honesty28/` in the same command as the runs; commit the records.
- [ ] **Step 4:** Final whole-branch review (fresh subagent, range `main..kiln-28`): the spec's gate section + the five Review Focus lines are its checklist. Fix and re-review until clean.
- [ ] **Step 5:** STOP. Report gate + board results to the owner and wait for the merge+push word (standing rule).

## Self-review notes

- Spec coverage: law 1 → T1, law 2 → T2, law 3 → T2, law 4 → T1, law 5 → T3, law 6 → T3, law 7 → T4, law 8 → T4, law 9 → T4 (+ checker assertion T4 step 6); ASan leg → T3; re-pin exemption → T1 step 2; close-out (face, selfhost, HANDOVER `0an.`) → T5.
- Review Focus: line 1 → T1 (intmax boundary expects + err_bignum), line 2 → T1 (str4095 keep + err_strlong), line 3 → T2 (err_fnlabel/err_fndef/err_fnbuiltin refuse; corpus green proves non-trip), line 4 → T4 step 6, line 5 → golden freeze + T5 step 1 full rebuild check.
