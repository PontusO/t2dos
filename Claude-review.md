# Kiln compiler: first review

Date: 2026-12-24
Branch: `kiln-27` at `b811487`
Scope: `src/kiln` (lexer, parser, checker, emitter)

This is a first pass looking for correctness bugs. It found nine. No code was
changed. Each failure case below was reproduced by the review run with
`build/host/kiln` (and under qemu where the built program was run). They have
not been re-run a second time since, so re-check a case before fixing it.

## Summary

| # | Where | What goes wrong | Kind |
|---|---|---|---|
| 1 | `src/kiln/lex.c:99` | Number literal over INT_MAX quietly becomes 200000000 | wrong output, no error |
| 2 | `src/kiln/emit.c:3240` | User fn name can collide with the compiler's own labels | wrong output, no error |
| 3 | `src/kiln/parse.c:1049` | Fn named like a builtin is accepted but never called | wrong output, no error |
| 4 | `src/kiln/lex.c:152` | String literal over 4095 bytes is cut with no error | wrong output, no error |
| 5 | `src/kiln/parse.c:1005`, `src/kiln/check.c` | Long identifiers overflow stack buffers | compiler crash, memory corruption |
| 6 | `src/kiln/parse.c:298` | Const INT_MIN / -1 kills the PC compiler with SIGFPE | compiler crash |
| 7 | `src/kiln/parse.c:804` | Errors on `let`, `break`, `continue` name the wrong line | misleading error |
| 8 | `src/kiln/emit.c:311` | More than about 1023 local slots fails in `as`, not kiln | misleading error |
| 9 | `src/kiln/emit.c:2831` | Table-overflow exits leave files behind | leftover files |

Suggested order: 5 first (the only one that can corrupt memory on the board),
then 1 to 4 (they build wrong programs without any message), then 6 to 9.

## Wrong output with no error

### 1. Big number literals quietly become 200000000

`src/kiln/lex.c:99`

The lexer sets a local `sat` flag when the digits pass INT_MAX and swaps in a
sentinel value, but nothing outside `lex()` ever sees the flag. The parser and
checker treat the result as a normal literal.

Failure case: `let x = 4294967295; put_int(x);` builds cleanly and prints
200000000. `2147483648` and `99999999999` do the same.

Fix: export the flag (or a dedicated token state) and have the parser report
an error such as "number does not fit an int".

### 2. A user fn name can collide with the compiler's own labels

`src/kiln/emit.c:3240`

A user function name goes into the assembly as a bare symbol, in the same name
space as the compiler's own `kL<n>` labels (and `kargc` / `kargv`). A call to
an `extern fn kL1()` is emitted as `bl kL1` and binds to the compiler's local
label inside some other function. The file even gets `.global kL1`.

Failure case: `extern fn kL1() -> int;` plus a main with one loop that calls
`kL1()` compiles and links with rc 0. The call then jumps into the middle of
the loop code and the program dies (prints "calling", never "back", exit 255).
A defined `fn kL1()` fails in `as` instead, with "symbol 'kL1' already
defined", pointing at a temp `.s` that is already deleted.

Fix: refuse fn names that match the internal label pattern in `parse_program`,
or give internal labels a spelling no kiln name can have (for example a `.L`
prefix).

### 3. A fn named like a builtin is accepted but never called

`src/kiln/parse.c:1049`

A function defined with a builtin's name (`exit`, `write`, `open`, `read`,
...) is accepted, but every call to it goes to the builtin, so the user's body
never runs. `parse_program` only checks `fn_find` and `stat_find` for a fn
name. `check_program` refuses builtin names for `extern` fns only (its own
comment says the call path answers builtins first).

Failure case:

```
fn exit(int n) -> int { print("mine\n"); return n; }
```

with `exit(3); print("after\n");` in main compiles with no message. The
program ends with exit code 3 and prints nothing.

Fix: call `reserved(name)` on the fn name in `parse_program`, the same as for
lets, params, statics and consts.

### 4. String literals over 4095 bytes are cut with no error

`src/kiln/lex.c:152`

The lexer keeps counting `n` but only stores below `STRMAX - 1`, then clamps
`n` and returns a normal `TStr`.

Failure case: `len` of a 5000-byte literal prints 4095, and `print` of a
5000-byte literal writes only 4095 bytes. The build gives no warning.

Fix: return an error ("string literal too long") when `n > STRMAX - 1` instead
of clamping.

## Compiler crashes

### 5. Long identifiers overflow fixed stack buffers

`src/kiln/parse.c:1005`, and `src/kiln/check.c` near lines 2206 to 2210 and 3453

Names can be up to 255 bytes, but the buffers that error messages are built in
are too small for the number of names they take:

  - `cm[NAMEMAX + 80]` in `parse_ret` takes the fn name plus the type name.
  - In `check.c`, the place-key and message buffers (`pk[2 * NAMEMAX + 64]`,
    `fk`, `w3`, `m`) take a three-part place like `o.a.b`.

Failure cases:

  - A fn with a 250-byte name returning `&B<249 a's>` aborts with "buffer
    overflow detected".
  - A program whose root, field and nested field names are each 250 bytes and
    that moves `o.a.b` twice aborts with "stack smashing detected" instead of
    printing the move error.

On the PC the libc guard catches it. On the board there is no such guard, so
the stack is silently overwritten.

Fix: size each buffer for the number of names it can hold, or cut the names
when formatting.

### 6. SIGFPE on a const that divides INT_MIN by -1

`src/kiln/parse.c:298`

`fold_mul` guards only `right == 0` before the host `/` and `%`.

Failure case: `const A = (0 - 2147483647 - 1) / (0 - 1);` makes
`build/host/kiln` die with SIGFPE (rc 136) and no error line.

Fix: also catch `left == INT_MIN && right == -1`, and either report an error
or give the wrapped result the runtime gives (-2147483648 for `/`, 0 for `%`).

## Bad or misleading errors

### 7. Errors on `let`, `break` and `continue` name the wrong line

`src/kiln/parse.c:804` (also 830 and 831)

The `NLet` node is made with `nnew()` after `expect(TSemi)` has already read
the next token, and `nnew` stamps `tkline`. So the node gets the line of the
token after the `;`. The same happens for `break` and `continue`.

Failure case: `let a = [int; 4];` on line 2, followed by three blank lines and
`return 0;` on line 6, reports `r1.kiln:6: an array wants 'in' with a region`.
A lone `break;` on line 2 reports `break outside loop` at line 3.

Fix: save `tkline` at the start of the statement and set `nd->line` from it.

### 8. More than about 1023 local slots fails in `as`, not kiln

`src/kiln/emit.c:311`

`var_addr` emits `subw rD, r7, #4*(off+1)` with no range check, and `subw`
only reaches 4095. Lets, region marks and cursor slots all count as slots.

Failure case: a main with 1100 `let vN = N;` lines fails with
`root/tmp/kiln54360_1.s1.s:5695: error: immediate out of range` (the line is
`subw r0, r7, #4096`), in a temp file that is removed before the user can look
at it.

Fix: use the far shape that `r9_addr` already has (load the immediate, then
subtract) past 4095, or refuse the function with a kiln error naming the limit.

### 9. Table-overflow exits leave files behind

`src/kiln/emit.c:2831`

When the emitter runs out of one of its tables, `edie()` (too many nested
regions or loops, more than 32 distinct array lengths or borrow targets in one
function) calls `exit(1)` with no `cleanup()` and no unlink. The write-error
exits in `oflush` / `oput` do the same.

Failure case: a function with 40 arrays of 40 different lengths.

  - `kiln -o x.bin y1.kiln` prints "too many distinct array lengths in one
    function" and leaves `root/tmp/kiln11381_1.y1.s` behind.
  - `kiln -S -o y1.s y1.kiln` leaves a half-written 16 KB `y1.s` at the output
    path, which a later `make` sees as an up-to-date target.

Fix: have these paths set an error and return so main's `unlink` and
`cleanup()` run, and give the message the source name and line.

## What this review did not cover

  - It looked for bugs only. No cleanup, style or speed suggestions.
  - It is a first pass. It makes no claim that these nine are the only bugs in
    `src/kiln`.
  - The `-O` rules (including phase 27's rule 19) were not checked against the
    board, and no board legs were run.
