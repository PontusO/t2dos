# Kiln phase 5 — language ergonomics Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give kiln bitwise operators (`& | ^ << >> ~`, C precedence/signedness) and a prelude `put_chunk` helper, retiring the most-cited friction from writing `edit.kiln` while keeping every non-using program byte-identical.

**Architecture:** A lexer/parser/codegen change in `src/kiln/`. New operator tokens, a C-canonical `bin_prec` table, and new emit arms (`orrs/eors/lsl.w/asr.w/mvns/ands`). Bitwise-AND reuses the existing `TRef` token via a context-split (infix = `and`, argument position = borrow). `put_chunk` moves from `edit.kiln` into the prelude; `edit.kiln` is retuned to use it and the new shifts/mask. `check.c` needs no change.

**Tech Stack:** C (the kiln compiler, inside the committed `cc`'s subset), the kiln test corpus (`tests/kiln/*.kiln` + golden `.s`), `tools/check_kiln.py`, `tools/check_edit.py`, ARM Thumb assembly, the RP2350 self-host and telnet-parity board harness.

**Spec:** `docs/superpowers/specs/2026-12-05-kiln-phase5-ergonomics-design.md` (owner-approved; both forks — the `&` context-split (A) and dropping Goal 3 — are ratified).

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**` (the C `cc`), `src/userland/edit.c` (oracle), every existing `tests/edit/golden/**`. No change to the runtime size, the builtin set, or the syscall boundary.
- **No existing golden may move** unless that program is *retuned to use a new feature* (`edit.kiln`). Every `tests/kiln/golden/*.s` for a program that does not use the new operators/helpers stays byte-identical; every `tests/edit/golden/*` stream stays byte-identical (a behaviour-preserving `edit.kiln` retune changes `editk.bin` bytes but NOT the `check_edit` stream goldens).
- The `&name` / `&mut name` borrow surface is load-bearing and golden-pinned; no bitwise work may alter how a borrow parses or emits.
- Bootstrap: changed `src/kiln/*.c` stays inside the committed `cc`'s C subset (`make` proves it). `--selfhost` SEVEN IDENTICAL is mandatory at the phase head (the 4c binding rule; this phase always trips it).
- `check.c` is NOT modified: `NBin`/`NUn` are already typed scalar with scalar-only operands (`check.c:1056-1064`, `:1087-1091`), which bitwise inherits for free.
- New prelude names are additive-safe only by non-collision: a new prelude fn/static removes that identifier from every program's legal name set (`fn_find`/`stat_find`). Choose distinctive names and audit `tests/kiln/*.kiln` + `src/kiln/apps/`.
- Board runs (`--selfhost`, `check_edit.py --board`) need the user's go-ahead (single serial port). No push or merge without the owner's word.

## Review Focus

Each line is a failure mode the spec implies; the parenthetical names the task whose test pins it.

1. **Borrow/`&` regression** — `&b`, `&mut b` at call and parameter positions must still parse as a borrow and emit byte-identically, even in a file that also uses bitwise-`&`. Expected: borrow goldens unmoved. (Task 2)
2. **Arithmetic-shift signedness** — `>>` floors on negatives (arithmetic `asr`), NOT toward-zero like `/`. Expected: `(-7) >> 1 == -4` but `(-7) / 2 == -3` (the pair is what distinguishes them; `-8 >> 1` would not). (Task 1)
3. **Operator precedence against arithmetic and each other** — shift binds looser than `+`/`-`; `&` binds tighter than `^` tighter than `|`. Every pin is deliberately **unparenthesised** (inner parens force the grouping and defang the pin — the exact mistake corrected at review). Expected: `1 << 2 + 3 == 32` (else `7`), `1 ^ 3 & 2 == 3` (else `2`), `1 | 3 & 4 == 1` (else `0`), `2 | 1 ^ 3 == 2` (else `0`). (Tasks 1–2)
4. **Byte-identity of non-using programs** — a program that uses none of the new surface emits byte-identically after the precedence renumber and token additions. Expected: `git diff` of `tests/kiln/golden` shows only newly-added case goldens. (Tasks 1–4, as a gate)
5. **Prelude reachable-only** — adding `put_chunk` to the prelude adds zero image bytes to programs that never call it. Expected: non-`edit.kiln` kiln goldens unmoved by the prelude edit. (Task 3)

---

### Task 1: Bitwise operators except `&` — `| ^ << >> ~`

Adds the five new tokens, the full C precedence table (reserving the `&` level for Task 2), the unary `~` path, and the emit arms. Deliberately leaves bitwise-AND out so the `&` context-split lands as its own reviewable change.

**Files:**
- Modify: `src/kiln/kiln.h` (token enum ~:80-83 — add `TBitOr, TBitXor, TShl, TShr, TBitNot`)
- Modify: `src/kiln/lex.c` (operator section ~:107-110 — `|`/`^`/`~`/`<<`/`>>`; `&`/`&&` untouched)
- Modify: `src/kiln/parse.c:488-496` (`bin_prec`) and `parse_un` ~:500 (accept `~`)
- Modify: `src/kiln/emit.c` (NUn arm ~:589 add `~`; NBin arm ~:599-609 add `| ^ << >>`)
- Create: `tests/kiln/bitops.kiln` (+ golden via `--bless`)

**Interfaces:**
- Produces: tokens `TBitOr, TBitXor, TShl, TShr, TBitNot`; a `bin_prec` table where `TOr=1 TAnd=2 TBitOr=3 TBitXor=4 (TRef=5 reserved-unused) TEq/TNe=6 relational=7 TShl/TShr=8 TPlus/TMinus=9 TMul/TDiv/TPercent=10`; the NBin emit dispatch (left `r1`, right `r0`, result `r0`). Task 2 adds the `TRef=5` row + an `ands` arm; Task 4 retunes `edit.kiln` using `>>` (`TShr`) and `&` (`TRef`).

- [ ] **Step 1: write the failing pins case** — create `tests/kiln/bitops.kiln` (`## expect:` header + `fn main() -> int`, idiom per `tests/kiln/termprog.kiln`) printing, `put_int` with `putchar(32)` between and `putchar(10)` last, each expression in parens so one line pins one claim — and **no bitwise AND may appear in any form** (that is Task 2; even the comments avoid the character, so a grep stays a clean mechanical gate): `~0` (→ `-1`), `6 | 1` (→ `7`), `6 ^ 3` (→ `5`), `2 | 1 ^ 3` (→ `2`: `^` binds before `|`; the other order gives `0` — no inner parens, they would force the grouping and defang the pin), `1 << 2 + 3` (→ `32`: `+` binds before `<<`; the other order gives `7` — same, unparenthesised), `(-7) >> 1` (→ `-4`: `asr` floors), `(-7) / 2` (→ `-3`: `/` truncates toward zero — the contrast that proves `>>` is arithmetic). Exact `## expect:` line: `-1 7 5 2 32 -4 -3\n`.
- [ ] **Step 2: run to confirm it fails** — `python3 tools/check_kiln.py --pc` → `bitops` FAILS at compile (unknown token `|`/`~`/`<<`). Record.
- [ ] **Step 3: add the tokens** — in `kiln.h`, append `TBitOr, TBitXor, TShl, TShr, TBitNot` to the operator part of the enum (position within the enum is irrelevant — these values are internal and never emitted).
- [ ] **Step 4: lex them** — in `lex.c` operator dispatch: `<<`→`TShl`, `>>`→`TShr` (peel the two-char form **before** the existing `<`/`>` single-char handling at `:107`); single `|` (after the `||`→`TOr` check)→`TBitOr` (currently `TBad`); add `^`→`TBitXor`; add `~`→`TBitNot`. Leave `&`/`&&` exactly as-is (`:109`).
- [ ] **Step 5: parse them** — set `bin_prec` to the full C table in the Interfaces block (renumber existing operators to 6/7/9/10; add `TBitOr=3, TBitXor=4, TShl=8, TShr=8`; leave `TRef` returning 0 for now). In `parse_un`, widen the condition to `if (tok == TMinus || tok == TNot || tok == TBitNot)`.
- [ ] **Step 6: emit them** — in the NUn arm, add `if (e->val == TBitNot) { oput("\tmvns\tr0, r0\n"); return 0; }` **before** the `return emit_norm01("eq")` fallback (that fallback silently treats every other unary token as `!x`). In the NBin arm, add four `else if` rows before the `TEq` chain: `TBitOr`→`orrs\tr0, r1, r0`; `TBitXor`→`eors\tr0, r1, r0`; `TShl`→`lsl.w\tr0, r1, r0`; `TShr`→`asr.w\tr0, r1, r0`. Keep the terminal `else` returning `emit_cc("ge")` for `TGe` only.
- [ ] **Step 7: run to confirm it passes** — `python3 tools/check_kiln.py --pc --bless` then `--pc` → `bitops` PASS with the pinned output.
- [ ] **Step 8: prove byte-identity** — `git diff --stat -- tests/kiln/golden` shows ONLY the new `bitops.s` (A), no existing `.s` modified. If any other golden moved, the precedence renumber changed a parse tree — STOP and report.
- [ ] **Step 9: commit** — `git add src/kiln/kiln.h src/kiln/lex.c src/kiln/parse.c src/kiln/emit.c tests/kiln/bitops.kiln tests/kiln/golden/bitops.s` then `git commit -m "kiln: bitwise | ^ << >> ~ with C precedence, native ARM shifts"`.

### Task 2: Bitwise-AND `&` via the context-split (Approach A)

Adds bitwise-AND by reusing `TRef` as an infix operator (precedence 5) without touching the borrow parse path, which is reached only in operand position via `parse_primary`/the parameter parser.

**Files:**
- Modify: `src/kiln/parse.c:488-496` (`bin_prec` — add `if (t == TRef) return 5;`)
- Modify: `src/kiln/emit.c` (NBin arm — add `TRef`→`ands`)
- Create: `tests/kiln/bitand.kiln` (+ golden via `--bless`)

**Interfaces:**
- Consumes: the `TRef` token and the `bin_prec` level 5 reserved in Task 1; the NBin emit convention.
- Produces: bitwise-AND (`&`). Task 4 retunes `edit.kiln`'s low-half mask to `& 65535`.

- [ ] **Step 1: write the failing pins case** — create `tests/kiln/bitand.kiln` printing, `put_int` with `putchar(32)` between and `putchar(10)` last: `4660 & 255` (→ `52`, a byte mask; `4660` is `0x1234`), `1 ^ 3 & 2` (→ `3`: `&` binds before `^`; the other order gives `2` — unparenthesised on purpose, inner parens would defang the pin), `1 | 3 & 4` (→ `1`: `&` binds before `|`; the other order gives `0`), and a borrow side-by-side proof — call a `fn bump(&mut b)` with `bump(&mut x)` (`x` a Buf, `bump` pushes one byte) and read back `len x` (→ `1`), confirming a borrow still parses in a file that also uses bitwise `&`. Exact `## expect:` line: `52 3 1 1\n`.
- [ ] **Step 2: run to confirm it fails** — `python3 tools/check_kiln.py --pc` → `bitand` FAILS (a `4660 & 255` infix is a parse error: `&` returns bin_prec 0 / "wants scalars" path). Record.
- [ ] **Step 3: give `&` its infix meaning** — in `bin_prec`, add `if (t == TRef) return 5;` between `TBitXor` (4) and `TEq` (6). The borrow path is untouched: `&` reaches `bin_prec` only after a complete operand (infix), never in operand position where `parse_primary` reads it as a borrow.
- [ ] **Step 4: emit it** — in the NBin arm add `else if (e->val == TRef) oput("\tands\tr0, r1, r0\n");`.
- [ ] **Step 5: run to confirm it passes** — `--bless` then `--pc` → `bitand` PASS.
- [ ] **Step 6: prove borrows unmoved** — run the borrow-pinned existing cases: `python3 tools/check_kiln.py --pc` reports the prior suite (incl. the phase-4 borrow cases) still green, and `git diff --stat -- tests/kiln/golden` shows only the new `bitand.s`. `git diff` shows NO existing `.s` changed.
- [ ] **Step 7: commit** — `git add src/kiln/parse.c src/kiln/emit.c tests/kiln/bitand.kiln tests/kiln/golden/bitand.s` then `git commit -m "kiln: bitwise AND reuses the borrow sigil by position (infix = and)"`.

### Task 3: `put_chunk` as prelude surface

Moves the write-offset tiling helper from `edit.kiln` into `prelude.kiln` so any program can tile a `write` from an offset; retunes `edit.kiln` to call it.

**Files:**
- Modify: `src/kiln/prelude.kiln` (add a scratch `buf` + `fn put_chunk`, mirroring `edit.kiln:396-408` and the `pnum` reachable-only pattern)
- Modify: `src/kiln/apps/edit.kiln` (drop local `fn put_chunk` ~:396-408 and the `buf sc` at `:53` if unused elsewhere; `save` already calls `put_chunk` by name ~:418-419)
- Regenerated: `src/kiln/prelude_img.c` (via `make`)

**Interfaces:**
- Produces: prelude `fn put_chunk(&mut b, int fd, int from, int n) -> int` writing `b[from..from+n]` to `fd` in 512-byte steps through a prelude scratch buf, returning the total bytes written. `edit.kiln`'s `save` calls it unchanged.

- [ ] **Step 1: audit the names** — confirm the scratch name (do NOT use `sc` — `edit.kiln:53` owns it; use a distinctive name like `wscratch`) and `put_chunk` are not already defined in `tests/kiln/*.kiln` or `src/kiln/apps/*` (grep both). Record that no previously-valid source collides.
- [ ] **Step 2: add the prelude helper** — in `prelude.kiln`, add the scratch `buf` and `fn put_chunk` (same body/semantics as `edit.kiln:396-408`, with `sc` → the new scratch name). Names only `write`/index/`&scratch` ops (all already reached by `print`), so `needsargs` is unaffected.
- [ ] **Step 3: regenerate the image + prove reachable-only** — `make` (regenerates `prelude_img.c`), then `python3 tools/check_kiln.py --pc` → prior suite green and `git diff --stat -- tests/kiln/golden` shows **no** existing golden changed (unreached programs pay zero bytes). If any moved, the helper is being emitted unconditionally — STOP.
- [ ] **Step 4: retune `edit.kiln`** — delete `edit.kiln`'s local `fn put_chunk` and (if the audit shows it is used only by `put_chunk`) the `buf sc` static; retire the `# write has no offset arg` comment as the prelude now owns that note.
- [ ] **Step 5: prove the stream is unchanged** — `python3 tools/check_edit.py --pc` (14 + 2 SKIP) and `python3 tools/check_edit.py --kiln` byte-equal. `editk.bin` bytes change (expected); every `tests/edit/golden/*` stream must NOT. If a stream moved, the move changed observable behaviour — STOP.
- [ ] **Step 6: commit** — `git add src/kiln/prelude.kiln src/kiln/prelude_img.c src/kiln/apps/edit.kiln` then `git commit -m "kiln: put_chunk moves to the prelude as reachable-only write-offset surface"`.

### Task 4: Retune `edit.kiln`'s half-split to `&`/`>>` (dogfood)

Replaces the `/`-and-`%` `(width, height)` unpacking with the new operators and retires the stale "no bitwise ops" comments — the proof the new surface serves the friction.

**Files:**
- Modify: `src/kiln/apps/edit.kiln:361-362` and `:386-387` (the `k % 65536` / `k / 65536` sites)

**Interfaces:**
- Consumes: `>>` (Task 1) and `&` (Task 2).

- [ ] **Step 1: retune both sites** — `cols = k % 65536;` → `cols = k & 65535;` and `hgt = k / 65536;` → `hgt = k >> 16;` at `:361-362`; same at `:386-387`. These are safe only because the `sysinfo`-packed halves are non-negative (kiln `/` truncates toward zero, `asr` floors — equal here).
- [ ] **Step 2: retire the stale comments** — remove/replace the `# (no bitwise ops: / and % split the halves)` comments at those sites (the design's "prose that outlives the change" anti-goal).
- [ ] **Step 3: prove the stream is unchanged** — `python3 tools/check_edit.py --pc` (14 + 2 SKIP) and `--kiln` byte-equal. `editk.bin` changes; the streams must not. A stream move means the retune is NOT behaviour-preserving at a site where a value could be negative — STOP.
- [ ] **Step 4: commit** — `git add src/kiln/apps/edit.kiln` then `git commit -m "kiln: edit retunes the packed-size unpacking to & and >> (dogfoods bitwise)"`.

### Task 5: Close-out — prose truth and the gate

Full gate sweep at the head and the documentation that records what this phase retired vs deferred.

**Files:**
- Modify: `docs/NOTES-kiln.md` (a `Phase 5 complete` current-state block), `docs/HANDOVER.md` (a new newest-first entry recording which `0m` friction items phase 5 retired — bitwise, write-offset-via-prelude — and which remain — region sibling-renames, the `arg`-terminator)
- No code changes (a failing gate is a report, not a fix)

- [ ] **Step 1: full PC gate list** — `make` (bootstrap) · `python3 tools/check_kiln.py --pc` (all prior + `bitops` + `bitand`) · `python3 tools/check_edit.py --pc` (14 + 2 SKIP) · `python3 tools/check_edit.py --kiln` byte-equal · `make check` rc 0 (incl. the stale-`prelude_img` leg) · `python3 tools/check_ref.py` (`different: 0`) · `bash tools/san_kiln.sh` (0 hits) · `python3 tools/soup_kiln.py` fresh seed (0 hits/0 timeouts).
- [ ] **Step 2: goldens audit** — `git diff --name-status <base>..HEAD -- tests/edit/golden` empty; `git diff --name-status <base>..HEAD -- tests/kiln/golden` shows ONLY the new `bitops.s` and `bitand.s`. Anything else = STOP, report.
- [ ] **Step 3: self-host** (needs the user's go-ahead; single port) — `python3 tools/check_toolchain.py --selfhost` → SEVEN IDENTICAL including kiln (mandatory: `src/kiln/**` changed). On a mismatch: sorted-source-order first, then re-run once.
- [ ] **Step 4: board parity** (needs the user's go-ahead) — `python3 tools/check_edit.py --board` FULL sweep green (`editk.bin` bytes changed at Task 3/4, so the double-sweep ruling applies: sweep twice, byte-identical).
- [ ] **Step 5: docs** — write the `NOTES-kiln.md` `Phase 5 complete` block and the `HANDOVER.md` entry (which `0m` items are retired vs deferred, the byte-identity evidence, the self-host/board results). Commit: `git add docs/NOTES-kiln.md docs/HANDOVER.md` then `git commit -m "kiln: phase 5 close-out - bitwise and write-offset land, the editor dogfoods them"`.

## Self-review notes (controller)

- **Spec coverage:** bitwise anchor → Tasks 1-2; `write`-offset prelude helper → Task 3; the `edit.kiln` dogfood/cited friction sites → Task 4; prose truth + gates (incl. mandatory self-host, board) → Task 5. Dropped Goal 3 (arg-terminator) and the deferred region-rename are recorded in Task 5's `HANDOVER` step, matching the design.
- **Interfaces:** token names and the `bin_prec` numbering are fixed in Task 1 and consumed verbatim by Tasks 2 and 4; `put_chunk`'s signature is fixed in Task 3 and used unchanged by `edit.kiln`.
- **Byte-identity** is a named step in Tasks 1-4, the spec's core anti-goal.
