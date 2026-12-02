# Kiln phase 4a: the language the editor needs, and the prelude

Date: 2026-12-02
Status: Draft (owner picked scope A; this doc is the design to approve)
Parent spec: docs/superpowers/specs/2026-11-30-kiln-language-design.md (roadmap item 4, split by the owner 2026-12-01 into 4a and 4b)
Phase 3 ledger: .superpowers/sdd/2026-12-01-kiln-moves/progress.md (closed at head 8b087bf)

## 1. Intent and why

Phase 4's milestone is a Kiln editor with key-for-key parity with
`src/userland/edit.c` on the Challenger board. The owner split it: 4b is the
port; 4a freezes the language surface the port will lean on and implements
the prelude, so 4b never stops to design the language mid-port. 4a's promise:
after this phase, a builder can write the editor without asking "can Kiln
say this?".

Scope A (owner, 2026-12-01): exactly the features the editor's idioms
predict — named integer constants, struct statics, string-literal ergonomics
where a hole turns out to exist, and the prelude with its first batch of
helpers. Not a surface sweep: the phase-3 carry refusals (moves through
returns, arrays of structs beyond construction) stay refused until 4b's
parity list proves them language bugs (parent spec's risk rule).

## 2. Goals, non-goals, anti-goals

Goals:
- `const` int definitions usable anywhere an int expression is.
- Struct statics: declaration, zero init, field read/store; the statics
  rules (no moves, no rebind) stay as phase 3 left them for other kinds.
- The prelude, per the parent spec's decided mechanism: `src/kiln/prelude.kiln`
  embedded in `kiln.bin` at build time, checked with a `prelude:` prefix,
  uncalled prelude functions dropped from the output, versioned with the
  compiler by construction.
- A first batch of prelude helpers that cover `edit.c`'s repeated idioms
  (decimal printing, buffered writes of literals).
- Milestone program `termprog.kiln`: const key codes, a struct static for
  state, ANSI escapes + digits out, a file read-transform-written through
  region `Buf`s — the editor's primitives in miniature.

Non-goals (4b or later, deliberately): the editor itself; `enum` blocks
(one const construct first); moves through returns; arrays of structs
beyond by-construction; `spawn`/exec builtins (`^R`-runs-BASIC is 4b's
problem); any prelude helper no caller has asked for.

Anti-goals: language features justified only by hypothetical needs; a
prelude that grows faster than its call sites; perturbing phase 1-3
emission (all existing goldens stay byte-identical).

## 3. Constraints (inherited, binding)

- `src/kiln/*.c` stay in the committed-cc subset (one pointer per line, no
  triple `->`, no `static`, int/char* returns, plain globals). `make` is
  the proof; the board rebuild too.
- No `-O` changes; existing goldens byte-unchanged; only new cases bless.
- Phase gate list, same as phase 3: `check_kiln.py --pc` green; `--bless`
  diff empty after settle; `kiln.bin` double build byte-identical;
  `make check`; `check_ref` `different: 0`; ASAN/UBSAN + 3000-case soup;
  board fixed point at the phase head (board cc rebuilds `kiln.bin`
  byte-identically, sorted source order) plus the milestone running on
  hardware. Board runs are owner-authorized; safety rules unchanged.
- Git: stay on `kiln-p1`; nothing merged or pushed (owner, standing).

## 4. Approaches (owner picked A on 2026-12-01)

- **A. Editor-predictive minimum** — the four features above, each pinned by
  an editor-shaped test; prelude seeded from `edit.c` idioms. Chosen.
  Trade: a feature may want redesigning when 4b hits it; the fix stays a
  language fix, per the parent spec.
- B. Surface sweep (lift all carry refusals now) — rejected: designs for
  undemonstrated needs; the parity list is the honest driver.
- C. Prelude only, language gaps deferred to 4b — rejected: recreates the
  mid-port language design the split exists to prevent.

## 5. The language additions

### 5.1 `const`

Top-level `const NAME = <int expr>;` where the expression is ints, earlier
consts, and `+ - * / %` (parenthesised). Checked at parse time the way
phase 1 folds literals: a table entry `KConst`; every `NVar` resolving to
one is replaced by its folded `NInt` before the checker sees it, so codegen
and the move table never learn the word exists. Refusals: assignment to a
const (`'<n>' is a const: it cannot be assigned to`), forward reference to a
later const (`' <n>' is not defined before this const` — name it in the
message), shadowing a const with a param/let/static name (reuse the
redefinition wording). Negative literals are not literals (phase 1 lexes
`-` as an operator) and stay unary minus at uses; the fold handles it.
`edit.c`'s `enum { K_UP = 1000, ... }` becomes a list of consts — no enum
keyword, no comma-run syntax.

### 5.2 Struct statics

`Point o;` at file scope after `struct Point { ... }`: one zero-initialised
word per field in the static area (the `statoff` bump phase 2 already does
for `buf` statics), kind `KStruct` with `isstatic` set. Field reads/stores
ride the existing r9-relative `NDot` path (statics resolve `r9 + off`).
Rules that stay refused, with their existing messages: assigning a whole
struct to a static (move/static refusal), a static struct at an owned
parameter ("static values do not move"), a struct literal `in` naming a
region for a static target (no `in` clause: `Point o;` is program-region by
birth). Borrowing `&o` / `&mut o` into functions is the point of the
feature and must work like a region-bound struct's borrow (escape rule: a
static lives at depth 0, so borrows of it can flow anywhere a static's
borrow can today — same answer as `&log` on a static buf).

### 5.3 String literals: the two holes 4a fills

Recon probed the current compiler. Literals already: `.Ldata` image,
address materialised at use, `len` folded, S-contract lending at BUILTINS.
Two holes, both verified with `build/host/kiln` (2026-12-02), both 4a's:

- **Binding.** `let b = "hi" in r;` is a parse error today (`expected ';',
  got 'in'`). 4a: a literal in a `let`-in-region initialiser builds a
  fresh region `Buf` (the standard fresh-buf sizing) with the literal's
  bytes copied and `len` set. This is `edit.c`'s status-line idiom
  (seed, then append digits).
- **Argument at a user/prelude function.** `print("hi")` has no path today
  (literals are anonymous: no sigil form, no bare acceptance at a `&`
  param). 4a: a bare literal is legal at a plain-`&` (non-`&mut`)
  parameter, mirroring phase 3's ruling for bare names — it lends its
  bytes and length, lives at depth 0 (no escape issue), and the callee
  can `len` and index it. `&mut` refuses: `cannot mutably borrow a string
  literal` (substring `string literal`). Literals stay refused at scalar
  and owned parameters (a mismatch message from the wants/this-is family;
  an anonymous literal cannot move into an owned param because there is
  no region in a call to `in` into). Batch 1's `print` and the editor's
  hundred status prints call exactly this path — it is 4a's frozen
  surface, not 4b's discovery.

## 6. The prelude

Mechanism (decided by the parent spec; implemented here):
- `src/kiln/prelude.kiln` is the source of truth. `tools/genprelude.py`
  (PC-only, never on the board) regenerates `src/kiln/prelude_img.c`:
  `char prelude_img[] = {<decimal bytes>, 0};` — a decimal byte array, not
  a C string literal, so the generated file respects no string-literal
  length limit of the bootstrapping `cc` and is byte-stable. The generated
  file is committed (the board build consumes it as-is); `make` regenerates
  it and a `make check` leg diffs the regenerated file against the
  committed one (the goldens' discipline).
- The driver checks the prelude first (its own pass over the image:
  parse + check against an empty user environment), then the user file.
  Any prelude error line is prefixed `prelude:` in the stderr report.
  User programs see prelude functions as ordinary functions; a user name
  colliding with a prelude name is a `redefinition of '<n>'`.
- Emission walks reachability from the user `main` (direct + transitive
  user + prelude calls) and emits only what is reached — uncalled prelude
  functions cost nothing in the binary. A user program that never calls a
  prelude helper must produce byte-identical `.s` to the same program with
  the prelude absent (a golden pins this — the phase-1..3 goldens are that
  pin, untouched).

Batch 1 contents (my call; 4b's parity list is the judge — helpers earn
their keep by a call site in 4b or are cut):
- `print(s) -> int` — takes a plain-`&` parameter (§5.3), `write(1, s, len s)`,
  the literal-out idiom: `print("hi")`.
- `append_int(&mut b, n) -> int` — appends the decimal digits of `n` to
  the caller's `Buf` through `&mut` (the borrow idiom is the right one:
  append does not consume; a move here would poison the caller's name at
  every call, which is why the first draft's owned-param signature was
  wrong — builder-check catch, 2026-12-02); handles 0 and negatives.
  `KBufOwn` params keep their consumption niches (`edit.c`'s file-slime
  patterns in 4b), they are simply not this helper's.
- `put_int(n) -> int` — `append_int(&mut scratch, n)` into a prelude-owned
  static `Buf` scratch and write it, the status-bar idiom (a static never
  moves, so scratch is only ever borrowed — verified expressible today).
- A test exercises each (the helpers are checked even before the milestone;
  a prelude-only golden pins their emission).

## 7. Milestone and tests

`tests/kiln/termprog.kiln` (`## expect` pinned, qemu-deterministic):
declares consts for two key codes and builds a struct `Cursor { int r; int
c; }` with a static `cur`; prints `\x1b[H`-style clear + cursor placement
through `append_int` (digits into a `Buf`, one `write`); `open`s a data
file pushed by the runner, reads it into a region `Buf`, uppercases ASCII
bytes by index, writes it back, exits 0. Under `host_linux` the read-back
is verified by the case's expect text. Error cases: assign to const,
forward const ref, const redefinition, `Point o;` before its struct def
(`no such struct`), a static-struct borrow reaching through closed regions
(a POSITIVE: probe 2026-12-02 — a static at a borrow param from inside any
region is legal, depth 0 by design; there is no let-bound-borrow syntax to
misuse, so the escape error is unreachable), `&mut` argument at a literal (`string literal`), literal
at an owned or scalar param, plus prelude-collision and a prelude-error
pin (a scratch suite dir or a `--pc` special case — builder's call, keep
it honest). Positive literal cases: `let b = "hi" in r;` then index/len
plus an `append_int` into it (the status-line idiom end to end), and
`print("...")` bare at a `&` param. Positive goldens: `termprog.s` +
`prelude.s` (a program calling every batch-1 helper, pinning their
emission and the reachability drop when a helper is uncalled).

## 8. Carried minors that ride along

- nerr-skip granularity in the loop's second walk (function-granular today,
  may drop an independent cite after an unrelated error) — fix if cheap
  while in check.c, else leave commented.
- The second walk's join-modeling upgrade deserves one NOTES sentence at
  the next check.c touch (phase 3 re-review's note).
- The NOTES wrap-style nit (two long lines) — tidy when editing that file.

## 9. What is left to the builder

Exact fold site for KConst (parse-end vs check-entry) as long as the move
table and codegen never see consts; the lexer-buffer trick to read the
prelude image (the file-reading path already slurps into a buffer — reuse
it); whether the prelude pass shares the user program's arena (yes unless
it complicates the `prelude:` prefix); `check_kiln.py` plumbing for pushing
data files to `host_linux` runs; naming of the generated file and Makefile
targets; splitting the work into tasks (that is the plan's job).
