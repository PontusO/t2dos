# Kiln phase 23 implementation plan: promote with emitter knowledge + the flag axes

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give promote the emitter's escape knowledge (side channel under `-O`, idiom reattribution, then cc-law allocation), preceded by the gate-free `-O`/`-Os` flag-axes split; success is kbench TIME.

**Architecture:** The emitter classifies every `var_addr`/`var_base` call site once (census), marks each scalar local/param `esc` accordingly, and under the speed set only appends `@prom` metadata lines into the captured `.s`; optk strips the channel, reattributes the emitter's internal park idioms to plain `[r7,#off]` accesses (3a), then runs the phase-22-verified promote laws with law 1 replaced by the flag (3b), then trim + a harvest peep - cc's pass order.

**Tech Stack:** C (inside committed cc's bootstrap subset), ARMv7-M asm, Python harnesses in `tools/`.

**Spec:** `docs/superpowers/specs/2026-12-13-kiln-phase23-promote-with-emitter-knowledge-design.md`

## Global Constraints

- Flag-off emission byte-frozen: `make`, `make check`, `check_kiln --pc`, `check_edit --pc`, `check_ports --pc`, `check_libs`, `check_ref` (identical 38 / different 0) green after EVERY task; `editk.bin` `227f09f8`/37865 and plain `libt2.a` `c90178bb`/2874 unmoved. `kiln.bin` moves only via the normal build and is restated at close (Task 7).
- `-Os` face = current `-O` rules BYTE-IDENTICAL at split time; the existing `tests/kiln/golden-opt/` goldens become the `-Os` pins, UNMOVED. `-O` = `-Os` + speed set.
- Every optimized face grades behavior (stdout+stderr+rc) against the SAME committed plain goldens (228/0 law). No blessing from a non-reference face.
- No `@prom` (or any `@`) line may reach `as`, any `-S` output, or any object, on any face.
- `src/kiln/emit.c`, `src/kiln/optk.c` stay inside the committed cc's C subset (bootstrap): compile changes with the committed `src/compiler/cc` and `build/ref/cc` before committing (after `make ref`).
- Barrier laws (phase 21): labels kept, directives/data hard barriers, one window per function, movw/movt pairs indivisible, unknown shapes refuse.
- Availability = variant C (NOTES-phase22:125): pool r4,r5,r6,r10,r11; `bl` NOT assumed AAPCS - refuse at unresolved call sites; `blx r8` and the syscall leg preserve r4-r11.
- Law 6b (kiln deviation): a LOCAL slot whose first in-order plain reference is a LOAD is not promoted.
- Selection per cc: weight x8 per `while`-nest level, parameter -1, cap 5, cc pool order; `sh = 4*npro` shifts every above-r7 literal of un-promoted names; hidden destination word never special-cased.
- Commits ban em dashes. Work notes in `docs/NOTES-phase23.md` (create in Task 0; keep the census table and divergences there).
- Board legs are NEVER run by this plan: they are owner-gated, one at a time, at close.
- Time gate baseline: kiln `-O` total 3064 ms (qemu best-of-3, `fbd9d92` matrix). Gate: >= 5% down, no twin worse than 10%, digests equal.

## Review Focus

1. Channel leak: a `@prom` line surviving into `-S` output, the assembler input, or `libt2o.a` members on `-O` - expect zero `@` bytes anywhere outside optk's internal buffer.
2. RMW-park rewrite safety: a `push {rA}; X; pop {rB}` where X contains an unbalanced push/pop, a bare `[sp` reference, or a barrier - expect the ACCESS refused, code unchanged.
3. `-Os` drift: any byte difference between `-Os` output and the pinned `golden-opt/` files - expect identical at split time and forever (the speed set must never touch `-Os`).
4. Frame shift: an above-r7 reference (parameter, hidden `-> buf`/`-> struct` dest at `[r7,#8]`) left unshifted or double-shifted when `npro > 0` - expect every above-r7 literal shifted by exactly `sh`.
5. Bootstrap break: an `emit.c`/`optk.c` construct the committed cc cannot compile - expect the committed-cc compile step in every task touching `src/kiln/` to pass.

---

### Task 0: Population probe (GATE 1)

**Files:**
- Create: `tools/probe_promote23.py`
- Create: `docs/NOTES-phase23.md`
- Modify: (none else; runs on committed text)

**Interfaces:**
- Consumes: `kiln -Os` text is Task 1's; for now `kiln -O -S` text IS the `-Os` face (identical pre-split). `.kiln` corpus: the 17 kbench app sources + `tests/ports/` app sources.
- Produces: `GATE 1: PASS|FAIL` with the two-column table (post-3a eligible population; phase-22-strict population) pasted into NOTES-phase23.md; per-function slot list the later cross-check compares against.

- [ ] **Step 1: Write the classifier.** Python over (a) `.kiln` source: a local is SCALAR iff its declaration is not `new ...`, `: B`, `: S`, `-> buf`, `-> struct`; a name is source-escaped iff `&name` appears or it is lent as a B/S-marked argument. (b) emitted `-O` text: for each `NAME:` window, slots referenced only via plain `ldr/str r0-r3,[r7,#off]`, the `subw rA,r7,#N`+`ldr/str rV,[rA]` pair, the mov handoff, or the RMW park whose X passes the 3a safety law (balanced push/pop inside X, no bare `[sp`/`[sp,#N]` in X, no barrier between the push and pop) are ELIGIBLE; any other address materialization marks the slot strict-only. Law mirror authority: `tools/fingerprint_promote.py` (laws 1-6b, `r7ref`, `build_lines`) - import or copy its line model, do not re-invent it.
- [ ] **Step 2: Emit the table.** Per corpus function: name, scalar slots, eligible slots, eligible accesses, total plain-slot accesses, loop-weighted selection (laws 5 + top-5, cc order). Then two corpus totals: ELIGIBLE and STRICT. Compute mean eligible slots/function and eligible-access share.
- [ ] **Step 3: Run it, one command, deterministic:** `python3 tools/probe_promote23.py > /tmp/p23.txt && sort -k1 /tmp/p23.txt | md5sum` twice - identical. GATE 1 verdict: mean >= 1.0 AND eligible-access share >= 30%.
- [ ] **Step 4: Write NOTES-phase23.md:** goal, the table, the verdict, and the phase-22-strict column labeled (the ruling's sensitivity on record). If GATE 1 FAILS: stop; the phase closes as probe + split (Tasks 1, 6-partial, 7 with a census-note close) - record that and skip to Task 1.
- [ ] **Step 5: Commit** `git add tools/probe_promote23.py docs/NOTES-phase23.md` - message names the two-column counts.

### Task 1: Flag axes (`-Os`) - gate-free, pinned first

**Files:**
- Modify: `src/kiln/main.c:358` (flag parse), `src/kiln/kiln.h` (extern), `src/kiln/optk.c` (`opt_pass` rule gating), `tools/check_kiln.py` (both-face `--opt-asm`), `tools/check_ports.py` (`--opt` gains the `-Os` leg), `docs/NOTES-phase23.md`
- Test: `tests/kiln/optcases/*` (existing 12, unmoved - they ARE the pin)

**Interfaces:**
- Produces: `int optO` unchanged meaning "optimized face active" (gates the capture); new `int optSpeed` - 1 only for `-O`, 0 for `-Os`; optk rule dispatch honoring a per-rule set tag; harness faces `kiln -Os` and `kiln -O` graded against `golden-opt/`.

- [ ] **Step 1: Failing expectation first:** extend `check_kiln --opt-asm` (`opt_asm_main`, ~line 495) to run BOTH `kiln -O -S` and `kiln -Os -S` per optcase and require each to equal `tests/kiln/golden-opt/NAME.s`. Run it: FAIL (`-Os` unknown option or output differs).
- [ ] **Step 2: Implement.** `main.c`: `else if (!strcmp(a, "-Os")) { optO = 1; ... }` and plain `-O` additionally sets `optSpeed = 1` (giving `-O` wins when both appear, since both set `optO` and only `-O` sets the speed bit). Define `optSpeed` next to `optO` (main.c:167) and extern it in `kiln.h`. `optk.c`: tag every current rule co-aligned (one `static const char *coaligned[]` or an equivalent flag on the dispatch at `optk.c:950`); the speed set is EMPTY at split, so gating code reads `if (in_speed_set && !optSpeed) skip;` and skips nothing yet.
- [ ] **Step 3: `check_ports` `-Os` leg:** mirror the `--opt` builder (`check_ports.py:1115-1149`) to also build every port binary with `kiln -Os` into the same staging, run under the SAME plain goldens. `bench_kiln` unchanged.
- [ ] **Step 4: Green:** `python3 tools/check_kiln.py --opt-asm` both faces IDENTICAL to goldens; `python3 tools/check_ports.py --pc --opt` green; full freeze suite green; committed-cc + `build/ref/cc` compile `src/kiln/*` clean.
- [ ] **Step 5: Commit.**

### Task 2: Escape flags + the `@prom` channel (strip verified first)

**Files:**
- Modify: `src/kiln/kiln.h` (`struct Sym` gains `unsigned char esc;`), `src/kiln/check.c` or the check pass (compound + B/S-mark + `&` set esc=1), `src/kiln/emit.c` (emit-site esc=1 per census; channel splice), `src/kiln/optk.c` (channel parse+strip in `build_lines`, ~105), `tools/check_kiln.py` (no-leak fixture), `docs/NOTES-phase23.md` (census table)
- Test: new optcase `tests/kiln/optcases/promchan.kiln` (no `## opt: bless` pin needed yet - asserts only via the leak fixture and trace)

**Interfaces:**
- Produces: `s->esc` authoritative at function close; channel grammar `@prom <off> <p|l>` - one line per SCALAR slot with esc=0 (an absent line means esc=1, refuse-by-default) - immediately after the `NAME:` label, speed set only (`optSpeed`); optk gains `struct PromFlag { int off; int isparam; }` (present = promotable candidate) per window + guarantees NO `@` line survives into any output.

- [ ] **Step 1: Census first (doc work):** table every `var_addr`/`var_base` call site - 189/190 (the helper itself), 248, 409, 778, 1253, 1278-1282 (store park: INTERNAL, no esc), 1529 (read pair: INTERNAL), 2372, 2385 (field/struct stores: compound anyway, set esc=1), 2585-2587 (region/forward: esc=1) - class INTERNAL / ESCAPING / NA, in NOTES-phase23. Rule: any site not in this table sets esc=1.
- [ ] **Step 2: Failing fixture:** in `check_kiln --opt-asm`, after each `-O` build assert `b'@' not in emitted_text and no '@' in the assembled-input` for every optcase AND for `promchan.kiln`; add a positive fixture: `KOPT_TRACE=1 kiln -O` prints `prom <name> off=<n> <p|l> esc=<0|1>` lines per function (trace goes to stderr, never the .s). Run: FAIL (no channel yet).
- [ ] **Step 3: Implement emitter side:** set `esc=1` at check for compound-typed syms, B/S-marked args, `&name`; set `esc=1` at every ESCAPING census site; at function close, when `optSpeed`, splice the window's `@prom` lines into the capture buffer right after its `NAME:` line (the capture knows the label offset; memmove-style insert - keep it inside the bootstrap subset). Plain and `-Os`: emit nothing (proven by the frozen suites).
- [ ] **Step 4: Implement optk side:** `build_lines` recognizes lines starting `@prom `, records `{off, isparam}` into the window's PromFlag table (absent flag = esc=1, refuse-by-default), and drops the line so it never becomes output.
- [ ] **Step 5: Green:** new fixture passes (zero `@` bytes anywhere); `KOPT_TRACE=1 kiln -O -S tests/.../sum.kiln` shows flags matching the source (spot-check: `sum`'s accumulator esc=0); full freeze suite; committed-cc compile.
- [ ] **Step 6: Commit.**

### Task 3: Step 3a - idiom reattribution (speed set only)

**Files:**
- Modify: `src/kiln/optk.c` (new `int reattr_pass(void);` after `peep()` inside `opt_pass`, ~1114), `docs/NOTES-phase23.md`
- Test: new optcases `parkrmw.kiln` (store across a call), `parkhand.kiln` (mov handoff), `parkrefuse.kiln` (unbalanced X + `[sp` in X + barrier-in-X refuse, code unchanged in the output), each `## opt: bless`

**Interfaces:**
- Consumes: PromFlag table (Task 2); window line list.
- Produces: after `reattr_pass()`, every access of an esc=0 slot is plain `ldr/str rV,[r7,#off]`; reattributed parks have their `push {rA}`/`pop {rB}` deleted; `KOPT_TRACE` prints per-slot reattribution counts.

- [ ] **Step 1: Failing tests:** the three optcases; `parkrmw` expects `subw r0, r7, #4` + `push {r0}` ... `pop {r1}` + `str r0, [r1]` to collapse to `str rV, [r7, #-N]` with the park lines gone (bless the golden AFTER diff review against the plain face showing behavior parity via check_ports-style run in Step 4).
- [ ] **Step 2: Implement the three shapes** per spec 3a: direct pair, mov handoff (no intervening write to A or B), RMW park with the safety law (balanced push/pop inside X, no bare `[sp`/`[sp,#N]` in X, no barrier between the pair; calls in X allowed). Refusal granularity = the ACCESS (leave that one idiom untouched), never the slot. Only slots with a PromFlag esc=0 entry.
- [ ] **Step 3: `-Os` immunity:** assert the reattr pass is entered only when `optSpeed` (grep check + one optcase run under `-Os` showing today's goldens unmoved).
- [ ] **Step 4: Green:** optcases blessed from the reference face and `--opt-asm` passes both faces (`-Os` = old goldens unmoved; `-O` = new); behavior: run the three apps' port-equivalent twin or an on-host qemu run under the plain goldens law; full freeze suite; committed-cc compile.
- [ ] **Step 5: Commit.**

### Task 4: Step 3b - promote (the cc-law port with the channel flag for law 1)

**Files:**
- Modify: `src/kiln/optk.c` (new `int promote_pass(void);` between `reattr_pass()` and `trim_frames()`), `docs/NOTES-phase23.md`
- Test: new optcases `promsimple.kiln`, `promselect.kiln` (>5 candidates: weights/cap/pool order), `promparam.kiln` (entry loads + sh shift incl. a `-> buf` callee), `promcall.kiln` (calllive: unpreserved r5/r6 across an unresolved `bl` refuses), `prom6b.kiln` (first-ref-is-load local refused)

**Interfaces:**
- Consumes: plain-form slot accesses (Task 3a guarantee for flagged slots), PromFlag table, window function-call closure (which `NAME:` each `bl` targets, all in one capture).
- Produces: promoted locals in r4,r5,r6,r10,r11 per cc's rewrite: reads `ldr rX,[r7,#off]` -> `mov rX, rP`, writes `str` -> `mov rP, rX` (plus the delete of the original where cc deletes), one entry `ldr rP,[r7,#off]` per promoted param after `mov r7, sp`, grown `push {...}`/`pop {...}` in cc reglist order, above-r7 literals +`sh`; `KOPT_TRACE` per-function selection lines.

- [ ] **Step 1: Failing tests:** the five optcases above, assertions in NOTES as blessed goldens at Step 4; selection order and register choice must equal the probe's simulation for the same text (probe cross-check in Step 5).
- [ ] **Step 2: Implement law-by-law, mirroring `tools/fingerprint_promote.py` (which mirrors `regs.c` :43-68/:971-1030/:1041-1137):** law 1 = PromFlag esc=0 AND plain shape (unexpected shape on a flagged slot refuses THAT access); law 2 pool filtering + bracket/stray rules verbatim from the probe; law 3 clobber table (`blx r8` preserves); law 4 calllive with the closure table - a `bl` to a callee whose body names reg P without saving it refuses P at that site (variant C); law 5 weights (idiom accesses already plain, counted); law 6b with the param exemption; selection top-5 cc order.
- [ ] **Step 3: Rewrites:** implement cc's `promote` line rewrite in optk's line model, incl. entry-load insertion after `mov r7, sp`, reglist growth, and `sh` shift of every above-r7 literal incl. `[r7,#8]` hidden dest (Review Focus 4).
- [ ] **Step 4: Green:** optcases blessed from the reference face; `check_ports --pc --opt` behavior-green on BOTH faces; full freeze suite; committed-cc compile.
- [ ] **Step 5: Probe cross-check:** `KOPT_TRACE` selections over the corpus == probe predictions (same slots, same registers) or NOTES explains every divergence BEFORE any further rewrite lands (phase 22 law).

### Task 5: trim recognition + harvest sweep

**Files:**
- Modify: `src/kiln/optk.c` (`trim_frames` anchors ~982-1038, `opt_pass` order), `docs/NOTES-phase23.md`

**Interfaces:**
- Consumes: promoted windows (grown `push {r4,...,r7, lr}`, entry loads inside the trim anchor).
- Produces: `opt_pass` order `build_lines (strip); peep(); reattr(); promote(); trim_frames(); peep() (harvest)`; NOTES firing census for `peep_hsrc`/`peep_tohi` under the harvest.

- [ ] **Step 1: Failing test:** optcase `promtrim.kiln` - a promoted local in a frame-trimmable leaf: expect the SHRINK/DROP applied correctly with the grown push list (golden shows correct final `add sp` and epilogue; behavior parity check).
- [ ] **Step 2: Update `trim_frames` recognition ONLY** (anchor tolerates the extra regs + entry loads; no new trim behavior). Run `promtrim` green.
- [ ] **Step 3: Harvest:** final `peep()` after trim; count `peep_hsrc`/`peep_tohi` firings corpus-wide with promote on; re-admit them ONLY if firings > 0 on the corpus, record both counts in NOTES either way.
- [ ] **Step 4: Green + commit** (full freeze suite, committed-cc compile).

### Task 6: Time gate + bless + receipts (the ship decision)

**Files:**
- Modify: `tests/kiln/golden-opt/` (blessed `-O` goldens via the harness bless path, reference face only), `docs/NOTES-phase23.md`

- [ ] **Step 1: `python3 tools/check_kiln.py --opt-asm --bless` (or the docstring's bless flag), review every per-app diff by hand (no bulk bless), re-run plain.**
- [ ] **Step 2: Time gate:** `python3 tools/bench_kiln.py --pc`, best-of-3: kiln `-O` total ms vs 3064 (>= 5% down), no twin worse than 10%, digests equal to the plain face. Record the full table in NOTES.
- [ ] **Step 3: Size ledger honestly:** `.s` byte ledger per app, plain/`-Os`/`-O`; growth reported, not hidden.
- [ ] **Step 4: Verdict in NOTES:** >= 5% -> promote shipped on the speed set. MISS -> take promote off the speed set (dispatch flag off, goldens restored to the `-Os` pins, channel+reattr stay but ride the same switch), records close with the numbers; the split still ships either way.
- [ ] **Step 5: Full receipt run:** `make && make check && check_ref && check_kiln --pc && check_edit --pc && check_ports --pc --opt && check_basic --pc && check_libs` all green; commit.

### Task 7: Close-out (docs, kiln.bin restatement; board legs stay owner-gated)

**Files:**
- Modify: `docs/kiln-ladder.md` (section 2 restated on the new matrix; register item 1 closed or restated), `docs/HANDOVER.md` (0ai. record), `README.md` (one `-Os` line), `root/bin/kiln.bin` (restated)

- [ ] **Step 1: `kiln.bin` restatement:** forced committed-cc double build per phase law; sha/size recorded.
- [ ] **Step 2: Docs:** ladder + HANDOVER 0ai. + README line; note the PENDING board legs (`--selfhost` seven IDENTICAL, `check_ports --board --opt`, `bench_kiln --board` re-measuring the 1.85x, `libt2o.a` staging reminder) as owner-gated one at a time.
- [ ] **Step 3: Freeze receipts final** (`sha256sum` of `editk.bin`, plain `libt2.a` match the Global Constraints); commit.
