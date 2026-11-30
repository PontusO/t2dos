# Kiln notes

Goal: a second language for T2DOS, machine-close and memory-safe (regions,
move semantics), self-hosting like `cc`. Spec:
`docs/superpowers/specs/2026-11-30-kiln-language-design.md`. Phase 1 plan:
`docs/superpowers/plans/2026-11-30-kiln-skeleton.md`.

## Phase map (spec section 8)

1. Skeleton (done, reviewed): scalar Kiln to `.bin` through `as`/`ld`.
2. Memory (tasks 1-4 complete, plan `2026-11-30-kiln-memory.md`): `Buf`,
   arrays, borrows, `region`, escape check, borrow parameters and the
   error catalogue. Phase 2 awaits its whole-phase review; the phase map's
   remaining work (moves, structs, the prelude) is phases 3-4.
3. Structs, move semantics, use-after-move errors.
4. Prelude in Kiln, `argc`/`arg` and `spawn` contracts, the editor port.
   Do not forget `Makefile.board` when the board builds kiln: the
   `check_make` plan-board fixture and its tool list must gain kiln
   (pattern: the cc split commit, Makefile comment).

## Current state (Phase 2 tasks 1-3 complete)

- Memory is in: `region name { }` blocks (cursor marks in frame slots,
  restored on exit and on every `break`/`continue`/`return` that leaves one),
  a 1 MiB pool `malloc`'d once in `main`'s emitted prologue (exhaustion
  prints `kiln: out of memory` and exits 1), file-scope statics (`int`,
  `byte`, `buf`) living in `.Ldata` past the two runtime words, fixed arrays
  `let a = [byte; n] in r;` / `[int; n] in r` allocated 8-aligned from the
  region, runtime bounds traps (`kiln: index out of bounds: %d (length %d)`),
  `Buf` (`let b = buf in r;`, cap 256 growing by copy, `push b, v;`,
  `clear b;`, `len b`, `b[i]` bounded by `len`), static bufs (1024-byte
  blocks, one buffer shared by name across functions) and borrows
  (`&x` / `&mut x`: a call argument, never a value; contracts `i`/`S`/`B`/`M`
  on `write open close read seek`). The escape rule is nesting depth: a
  compound value cannot be stored, returned, or passed by value.
- Borrow parameters: `fn count(&b)` and `fn shout(&mut b, int c)`. A
  borrowing parameter borrows a **Buf** (v1): the caller pushes the header,
  so `len b`, `b[i]` (bounded by the live length), `push b, v` and a
  re-borrow all work in the callee. An array borrow stays at the syscall
  boundary, where the length is an explicit argument: an array's length
  cannot travel yet. `&` is read-only inside the callee (store, `push` and
  `clear` say so); a `&mut` parameter wants a `&mut` argument and a `&`
  parameter takes either, the same pair of rules as the `B`/`M` contracts.
- The phase 2 error catalogue, one message per rule: moves refused with the
  phase 3 promise, borrow outside an argument list, borrow of a non-compound,
  borrow parameter misuse (value given, `&` where `&mut` is wanted, an array
  offered), `cannot return`, in-region naming a region that is not the
  innermost one, and the runtime traps (bounds with index and length, pool
  exhaustion).
- New builtins: `open:32:Si close:33:i read:34:iMi seek:36:iii`; `write`
  is `iBi` (its second argument takes a literal, an array or a buf).
- `tests/kiln/file.kiln` is the phase milestone: create, fill, read back,
  uppercase, write back, re-read into a `Buf` byte by byte, echo.

- `src/kiln/`: kiln.h + state/lex/parse/check/emit/main, written in the
  committed-cc subset; `make` builds `build/host/kiln` (gcc) and
  `root/bin/kiln.bin` (committed cc, the bootstrap proof).
- Language today (phase 1 plus the above): `fn` with `int` params, `let`,
  assignment as an expression, the operator ladder with C precedence
  (left-assoc verified), `if`/`else`, `while`, `break`, `continue`, string
  literals with `\n \t \r \0 \\ \" \xNN` escapes carried as raw bytes into
  `.Ldata`, `len` folded at parse, `lit[i]`, builtins `write exit putchar
  getchar kbhit conctl millis sleep` with per-argument contracts.
- Gates: `python3 tools/check_kiln.py --pc` (36 cases: programs run under
  `host_linux`/qemu, `## error:` cases assert stderr and that `-S` fails too,
  golden `.s` files in `tests/kiln/golden/` (`--bless` to move them),
  byte-identical `root/bin/kiln.bin` rebuild (checked 2026-12-02, see the
  phase ledger `.superpowers/sdd/2026-11-30-kiln-memory/progress.md`).
- Emission copies `cc`'s shapes exactly (syscall `blx r8` block, frame
  slots `r7-4*(i+1)`, params `r7+8+4*(n-1-i)`, `sdiv`/`mls`, `cmp/ite`);
  nothing was invented, `cc -S` was the oracle.

## Ruled (do not re-litigate)

- No `static` anywhere in src/kiln (bootstrap); the arena is one
  `malloc(1<<20)` in `amalloc_init` (a static array would ride in every
  kiln.bin data image).
- The committed cc gives a type only to the first name of a comma-chained
  pointer declaration (`struct Node *a, *b;` leaves `b` an int): kiln.h
  structs and the kiln sources declare one pointer per line, and no triple
  `->` chains. `push` and `clear` join `len` as prelude words no program may
  use as a name.
- `## expect:` case headers double as kiln comments because `#` starts a
  comment.
- `len` lexes as an identifier and is read as a prefix in `parse_primary`;
  `len` is therefore not a usable program name until the prelude phase.

## Settled / next step

- The final branch review's minors ride into phase 2 (full list in the branch
  ledger): silent `STRMAX`/`NAMEMAX` truncation, `\x` with fewer than two
  digits, `var_addr`'s imm12 past ~1024 slots, `main` arity/`->` type
  unchecked, div-by-zero unpinned, no `lit[i]` bounds check, duplicate
  literals not deduped.
- Phase 2 starts from the spec's syscall-boundary section (borrow vs the S
  contract, `Buf`, `region`, escape rule); its own plan, as agreed.
