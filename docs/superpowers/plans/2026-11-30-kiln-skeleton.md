# Kiln Phase 1 (Skeleton) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A `kiln` compiler that compiles a scalar-only Kiln program to a `.bin` that runs on `host_linux`, built both by gcc (PC) and by the committed `cc` (bootstrap), with `tools/check_kiln.py --pc` as the gate.

**Architecture:** `src/kiln/` mirrors the `src/compiler` split: `kiln.h` (types, `extern` globals), `state.c` (globals, arena, readfile), `lex.c`, `parse.c` (whole-file AST), `check.c` (names/arity/types), `emit.c` (`.s` in the existing `as` dialect), `main.c` (driver + builtin table). Pipeline: lex -> parse -> check -> emit -> `as` + `ld`, exactly `cc`'s driver shape.

**Tech Stack:** C in the committed-cc bootstrap subset; the existing `as`/`ld`/`host_linux`/qemu test rig; Python 3 checker scripts.

**Spec:** `docs/superpowers/specs/2026-11-30-kiln-language-design.md` (this plan implements its section 8 phase 1; `Buf`, borrows, regions, `byte`, structs, moves, argv and the prelude are later phases and must NOT be started here).

## Global Constraints

- `src/kiln/*.c` must compile with the *committed* `cc`: no floats, unsigned/short, `static`, `const`, do-while, goto, function pointers, initializers, `sizeof expr`, struct assignment; every function returns `int`.
- ABI (docs/architecture.md): `r7` frame pointer, `r8` = kernel `sys()` entry (call: args pushed, `r0` = syscall number, `r1` = arg count, `blx r8`, then `add sp` cleanup), `r9` = data base against `.Ldata`, `.global main` = entry, user calls `bl name`, result in `r0`. Kiln emits the same shapes `cc` does; check exact sequences with `src/compiler/cc -S` on a small C sample before emitting.
- No absolute addresses: data symbols are `r9` offsets, text symbols code offsets (linker resolves).
- Plain output must be deterministic: stable function order (source order), stable labels; the double-build byte-identity check in Task 6 pins this.
- Emitted literals are raw bytes (the terminal dialect needs arbitrary bytes); do not parse or validate UTF-8.
- Writing style: no em dashes anywhere; plain wording. Commit per task, message prefix `kiln:`. Do not push or merge without the owner's OK.
- Work on a branch in a separate worktree (`superpowers:using-git-worktrees`), per `CLAUDE.md`.
- No board runs in this phase (qemu only).

## Review Focus

- Exit codes: `exit(7)` must reach the OS visible exit status; the checker compares them, not only stdout (Task 1).
- Arbitrary byte values in literals: `"\n"`, `"\t"`, ESC (27) round-trip byte-exact into `.data` (Task 5).
- Precedence/associativity errors are silently wrong output, not errors: golden `.s` files pin emission for expression-heavy cases (Task 5).
- Recursion: locals live in the `r7` frame so a recursive function sees its own copy (Task 4).
- Driver hygiene: temp `.s`/`.o` names per source and cleaned up, so 10 cases can compile without collisions; determinism (no timestamps/pointers in output) (Tasks 1, 6).

---

### Task 1: Pipeline skeleton, `exit(7)` end to end

**Files:**
- Create: `src/kiln/kiln.h`, `src/kiln/state.c`, `src/kiln/lex.c`, `src/kiln/parse.c`, `src/kiln/check.c`, `src/kiln/emit.c`, `src/kiln/main.c`
- Create: `tools/check_kiln.py`, `tests/kiln/exit.kiln`
- Modify: `Makefile` (`all` target, `build/host/kiln`, `root/bin/kiln.bin`)

**Interfaces:**
- Consumes: `build/host/as`, `build/host/ld`, `./host_linux` + `qemu-arm` (unchanged).
- Produces (shared through `kiln.h`; later tasks add fields, never rename these):
  - `lex.c`: `int lex(void)` stores the token in global `tok`, its line in `tkline`, number value in `num`, identifier in `name[]`, string literal bytes in `str[]` and length in `slen`; token kinds: literals `TInt TStr TId`, punctuation `TLBrace TRBrace TLParen TRParen TLBrack TRBrack TComma TSemi TAssign TEq TNe TLt TGt TLe TGe TNot TAnd TOr TPlus TMinus TMul TDiv TPercent`, keywords `TLet TIf TElse TWhile TBreak TContinue TReturn TFn`, `TEOF`, `TBad`.
  - `parse.c`: `void parse_program(void)` builds `fnlist` (global `Fn *`, linked via `Fn *next`, fields `char *name; Sym *params; Sym *locals; Node *body; int nlocals; int frame; struct Fn *next`). Nodes: `Node { int kind; int line; int val; char *s; Node *a, *b, *c; Sym *sym; }` with kinds `NInt NStr NVar NAssign NCall NBin NUn NLet NIf NWhile NBreak NCont NRet NBlock NLen NIndex`.
  - `state.c`: `void *amalloc(int n)` (bump arena; 1 MB static arena is fine on PC, later measured on board); `char *readfile(char *path)`; globals `line`, `srcp`, `tok`, `tkline`, `num`, `name[]`, `str[]`, `slen`, `fnlist`.
  - `check.c`: `void check_program(void)`; error helper `void kerr(int line, char *msg)` (prints `NAME.kiln:LINE: msg`, counts errors in `nerr`).
  - `emit.c`: `void emit_program(FILE *out)` (source order, deterministic).
  - `main.c`: builtin table `static char *builtins` = space-separated entries `name:number:contracts` where contracts are one char per arg (`i` int, `S` NUL-string borrow); Task 1 ships `exit:0:i putchar:16:i` only. Driver: `kiln [-S] -o out src...`; without `-S` it assembles/links via `as`/`ld` the way `cc`'s driver does; `-S` writes the `.s` to the output path.
  - `tools/check_kiln.py`: flags `--pc [case ...] [--bless] [-v]`. Case file format: leading `## expect:` line (literal stdout, C escapes allowed), `## exit:` (default 0), `## error:` (substring expected in kiln stderr, compile must fail). For a positive case: compile with `./build/host/kiln`, run `qemu-arm ./host_linux -r root /tmp/kilntest/NAME.bin`, compare stdout and exit code. `--bless` (used from Task 5) regenerates golden `.s` in `tests/kiln/golden/`.

Steps:

- [ ] Create `tests/kiln/exit.kiln` with only the header lines `## exit: 7` and the body `fn main() -> int { exit(7); }`.
- [ ] Write `tools/check_kiln.py --pc` per the interface above; run `python3 tools/check_kiln.py --pc` and confirm it fails (no `build/host/kiln`).
- [ ] Implement the seven `src/kiln` files minimal-but-real: lex the tokens that appear in `exit.kiln` (full token enum wired now, unused kinds just lexed when their char appears), parse a list of `fn` definitions with a statement parser that handles `return`/bare call expressions and `exit` as builtin, check `main` exists and call arity against the builtin table, emit the `cc`-shape for the syscall call and prologue/epilogue. Driver resolves `as`/`ld` like `cc`'s does; temps under `root/tmp/` (build output dir).
- [ ] Add Makefile targets: `build/host/kiln` (gcc, `-I . -I src/kiln`, pattern of `build/host/%` for binutils) and `root/bin/kiln.bin: $(KILN_SRC) $(TOOLS)` via `$(call CCBIN,$(KILN_SRC),-I src/kiln)`; `KILN_SRC = $(sort $(wildcard src/kiln/*.c))`; add both to `all`.
- [ ] Run `make`, then `python3 tools/check_kiln.py --pc`: case must report exit 7 and PASS. `make` also proves the bootstrap constraint (committed `cc` builds `src/kiln`).
- [ ] Commit: `git add src/kiln tools/check_kiln.py tests/kiln Makefile && git commit -m "kiln: pipeline skeleton, exit(7) end to end"`.

### Task 2: Integer expressions, `let`, `putchar`

**Files:**
- Modify: `src/kiln/lex.c`, `parse.c`, `check.c`, `emit.c`
- Create: `tests/kiln/expr.kiln`, `tests/kiln/prec.kiln`

**Interfaces:**
- Consumes: Task 1 AST/parser/emitter names.
- Produces: expression grammar `= (right, lowest) | || | && | == != | < > <= >= | + - | * / % | unary - ! | primary` with primary `int | ident | call | ( expr )`; `let IDENT = expr;` declares an `int` local; `NVar` nodes carry `sym` with `Sym { char *name; int off; int isparam; Sym *next; }` (locals at `r7 - 4*(off+1)`); assignment `ident = expr` is an expression (`NAssign`) returning the value.

Steps:

- [ ] Add `tests/kiln/expr.kiln`, `## expect: AB` + body: `let a = (2 + 3) * 4 % 7;` (6), `putchar(59 + a);` ('A'), `let b = 9 / 2 - 9 % 2;` (3), `putchar(63 + b);` ('B'), `exit(0);`.
- [ ] Add `tests/kiln/prec.kiln`, `## expect: A` + body: `let x = 2 + 3 * 4;` (14, proves `*` before `+`), `putchar(65 + x - 14);`, `exit(0);`.
- [ ] Run the checker, confirm both fail (parse errors).
- [ ] Implement full expression lexing/parsing (precedence climbing in that order), `let`, `NAssign`, the per-`Fn` `Sym` table, stack-slot allocation, and naive `push`/`pop` emit for binary ops (mirror `cc -S` output for `(a op b)`; sp 8-align around calls like cc does).
- [ ] `make && python3 tools/check_kiln.py --pc`: expr, prec, exit all PASS; commit `kiln: integer expressions, let, assignment-as-expression`.

### Task 3: `if`/`else`, `while`, `break`, `continue`

**Files:**
- Modify: `src/kiln/parse.c`, `check.c`, `emit.c`
- Create: `tests/kiln/count.kiln`, `tests/kiln/sum.kiln`

**Interfaces:**
- Consumes: Task 2 grammar.
- Produces: block-scoped loops with label counter in `emit.c` (`kL<N>` labels, source order, deterministic); `break`/`continue` valid only inside a loop (checked, `kerr` otherwise); conditions must be expressions (any int is true when nonzero, 0 false, C semantics).

Steps:

- [ ] Add `tests/kiln/count.kiln`: `## expect: 9876543210` via a `while` + `break` countdown printing digits with `putchar`.
- [ ] Add `tests/kiln/sum.kiln`: `## expect: 55` + `## exit: 0`: `while` summing 0..9 with `continue` on odd, printing the running total's digits via a loop of divides by 10 (a tiny digit printer written inline).
- [ ] Run checker, confirm the two new cases fail.
- [ ] Implement the three statements + break/continue check and backward-branch emit (`b` shapes as `cc` uses them).
- [ ] `make && python3 tools/check_kiln.py --pc` all PASS; commit `kiln: if, while, break, continue`.

### Task 4: User functions, parameters, recursion

**Files:**
- Modify: `src/kiln/parse.c`, `check.c`, `emit.c`
- Create: `tests/kiln/fact.kiln`

**Interfaces:**
- Consumes: `Fn.params` (already lexed), call sites.
- Produces: call convention (verify against `cc -S` before emitting): args pushed in written order, `bl name`, result `r0`, caller `add sp, #4*n`; a global function table built during parse: `Fn *findfn(char *name)`; calls resolve builtin first, then user fn; arity mismatch and unknown name are `kerr` errors; forward calls allowed (parse collects `fnlist` before check).

Steps:

- [ ] Add `tests/kiln/fact.kiln`: `## expect: 720` + recursive `fn fact(int n) -> int { if (n < 2) { return 1; } return n * fact(n - 1); }` + a digit printer (extending Task 3's) and `main` printing `fact(6)`.
- [ ] Run checker, confirm it fails.
- [ ] Implement param slots (params occupy frame slots like locals), call emit, function table + arity check.
- [ ] `make && python3 tools/check_kiln.py --pc` all PASS (fact proves per-frame copies); commit `kiln: user functions, parameters, recursion`.

### Task 5: String literals, `len`, indexing, `write` contract, golden `.s`

**Files:**
- Modify: `src/kiln/lex.c` (escapes), `parse.c`, `check.c` (contract checking), `emit.c` (data section), `tools/check_kiln.py` (`--bless`, golden compare)
- Create: `tests/kiln/hello.kiln`, `tests/kiln/bytes.kiln`, `tests/kiln/golden/` (blessed)

**Interfaces:**
- Consumes: `TStr` token (chars already collected in `str[]`/`slen`).
- Produces: string literal *type* `TYSTR` on nodes (`int` is the only other type in v1 now checked); a literal table in `emit.c` appended after `.Ldata:` as `.LK<n>:` bytes + NUL, `val` = `r9` offset, node type string, `len lit` folds to a compile-time int, `lit[int]` folds, `lit[expr]` emits `ldrb` off `r9+off`; builtin contracts enforced from the table: `write:35:iSi`, `exit:0:i`, `putchar:16:i`, `getchar:17:`, `kbhit:18:`, `conctl:19:iii`, `millis:2:`, `sleep:3:i` (final Phase-1 set); an `S` argument accepts only string literals/`NStr`-typed expressions, else `kerr`.

Steps:

- [ ] Add `tests/kiln/hello.kiln`: `## expect: hello kiln\n` + `fn main() -> int { write(1, "hello kiln\n", len "hello kiln\n"); exit(0); }`.
- [ ] Add `tests/kiln/bytes.kiln`: `## expect: \x1b[32mOK\x1b[0m` + `write` of `"\x1b[32mOK\x1b[0m"` proving raw non-ASCII/control bytes round-trip (use hex escapes; the checker compares raw stdout bytes).
- [ ] Run checker, confirm the two new cases fail.
- [ ] Implement escapes in the lexer (`\n \t \r \\ \" \xHH`), literal emission into the data section, `len`/index on literals, contract check in `check.c`, and extend the builtin table string in `main.c` to the Phase-1 set above.
- [ ] Extend `check_kiln.py`: for any case with a `tests/kiln/golden/NAME.s` sibling, compile with `-S` and byte-compare the `.s` (on `--bless`, write it instead). Run `python3 tools/check_kiln.py --pc --bless` once (all cases), then again plain: all PASS.
- [ ] `make && python3 tools/check_kiln.py --pc` all PASS; commit `kiln: string literals with NUL contract, write builtin, golden assembly`.

### Task 6: Error cases, determinism, docs

**Files:**
- Modify: `src/kiln/check.c` (error paths), `tools/check_kiln.py` (negative-case runner), `docs/HANDOVER.md`, `docs/NOTES-kiln.md` (create)
- Create: `tests/kiln/err_*.kiln`

**Interfaces:**
- Consumes: `kerr` format `FILE:LINE: message`.
- Produces: negative cases in the checker (`## error:` cases compile, kiln must exit nonzero, stderr must contain the substring, nothing runs); the Phase-1 error set: unknown name, unknown function, arity mismatch, `break` outside loop, contract mismatch (`S` got int), redefinition of a name in one scope, `main` missing.

Steps:

- [ ] Add the seven `## error:` case files (one per error above; each also has a `## name:` no, the file stem is the case name; expect substrings like `no such name`, `bad arity`, `S contract`, `break outside loop`, `no main`, `redefinition`).
- [ ] Extend `check_kiln.py` to run error cases; confirm they fail (the compiler today is lax in places).
- [ ] Implement the missing checks in `check.c` so all error cases pass with the expected substrings, one message naming the offending line.
- [ ] Determinism: compile `fact.kiln` twice, `cmp` byte-identical; run `make` (rebuilds `root/bin/kiln.bin` with the committed `cc` twice via `touch`) and confirm no warnings; `make check` stays clean.
- [ ] Write `docs/NOTES-kiln.md` (goal, phase map, current state, next step = Phase 2 spec/plan) and a HANDOVER one-liner under Recent work.
- [ ] `make && make check && python3 tools/check_kiln.py --pc`: everything green; commit `kiln: error cases, golden determinism, notes`.

---

## Self-review notes

- Spec coverage: section 8 phase 1 items map to: lex/parse/check/emit skeleton (T1), scalar checker (T2-T4), emitter + hello via `write` (T5), golden `.s` + `check_kiln.py` (T1, T5), `host_linux` runs (T1+). Sections 5-6 items owned by later phases are deliberately absent.
- Deferred and deliberate: `byte` type (Phase 2, when borrows need it), `argc`/`arg` and `spawn` contracts (with the argv design, editor phase), `Makefile.board` kiln line (belongs to the first board round: `check_make` fixture drift is board-adjacent and Phase 1 has no board runs; noted here so Phase 2 does not forget).
