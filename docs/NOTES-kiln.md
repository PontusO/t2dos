# Kiln notes

Goal: a second language for T2DOS, machine-close and memory-safe (regions,
move semantics), self-hosting like `cc`. Spec:
`docs/superpowers/specs/2026-11-30-kiln-language-design.md`. Phase 1 plan:
`docs/superpowers/plans/2026-11-30-kiln-skeleton.md`.

## Phase map (spec section 8)

1. Skeleton (this branch, done): scalar Kiln to `.bin` through `as`/`ld`.
2. Memory: `Buf`, arrays, borrows, `region`, escape check.
3. Structs, move semantics, use-after-move errors.
4. Prelude in Kiln, `argc`/`arg` and `spawn` contracts, the editor port.
   Do not forget `Makefile.board` when the board builds kiln: the
   `check_make` plan-board fixture and its tool list must gain kiln
   (pattern: the cc split commit, Makefile comment).

## Current state (Phase 1 complete)

- `src/kiln/`: kiln.h + state/lex/parse/check/emit/main, written in the
  committed-cc subset; `make` builds `build/host/kiln` (gcc) and
  `root/bin/kiln.bin` (committed cc, the bootstrap proof).
- Language today: `fn` with `int` params, `let`, assignment as an
  expression, the operator ladder with C precedence (left-assoc verified),
  `if`/`else`, `while`, `break`, `continue`, string literals with `\n \t \r
  \0 \\ \" \xNN` escapes carried as raw bytes into `.Ldata`, `len` folded at
  parse, `lit[i]`, builtins `write exit putchar getchar kbhit conctl millis
  sleep` with per-argument contracts (`i`, `S`).
- Gates: `python3 tools/check_kiln.py --pc` (22 cases: programs run under
  `host_linux`/qemu, `## error:` cases assert stderr and that `-S` fails too,
  golden `.s` files in `tests/kiln/golden/` (`--bless` to move them),
  byte-identical `root/bin/kiln.bin` rebuild (checked 2026-12-02, see branch
  ledger).
- Emission copies `cc`'s shapes exactly (syscall `blx r8` block, frame
  slots `r7-4*(i+1)`, params `r7+8+4*(n-1-i)`, `sdiv`/`mls`, `cmp/ite`);
  nothing was invented, `cc -S` was the oracle.

## Ruled (do not re-litigate)

- No `static` anywhere in src/kiln (bootstrap); the arena is one
  `malloc(1<<20)` in `amalloc_init` (a static array would ride in every
  kiln.bin data image).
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
