# Kiln notes

Goal: a second language for T2DOS, machine-close and memory-safe (regions,
move semantics), self-hosting like `cc`. Spec:
`docs/superpowers/specs/2026-11-30-kiln-language-design.md`. Phase 1 plan:
`docs/superpowers/plans/2026-11-30-kiln-skeleton.md`.

## Phase map (spec section 8)

1. Skeleton (done, reviewed): scalar Kiln to `.bin` through `as`/`ld`.
2. Memory (done, reviewed, fix wave applied, plan `2026-11-30-kiln-memory.md`):
   `Buf`, arrays, borrows, `region`, escape check, borrow parameters and
   the error catalogue. The phase map's remaining work (moves, structs,
   the prelude) is phases 3-4.
3. Structs, move semantics, use-after-move errors (done, all task reviews
   clean, plan `2026-12-01-kiln-moves.md`, ledger
   `.superpowers/sdd/2026-12-01-kiln-moves/progress.md`): structs
   end-to-end, move table with branch/loop joins,
   `clone`, the shapes milestone. Gates green at the phase head and the
   board fixed point re-tied: `kiln2.bin` from the board's own cc is
   byte-identical to `root/bin/kiln.bin` (sha256 5b90fc50..., re-verified
   at the shadow-fix head 3d3d50c) and the
   board-built kiln runs `shapes.kiln` on hardware (`5 6 9`, 2026-12-01).
4. Prelude in Kiln (4a DONE: const, struct statics, literal bind/lend, the
   embedded prelude and batch 1, plan `2026-12-02-kiln-phase4a-prelude.md`,
   ledger `.superpowers/sdd/2026-12-02-kiln-phase4a-prelude/progress.md`);
   4b: the editor port, `argc`/`arg` and `spawn` contracts (4b1 DONE: the
   surface builtins `argc`/`arg`/`sysinfo`/`stat`/`exec`, `S` widened to live
   Buf names and the `E` character deleted, the editor port
   `src/kiln/apps/edit.kiln` and the keystroke parity harness
   `check_edit.py`, plan `2026-12-02-kiln-phase4b1-editor-surface.md`, ledger
   `.superpowers/sdd/2026-12-02-kiln-phase4b1-editor-surface/progress.md`;
   board parity, the telnet session and the `--selfhost` kiln rebuild are
   4b2).
   Do not forget `Makefile.board` when the board builds kiln: the
   `check_make` plan-board fixture and its tool list must gain kiln
   (pattern: the cc split commit, Makefile comment).

## Current state (Phase 4b1 complete)

- Memory is in: `region name { }` blocks (cursor marks in frame slots;
  leaving a region - fallthrough or `break`/`continue`/`return` - restores
  the cursor to the mark of the outermost region it closes), file-scope
  statics (`int`, `byte`, `buf`) living in `.Ldata` past the two runtime
  words, fixed arrays `let a = [byte; n] in r;` / `[int; n] in r` allocated
  8-aligned from the region, runtime bounds traps (`kiln: index out of
  bounds: %d (length %d)`), `Buf` (`let b = buf in r;`, cap 256 growing by
  copy, `push b, v;`, `clear b;`, `len b`, `b[i]` bounded by `len`), static
  bufs (1024-byte blocks, one buffer shared by name across functions) and
  borrows (`&x` / `&mut x`: a call argument, never a value; contracts
  `i`/`S`/`B`/`M` on `write open close read seek`).
- The 1 MiB pool is `malloc`'d once in `main`'s emitted prologue and runs
  from two cursors (kiln.h): `DCUR` climbs from the bottom
  for region allocations and rewinds when a region closes; `DGROW` falls
  from the top and only `Buf` growth takes from it, never rewound - the
  bytes a buffer grew into outlive every region (until program end in v1),
  which is what makes pushing through a `&mut` borrow across a region
  boundary sound. Exhaustion is the two cursors meeting: `kiln: out of
  memory`, exit 1.
- The escape rules are nesting depth, and they are enforced: a compound
  value cannot be stored, returned, or passed by value; a compound name is
  usable only while its region is open ("this name's region is closed");
  `&mut` cannot be minted from a read-only `&`; a `&` parameter rejects
  stores, `push` and `clear`; a borrow parameter takes only a `Buf` and
  only a matching-mutability borrow.
- Syscall lengths are bounded too: at a `B`/`M` position the explicit
  count argument is checked at runtime against what the borrow lends -
  a literal's or the array's compile-time size, a `Buf`'s live `len` -
  and a violation traps with `kiln: %d bytes does not fit the %d byte
  target` (exit 1). `read` rejects a `Buf` target at compile time: a
  buffer keeps its own length, bytes `read` cannot report would sit
  unreachable behind `len == 0`.
- Array counts are checked against the pool at compile time (`does not
  fit the pool`), and the lexer saturates literals past int's range
  instead of wrapping - a wrapped count would have disabled its own
  bounds check.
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
  innermost one, use of a name whose region has closed, `&mut` minted from
  a `&`, a `Buf` at a `read` target, an array that does not fit the pool,
  and the runtime traps (bounds with index and length, syscall length vs
  target, pool exhaustion). Compiler-side tables (region, loop, trap
  stacks) name an error instead of overflowing.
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
- Language today (plus phase 3): `struct` definitions with typed fields and
  `p.x` access (also through `&`/`&mut` borrows, which lend the struct's raw
  bytes), owned compound parameters ("Point p" / "p Point" / "out buf"),
  name-to-name and argument moves that transfer the base and poison the
  source (use-after-move cites the move's line), `clone` as the only copy
  (a use, never a move), and the branch/loop move-join rules; the phase 3
  milestone is `tests/kiln/shapes.kiln` (prints `5 6 9`). Deliberately not
  yet (later phases): moves through returns, arrays of structs, nested
  structs (struct statics came in phase 4a).
- Language today (plus phase 4a): `const` definitions folded before the
  checker; file-scope struct statics (zero-filled, field-writable,
  borrowable); string literals that bind (`let b = "" in r;` is a fresh
  region Buf) and lend at `&` params through per-lend-site static 12-byte
  header slots (refilled r9-relative at the call, values compile-constant);
  and the embedded prelude - `src/kiln/prelude.kiln` compiled into the
  generated `src/kiln/prelude_img.c` image, first pass with `prelude:`-
  prefixed errors, reachable-only emission marked from `main` for fns AND
  statics with static offsets compacted, so unused prelude statics cost
  zero image bytes. Batch 1 surface frozen for 4b: `print`/`append_int`/
  `put_int`; the prelude's `pnum` static is reserved surface (4b docs must
  say so). Prelude trap: editing `prelude.kiln` without `make` leaves the
  committed image stale - `make check` regenerates and diffs, so a stale
  image fails the gate. The milestone `tests/kiln/termprog.kiln` runs the
  editor's primitives in one program.
- Language today (plus phase 4b1): the editor syscall surface - `argc()`
  counts what the runner pushed (argv[0], the program name, counts), `arg(i, b)`
  copies `argv[i]`'s bytes into a live Buf (cap-bound, stops BEFORE the NUL and
  SETS the Buf's len word, so the caller pushes the 0 when a kernel string read
  follows; returns the count, -1 out of range without a trap), `sysinfo(5)`
  answers `width | height << 16`, `stat(path, &mut t)` wants an `&mut` borrow
  like every M and accepts any target of 12+ bytes (N * elsize >= 12, so a
  `[byte; 12]` fits too), and `exec(path, a0..)` bakes a per-call-site argv
  table in `.Ldata` with NO NULL sentinel (the kernel's `k_spawn` copy loop
  reads strict `k < argc`, kernel.ino:1239-1246) and returns the child's exit
  code. `S` contract positions take string literals AND live Buf names (the
  call materializes the block word `[hdr, #8]`); the separate `E` character was
  deleted, it was a synonym once `S` widened (the spec's "one new E character"
  is superseded). `argc`/`arg` are pseudo-builtins (kiln-internal numbers
  200/201, no syscall): main's preamble saves the two runner words into appended
  `.Ldata` words, needs-gated on NAMING (an unreached caller still pays, R1:
  non-using programs keep their bytes). Suite: 111 cases; the new pins are
  `argcarg` `err_argkind` `sysinfostat` `err_statsmall` `execargs`
  `err_execscalar` `bufpath` `err_sscalar` `execbufpath`.
- Gates: `python3 tools/check_kiln.py --pc` (111 cases: programs run under
  `host_linux`/qemu, `## error:` cases assert stderr and that `-S` fails too,
  golden `.s` files in `tests/kiln/golden/` (`--bless` to move them),
  byte-identical `root/bin/kiln.bin` rebuild; all green at the 4b1 sweep head
  `7fff541`, 2026-12-02 - `--bless` adds nothing for either checker, forced
  double build sha256 `100a7ac0` (kiln.bin, 143559 B) and `8d9ff4f6`
  (editk.bin, 37258 B), `make check` rc 0 incl. the prelude stale-image leg
  and the `check_edit` parity legs, `check_ref` different: 0, ASAN/UBSAN 0
  hits over 222 case runs on both driver paths plus a 3000-case soup, seed
  20261204, all with leaks off - kiln deliberately never frees its exit-time
  arena, so LeakSanitizer must stay disabled or every run floods false hits -
  see the phase ledger
  `.superpowers/sdd/2026-12-02-kiln-phase4b1-editor-surface/progress.md` and
  HANDOVER 0m). A .Ldata statics area past `addw`'s 12-bit reach addresses
  through the same `movw`/`movt` + `adds r9` far shape as the literal slots
  (`r9_addr`, pinned by `farstat.kiln`), so the statics budget is the image
  size, not 4096.
- Editor parity gate (4b1): `python3 tools/check_edit.py --pc` replays the
  keystroke scripts in `tests/edit/` against the C `edit.bin` and byte-compares
  stdout/exit/post-run data files against the blessed goldens (`--bless` from
  C only; `--kiln` judges the port when `root/bin/editk.bin` exists; both
  stdin quirks replicated: every `## keys:` starts with a sacrificial byte -
  the ESC[6n probe eats it - and a script ending without ^X hangs, which the
  timeout sentinel pins as the EOF semantics). Goldens move only with C.
  The scripts are 13 cases and ride in `make check`; at the 4b1 head the port
  reproduces all 13 byte for byte and the `## kiln-pending:` dial is at zero
  (the dial skipped port legs while the port landed in stages, T5-T7).
- Board rebuild (the self-hosting fixed point): push `src/kiln/*.c` +
  `kiln.h` and rebuild with the board cc in SORTED source order
  `check.c emit.c lex.c main.c parse.c prelude_img.c state.c` - the sorted
  trap: `prelude_img.c` sorts BEFORE `state.c`, and a wrong order still
  links but does NOT byte-match. Re-tied at the fix wave: `/src/kiln2.bin`
  byte-identical (ba6da2d3), and the board-built kiln runs `shapes.kiln`
  (`5 6 9`), `farstat.kiln` (`65 66 67 68 69`, `7`) and `termprog.kiln` on
  hardware. (The board still carries the 4a source set: kiln.bin has grown
  since, and the fixed point re-ties at 4b2 over the 4b1 head.)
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
- The whole-phase review (fix wave, see the phase ledger) pinned these:
  growth is taken from the pool's top via `DGROW` and never rewound (the
  alternatives - per-region owner cursors, raising ancestor marks - break
  across frames through borrows); region fallthrough, `break`/`continue`
  and `return` all restore one mark, that of the outermost region closed;
  `&mut` is refused wherever the name is a read-only `&` (re-borrow
  escalation was a soundness hole); syscall counts are runtime-checked
  against the borrowed target; a `byte` **static** is an int-sized slot
  (only `[byte; n]` elements are real bytes) - a phase 3 polish item,
  documented here so nobody "fixes" it silently.
- Phase 3 Task 1 rulings: owned compound parameters may name the type second
  ("p Point", "out buf" read as "Point p", "buf p" - the spec's examples use
  both orders, so the parser swaps when the second word is a declared struct
  or `buf`); a `&`-form parameter stays strictly type first ("&Point p").
  A struct borrows lend their BYTES (base, no header): the borrow-parameter
  header rule (`off = 1`) stays KBuf-only, and the fit bound at a builtin
  B/M position is the compile-time `4*nfields`. `clone` and `struct` join
  `len push clear` as prelude words no name may use.
- Phase 3 Task 2 rulings: a direct call argument (chk_arg) is the parameter
  loop's to judge for use-after-move, not the NVar arm's - a name moved twice
  by one call is one message per use; the scalar holes that opened where
  phase 2 relied on the NVar refusal are closed at the builtin `i` contract
  and at the `if`/`while` test ("arithmetic wants scalars", "this parameter
  wants a scalar"). A name-to-name move emits exactly one word through the
  existing let/assign store (`var_addr` + `ldr` is the base), so emit.c is
  unchanged. The NLet node's line lands late (the `;` is read before it is
  built): a let-move cites the source name's node line so "moved at line N"
  names the line the move is written on. An owned Buf parameter is live in
  the callee's table, but the phase-2 use gates (push/clear/index/len/borrow
  read `kind == KBuf`) still refuse `KBufOwn`: making owned buf parameters
  useful is Task 4's (the shapes printer). The compound-literal rebind now
  checks struct identity: `p = Wing { ... }` on a Point is refused.
- Phase 3 Task 3 rulings: the branch join is a UNION - a name moved on any
  arm that reaches the join is moved there (an all-paths join would accept
  the exact double use the checker exists to reject). An arm contributes
  only when it provably reaches the join: it counts as exiting when its top
  -level list ENDS in `return`/`break`/`continue` or in an `if`/`if`-`else`
  whose arms all recursively exit; anything else - a mid-arm `return` with
  statements after it included - conservatively contributes its end state.
  A joined entry cites the first arm's move line, and the snapshot carries
  the move lines with the states: an entry MOVED before the if keeps citing
  that move even when an arm re-owns it (never "line 0"). Loops check body and
  condition against the entry state, and when the exit state holds any moved
  name the body is re-walked ONCE more against that exit state on a shadow
  copy (bookkeeping runs for real on the shadow, restored after; nested
  loops do not re-enter it), the bounded second pass for a use positioned
  before the body's own move, which runs again moved on pass 2 (review-wave
  ruling:
  one extra walk, not fixpoint iteration; shadowing per the RESOLVED note
  below). A body move poisons at the exit
  unless a re-own at the body's top statement level revives the name on
  every pass (chk_top: outermost loop only, never inside an arm - nested
  loops and arms stay conservative). A break is the exception the flag may
  not miss: it exits while skipping the later top-level re-own, so names
  moved at a break or a continue join the exit through a sticky per-loop set
  (mvesc, stacked per loop level - a single save slot loses the outer marks
  under a third nested loop): both leave the pass in a way that can skip a
  later re-own, and the controller ruling is that the false positive (a loop
  whose every exit path re-owns after `take(p); continue;`) is one
  restructurable pattern while the false negative is the second pass on a
  moved name, the exact double use this checker exists to reject. The rebind
  region rule: a compound assignment is legal only in the region its target
  was bound in, and a bare-name source must share it: `does not live long
  enough: rebind it in its own region` (params, dep 0, rebind at the body's
  top level).

- Phase 3 Task 4 rulings: `clone` is a USE, never a move - the operand passes
  `mv_use` and stays live, and a moved source answers with clone's own wording
  (`clone wants a live value: '%s' was moved (line %d)`, never the NVar one);
  the operand must be a name the caller owns (`clone wants an owned value`
  refuses borrows and statics), compound (`clone wants a buf, struct or
  array`) and in the innermost region (the `lit_in_region` rule). A Buf clone
  copies the CAPACITY: the header bumps at DCUR and the block comes from
  DGROW and is never rewound - the clone's bytes outlive every region its
  name is in, one more entry in the documented leak model, and the word copy
  rounds up to a power-of-2 cap that is always >= len so it stays in block.
  Structs and int arrays copy by word, byte arrays by byte; arrays carry the
  length and re-check pool fit. The owned Buf parameter gets its capability
  here: `clone` is how a `KBufOwn` becomes a local `KBuf` (`let` and rebinds
  of clones bind the receiving region), and a clone at an owned parameter is
  the fresh value that moves in while the source stays live; the KBufOwn
  widenings keep the `&mut` rule: an owned name may mint it, a read-only `&`
  parameter may not (`is_ref_param`). A bare name at a borrow parameter must
  now kind-match (`wants %s, this is %s`): a struct base is no header and an
  array's length cannot travel - refusing beats silently aliasing. Two
  pre-existing holes closed on the way: an anonymous compound value
  (`NStructNew` since Task 2, `NClone` now) slipped the builtins' `i` scalar
  contract (`is_compound_value`), and an argument's arm that cleared `chk_arg`
  disabled the borrow-argument rules for its later siblings (`check_expr`
  saves and restores it).
- Phase 3 review wave rulings: the snapshot rows (16) and the 64-entry move
  table are now tracked-or-error - past either the compile gets a named
  error (never a silent linear walk or an untracked name, both of which
  under-reported); the loop's bounded second walk is ruled above (and is
  shadowed, see the RESOLVED note); source-side
  rebind wording names the misplaced statement, not the source name
  (`'q' cannot be assigned here: rebind 'p' in the region where 'q' lives`);
  struct names take no type word (`int`/`byte`/`in`) and `&buf` answers with
  the `&name` spelling. Documented quirk, no code: a compound assignment used
  as a VALUE answers with the block's base word - confined (no borrow/B-M
  position is possible through it), left as is.
- RESOLVED (owner ruling, supersedes the phase-4 booking): the second walk
  SHADOWS instead of freezing. It ran against the loop's exit state with
  state frozen, so `while c { p = Point { .. } in r; take(p); }` - re-own
  BEFORE the move, a shape the loop rule positively guarantees - was
  rejected (the mirror order passed only because its exit state is LIVE:
  order-arbitrary). Now the walk runs on a discarded shadow copy (five
  arrays + mvn saved flat, restored byte-for-byte after; entries the walk
  appended are dropped with mvn), so a re-own at the body's top revives
  the name DURING it, and bind/move/sticky/join bookkeeping runs for real
  on the shadow - nothing below the loop ever sees it. The walk models the
  real union join: an `if` in the body unions its arms for real on the
  shadow, so pass 2 judges moves by the same rule as pass 1. Still one bounded
  pass (the nested-loop and trigger `mv_secondwalk` guards stay), and a
  body whose first walk already grew `nerr` skips the re-walk, so a
  message never repeats. Pinned by loopreownearly; err_loopreentry still
  rejects.

## Settled / next step

- The final branch review's minors ride into phase 2 (full list in the branch
  ledger): silent `STRMAX`/`NAMEMAX` truncation, `\x` with fewer than two
  digits, `var_addr`'s imm12 past ~1024 slots, `main` arity/`->` type
  unchecked, div-by-zero unpinned, no `lit[i]` bounds check, duplicate
  literals not deduped.
- Phase 2 starts from the spec's syscall-boundary section (borrow vs the S
  contract, `Buf`, `region`, escape rule); its own plan, as agreed.

## 4b2 bench

- 2026-12-02 preflight (task 1): flashed the HEAD kernel to the bench Challenger
  2350 WiFi (challenger_2350_wifi6_ble5, esp_hosted, third_party/ESPHost);
  build/kernel/kernel.ino.bin 289404 bytes (sketch reports 262804 of flash).
  Flash fs survived: `ls /bin` shows 58 files after the flash.
- Board ip 192.168.1.150 (`wifi` -> `connected, ip 192.168.1.150`, FarmNet
  join from /etc/wifi was automatic). telnetd.bin (2710 B) sits in /bin.
- Staged into /bin from this tree's make, each acked `ok, N bytes` (sha256):
  - edit.bin  22103 B  614dce96595d5f483f4405727662ea5cbb4d4cc248294826b7fdfb29f4ef7ac3
  - editk.bin 37258 B  8d9ff4f688c84a45533f4eaf70f79eaac86d5ceb7474639a014aad572ef7385f
  - basic.bin 181980 B a78dbee4e1f2335eb23ab36587188f65b48a78dd57bed00fedc7ed780860d092
- Reference (not staged, per brief): this tree's kiln.bin 143559 B
  100a7ac00b1b376bf4332b98af90a8a2f49eab29ac8e2b59d61a0d780818198b; the board
  still holds the older 2026-11-30 kiln.bin (74371 B).

## 4b2 spike

Task 4 answers, captured 2026-12-02 on the bench board (192.168.1.150:2323,
HEAD kernel, telnetd + fresh edit/editk/basic). The telnet stream is the raw
console: every 0a cooks to 0d 0a. Throwaway scripts, nothing else committed.

1. Echo: the command line echoes onto the stream (`/> /bin/date.bin\r\n`);
   inside the editor typed keys are NOT echoed - they show up only as buffer
   repaints: keys `abc` (sacrificial X eaten) into `hi` -> `\x1b[1;1H\x1b[Kabchi`
   plus status `line 1 col 4`. Script-vs-typed must be inferred from repaints
   and the status line, not from echo.
2. Prompt glue: prompt is cwd+`> `, captured `\r\n/> ` - but it GLUES onto the
   program's last byte when that is not a newline: editk ^X ends
   `\x1b[2J\x1b[H\x1b[?1049l\x1b[?25h/> ` (no CRLF before `/> `). `[exit N, T ms]`
   prints ONLY on nonzero rc: `/bin/cat.bin /nope` ->
   `cat: /nope: not found\r\n[exit 1, 7 ms]\r\n/> `; rc-0 runs are silent - date
   (`2026-12-02 19:51:20 +01:00\r\n/> `), a slow wc, and builtins alike.
   Completion marker must cover both: rb'\r\n\S*> |/> ' (or exact `/> ` at cwd /).
3. Reclaim: close the socket over a live editk leaves it RUNNING and holding the
   console. A fresh Client still logs in (0.2 s, telnetd answers before the
   console) but no prompt comes within 5 s; bytes typed land in the editor
   (`echo back` -> repaint `\x1b[2;1H\x1b[Kecho back`, line 2). Serial is held
   too: run_raw('echo serial-probe') -> BoardError, no pwd answer. Reclaim =
   BLIND \x18 over any telnet session: once when the buffer is clean, TWICE when
   dirty (^X answers `unsaved changes, press again to quit`). After that the
   prompt arrives glued (`\x1b[?25h/> `) and `echo back` works. No stuck session
   found - no kernel blocker.
4. ^R -> basic: `/bin/editk.bin /tmp/ok.bas\rX\x12` in ONE packet -> runbas saves
   (`saved 15 bytes`), clears, execs basic:
   `\x1b[2J\x1b[H\x1b[?25h 42 \r\n\x1b[37;40m\r\r\nPress any key`; any key repaints
   the editor (`line 1 col 1`) and one ^X (clean after save) quits. Gotcha: the
   sacrificial byte must arrive inside the ESC[6n probe window (~0.5 s of exec) -
   sent 1 s late it was NOT eaten, typed `X` over `A`, and basic printed ` 0 `.
   Send keys in the same packet as the command line, or right after it.
5. Nonzero exit: on-board controller baseline confirmed - basic FILE mode:
   `/bin/basic.bin /tmp/bad.bas` -> `/tmp/bad.bas:1: Syntax error\r\n[exit 1, 63 ms]\r\n/> `
   (rc 1); ok.bas -> ` 42 \r\n/> ` (rc 0 silent; REPL mode stays 0 either way,
   checked under qemu). Through the editor ^R the note is
   `\r\r\nPress any key (exit 1)` (the doubled CR: edit's own \r\n, cooked). The
   editor itself still exits 0, so the shell shows no [exit line after its ^X.

## 4b2 legs

Task 6, captured 2026-12-02 on the bench board (192.168.1.150:2323, HEAD
kernel, fresh edit/editk/basic staged). Targeted runner passes:
`check_edit.py --board -v nawsresize rmbasexit idle` -> `ok: 3 case(s)`;
after the idle was made a real idle (`## keys-delay:`, committed with this
section) `--board -v idle` -> `ok: 1 case(s)` and a full `--pc` -> 13 green.
The bytes below come from throwaway captures (check_edit loaded as a module,
its FOLD wrapped to also keep the pre-fold region; plus a byte-arrival
timeline script). Why each leg proves what it promises:

- nawsresize (both legs 3243 B, folded streams equal, rc 0/0): the startup
  draw is 80x24 - max CUP row 24, menu bar truncated mid-word at col 80:
  `\x1b[7m /tmp/.../nawsresize.data  line 1 col 1   ^O save ^X quit ^R ru\x1b[0m`
  At offset 553, directly after that bar - i.e. after the NAWS packet
  (ff fa 1f 00 64 00 1e ff f0 = IAC SB NAWS 100 30 IAC SE) and before any
  keystroke - sits the K_RESIZE repaint: `\x1b[2J\x1b[?25l\x1b[1;1H\x1b[Kresize me...`
  Repainted at the NEW size: max CUP row 30, and the bar now carries the
  menu further than before: `^O save ^X quit ^R run ^F find ^B mark ^K\x1b[0m`
  (truncated at 100). The rest of the script then lands at 100 cols: typed
  `ab` -> `line 1 col 3`, ^O -> `saved 12 bytes` padded with 27 spaces to
  the 100-col bar. Both legs byte-equal before AND after offset 553; the
  stream's only other `2J` (offset 3222) is the quit cleanup
  `\x1b[2J\x1b[H\x1b[?1049l\x1b[?25h`, identical to idle's tail.
- rmbasexit (both legs 1200 B folded / 1202 B raw, equal, rc 0/0): the
  basic child rejects the file and exits 1; raw capture, both legs identical
  down to the offset of ` (exit 1)` (raw 643, folded 641):
  `...rmbasexit.bas:1: Syntax error\r\n\x1b[37;40m\r\r\nPress any key (exit 1)`
  The doubled CR of the cooked console is visible pre-fold and survives
  folding as `\r\nPress any key (exit 1)` - the surviving \r is the cooking
  evidence. rc is '0' on both legs: the 1 belongs to basic (shown in edit's
  tail note), edit repaints after any key and ^X-quits clean, so sh prints
  no [exit line.
- idle (both legs 574 B, equal to each other AND byte-identical to the PC
  golden idle.out, rc 0/0): pure draw + quit, zero poll noise - head
  `\x1b[?1049h\x1b[999;999H\x1b[6n\x1b[?25l\x1b[1;1H\x1b[Kidle data`,
  tail `\x1b[?25h\x1b[2J\x1b[H\x1b[?1049l\x1b[?25h`. The leg idles FOR
  REAL: the case carries `## keys-delay: 2`, the board legs send the
  sacrificial byte with the command and the ^X two seconds later, so
  getkey's 20 ms INFO_CONSOLE poll body really spins (~90 ticks) across a
  silent window. Byte-arrival timeline of one leg (send = 0): command echo
  0.04-0.28 s, probe + draws by 0.34 s, NOTHING until the delayed ^X at
  2.01 s, quit bytes `\x1b[2J\x1b[H\x1b[?1049l\x1b[?25h` at 2.11 s (the
  poll noticed within a few ticks), prompt 2.13 s - editor lifetime ~1.8 s.
  The streams are still golden-byte-identical: the poll body draws nothing,
  silence is its contract (eofkeys' 4 s silent golden spin corroborates).
  PC legs ignore the header - `--pc` after the change: 13 green, idle
  unchanged.

## 4b2 bigfile

Task 7, measured 2026-12-02 on the bench board (192.168.1.150:2323, fresh
edit/editk staged): what the two editors do PAST the 262144 grow ceiling.
Divergence evidence for the owner - both sources stay frozen, no fix here.

Input: big.txt, 300030 B, 4110 numbered lines (each <=72 cols), ends with a
newline; served by `fileserver.py :7777`, board pulled it with
`get 192.168.1.189:7777 big.txt /tmp/big.txt` -> `300030 bytes in 858 ms`.
/tmp (PSRAM ramfs, TMP_MARGIN 1 MiB) held three 300 KB copies with room to
spare - no flash-fs fallback was needed. Script per side, one packet after
the command line: sacrificial \x00, ESC [ H, one char ('C' / 'K'), ^O (the
save key edit.c advertises, ^S alias), ^X quit.

- C (edit.bin /tmp/c.txt): FULL round trip, rc 0, prompt back within the
  script wait, stream 8021 B. The 562 KB `malloc(size + 262144)` succeeds
  from the pool, the bar shows `line 1 col 2` after the insert and
  `saved 300031 bytes`; quit tail `\x1b[2J\x1b[H\x1b[?1049l\x1b[?25h`.
  Fetched 300031 B, byte-identical to b'C' + big.txt.
- Kiln (editk.bin /tmp/k.txt): dies at LOAD, before its first draw. Whole
  stream, 89 B: `kiln: index out of bounds: 262144 (length 262144)\r\n
  [exit 1, 473 ms]\r\n/tmp/edittest/idle> ` - no `?1049h`, no bar, no save
  msg. The loader indexes `b[gs]` up to gs=size but `b` was grown to
  CAPC=262144 once, so the kiln runtime's bounds check traps at
  b[262144] and exits 1. Nothing touched on disk: fetched k.txt is
  byte-identical to the original.
- Side note (why the stream is so small): the editor died before reading a
  key, so the script leaked to the shell - \x00 eaten by telnetd's filter,
  \x0f/\x18 inert at a prompt, and the stray 'K' prefixed the NEXT typed
  command (`Kls: not found`). Console stayed free; no reclaim was needed
  (both legs returned the prompt on their own), post-run serial probe ok.

The divergence, plainly: C's buffer scales WITH the file (size+262144), so
300 KB opens, edits and saves. The port's one-time grow to CAPC=262144 is
an ABSOLUTE ceiling - past 262144 bytes of CONTENT it fails at open, not
at gap exhaustion: the CAPC comment's "a file that big still loads, it is
the gap that runs out first" is contradicted - the load itself traps.
Gap exhaustion (size <= 262144 but size+edits > 262144) is a second, later
divergence the corpus has also never exercised. PC/qemu never diverged on
this: every golden is a small file; this is board-only behavior at scale.

## Current state (Phase 4b2 complete)

The board owns the truth now: the editor port runs on hardware, the self-host
includes kiln, and every hardware leg the phase promised is a runner command.

- What landed (branch `kiln-4b2`, spec `2026-12-02-kiln-phase4b2-board-design.md`,
  plan `2026-12-02-kiln-phase4b2-board.md`, ledger `.superpowers/sdd/2026-12-02-kiln-phase4b2-board/progress.md`,
  commits `f686668`..`9e734d7`, all tasks review clean):
  `board.py run --raw` (raw capture: echo, prompt and exit line stripped,
  nothing else filtered; cooked CRLF or fold); `tools/tdsession.py`
  (telnet Client/Reader + `send_naws`, folded stream comparison);
  `check_edit.py --board` (parity over telnet, both binaries per case, plus
  `## board-only:`, `## naws:` and `## keys-delay:` headers - PC legs ignore
  the timing header, board-only legs gate on C-vs-Kiln equality, no blessed
  goldens); the three board-only legs really exercised (nawsresize repaints
  at 100x30, rmbasexit carries basic's `(exit 1` with the cooked `\r`, idle
  idles ~2 s through the poll loop); the bigfile divergence record (above);
  kiln joined `check_toolchain.py --selfhost` - SEVEN tools byte-identical
  on the board (sorted source order, the `prelude_img` before `state` trap),
  kiln itself 15.2 s, sha `100a7ac0`; and the sanitizer + soup rigs promoted
  from /tmp to `tools/san_kiln.sh` and `tools/soup_kiln.py`.
- Gates at head `9e734d7` (2026-12-02, all green): `check_edit.py --board`
  15/15 twice (stability), zero C-vs-Kiln divergences; `check_edit.py --pc`
  13 + 2 SKIP (board-only); `check_kiln.py --pc` 111; `check_make.py --pc`
  57; `check_make.py --board` green once incl. the FIRST hardware run of its
  kiln leg (`board-kiln`: byte-identical to root/bin, 143559 bytes, 20 s);
  `make check` rc 0; `check_ref.py` different: 0; goldens untouched since
  phase start (`git diff f686668..HEAD -- tests/edit/golden tests/kiln/golden`
  empty). `--selfhost` NOT re-run at this head per controller ruling:
  `git diff a19c57e..HEAD -- src/ Makefile Makefile.board` is empty, so the
  seven-tool byte-match measured at `a19c57e` stands.
- Bench state left behind: kernel = HEAD bin 289404 B; telnetd 2323/sesame
  running; `/tmp/tp.bin` and `/tmp/kilntest/` from the spike; board ip
  192.168.1.150.
- Deliberately 4c (documented, NOT fixed here): the bare string literal at a
  builtin-`i` position still silently accepted (`putchar("x")`); the four
  4a-ledger carry nits from the 4b1 phase review (dead NAssign routing,
  fit-message pin timing, append_int-at-milestone, static-after-fn clash);
  the kiln bigfile load-trap past 262144 (the CAPC mechanism pinned in
  `## 4b2 bigfile`) together with making edit.kiln's CAPC comment tell the
  truth ("still loads" is contradicted by the board).
- Parked minors (ledger, for final-review triage): Task 2 - `run --raw` with
  no CMD executes literal `--raw`; prompt-identical glued tail inherently
  ambiguous, comment-worthy; pwd-scan space paths. Task 5 - case text
  containing `/x> ` must be grepped vs MARKER (code comment carries it);
  board-only vacuous pass if both kiln-pending AND board-only (dead today);
  naws header parse raw ValueError; reclaim-failure abort message could say
  console-wedged; put not retried; eat_eol CR/LF-first-byte assumption.
  Task 6 - keys-delay ValueError on garbage (matches timeout pattern);
  keys-delay: 0 = unsplit (defensible); ~90-vs-~100 tick comment drift.
  Task 7 - report-side 904 KB arithmetic only. Task 8 - comment quotes the
  20.5 s probe not the 15.2 s official (conservative, fine). Task 9 -
  `mkdir -p build/` missing on fresh checkouts (fails loudly).

## 4c heap

Heap ceiling spike, 2026-12-04, throwaway probe per the 4c plan Task 1 (a
~20-line C ladder: cumulative 1 MiB `malloc`s, pointer kept, block memset so
pages are really committed; `ok <n> <bytes>` per success, `fail <n> <bytes>`
on the first NULL, cap 32 MiB). Nothing but this section is committed.

- Board (Challenger 2350, 4b2-era HEAD kernel, `/tmp/probe.bin` over serial):
  `free` at the idle prompt reads psram 8,388,608 total, 7,742,844 free. The
  ladder: `ok 1..6`, last success 6,291,456 (6 MiB), `fail 7 6291456`, clean
  exit 0, prompt returns, `free` again shows 7,742,844 - the kernel's
  per-program reclaim gave every byte back, no wedge. Board ceiling:
  **6 MiB of malloc-able PSRAM per program** in 1 MiB blocks; at most ~1.4 MB
  between that and the idle-free figure goes to the task's own stack, `Blk`
  headers and fragmentation - budget it, it is the same for any program.
- Host (`host_linux.c` `SYS_malloc` is a plain `calloc(1, n)` passthrough, so
  the host ceiling is the machine's libc, not the OS's; measured natively
  with gcc, the identical ladder): all 32 steps fine, `cap 33554432`. Host
  ceiling: **>= 32 MiB, no failure at the cap** - never the binding side.
- Arithmetic for the bigfile case (300,030-byte file): C's edit holds
  300030 + 262144 = **562,174**. The port holds the never-freed 1 MiB
  prologue plus `pool(300030 + 262144 + RUNTIME_ROOM)`; with
  **RUNTIME_ROOM = 65536** (ob 4096 + sc 512 + clip/findbuf growth, rounded
  up) the pool is 627,710 and the double holding peaks at **1,676,286**
  (~1.6 MiB) - inside the 6 MiB board ceiling with 4,615,170 bytes spare,
  so the room constant stays at 65536 and no ladder finding argues otherwise.

## 4c bigfile

The Task 4 parity case (tests/edit/bigfile.txt, `## gen: lines 4110 73` -
the runner builds the 300030 B numbered-line file fresh per leg, stages it
by serial put, keys are sacrificial \x00, Home, `X`, ^O, ^X) passed GREEN on
the bench board 2026-12-05, both legs, twice: each leg rc 0, folded streams
8001 B equal to each other, each fetched save 300031 B byte-identical to
b'X' + generated (computed from the generator, no golden). The Task 3 fix
meets hardware: the Kiln leg that died at load in `## 4b2 bigfile`
(`index out of bounds: 262144`) now opens, edits and saves the file. The
case's keys deliberately contain NO cut/paste: clip accumulation past the
room constant (RUNTIME_ROOM 65536, `## 4c heap`) remains the port's known
boundary vs C - C's clip has no such ceiling - and this case must not lean
on it. Serial staging was ample: whole dual-leg run 1 m 18 s, no flake.

## 4c nits

Task 6 recon (2026-12-05), the four 4a-ledger carry nits re-grounded against
HEAD `0b841c8`. No code touched here; every probe ran from /tmp scratch (the
instrumented reachability counts come from a scratch copy of src/kiln with
site counters, built and run off-tree). Line numbers are current.

- **dead NAssign routing — LIVE, narrowly; the dead half is the NLet.**
  All four hint sites (check.c:887, emit.c:583, lit_walk emit.c:1047,
  emit_stmt emit.c:1445 — the old 870/583/887/1272 at `7fff541`) route
  `NLet || NAssign`; instrumented counts over the whole 117-case suite plus
  edit.kiln plus one subexpression-assign probe: check 762, stmtA 313,
  stmtL 239, litA 314, litL 239 — all
  alive. The NAssign half of the emit_expr arm is NOT dead: it is reachable
  and correct (subexpression assigns — `y = (x = 1) + 0`, `f(x = 5)`,
  `if ((x = 3) > 2)` all compile and run right, the parser admits them
  through parse_expr via parens and call args), but NO corpus case exercises
  it (exprA fires only under probes). What never fires and CANNOT fire is
  the NLet alternative at emit.c:583: `nnew(NLet)` exists once, at
  parse.c:656 inside parse_stmt — a let is a statement, never a sub-
  expression — so `e->kind == NLet` in emit_expr is structurally dead
  (exprL=0 everywhere). Minimal fix: drop `e->kind == NLet ||` from
  emit.c:583 (arm becomes NAssign-only). No emitted byte moves: the
  alternative is structurally unreachable, so no golden can differ (corpus
  exprL=0 confirms). Pin: golden-set stability (R1) alone; optionally a
  small assignexpr.kiln to cover the surviving NAssign arm.
- **fit-message pin timing — DEAD / not reproducible; likely a
  mis-transcription.** The fitfmt string (emit.c:740) is unchanged since it
  was introduced at `5b552b9` (`git log -S` single hit), and all its users
  are fresh at trap time at HEAD: the per-limit tails print r0 and the
  function-local fitn[i] (fitn/fitlab/get_fit emit.c:1154-1171, reset per
  function at emit_fn), the dyn tail prints r2 set at the jump site (live
  len at emit_len_check emit.c:1216, cap at emit_arg emit.c:801), and r2
  survives `str_addr`'s far shape (emit.c:1063 uses r1 only, so far images
  are safe). All four pins pass at HEAD (oobbuf, oobint, ooblen runtime,
  err_statsmall compile-time — suite 117 green), and the UNPINNED arg()
  cap trap was run: a 1100-char argv against the 1024 static prints
  `kiln: 1025 bytes does not fit the 1024 byte target`, exit 1 — correct
  count, correct target. Searched: tail/message history (one commit), the
  pins' history (5b552b9 + `182d80e` int-array bound), register liveness,
  emit-order (args pushed, then checks, then sys_call — count tested after
  all evaluation). The one honest remnant: the shared tail's word "target"
  means a Buf's live LEN at B/M but its CAP at arg() — documented and
  self-consistent, not stale. Retire.
- **Task 7 verdict (2026-12-05):** fit-message pin timing **retired with
  evidence** — no code change; the four fit pins are green at HEAD and the
  unpinned arg() cap trap re-ran right. The other four landed: lexer INT_MAX
  guard (`kiln: lexer saturation guards INT_MAX, not one digit early`, the
  Critical folded into this task), append_int negative digits (`... builds
  digits negatively - INT_MIN prints whole`), dead NLet arm retired
  (`kiln: retire the structurally unreachable NLet arm in emit_expr`), and
  static-after-fn reworded, rejection kept per owner ruling (`kiln: a static
  named before its declaration says so`; san_kiln's stale run count folded
  in as its own tools: commit).
- **append_int-at-milestone — LIVE; IS the "INT_MIN prints -0" papercut
  (mapping: same item, not a fifth).** The milestone reading dies:
  termprog.kiln never hand-rolled digits — it used put_int from its
  creation (`5f153ca`). The defect is append_int itself (prelude.kiln:12-
  27): for INT_MIN, `0 - m` wraps back to INT_MIN, the p-loop leaves p=1
  and one digit `48 + INT_MIN` truncates to '0' — pinned in the file's own
  comment as "terminates honestly" but unfixed. Repro at HEAD:
  `put_int(1073741824 * 2)` prints `-0` (INT_MIN as a literal is
  unreachable, see the lexer finding below). No case pins it (appendint
  covers 42 and -7 only). Minimal fix: after the negate, if m is still
  negative (the INT_MIN wrap), append the digits of `0 - m / 10` (which
  fits) and push the last digit `48 - m % 10` — or equivalent; Task
  7's call. Pin: extend appendint.kiln's `## expect:` with the INT_MIN leg
  (regenerates nothing else; prelude_img regen leg of make check catches
  the stale image).
- **static-after-fn clash — LIVE; IS the "static-in-fold says `no such
  name`" papercut (mapping: same item).** A static declared after a fn
  that references it is false-rejected: `fn f() { n = 7; ... } int n;`
  says `no such name 'n'` twice (and for a `buf b` the same), while the
  same program with the static first compiles and prints 7. Not a layout
  clash and not a silent miscompile — a wrong-message false rejection:
  names bind at PARSE through stat_find (parse.c:469, plus 375/690/704),
  which only knows statics registered so far, while fn-to-fn forward calls
  are legal by design (name-based emit resolves later) and consts have
  their own `is not defined before this const` wording. Minimal fix: hoist
  file-scope static registration above the fn-body parse (a first pass
  registering statics/structs before any body is parsed) so a fn may name
  a later static — safe, statics live from program start and the
  reachability compaction already runs post-mark; if the rejection is kept
  instead, the message must say `declared later in the file`. Pin: a new
  staticfwd.kiln (compile + run `7`), or an err_ message case; check_edit
  untouched either way.
- **Incidental find, NOT one of the four — CRITICAL, Task 7 should take it
  first: the lexer saturates valid ints.** lex.c:92, `if (v > 199999999) {
  v = 200000000; }` (guard from `5b552b9`): every literal in
  [2000000000, 2147483647] silently compiles to 200000000 — `put_int(
  2147483647)` prints `200000000`, `2147483647 / 1000000000` folds to 0,
  2000000001/2100000000 all print `200000000`, while 1999999999 prints
  right. It is the same overflow-guard family the guard's comment promises
  ("saturates rather than wrapping") but the threshold kills a whole valid
  band and the fill is an intermediate, not INT_MAX. Minimal fix: saturate
  only on true overflow (`v > 214748364 || (v == 214748364 && c > '7')` →
  2147483647). Pin: put_int(2147483647) prints its own digits (new case or
  folded into appendint.kiln). No corpus literal reaches 2e9 today, so
  goldens stay put.
- **pool/reserve vs the four (one line each, no fix):** routing — they are
  NCall pseudo-builtins dispatched at emit_call:662-663 before the 583 arm,
  untouched by nit 1; fit — reserve jumps to get_oom (fixed string, no
  %d), pool pays its own two conditional messages, neither uses
  fitfmt/get_fit/get_dyfit; append_int/lexer — a `pool(N)` or `reserve(&b,
  N)` literal in [2e9, INT_MAX] silently receives 200000000 as pure
  collateral of the lexer finding, nothing intrinsic; static-after-fn — a
  reserve target `buf` declared late hits the generic false rejection, and
  pool()'s state words are compiler-appended .Ldata words, not user
  statics, so nothing special.

## Current state (Phase 4c complete)

The pool, the bigfile and the hygiene backlog are all closed; the port and the
C editor agree at 300 KB on hardware.

- What landed (branch `kiln-4c`, spec `2026-12-04-kiln-phase4c-pool-and-hygiene-design.md`,
  plan `2026-12-04-kiln-phase4c-pool-and-hygiene.md`, ledger
  `.superpowers/sdd/2026-12-04-kiln-phase4c-pool-and-hygiene/progress.md`,
  commits `16ac2b6`..`64c4728` (18), all tasks review clean):
  - **pool:202:i / reserve:203:Mi** (C-parity: pool(n) allocates from DGROW at
    the gap ceiling; gap exactly 262144 = C's edit `malloc(size+262144)` slack;
    board ceiling 6 MiB vs port peak 1,676,286 at 300 KB = 4,615,170 spare;
    RUNTIME_ROOM 65536 stays; reserve is one-step, overlap-safe: target block
    is the caller's, DGROW advances, no region rewinds DGROW, no-free ruling).
    Conditional emission: pool() only when named (lit_walk walk-set == emit-set
    verified by adversarial compiles, no phantom pool users).
  - **bigfile both-leg proof**: streams 8001 B byte-equal, fetched save
    300031 B == b'X' + generated (computed, never blessable), GREEN twice
    ~78 s per dual-leg run, 16 cases board, 13+3 SKIP PC.
  - **the literal check error** (Task 5): bare string at builtin-`i` rejected
    at compile; contract-level, zero codegen; suite 111 → 121 (ten new:
    err_litputchar, err_litexit, pooluse, poolmove, reserve, reservenoop,
    intmax, err_intmaxarr, err_staticlate, err_staticstore).
  - **the five Task-7 items**: (A) lexer INT_MAX guard (lex.c:92-94 saturated
    2e9..INT_MAX to 2e8, Critical; fixed to true overflow guard, zero goldens
    moved because no corpus literal reaches 2e9); (B) append_int negative
    digits — INT_MIN prints whole (13 goldens moved, all reach append_int;
    kL renumber in appendint.kiln); (C) dead NLet arm removed from emit_expr
    (structurally unreachable, zero bytes); (D) static-after-fn reworded
    `declared later in the file` (rejection kept, matches C); (E) san_kiln
    docstring de-numbered (stale "222 runs" → describes the pattern).
  - **the fit-message pin timing**: retired — DEAD, not reproducible; all four
    fit pins green at HEAD, the unpinned arg() cap trap re-ran right.
  - **three papercuts closed**: bare-literal-at-builtin-`i` (Task 5), static-in-fold
    says `no such name` → reworded (Task 7), INT_MIN prints `-0` (Task 7).
- Gates at head `64c4728` (2026-12-05, all green):
  `check_edit.py --pc` ok 13 (3 SKIP); `check_kiln.py --pc` ok 121;
  `check_make.py --pc` ok 57; `make check` rc 0; `check_ref.py` different: 0;
  `san_kiln.sh` 242 runs, hits: 0; `soup_kiln.py --cases 300 --seed 20261205`
  0 hits 0 timeouts; `check_edit.py --board` FULL 16/16 GREEN TWICE (the
  phase's double-sweep ruling, bigfile dual-leg ~78 s); `check_make.py --board`
  ok (kiln leg byte-identical); `--selfhost` SEVEN tools IDENTICAL INCLUDING
  kiln 150203 B (mandatory re-run this phase, kiln sources changed);
  `root/bin/kiln.bin` sha256 `d92d7359` 150203 B forced double-build identical;
  `root/bin/editk.bin` `b08887be` 37819 B; goldens: `tests/edit/golden` empty
  diff since `4572419`; `tests/kiln/golden` net delta: 5 added (pooluse.s
  poolmove.s reserve.s reservenoop.s intmax.s) + 10 modified (the 13
  append_int-legit movers minus 3 that were branch-new); no other changes.
- Bench state left behind: kernel = HEAD bin; telnetd 2323/sesame running;
  board ip 192.168.1.150; board `/bin` has current edit.bin, editk.bin,
  basic.bin from the check_edit staging; no scratch files remain.

## Current state (Phase 4d complete)

The last code-traced-equal legs carry goldens; the reserve cursor cannot wrap.

- What landed (branch `kiln-4d` cut from main `478ee02`, spec
  `2026-12-05-kiln-phase4d-test-debt-design.md`, plan
  `2026-12-05-kiln-phase4d-test-debt.md`, ledger
  `.superpowers/sdd/2026-12-05-kiln-phase4d-test-debt/progress.md`, spec `ecf2ac1`,
  plan `addd728`, commits `59f47db`..`ad533b5` (3 implementation tasks), all review
  clean, ZERO code/test changes at the gate close-out):
  - **rmbasexit un-marked** (Task 1 `59f47db`): `## board-only:` gone, first PC
    golden blessed — `.out` 1200 B with the glued ` (exit 1)` note at byte offset
    641 (space-led, 0-based; the editor's tail after basic's FILE-mode reject), `.post0` 8 B, `.rc`
    `0` (the CHILD exits 1, the editor still exits 0). One corpus change closes
    BOTH 4b1 deferrals: the `^R` exit-N leg at PC, and basic-on-board `^R` — the
    board sweep now compares both board legs against the blessed PC golden,
    strictly stronger than the old board-only dual-leg equality. No fallback was
    needed: both board legs matched the golden, twice.
  - **`## gen:` width guard** (Task 2 `99ec979`): width < 10 refuses at parse
    naming the constraint (the `'%08d '` prefix is already 9 columns + newline;
    smaller widths would silently emit over-width lines). Refusal precedes every
    mode's staging/serial — a bad config never touches the board.
  - **the reserve absurd-n guard** (Task 3 `ad533b5`): one `blo.w kL<oom>`
    adjacent to the `subs r1, r1, r0` in `emit_reserve` sends an absurd `n` to the
    SHARED pool OOM (`kiln: out of memory`, exit 1, empty stdout). RED was silent
    corruption: `reserve(&mut t, 2000000000)` committed the wrapped cursor, exited
    0 printing 2000000000, a later push segfaulted (qemu rc 139) — the meet cmp
    cannot see a wrapped cursor, it lands high and still "fits". Goldens:
    `reserve.s` +1, `reservenoop.s` +2, `reserveoom.s` new, blo lines only.
    The brief's 3000000000 pin was VACUOUS — the lexer saturates past-INT_MAX
    literals to 2e8 (lex.c:93-99), which the meet check already rejects honestly;
    the pin is 2000000000, INT_MAX's neighbour.
- Gates at head `ad533b5` (2026-12-05, all green):
  `check_edit.py --pc` ok 14 (2 SKIP: bigfile, nawsresize); `check_kiln.py --pc`
  ok 122; `check_make.py --pc` ok 57; `make check` rc 0; `check_ref.py`
  different: 0; `san_kiln.sh` 244 runs, hits: 0; `soup_kiln.py --cases 300
  --seed 20261206` (fresh seed) 0 hits 0 timeouts; `check_edit.py --board` FULL
  16/16 GREEN TWICE, sweep logs byte-identical (the double-sweep ruling:
  editk.bin bytes changed at `ad533b5`); `check_make.py --board` ok; `--selfhost`
  SEVEN tools IDENTICAL INCLUDING kiln 150235 B 15.7 s (mandatory re-run, emit.c
  changed); `root/bin/kiln.bin` sha256 `650e68f6`, `root/bin/editk.bin`
  `775bf3ff` 37835 B; goldens audit `478ee02..HEAD`: `tests/edit/golden` only the
  three rmbasexit files added, `tests/kiln/golden` only reserve.s/reservenoop.s
  modified + reserveoom.s added, nothing else.
- Forward-looking (recorded, out of scope): the prelude's push-doubling
  `subs r2, r2, r0` has NO equivalent borrow guard — unreachable without a
  corrupt len >= 2^30, but a future hardening phase may want the symmetry.
- Bench state left behind: console reclaimed, shell prompt responsive; no
  `/tmp/edittest` scratch on the board; telnetd 2323/sesame running; board ip
  192.168.1.150; board `/bin` has current edit.bin, editk.bin, basic.bin.

## Current state (Phase 5 complete)

The ergonomics that made the first real program limp are retired — bitwise operators
and prelude `put_chunk`, and programs that never use them did not move a byte.

- What landed (branch `kiln-5` cut from main `c0a98d8`, spec
  `2026-12-05-kiln-phase5-ergonomics-design.md`, plan
  `2026-12-05-kiln-phase5-ergonomics.md`, ledger
  `.superpowers/sdd/2026-12-05-kiln-phase5-ergonomics/progress.md`, spec `9438ff9`,
  plan `4bef610` + the pins fix `0b9f431`, commits `6feab31`+`3516a4b` `e6a58f3`
  `176c6ac` `1251a2c` (4 implementation tasks), all review clean, ZERO goldens moved
  at the gate close-out):
  - **bitwise operators** (Tasks 1-2 `6feab31`+`3516a4b`, `e6a58f3`): `& | ^ << >> ~`,
    C precedence and C signedness. `| ^ << >> ~` are new tokens; **`&` reuses the
    borrow token `TRef` by position** — `bin_prec` is consulted only after a complete
    operand while both borrow sites read `TRef` where an operand or parameter
    starts: structural separation, zero lexer change (the reviewer's hostile
    sentence `a & &mut b` parses as `a & (&mut b)`, coherent). Ladder: TOr 1,
    TAnd 2, `|` 3, `^` 4, `&` 5, `==`/`!=` 6, relational 7, shifts 8, `+`/`-` 9,
    `*` `/` `%` 10 — internal numbers, never emitted. Emits `ands orrs eors mvns
    lsl.w asr.w` (REGISTER shifts, `n` is runtime; pre-verified byte-identical
    against the GNU oracle). `check.c` untouched (NBin/NUn are already scalar,
    bitwise inherits). Two silent-fallthrough traps avoided: the NUn arm's `!x`
    tail, the NBin arm's terminal `ge`.
  - **Pins truth**: precedence pins must be UNPARENTHESISED — inner parens force the
    grouping and the pin then passes under ANY precedence (the plan's first pins were
    value-symmetric; caught at review). The signedness pin is a PAIR, `(-7) >> 1`
    is `-4` against `(-7) / 2` is `-3` (`(-8) >> 1` distinguishes nothing).
    `bitand.kiln` proves mask + precedence + a live `bump(&mut x)` borrow in ONE
    compilation — the coexistence pin.
  - **prelude `put_chunk`** (Task 3 `176c6ac`): `fn put_chunk(&mut b, int fd,
    int from, int n) -> int` tiles `b[from..from+n]` through `write` in ≤512-byte
    steps via the prelude static `buf wscratch` — push, never index-write (the
    `pnum` precedent; unreserved index-writes are UB here). `edit.kiln`'s local
    helper, `buf sc` and its `reserve` are gone; the heap-budget comment now counts
    the prelude's scratch. Reachable-only is why unreaching programs' goldens never
    moved. **DROPPED (owner ratified): the `arg`-terminator helper** — a prelude
    body naming `arg` flips `needsargs` (a NAMING gate, checked over the whole
    prelude regardless of reachability) and grows EVERY program's main preamble +
    two `.Ldata` words, moving the entire golden set; the gate keys on the resolved
    call node, so comment text can never fire it.
  - **the editor dogfoods** (Task 4 `1251a2c`): `% 65536` / `/ 65536` became
    `& 65535` / `>> 16` at both sysinfo-unpacking sites — an identity because the
    packed halves are non-negative by construction (`kernel.ino:789` packs
    `width | height << 16`; telnetd guards positive). `isbas()` keeps its letter
    pairs (exactly C's `| 32` accept sets, recomputed over 0-255); its stale
    "no bitwise or" note is retired COMMENT-ONLY, proven by `editk.bin` sha
    identity across a rebuild.
- Gates at head `1251a2c` (2026-12-05, all green): `check_kiln.py --pc` ok 124
  (+`bitops` +`bitand`); `check_edit.py --pc` ok 14 (2 SKIP); `check_edit.py
  --kiln` ok 14 byte-equal; `make check` rc 0 (incl. the prelude stale-image leg);
  `check_ref.py` identical: 38, different: 0; `san_kiln.sh` 248 runs, hits: 0;
  `soup_kiln.py` 3000 cases fresh seed 20261207, 0 hits 0 timeouts;
  `check_edit.py --board` FULL 16/16 GREEN TWICE with byte-identical sweep logs
  (the double-sweep ruling: `editk.bin` bytes changed; the NAWS cases are
  `resized()`'s only real coverage, the board legs its definitive test);
  `--selfhost` SEVEN tools IDENTICAL including kiln 152223 B 15.9 s (sorted order,
  prelude_img regen included); `root/bin/kiln.bin` sha256 `7170c3f0` 152223 B,
  `root/bin/editk.bin` `227f09f8` 37865 B; goldens audit `c0a98d8..HEAD`:
  `tests/edit/golden` EMPTY, `tests/kiln/golden` only `bitops.s` + `bitand.s`
  added.
- Forward-looking: the region-`let` sibling-rename friction is the last `0m` item
  and gets its own phase (it touches the phase-3 move checker's shadow/poison
  invariants); the `arg`+push-0 duty stays as the documented contract
  (dropped-with-cause: `needsargs`, above); recorded minors: `tok_name` says
  "an operator" for the five new tokens, and `&` vs `==`/`<<` levels plus
  `&mut x & mask` are unpinned coverage notes.
- Post-integration hardening (`77526a8`, reviewed clean): both named silent-fallthrough
  arms now REFUSE — the NUn arm ends in an explicit `TNot` row + `kerr`, the NBin arm
  in an explicit `TGe` row + `kerr("internal: this binary op has no emit row")`, so a
  future operator token without an emit row is a loud kiln bug, not a silent `ge`
  compare. Byte-identity proven live (124 goldens unmoved, `editk.bin` still
  `227f09f8`); san 248 runs 0 hits; soup 3000 fresh seed 20261208 0/0; `--selfhost`
  SEVEN IDENTICAL on the board cc, kiln 152443 B (+220 B = the two guards);
  `root/bin/kiln.bin` is now sha `ea2e6d2b`.
- Bench state left behind: telnetd 2323/sesame running; board ip 192.168.1.150;
  board `/bin` carries current `edit.bin`, `editk.bin`, `basic.bin` (the harness
  re-puts them every run); `--selfhost` left its `/src/*2.bin` artifacts, as always.

## Current state (Phase 6 complete)

One live binding per name: closing a block or region frees the name for reuse —
and `0m`'s last friction item, the sibling-region rename, retires with it. The
renames are now EXPRESSIBLE; `edit.kiln` itself was not rewritten (not this phase).

- What landed (branch `kiln-6` cut from main `47a13b0` — the two spec commits are
  branch ancestors, so the merge is a fast-forward — spec
  `2026-12-06-kiln-phase6-region-let-design.md` (`ff9ce71` + the builder-check
  fix `47a13b0`), plan `2026-12-06-kiln-phase6-region-let.md` (`b964a28`), ledger
  `.superpowers/sdd/2026-12-06-kiln-phase6-region-let/progress.md`, commits
  `2dd5302` `186edbf` `2456b3b` (2 implementation tasks) + `c5f8cd3` `7613af6` (the final-review fix wave), all review clean):
  - **the rule**: one LIVE binding per name. Closing a block/region frees the
    name; shadowing a LIVE name (parameters included) and same-block
    redefinition stay refused; a CLOSED binding stays RESOLVABLE — today's
    read-after-block looseness and the region diagnostics are deliberately
    preserved, not hardened.
  - **parser** (Task 1 `2dd5302`, 14 cases): `Sym.closed` field; `sym_find`
    answers the NEWEST match so a reused name resolves to the fresh binding;
    new `sym_live` — the shadow gate sees only live bindings; `parse_block(int
    close)` stamps `closed` on the region's bindings at exit, five callers
    pass the close point; the `let` redefinition gate is live-only.
  - **checker** (Task 2 `186edbf` + `2456b3b`): `mv_reset` — a re-binding path
    that completes without `mv_bind` clears a stale MOVED entry (name back
    LIVE, `mvline` 0, depth `regchkn`). The honest mechanism story: design
    Mechanism 4 predicted TWO stale-MOVED sites; the implementer's audit over
    every NLet path found the clone-array path as a third, and the controller
    ruled the spec's PRINCIPLE ("every NLet path completing without `mv_bind`
    clears a stale entry") over the plan's enumeration — `mv_reset` landed at
    THREE sites: the scalar tail, `NArrNew`, the NClone-array-else. The design
    got the principle right and the inventory wrong. The array-ALIAS shape
    needs no clear: arrays cannot be moved at all — the permanent refusal is
    `err_arrmove`'s law (probe-documented).
  - **corpus**: 19 new cases (124 to 143) — 15 with goldens (fourteen `reuse_*`
    + `shadowstatic`), 4 refuse-only (`err_bufclosed`, `err_closeduse`,
    `err_paramlet`, `err_shadowlive`); the final-review fix wave added the last
    three (`reuse_looprebind`, `reuse_loopesc`, `reuse_movedarr`).
- Gates at head `7613af6` (2026-12-06, all green): `check_kiln.py --pc` ok 143;
  `check_edit.py --pc` ok 14 (2 SKIP: bigfile, nawsresize, board-only);
  `check_edit.py --kiln` ok 14 byte-equal (same SKIPs); `make check` rc 0;
  `check_ref.py` identical: 38, different: 0 (cc untouched); `san_kiln.sh`
  286 runs, hits: 0; `soup_kiln.py` 3000 cases fresh seed 20261211, 0 hits
  0 timeouts; goldens audit `47a13b0..HEAD`: `tests/edit/golden` EMPTY,
  `tests/kiln/golden` additions ONLY — 15 files, 4304 lines, zero `M` lines;
  `root/bin/editk.bin` sha256 `227f09f8` 37865 B (unchanged — no editor or
  prelude surface moved), `root/bin/kiln.bin` moved to `d872caf1` 153707 B;
  board legs with the owner's go-ahead: `--selfhost` SEVEN tools IDENTICAL
  incl. kiln 153707 B 15.9 s, `check_edit.py --board` FULL 16/16 GREEN TWICE,
  sweep logs byte-identical.
- Deferred minors (phase-7/roll-up list, none blocking): `sym_live`/`sym_find`
  loop duplication kept as the house pattern (ruling); the refused array-alias
  `let`'s silent-0 follow-up noise (pre-existing); `parse_block`'s dead
  snapshot walk when `close == 0`. RETIRED by the final-review fix wave: the
  `mv_reset` gap (mirrored `mv_bind`'s three writes but not the guarded
  `mvbody` loop line — claimed unreachable above, that was FALSE: a re-binding
  at the loop body's top after a region move falsely reported "use after
  move", and a break-escaped move did the same through the sticky `mvesc`;
  found late, by the final seat, not by the task seats) — fixed under
  `mv_bind`'s guard, both clears, pinned by `reuse_looprebind.kiln` and
  `reuse_loopesc.kiln`.
- `0m`'s friction list is CLOSED — region-`let` was its last item. The board
  legs ran at head with the owner's go-ahead (numbers above): SEVEN IDENTICAL
  selfhost, board parity 16/16 twice byte-identical.
- Bench state unchanged since phase 5: telnetd 2323/sesame running; board ip
  192.168.1.150; serial `/dev/ttyACM2`; board `/bin` carries current
  `edit.bin`, `editk.bin`, `basic.bin` (the harness re-puts them every run);
  `--selfhost` left its `/src/*2.bin` artifacts, as always.

## Current state (Phase 7 complete)

Value-semantics aggregates: struct fields are byte ranges in the root's block,
a place is (root, offset), an array carries an element byte size — and `0k`'s
"deliberately later" line (arrays of structs, nested structs, compound fields)
closes with this phase.

- What landed (branch `kiln-7` cut from main `0ce7e69` — the spec `36b84df` and
  plan `0ce7e69` are main's own tip commits, so the merge is a fast-forward —
  spec `2026-12-06-kiln-phase7-aggregates-design.md` (`36b84df`), plan
  `2026-12-06-kiln-phase7-aggregates.md` (`0ce7e69`), ledger
  `.superpowers/sdd/2026-12-06-kiln-phase7-aggregates/progress.md`, commits
  `18db956` `83b5d37` `7fb3e9c` (3 implementation tasks) + `e95b0f8` `106d820`
  `5077ae0` (one fix wave per task) + `1944b10` (the dogfood — executed BEFORE
  the close-out by controller order-swap ruling) + the close-out `760fc17`
  + the final-review fix wave `da5d649` `71ebf77`, all review clean):
  - **the rule**: value-semantics aggregates. A struct field is a byte range in
    its root's block; a place is (root, offset) and reads and stores reach
    through the root; an array carries its element byte size and its elements
    are places. Region-owning fields are refused by law — struct fields are
    scalars and nested structs only (no `buf`, no array inside a struct).
  - **builder check** (before code, folded into the spec at `36b84df`): it
    REFUTED two of the spec's mechanism sketches and DELETED a phantom change —
    the NArrNew `s` stamp (`parse_let` overwrites `s`, so the element name
    rides `s2`); the "byte/int-only `val`" (`val` is live sizing math and
    becomes the element byte size); and `emit_bounds` already checked element
    counts, so its "fix" was no change at all. A THIRD correction rode the same
    trail at the final review: the spec's parser bullet claimed bare nested
    literals exist only at binding positions, but Task 1's execution falsified
    it — they already parsed at argument positions, its parse step was a NO-OP,
    and the real work was the CHECK/EMIT recursion (both spec sites corrected).
  - **nested fields** (Task 1 `18db956` + fix wave `e95b0f8`, 8 cases, 143 to
    151): byte-offset layout, nested literals, paths read through the root.
    The fix wave retired the review's C1: the STORE side was left on slot
    positions while loads read byte offsets — a one-level `o.n = 9;` on a
    struct with a nested field before the scalar SILENTLY corrupted (printed
    `5 9`); one stamped-Sym offset walk now serves load and store, pinned by
    `nested_write_order`. And C2: the kind-11 collision (`KConst` vs
    `KArrStruct`) carried a false "never meet" comment — fixed with a
    dedicated `Sym.isconst` guard and an exhaustive audit of all 23 KConst
    reader sites.
  - **path writes** (Task 2 `83b5d37` + fix wave `106d820`, 8 cases, 151 to
    159): chained stores, whole-place literal stores, borrows of places. The
    fix wave retired the review's C1 (place borrows lent the ROOT's byte count
    — `write(1, &o.i, 12)` on an 8-byte place ran; the length law now follows
    the terminal Sym at both ruled sites, plus a compile refusal for an
    over-length LITERAL at a place-only borrow, `err_borrowlen`) and its I1
    (place-store literals built word-by-word into the destination — torn reads
    (`o.i = Inner { o.i.y, o.i.x }` printed `2 2`); now TWO-PHASE: every word
    pushed first (`emit_pstore_words`), then stored, pinned by
    `nested_torn_store`).
  - **arrays of structs** (Task 3 `7fb3e9c` + fix wave `5077ae0`, 9 cases, 159
    to 168): element byte sizes in `val`, element places, clone and lend at
    struct width. The fix wave retired the review's C1: the runtime fit tail
    REGRESSED the length law for COMPUTED counts (the `sdef` product fired for
    non-array kinds — `movw #144` squared a 12-byte struct's limit); it now
    sizes the TERMINAL NODE (`NDot` → field bytes, `NIndex` → element bytes,
    bare name → root with the product gated on the array kind), pinned with
    the computed-count trap case `err_borrowlen_runtime`.
  - **final-review fix wave** (`da5d649` + `71ebf77`): the whole-branch seat
    found a fourth soundness bug that every task pin missed because every
    goldened literal word was a CONSTANT — a computed word inside a
    whole-element place store clobbers `r1` (the `NBin` emit pops it), and the
    element-place pop-walk then stored its words through the stale stash:
    `a[i] = P { Q { 40 + 2, 4 }, 9 };` with a runtime `i` SIGSEGVs (the
    constant-word control passed — the pin blind spot). On the board this
    class is an unbounded PSRAM write, not a trap. The walk now RELOADS the
    stash after the words (`ldr r1, [sp, #d->size]` — the word-granular
    layout law makes the stash offset exact; the reviewer verified the
    arithmetic at 3-, 5- and 6-word shapes and stack balance across loop
    iterations), the field `addw` lands after the reload, and the computed-
    word legs extending `arrstruct_store` pin it (its golden moved — a
    same-phase golden, insertion-only). The same wave corrected the spec's
    falsified parse claim (the third correction, above).
  - **the phase's lesson, condensed**: the builder check refuted the spec
    BEFORE code (phase 6's "principle right, inventory wrong" precedent,
    repeated), and all THREE task reviews caught a real soundness bug in their
    layer before it could merge — silent store corruption (T1), a torn write
    and a lending-law hole (T2), a length-law regression (T3) — and the FINAL
    review caught a fourth that every task pin missed because each goldened
    literal word was a constant: the clobbered element-place base (the
    final-review fix wave, above). Whole-corpus
    byte identity was independently re-verified twice by reviewers against
    base-built compilers (0 asm diffs; "stronger than asked").
  - **dogfood** (Task 5 `1944b10`): the sibling-region renames phase 6 made
    EXPRESSIBLE but left unwritten retire from `edit.kiln`'s dispatch — the
    `^K`/`^C` append temporaries `ka`/`kc` both become `app`, the `KPGUP`/
    `KPGDN` loop counters both become `i`. The retune emitted a BYTE-IDENTICAL
    `editk.bin` (names are compile-time-only, the slot count is unchanged) —
    measured fact at this head, stronger than stream parity.
  - **corpus**: 25 new cases (143 to 168) — 13 with goldens (eight `nested_*`
    incl. the torn-write and write-order pins, four `arrstruct_*`, plus the
    runtime-trap `err_borrowlen_runtime`), 12 refuse-only (`err_arrbig`,
    `err_arrstructfwd`, `err_borrowlen`, `err_borrowstore`, `err_elemlet`,
    `err_fieldfwd`, `err_fieldkind`, `err_litfield`, `err_place_scalar`,
    `err_placelet`, `err_sdefmismatch`, `err_structscalar`).
- Gates at head `71ebf77` (2026-12-06, all green, re-measured after the
  final-review fix wave): `check_kiln.py --pc` ok 168;
  `check_edit.py --pc` ok 14 (2 SKIP: bigfile, nawsresize, board-only);
  `check_edit.py --kiln` ok 14 byte-equal (same SKIPs); `make check` rc 0
  (pipefail); `check_ref.py` identical: 38, different: 0 (cc untouched);
  `san_kiln.sh` 336 runs, hits: 0; `soup_kiln.py` 3000 cases fresh seed
  20261213, 0 hits 0 timeouts; goldens audit `0ce7e69..HEAD`: `tests/edit/golden`
  EMPTY, `tests/kiln/golden` additions ONLY — 13 files, 10004 lines, zero `M`
  lines (the pin's own golden `arrstruct_store.s` moved inside the wave that
  extended its program — same-phase, insertion-only, verified twice);
  `root/bin/kiln.bin` moved to `1ee9e825` 168099 B (the compiler rebuilt with
  the wave's reload); `root/bin/editk.bin`
  `227f09f8` 37865 B — SURVIVED the whole phase including the dogfood and the
  fix wave, measured identical at this head. Board legs DONE at head with the
  owner's go-ahead (2026-12-06, `/dev/ttyACM2`): `check_toolchain.py --selfhost`
  SEVEN tools IDENTICAL — cc 230296 B 37.8 s, as 81668 B, ld 23777 B, ar 14603 B,
  nm 9453 B, objdump 41538 B, kiln 168099 B 17.3 s (the board's own cc rebuilds
  the changed compiler byte-identically), and the board-built `cc2.bin` passes
  test4..test12/test15; `check_edit.py --board` FULL 16/16 GREEN THREE times —
  one `clipboardblock` C-leg flake across the three sweeps (post data absent on
  the first pass, recovered by the harness's built-in retry inside the same
  sweep), the two captured full logs identical apart from that inserted retry
  trace.
- Deferred minors (roll-up list, none blocking): diagnostic order on
  doubly-wrong place stores (`in` reported before the sdef mismatch); the
  `o.i = q;` wording ("wants a value of type" while holding one — the real law
  is literal-only); the place-only-vs-whole-name literal-length compile
  asymmetry (the place-only leg refuses, the whole-name leg stays runtime-trap
  by decision — unifying would move the `oobint`/`ooblen` runtime-trap pins);
  the pre-existing whole-name-under-length stat-M gap (arrays-only rule); dead
  `var_base` before `emit_eaddr`; the `len (expr)` wording quirk; the
  `a[i][j]` store "no such name" misreport family; kind-11 doubling stays a
  documented footgun (`isconst` guards + the `kiln.h` comment, no renumber);
  `err_litfield`'s wrong-sdef leg unpinned; `check_call`'s sprintf duplication
  (house style); the final review's shipped trio (a `&a[i].t` syscall lend with
  a COMPUTED count rests on inspection, `&a[i]` is pinned; the clone-refusal
  two-family wording — parse's "clone wants a name to copy" vs check's "clone
  wants a buf, struct or array"; a place at a call-argument position unpinned);
  plus the phase-6 carry-overs unchanged (`sym_live`/`sym_find`
  loop duplication, the refused array-alias `let`'s silent-0 noise,
  `parse_block`'s dead snapshot walk when `close == 0`).
- Bench state unchanged since phase 5: telnetd 2323/sesame running; board ip
  192.168.1.150; serial `/dev/ttyACM2`; board `/bin` carries current
  `edit.bin`, `editk.bin`, `basic.bin` (the harness re-puts them every run);
  `--selfhost` left its `/src/*2.bin` artifacts, as always. The board's
  `/src/kiln` now carries the phase-7 source set (refreshed by the selfhost leg).

## Current state (Phase 8 complete)

Value through return: `-> T` checked at parse, structs return BY VALUE
(caller-pushed destination word, callee parks it at the prologue from
`[r7, #8]`, every return shape emits into it), borrow returns only under
`-> &T`, and the deferred-minors roll-up retires what it can without moving
a golden.

- What landed (branch `kiln-8` cut from main `ab38532` — spec
  `2026-12-06-kiln-phase8-value-returns-design.md` (`f108457`) + the
  roll-up-list correction `92a50ec`, plan `ab38532`, ledger
  `.superpowers/sdd/kiln-8/progress.md`; commits `a3f203a` (Task 1: the
  return-type law at parse, borrow/escape rules) + `6cf4492` (Task 2: struct
  return by value, bind-first law, poison at the return line) + `f17e6e6`
  (Task 2 fix wave) + `2ea71e5` `754544e` `051a4ea` (Task 3: the roll-up in
  three batches — wording, the `parse_block` close-gate, the review trio's
  pins) + this close-out, all review clean):
  - **builder check / correction trail**: the rollback-rebuilt spec's roll-up
    list named items this codebase does not have (no `FNeg`/BNEL pair, no
    `NModU`); `92a50ec` rebuilt it against the record — the binding list is
    HANDOVER `0s`/`0r`'s deferred minors with retire/stay rulings. The Task 2
    review's M2 then caught a grammar-vs-check mixup: a dead `mk().x` guard
    in check where PARSE already refuses the field shape — `f17e6e6` deleted
    the guard and corrected the spec sentence inline (parse-for-field,
    check-for-index). Close-out folded the last two corrections: the
    prologue formula (`[sp, #4*nargs]` contradicted the caller-pop ABI — the
    built truth reads the destination at `[r7, #8]` right after
    `push {r7, lr}`/`mov r7, sp`, the review's M3) and roll-up item 3's
    "dead" `var_base`, which STAYED: the `subw`/`ldr` pair it feeds is inside
    golden `arrstruct_place.s` (skip-mutant moved exactly those 4 lines), and
    the no-golden-move law outranks the retirement.
  - **the phantom-dispatch lesson** (control rule adopted): a toolless child
    reported a complete fake success (fake sha, fake gates). Since then an
    agent report is believed only after git + gate verification in the
    worktree, and every dispatch carries a tool probe + honesty clause.
  - **roll-up result**: items 1, 2, 4, 5, 6a-c, 7 retired with pins (suite
    210 to 224: the return-shape/goldened families rode Tasks 1-2); the M1
    cascade (refuse-path stamp hole — struct syms were stamped only on the
    NLet SUCCESS path, so a refused non-innermost `let` poisoned follow-up
    reads) was folded into the Task 3a wording batch: the refuse path now
    stamps kind/size/sdef like the array shape. Item 3 STAYED (above); the
    STAY list otherwise unchanged.
- Gates at head `051a4ea` (2026-12-07, all green; the records commit sits on
  top per the order ruling — every number measured at the true final code
  head): `check_kiln.py --pc` ok 224; `check_sh.py --pc` ok 7;
  `check_edit.py --pc` ok 14; `check_edit.py --kiln` ok 14 byte-equal;
  `make check` rc 0; `check_ref.py` identical: 38, different: 0 (cc
  untouched); `san_kiln.sh` 448 runs, hits: 0; `soup_kiln.py` 3000 cases
  fresh seed 20261214, 0 hits 0 timeouts; `root/bin/kiln.bin` moved to
  sha256 `5a81bee5` 181487 B; `root/bin/editk.bin` `227f09f8` 37865 B
  UNCHANGED — the dogfood holds: the kiln port needs no struct return,
  `edit.kiln` stayed unedited. Whole-phase goldens audit (`ab38532..HEAD`):
  8 new `tests/kiln/golden` files (`retvalue` `retlit` `retbyte` `retunit`
  `retelem` `retborrow` `ret_fieldplace` `ret_paramfield`), zero `M`,
  `tests/edit/golden` EMPTY.
- Board legs DONE at head, one at a time (owner go-ahead):
  `check_toolchain.py --selfhost` SEVEN tools IDENTICAL INCLUDING kiln —
  the board's own cc rebuilt kiln 181487 B in 18.3 s byte-identically (cc
  230296 B 28.0 s, as 81668 B 10.8 s, ld 23777 B 2.8 s, ar 14603 B 2.1 s,
  nm 9453 B 1.7 s, objdump 41538 B 4.4 s), and the board-built `cc2.bin`
  passed test4..12/15 (10/10). `check_edit.py --board` FULL 16/16 GREEN on
  the first sweep — no flake, no re-sweep. Bench incident on the first
  attempt, recorded honestly: the board was running a FOREIGN vendor
  WiFi/BLE demo (the kernel had been reflashed over); the agent correctly
  STOPPED instead of flashing over unknown firmware; with the owner's
  approval the T2DOS kernel went back (UF2, flash fs survived) and the legs
  ran clean. Bench state left: telnetd 2323/sesame running, board ip
  192.168.1.150, board `/bin` current (`edit.bin`/`editk.bin`/`basic.bin`
  re-put by the harness), `--selfhost` left its `/src/*2.bin` artifacts as
  always, `/src/kiln` now carries the phase-8 source set.
- Deferred minors remaining: item 3 (the `var_base` pair) measured-STAY —
  golden-moving era; the phase-7 STAY list unchanged (place-only-vs-whole-
  name literal-length asymmetry, whole-name-under-length stat-M gap,
  kind-11 doubling footgun, `sym_live`/`sym_find` duplication, refused
  array-alias `let` silent-0 noise); plus: no return EXPRESSIONS beyond the
  named/literal/forward shapes yet (`return f(x).i;`-style composites stay
  out, arrays never travel).

## Current state (Phase 9 complete)

Returned regions: `-> buf` means the fn BUILDS a Buf in the CALLER's region -
the refusal placeholder is lifted, the mechanism is one omitted `emit_unwind`,
and the caller's region close is the reclaimer.

- What landed (branch `kiln-9` cut from main `8d524a3` - spec
  `2026-12-07-kiln-phase9-returned-regions-design.md` (`5a76947`, corrected
  inline by the builder check in `8d524a3`: static buf heads DO exist -
  explicit `isstatic` guard, canonical spelling the lowercase `-> buf`; plan
  `8d524a3`; commits `a035ac0` (Task 1: the `-> buf` law - RETBuf parses,
  named return moves and poisons, statics guarded explicitly, bind-first
  widened, emit stubbed) + `7eeb452` (Task 2: the mechanism) + `0e6ab0c`
  (close-out fixup: bless the four phase-8 accept cases that never got
  goldens) + this close-out, both implementation tasks review clean):
  - **the mechanism** (Task 2, per the spec's design): the bind site reuses
    phase 8's sret plumbing with the key widened to `RETStruct || RETBuf` -
    `emit_sret_bind` bumps `g->ret == RETBuf ? 12 : g->retstruct->size`
    (`emit.c:255`), the destination rides as the last word and parks in the
    hidden frame slot; every `-> buf` return copies the source header (three
    words via the name's slot) into the parked destination, `mv_move` poisons
    the source, and **`emit_unwind` is SKIPPED** at the return - that single
    omission is the whole "allocate in the caller's region" story. The slot
    always holds a header address, so every downstream Buf reader (fit tail,
    push, index, len) needs ZERO changes; no new builtin, no new runtime word.
  - **the three return shapes**: named (`return b;` - LIVE owned Buf only,
    the return IS a move, source poisoned at the return line), literal
    (`return "seed";` - the standard fresh header+block built at the return
    point, landing in the caller's region by the no-rewind law), forward
    (`return f();` in a `-> buf` fn - destination forwarded, nothing poisoned
    twice). Bind-first family extended to `-> buf` calls: fresh `let`, the
    `in`-form, and a `-> buf` fn's `return`; statement/select/argument/
    rebind/if-while-test positions refuse ("bind the result first").
  - **the no-rewind law and the MEASURED leak model**: a `-> buf` return
    leaves `DCUR` where the fn left it - every bump the fn made stays claimed
    until the CALLER's innermost region closes. Pinned executed by
    `tests/kiln/retbuf_reuse.kiln` (PASS at this head): "Every factory call
    claims 16 (the zero-filled bind destination) + 272 (the literal's header
    + block) IN THE CALLER'S REGION" - 288 bytes per factory bind; 400 turns
    leak 115200 (400 x 288); `churn()`'s `return "done"` adds one more bind
    -> 115488; then `r` closes and DCUR returns to the pool start - proven by
    a 1040000-byte bump FITTING (`115488 + 1040000 > 1048576` would overflow
    unless the close reclaimed every claim): caller close reclaims to 0. The
    `churn` loop also proves fallthrough unwinds ride untouched (300 turns x
    4096 inside its own region would OOM at 1228800 if the fn's own regions
    failed to close). A bind inside a loop still leaks per iteration, exactly
    like a struct sret bind does today.
  - **the fallen-off path**: a RETBuf fn that returns on one branch can fall
    off the end; `emit_bump` zero-fills, so the caller receives the honest
    null Buf {len 0, cap 0, block 0} - pinned by `retbuf_null`.
  - **the statics guard**: the builder check refuted the draft's "statics are
    out of the model" claim (`parse.c:166-171` gives a buf static a live
    header + 1024-byte program-lifetime block, and `mv_move` no-ops silently
    for names never `mv_bind`-ed), so a `buf` STATIC at `return` refuses via
    an EXPLICIT `isstatic` guard with the family wording "cannot move 'S':
    static values do not move".
  - **blessed-goldens gap found and closed** (the close-out's catch, a
    phase-8 lesson): the Task-3 goldens audit (`--bless` then `git status`)
    showed FOUR untracked goldens - `argplace` `borrowlen_elem`
    `err_borrowlen_elem` `retownparam`, phase-8 cases whose goldens were
    never blessed: a case WITHOUT a golden silently does not pin, and
    `check_kiln.py --pc` passes 247 over the gap unnoticed. **Lesson:
    `--bless` must run over EVERY accept case at close-out, and the bless
    audit (`git status` after `--bless`) is the gate that proves it.**
    Controller fixup `0e6ab0c` blessed and committed them, recording in its
    message that they are byte-identical from the `99fa504` build and the
    head build. The audit at `0e6ab0c` is now EMPTY.
- Gates at head `0e6ab0c` (2026-12-07, all green; the full set was measured
  at `7eeb452` and re-confirmed here - the fixup moved no build input,
  `make` answers `make: Nothing to be done for 'all'.`):
  `check_kiln.py --pc` ok: 247 case(s); `check_sh.py --pc` ok: 8 cases (the
  new `kilnretbuf` trio rode Task 2); `check_edit.py --pc` ok: 14 case(s);
  `make check` rc 0; `check_ref.py` identical: 38, different: 0 (cc
  untouched); `san_kiln.sh` san suite: 494 runs, hits: 0 (phase 8: 448);
  `soup_kiln.py` 3000 cases fresh seed 20261215, 0 hits 0 timeouts;
  goldens audit EMPTY (the 8 new `retbuf_*.s` rode Task 2, zero `M` across
  the tracked set); `root/bin/kiln.bin` sha256 `c4ee49c1` 184971 B, and the
  committed cc rebuilt it byte-identically (`cmp` clean) at the head;
  `root/bin/editk.bin` `227f09f8` 37865 B UNCHANGED - the dogfood holds:
  the kiln port needs no returned Buf, `edit.kiln` stayed unedited.
- Board legs DONE at head, one at a time (standing go-ahead, port
  `/dev/ttyACM2` free at both runs): `check_toolchain.py --selfhost` green,
  kiln included - `kiln2.bin 184971 bytes, root/bin/kiln.bin 184971 bytes:
  IDENTICAL`, final `ok: selfhost`, board-built `cc2.bin` passed the
  test4..12/15 set; `check_edit.py --board` FULL 16/16 GREEN first sweep,
  final `ok: 16 case(s)` on `board 192.168.1.150:2323`. Bench state left:
  telnetd running, board `/bin` re-put by the harness, `--selfhost` left its
  `/src/*2.bin` artifacts, `/src/kiln` carries the phase-9 source set.
- What stayed OUT for phase 10: region-owning FIELDS (Bufs or arrays inside
  structs - the move-only value-semantics surgery, `parse.c:367` still
  refuses `buf` fields); `-> buf` on `main`; `-> &buf` borrows; returning
  arrays; any DGROW/reclaim change; multi-value returns. Deferred minors
  from phase 8 are UNCHANGED (item 3's `var_base` pair measured-STAY, the
  phase-7 STAY list, no return EXPRESSIONS beyond the three shapes).

## Current state (Phase 10 complete)

Owning fields: a `buf` STRUCT FIELD is one word - the header address - the
struct moves and the field rides; the field is filled only by fresh `-> buf`
calls and moved Buf names, and every zero-fill birth of an owning def seeds a
null header so a fallen-off factory never hands out flash address 0.

- What landed (branch `kiln-10` cut from main `9e6e788` - spec
  `2026-12-07-kiln-phase10-owning-fields-design.md` `dbcb8c8`, corrected
  inline by the builder check in `0898a76` and amended again by this
  close-out (the call shape's args-BEFORE-bump order, the fifth seeding
  site, the measured 312 B model); plan `0898a76` amended by the builder
  check rulings in `10246ec`; commits `859a367` (Task 1: the law, rebased from `5ca4285`) +
  `511ab52` (Task 2: the mechanism, rebased from `2dec8a5`) + this close-out, both implementation
  tasks review clean):
  - **the mechanism**: `buf` parses as a field type - the field Sym is `KBuf`
    size 4 (`parse.c:400`, the header-address word; struct offsets are bytes,
    `off += 4`), and `def_owns(d)` answers "this struct owns a Buf"
    transitively (nested struct fields included). Every place use - `len`,
    index r+w, `push`, `reserve`, `clear`, `&p.b`, the fit tail's dyn path -
    reaches the header through ONE helper, `emit_hdr_addr(rd, place)`
    (`emit.c:249`): the `emit_src_addr`-style walk (var_base root, summed
    stamped offsets) PLUS the final `ldr` - the walk alone answers `&field`,
    one load short. NEVER hand a field Sym to `var_addr` (silently reads a
    wrong frame slot). `emit_bump` clobbers r0-r3 but never the stack, so
    every seed store reloads the dest from `[sp]`. NBorrow's place arm
    mirrors the name path's `!e->off` gate exactly (bytes at B/M, header
    when off); a bare `p.b` at a contract/marked-arg position refuses ("a
    field lends through a borrow: &p.b") and `expr_kind` STAMPS `KBuf` on an
    NDot-over-KBuf read, which is what makes `let x = p.b;` refuse instead of
    leaking the header as an int (the bare-read door stays a permanent-law
    refusal).
  - **the seeding sites** (law 6 - every zero-fill materialization of an
    owning def seeds a bumped zero-filled header and stores its address into
    the field word; only owning defs pay, byte-identical elsewhere): (a) the
    sret bind destination, BEFORE the `bl` (`emit.c:326`); (b) the fresh
    struct-literal bump in `emit_alloc` (`emit.c:527`); (c) a whole-place
    literal store into an owning place, before the pop loop (`emit.c:672`,
    defensive - the literal overwrites the field words anyway, and the seed
    headers LEAK 16 B per store: 12 requested on the 8-byte pool quantum -
    the Task 2 notes' "12B" slip, corrected here against the executed
    `ownleak` arithmetic); (d) a literal-nested sret call arm, seeded BEFORE
    the `bl` so a normal return overwrites and a fallen-off one leaves the
    seed (`emit.c:495`); and (e) the review's FIFTH site: the separate
    `NStructNew` bump a struct literal rides at a CALL-ARGUMENT position
    (`emit.c:1071`, law 6 (b)'s second emit site - the `let` path routes
    through `emit_alloc`, a call argument does not).
  - **the law** (summary): filling an owning field is a fresh `-> buf` call
    ONLY at the two `chk_litfresh` materializations (fresh let, `-> T`
    literal return - the checker now keys the arm on `sret_call()->ret`, and
    its emit twin branches on `g->ret`: RETBuf stores the destination
    ADDRESS, never a 12-byte write at a 4-byte slot), or a MOVED live Buf
    name, which additionally fills whole-name rebinds and whole-place
    literal stores. THE STRUCT MOVES, NOT THE FIELD: `let z = p.b;`, `p.b`
    as an owned-param argument, `return p.b;` and `clone p.b` all refuse with
    one family wording; whole-struct moves/returns are phase 8's machinery
    UNCHANGED (poison keeps the header unique). A `-> P` named/literal return
    needs no `emit_unwind` change: the pins' factories bump their Bufs before
    any region they open, and the caller's dest plus pre-bl seeds live below
    the callee's first region mark.
  - **the MEASURED leak model** (executed pin `tests/kiln/ownleak.kiln`,
    PASS in this close-out's `ok: 278 case(s)`): every `let p = mkp()` claims
    **312 B in the caller's region = 8 (bind dest) + 16 (seed bump, 12 on the
    8-byte quantum) + 16 (fresh-call field-header bump inside `mkp`) + 272
    (`mk`'s `-> buf` literal return: header 16 + block 256)**; 400 turns
    leak exactly 124800 - with `r` open the largest `[byte; S]` that fits is
    923776 = 1048576 - 124800 (a byte more OOMs; 100 turns leave 1017376,
    linear) - and `r`'s close RECLAIMS IT ALL (a 1040000-byte bump fits in
    the next region). Trap rcs, executed: fallen-off field index read ->
    `kiln: index out of bounds: 0 (length 0)` rc 1 (`ownfall`); poison and
    closed-region refusals rc 1 at compile (`ownpoison`). The `&p.b` fit
    trap (Task 2's probe, `9 bytes does not fit the 4 byte target` rc 1) is
    not itself pinned, but its wording is `check.c:493`'s and the 4-byte
    target path is pinned by `ooblen` (`kiln: 100 bytes does not fit the 4
    byte target`).
  - **the walls**: arrays of owning structs refuse at the element-def site
    ("a struct that owns Bufs does not live in an array yet: nothing fills
    its elements" - whole-element stores carry no call arm) and a KBuf place
    chain never crosses an index (`emit_hdr_addr` refuses `NIndex` under it
    as an internal bug); owning statics refuse at parse ("statics are
    program images"); `clone` of an owning struct or owning element type
    refuses ("no clone of a struct that owns Bufs - move it").
- Gates at head `511ab52` (rebased from `2dec8a5`) (2026-12-08, all green, measured at the true final
  head): `check_kiln.py --pc` ok: 278 case(s) (phase 9: 247 - Task 1's
  refuse pins + Task 2's rewrites and new `own*` consumption pins);
  `check_sh.py --pc` ok: 9 cases (the `kilnown` end-to-end rode Task 2);
  `check_edit.py --pc` ok: 14 case(s); `make check` rc 0; `check_ref.py`
  identical: 38, different: 0 (cc untouched); `san_kiln.sh` san suite: 556
  runs, hits: 0 (2 x 278; phase 9: 494); `soup_kiln.py` 3000 cases fresh
  seed 20261216, 0 hits 0 timeouts; goldens audit EMPTY (`--bless` then
  `git status --short -- tests/kiln/golden` silent) AND parity both
  directions: 114 accepts <-> 114 goldens, no accept without a golden, no
  orphan golden (phase 9: 105 - the 9 new `own*.s` rode Task 2, additions
  only: `9 files changed, 10847 insertions(+)`, zero tracked `M`);
  `root/bin/kiln.bin` moved to sha256 `c63008de` 195955 B and the committed
  cc rebuilt it byte-identically (`cmp` clean) at the head;
  `root/bin/editk.bin` `227f09f8` 37865 B UNCHANGED - the dogfood holds, the
  port needs no owning fields, `edit.kiln` stayed unedited.
- Board legs DONE at head, one at a time (standing go-ahead, `/dev/ttyACM2`
  free, by-id rule): `check_toolchain.py --selfhost` SEVEN tools IDENTICAL
  including kiln - `kiln2.bin 195955 bytes, root/bin/kiln.bin 195955 bytes:
  IDENTICAL`, final `ok: selfhost`, board-built `cc2.bin` passed
  test4..12/15; `check_edit.py --board` after a messy start (honest bench
  tail in HANDOVER `0v.`) 16/16 GREEN from a clean console, final
  `ok: 16 case(s)`.
- Deferred for phase 11: field-splitting moves (`let z = p.b;`, `own(p.b)`)
  - if ever, needs a place-keyed mv table (the table roots are names);
  clone-deep of owning structs; arrays-as-fields and arrays of owning
  structs (nothing fills an element yet); `-> &buf` borrows; plus the Task
  1 review's len/push OPERAND-WORDING minor - `len`'s parse gate still
  says "len wants a string literal or a name" (`parse.c:531`) although a
  place parses since Task 2, and `push`'s operand gate is a bare
  `perr_at(TId)` (`parse.c:835`): wording should name a place honestly
  (harmless today, no behavior pinned); plus the board harness gap from
  this close-out's bench tail (no `board_reclaim` on the BoardWait
  exception path). Phase 9's deferred list and the phase-8/7 STAY lists
  ride unchanged.

## Current state (Phase 11 complete)

Field splits: the move table keys PLACES, so a struct's fields become doors
the root no longer owns - `let z = p.b;` splits, `p.b = q;` revives, a
whole-struct move CARRIES its dead field entries, a struct with a dead door
does not travel, `clone p in r;` deep-copies every owning field, and
`-> &buf` lends a field's header out.

- What landed (branch `kiln-11` cut from main `e43b971`; spec
  `2026-12-08-kiln-phase11-field-splits-design.md` `bedefea` and plan
  `6703ccc` sit on MAIN ahead of the cut - the branch was REBASED onto
  main at this close-out for the fast-forward, relanding `7d86440`->`5f3a628`
  (harness warm-up), `5918d33`->`1c41dce` (Task 1: the law) and
  `914950e`->`b3d771d` (Task 2: the mechanism), both implementation tasks
  review clean (zero Criticals/Minors); the rebase diff is docs-only -
  `git diff --stat 914950e b3d771d` answers `2 files changed, 359
  insertions(+)`, both docs, binaries re-verified byte-identical after):
  - **the mechanism**: place keys (`"p.b"`, `"o.g.b"`) share the ONE
    64-entry move table - `mvname[]` is arena-saved (`nsave`) and
    IMMUTABLE once inserted (a rename is unsound: `mv_pop` restores by
    INDEX and never saved names). A whole-struct move CARRIES dead fields
    by COPY-BIND + TOMBSTONE: every `"p."`-prefixed MOVED row is re-bound
    under the destination's key MOVED (state, line, dep), the source row
    stays as a permanent tombstone; rebind-to-literal and whole-place
    literal stores REVIVE every prefixed row in place - never delete
    (the snapshot/join rows pair by index). The branch rows learned keys:
    `mv_stash` snapshots the NAME and DEP columns beside state and line
    (new flat `mvnsnap[1024]`/`mvdsnap[1024]` - 8 KiB of checker BSS on
    the board build, 4 B x 1024 x 2 columns), `mv_pop` TRUNCATES `mvn` to
    the arm level, and the join re-appends arm-borne entries merged BY
    NAME, MOVED-on-ANY with the earliest line. The TRAVEL GUARD: a struct
    with any prefixed MOVED row refuses every travel door - owned-param
    argument, named `-> T` return, `&p`/`&mut p`, borrow return - "'p'
    cannot travel: field 'p.b' was moved (line N)"; raw-byte `write(1,
    &p, n)` lends stay legal (bytes, not ownership - pinned).
  - **the law** (summary): the four split refusals flipped to accepts
    (`let z = p.b;`, `z = p.b;`, `own(p.b)`, `return p.b;`); the field
    store `p.b = q;` moves q in and REVIVES the door (revival in place,
    never compaction); `p.b = mk();` and the bare rebind `q = mk();`
    STAY refused while a whole-PLACE literal store `p.g = G { 1, mk() };`
    is the third fresh-call position (spec ruling `2b35d1c`); clone of a
    field deep-copies one Buf and clone-deep walks `def_owns` fields
    (fresh header + fresh DGROW block + bytes per owning field, nested
    owning structs recursive, non-owning nested word-copied; a DEAD field
    door kills the clone - its word still points at the split
    destination's block and a byte-copy would mint the alias clone must
    never create); `-> &buf` parses as a RETBorrow with a Buf flavour and
    rides the generic borrow emit (the b2a-era escape/identity laws
    unchanged); the deferred operand wording landed ("len wants a string,
    a buf or a buf field", "push wants a buf name or a buf field").
  - **MEASURED, this close-out** (all at head `b3d771d`): suite 278 ->
    307 (`ok: 307 case(s)`), sh 9 (`ok: 9 cases`), edit-pc 14; goldens
    114 -> 128 tracked (114 at `7d86440`, 14 new in Task 2, zero M on the
    pre-existing set), bless audit EMPTY and accept<->golden parity both
    directions clean: `accept cases: 128, compiling: 128, goldens on
    disk: 128 / parity failures: 0`; `san_kiln.sh` `san suite: 614 runs,
    hits: 0` (2 x 307); soup `soup: 3000 cases, seed 20261217, 0 hits, 0
    timeouts`; `check_ref.py` `identical: 38, ... different: 0`;
    `root/bin/kiln.bin` sha256 `c99773ae...` 221495 B, rebuilt
    byte-identically by the committed cc (`cmp` clean), and the BOARD's
    cc rebuilt it identically too (`kiln2.bin 221495 bytes, root/bin/kiln.bin
    221495 bytes: IDENTICAL`); `root/bin/editk.bin` `227f09f8...` 37865 B
    SURVIVED THE WHOLE PHASE byte-identical - the port needs no splits,
    `edit.kiln` stayed unedited.
  - **tombstone capacity economy, MEASURED** (instrumented kiln copy -
    `mvn_peak` tracked at every insert site, run per pin; derivation kept
    at `/tmp/opencode/sdd-kiln-11/kiln-probe/check.c` while this session
    lives): the prelude occupies 0 rows; a depth-1 split + revival idiom
    peaks at 3 rows with 1 tombstone (`splitlet`, `splitdepth2`,
    `splitrebind`, `placestore`, `rawlend_dead`, `moves` all `peak=3
    tomb=1`); clone/clone-deep add LIVE rows and mint no tombstone
    (`deepclone`, `splitclone` `peak=3 tomb=0`); the deepest accept pin
    is `revival_travel` at `peak=6 tomb=3` - 58 rows below the 64-cap;
    the branch pin `branchsplit` peaks at 5. The CAP itself is pinned by
    exactly-filled tables: `capcarry` runs a 64-entry table to the last
    row (`final=64 peak=64 tomb=2 live=62`) and the 65th bind - the
    carry of a whole-struct move - cites the MOVING line
    (`capcarry.kiln:80: too many owned values in one function to track
    moves`), and `err_toomany` fills 64 live rows (`final=64 peak=64
    tomb=0 live=64`) so a plain 65th let speaks at `:71`. No accept pin
    got near the cap; capacity work stays out.
  - **the pre1 stale-adoption hole (CLASSIFIED pre-existing, AMPLIFIED by
    this phase - evidence for the adoption-validation phase)**: a `-> P`
    return whose buf field was built in a CALLEE region adopts only the
    struct block - the nested header frees with the callee's region and
    the next bump rewrites it. PRE-EXISTING (Task 2 find, probes re-run
    at this close-out against pre-phase `7d86440`, Task 1 `1c41dce` and
    head builds): `adoption.kiln` (`let p = mkp() in z;` then read `len
    p.b`, churn, read again) compiles and runs on ALL THREE builds with
    byte-identical output `1\n2\nX` rc 0 - the field silently reads the
    churn's rewritten header (garbage len, then Task 2 recorded SIGSEGV
    shapes); the single-door silent corruption predates the phase
    (pre2b leg). AMPLIFIED by the new surfaces: `adoption_split.kiln`
    (`let s = p.b;` on an adopted struct) REFUSED at pre-phase ("a struct
    owns its Buf fields - the struct moves, not the field") and is
    accepted at head, minting a SECOND LIVE NAME over the stale header
    (runs `2\nX` rc 0 through `s`); `adoption_clone.kiln` (`let c = clone
    p in z;`) REFUSED at pre-phase ("no clone of a struct that owns Bufs
    - move it") and is accepted at head, where clone-deep copies the
    stale word into a fresh block - this probe traps `kiln: out of
    memory` rc 1. The move table cannot see it: the door is LIVE, the
    WORD is stale; the travel guard and poison are not the right layer.
    A later phase wants adoption VALIDATION (a `-> T` return whose def
    owns must reject or re-seed field headers built in the callee's
    region), not more table law.
  - **the harness warm-up** (`5f3a628`, from the phase-10 bench tail):
    `check_edit.py` reclaims the console on the board ERROR path (the
    ghost editor that ate three sweeps held the shared console; reclaim
    ran on TIMEOUT only), keeps the original failure and only appends a
    reclaim failure, and best-effort pre-sweep blind `^X^X` reset prints
    one honest line if no prompt comes and continues. Proven in its own
    commit message: injected BoardWait -> `console reclaimed after
    cursors: clean prompt`, next sweep `ok: 1 case(s)`, and a sweep
    launched into a deliberately left ghost editor went `ok: 16 case(s)`.
    This close-out's board legs needed none of it: both ran green on a
    clean console with NO reclaim or no-prompt line printed.
- Gates at head `b3d771d` (2026-12-08, all green; full set first measured
  at the pre-rebase tip `914950e` and the fast legs re-verified after -
  the rebase diff is docs-only): `make` clean, `make host`; `check_kiln.py
  --pc` `ok: 307 case(s)`; `check_sh.py --pc` `ok: 9 cases`;
  `check_edit.py --pc` `ok: 14 case(s)`; `make check` rc 0;
  `check_ref.py` `identical: 38, different: 0`; `san_kiln.sh` `614 runs,
  hits: 0`; soup 3000 cases fresh seed 20261217, 0 hits 0 timeouts;
  goldens bless audit EMPTY, parity 128/128 both directions; committed-cc
  bootstrap rebuild of `kiln.bin` `cmp` clean. Board legs DONE at head,
  one at a time (standing go-ahead, `/dev/ttyACM2` free at both runs,
  by-id rule): `check_toolchain.py --selfhost` SEVEN tools IDENTICAL
  INCLUDING kiln, final `ok: selfhost`, board-built `cc2.bin` passed
  test4..12/15; `check_edit.py --board` FULL 16/16 GREEN first sweep,
  final `ok: 16 case(s)` on `board 192.168.1.150:2323`.
- **Walls that stay**: arrays-as-fields stay parse-refused, argued - an
  array field would hold a block pointer with NO poison model (arrays are
  poisoned nowhere, a struct word-copy would silently multiply it, the
  element count has no home in the Sym); owning statics, arrays of owning
  defs and `p.b = mk();` keep their refusals; table capacity stays 64
  shared (tombstones are never reclaimed; the honest "too many owned
  values" error stands and cites the move - no accept pin got past 6/64
  this phase, so a bump stays a later phase's call).
- **Deferred for a later phase**: (1) the returned-borrow consumption law
  - what a caller may DO with a `-> &buf` or `-> &T` result - is ONE law
  for both kinds, spec ruling `bedefea` records today's honest B/S
  contract refusals and the pins keep them visible; (2) the pre1
  stale-adoption hole with the pre2/pre3 amplification evidence above;
  (3) table capacity economy is MEASURED and comfortable (deepest accept
  pin 6/64), so work there waits for a dogfood case; (4)
  `check_telnetd.py`'s count-and-continue exposure (it reboots near the
  end of its own sweep; noted, not fixed); (5) the b2a ONE-ARM LENIENCY
  (pre-existing, parity-verified): a name BORN in one branch arm stays
  usable after the if - `if (c) { let s = clone b in r; } let m = eat(s);`
  checks clean and the review's b2a probe emits byte-identically at base
  and head (`cmp` clean), so phase 11 neither fixed nor worsened it -
  law 4b's truncation made the ELSE arm safe, the post-if use of an
  arm-born name is the open half; (6) phase-8/9's deferred lists and the
  phase-7 STAY list ride unchanged.


## Current state (Phase 12 complete)

Deep adoption: a `-> T` return that executes with a region open takes its
fields with it - each owning field of the returned value is copied into a
rewind-proof DGROW-committed header + block BEFORE the return's unwind,
and the destination's field words are rewritten to the fresh headers. No
verdict changed; the checker still says nothing new.

- What landed (branch `kiln-12` cut from main `e8cfbe7` - the design
  `403d764` and the plan+amended-spec `e8cfbe7` sit on MAIN ahead of the
  cut, so the merge is a fast-forward; commits `defb413` (Task 1: the
  mechanism + the pins) + `7ee0526` (the Task 1 fix wave) + this
  close-out; the Task 1 review found ONE Critical, closed by the fix
  wave; records ride ONE commit on top, every number measured at this
  head):
  - **the mechanism** (`defb413`, emit-only): the leg sits in
    `emit_ret_value` at the three-arm merge, after every destination word
    is final and BEFORE the shared `emit_unwind(0)`; the fire-test checks
    `def_owns(ecurf->retstruct)` FIRST, then `unwind_pending(0)` (order
    pinned so the non-owning region-return goldens stay byte-identical),
    and ALL THREE arms fire - named, literal and FORWARD (the draft's
    forward exemption was FALSE: top-level `fn mkm() -> P { return P {
    1, fb() }; }` called from under the caller's region leaked the stale
    words straight through - the builder-check's program ran `9\nM\n1`
    pre-fix, `2\nA\n1` after, now pinned as `adoptfwd`). THE COMMITTED
    SHAPE IS NEW ASSEMBLY (`emit_adopt_field`, emit.c): per non-seeded
    owning field ONE DGROW commit of `12 + ceil(cap/4)*4` (fit test
    `subs r2, r2, r0` + `bhs` - `DGROW - need >= DCUR`, the bump's own
    arithmetic, equality fits; OOM via the shared `b.w`), header
    contiguous and FIRST before its word-rounded cap block in committed
    ground (`str` into the grow cursor - no rewind ever reaches below
    DGROW), the header triple copied, `ceil(len)` WORDS via the clone
    word-copy pattern, then the destination's field word REWRITTEN to the
    fresh header. The seeded-empty skip is judged on the HEADER (`len ==
    0 && cap == 0` - `cmp r2, #0 / bne / cmp r3, #0 / bne`): a
    destination word is never raw 0 (the sret bind seeds real header
    addresses), and a len-only skip would re-open the hole through
    `clear p.b; return p;` - pinned by `adoptclear`. NO `word >= DGROW`
    runtime skip anywhere (unsound); the fire predicate is SHARED with
    the unwind (`unwind_pending(to)` = `to < regn`, one predicate, two
    users - byte identity by construction). Nested owning structs recurse
    with byte offsets; non-owning bytes ride the plain copy. The leg
    contains NO `bl`: the destination base parks at `[sp]` for the whole
    walk, the fresh header parks via `push {r2}` only across the
    word-copy loop.
  - **the class table is now FIXED** - every recon program executes with
    truth AFTER churn: p1 garbage-len + p3 fresh-literal zero-trap
    (`adoptchurn`), p2 fill-from-`-> buf`-name (`adoptfill`), p9 silent
    alias through `push` (`adoptalias`), p5 nested (`adoptsdeep`), p7a
    split-of-adopted-field (`adoptssplit`), p7b clone-deep OOM
    (`adoptsclone`), p10 whole-struct move (`adoptmove`), k3
    relay/revival (`adoptrelay`, and the caller split-before-call still
    refuses via the travel guard - `adoptguard`, the phase-11 wording
    unchanged). Plus the builder-check pins: `adoptfwd` (forward arm +
    the inner+outer DOUBLE-COMMIT shape - both adopt, values right),
    `adoptseed` (seeded-empty skip fires and the caller PUSHES into the
    seeded field onto committed ground), `adoptclear`, `adopttop` (the
    zero-cost top-level escape - golden cmp-IDENTICAL to the pre-phase
    compiler's emission, re-measured in the fix wave), `adoptloop` (the
    leak pin). **Why no static law exists (the recon's evidence, so
    nobody re-derives it)**: word provenance is not in the table - a
    SPLIT of a param's field and a region-BUILT name present identical
    mv-table state (dep is bind-region, not block-floor); a revival
    `q.b = z;` recolors a param's door with a dying word; and ownfall's
    `if (0) { return p; }` is statically-bad/runtime-clean. k2-vs-p3 and
    k3 stand as the counterexamples for anyone revisiting a refusal.
    The phase-11 block's **pre1 stale-adoption hole entry is hereby
    CLOSED** - deep adoption is exactly its cure, executed on those
    shapes.
  - **the review wave** (Critical, closed in `7ee0526`): a reserve-made
    cap is EXACT (`reserve(&mut g, 3)` -> len == cap == 3), so a
    `cap % 4 != 0` field's ceil(len) word-copy spilled its padding onto
    the PREVIOUS commit's first byte - in a multi-field shape, the
    neighbour's fresh header LEN byte. Fix: one mask at the commit
    (`adds r0, r3, #3` / `bic.w r0, r0, #3` / `addw r0, r0, #12`) at the
    adoption leg AND the same flaw in `emit_clone_buf`, which PRE-EXISTED
    (reproduced identically on a compiler rebuilt from base `e8cfbe7`);
    pinned by `adoptspill` (leg + top-level control) and `clonespill`
    (clone shape). Moving set: Task 1 moved EXACTLY the four builder
    goldens (`ownretlit ownnamed owngrown ownfall`); the fix wave added 6
    clone-recipe movers (`clone clonealias deepclone splitclone
    retbuf_surface shapes` - a bug fix reaching every clone of a
    cap % 4 != 0 buf, `arrstruct_clone` cmp-IDENT) and the 12 `adopt*`
    legs gained the two rounding instructions; every kill-list golden
    (`ownsurface ownborrow ownrebind retvalue retlit retelem
    ret_fieldplace ret_paramfield argplace ownfresh kilnrun`) stayed
    cmp-identical.
  - **the leak-model delta, MEASURED at this head** (pool-threshold
    bisection on the `adoptloop` shape, cap-256 field, 8-byte
    granularity): minimal fitting pool 6112 B at 20 passes, 9032 B at 30
    -> (9032 - 6112) / 10 = **292 bytes per pass**; a second independent
    bisection 15456 B at 52, 18088 B at 61 -> (18088 - 15456) / 9 =
    292.4 B/pass (agree within 0.15%): `12 + 256 = 268` committed to
    DGROW per adopted field per pass plus 24 B/pass of bind-destination +
    seed region bumps the loop's region never reclaims until it closes.
    The double-commit shape (inner nested-region AND outer) pays one
    EXTRA header + word-rounded block per field per adoption - the
    documented alternative being the unsound runtime skip.
- **What the checker deliberately CANNOT know**: which live word is
  stale - k2-vs-p3 (identical table state) and k3 (`q.b = z; return q;`
  recolors a param's door) above. This phase adds NO refusal and no new
  error message; a stale-but-live door no longer exists to worry about
  because adoption re-homes it, and phase 11's travel guard stays
  complementary (a DEAD door still grounds the struct).
- Gates at head `7ee0526` (2026-12-08, all green): `make` + `make host`
  clean; `check_kiln.py --pc` `ok: 323 case(s)` (307 before the phase,
  +14 Task 1 pins +2 fix-wave pins); `check_sh.py --pc` `ok: 9 cases`
  with `kilnown.kiln` AND `kilnown.out` git-diff EMPTY vs `e8cfbe7`
  (`git diff e8cfbe7 -- tests/sh/kilnown.kiln tests/sh/kilnown.out |
  wc -c` -> 0 - the leg is semantically invisible to correct programs);
  `check_edit.py --pc` `ok: 14 case(s)`; `make check` rc 0;
  `check_ref.py` `identical: 38, ... different: 0`; `san_kiln.sh`
  `san suite: 646 runs, hits: 0` (2 x 323); soup `soup: 3000 cases, seed
  20261218, 0 hits, 0 timeouts`; goldens 128 -> 143, bless audit EMPTY
  (`git status --short -- tests/kiln/golden` after `--bless`: 0 lines)
  and accept<->golden parity BOTH directions (accept cases 143 = goldens
  on disk 143 = tracked 143, none missing, none orphaned);
  `root/bin/kiln.bin` moved to sha256 `8601bba1...` 224019 B
  (`c99773ae` 221495 B -> `7cd6f094` 223883 B -> `8601bba1` 224019 B -
  the compiler GREW, expected and recorded), rebuilt byte-identically by
  the committed cc (`cmp` clean); `root/bin/editk.bin` `227f09f8...`
  37865 B UNCHANGED - `edit.kiln` contains no `-> Struct` return and no
  clone statement (grep counts at this head: 0 and 0), so neither site
  is reachable from the port. Board legs DONE at head, one at a time
  (standing go-ahead, `/dev/ttyACM2` free at both runs, by-id rule):
  `check_toolchain.py --selfhost` - THE KEY LEG: the board's cc rebuilt
  the GROWN compiler byte-identically (`kiln2.bin 224019 bytes,
  root/bin/kiln.bin 224019 bytes: IDENTICAL`, 29.9 s), SEVEN tools
  IDENTICAL, board-built `cc2.bin` passed test4..12/15, final
  `ok: selfhost`; `check_edit.py --board` FULL 16/16 GREEN first sweep,
  final `ok: 16 case(s)` on `board 192.168.1.150:2323` - neither leg
  printed a reclaim or no-prompt line.
- **Walls unchanged**: arrays-as-fields, owning statics, arrays of
  owning defs and `p.b = mk();` keep their refusals; borrows stay
  confined by the escape law (no adoption for `-> &T`/`-> &buf`), `->
  buf` keeps its no-rewind transfer; no copy elision or provenance-based
  skip of the leg (always copy when it fires).
- **Deferred for a later phase**: (1) the returned-borrow CONSUMPTION law
  (`&buf` and `&T` together, spec ruling `bedefea`) rides from phase 11;
  (2) table capacity economy (measured comfortable, waits for a dogfood
  case); (3) `check_telnetd.py`'s count-and-continue exposure; (4) the
  b2a ONE-ARM LENIENCY; (5) NEW from the fix wave, **phase-13 candidate
  #1**: a PRE-EXISTING SILENT MISCOMPILE - a struct literal with >= 2
  buf fields filled BY NAME (`T { 7, x, y }`) gives the FIRST buf field
  the LATER field's header; minimal repro (from the Task 1 review,
  re-run at this close-out on head AND on a kiln rebuilt from base
  `e8cfbe7`: IDENTICAL wrong output on both - no region, no leg, no
  phase-12 surface involved, deferred by controller ruling, untouched):

  ```
  struct T { int k; buf a; buf z; }
  fn main() -> int {
    region r {
      let x = "ABC" in r;
      let y = "Z" in r;
      let t = T { 7, x, y } in r;
      put_int(len t.a); putchar(10);   # prints 1, expected 3
      putchar(t.a[0]); putchar(10);    # prints Z, expected A
    }
    exit(0);
  }
  ```

  runs `1\nZ` rc 0 - `t.a` wears `y`'s header (len 1, bytes "Z"):
  the FIRST buf field silently receives a LATER field's header (the
  full reviewer repro adds `t.a[2]`, which then traps `kiln: index out
  of bounds: 2 (length 1)` rc 1). Phase-13 recon should start at
  `emit_fields`' literal-fill ordering; (6) the
  phase-8/9 lists and the phase-7 STAY list ride unchanged.

## Current state (Phase 13 complete)

Literal truth: the struct-literal BY-NAME owning-field fill keeps its
place. The rule in one sentence - **after a by-name fill the running
offset stuck**: the moved-NAME arm of `emit_fields` stored its header word
at the running `off` and `continue`d PAST the `off = off + 4` increment
(which lived inside the fresh-CALL arm), so that fill and EVERY later
field stored onto the SAME word, last store wins, earlier-named fields
keep the seed-null header, and a scalar after the stuck word is read as a
wild header address (host SIGSEGV rc 139). The phase-12 block's deferred
item (5) is hereby FIXED.

- What landed (branch `kiln-13` cut from main `7f90819` - the spec+plan
  `96613aa` sits on MAIN ahead of the cut, so the merge is a
  fast-forward; commit `fd7d8f2` (Task 1: the fix + the pin set) + this
  close-out; the Task 1 review APPROVED with ZERO Criticals and ZERO
  Minors - no fix wave; records ride ONE commit on top, every number
  measured at this head):
  - **the fix** (`fd7d8f2`, emit-only, ONE statement): `off = off + 4;`
    hoisted from the call arm (parent `emit.c:606`) to the END of the
    KBuf branch so BOTH arms advance exactly once - it now lives at
    `src/kiln/emit.c:610`, immediately before `c = c->b;` (`:611`); the
    internal-error `return kerr` fires before the advance, so no path
    double-advances. No new instruction is ever emitted: the arms'
    instruction sequences are byte-identical, only the `#imm` of stores
    in bug-HITTING programs changes (`fillthree` post: `#4/#8/#12` where
    pre was `#4/#4/#4`), and the pre-phase corpus contained ZERO of
    those.
  - **THE ZERO-MOVEMENT IDENTITY (the phase's central gate)**: all 143
    parent-era goldens cmp-IDENTICAL vs a compiler rebuilt from parent
    `7f90819` - measured three times independently, all `identical=143
    different=0` (Task 1, the reviewer, and this close-out). Refuse-set
    drift 0: 180 parent `## error:` cases all stable, 183 on head = +3
    NEW refuse pins (`filltwice` same-name-twice, `filluseafter`
    use-after-fill, `fillstrlit` string-fill), wording captured PRE-fix
    and identical post (line:col incl.); 0 parent refusals lost.
    `check.c` diff-EMPTY vs `7f90819` (`git diff 7f90819 --
    src/kiln/check.c | wc -c` -> 0) - the checker was always RIGHT (the
    by-name fill MOVES: source poisoned, poison cites the literal's
    line), emit was the liar. `kilnown.kiln` AND `kilnown.out` diff-EMPTY
    (`wc -c` -> 0); `editk.bin` `227f09f8...` 37865 B UNCHANGED.
    `root/bin/kiln.bin` moved `8601bba1` -> `387ed694...` at the SAME
    224019 B - the hash changed (compiler source changed) and the SIZE
    coincidence is honest: one statement moved INSIDE `emit.c` with the
    kerr/else lines reflowed, no growth. Suite 323 -> 340 (`ok: 340
    case(s)` = 323 + 14 accepting pins + 3 refuse pins), goldens 143 ->
    157 (git diff vs parent: exactly 14 A, 0 M), bless audit EMPTY,
    accept<->golden parity BOTH directions (157 accepting = 157 goldens
    on disk, 0 missing via the bless audit, 0 orphaned via an orphan
    scan at close-out).
  - **the pins** (17 new, all executed; values read after a churn
    allocation where the shape can churn): wrong signatures -
    `filltwo` (pre `7 1 0 Z` -> post `7 3 1 A Z`), `fillthree`
    (LAST-wins: pre `2 0 0 Q` -> post `3 1 2 A Z Q`), `fillnamecall`
    (pre `1 0 Z` -> `3 1 A Z`), `fillnamescalar` (the c6 shape: pre-fix
    `7` then SIGSEGV rc 139 under qemu - a qemu-ONLY pin, never board),
    `fillnest` (per-literal property), `fillrebind` (whole-NAME rebind
    via `emit_alloc`), `fillretchurn` (literal return under a region +
    churn = the phase-12 adoption leg: pre-fix it deep-adopted the WRONG
    blocks silently, rc 0 - the leg needed NO change, fixed by
    composition). Immune kill-list, each asserting its truth:
    `filllastone` (single name = name LAST), `fillcalls` (fresh-call
    fills - the arm always paid the increment), `fillcallname`
    (call->name order), `fillnestlast` (nested literal, name-last
    inner), `fillplace` (true whole-PLACE `q.p = P2 { 7, x, y };` via
    `emit_pstore_words` - offset-free, correct, untouched),
    `fillfstore` (`t.a = x;`, `emit_fstore`, untouched) - the five
    immune kill-list goldens cmp-IDENTICAL pre/post (the reviewer
    re-measured; `fillplace` carries exactly ONE disclosed `#imm` delta
    on the nested let-build, NOT on the pstore leg).
  - **THE IMMUNE MAP is ARM-based, not nesting-based** (the e4 note):
    fresh-CALL fills, the name in LAST position, the call->name order,
    true whole-PLACE pstore, and `t.a = x;` are immune BECAUSE their
    emission path advanced (or never needed) `off` - a nested-plain
    outer WITH by-name buf fills is bug-HIT, not immune:
    `O { 7, I { 1, 2 }, x, y }` printed `1 2 1 0 Z` pre-fix (pinned
    `fillplainnest`, post `1 2 3 1 A Z`). Anyone re-deriving "nesting is
    safe" gets shot by that pin.
  - **WHY THE CORPUS NEVER CAUGHT IT (the meta-lesson)**: EVERY literal
    in the whole pre-phase corpus put its bare name LAST - the only
    multi-arg name-filled shapes were `P { v, b }`-shaped single-buf
    literals and two-int `Point` structs - and name-LAST is exactly the
    immune position (the stuck word has no later field to break). Zero
    exposure meant zero signal: a silent miscompile can live for the
    whole language's history because no author ever wrote the one order
    that breaks it. Pin the WRONG shapes, not just the idioms.
  - **the review wave** (APPROVED, zero Criticals/Minors): completeness
    proven on compositions nobody pinned - bare literal as call argument
    (incl. as SECOND arg), nested, forward `return inner();`,
    all-owning struct, five-field mixed name/call/int - ALL flip pre->
    post to truth. This close-out re-executed four of them as its own
    probes under qemu: all-owning `A { x, y }` post `3 1 A Z` / pre
    `1 0 Z` + `kiln: index out of bounds: 0 (length 0)` rc 1; five-field
    `M { x, 5, g3(), 6, y }` post `3 5 2 6 1 A Q Z` / pre SIGSEGV rc
    139; literal as SECOND call arg `take(9, T { 7, x, y })` post
    `9 3 1 A Z` / pre `9 1 0 Z` + index trap rc 1; forward `return
    inner();` under churn post `3 1 A Z` / pre `1 0 Z` + index trap
    rc 1.
  - **the twice-spoken string-fill refusal (checker cosmetic nit, OPEN,
    deliberately NOT fixed)**: `T { 7, "ABC", "Z" }` with two buf fields
    reports `this field owns a Buf - its word is a fresh call or a moved
    Buf name` TWICE on the same line - once PER FIELD (re-run at
    close-out: two identical `fillstrlit.kiln:10:` lines, rc 1). `check.c`
    stayed frozen for the phase, so `fillstrlit` pins the wording WITHOUT
    a `## once:` - the honest note over a checker change.
- **Builder-check SKIP (controller ruling, process record)**: the recon
  PROTOTYPED and MEASURED the fix before the spec was written (patched
  compiler: 323/9/14 green, ZERO goldens move, immune shapes
  asm-identical, committed-cc bootstrap clean), so every load-bearing
  spec claim was already a measured fact and the adversarial load rode
  the task review instead.
- Gates at head `fd7d8f2` (2026-12-08, all green): `make` + `make host`
  clean; `check_kiln.py --pc` `ok: 340 case(s)`; `check_sh.py --pc`
  `ok: 9 cases` with `kilnown.kiln` AND `kilnown.out` git-diff EMPTY vs
  `7f90819` (`wc -c` -> 0); `check_edit.py --pc` `ok: 14 case(s)`;
  `make check` rc 0; `check_ref.py` `identical: 38, excluded (init
  code): 4, excluded (newer builtins): 12, excluded (static syntax): 1,
  different: 0`; `san_kiln.sh` `san suite: 680 runs, hits: 0` (2 x 340);
  soup `soup: 3000 cases, seed 20261219, 0 hits, 0 timeouts` (FRESH,
  burned through 20261218); bless audit EMPTY and parity both directions
  (see the zero-movement bullet); `root/bin/kiln.bin` `387ed694...`
  224019 B rebuilt byte-identically by the committed cc (`cmp` clean);
  `root/bin/editk.bin` `227f09f8...` 37865 B UNCHANGED. Board legs DONE
  at head, one at a time (standing go-ahead, `/dev/ttyACM2` free at both
  runs, by-id rule): `check_toolchain.py --selfhost` - THE KEY LEG: the
  board's cc rebuilt the FIXED compiler byte-identically (`kiln2.bin
  224019 bytes, root/bin/kiln.bin 224019 bytes: IDENTICAL`, 30.0 s),
  SEVEN tools IDENTICAL, board-built `cc2.bin` passed test4..12/15,
  final `ok: selfhost`; `check_edit.py --board` FULL 16/16 GREEN first
  sweep, final `ok: 16 case(s)` on `board 192.168.1.150:2323` - neither
  leg printed a reclaim or no-prompt line. No pre-fix c6-shape ever
  touched the board - the board runs only the suites.
- **Walls unchanged**: the phase moved NO law, NO verdict, NO message -
  the checker's by-name fill was and is a MOVE (`check_owning_field`
  poisons the source name, cites the literal line); arrays-as-fields,
  owning statics, `p.b = mk();` and the travel guard keep their
  refusals; `emit_pstore_words`/`emit_pstore`/`emit_fstore` stay
  untouched (a "unification" would move pstore goldens for nothing);
  the c9 shape (top-level `let x = "..."` without a region) stays
  refused by the binding law - the bug remains unrealizable there.
- **Deferred for a later phase**: (1) the returned-borrow CONSUMPTION
  law (`&buf` and `&T` together, ruling `bedefea`) rides from phase 11;
  (2) table capacity economy (measured comfortable, waits for a dogfood
  case); (3) `check_telnetd.py`'s count-and-continue exposure; (4) the
  b2a ONE-ARM LENIENCY; (5) NEW, the twice-spoken string-fill refusal
  (checker cosmetic, above); (6) the phase-8/9 lists and the phase-7
  STAY list ride unchanged.

## Current state (Phase 14 complete)

Borrowed, held: a returned borrow gets a kind and a tethered, read-only
lifetime. The law in one sentence - **a `-> &T` / `-> &buf` call result
is a value with a KIND, not a number: binding it gives exactly a
READ-ONLY buf/struct NAME, tethered to the call's `&`/`&mut` arguments
resolved at use by (name, row, BIND-LINE) plus the open-region
GENERATION captured at bind; the name dies when any tether moves,
rebinds or leaves its region, dies ABSOLUTELY at every branch join
(borrows do not cross a branch, same tethers included), and a borrow
born inside a loop body dies at the loop.** (branch `kiln-14` cut from
main `a313242` - the spec+plan ride MAIN ahead of the cut, the merge is
a fast-forward; commits `f45d4fb` (Task 1: the word fix + the direct
B/S door), `faab79a` (Task 2: kind stamp, tethered bind, the whole
refusal set), `8c61c5c` (fix round F1-F5), `1165dad` (guard round: the
self-tether) + this close-out; the Task 1 review produced rulings
R1-R3 (folded into Task 2 as built), the Task 2 review verdict was NO -
five soundness findings F1-F5, all fixed as ruled - and the scoped
re-review cleared them with ONE minor (the self-tether core dump), also
fixed; records ride ONE commit on top, every number re-measured at this
head):

- **THE WORD FIX - CODE FIXED TO THE LAW** (the contradiction phase 10
  documented and `bedefea` kept visible since): a `-> &buf` RETURN
  travels the HEADER ADDRESS; lends still travel BYTES. The surgery is
  one instruction x2 - the `ldr r0, [r0, #8]` block load is dropped at
  the two NBorrow arms (field, root) ONLY on the RETBorrow return route
  (an `emret` flag cleared around `emit_args`: a call's arguments are
  lends). `bufamplend.s` is the witness: the return legs lose the `#8`
  load, the lend leg of the SAME file keeps it byte for byte. The door's
  atomicity proof is the flip itself: `err_bufamp_contract.kiln` ->
  `bufamp_contract.kiln` (git mv) - the exact program that carried the
  refusal for four phases now prints `hey`, the BYTES, not the header's
  words. The direct-result B slot takes both flavours (the struct
  base IS bytes); the S slot is buf-flavour only (R2 - the struct-flavour
  S refusal keeps the honest existing sentence, `err_borrowstat_struct`),
  and the door got its fit tail (R1): `write(1, lent(&g), 1000000)`
  traps "does not fit the ... byte target" both flavours
  (`borrow_overcount_buf`/`_struct`).
- **THE PHASE-12 DIFFERENCE (for the record)**: phase 12 proved block
  provenance UNREACHABLE mid-flow; here BIND-SITE IS CALL-SITE - the
  tether's arguments sit syntactically on the very statement (`NCall ->
  args -> NBorrow -> sym`), so the checker can record what no
  flow-insensitive pass could ever recover.
- **THE MEASURED KILLERS AND WHERE EACH DIES NOW** (every pre-fix
  signature was a LIE (a wrong value printed) or a CRASH, never an
  honest refuse; all pinned as executed refuses):
  b12 (referent moved into an owning call): `borrow_deadmove` - "borrow
    'a' is dead: 'o' was moved (moved at line 8)";
  b04 (tether's region closed under the borrow): `err_borrow_tetherregion`
    - "left its region (line 10)" (the message cites the USE line);
  b05 (referent rebound): `err_borrow_rebind` - "was rebound (line 7)";
  b11 (two arms bound different referents - compiled CLEAN at the parent
    and segfaulted): `err_borrowjoin_diff` / `err_borrowjoin_onearm` -
    "borrow 'a' must borrow the same thing on every path (branch at
    line 8)";
  F1 (dead tether laundered through a FRESH or SIBLING region, or the
    lend door - the depth compare passed all three, `out=[33]`/`[39]`/
    `[99]`/`[7]`): a monotonic open-region GENERATION (`rgen`) is the
    identity, compared at use - `err_borrow_launder_newregion`,
    `err_borrow_launder_sibling`, `err_borrow_lenddoor_launder` all speak
    the "left its region" family;
  F2 (chain-dangling: borrow OF a borrow, the real referent moved, the
    chain link never did, `out=[3]`): tether liveness is TRANSITIVE
    (`bth_alive` walks the chain) - `err_borrow_chaindead` - "borrow 'bb'
    is dead: 'pt' was moved (moved at line 11)";
  F3 (`&cb` at M grew the REFERENT's len through the shared lend,
    `3::hey`): the M-target guard extends to the borrow root -
    `err_borrowreserve_ref` - "M wants a &mut borrow: a returned borrow
    is read-only";
  F4 (the equal-tether join ACCEPT stood on the join SLOT mechanism,
    measured broken for ANY bound name at the parent - then-path
    SIGSEGV): the merge kill is ABSOLUTE, the tether compare deleted as
    dead law - `borrowjoin_same` REWROTE honestly to
    `err_borrowjoin_same` (+ `err_borrowjoin_deadtether`), golden gone;
    same-tether survival is DEFERRED with join-slot unification;
  F5 (borrow born in a while-body, used after the loop: `out=[3]`;
    never-ran loop: SIGSEGV on a never-born name): loop nesting recorded
    at bind (`mvblp`), a use at outer nesting refuses - `err_borrow_loopafter`
    / `err_borrow_loopnever` - "borrow 'aa' was bound in a loop body
    (line ...)"; born BEFORE the loop, read inside, stays legal
    (`borrow_loopbody`, `out=[35]`);
  self-tether (the re-review's ONE minor: `let aa = idp(&aa);` resolved
    `&aa` to the row the bind itself just opened, the capture recorded
    the self-link and the use recursed FOREVER - core dump rc -11 where
    the parent-of-parent exited 1): the capture skips a tether resolving
    to the row being bound - `err_borrow_selftether` pins the smallest
    crashing program with `## error: no such name` + `## exit: 1` (the
    harness gained the exact-exit hook for error cases; grep-verified
    the two headers were disjoint across all 380, nothing else moves).
- **THE NAME WORKS** (accepts, all executed): both kinds bound and read
  (`len`/index/field - `borrowbind_buf` prints `hey3`), `write(1, c, n)`
  through the bound name, lending onward `takes(&c)`, multi-lend callees
  (`borrow_multilend`), the `{static}` form forever (`glob()`), inner-
  region binds on live tethers (`borrowbind_inner`, R3's exemption needs
  a NON-EMPTY tether set - a by-value-callee result keeps the ordinary
  own-birth rule, `err_borrow_byval_region`), the chain-with-live-root
  (`borrow_chainlive`), the transitive tethers; discards of both kinds
  stay legal (law 8); the write doors all refuse in pinned wordings
  (push/clear/store/reserve/&mut-mint/move/clone/reassign - the one new
  short sentence is "cannot reassign 'a': a bound borrow keeps its
  target" - and int laundering incl. the builtin-`i` clause is shut
  with the EXISTING sentences).
- **THE MOVING SET, EXACT** (the phase's whole receipt): existing
  goldens MOVED: `bufamplend.s` (the word fix, two return legs) +
  `retborrow.s` `retownparam.s` `retelem.s` (law 1 - rewritten to READ
  THROUGH the borrow, the int-compare idiom gone); Task-1 door goldens
  that then moved at the R1 tail: `bufamp_contract.s` `bufamp_direct_b.s`
  (`bufamp_direct_s.s` cmp-IDENTICAL - an allowed M not taken);
  `borrowjoin_same.s` DELETED (257 lines, the F4 honest rename); every
  OTHER golden cmp-identical at every wave (the task sweeps: 168/0
  vs-parent at the guard round); all other new cases are A - suite 340
  -> 342 -> 369 -> 379 -> **380**, goldens 157 -> **168**.
- **THE PARITY RECEIPT at this head**: 168 accepting cases <-> 168
  goldens on disk, 0 missing, 0 orphaned; the `--bless` audit is EMPTY
  (git status golden/ clean after a full bless run).
- **BSS, MEASURED at this head**: host `kiln` `.bss` **37112 -> 67320
  (+30208 B)** (base rebuilt from `a313242` and measured side by side at
  this close-out; Task 2's mid-phase number was 57592 - F1's `rgen` and
  F5's `mvblp`/tether columns grew it further). The phase-11 precedent
  logic holds: compiler-side snapshot columns, NO size assert exists,
  the empirical gate is `--selfhost`, and it passed.
- **A PLAN CORRECTION (inline at the R1 line, this commit)**: the
  name-shape overshoot probe `write(1, &g, 1000000)` "writes 51" - the
  51 BYTES are right, but its EXIT was 1, not 0: the trap message IS
  part of the 51 and the original probe's pipeline masked the rc.
  Re-measured at this head under qemu: rc 1, 51 bytes, all of it the fit
  trap line.
- Gates at head `1165dad` (2026-12-09, all green): `make` green - the
  committed cc rebuilds `root/bin/kiln.bin` `d515f64a7cc1560d` 267087 B
  (honest chain: `387ed694` base -> `53433dbf` Task 1 -> `d515f64a` this
  head - the compiler grew ~43 KiB); `check_kiln.py --pc` `ok: 380
  case(s)`; bless audit EMPTY + parity 168/168; `check_sh.py --pc` `ok:
  9 cases` with `kilnown.kiln` AND `kilnown.out` git-diff EMPTY vs
  `a313242` (`wc -c` -> 0); `check_edit.py --pc` `ok: 14 case(s)`;
  `root/bin/editk.bin` `227f09f8` 37865 B UNCHANGED (`edit.kiln` has
  zero `-> &`); `make ref` + `check_ref.py` `identical: 38, excluded
  (init code): 4, excluded (newer builtins): 12, excluded (static
  syntax): 1, different: 0`; `make check` rc 0; `san_kiln.sh` `san
  suite: 760 runs, hits: 0` (2 x 380); `soup_kiln.py --seed 20261220`
  `soup: 3000 cases, seed 20261220, 0 hits, 0 timeouts` (FRESH, burned
  through 20261219). Board legs DONE at head, one at a time (standing
  go-ahead, by-id rule `/dev/ttyACM2`): `check_toolchain.py --selfhost`
  THE KEY LEG PASS - all SEVEN tools IDENTICAL and the GROWN kiln
  rebuilt ITSELF byte-identically on the board (`kiln2.bin 267087 bytes,
  root/bin/kiln.bin 267087 bytes: IDENTICAL`, 33.2 s), board-built
  `cc2.bin` passed test4..12/15, final `ok: selfhost`; `check_edit.py
  --board` FULL 16/16 GREEN (`ok: 16 case(s)`, `board
  192.168.1.150:2323`) - with ONE honest recovery note: the FIRST leg-2
  attempt died mid-sweep (the `tab` case's keystrokes bled into the
  shell, leaving it at a `>` continuation prompt the harness's `^X^X`
  reclaim cannot close; WiFi then dropped during diagnosis and the board
  hard-hung), the board was power-cycled per the repo rule (`uhubctl -l
  3-1.4 -p 4 -a cycle -d 3`), rejoined FarmNet, and the SINGLE re-run
  went 16/16 green first sweep. No SIGSEGV-shaped probe ever touched the
  board - the killers were compile-refused or qemu-executed only.
- **Walls unchanged**: this phase governs CONSUMPTION, not returns - the
  escape law, the `return &name` shape law and every RETURN-side err pin
  are untouched; `sret_call` stayed byte-identical all phase (one
  call-SITE widening beside it); `bind_first` not widened (discards
  live); `kilnown` needed zero change (its discard legs reach no reader).
- **NOTICED, NOT FIXED** (recorded, no ruling): the pre-14
  `rebind_region` DEPTH compare (same laundering shape F1 named for the
  tether channel - the family is on the deferred list); the j7 sret-name
  join accept (waits on join-slot unification); the loop secondwalk
  bumps `chk_depth` around re-entry, so re-entry binds see a deeper
  `mvblp` - conservative, can over-die only in the shadow; a MOVED
  PLAIN name at a contract-loop B slot still compiles (the pre-existing
  `!chk_arg` hole - `movedplain_write` pins the asymmetry; borrow rows
  got their own check); and a HARNESS gap: `check_edit.py --board`'s
  console reclaim (`^X^X`) does not recover a shell stuck at a `>`
  continuation prompt (a keystroke bleed past a dead editor) - a plain
  Ctrl-C/reset recovers it by hand; a reclaim that sends `^C` first
  would close the gap.
- **Deferred for a later phase** (the spec's list carried forward
  VERBATIM, plus the reviews' late adds): writable returns (`-> &mut` -
  needs signature-exported mutability + a callee-side law; THE NAMED
  NEXT PHASE); transitive forwarding `fn wrap(...) -> &Point { return
  id(&o); }`; bindings of plain lends (`let q = &x;`); the general b2a
  one-arm leniency and the pre-existing silent-alias family; join-slot
  unification (F4: any name bound in BOTH arms reads a slot only the
  else arm writes - measured at the parent for sret, its own phase;
  same-tether join survival waits on it); same-line loop rebirth
  (indistinguishable by (name, row, bind-line) - reads alias the newer
  object, no dangling, recorded not chased); the standing list: table
  capacity economy, `check_telnetd.py`'s count-and-continue exposure,
  the twice-spoken string-fill refusal; NEW, the pre-14 `rebind_region`
  depth-compare family (above); the phase-8/9 lists and the phase-7
  STAY list ride unchanged.

## Current state (Phase 15 complete)

Writable borrows out: **a `-> &mut T` / `-> &mut buf` arrow exports the
callee's write access, and the bound name is a FLAVOURED borrow whose
life is the phase-14 law UNCHANGED - the row carries one flavour word
(`mvbflag`: 1 shared, 2 writable, 3 shared+guard, 4 writable+guard),
BOTH lifetime laws apply to a guarded row and the EARLIER death speaks
ALONE and wins, ORDER IS LAW (the death gate is asked before any rights
test at every door), and one mistake speaks once (a dead row never hears
a rights sentence; a door's liveness question is the SAME question the
name doors ask - region open AND tether gate passed).** (branch
`kiln-15`, spec `2026-12-09-kiln-phase15-writable-returns-design.md`
`cb20e6e` + builder-check amendments + plan `f912bec`, with `origin/main`
merged in at `7feaf4a` `e70c4f4` `e6f90e3` `ab6cb0d`; commits `233a8e6`
(Task 1: grammar, flavour, rights doors), `a05005d` (fix round: ORDER at
the bare-name door + followable advice), `118000d` (Task 2: the lifetime
law in WRITE form, 25 pins), `8d65653` (fix 1: the mixed-signature
region guard), `e037a5e` (fix 2: BOTH laws, the door-liveness identity),
`48fb371` (fix 3: the shadow-save pointer truncation + the `mvrgen`/
`mvblp` restore) + this close-out; the spec was amended mid-phase by the
reviews at `1040448` (ORDER IS LAW), `2ce80c6` (one mistake speaks once),
`8237d7e` + `0b14811` (law 3's owned-param clause), `9c9b7f3` (BOTH laws,
earlier death wins); review 4 came clean and the controller then FOUND
THE CRASH (below) - records ride ONE commit on top, every number
re-measured at this head):

- **THE LAW AS BUILT**: one bit in the signature (`Fn.retmut`, `parse_ret`
  reads the `mut` word after the `&` as the param/lend spellings do; the
  malformed `-> &mut int` falls into the EXISTING "a borrow return wants
  a struct" sentence); the bind stamps flavour AND guard into the SAME
  `mvbflag` int - law 3's region guard is the second bit (`3` shared+
  guard, `4` writable+guard), `mv_flavour_name` normalises 3/4 back to
  1/2 for the doors and `mv_region_guarded` is the only reader that asks
  (R3's exemption in `region_open` narrows to "has tethers AND is not
  guarded") - NO new array: the encoding is the point, not a wish; the
  write doors (push/clear name+place, index/field store, the three M
  spellings, the mint door in `check_expr`'s NBorrow arm) refuse
  flavour 1 with the phase-14 sentences UNTOUCHED and pass flavour 2;
  the SYMMETRIC spelling law (`-> &mut` wants `return &mut name;`, `-> &`
  wants `return &name;`, each sentence spoken EXACTLY ONCE) plus
  ADVICE-MUST-BE-FOLLOWABLE (the non-borrow return path is flavour-aware
  so obeying a sentence never meets its twin); `emit.c` grew ZERO lines
  (`git diff 03eeee7 -- src/kiln/emit.c` EMPTY at this head, measured
  here) and goldens moved ZERO across the whole phase - the ONLY golden
  movement of the phase is the close-out bless of NEW accepting cases.
- **THE DEFECT LEDGER** (six entries, each with its executed evidence -
  every one of these was measured to be real BEFORE its fix commit):
  1. the BARE-NAME GATE (`f912bec` found, `233a8e6` fixed): the argument
     walk skips `mv_use` in argument position, so NO gate stood at the
     bare-name M door - opening the mark (`m_is_copy_target`) for
     flavour-2 rows WITHOUT the gate would have been the k7 dangling-
     WRITE hole; the mark and a MANUFACTURED `mv_borrow_gate` landed in
     the SAME commit, so no commit ever shipped the hole.
  2. the JOIN-FLAVOUR PRESERVE (`233a8e6`, law 7; the ruling corrected by
     the review at `1040448`): the branch-survivor downgrade `mvbflag[i]
     = 1` deleted a mut row's rights - it became `if (mvbflag[i] != 2)`,
     revert-it proof executed (reverted, the mut half refuses "push wants
     a &mut borrow"; kept, the write RUNS - `borrowmut_joinflavour_mut`).
  3. the DOOR ORDER at the join kill (`1040448` made it law, `a05005d`
     built it): the bare-name M arm tested flavour BEFORE the gate, so a
     join-killed DEAD mut row (the merge restore hands `mvbflag` back
     from `mvjb` - `mvjb[j] = 1` IS observable, contrary to my own first
     ruling) answered flavour 1 and was told "a returned borrow is
     read-only" while `push` on the SAME row spoke the honest join
     sentence - now the death gate precedes every flavour test, and the
     column stays because the row IS moved.
  4. the MIXED-SIGNATURE REGION GUARD (`8237d7e`/`0b14811` ruled,
     `8d65653` built): a borrow-returning fn with an OWNED parameter let
     a stray lend co-argument buy the row R3 immunity (the capture makes
     the tether set non-empty, and a non-empty set is exactly the
     exemption - executed: the after-close write RAN, heyheyA, into a
     block whose owner died); the callee's SIGNATURE decides -
     `fn_has_owned_param` captures NOTHING and the empty-tether R3 rule
     guards the row (the argument list cannot classify what the caller
     cannot see).
  5. the BOTH-LAWS RESTORE (`9c9b7f3` ruled, `e037a5e` built): fix 4's
     capture-skip guarded the row by its region INSTEAD of its tethers
     and thereby DELETED phase 14's move death (executed at `8d65653`:
     referent moved, region open, `push cb, 65` COMPILED and RAN - safe
     by the arena's accident, lawless by law); the guard became the
     flavour int's SECOND bit, the capture runs ALWAYS again, and a
     guarded row dies at the EARLIER death with each law firing ALONE
     (`err_borrowmut_mixedsig_move` speaks the tether sentence, `## never`
     the region sentence; the after-close pins keep the region sentence
     and `## never` the tether one) - and the door-liveness corollary:
     the shared-sigil M door and the bare-name door were asked only HALF
     the question (tether gate only), stacking a rights sentence onto
     death for region-dead rows; both now ask the name doors' question
     (`region_closed_s` - `region_open` IS that predicate plus its
     sentence, one decision) and speak rights only for a LIVE row.
  6. the HOST-ONLY POINTER-TRUNCATION CRASH (`48fb371`, found by the
     CONTROLLER after review 4 came clean): the loop's shadow save
     `mvssav` was `int[10*64]` and the `mvbteth` column round-tripped a
     POINTER through that int - on the x86-64 HOST an 8-byte pointer lost
     its top half and the next gate walked a half-restored tether list:
     the COMPILER segfaulted (rc 139, gdb-executed at `e037a5e`).
     PRE-EXISTING since phase 14 (`x4_p14.kiln` rc 139 on the phase-14
     build, re-measured there); the CLASS is any non-NULL tether list
     through a shadow restore that RAN - the trigger is any MOVED row at
     loop exit (pure-lend programs survive by never running the save;
     ONE added `take(d)` turns a survivor into rc 139, measured at HEAD
     AND at phase 14 - so the fix landed on the round-trip, not the
     signature path); the BOARD cannot see the class (a pointer fits an
     int there - one reason it survived). The fix: `mvssav` is `long` -
     in the cc subset and ALIASED to TINT, so the target keeps 4 bytes
     per slot and only the host grows: the board image is byte-identical
     except the +124 B of the newly-instructed `mvrgen`/`mvblp` restore
     rows (the same commit's briefed deferred fix), and the host `.bss`
     law is now **69880** (67320 is the old law - `48fb371`'s message is
     the justification: exactly +2560 = 640 slots x 4 host bytes,
     `mvssav` the only grower).
- **GATES at head `48fb371` (2026-12-09, all green, MEASURED at this
  close-out)**: `make clean && make` green - the committed cc rebuilds
  `root/bin/kiln.bin` `b574655669149976` 269711 B, and a SECOND cc
  rebuild of the same sources is byte-IDENTICAL (`cmp` clean - the cc
  determinism receipt); `check_kiln.py --pc` `ok: 455 case(s)` zero FAIL;
  the bless audit: 26 ADDED goldens, ZERO `M` lines (not one pre-existing
  golden moved - `git diff HEAD --stat tests/kiln/golden` 0 lines), and
  PARITY both directions 194 accepting cases <-> 194 goldens on disk,
  0 missing, 0 orphaned (194 = 168 tracked + the 26 this bless earned;
  suite 455 = 194 accepting + 261 error); `check_sh.py --pc` `ok: 9
  cases`; `check_edit.py --pc` `ok: 14 case(s)`; `make check` rc 0;
  `check_ref.py` `identical: 38, ... different: 0`; `san_kiln.sh` `san
  suite: 910 runs, hits: 0` (2 x 455); soup `soup: 3000 cases, seed
  20261221, 0 hits, 0 timeouts` (FRESH, burned through 20261220);
  `size build/host/kiln` `.bss` **69880** (the NEW law, the sanctioned
  `mvssav` widening of `48fb371` - host-only, the BOARD `.bss` moved by
  zero); `root/bin/editk.bin` sha256 `227f09f8...` 37865 B UNCHANGED;
  `git diff 03eeee7 -- src/kiln/emit.c` 0 bytes. Board legs NOT run at
  this close-out (a NO-BOARD close-out, by the plan): the controller
  runs them afterwards, and `--selfhost` re-baselines `root/bin/kiln.bin`
  269711 B on the board there.
- **SUITE AND GOLDEN GROWTH, exact**: suite 380 -> 408 (Task 1, +28) ->
  416 (fix round, +8) -> 441 (Task 2, +25) -> 445 (fix 1, +4) -> 450
  (fix 2, +5) -> **455** (fix 3, +5); goldens 168 -> **194** - every one
  of the 26 additions is a NEW accepting case's first golden, blessed at
  this close-out and committed here; every pre-existing golden cmp-
  identical at every wave of the phase and at this bless.
- **DEFERRED, UPDATED** (carried forward from the spec's list and the
  reviews): the shadow-walk non-restore entry is now **FIXED** -
  `mvssav` saved `mvrgen`/`mvblp` and never restored them; both are
  restored in `48fb371`, inertness RE-PROVEN (no-restore build vs the
  full build over all 455 pins, verdicts AND emitted `.s`, 0 differences
  per that commit). CARRIED: the dead place at M speaks TWICE (the form
  sentence, flavour-blind - pre-existing, identical for the shared
  arrow); the read doors ignore the moved flag the write doors enforce
  (memory-safe; the law WORDING for reads is what is missing); a dead
  name used twice in one statement is refused twice (per-use, identical
  at the parent); join-slot unification (same-tether join survival waits
  on it); same-line loop rebirth (aliases the newer object, no dangling
  - recorded); the pre-14 `rebind_region` depth-compare family; the
  writable-param aliasing notes; table capacity economy;
  `check_telnetd.py`'s count-and-continue exposure; the b2a ONE-ARM
  leniency; the twice-spoken string-fill refusal; `check_edit.py
  --board`'s reclaim cannot close a `>` continuation prompt; AND NEW,
  the review-4 watch item: a mut+guard row's guard bit rides SOLELY on
  `mv_pop`'s verbatim column copy - the patched-loss P2 experiment showed
  nothing else repairs it; documented, WATCH IT (any future change to
  the stash/pop machinery must keep that copy verbatim or re-derive the
  bit).
- **PROCESS LESSONS worth keeping**: the harness gained the `## never:`
  hook (absence pinning - the death-alone pins are `## once` + `## never`
  halves covering every sentence that must NOT speak); a SUSPECT latent
  bug is retired by a CORPUS-WIDE differential sweep against the fix (the
  shadow-walk entry was chased, measured inert, then fixed and re-proven
  by the whole-corpus verdict + `.s` sweep, never argued); piped `echo
  $?` measures the PIPE, not the program - this lie nearly hid the
  rc-139 crash (capture the rc directly, per `48fb371`); the hash
  convention is **sha256**; and `make clean` deletes `host_linux`, so a
  from-clean `make check` needs `make host` first (its `check_toolchain
  --pc` leg says so - run between `make` and `make check`).
- **What a newcomer must know** (the laws in one place): the four
  `mvbflag` values (1 shared, 2 writable, 3 shared+guard, 4 writable+
  guard - the guard is the same int's second bit, `mv_flavour_name`
  normalises); the REGION-GUARDED law (an owned-param callee's row keeps
  BOTH laws and the EARLIER death wins, speaking ALONE); ORDER IS LAW
  (at every door the death gate precedes any flavour/rights test - a
  dead name's problem is death, not permissions); ONE MISTAKE SPEAKS
  ONCE (no rights sentence about a dead row; a door's liveness question
  is region open AND tether gate passed - the same question everywhere);
  and the HOST-ONLY POINTER CAVEAT - any checker column that round-trips
  a POINTER through the loop shadow save (or any other int store) MUST
  use `long` (cc aliases it to 4 bytes on the target), or the host build
  truncates and the board never shows the bug.

## Current state (Phase 16 complete)

Moved means moved, at every door: **the contract loop's B/S/M NAME arms -
the byte-doors that today SKIP plain names behind `mv_borrowed` - run the
SAME move check `mv_use` always performed, so a MOVED plain owned name
refuses at `write`/`read`/`reserve`/`arg`/`stat`/`exec` with the ONE move
sentence, and the ORDER at those arms is REGION, then MOVE, then
FORM/FLAVOUR - the region question asked EXPLICITLY and SILENTLY first
(law 3a, measured: a move-first gate double-speaks every after-close
shape).** (branch `kiln-16`, spec
`2026-12-09-kiln-phase16-moved-at-every-door-design.md` + plan `fb72594`,
review 1's amendment `41e92a4` (law 3b + the join-revive close-out pin),
`origin/main` merged in at `2cea0c3`; commits `ca3b1e5` (Task 1: the
doors, 13 error pins + 2 accept pins, the honest IN-PLACE flip) + this
close-out; records ride ONE commit on top, every number re-measured at
this head):

- **THE LAW AS BUILT**: the widened NAME arms take a plain name where
  they once gated on `mv_borrowed(...)` alone; the move check is ONE
  decision split the phase-15 way - `mv_dead_plain_s` the SILENT
  predicate (`!s` -> 0, `mv_borrowed` -> 0: borrow rows belong to the
  phase-14/15 gate, `mv_find` miss -> 0, else `mvstate != LIVE`) sits
  immediately before `mv_use` the SPEAKER; the gate lands directly after
  `mbor = 0;` BEFORE the borrow arm, and at a double-death (region-dead
  AND move-dead) name it tests SILENT `region_closed_s` FIRST and says
  NOTHING - the argument walk's `region_open` has already spoken the
  region sentence, and a gate that asks the MOVE question without first
  asking the region question DOUBLE-SPEAKS (builder-check C, measured -
  this is law 3a, the phase's order clause); else `mv_use` speaks the
  move sentence before ANY form or flavour test, and each branch sets
  `mbor = 1` so the flavour doors skip the dead row. Law 3's teeth: the
  S form condition and the B form condition RIDE `&& !mv_dead_plain_s`
  - a dead row's death sentence is NEVER followed by a form sentence
  (the moved STRUCT at `write` answers the move sentence ALONE; live
  wrong-type rows keep their EXACT pinned wordings). Law 4 lands free:
  the WHOLE argument walk completes before the contract loop tests ANY
  slot, so `write(1, b, eat(b));` - the B slot EARLIER in the source
  than the move - REFUSES with the move cited on its own line (silent
  at head, printing the moved bytes). ONE reused sentence -
  `use of 'X' after it was moved (moved at line N)` - printed from its
  TWO sites (`mv_use`, the place twin `mv_use_place`) but it is ONE
  sentence; the literal-multiset audit vs the parent was EMPTY BOTH
  DIRECTIONS (re-run at this close-out against `fb72594`: 290 = 290
  literals, `diff` clean). ZERO emit change (`git diff 03eeee7 --
  src/kiln/emit.c` measured 0 lines at this head). The flip is honest IN PLACE:
  `movedplain_write.kiln` `## expect: A` became `## error` + `## once:`
  + `## never: B contract` with its ON-RECORD comment rewritten (phase
  14 pinned the borrow-row refusal and left this twin compiling; phase
  16 law 2 closes it), and its golden was `git rm`'d PROCEDURALLY -
  an error case never reaches the golden check and there is no orphan
  detector, so the parity audit is what enforces it. MEASURED
  DIVERGENCE, pinned as it speaks: `read`'s buf slot is the M contract
  (`read:34:iMi`), NOT the B NAME the spec's law 2 lists - the pin's
  comment records it. Law 3b, measured and ACCEPTED: the form ride also
  reads the ROOT name of an `NBorrow` argument (the parser keeps `sym`
  there), so a dead name met THROUGH its borrow sigil at a B/S slot lost
  its stacked form sentence too - parent spoke move+form, the fix speaks
  the move ALONE, the double-death twin the region ALONE; the direction
  is law 3's own and the LIVE `&mut b` wording is byte-identical.
  Join-revive stays dead on the untaken arm: the close-out pin
  `err_moved_joinrevive_l` (`eat(b); if (t) { b = z; }` with runtime-0
  `t`, then `write(1, b, 1)`) refuses with the move sentence ONCE -
  `tests/kiln/err_moved_joinrevive_l.kiln:20: use of 'b' after it was
  moved (moved at line 18)`, rc 1, the `moved at` line the ORIGINAL
  `eat(b);` (the join downgrade keeps it) - while the parent build
  (re-verified by check.c/emit.c sha256 against `fb72594`) COMPILES it
  (rc 0) and RUNS it, printing the moved byte `h` (rc 0,
  `qemu-arm ./host_linux -r root` - the exact hole law 2 closes, the
  carried MOVED-on-any-join law running at the parent only because the
  door was blind).
- **THE DEFECT/FINDING LEDGER** (review 1, every entry with its
  disposition): **NO holes** - the fix set was sound. WEAK = the law-3b
  NBorrow side path above: not a bug (law 3's own direction, the live
  row untouched), accepted and RECORDED IN THE SPEC at 3b by `41e92a4`.
  The join-revive OBSERVATION -> the close-out pin `err_moved_joinrevive_l`
  (above, A/B executed at this close-out). THE PHASE'S MAIN NEAR-MISS:
  the builder-check's law-3a discovery - a naive gate that tests MOVE
  before REGION double-speaks on every double-death shape (region
  sentence + move sentence), which would have broken every `## once`
  pin on after-close shapes; the region-first-silent-asking clause is
  what `ca3b1e5` built and `err_moved_afterclose_l` pins (the one error
  pin that passes on the parent too - it guards the ORDER at the new
  site, not a hole, recorded at Task 1). And the M-door-after-close:
  region ALONE at bare M - unpinned in Task 1, confirmed fine by review
  (the walk already speaks there).
- **GATES at head `2cea0c3`+pin (2026-12-09, all green, MEASURED at this
  close-out)**: `make clean && make` green - the committed cc rebuilds
  `root/bin/kiln.bin` sha256 `e690f0bf...` **270347 B**, and a SECOND cc
  rebuild of the same sources is byte-IDENTICAL (`cmp` clean - the cc
  determinism receipt); `make host` and `make ref` rc 0; `check_ref.py`
  `identical: 38, ... different: 0`; `make check` rc 0 (`make clean`
  deletes `host_linux` - `make host` ran between, per the phase-15
  lesson); `check_kiln.py --pc` `ok: 471 case(s)` zero FAIL; the bless
  audit: `check_kiln.py --pc --bless` then `git status --porcelain
  tests/kiln/golden` **ZERO changes** (every golden was blessed at Task
  1 and the close-out pin is an error case - the suite answer is the
  audit); PARITY both directions **195 accepting cases <-> 195 goldens
  on disk, 0 missing, 0 orphaned**; `check_sh.py --pc` `ok: 9 cases`;
  `check_edit.py --pc` `ok: 14 case(s)`; `san_kiln.sh` `san suite:
  942 runs, hits: 0` (2 x 471); soup `soup: 3000 cases, seed 20261222,
  0 hits, 0 timeouts` (FRESH - 20261221 is burned); `size build/host/kiln`
  `.bss` **69880 UNMOVED** (checker logic, not data - the phase-15 law
  held); `root/bin/editk.bin` sha256 `227f09f8...` 37865 B UNCHANGED;
  `git diff 03eeee7 -- src/kiln/emit.c` 0 lines. Board legs NOT run at
  this close-out (a NO-BOARD close-out, by the plan): the controller
  runs them afterwards, and `--selfhost` re-baselines `root/bin/kiln.bin`
  to **`e690f0bf...` 270347 B** on the board there (checker code moved,
  +636 B over phase 15's `b5746556...` 269711 B).
- **SUITE AND GOLDEN GROWTH, exact**: suite 455 -> **470** (Task 1, +15:
  13 error pins + 2 accept pins; the flipped pin counts as an error
  case) -> **471** (this close-out, the join-revive pin); goldens 194 ->
  **195** (one `D` - the flip's golden `git rm`'d - and two `A` -
  `movedalive_doors.s` and `movedrebirth_write.s` earning their first
  goldens at Task 1's bless; ZERO pre-existing golden moved, re-measured
  at this bless); 471 = 195 accepting + 276 error.
- **DEFERRED, UPDATED**: the read-doors entry (phase 15: "the read doors
  ignore the moved flag the write doors enforce") is **CLOSED** - this
  phase IS that entry. CARRIED, precisely: the dead PLACE at M speaks
  TWICE (move+form) - what survives is REAL PLACES at M/B:
  `write(1, s.n, 4)` with moved `s` still speaks move+form on BOTH
  builds (spec 3b, measured old-vs-new); the NBorrow dead-NAME twin
  does NOT belong to this entry any more - it lost its stacked form
  sentence with law 3b and speaks the move ALONE; per-use double-speak
  (a dead name used twice in one statement refuses twice, identically)
  - gained nothing new this phase; join-slot unification (same-tether
  join survival waits on it); same-line loop rebirth (aliases the newer
  object, no dangling - recorded); the pre-14 `rebind_region`
  depth-compare family; the b2a ONE-ARM leniency; table capacity
  economy; `check_telnetd.py`'s count-and-continue exposure; the
  twice-spoken string-fill refusal; `check_edit.py --board`'s reclaim
  cannot close a `>` continuation prompt; AND the phase-15 watch item
  intact: a mut+guard row's guard bit rides SOLELY on `mv_pop`'s
  verbatim column copy - any change to the stash/pop machinery must
  keep it verbatim or re-derive the bit.
- **PROCESS LESSONS worth keeping**: sweep DENOMINATORS must be cross-
  checked - the review's differential sweep counted 457 UNTOUCHED files
  + 1 flip and the implementer's counted 458 TOTAL: they AGREE, and
  `git show --name-status` is what proves it (report the denominator
  shape, not just the count); `R077` golden PAIRINGS in `git show`
  output are rename DISPLAY, not disk state - verify goldens with `ls`
  before believing a pairing; and the two `rc=127` receipts in this
  phase's A/B runs show per-file rc capture pays (a missing file
  masquerading as a verdict is caught the same way as a masked pipe).
- **What a newcomer must know** (the laws in one place): the byte-doors
  are the contract loop's B/S/M NAME arms, and their order is
  REGION -> MOVE -> FORM/FLAVOUR with the region question asked
  EXPLICITLY and SILENTLY there (the walk's `region_open` has already
  spoken it - the gate must not speak it twice); `mv_dead_plain_s`
  EXCLUDES borrow rows on purpose (the phase-14/15 gate owns them -
  don't "unify" the two gates); the move sentence has TWO print sites
  (`mv_use` name + `mv_use_place` place) but is ONE sentence and the
  literal multiset is frozen BOTH directions; `read` is an M door
  (`read:34:iMi` - the spec paper said B, the pin records the truth);
  and law 4's WALK-THEN-TEST shape - the contract loop tests slots only
  after the WHOLE argument walk has run, which is exactly why a move in
  a co-argument condemns a slot that precedes it in the source.

## Current state (Phase 17 complete)

One mistake, one sentence - now at PLACES: **when the ROOT of a place is
dead - a field like `s.n` whose `s` was moved, or a field met through a
dead borrow - the place speaks its DEATH sentence ALONE at every contract
door: every type-shape sentence that would also fit RIDES the silent
predicate and never stacks behind the death, and nothing is removed
anywhere - the type sentence still speaks, ALONE, for a LIVE place.**
(branch `kiln-17`, spec
`2026-12-09-kiln-phase17-one-sentence-at-places-design.md` at `3039a5e`
+ the builder-check amendment and plan `67f36ee`; commit `abe4960`
(Task 1: the rides, 13 error pins + 1 accept pin, both ruling pins, the
builder-check STOP raised and RULED) + this close-out - review 1 found
NO holes and left ONE accepted observation, the content SWAP below;
records ride ONE commit on top, every number re-measured at this head):

- **THE LAW AS BUILT**: the fix is entirely on the contract loop's FORM
  side - the walk already speaks the death once; the loop was the one
  still stacking. ONE silent predicate family rides NINE conditions in
  `mv_check_contracts`: `mv_bgate_dead_s` (NEW - derived
  condition-for-condition from `mv_borrow_gate`'s THREE refusal arms,
  arm-for-arm, over the SAME rows; its silent half `bth_alive` already
  existed; reads EXISTING state only - zero storage, zero literals),
  `place_root_dead_s` (root moved or region-dead; its BORROW arm
  delegates to `mv_bgate_dead_s`) and `nborrow_target_dead_s` (the same
  question asked of the borrow node's TARGET). The rides carry the tags
  in the code: `// SIM A`, the four builtin-loop rides - the LEND door
  (`a field lends through a borrow`), the S form, the B form, the
  generic M (`the M contract wants a live Buf name`) - and `// SIM D`,
  the five user-param rides - `this parameter borrows, pass & or &mut`,
  the user `&mut` arm, the buf-borrow `&mut only`, the kind mismatch
  (`wants a G, this is a S`) and `a borrowing parameter borrows a Buf`.
  NINE, not the four the reference sim carried, for two measured
  reasons: silencing the user-param BARE-FORM condition ALONE lets the
  `&mut` condition speak INSTEAD (measured - a dead place at a `&mut`
  param stacked `this parameter is &mut, pass &mut` after its death),
  and the buf-borrow family must ask the question of the borrow's
  TARGET, never the parameter's shape - a dead root ABORTS the argument
  walk BEFORE the field stamp lands, so asking the stamp there would
  ask nothing (the node is UNSTAMPED). The bare-name door needs NO ride
  (`mv_use` already short-circuits bare names). `mv_bgate_dead_s`
  mirrors the gate and stays SILENT and SEPARATE; `mv_dead_plain_s` and
  BOTH gates stay SEPARATE too - do not unify them: each owns its own
  rows (plain names / the phase-14/15 tether gate / the phase-17
  borrow-arm question). The move sentence keeps its exactly TWO print
  sites; the literal multiset of `check.c` stays frozen BOTH directions.
- **TWO RULINGS, measured, EXECUTED by pins - do not re-open them as
  bugs**: (1) FILL - one string literal wrongly filled into N owning
  fields speaks `assigned here (field fills once)` ONCE PER FIELD, and
  that IS once per mistake: N wrongly-filled fields are N mistakes;
  `fillstrlit` UNCHANGED - the phase-16 "twice-spoken string-fill
  refusal" entry is CLOSED BY RULING, not by code. (2) PER-USE - the
  same moved name used twice in one statement (`write(1, b, len b)`
  with moved `b`) refuses with the move sentence ONCE PER USE, and that
  IS once per mistake: the illegal USE is the mistake. A per-STATEMENT
  memory was REJECTED with evidence - two SEPARATE move statements on
  ONE line move the name TWICE and each is its own mistake, so a
  statement-granular memory would UNDER-speak real doubles; the walk
  has no per-statement identity and one is ruled OUT, not deferred.
  `tests/kiln/moved_peruse_l.kiln` executes the ruling: two illegal
  uses, two sentences, DELIBERATELY no `## once:` - identical text on
  one line is an artifact of two uses sharing a line, not double-speech
  about one mistake.
- **THE DEFECT/FINDING LEDGER** (every entry with its disposition):
  RECON found the door x place-shape matrix and ONE new leak (the bare
  STRUCT BORROW at a user `&mut` param - carried below, not this law's
  disease). BUILDER-CHECK earned its keep - the reference sim was
  INCOMPLETE: it missed the TWO user-param doors, the `&mut`
  SPEAK-INSTEAD cell (the reason the ride list is nine), the
  kind-mismatch cell (a dead twin at `wants a G` must ride, the live
  twin keeps its line - `err_place_kind_l`) and the generic-M ride; it
  raised the `dbor2` STOP, which the controller RULED. THE STOP RULING
  (`dbor2`): `let cs = held(g, &mut s);` with a BY-VALUE `g`, then
  `let z = g;`, then `write(1, cs.b, 4)` speaks TWO lines and STAYS
  TWO - NOT a double-speak: the lines cite different lines about
  DIFFERENT mistakes (use-after-move of `g`; and the LEND advice for a
  borrow that is ALIVE - verified: the gate answers `cs` LIVE there,
  bare `write(1, cs, 4)` speaks only the B form, and that sentence is
  byte-identical to the frozen live-row advice, pinned as
  `place_live_leindoor_l`). REVIEW 1: NO holes; ONE accepted
  OBSERVATION - at a dead BORROW met BARE at a user `&mut` param the
  one-line CONTENT SWAPS: the parent spoke only the unfollowable `this
  parameter is &mut, pass &mut`, the branch speaks only the gate's
  death (exactly the door the SIM D ride covers); rc 1 both,
  law-conformant, NO pin asserts the old text. Review 1 also listed
  `match`/`clone` as doors that DO NOT EXIST - wrong for `clone`, and
  the controller measured it instead: `clone s in r` on a moved `s`
  answers with CLONE's OWN death sentence alone (`clone wants a live
  value: 's' was moved (line N)` - a THIRD literal with its own
  wording, outside the audited two-site move sentence), and
  `clone s.b in r` on a moved ROOT answers the MOVE sentence alone -
  ONE line at both, parent and branch. So clone needed no ride
  because it already obeys the law: a door with its own death
  sentence stacks no form sentence at all. For the auditors: this
  clone literal is its OWN sentence with TWO print sites (:2295 and
  :2300, struct and buf arms) - do not confuse it with the move
  sentence's own two sites (`mv_use`/`mv_use_place`).
- **GATES at head `abe4960` (2026-12-10, all green, MEASURED at this
  close-out, every rc captured directly)**: `make clean && make` rc 0 -
  the committed cc rebuilds `root/bin/kiln.bin` sha256 `1088b21b...`
  **272143 B**, and the Makefile's OWN cc line reproduces it
  byte-IDENTICALLY (`cmp` clean - the cc determinism receipt; note
  `CC_HOST = src/compiler/cc`, there is NO `build/host/cc`); `make
  host` rc 0 (`make clean` deletes `host_linux` - the phase-15 lesson,
  re-paid); `make check` rc 0; `make ref` rc 0 and `check_ref.py`
  `identical: 38, ... different: 0`; `check_kiln.py --pc` `ok: 485
  case(s)` zero FAIL; the bless audit `check_kiln.py --pc --bless` then
  `git status --porcelain tests/kiln/golden` **ZERO changes** (every
  golden already committed at Task 1 - nothing may move); PARITY both
  directions **196 accepting cases <-> 196 goldens, 0 missing, 0
  orphaned**; `check_sh.py --pc` `ok: 9 cases`; `check_edit.py --pc`
  `ok: 14 case(s)`; `size build/host/kiln` `.bss` **69880 EXACT**
  (text 147664, dec 221597 - ZERO storage added); `git diff 03eeee7 --
  src/kiln/emit.c` 0 lines; the literal multiset of `check.c` vs the
  parent `main` diff-EMPTY BOTH directions, **290 = 290**, sorted-
  multiset md5 equal; `san_kiln.sh` `san suite: 970 runs, hits: 0`
  (2 x 485); soup `soup: 3000 cases, seed 20261223, 0 hits, 0
  timeouts` (FRESH - 20261222 is burned); `root/bin/editk.bin` sha256
  `227f09f8...` 37865 B UNCHANGED; `root/bin/kiln.bin` `1088b21b...`
  272143 B EXACTLY Task 1's report - the NEW `--selfhost` baseline
  (+1796 B over phase 16's `e690f0bf...` 270347 B, checker code
  moved). Board legs NOT run at this close-out (a NO-BOARD close-out,
  by the plan): the controller runs `check_toolchain.py --selfhost`
  there - it re-baselines `root/bin/kiln.bin` to the hash above - and
  `check_edit.py --board`, one at a time.
- **SUITE AND GOLDEN GROWTH, exact**: suite 471 -> **485** (Task 1,
  +14: 13 error pins - the place matrix `err_place_b_write_l`/
  `err_place_s_open_l`/`err_place_m_read_l`/`err_place_m_reserve_l`/
  `err_place_kind_l`/`err_place_split_l`/`err_place_region_l`/
  `err_place_userparam_l`/`err_place_useramp_l`/`err_place_usermut_l`,
  the borrow twins `err_borrowdead_b_l` + `place_live_leindoor_l`, and
  the ruling pin `moved_peruse_l` - and 1 accept pin
  `place_live_parity_a`); goldens 195 -> **196** (`place_live_parity_a.s`
  NEW at Task 1's bless, ZERO pre-existing golden moved - re-measured
  at this bless); 485 = 196 accepting + 289 error. The parent A/B of
  the once-pins is UNUSUALLY CLEAN this phase: the parent refuses
  TWICE where the branch refuses ONCE, so every `## once:` pin fails
  at the parent by construction.
- **DEFERRED, UPDATED**: the dead-PLACE-at-M/B double-speak (phase 16:
  "`write(1, s.n, 4)` with moved `s` still speaks move+form on BOTH
  builds") is **CLOSED** - this phase IS that entry. The twice-spoken
  string-fill refusal is **CLOSED BY RULING** (fill speaks once per
  FIELD = once per mistake, `fillstrlit` unchanged); the per-use
  double-speak is **CLOSED BY RULING** (once per USE = once per
  mistake, with the rejected-memory evidence recorded so the entry
  does not re-accrue). NEW, carried WITH its ruling: a borrow RETURNED
  from a BY-VALUE argument is not tethered to that argument's liveness
  (the real question inside the `dbor2` STOP - a soundness/aliasing
  question needing new per-row state; `mv_tether_capture` is
  NBorrow-ONLY, a frozen capture law, do not widen it casually); the
  `param_barestruct` family - a dead BARE compound name at a user
  `&mut` param never hears the death sentence there (the form sentence
  speaks alone; silencing it would SUBSTITUTE content, a different
  law's work); and review 1's three UNDECIDEDs, all three CLOSED by
  the controller's executed follow-ups: dead MIDDLE places (the
  language refuses the split, so no shape exists to pin); the
  guarded-row x all-doors matrix - there IS no guarded-row state
  (rows are LIVE/MOVED plus the borrow flavour columns, no third
  kind); and the 64-row table overflow interaction (MEASURED, 65
  struct roots moved and place-used in one fn, both builds: the
  overflow itself is parent-IDENTICAL - rows past 64 are refused
  LOUDLY, one `too many owned values in one function to track
  moves` per overflowing binding - and the new predicates are pure
  READERS (`mv_find` only): tracked rows still die ONCE under the
  pressure, and an UNTRACKED root answers NOTHING, so its FORM
  sentence survives and the cell still REFUSES - the silence FAILS
  OPEN and cannot open a hole). CARRIED untouched from phase 16: join-slot
  unification; same-line loop rebirth (aliases the newer object, no
  dangling - recorded); the pre-14 `rebind_region` depth-compare
  family; the b2a ONE-ARM leniency; table capacity economy;
  `check_telnetd.py`'s count-and-continue exposure; `check_edit.py
  --board`'s reclaim cannot close a `>` continuation prompt; AND the
  phase-15 watch item intact: a mut+guard row's guard bit rides SOLELY
  on `mv_pop`'s verbatim column copy - any change to the stash/pop
  machinery must keep it verbatim or re-derive the bit.
- **PROCESS LESSONS worth keeping**: the literal-multiset audit counts
  `"` characters INSIDE COMMENTS - the new predicates' comments carry
  NO `"` at all, because the reference sim's `check.c` failed
  291 != 290 exactly that way until its comments were reworded; a sim
  or A/B build of the kiln needs `build/host/{as,ld,ar}` under its OWN
  scratch root or EVERY corpus file false-DIFFs; `make clean` deletes
  `host_linux` - run `make host` before `make check` (phase-15
  lesson, re-paid); and audit greps belong at the TOP level - run
  inside a double-quoted `$( )` the shell re-quotes the pattern and
  this close-out measured a phantom `289` before the direct re-count
  gave the true `290 = 290` with equal multiset hashes (the
  diff-based audit itself was never affected).
- **What a newcomer must know** (the laws in one place): the FORM
  conditions go silent behind a dead place's DEATH by RIDE, never by
  removal - a LIVE place keeps its exact form/flavour sentences
  (`place_live_parity_a` compiles AND runs on both builds); there are
  NINE rides, not four, and the two cells that teach why are the user
  `&mut` SPEAK-INSTEAD and the TARGET question of the buf-borrow
  family (the field stamp NEVER lands past a dead root);
  `mv_bgate_dead_s` mirrors `mv_borrow_gate`'s refusal arms
  arm-for-arm and must stay SILENT and SEPARATE from `mv_dead_plain_s`
  and from the gate itself; the move sentence has exactly TWO print
  sites and the `check.c` literal multiset is frozen BOTH directions
  at 290; `.bss` is 69880 EXACTLY with ZERO storage behind this phase
  - growth there means the gate question grew its own field, which the
  law forbids (read EXISTING state only); and the two rulings (fill
  once per FIELD, per-use once per USE) are LAWS, not bugs pending a
  fix.

## Current state (Phase 18 complete)

Ten real tools, byte for byte: **the OS ports its OWN command tools to
kiln - `echo cat head tail wc hexdump cmp grep cp write` ship as
`Xk.bin` twins that answer with the SAME stdout bytes, stderr bytes and
exit code as the C tools on every case, and the goldens are BLESSED FROM
THE C TOOLS, never hand-written - and the two hazards a port would have
hit silently are CLOSED (H1, the bare STATIC Buf borrow) or PINNED AS
LAW (H2, the unterminated argv word).** (branch `kiln-18`, spec
`2026-12-10-kiln-phase18-command-ports-design.md` at `9748363` + the
builder-check amendment `88099f1` + plan
`2026-12-10-kiln-phase18-command-ports.md`; commits `d3303b1` (Task 1:
the H1 close, the H2 pin, the `check_ports` harness, echo+wc ride it),
`7d03403` (Task 2: cat head tail cmp write), `bf782a9` (Task 3: the
three stressors hexdump grep cp + the gap doc), `b2ff38b` (review fix:
the four HIGHs), `6cf7aa4` (review round 2: the death rule tells the
runner's truth, the cp row tells C's) + this close-out (the 18 `# board:`
carve-out comments + the records, a NO-BOARD close-out) - two adversarial
review rounds found 4 HIGH + 2 MEDIUM, all fixed and re-proven; records
ride ONE commit on top, every number re-measured at this head; the gap
doc `docs/kiln-ports.md` carries the per-tool table and the named gaps
with receipts):

- **THE LAW AS BUILT - a port is byte-identical or it is not a port**:
  the harness `tools/check_ports.py` runs the C tool to PRODUCE every
  golden (cases under `tests/ports/cases/` = fixture tree + argv +
  stdin; FRESH fixture copy per leg; stdout BYTES + stderr BYTES + rc
  compared) - the `check_edit.py` golden model, NOT the hand-written
  `## expect:` model; hand-writing a golden is the law-1 violation. The
  C tools' conventions are CARRIED, not judged: every diagnostic on
  stdout, `wc`'s and `grep`'s differing usage codes, `cmp` reserving 1
  for "differ". Masks by NAME, exactly ONE ships: `free` (`free-digits`,
  heap numbers vary run to run, reason in the harness's MASKS table; the
  C binary runs on BOTH legs so the mask is proven on same-binary bytes
  before any port rides it). Ports ride BESIDE the C tools (`Xk.bin`,
  the `editk` naming); the C tools keep their names and bytes, and the
  self-hosting toolchain is not ported at all. The fight-list is CASED,
  not fixed: all diagnostics on stdout, `cat` stops at the first missing
  file, `grep` rc 2 on usage beats found, `cmp`'s differ line has no
  prefix, `write`'s EOF dot rule, `wc`'s failed-file width rule.
- **H1, CLOSED STATIC-ONLY at the checker**: a bare Buf name at a user
  fn's `&` parameter compiled clean and SEGFAULTED (rc 139) - a `&fb`
  argument is MARKED so emit pushes the HEADER address, a bare `fb`
  arrives unmarked and emit loads word 0 of the slot: DATA in a STATIC
  Buf. The builder-check NARROWED the close: an OWNED or region-born
  buf's slot word 0 already HOLDS the header, so their bare forms
  COMPILE AND RUN today and stay legal. The predicate
  (`KBuf && !ismut param && bare STATIC KBuf name`) rides the EXISTING
  `this parameter borrows, pass & or &mut` condition - zero new compiler
  sentences (the `check.c` literal multiset stays 290 = 290 BOTH
  directions), zero emit change, `.bss` unmoved. The pin
  `h1_static_buf_borrow_l` has the phase's most unusual parent A/B: it
  PASSES (refuses) at head and the parent COMPILES IT AND DIES, rc 139.
  The emitter-side question (make the bare STATIC form WORK) is recorded
  as a FEATURE for a widening wave, not a soundness fix.
- **H2 and the `argz` ruling**: `arg(i, b)` copies bytes and does NOT
  terminate them, and the path doors read C strings - long-path-then-
  shorter-existing through one bare `arg` answers `-1` for a file that
  EXISTS (stale tail). The cure is the six-line inline fn per port
  (copy, `push b, 0`, return the length; print the length `argz`
  returns, never `len b`). The PRELUDE home was REJECTED with the
  measured cost: `argz` in `prelude.kiln` moves **191 of 196 goldens**
  (192 of 198 accepted binaries; builder-check, controller re-count).
  The mechanism is a landmine: `needsargs` is set when `arg` is named
  ANYWHERE in the checked unit (check.c:1051) and every prelude function
  is checked, so naming `arg` in the prelude taxes EVERY kiln program
  with an argv-save preamble it may never use. The per-port repetition
  IS the gap-table entry: what kiln lacks is source sharing between
  programs; `rec`/`msg` now ship ten times by the same law for the same
  reason. The hazard itself stays pinned as law: `h2_arg_nul_l` quotes
  the `-1` verbatim, rc 0, parent-identical (the `fillstrlit` pattern).
- **THE fmtbuf LAW (the kernel printf RECORD)**: the kernel formats into
  `char fmtbuf[1024]` and writes `min(l, 1023)` (kernel.ino:81,849;
  host_linux.c:29,418, same rule both runners), so C's printf prints the
  FIRST min(len, 1023) bytes of EVERY record and NOTHING else,
  greedily from the left: a 1023-byte line loses the `"\n"` of its own
  `printf("%s\n")` and two full lines run together (2046 bytes, zero
  newlines); `printf("%d:")` and `printf("%s:")` are SEPARATE records
  (`-n` costs 1025, not 1026); in `echo` the cap is PER ARGUMENT and the
  leading space of `printf(" %s")` EATS the later arg's last byte;
  `wc: %s: not found`-family messages lose the suffix, then the colon,
  then name bytes. kiln's `write()` has no cap and no records, so EVERY
  printf path whose bytes can reach 1023 EMULATES the record in the port
  through a per-record `rec` helper (write what fits, return the room)
  and a `msg` helper (prefix+name+suffix as one capped unit), re-derived
  per tool from its C source; data paths that are `write`/`putchar` with
  records that cannot reach the cap (`cat head tail write`, `hexdump`'s
  pane of `"%06x "`-sized records) needed only their message sentences;
  `cmp`'s digits ride INSIDE the capped sentence (`num` scratch).
  `cp`'s `cannot write` banner is cap-IMMUNE: C's `dst` is sprintf'd
  into a global `char dst[160]`, so names long enough to outgrow fmtbuf
  are exactly the names whose overflow ABORTS C (rc 134) before any
  banner prints - `cpk`'s capped banner there is a DISCLOSED
  NON-CRASHING CHOICE over C's UB, not a contract, uncased like C's
  join-UB itself.
- **The strlen world vs the length world**: C's grep holds the line raw
  but MATCHES and PRINTS it as a C string (`match` stops at `!*s`,
  `printf("%s\n")` stops at the NUL) - a 0 byte ENDS the content, while
  kiln Bufs COUNT. `grepk` threads the line's C-string END beside every
  `len` (`mh`/`ms`/`mch` carry it past the match bound); the match line
  prints through the NUL and nothing behind it, `$` sees the pre-NUL
  end, `.*` cannot cross, `-v` counts the prefix; 8 NUL cases. This
  generalizes H2: argv bytes un-terminated when they ENTER a Buf /
  bytes the C twin treats as terminated wherever they meet a C-string
  function - two faces of one missing thing, C strings as a type.
- **THE argv budget, measured**: `host_linux` delivers argv words of
  1023, 1024, 1025, 2047, 2048, 4095, 4096 and 131071 bytes
  byte-identically to both twins; a 131072-byte word dies at `execve`
  E2BIG BEFORE either binary runs (Linux MAX_ARG_STRLEN: the ceiling is
  exactly 131071). Every argv-carrying Buf is reserved to 131072 (the
  default 1024 made `argz`'s `push b, 0` answer the fit-trap prose ON
  STDOUT where C answered normally; reserve SETS the length, so `clear`
  first where `push` writes), `cpk`'s join target to 262144. The
  board's own spawn budget is `MAX_ARGS 15` / `ARG_BYTES 256`
  (kernel.ino:43), long words physically DROPPED - so 18 committed cases
  that carry argv words >= 1022 bytes and whose goldens encode the
  host_linux long-path quirks (stat of a >199-char path says "is a
  directory", open SUCCEEDS empty, BOTH legs - the SHARED oracle behind
  those cases) carry a `# board: UNSUPPORTED` comment each: a future
  `--board` leg must SKIP them.
- **THE harness tells the runner's truth**: under `subprocess` the ONLY
  death channel is a NEGATIVE rc (measured: `exit(255)` arrives as 255,
  `exit(124)` as 124, and a 255-answer case blesses and grades clean),
  so a SIGNAL DEATH is `rc < 0` and ONLY that, and the harness's own 30s
  kill marks its leg rc None, a value no exit code can forge; TIMEOUT is
  its own loud category; bless REFUSES a dead or timed-out leg before
  writing ANY golden; the goldens are the C leg POST-MASK and bless
  records the real rc. `--board` is accepted and reported UNSUPPORTED
  (the wave-leg work that implements it inherits the 18-case carve-out).
- **THE DEFECT/FINDING LEDGER**: recon measured all 18 rootfs tools
  against the language and found H1/H2; the CONTROLLER confirmed both
  with its own programs before the phase opened (H1 as a soundness hole
  in one arm of the reference-parameter rule, H2 as the contract the
  project had fixed by idiom in `edit.kiln` but never NAMED). The
  builder-check earned its keep TWICE: the H1 close is NARROWER than
  drafted (static-only, the slot-word mechanism), and the prelude cliff
  was REAL (191/196). REVIEW 1: FOUR HIGHs, each measured against C
  before the fix - a signal-dead leg scored as a plain FAIL whose golden
  bless still wrote; the record cap misread as a WHOLE-RUN cap with
  printf RETURN values added instead of wire bytes; grep's length model
  where C speaks strlen; argv words hitting the default-1024 fit trap.
  REVIEW 2: TWO MEDIUMs, and BOTH overruled the fix round's own confident
  reports - the death rule's `rc >= 128` arm was FORECLOSING legit 124/
  255 VERDICTS (the runner's truth: only rc < 0, measured through the
  harness's own subprocess call), and the fix round's cp REVERSAL (a
  capped banner AND count line byte-identical both legs) was FALSE: `cp`
  prints NO count line at all (six printfs: usage, not-found,
  cannot-write) and its banner is cap-immune - the C binary denies the
  probe. The lesson, kept: the C tool and the runner each overruled a
  confident report; re-measure everything a review "proved".
- **GATES at head `6cf7aa4` + these carve-out comments (2026-12-10, all
  green, MEASURED at this close-out on CLEAN builds, every rc captured
  directly)**: `make clean && make` rc 0 - the committed cc rebuilds
  `root/bin/kiln.bin` sha256 `aa2280a154b0c5b3...` **272323 B** (+180 B
  over the phase-17 baseline `1088b21b...` 272143 B: EXACTLY the
  amendment's measured H1 close), and the Makefile's OWN
  `src/compiler/cc` line reproduces it byte-IDENTICALLY (`cmp` clean -
  the cc determinism receipt); `make host` / `make check` / `make ref`
  rc 0; `check_ref.py` `identical: 38, ... different: 0`;
  `check_kiln.py --pc` `ok: 487 case(s)` zero FAIL; `check_ports.py --pc`
  **`ok: 159 case(s), 0 fail, 0 signal death(s), 0 timeout(s)`** (the 18
  carve-out comments are harness-invisible: re-run after them, still
  159); `check_sh.py --pc` `ok: 9 cases`; `check_edit.py --pc`
  `ok: 14 case(s)` with `root/bin/editk.bin` sha256 `227f09f8...`
  37865 B UNCHANGED; the bless audits on BOTH harnesses
  (`check_kiln --pc --bless`, `check_ports --pc --bless`) leave
  `git status --porcelain tests/` with ZERO golden `M` and ZERO adds;
  PARITY both directions **197 accepting cases <-> 197 goldens, 0
  missing, 0 orphaned**; `size build/host/kiln` `.bss` **69880 EXACT**
  (text 147744); the `check.c` literal multiset vs `main` diff-EMPTY
  BOTH directions, **290 = 290**, sorted md5 equal; `git diff 03eeee7 --
  src/kiln/emit.c` 0 lines; `san_kiln.sh` `san suite: 974 runs, hits: 0`
  (2 x 487); soup **seed 20261224** (FRESH - 20261223 is burned)
  `soup: 3000 cases, seed 20261224, 0 hits, 0 timeouts`; ROOTFS
  `du -sb root/` (test residue cleared from `root/tmp`, byte-sums; the
  board-flash content): a scratch checkout of `main` built the same way
  **1,386,507 B** -> this head **1,461,449 B**, the whole +74,942
  accounted as the TEN new port bins **74,762 B** (echok 2354, wck
  10430, catk 3258, headk 6558, tailk 8468, cmpk 11792, writek 5486,
  hexdumpk 5230, grepk 13356, cpk 7830) plus the kiln.bin +180,
  headroom **5,878,583 B** against the 7,340,032 B LittleFS partition
  (on-flash overhead unmeasured, needs a board). Board legs NOT run at
  this close-out (a NO-BOARD close-out, by the plan): the controller
  runs `check_toolchain.py --selfhost` - it re-baselines
  `root/bin/kiln.bin` to the hash above - and `check_edit.py --board`,
  one at a time; a `check_ports --board` smoke SKIPS the 18 carved
  cases.
- **SUITE AND PORT GROWTH, exact**: suite 485 -> **487** (+2 pins: the
  H1 refusal `h1_static_buf_borrow_l` and the H2 accept `h2_arg_nul_l`);
  goldens 196 -> **197** (`h2_arg_nul_l.s` NEW; ZERO pre-existing golden
  moved, re-measured at this bless); 487 = 197 accepting + 290 error.
  The ports corpus was BORN this phase: 0 -> **159 cases**, all
  byte-green (echo 16, wc 14, cat 11, head 16, tail 15, cmp 15, write 9,
  hexdump 10, grep 43, cp 9, free 1 masked; 128 -> 159 through the fix
  round's 31 new cap/NUL/budget cases). Port sizes in kiln lines over C
  (the awkwardness price, per the gap doc): echok 35 vs 7, wck 174 vs
  83, catk 55 vs 12, headk 122 vs 34, tailk 150 vs 43, cmpk 148 vs 49,
  writek 74 vs 23, hexdumpk 86 vs 18, grepk 218 vs 101, cpk 102 vs 19.
  `statp` was RULED NOT A TOOL (no source has ever existed, no
  consumer; left alone - an unreferenced binary is nobody's problem to
  fix in a language phase).
- **DEFERRED, with rulings**: wave 2 the seven fs names (`rename
  unlink mkdir rmdir opendir readdir closedir`), then `mv rm mkdir rmdir
  ls`; wave 3 the clock/zone names, then `date tz` (`ls`'s timestamp
  prefix is a SECOND blocker even in wave 2); the `free` port on wave
  2's sysinfo path; H1's codegen alternative - make the bare STATIC form
  WORK (a FEATURE, belongs with an intentional widening); `arg` gaining
  termination (REJECTED: it would move every existing `arg` pin and
  `edit.kiln` and touch the frozen emitter); source sharing between
  programs (the gap the per-port `argz` and the ten `rec`/`msg` copies
  repeat); `check_ports --board` unimplemented, with the 18-case
  carve-out as its first law; the uncased C-UB shapes (`cp`'s
  160-byte sprintf join, the `cmp`/`grep` read-error sentences no
  `host_linux` fixture can make fail, `write`'s EOF-without-dot spin);
  and the builder-check note that a bare Buf at a `&mut` param BEHIND a
  dead root stays silent on BOTH sides (the phase-17 SIM D silence,
  deliberately unchanged).
- **What a newcomer must know** (the laws in one place): goldens are
  GENERATED by `check_ports --bless` running the C tool - hand-writing
  one is the law-1 violation, and bless REFUSES a dead or timed-out leg
  before writing anything; a port never "improves" a message, padding
  width, column order or exit code - where kiln is awkward the port
  PAYS in kiln lines, where kiln is incapable the tool WAITS for its ABI
  wave (`no such function NAME`); `argz` is the six-line inline fn in
  every port that reads a path - NEVER touch the prelude (191 of 196
  goldens move, and the needsargs preamble taxes the WHOLE checked unit
  the moment `arg` is named anywhere); the pinned hazards stay pinned
  (`h1_static_buf_borrow_l` refuses at head and compiled-and-crashed at
  the parent; `h2_arg_nul_l` pins the stale-tail `-1` as law - they
  document law, they are not to be fixed away); a harness death is
  `rc < 0` and a harness-kill is rc None - every 0..255 is a gradable
  verdict; the fmtbuf record cap is EMULATED per port through `rec`/
  `msg` re-derived from the tool's OWN C source - a new port re-derives
  it there, it is not a library function; the 18 `# board:`-carved cases
  SKIP any future board leg; and ports ride BESIDE the C tools, the C
  tools stay frozen.
