# Kiln Phase 2 (memory) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give Kiln its memory story — `region` blocks, `Buf`, fixed arrays, statics, transient borrows at the syscall/function boundary, and the checks that make dangling impossible — ending with the milestone: a file read into a region buffer, uppercased, written back, verified.

**Architecture:** The Phase 1 pipeline (lex -> parse -> check -> emit `.s` -> `as`/`ld`) is unchanged. The check pass grows the safety story: every name learns a kind and a region depth, every stored expression is compared against its destination, borrows exist only as call arguments. Runtime: one bump arena per program (a `malloc`'d pool, invisible to user code), region entry records the cursor, region exit restores it; `Buf` is `{len, cap, data}` allocated in a region, grown by copy.

**Tech Stack:** C written in the committed-`cc` bootstrap subset; emitted Thumb assembly for the repo's own `as`/`ld`; tests via `tools/check_kiln.py --pc` under `qemu-arm`/`host_linux`.

**Spec:** `docs/superpowers/specs/2026-11-30-kiln-phase2-memory-design.md` (delta) on top of `docs/superpowers/specs/2026-11-30-kiln-language-design.md`. Where the delta doc's error-case wording and this plan differ, this plan is exact.

## Global Constraints

- `src/kiln/*.c` stay inside the committed-`cc` subset: plain globals only (no `static`, no initializers except file-scope strings), every function returns `int` or `char *`, no `const`/`unsigned`/`float`/`goto`/`do-while`/function pointers/struct assignment. `make` building `root/bin/kiln.bin` with `src/compiler/cc` is the proof, every commit.
- No `static`-typed Kiln *keyword*: Kiln statics are file-scope declarations (owner ruling R1 covers the compiler source; the language avoids the word too).
- Emission keeps copying `src/compiler/cc`'s shapes (`push {r7, lr}`, `r7` frame, `r9` data base, syscalls as `movs r0/#num, movs r1/#argc, blx r8` with args pushed left to right, caller pops). No absolute addresses: data is `r9`-relative, text is `bl` by symbol.
- Without `-O`, `root/bin/kiln.bin` must rebuild byte-identically, and `kiln -S` output stays deterministic (goldens prove both).
- Every `## error:` case must fail `kiln` AND `kiln -S` and write no output file (the checker enforces this since the Phase 1 fix pass).
- Runtime words of every emitted program live at fixed `.Ldata` offsets: `+0` bump cursor, `+4` pool end; user data (literals, statics) starts at `+8`.
- The pool is `POOL = 1 << 20` bytes, one `malloc` in `main`'s emitted prologue; exhaustion prints `kiln: out of memory\n` (static message in `.Ldata`) and exits 1.
- Bounds violations print `kiln: index out of bounds: <i> (length <n>)\n` to stdout via `SYS_printf` (72) and exit 1. `lit[i]` stays unchecked.
- `docs/NOTES-kiln.md` gets a line whenever a ruling closes; the branch ledger (`.superpowers/sdd/2026-11-30-kiln-memory/progress.md`) records every task.

## Review Focus

Failure modes the spec implies that no single task's happy-path test would catch:

- A region that exits early (`break`, `continue`, `return` inside it) must still release its bump area — expect no pool growth across thousands of iterations; pinned by `retreg.kiln` (Task 3).
- Alignment: an `int` array allocated after a byte allocation must land on a 4-byte boundary — qemu tolerates unaligned `ldr`, the RP2350 will not; pinned by an interleaved byte-then-int allocation in `arr.kiln` (Task 2).
- Off-by-one bounds: index `n-1` stores and reads, index `n` traps, exactly; pinned inside `arr.kiln` and `buf.kiln` (Tasks 2, 3).
- Direction of mutability: `read(fd, &a, n)` must be refused (the syscall writes through the address) while `write(fd, &a, n)` is accepted; pinned by `err_borrowmut.kiln` (Task 4).
- A static `Buf` used from two functions is one buffer, not a copy: `fill_one()` then `show()` shows the bytes; pinned by `statbuf.kiln` (Task 3).

---

### Task 1: Statics, region blocks, the bump arena

**Files:**
- Modify: `src/kiln/kiln.h` (tokens `TIn TByte TRef`; node kinds `NRegion NStat NBufNew NArrNew NBorrow NPush NClear`; `struct Sym` gains `int kind; int depth;`; `struct Node` gains `int tk; int td;`; prototypes below)
- Modify: `src/kiln/lex.c` (keywords `in`, `byte`; `&` lexes as `TRef`, `&&` stays `TAnd`)
- Modify: `src/kiln/parse.c` (file-scope `int name;` / `byte name;` / `buf name;` before the first `fn`; `region name { ... }` statement; `statics` land in a new `statlist` global chain of `Sym` cells)
- Modify: `src/kiln/check.c` (statics are visible as names in every function, kind `KScalar`, depth 0; `break`/`continue` inside a region stay legal — the region restore rides with the jump at emit time, Task 1's region-stack rule)
- Modify: `src/kiln/emit.c` (`.Ldata` starts at `+8`; `main` prologue: `malloc(POOL)` (syscall 64, raw numbers, no builtin name), store cursor/end, OOM branch; static slots; `region` emits mark-and-restore with the region-stack rules in the step below)
- Test: `tests/kiln/stat.kiln`, `tests/kiln/reg.kiln`

**Interfaces:**
- Consumes: Phase 1 pipeline as merged on this branch (`var_addr`, `str_addr`, `imm`, `ol1/ol2/ols`, `kerr`, contracts `i`/`S`).
- Produces: `struct Sym *statlist` (global chain of file-scope names: name, `kind = KScalar`, `off` = its `.Ldata` offset, `next`); `int emit_region(struct Node *nd)`; `kiln.h` gains `#define DCUR 0`, `#define DEND 4` (the `.Ldata` runtime words) and `#define POOL (1 << 20)`; kinds `#define KScalar 0` / `KBuf 1` / `KArrByte 2` / `KArrInt 3` / `KRef 4` / `KRefMut 5`; parse tracks the innermost region depth in a global `int curdepth` (file scope = 0).

- [ ] RED: `tests/kiln/stat.kiln` — `## exit: 7`, top-level `int counter;`, `fn bump() -> int { counter = counter + 1; return 0; }`, `main` calls `bump` seven times then `exit(counter);`. Run the checker; expect FAIL (parse error: `int` outside `fn`).
- [ ] RED: `tests/kiln/reg.kiln` — `## exit: 5`, `fn main() -> int { region r { let x = 3; x = x + 2; return x; } return 0; }` — a `return` inside a region must reach the epilogue (proves the region machinery does not eat normal exits before allocation exists). Expect FAIL (unknown statement `region`).
- [ ] Implement per the Files list. Region emission rules (all three, from day one): on entry `ldr` the cursor into a frame slot (the region's mark, one slot reserved in the function frame like a `let`); on fallthrough exit restore it; on `break`/`continue`/`return` inside a region restore the marks of every region closed between the jump and its target (the emit-time region stack lists them, innermost first). `main`'s prologue glue runs after `push {r7, lr}` / `mov r7, sp` and before the body: `movw/movt r0, #POOL`, `movs r1, #1`, `blx r8` (malloc) — check `host_linux`'s malloc arg convention against `src/compiler/cc`'s emitted malloc calls before fixing `r1`; the returned pointer is `bic`'d up to 8-align, stored at `.Ldata+0`; `ptr + POOL` stored at `.Ldata+4`; a null pointer branch writes `"kiln: out of memory\n"` with `write(2, ..., 21)` and `exit(1)`.
- [ ] GREEN: `python3 tools/check_kiln.py --pc stat reg` passes; full suite passes.
- [ ] Verify the bootstrap and determinism gates (`make`; double `kiln.bin` build byte-identical).
- [ ] Commit `kiln: statics, region blocks, the bump arena`.

### Task 2: Arrays, borrows, bounds checks, the `B`/`M` contracts

**Files:**
- Modify: `src/kiln/lex.c`, `src/kiln/parse.c` (`let a = [byte; 64] in r;` and `[int; N]`; `&`/`&mut` primary as `NBorrow` (only legal as a call argument — parse builds it anywhere, check rejects other positions); assignment target may be `NIndex`)
- Modify: `src/kiln/check.c` (`expr_kind`/`expr_depth`; borrow position rules for `S`/`B`/`M`; index stores want scalar; `let` of a compound wants `in` naming the innermost region)
- Modify: `src/kiln/emit.c` (arrays allocated from the region at the `let` (zero-filled), base address in the name's frame slot; `a[i]`/`a[i] = v` with the bounds trap block; `B`/`M` call arguments emit the borrow's base address)
- Modify: `src/kiln/main.c` (builtins gain `open:32:iS close:33:i read:34:iMi seek:36:iii`; `write` becomes `write:35:iBi`)
- Test: `tests/kiln/arr.kiln`, `tests/kiln/err_litidx... (already covered), tests/kiln/err_pos.kiln`

**Interfaces:**
- Consumes: Task 1 region marks, cursor slots, `KArrByte/KArrInt`, `#define` set.
- Produces: `int expr_kind(struct Node *nd)` and `int expr_depth(struct Node *nd)` in `check.c` (stash the answers in `nd->tk`/`nd->td` once, read everywhere else); `int emit_trap(struct Node *nd)` (per-function bounds-trap tail block: `SYS_printf` (72) with a per-function `.Ldata` format string `"kiln: index out of bounds: %d (length %d)\n"`, then `exit(1)`); base-address rule: a compound name's frame slot holds its base address, statics resolve to `r9 + off` instead (`int var_base(int rd, struct Sym *s)` — the one function every compound access routes through). Contract characters now `i` scalar, `S` literal only, `B` literal or `&`/`&mut` borrow, `M` `&mut` only.

- [ ] RED: `tests/kiln/arr.kiln` — `## expect: kiln: index out of bounds: 8 (length 8)\n`, then a run line before the trap: fill `[byte; 8]` in a region with `k e l n` bytes, `write(1, &a, 4)` (prints `keln` — this case's expect text starts `keln kiln...`; keep it on one line: write `"keln "` from a literal first, then `&a`), then `putchar(a[8]);`. Also (before the trapping line) index `a[7] = 65` and print it (off-by-one edge), and interleave `let bs = [byte; 3] in r; let ns = [int; 4] in r; ns[1] = 7; putchar(48 + ns[1]);` (alignment review-focus line; a second region re-allocates byte+int arrays after a 1-byte `push`... `push` is Task 3 — instead force misalignment with `let s = [byte; 5] in r;` between the two). Expect FAIL (compile error).
- [ ] RED: `tests/kiln/err_pos.kiln` — `## error: borrow wants a call argument`: `fn main() -> int { region r { let a = [byte; 4] in r; let p = 0; p = &a; } exit(0); }` — storing `&a` must be refused naming the position rule. Expect FAIL (currently parses).
- [ ] GREEN both, full suite green, goldens re-blessed (`--bless`), double build byte-identical, `make check`.
- [ ] Commit `kiln: fixed arrays, borrows, bounds traps`.

### Task 3: `Buf`, push/clear/len/index, static bufs, the milestone

**Files:**
- Modify: `src/kiln/parse.c` (`let b = buf in r;`, `push b, v;` and `clear b;` statement-like names intercepted like `len` today — extend the reserved-name list to `push clear len`), `src/kiln/check.c` (`NPush` wants a `KBuf` and a scalar byte; `len` on a name is kind-checked; `b[i]`/`b[i] = v` routes through the same bounds machinery with the header's `len`), `src/kiln/emit.c` (`NBufNew` emits header `{0, 256, data block}` from the region (statics: header + a 1024-byte block in `.Ldata` instead); `NPush` bounds-then-grow: when `len == cap`, `cap2 = cap * 2`, bump `cap2`, copy `len` bytes `ldrb/strb`, update header; `NClear` sets `len = 0`; `len b` loads `hdr[0]`; `b[i]` traps against `len`, not `cap`)
- Modify: `tools/check_kiln.py` (`## exit+stdout` cases already cover everything; no change unless the milestone needs setup — it does not, the program creates its own file)
- Test: `tests/kiln/buf.kiln`, `tests/kiln/statbuf.kiln`, `tests/kiln/retreg.kiln`, `tests/kiln/regrow.kiln`, `tests/kiln/file.kiln`

**Interfaces:**
- Consumes: Tasks 1-2 (arena, `var_base`, traps, `expr_kind`/`expr_depth`, `B`/`M` contracts).
- Produces: the milestone case `file.kiln`; `len` on a name (not just a literal) works; reserved-name list (`len push clear`) is what `let`/param checks reject.

- [ ] RED: `tests/kiln/buf.kiln` — `## expect: ABZ!`: region, `buf` in it, `push` 'A','B', `push` 26 letters' worth to force at least one grow (300 `push` in a `while` loop is fine), index reads at 0, 1 and 299 (off-by-one edge: index 299 valid at length 300 — index the last byte), `clear` then `len` prints 'Z' (`len` is 0 -> 48+0... spell it `putchar(48 + len b)` giving '0'; expect `ABZ0`), and `putchar(33)` for the `!`. Keep the expect line honest with what the case computes.
- [ ] RED: `tests/kiln/statbuf.kiln` — `## expect: xy\n`: top-level `buf log;`, `fn one() { push log, 120; push log, 121; }` then `fn show()` writes `&log` with `write(1, &log, len log)`; calling both proves one buffer shared by name (review-focus line 5).
- [ ] RED: `tests/kiln/retreg.kiln` — `## exit: 9`: `fn leak() -> int { region r { let b = buf in r; push b, 1; return 9; } return 0; }`; `main` calls `leak()` 5000 times in a loop, exits with its result. 5000 x (header + data + grow) only survives if the `return` restores the region's mark (pool is 1 MB; without restore it prints `kiln: out of memory` and exits 1). This is the release-on-early-exit proof.
- [ ] RED: `tests/kiln/regrow.kiln` — `## exit: 0`: outer `region app`, inner `loop` = `while`: each iteration opens `region it`, pushes 200 bytes, writes nothing, closes; 2000 iterations (proves nested + repeated release without touching the outer region's data; assert one byte the outer region pushed before the loop survives at the end via `a[0]`).
- [ ] RED: `tests/kiln/file.kiln` (the milestone) — `## expect: KILOWATWORLD\n`-style: `open("/tmp/kilnrt.txt", 1)` create (the flag that creates/truncates in `host_linux` — verify against `src/host/host_linux.c` `open` handling before fixing the value), `write(fd, &src, 11)` a lowercase line built by `push`, `close`, `open(path, 0)` read, `let chunk = [byte; 512] in r`, `read(fd, &chunk, 512)` into the array (use the returned count), uppercase with `chunk[i] = chunk[i] - 32` while `chunk[i] >= 97 && chunk[i] <= 122`, `close(fd)`, then `open(path, 1)` again, `write` the transformed buffer, `close`, reopen, `read` into a `Buf` via a loop of single-byte reads, `write(1, &b, len b)` and `exit(0)`; `## exit: 0`. One program: create, fill, read back, transform, write back, verify by echoing what the final read found.
- [ ] GREEN all five (plus the two error cases Task 4 will add); `--bless`, double build, `make check`.
- [ ] Update `docs/NOTES-kiln.md` language list (regions/arrays/Buf/statics/borrows/builtins) and `docs/HANDOVER.md` 0i entry.
- [ ] Commit `kiln: Buf, static buffers, the file round-trip milestone`.

### Task 4: Borrowing parameters and every error, pinned

**Files:**
- Modify: `src/kiln/parse.c` (params `&name` / `&mut name`; passing a compound name by value parses as an argument node of compound kind — parse keeps building it so check can name the rule), `src/kiln/check.c` (`KRef`/`KRefMut` params: `b[i]`, `len b`, `&b` re-borrow legal inside the callee; passing an argument to a `KRef`/`KRefMut` param requires a matching borrow (mut rule: `KRefMut` param wants `&mut`, `KRef` accepts `&` or `&mut`... decide and pin: `KRef` accepts both, `KRefMut` only `&mut` — matches the builtin `B`/`M` pair); moving a compound (bare name as argument or `let` initializer) errors `"'name' is a Buf: buffers do not move yet (next phase), pass &mut 'name' or index it"`; return of a compound/borrow errors; `let p = &b;` keeps its Task 2 error but also for Bufs), `src/kiln/emit.c` (a borrow param's Sym resolves through `var_base` to the caller's base address stored in the caller's arg slot)
- Test: `tests/kiln/bparam.kiln`, `tests/kiln/err_move.kiln`, `tests/kiln/err_borrowmut.kiln`, `tests/kiln/err_retbuf.kiln`, `tests/kiln/err_regname.kiln`

**Interfaces:**
- Consumes: everything above.
- Produces: the final Phase 2 error catalogue (below), `fn show(&b)` spelling working end to end.

- [ ] RED: `tests/kiln/bparam.kiln` — `## expect: kiln 5`: `fn count(&b) -> int { ... }` (walks `b` with `b[i]` + `len b` comparing against a literal... literals need `lit[i]` — fine, Phase 1 has it) and `fn shout(&mut b, int c)` pushes `c` bytes; `main` builds a Buf in a region, passes `&buf`/`&mut buf`, prints. Expect FAIL (param parse).
- [ ] RED error cases, one rule each, wording as specified: `err_move.kiln` (`## error: do not move` — `let c = b;` on a Buf), `err_borrowmut.kiln` (`## error: &mut` — `read(0, &a, 8)` with `&` not `&mut`; plus `f(&a)` where `f(&mut x)` — one file, both lines), `err_retbuf.kiln` (`## error: cannot return` — `fn f() -> int { let b = buf in r; return b; }` with a region wrapper so it reaches the return rule, not the region rule), `err_regname.kiln` (`## error: innermost region` — two nested regions, `buf in` naming the outer).
- [ ] GREEN: the catalogue; full suite green; `--bless`; double build byte-identical; `make check`; ASAN/UBSAN build over every case plus the Phase 1 token soup once more (leaks off).
- [ ] Ledger every task line through the run; final whole-branch review (this phase's own review package, range = Phase 2 commits only).
- [ ] Commit `kiln: borrow parameters and the phase 2 error catalogue`.

## Self-review notes (what later phases own, deliberately absent here)

Moves and use-after-move, structs and `clone`, prelude + `argc`/`arg` + `spawn` argv, `to_cstr`, board runs and `--selfhost`, unchecked-index relaxation, `lit[i]` bounds, region *named* selection (values are born in the innermost region, always), static arrays (scalars and `Buf`s only in v1), arena growth (exhaustion is fatal), PSRAM placement (the board decides that, Phase 4).
