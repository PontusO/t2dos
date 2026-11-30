# Kiln: a memory-safe systems language for T2DOS

Date: 2026-11-30
Status: Approved (owner, 2026-11-30)
Milestone program: a text editor with the same look and feel as `edit`

## 1. Intent and why

T2DOS wants a second language: a machine-close language that carries the
lessons learned since C. The user's framing: "a new language that we develop
that should run on the RP2350, but with the accumulated knowledge since C was
invented." Not Rust, and not a Rust-inspired subset: the language is ours,
built to run on the board as a first-class citizen.

What "since C" means concretely here, as the language's promises:

- No manual free and no GC: memory lives in lexically scoped regions backed
  by arenas. "Freed" is not a state a value can be in.
- No dangling: the compiler rejects, at compile time, any program where a
  value could outlive the memory it points into (escape check).
- No silent copies of owning values: assignment moves ownership, using a
  moved value is an error (move semantics).
- No null, no pointer arithmetic, no UB from raw addresses: addresses exist
  only inside borrows and at the syscall boundary.
- Error messages that name the value and the line that moved or allocated
  it, not just "type error".

The first real program, and the acceptance test for the language: a rewrite
of `src/userland/edit.c` (415 lines) in Kiln, with the same keys, screen
layout, status line and behavior (`edit file`, `^O` save, `^X` quit, `^F`
find, `^B/^K/^C/^U` mark/cut/copy/paste, `^R` run .bas, resize handling).

## 2. Goals, non-goals, anti-goals

Goals (v1):

1. `kiln` compiles `.kiln` source to `.s` assembly, feeding the existing
   `as`/`ld` chain. Kiln programs are ordinary `.bin` files. No kernel,
   loader or ABI changes.
2. `kiln` is written in the committed-cc subset and self-hosts: `kiln.bin`
   on the board rebuilds itself byte-identically (the `--selfhost` gate).
3. The safety core (regions, escape check, move check) is enforced by the
   compiler, not by convention.
4. The Kiln editor reaches feature parity with `edit` and runs on the
   Challenger board.

Non-goals (v1), deliberately cut to fit the machine and the team:

- No effect system (`raises IO`). On a single-tasking OS where every tool
  touches the console, its signal is near zero and HM inference is the most
  expensive pass in the TDD. A later `pure` attribute can return to this.
- No self-compilation in Kiln. v1's compiler is written in C; rewriting the
  compiler in its own language is a separate, later phase.
- No floats, no LSP, no package manager, no LLVM, no C backend, no
  interop with C object files (there is no libc to interop with; every tool
  is a separate `.bin` behind the syscall ABI anyway).
- No user destructors / drop glue. Move tracking is in; auto-close of
  handles is a stretch goal at best (file handles stay plain ints, like in
  C today).
- No separate compilation: one `.kiln` file per program, no includes, no
  imports, no preprocessor.

Anti-goals: a language that only compiles toy programs; a compiler that
cannot rebuild itself on the board; a safety story that is documentation
rather than compile errors.

## 3. Constraints

- Compiler language: the bootstrap subset (what the committed `cc`
  compiles): no floats, unsigned, short, static, const, do-while, goto,
  function pointers, initializers, `sizeof expr`, struct assignment. All
  functions return `int`. Sources: `src/kiln/*.c`, `src/kiln/kiln.h`
  following the `basic`/`cc` split pattern (shared types and `extern`
  globals in the header).
- Runtime budget: the compiled compiler must fit the board's reality
  (target < 400 KB `kiln.bin`, AST in an arena allocated with `SYS_malloc`,
  which already lands in PSRAM). `cc.bin` is ~226 KB single-TU as a scale
  reference.
- Emission dialect: the existing `as` syntax and the existing ABI exactly:
  args pushed on the stack, syscalls through `blx r8`, same `.bin` layout,
  same bootstrap block as `cc` output. Programs cannot tell which compiler
  built them.
- Plain output must be deterministic; a second gate (below) pins it.
- Writing style, board safety, git rules: per `CLAUDE.md` / `HANDOVER.md`.

## 4. Approaches considered

Backend:

- Source-to-C99 (the TDD's Phase 1): inherits `cc`'s codegen limits and bug
  history, and the C subset constrains Kiln's data model. Rejected by the
  owner: Kiln should have the potential to emit better code than `cc`, and
  a small language has a small codegen surface.
- Direct `.s` emission into the existing `as`/`ld` (chosen): keeps the
  whole verified toolchain below it (assembler, linker, `-O` stays a
  non-goal since Kiln will emit decent code by construction), keeps the
  bootstrap chain identical to every other tool: committed `cc` builds
  `kiln.c`, `kiln.bin` rebuilds itself byte-identically.

Compiler architecture:

- Single-pass like `cc` (A): cheap, but escape and move checks need to see
  assignments and scopes as structure; the text is gone by then.
- Two passes on a whole-file AST (B, chosen): parse into an AST in an
  arena, a checking walk (types, regions, escapes, moves), an emitting
  walk. No MIR and no dataflow: regions are lexical by construction, so the
  AST shows everything the checks need. `basic` proves two-phase fits the
  board.
- Full HIR/MIR pipeline (C): PC-scale; every pass is a budget line in
  `kiln.bin`. Rejected.

## 5. The language (v1 surface)

The sketches below fix the shape; final spelling (keywords, operators,
precedence) is the builder's call, and changes stay inside the compiler.

Types:

- Copyable scalars: `int` (32-bit signed), `byte`. No unsigned types (this
  is a 3 GB machine). Comparisons and division signed, like today's C.
- Owned compounds, move-only: `Buf` (growable byte buffer) and structs
  with named fields. These live in regions and are held by named variables
  or statics.
- Containers are scalar-only in v1: fixed arrays `[T; N]` and struct fields
  hold copyable scalars (`int`, `byte`) only. Moving owned compounds into
  and out of array elements or fields (`a[i] = b`, `s.f = b`) is a v1
  limitation and stays out; it would need place-sensitive move analysis,
  not a name table. The milestone fits this: `edit.c` is a single byte gap
  buffer plus integer offsets, no array of buffers anywhere.
- `clone(region)` deep-copies an owned compound into a named region and
  returns a new owned value. The clipboard is a `clone`; silent copies stay
  impossible.
- Borrows: `&b` (read-only) and `&mut b`. A borrow is a (pointer, len) pair
  valid only inside the borrowing expression nest; it cannot be stored
  anywhere that outlives the borrow. Syscalls take borrows; the compiler
  passes the address. No other way to obtain an address exists.
- String literals are immutable byte arrays with program-wide lifetime;
  `s[i]` and `len s` read them.

Memory:

```kiln
fn demo() {
    region job {
        let buf = buf in job          # growable byte buffer
        read_into(&mut buf, 0)        # fill it
        show(&buf)                    # borrow: valid, job encloses the call
    }                                 # job's memory is released in one go
}
```

Escape rule (the one invariant the checker enforces): a value may be stored
only where the storage's lifetime is inside the value's region. In
practice: never return a borrow or owned compound out of the function that
owns its region, never store one into a global or into a struct living in a
longer region. All regions are lexical, so the check is a nesting-depth
comparison on assignments, calls and returns, not dataflow.

Move rule: assignment and function-call arguments *move* owned compounds
(the caller gives the value up); scalars copy. Using a moved name is an
error that names both the moved value and the line it moved to. Borrowed
parameters (`&T`) do not move. Reassigning a moved name re-owns it.

Functions: typed parameters with `&`/`&mut` where they borrow; return types
`int`, `byte`, or nothing. Owned compounds are not returned across region
boundaries; the escape rule forbids exactly what would dangle, so functions
communicate through scalars, borrows, and buffers passed `&mut`.

Programs:

```kiln
fn main() -> int {
    region app {
        let ed = Editor in app        # scalar editor state (offsets, sizes, flags)
        run(&mut ed)                  # the gap buffer is a top-level Buf
    }
    0
}
```

Statics: top-level mutable storage with program-wide lifetime (this is how
the editor keeps its state alive across the event loop): scalars, structs
of scalars, and top-level `Buf`s, the last of these living in the program
region; statics may not hold borrows of shorter-lived regions (escape
rule).

The syscall boundary (decided, owner-approved; this is where the
address-free rule meets a real kernel):

- Builtin table: `sys.h`'s numbering as `cc` reads it (`read`, `write`,
  `open`, `getchar`, `kbhit`, `conctl`, `stat`, ...), minus `malloc`/`free`:
  regions own all allocation, and a raw address has nowhere to live in the
  type system. (The kernel keeps the syscalls; C programs keep using them.)
- Command lines: `main` takes no parameters. `argc()` and `arg(i) -> string`
  read the loader's argv; the compiler synthesizes startup glue copying it
  into program-region storage. `spawn`/`exec` take an array of string
  borrows as their args parameter and the compiler builds the real argv
  array at the call site. No address type appears in user code.
- NUL strings: string literals carry a trailing NUL in storage; a borrow of
  a literal is a (ptr, len) pair with a known terminator. `Buf` is never
  implicitly NUL-terminated. Each builtin table entry annotates its
  arguments' contract (raw address / NUL string / ptr+len); passing a `Buf`
  where a NUL string is expected requires an explicit `to_cstr` clone into
  the caller's region. The prelude's `open`/`stat`-style helpers sit on the
  checked side of that contract.
- Std layer: `std.io`-style helpers (`print`, `read_file`, `write_file`,
  `to_cstr`) are written in Kiln itself, in a single prelude file. The
  prelude is embedded into `kiln.bin` at build time (generated C array from
  `src/kiln/prelude.kiln`, Makefile rule), not read from disk: hermetic for
  the golden-`.s` and `--selfhost` gates, nothing to install on the board,
  versioned with the compiler by construction. Prelude errors report with a
  `prelude:` line prefix. Uncalled prelude functions are dropped by a
  reachability walk before emission, so they cost no program bytes.

Errors: the product rule from the TDD holds. Not "type error" but: "`buf`
was allocated in region `job` (line 12); storing it here outlives `job`
(closes at line 18)".

## 6. The compiler

Pipeline: lex -> parse (AST into arena) -> check -> emit `.s` -> run
`as` + `ld` (same driver behavior as `cc`: `kiln -o out.bin in.kiln`, and
`kiln -S` to dump the assembly for review before it ever runs on a board).

Passes and what they enforce:

1. Parse: full file to AST. Every AST node carries its line; every
   allocation site, assignment and move records the node id so errors can
   cite the exact earlier line.
2. Resolve/check: names, types, region membership, escape rule (lifetime
   vs storage nesting), move rule (per-function owned-name table, checked
   at each use/assign/arg-pass), builtin table argument contracts (raw
   address / NUL string / ptr+len) and the special forms for
   `spawn`/`exec` argv and `argc`/`arg`. This pass owns the whole safety
   story; anything it rejects never reaches codegen.
3. Emit: AST to `.s` in the existing dialect, after a reachability walk
   drops uncalled prelude functions. Startup glue for `argc`/`arg` and
   synthesized argv arrays at `spawn`/`exec` calls are emitted here. v1
   codegen targets correct and readable; simple strength reductions
   (constant args, direct push forms) are in, a real register allocator is
   not. The headroom to beat `cc` comes from the language: no aliasing
   surprises, region base in a fixed register, borrows make bounds cheap.

File layout (mirrors `cc`/`basic`): `src/kiln/kiln.h` (types, AST node
structs, `extern` globals), `state.c` (globals, arena, readfile), `lex.c`,
`parse.c`, `check.c`, `emit.c`, `main.c` (driver, builtin table, prelude).
Bootstrap: built by the committed `cc`; must stay inside the subset.

## 7. Testing and gates

- `tools/check_kiln.py --pc`: compile every `tests/kiln/*.kiln`, run it
  under `host_linux`/qemu, compare output; negative cases assert the
  expected error text (at minimum: escape, use-after-move, type).
- Golden assembly: a small set of `.kiln` sources with committed expected
  `.s`; this pins deterministic plain output (our version of the
  `check_ref` gate, since no pre-Kiln reference compiler exists). Once
  `kiln.bin` self-hosts, it becomes the pinned reference for future
  `check_ref`-style runs.
- `tools/check_kiln.py --board`: build and run the editor legs and a
  buffer-heavy leg on the board (with the usual ask-first rule).
- `--selfhost`: the board's `kiln.bin` rebuilds `kiln` byte-identically,
  added to `check_toolchain.py --selfhost` once it exists.
- Editor acceptance: key-by-key parity list against `edit.c` (every key in
  the header comment), plus a manual session on the Challenger board.

## 8. Roadmap (phases, each gated by the checks above)

1. Skeleton: lexer, parser, scalar checker, emitter. Kiln `hello` via
   `write`; golden `.s` files committed. Runs under `host_linux`.
2. Memory: `Buf`, arrays, borrows, `region`, escape check. Milestone: a
   Kiln program that reads a file into a region buffer, transforms it,
   writes it back.
3. Structs + move semantics + use-after-move errors. Milestone: a
   multi-struct program that the checker rejects on double use.
4. Prelude in Kiln, syscalls used directly, editor port. Milestone:
   key-for-key parity with `edit` on the board, then `--selfhost` with
   `kiln` in the toolchain set.

## 9. Risks

- Escape checker unsound or too strict: conservative reject on anything
  ambiguous in v1 (better a false refusal than a dangling pointer); relax
  with evidence.
- Editor parity gaps: the parity list is the definition of done; anything
  the language cannot express is a language bug, fixed in the language.
- Compiler RAM/size: arena per file; measure at phase 1, the 400 KB target
  is a tripwire, not a promise.
- Bootstrap drift: every commit builds `src/kiln` with the committed `cc`
  (plus `make ref` style checks as for cc).

## 10. Left to the builder

Final concrete syntax and keywords; AST node encoding and arena sizing;
checker pass order and internal representations; emitter instruction
choices beyond the ABI contract; the prelude's exact contents; `Makefile` /
`Makefile.board` wiring details (pattern: follow the `cc` split commit);
the checker script's case-file format (pattern: `check_make.py`).
