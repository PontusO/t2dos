# Kiln phase 5 — language ergonomics (design)

Owner-approved direction 2026-12-05 ("make the language more expressive", owner
delegated the how). Both forks that shaped scope are ratified 2026-12-05: the `&`
context-split (Approach A) and **dropping Goal 3** (the `arg`-terminator). See Approaches.

## Intent and why

Four phases of kiln built a language capable of the editor, and the editor proves
it. But writing `edit.kiln` — the first real program — left a documented residue of
workarounds for surface the language does not have, recorded verbatim in HANDOVER
`0m`: "the friction met writing the first real program recurs (function-scoped `let`
needs sibling renames across regions, no bitwise operators so half-split by `/` and
`%`, `write` has no offset so buffers tile through a `put_chunk` helper, the `arg`
+push-0 NUL duty at every call site)." Phase 4d closed the *test* debt so a new phase
could start from tested truth; this phase spends that safety net on the ergonomics
that made the first program limp.

This is "more expressive", not "more correct" or "faster". The proof that it matters
is not hypothetical — it is in `src/kiln/apps/edit.kiln` today:
- `edit.kiln:361-362` and `:386-387` reconstruct a packed `(width, height)` with
  `k % 65536` and `k / 65536`, annotated `# (no bitwise ops: / and % split the halves)`.
- `edit.kiln:53` and `:396` hand-roll a `put_chunk` helper with `# write has no offset
  arg (see put_chunk)`; `save` tiles a file through it (`:418-419`).
- `edit.kiln:693-695` does `fnlen = arg(1, fname); push fname, 0;` — the documented
  S-contract terminator duty, repeated at every syscall-string call site.

The goal is that the next non-trivial kiln program does not re-pay these.

## Goals

1. **Bitwise operators** `& | ^ << >>` (binary) and `~` (unary), C precedence and C
   signedness (`>>` is arithmetic/`asr`, `<<` is `lsl`, all on the existing 32-bit int).
   Replaces the `/`-and-`%` half-split directly. This is the anchor and the highest
   value: it is purely additive (a program that does not use them is unaffected), it
   maps to native ARM, and it serves the single most-cited friction.
2. **A `write`-with-offset helper in the prelude**, so the `put_chunk` tiling idiom
   becomes prelude surface available to every program rather than a per-file copy.
   Implemented in the *prelude* (`.kiln`), not as a builtin — see the kernel-freeze
   constraint. (Replaces `edit.kiln`'s local `put_chunk` with the prelude one.)
3. ~~An `arg`-terminator helper~~ — **DROPPED (owner ratified 2026-12-05)**. A prelude
   body naming `arg` trips the `needsargs` naming gate for every program (see the
   collision under Approaches), so the `arg(i, b); push b, 0;` idiom stays as-is.

## Non-goals

- **The `write` builtin does NOT gain a syscall offset.** `src/kernel/**` is frozen and
  exposes no `pread`/`pwrite`; a seek+write dance would reintroduce hidden file state
  for a convenience. Goal 2 is a prelude helper, explicitly not a builtin change.
- **No region/`let` sibling-rename change.** It is the only friction item that touches
  the phase-3 move checker's invariants (shadowing vs poisoning), so it gets its own
  design phase rather than riding here. (Named in `0m`; deliberately deferred.)
- No change to the C `edit.c` oracle, the kernel, the C compiler (`cc`), or the size of
  the runtime. No new builtins at the syscall boundary.

## Anti-goals

- **Any existing golden moving.** Bitwise operators and new prelude helpers must not
  change the bytes of any program that does not use them: every `tests/kiln/golden/*.s`
  and every `tests/edit/golden/*` stream stays byte-identical. This is the same R1
  byte-identity each prior phase proved by construction; here it is the whole point.
- **A borrow/`&` regression.** The `&name` / `&mut name` borrow surface is load-bearing
  and golden-pinned; no bitwise work may alter how a borrow parses or emits.
- **Auto-terminating `arg`.** Folding the pushed `0` into `arg` itself would rewrite a
  documented contract (`arg` stops BEFORE the NUL; the caller owns the terminator,
  `0m`/`0l`) and ripple through the lending model — Goal 3 is a helper, not a resemantics.
- **Prose that outlives the change**: `edit.kiln`'s `# no bitwise ops` / `# write has no
  offset` comments and the `0m` friction list must be updated to the new reality as the
  features land, not left to contradict them.

## Constraints (inherited, binding)

- Frozen: `src/kernel/**`, `src/compiler/**` (the C `cc`), `src/userland/edit.c` (oracle),
  every existing `tests/edit/golden/**`. `tests/kiln/golden` may move ONLY where a
  program is *retuned to use* the new features (e.g. `edit.kiln`'s half-split lines,
  if it is rewritten to use `&`/`>>`) — and `edit.kiln`'s **output stream** must not
  move (a rewrite is behaviour-preserving, so `editk.bin` bytes change but the
  `check_edit` goldens, which pin the stream, do not).
- Bootstrap: the changed `src/kiln/*.c` (lexer, parser, emit) must stay inside the
  committed `cc`'s C subset; `make` proves it; `--selfhost` must rebuild kiln
  byte-identically at the head.
- `--selfhost` SEVEN IDENTICAL is mandatory whenever `src/kiln/**` changes (the 4c
  binding rule), which this phase always trips.
- No push or merge without the owner's word.

## Approaches

### The one real decision: what happens to `&`

The lexer (`lex.c:109`) already maps `&&`→`TAnd` and single `&`→`TRef` (the borrow
sigil). So `| ^ << >> ~` are free to add — single `|`/`^`/`~` are currently `TBad`, and
`<<`/`>>` only need the lexer to prefer the two-char form before `<`/`>` (today only
`<=` is peeled, `lex.c:107`). **Only `&` collides with the borrow `&`.** Three ways
through:

- **A (recommended): context-split `&`.** Keep one `&` token; the parser decides by
  position — `&` in prefix/argument position (`parse.c:368/799`, where a borrow is
  expected) stays a borrow; `&` after a complete operand (infix, in `parse_bin`) is
  bitwise-AND. This is how real C-family grammars resolve the same overload, and the
  `&&`/`&` lex split already in the file is the seam to extend. Cost: `parse_bin` and
  the borrow-argument parse share the token, so the borrow path must be guarded to
  never route through the new precedence level (kept byte-identical). Highest
  completeness; the classic mask `x & 255` works.
- **B: leave `&` as borrow-only; ship `| ^ << >> ~` only.** Zero collision risk, but
  the canonical low-byte mask `x & 255` is unavailable — callers keep `% 256`. Loses
  the single most idiomatic bitwise use, so it undercuts the anchor.
- **C: a distinct bitwise-AND spelling (e.g. `and` keyword or `.&`).** Avoids the
  collision with no parser context-split, but is not C-like and adds surface a reader
  must learn; rejected for fitting poorly with an otherwise-C operator ladder.

**Chosen: A (owner ratified 2026-12-05).** It is the only option that actually retires
the `% / &` friction the whole phase exists for, and the borrow-vs-infix split is a
localized parser change with the existing `&&`/`&` lex split already pointing the way.
The borrow surface is golden-pinned, so the byte-identity proof catches a wrong split
immediately. B stays the implementation-time fallback if the split proves troublesome.

### The two helpers: prelude, not builtin

Goal 2's `put_chunk` goes in `src/kiln/prelude.kiln` as a function, not a builtin. The
prelude's reachable-only emission (4a) means an unreached helper costs zero image bytes,
so existing goldens stay byte-identical automatically; the stale-`prelude_img.c` leg of
`make check` forces the image regen. This keeps the syscall boundary and the builtin
contracts frozen while still removing the per-file boilerplate.

### Goal 3's `arg`-terminator collides with the `needsargs` gate — dropped (owner ratified)

A builder read caught a collision the first pass missed. A prelude function whose body
calls `arg` is **not** byte-identity-safe. `check.c` sets `needsargs = 1` whenever a call
named `arg`/`argc` is checked, and `main.c` runs the check over the **whole prelude**
before the user file, independent of reachability. `needsargs` is a *naming* gate (not
the mark-walk reachability — the documented 4b1 R1 mechanism), so the moment the prelude
names `arg`, **every** program grows the two appended `.Ldata` argv words and main's
`emit_arg_save()` preamble. That moves every `tests/kiln/golden/*.s` — the exact
anti-goal this phase sets — and trips the `check_edit --kiln` byte-equal gate. Goal 2's
`put_chunk` does **not** have this problem (its body names only `write`/index ops, which
prelude `print` already names), so Goal 2 stands.

A second problem compounds it: forwarding the wrapper's own `&mut` parameter into
`arg`'s `M` contract may not be accepted by the current M-position judging (no corpus
call does it today), so Goal 3 could also force a change to the frozen contract rules —
which this phase forbids.

**Decision (owner ratified 2026-12-05): Goal 3 is out of phase 5.** It is the lowest-value
item (it collapses one call-site line, `push b, 0`) and the only one that fights a frozen
prior-phase mechanism. The alternative — re-scoping the `needsargs` gate to reachability- or
source-only — reopens 4b1's R1 machinery and its documented comment for a one-line gain,
which is a poor trade. (Kept here, not silently deleted, so `0m`'s friction list stays
honest about what was and was not retired.)

## What the design decides (the how), as proposals

- Bitwise precedence slots to C-canonical integers (shift between relational and
  additive; `&` > `!=` > `^` > `&`… per C). Renumbering `bin_prec` is parse-internal
  (the number is never emitted) and preserves the relative order of existing operators,
  so non-bitwise parse trees — and their bytes — are unchanged.
- `>>` emits `asr` (signed), `<<` emits `lsl`; `& | ^` emit `ands/orrs/eors` (Thumb-1),
  shifts emit Thumb-2 wide `lsl.w/asr.w`. These were assembled (`lsl.w/asr.w/lsr.w`,
  `ands/orrs/eors`, `mvns`, and a hi-register `asr.w`) with `build/host/as` and diffed
  against the GNU oracle (`-march=armv7e-m`, unified) — byte-identical, register-shift
  path (`as.c do_shift`) live and correct, so **no assembler work is implied**. Operand
  order follows the existing NBin convention (left in `r1`, right in `r0`, result in `r0`).
- The `&`-split (Approach A): bitwise-AND gets a `bin_prec` level only when reached in
  infix position; the borrow parse at `parse.c:368/799` is left byte-identical.
- `put_chunk` moves from `edit.kiln` to the prelude with the same signature/semantics;
  `edit.kiln` is retuned to call the prelude one (stream unchanged). Its reachable-only
  scratch buffer follows the `pnum` pattern (only reaching programs pay it).
- **Prelude namespace is additive-safe by careful naming, not by rule.** Adding a prelude
  fn/static removes that identifier from every program's legal name set (`fn_find`/
  `stat_find` collision, not `reserved()`). So the helper and its scratch get distinctive,
  collision-checked names — the prelude scratch is NOT named `sc` (which `edit.kiln:53`
  already uses) — and the tiny corpus (`tests/kiln/*.kiln` + `src/kiln/apps/`) is audited
  so no previously-valid source becomes a redefinition error. (No external code exists, so
  the audit is the whole safety story; this is the builder's call.)
- `edit.kiln`'s `k % 65536` / `k / 65536` sites are retuned to `>> 16` / `& 0xFFFF` as
  the dogfood proof that the new operators serve the friction (and to retire the stale
  `# no bitwise ops` comments).

## What is left to the builder

- Exact new token names (`TBitAnd/TBitOr/TBitXor/TShl/TShr/TBitNot` vs reusing
  `TRef`/`TBad` slots) and where the `&`-position test sits in the parser.
- The exact ARM shift encoding to verify against the GNU `as` oracle (`check_asm.py`):
  confirm `lsl.w r0, r1, r0` / `asr.w` assemble and that register-shift (not immediate)
  is emitted, since `n` is a runtime value.
- Whether `~` (unary) rides `TNot`'s existing unary path or gets its own token (it is
  currently undefined; the only unary ops today are `TMinus`/`TNot` logical).
- New `tests/kiln/*.kiln` pins for each operator (precedence and signedness, e.g.
  `(-8) >> 1` is `-4`, `~0` is `-1`) and their goldens; plus a retuned-`edit.kiln`
  stream-unchanged proof.
- **Emit-switch trap:** the NBin arm ends `else return emit_cc("ge")` (`emit.c:609`), so
  a new operator token that is not given its own arm silently emits a `ge` compare
  rather than a `notyet` refusal — the new dispatch must enumerate every bitwise token
  explicitly (or convert that terminal `else` to an explicit `TGe` test + `notyet`).
- **Retune signedness:** `k / 65536` → `k >> 16` is NOT behaviour-preserving in general
  (kiln divides toward zero; `asr` floors). It is safe at the cited `edit.kiln` sites
  only because the sysinfo-packed `(width, height)` halves are non-negative; the
  `check_edit --kiln` byte-equal gate is the proof for each retuned site.

## Gates (phase head)

`make` (bootstrap) · `check_kiln.py --pc` green (all prior cases byte-identical + new
bitwise/helper cases) · `check_edit.py --pc` 14 + 2 SKIP with the **edit stream
unchanged** (dogfood retune must not move a byte) · `check_edit.py --kiln` byte-equal ·
`make check` rc 0 (incl. the stale-`prelude_img` leg) · `check_ref.py different: 0` ·
`san_kiln.sh` 0 hits · `soup_kiln.py` fresh seed 0 hits · goldens audit
(`git diff <base>..HEAD -- tests/kiln/golden`) shows only the retuned programs' goldens,
none moved by emission of code that does not use the features · **`--selfhost` SEVEN
IDENTICAL** (always tripped) · `check_edit.py --board` FULL sweep green at the close-out.
