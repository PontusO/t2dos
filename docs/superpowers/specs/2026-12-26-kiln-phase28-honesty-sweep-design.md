# Kiln phase 28: the honesty sweep - nine compiler bugs refused, never shipped

Date: 2026-12-26. Branch: `kiln-28` from main `034c08a`.
Source: `Claude-review.md` (2026-12-24, first-pass bug hunt over `src/kiln`).
The controller re-ran all nine repros at `034c08a` before opening this
phase: eight reproduced exactly as written, the ninth (the `check.c` place
buffers) is proven by its cited declarations and its sibling site in
`parse.c` crashed with `*** buffer overflow detected ***` on the committed
compiler. The review file is committed with this spec as the phase input.

## What this phase is

Nine correctness bugs, none of them from phase 27 (that phase touched only
rule 19 in `emit.c` and the `optk` carve-out; these live in `lex.c`,
`parse.c`, `check.c` and the old `emit.c` paths `var_addr`/`edie`/labels).
The theme is honesty: a compiler may refuse, and must then say so, at the
right line, leaving no corpse; it may not silently swap values, silently
cut bytes, silently bind a call into a loop, or overrun its own buffers
doing any of that. On the PC the libc guards catch the worst; the board
self-hosts kiln with no guard at all, which is why this phase is worth
doing at all.

## GATE law (this is a correctness phase - there is no speed gate)

1. GOLDEN FREEZE. Every ACCEPTED program's emission is byte-identical:
   `check_kiln --pc` goldens, `--opt-asm` 17/199/24, `root/bin/editk.bin`
   `227f09f8`/37865, plain `libt2.a` `c90178bb`/2874. The fixes move error
   behavior only - refusals, messages, line numbers, file cleanup.
2. RE-PIN EXEMPTIONS are pre-registered and each needs a named reason:
   `tests/kiln/intmax.kiln` (its fourth line pins the sentinel, and law 1
   overturns that sentinel by design - see law 1's corpus note). Any other
   `## error:` case may only ride along if the SAME refusal is what the fix
   produces and the substring still matches; the ledger names every moved
   pin.
3. BOOTSTRAP. The kiln sources stay inside the committed cc's C subset;
   `root/bin/kiln.bin` is rebuilt by the committed cc and double-built byte
   identical. kiln.bin MOVES this phase (the compiler itself changes); the
   new face is restated (sha256 + size) and `--selfhost` re-baselines at it
   on the board at close-out (conduct ruling: board legs run automatically,
   one leg at a time).
4. `make check` green; `check_ref` 38/0; `check_basic --pc` 140 ASan clean;
   `bench_kiln --pc` digests equal (emission did not move); `check_edit --pc` 14.
5. THE ASAN LEG (new for this phase): the crash repros of law 5 run under
   an ASan build of kiln and come back clean with a normal refusal message.

## The laws (one per bug)

Law 1 - NUMBER HONESTY (`lex.c`). A decimal literal past INT_MAX is
refused: `number does not fit an int` (the substring keeps
`err_bigarr.kiln`'s `## error: does not fit` matching). The export is a
saturated flag set by the lexer and read by the parser, not the sentinel.
THE INT_MIN EXCEPTION: the literal `2147483648` is accepted and carries the
value `-2147483648` (documented in the lexer comment): it is the idiom for
INT_MIN (`-2147483648`), and it is exactly what folding produces today for
`1073741824 * 2` - which `appendint.kiln` pins. Corpus: a scan over every
kiln and test source found bare literals past INT_MAX only in the
`intmax.kiln` sentinel line and in comments; `intmax.kiln` re-pins per
exemption 2, and its sentinel line moves to a new refusal fixture
`err_bignum.kiln`. The old comment's pool-bound rationale is honored even
harder: a refused count cannot reach the pool at all.

Law 2 - INTERNAL NAMES ARE THE COMPILER'S (`parse.c`). A function name
(defined or `extern`) matching `kL` + digits exactly, or `kargc`, or
`kargv`, is refused: `fn name collides with a compiler label`. This closes
the `extern fn kL1()` case that linked clean and bound the call into a
loop, and the defined-name case that died in `as` on a deleted temp file.
The internal labels do NOT move (renaming them would move every golden and
re-baseline every face; refusing three name shapes is byte-neutral).

Law 3 - BUILTINS ARE NOT YOUR FNS (`parse.c`). Function names pass
`reserved()` at `parse_program`, the same gate lets, params, statics,
consts, structs and fields already pass; same message family (`cannot use
a builtin or prelude word as a name`). Today a `fn exit` is accepted and
never called; after, it is refused.

Law 4 - STRINGS ARE NOT CUT (`lex.c`). A literal longer than `STRMAX - 1`
is refused: `string literal too long`. No clamp.

Law 5 - NO BUFFER SEES MORE THAN IT HOLDS (`parse.c`, `check.c`). Audit
every `sprintf` destination that receives name-valued input; size it
`(names) * NAMEMAX + slack` or cut names when formatting. At minimum the
cited spots: `parse.c` `cm` (two names in `NAMEMAX + 80` today), the
`check.c` place-key and message buffers `pk`/`fk`/`w3`/`m` (a three-part
place `o.a.b` reaches ~767 bytes into 576- and 320-byte buffers - the file
own comment spells `o.g.b` into the 320 one). The review two repros (long
fn + long return type; triple-250 move) must print their real messages
under ASan, exit 1, hit nothing.

Law 6 - FOLDING WRAPS LIKE THE MACHINE (`parse.c`). `fold_mul` catches
`left == INT_MIN` with `right == -1` before the host `/` and `%` and gives
what the runtime gives: `/` INT_MIN, `%` 0. No SIGFPE, no message (the
runtime would not give one either).

Law 7 - ERRORS NAME THEIR OWN LINE (`parse.c`). `NLet`, `NBreak`,
`NContinue` save `tkline` at statement start and stamp it on the node,
instead of inheriting the line of the token after the semicolon. Pure
diagnostics: no emission moves.

Law 8 - FRAME REACH IS A KILN REFUSAL (`emit.c`). A local slot whose
`4 * (off + 1)` passes what `subw` reaches (4095) is refused by kiln with
`too many locals in one function` naming the limit, before emission, the
way the other table limits (`32` lengths, `64` regions) already refuse.
Today such a program fails inside `as` on a temp file that is already
deleted. No accepted program moves (they were failing before).

Law 9 - A FAILURE LEAVES NOTHING BEHIND (`emit.c`, `main.c`). `edie()` and
the `oflush`/`oput` write-error paths stop calling `exit(1)` from inside
the emitter: they write the message (with the source file name, plus the
line where one is reachable), set the error, and return so `main` runs its
existing `cleanup()`/`unlink` path. No `root/tmp/kiln*.s` corpse, and no
half-written `.s` left at the `-S` output path for a later `make` to call
up to date. The checker grows one assertion: an `## error:` case that
takes `-S` must find no file at the output path.

## Non-goals

No emission changes of any kind; no renaming of internal labels; no new
language features; no `-O` rule changes; no cc, assembler, linker or
kernel changes; no speed claims. Completeness is not claimed either way -
this is a fix wave for nine found bugs, not a promise that none remain.

## Tasks

1. Lexer honesty: laws 1 + 4 (+ `intmax` re-pin, `err_bignum`, `err_strlong`).
2. Name refusals: laws 2 + 3 (`err_fnlabel`, `err_fnbuiltin`).
3. Crash cures: laws 5 + 6 (`err_longname` with `## exit 1`, `constintmin`
   pinning the wrapped values, the ASan leg).
4. Errors and residue: laws 7 + 8 + 9 (`letline`/`breakline` line pins,
   `err_farslots`, `err_arrlengths` + the checker no-output-file assertion).
5. Close-out: records, `HANDOVER` `0an.`, ladder line, kiln.bin face
   restatement + double build, board leg `--selfhost` re-baseline at the
   new face (controller, one leg), receipts, review clean.

TDD throughout: every refusal gets a fixture pinned with its exact message
before the fix lands (RED: the buggy behavior passes today, the fixture
fails). Byte-neutrality is proven by the goldens staying put, not asserted.
