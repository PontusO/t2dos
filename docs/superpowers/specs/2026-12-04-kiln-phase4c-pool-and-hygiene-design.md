# Kiln phase 4c — load past the ceiling, and the hygiene backlog

Date: 2026-12-04. Status: builder-checked, awaiting owner approval.
Follows: phase 4b2 (`2026-12-02-kiln-phase4b2-board-design.md`), whose close-out
booked everything this phase picks up.

## Why

4b2 proved the port on hardware and, in doing so, found the one place where C and
Kiln **disagree about what is possible**: a 300 KB file round-trips through C
`edit` while the Kiln port dies at load with `index out of bounds: 262144`.
That is not a bug in a corner — it is a policy difference baked into two
constants, and `edit.kiln`'s own comment describes behaviour the board
contradicted. 4c removes the divergence instead of documenting it, and along
the way closes the language-hygiene backlog 4b1/4b2 parked: the silently
accepted bare string literal, the four 4a carry nits, and three tools papercuts.

## What today's code does (recon, 2026-12-04)

- **Program pool**: the emitted program prologue does `malloc(POOL)` with
  `POOL = 1 << 20` (`kiln.h:121`, emitted at `emit.c:1140-1142`) and runs two
  cursors over it: `DCUR` (region bump, rewindable) and `DGROW` (push-growth,
  falling from the pool's top, **never rewound**). Push-growth **doubles**, and
  every intermediate block stays, so capacity `C` costs ~`2C` of the pool
  (region rewind reclaims `DCUR` space only — `DGROW` is gone until exit).
- **The port**: `grow_to` (`edit.kiln:105`) is `push t, 0` in a loop until
  `len t >= n` — the doubling ladder — and main grows the gap buffer once to
  the fixed `const CAPC = 262144` (`edit.kiln:30,714`) regardless of file size.
  A 262145-byte file traps the bounds check mid-load; nothing on disk changes.
- **C `edit`**: `malloc(size + 262144)` — capacity scales with the file; the
  262144 is the editing gap, always ~256 KB.
- **The heap**: every program `malloc` goes through `big_alloc`
  (`kernel.ino:192`): PSRAM first (megabytes on the Challenger), SRAM
  fallback. C's 562 KB allocation at 300 KB is proven on the bench; the pool
  malloc has the same ceiling available to it.
- **Compiler AST arena** (`state.c:20`, also 1 MiB) is a *different* thing —
  kiln-compiler-internal, untouched by this phase.

## Goals

1. **Load past the ceiling**: the port opens, edits and saves files larger than
   262144 with the same policy as C (`capacity = size + 262144`), so the two
   agree about what is possible, not just about today's files. Proven by a new
   **board-only `bigfile` parity case**: deterministic ~300 KB file, insert +
   save, C and Kiln streams/rc/fetched-file byte-equal.
2. **The CAPC comment tells the truth**, describing the new policy (its "still
   loads" claim is currently contradicted by measurement).
3. **Bare literals rejected**: a bare string literal at a builtin's `i`
   (int) contract position — `putchar("x")` — is a check error with a clear
   message, not a silent accept. Corpus case pins the message.
4. **The four 4a nits** (names per `docs/NOTES-kiln.md`): dead `NAssign`
   routing, fit-message pin timing, `append_int`-at-milestone,
   static-after-fn clash — re-grounded in the current code first (their
   detailed ledger died with the 4b1 worktree; the names point at findable
   code), then each fixed or explicitly retired with a note if the code moved
   past it.
5. **Tools papercuts** (final-review-deferred, one commit): `board.py
   run --raw` with no CMD must error, not execute the literal `--raw`;
   `san_kiln.sh`/`soup_kiln.py` get `mkdir -p build/` for fresh checkouts;
   `check_edit.py` rejects the `kiln-pending` + `board-only` case pair as a
   config error (it passes vacuously today).

## Non-goals

- **No kernel change.** The kernel owns the heap; if a spike ever showed the
  heap could not serve the sizes, that comes back to the owner rather than
  becoming a kernel edit.
- **No char literals** (`'x'`) and no language features: the literal hole is
  closed with an error, not filled with a feature.
- No general allocator, no `free`, no pool shrinking, no perf work.
- No OOM-at-limit parity testing (each side's out-of-memory message differs;
  deterministic cross-host testing of heap exhaustion is out).
- The remaining DEFERred minors from 4b2 (arg-ambiguous `run_raw` edge,
  `naws`/`keys-delay` error style, `eat_eol` assumption, etc.) stay deferred;
  only the three papercuts named above get promoted.

## Anti-goals

- Existing parity streams changing: all 15 corpus cases must stay
  byte-identical, both binaries, PC and board. Capacity is unobservable in the
  stream (`ge = cap` positions the gap; no draw or save prints it) — if a
  corpus golden moves, the change is wrong, not the golden.
- Self-host byte-identity lost (the phase changes kiln sources, so the seven
  tools must rebuild byte-identically **from the new sources** — board output
  sha == PC output sha at the final head).
- "Shrunk divergence" accepted as the result of goal 1.

## Constraints

- **Bootstrap**: `src/kiln/*.c` stays inside the committed `cc`'s C subset —
  `--selfhost` is the proof. Kernel, `src/compiler/*` and `src/userland/edit.c`
  are frozen (`edit.c` is the oracle; `check_ref` must stay `different: 0` for
  untouched reasons).
- Goldens: `tests/edit/golden/*` are read-only; `tests/kiln` golden `.s`
  files re-bless **only where codegen legitimately moves**. Precise reading
  (builder-check ruling): programs that reference nothing new must emit
  byte-identically — that is what makes the conditional-`pool()`-emission
  design honest, and a mass re-bless is evidence of the wrong mechanism, not
  a fix. The port itself calls `pool()`, so the port's own golden `.s` (if it
  is a case) moves by `--bless` legitimately; nothing else may.
- Board discipline as in 4b2: one serial port, `uhubctl -l 3-1.4 -p 4 -a cycle
  -d 3` only, never kill a screen; parity via `check_edit.py --board`.
- Gates at the phase head: `check_edit --pc` + `--board` (with the new
  bigfile case) green twice; `check_kiln --pc` (111 + new cases); `make check`
  rc 0; `check_ref` different: 0; `--selfhost` seven IDENTICAL; `check_make`
  both legs (its fixtures must follow any runtime-surface change); soup +
  sanitizer rigs green (pool mechanics are exactly what ASan would catch).

## Approaches considered (goal 1)

- **A. Sized pool + exact grow (chosen).** Two small runtime additions and a
  port policy change — see below. Only option where C and the port agree about
  the ceiling.
- **B. Bigger fixed `POOL`.** One-line constant change; every kiln program
  pays the bigger malloc and the ceiling is only moved. Rejected for waste and
  for keeping a constant that lies at a new number.
- **C. Best-effort under 1 MiB.** Adaptive slack caps files around ~450 KB;
  divergence shrinks instead of disappearing. Rejected by the DoD.

## Design (goal 1, approach A)

1. **`pool(N)` builtin** (kiln-internal, pseudo-builtin table `>= 200` like
   the others, `check.c`'s contract judging unchanged otherwise): must run
   before any pool allocation — if either cursor has moved it traps with a
   named message. It `malloc(N)`s a fresh pool and re-anchors base/`DCUR`/
   `DGROW`; a failed `malloc` exits with the pool's OOM message style.
   Mechanism rulings from the builder check:
   - The runtime today stores only the two cursors. `pool()` needs pool base
     and size as **conditional runtime state: emitted only for programs that
     reference `pool()`**, together with any prologue addition it needs.
     Programs not calling `pool()` must emit byte-identically (their goldens
     are frozen); the moved-check is then "cursors still at their anchors".
   - **No `free` of the prologue block.** `u_malloc` returns `b + 1` past an
     8-byte `Blk` header and `u_free` unlinks at `p - 8`, so freeing demands
     the *raw* pointer — but the prologue keeps only its 8-aligned copy, and
     whether aligned == raw rests on an allocator-alignment guarantee we do
     not lean on (a wrong guess silently corrupts the task heap list). The
     initial `POOL` block simply stays; `u_free_all` reclaims every program
     block at exit. A `pool()` program therefore transiently holds ~1 MiB +
     its sized pool — MBs on the Challenger's PSRAM, and the spike records
     the ceiling with that double holding in mind.
2. **Exact grow** — `reserve(&mut t, n)` (same builtin family; naming to the
   builder): grows a Buf/array to **at least `n` in one allocation** (bump
   `DGROW` by the target size, copy old contents once), replacing
   `grow_to`'s push-doubling ladder for known-size cases. `push` growth is
   unchanged; capacity then costs ~`C` + one copy instead of ~`2C`. Existing
   `grow_to` in the port becomes a `reserve` call; whether `reserve` is a
   builtin vs a kiln-level composition of existing primitives is the builder's
   call as long as it allocates once.
3. **Port sizing like C**: at startup, after the existing `stat`
   (`edit.kiln:705`), call `pool(size + 262144 + RUNTIME_ROOM)` (room for the
   other regions' `DGROW` use: `ob` 4096, `sc` 512, clip/findbuf growth — the
   builder sizes the constant and says why), then `reserve(&mut b, size +
   262144)` — the gap is the full 262144 like C, and the failure point matches
   C's within the room constant. `CAPC` becomes the gap constant (renamed at
   the builder's discretion); its comment is rewritten to describe the shipped
   policy.
4. **`bigfile` corpus case** (board-only, dual-leg equality, no blessed
   golden): `## gen:`-style header makes the runner materialise a
   deterministic ~300 KB numbered-line file (same shape as the 4b2 probe:
   4110 lines × 73 columns), stage it by serial `put` (the existing sibling
   mechanism), keys do Home-insert-save-quit, both legs compared, fetched file
   compared. Exact header name/shape to the builder; PC legs ignore it.
5. **Spike first, cheap** (early task): heap ceiling probe on the bench (a cc
   -built C program `malloc`-laddering upward, printing where it fails) and
   under `host_linux` — the numbers go in NOTES; they set the honest "tested
   up to" claim and would have caught a PSRAM surprise before any port change.

## Design (goal 3)

The builtin contract already judges each argument by its table character; the
`i` position currently passes a bare string literal through. The fix is a
check-time rejection at the call site naming builtin and expectation (style of
the existing messages, e.g. `putchar: expected an int, got a string`); a new
`tests/kiln` compile-error case pins the exact message. Whether the same
judgment already covers other non-`i` holes (e.g. arrays at `C`) is surveyed in
the same task, but only the `i`-at-builtin hole is required closed.

## Design (goal 4 — the nits)

A recon task re-finds all four against current code and records file:line + a
one-line defect statement per nit in `docs/NOTES-kiln.md` (`## 4c nits`);
then per-nit fix tasks with targeted checks; a nit the recon finds already dead
is retired in the record with evidence, not silently dropped.

## Design (goal 5 — papercuts)

Three two-to-five-line changes as above, one commit, each pinned the way its
tool already pins behaviour (arg-guard: a python-level assert; config guard:
the runner's loud-error path; `mkdir` lines: run-the-script check on a
`build/`-less temp clone for the sanitizer one).

## What is left to the builder

Exact builtin names/numbers, message wording, `RUNTIME_ROOM` value and
justification, `## gen:` header spelling, task order inside the constraints
above (spike before port work; recon before nit fixes), and whether `reserve`
lands as a builtin or a kiln-level primitive. Everything else here is decided.
