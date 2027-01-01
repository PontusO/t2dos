# Phase 39 notes — the probe: the real gate stack (Task 1)

Date: 2027-01-01. Branch: kiln-39, on top of 644da68. Probe-only task:
no compiler code changed; `src/kiln/emit.c` carries temporary
`#ifdef LEN38_PROBE` prints during the probe and is back to its committed
bytes (`git diff --stat src/kiln/emit.c` empty before this note was written).

## Goal

Measure which gates of the len38 proof (src/kiln/emit.c, the "len38" block,
roughly lines 1596-1913 committed) refuse argwalk's hot loops (lines 43 and
56) against the COMMITTED code, confirm the alias-risk causes, count the
prefix-window events, and rule go/no-go for Tasks 2-6. The probe build
(`gcc -O2 -w -I . -I src/kiln -DLEN38_PROBE -o /tmp/kiln39-probe
src/kiln/*.c`) emits the same argwalk -O binary byte-for-byte as the
committed `build/host/kiln` (cmp: identical), so the table below is the
committed code's behaviour, not a probe artifact.

## Baselines (Step 1, committed code, this session)

- `make`: exit 0. Builds build/host/kiln (gcc) and root/bin/kiln.bin
  (bootstrap via the committed cc).
- `python3 tools/check_kiln.py --pc`: `ok: 516 case(s)` — matches the
  expected 516.
- `python3 tools/check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s),
  36 opt case(s)`; app .s size 616585 -> 434634 bytes (-181951, -29.5%).
- `python3 tools/bench_kiln.py --pc --only argwalk`: runs clean in this
  sandbox (qemu/host_linux started fine — no sandbox failure to record).
  Digest `check 758925` on every build: the bench's honesty gate passed
  (`ok: 1 twins, digests equal across all builds (qemu, best of 3 runs
  each)`); a direct qemu run of the -O build also printed `check 758925`.
  Timings (ms, best of 3 runs each; qemu noise is real, see spread):
  | run | cc | cc -O | kiln | kiln -O |
  |---|---|---|---|---|
  | A (plain)   | 617 | 202 | 689 | 222 |
  | B (plain)   | 648 | 203 | 685 | 223 |
  | C (--verbose)| 656/668/703 | 204/206/203 | 720/681/719 | 222/223/223 |
  Sizes: cc 2318 B, cc -O 1192 B, kiln 5262 B, kiln -O 2672 B.
  Ratios across runs: kiln/cc 1.04-1.12x, kiln-O/cc-O 1.09-1.10x,
  kiln-O/cc 0.34-0.36x. The kiln -O spread is +-1 ms.

## The gate-stack table (Step 3)

The probe prints one `LEN38` line per loop: the loop's line, the head's
bound, and the first refusing gate in the code's own order — eligible,
head-shape, direct-scalar, li/mi, alias-risk, prefix-event, latch,
body-bad, or accepted. argwalk.kiln result:

| loop | line | head bound | first refusing gate | values | why |
|---|---|---|---|---|---|
| while (p < 250000) | 33 | int 250000 | head-shape | eligible passed (straight=1) | bound is an NInt literal, not a var (emit.c:1773-1777) |
| while (i < n) | 35 | n | eligible | straight=1 prefix_bad=0 depth=1 | nested in loop 33 (len38depth > 0) |
| while (k < 6) | 40 | int 6 | eligible | straight=0 depth=2 | in the if arm at 38 (collected straight=0, emit.c:1863-1864) and nested |
| while (m < L) HOT | 43 | L | eligible | straight=0 depth=3 | in if arms (38, 41) and nested; never reaches the gates behind |
| while (j < L) HOT | 56 | L | eligible | straight=0 depth=2 | in the else arm of 38 and nested |

This matches the brief's expectation exactly: loop 33 refuses at head-shape
(top level, eligible passes, the literal bound refuses); loops 35/40/43/56
refuse at eligible first, so head-shape, li/mi, alias-risk and the rest
never run for them. The prelude's own loops (append_int, lines 20/21) are
also scanned but sit in an if arm (straight=0) — not targets.

Phase-38 pins (same probe):

| file | loop | first refusing gate | values / cause |
|---|---|---|---|
| range50 (nested pin) | 12, bound int 2 | head-shape | literal bound |
| range50 | 16, bound L | eligible | depth=1 — the nested refusal the case pins |
| range41 (straight pin) | 15, bound L | body-bad | cbad=1 clatch_seen=1 tmpn=0 — the `if (fb[m] != 0) { break; }` in the body |
| range42 | 15, bound L | body-bad | same shape as argwalk 43: if-with-break over fb[m] |
| range43 | 16, bound L | accepted | the straight len38 acceptance pin |
| range44 | 20, bound L | alias-risk | precount=5 — user call wipe() in the body |
| range45 | 15, bound L | latch | no final m=m+1 latch |
| range46 | 15, bound L | li/mi | li=-1 (no `let L = len fb`), precount=5 |
| range47/48/49 | 18/18/16, bound L | alias-risk | precount=3 — glob()/borrow alias binding |

range41's -O guard removal is rule 37 (optk.c:4575, the runtime-bound
form: "the head bound and the guard bound stay equal"), not len38 — the
len38 candidate refuses at body-bad. Do not read range41 as a len38 pin.

## The gates behind eligible for the hot loops (43, 56)

The probe cannot reach them for argwalk (eligible refuses first), so the
chain below is inferred from the pins above, each link with direct evidence:

1. li/mi (emit.c:1781-1795): would refuse under the committed collection.
   The prefix window resets at every if (prebase=pren, emit.c:1865) and at
   every loop end (emit.c:1858), and if arms are walked with straight=0, so
   nothing is collected between line 37 and the heads. `let L = len fb`
   (37) and `let m = 0` (42) / `let j = 0` (55) are never in the window.
   Evidence: range46 shows li=-1 refusing at this gate.
2. alias-risk (emit.c:1796): would refuse even with a widened window.
   len38_alias_risk scans f->params plus the WHOLE function body
   (len38_alias_form). main's body has `arg(i, fb)` — builtin 201, contract
   iM (main.c:61); the M trips len38_call_risk (emit.c:1650) — and the
   prelude's print/put_int calls are user fns (prelude.kiln:6, :30), which
   trip builtin_num < 0 (emit.c:1645). Evidence: range44/47/48/49 and the
   throwaway run below refuse at this gate.
3. prefix-event (emit.c:1802-1812): the widened windows (3 events each,
   below) are pure scalar writes and the two initializers — this gate would
   pass. No direct probe on argwalk; range43's accepted candidate is the
   closest direct evidence that a clean window passes it.
4. latch (emit.c:1815-1816): would pass. `m = m + 1` (45) and `j = j + 1`
   (60) are the last body cells and match len38_latch.
5. body-bad (emit.c:1817-1818): would REFUSE — this is the deepest gate.
   Both hot bodies carry an early-exit `if (...) { break; }` (44, 58).
   len38_body_stmt accepts only NAssign/NLet cells, so the if refuses and
   the fb[m] read inside it is never recorded (tmpn=0). Evidence: range41
   and range42, the same shape, probe cbad=1 tmpn=0.

So widening eligible, the window, and alias-risk alone still leaves loops
43/56 refused at body-bad: the body grammar itself must admit the
early-exit shape (and record the guarded read) before argwalk's hot loops
can be captured.

## Alias-risk confirmation (Step 4)

- `arg` is builtin 201 with contract `iM` (src/kiln/main.c:61, the
  builtins string). The M is in len38_call_risk's refuse set
  ('S'/'B'/'M', emit.c:1650 committed) — so `arg(i, fb)` is a risk event.
  The M is real: arg writes the word into fb and changes its length.
- `put_int` and `print` are user fns in prelude.kiln (:30, :6) —
  builtin_num < 0, refused at emit.c:1645. main also calls them after the
  loops (70-74), and len38_alias_risk scans the whole body, so they sit
  behind the candidate even though they run after it.
- Throwaway probe run (brief's confirmation, /tmp/kiln39-call.kiln and
  /tmp/kiln39-nocall.kiln, not committed): the same straight top-level
  `let L = len fb` candidate, accepted without a user call
  (`loop@11: bound=L accepted`), refused with one user call after the loop
  (`loop@15: bound=L refuse=alias-risk prebase=0 precount=5`). The spec's
  "alias-risk is gate 1" holds only for straight top-level candidates:
  argwalk's hot loops never reach it because eligible refuses first.

## Window-event counts (Step 4)

Probe-measured precounts at the refusal point: throwaway 5 (2 pushes + 3
lets), range44 5, range46 5, range47/48/49 3. The argwalk hot loops refuse
at eligible, so the probe prints no count for them; manual count of the
window from `let L = len fb` (argwalk.kiln:37) to each head, if eligibility
and collection were widened (ifs and loop heads are control flow, not
events):

- loop 43: {37 `let L = len fb`, 39 `let k = 0`, 42 `let m = 0`} = 3 events.
- loop 56: {37 `let L = len fb`, 54 `let v = 0`, 55 `let j = 0`} = 3 events.

Well under LEN38PREMAX (64); none exceed 48. Task 2's raise to 128 is
headroom for other shapes, not a need for argwalk. Loops 35/40 are not
len-based candidates at all (bounds n from argc and the literal 6 — no
`let L = len fb` can ever be in their window), so their windows are moot.

## Go/no-go ruling

**GO.** No gate has to be weakened to widen the proof: the capture rule
(record the guard node when the grammar admits it, emit.c:1701-1703) and
the guard recording (len38tmpg/len38guards per candidate) are untouched by
every widening below — they change which candidates and which bodies are
admitted, not how admitted guards are recorded.

Per-gate widening notes for Tasks 2-5, in the order the hot loops meet
them:

1. eligible + collection: nested and if-arm loops must be discovered AND
   proved (currently discovery-only). The window must survive if arms
   (emit.c:1865) and loop boundaries (emit.c:1858) so 37/39/42 and
   37/54/55 are visible. 3 events per window — no LEN38PREMAX pressure.
2. alias-risk: the whole-body scan must become a proof scoped to what can
   touch the buffer's length. `arg` (201, iM) is the builtin to reason
   about: in argwalk the last arg call (36) precedes the saved length (37)
   on every trip. User calls (print/put_int) stay refused unless proved
   not to reach fb. range44/47/48/49 are the pins that must keep
   refusing.
3. body grammar (body-bad): the early-exit shape `if (fb[m] != x) { break;
   }` must be admitted and the guarded read recorded (tmpn >= 1), keeping
   the single-latch and no-store rules. range41/range42 currently pin the
   refusal; if the grammar widens, those pins change meaning and their
   goldens must be re-examined.
4. head-shape, direct-scalar, latch: no widening needed for argwalk — the
   hot loops pass all three (bounds are vars, m/L are direct scalars, the
   latches match). Literal-bound loops 33/40 gain nothing from widening
   head-shape: they have no len fb initializer.

## Probe hygiene

- The `#ifdef LEN38_PROBE` edits were reverted with `git checkout --
  src/kiln/emit.c`; `git diff --stat src/kiln/emit.c` is empty.
- `make` after the revert: exit 0; build/host/kiln and root/bin/kiln.bin
  fresh; the rebuilt kiln reproduces the argwalk -O binary byte-for-byte
  (cmp vs the baseline build: identical).
- The suite counts above were taken on the committed code before any probe
  edit; nothing in this task changed code, so they hold for Tasks 2+ only
  if those tasks keep them.

---

# Phase 39 notes — two-phase window collection (Task 2)

Date: 2027-01-01. Branch: kiln-39, on top of 6a9aed1. `len38_scan` in
src/kiln/emit.c is now two phases: phase 1 walks the whole function once in
order and records every statement and every if/while condition as an event
(len38pre[] plus attribution arrays: enclosing loop, fork chain, condition
flag); phase 2 proves each discovered loop with `len38_window_ok` (the
window law W1-W5) over the completed walk, then runs the unchanged
head-shape/direct-scalar/alias/latch/body/guard checks. The old
prebase/depth segment mechanics are gone: the window restarts at every
`let L = len fb` found per candidate, not by walk resets.

## What landed

- Phase-1 walk (`len38_evadd`/`len38_collect_stmt`): events carry the
  innermost enclosing loop (`len38evloop`), the open fork chain
  (`len38evfork`/`len38evfarm`, cap LEN38FORKMAX=8) and a condition flag.
  Loops are discovered with head index, body span and parent loop
  (`len38disc*`, cap LEN38DISCMAX=64). The discovery slot must be claimed
  (len38discn incremented) BEFORE the body walk or nested loops overwrite
  it — the first build had this wrong and discovered nothing (discn=0).
- Overflow behavior: event-prefix and fork-chain overflow set the sticky
  `len38prefix_bad`, which refuses every candidate (a truncated walk can
  hide a length-changing event; proving over it would be a misfire).
  Discovery-cap overflow skips the loop whole — safe because discn only
  grows: no candidate can be discovered after the cap, and every candidate
  before it has its whole slice at earlier event indices.
- `len38_window_ok`: W1 (last `let L = len fb` before the head, fb a direct
  non-param buf), W2 (exactly one `let m = 0` in the forward slice), W3
  (on-path events through the quiet whitelist `len38_win_expr`/
  `len38_win_stmt`; on-path = the event's fork chain is a prefix of the
  head's), W5 (an off-path arm event is absorbed iff some loop enclosing
  the fork has li inside its body span, else it must be quiet too), W4
  (when li lies outside every loop enclosing the candidate, everything up
  to the end of the outermost enclosing loop's body must be quiet, minus
  the candidate's own span). The read-kind check is spelled inline (base
  NVar sym, !isparam, kind KBuf/KArrByte/KArrInt) — `len38_direct_read`
  is Task 5's and is not referenced.
- Untouched, as the brief requires: `len38_expr`, `len38_body_stmt`, guard
  recording (len38tmpg/len38tmpn/len38guards), `len38_pure` (now has no
  caller but stays per the brief), `len38_latch`, `len38_counter_init`
  (now called from W2), `len38_final_latch`, the elision site
  (emit.c len38_guard arm), `len38_find`, `len38_guard`, `emit_loop`.
  External contract unchanged: len38_scan fills len38loop/base/counter/
  guards/ng and returns the count.
- LEN38PREMAX stays 64: the brief raises it to 128 only if Task 1 Step 4
  says a window needs it, and Task 1 measured 3-event windows ("not a need
  for argwalk"). See the argwalk finding below. (Superseded in fix round
  1: the cap is now 128, sized by measurement — see the resolution note.)

## Golden movements and attribution

`--bless-optasm` moved exactly: `M golden-opt/range50.s` plus new
`golden-opt/range51.{s,plain.s,os.s}`. range50.os.s did NOT move — len38
only runs under -O (optO && optSpeed), so the -Os face is byte-identical.

range50's -O delta, attributed line by line (inner loop):
1. Guard sequence gone: `mov r0, r5 / push {r0} / ldr r2, [r9, #8] /
   cmp r4, r2 / bhs kLr0` and the post-guard label `kL15:` — the window
   law accepted the inner loop, so the fb[m] read took the len38_guard
   emit arm, which skips the bounds branch (the `mov/push` pair was the
   guarded spelling's spill; `pop {r1} / adds r5, r1, r0` became
   `adds r5, r5, r0`).
2. Index load re-spelled `ldr r3, [r9, #16]` -> `addw r1, r9, #8 /
   ldr r3, [r1, #8]` — identical to range43's elided golden, the
   established phase-38 elision spelling.
3. Relay tail `kLr0: mov r0, r4 / b kL16` gone — optk's rule-36 relay
   pass had no bounds branch left to relay.
4. `kL16:` (the dyntrap tail) remains but is unreferenced — same as
   range43's elided golden (its `kL14:` tail is defined with zero
   references). Label numbers kL16+ are stable; kL15's number was
   consumed by the elision but not emitted.
The outer loop stays refused at the head shape (literal bound 2), its
`kL13` zero-trip check and the `let L = len fb` load unchanged.

range51: all three faces keep the bounds guards (5 branch guards each;
-O face has the live `bhs kLr0` relay branch) — the refusal pin holds.

## Gate-stack verdicts after Task 2 (debug-traced, then traces removed)

| pin | verdict | gate |
|---|---|---|
| range41/42 | refused | window passes (W4 vacuous), body-bad (cbad=1, ng=0) — unchanged |
| range43 | ACCEPTED | the positive pin, unchanged |
| range44/47/48/49 | refused | window passes, alias-risk — unchanged |
| range45 | refused | window passes, no latch — unchanged |
| range46 | refused | W1 (no `let L = len fb`) — unchanged |
| range50 outer | refused | head-shape (literal bound) — unchanged |
| range50 inner | ACCEPTED (the flip) | window passes with inloop=1 (W4 vacuous), alias ok, body ok |
| range51 inner | refused | W3/W5: the then arm's `clear fb` is off-path and not absorbed (li=2 sits outside the outer body span), and NClear is not quiet — the pin's point |
| prelude fns (edit/grepk/rmk scans) | refused | head-shape or W1 — no prelude loop elides |
| edit (3 loops) / rmk (4 loops) | refused | W1 (no len fb init) |
| argwalk main (5 loops) | refused | prefix_bad — see below |

## The argwalk prefix finding (Task 3-5 heads-up)

Phase 1 records every statement and condition unconditionally, so argwalk's
main fills the 64-event prefix (pren=64, prefix_bad=1) before its walk
ends. All five loops are then refused with eligible=0, before the window
ever runs. That is a safe refusal and keeps argwalk byte-identical (the
Task 2 requirement), but it means Tasks 3-5 cannot prove argwalk's hot
loops until LEN38PREMAX grows (Task 1's "raise to 128" headroom note) or
recording gets cheaper. The hot loops' own windows are still 3 events
each; the overflow is whole-function noise, not window pressure.

**Resolved in fix round 1 (separate commit on top of 571fc69):**
LEN38PREMAX is now 128, sized by measurement — argwalk's main measures 84
events (peak fork depth 3; the maximum anywhere is 5, tailk main, so
LEN38FORKMAX=8 stands). wck main (118) and tailk main (79) also grew past
64; their loops refuse at head-shape or W1. bigframe's wide() (262 events)
has no loops and stays prefix_bad under 128. After the fix the hot loops'
gate stack is: window ACCEPTED -> alias-risk (Task 3 next, then the Task 4
body grammar); no loop refuses at prefix_bad. argwalk stays byte-identical
on both faces, digest 758925, no golden moved. Image cost: root/bin/kiln.bin
386669 -> 391789 (+5120, the array growth). Full detail in the task-2
report's "Fix round 1" section.

## Suite results after Task 2

- `make`: exit 0, both faces; root/bin/kiln.bin rebuilt by the committed
  cc (bootstrap subset proof).
- `python3 tools/check_kiln.py --pc`: `ok: 516 case(s)` — unchanged.
- `python3 tools/check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s),
  37 opt case(s)` — 37 = baseline 36 + range51; app .s size unchanged
  (616585 -> 434634).
- `python3 tools/bench_kiln.py --pc --only argwalk`: honesty gate ok
  (`ok: 1 twins, digests equal across all builds`), sizes unchanged
  (kiln 5262 B, kiln -O 2672 B); a direct qemu run of the -O build
  printed `check 758925`. (The brief's `grep -c 'check 758925'` = 5 reads
  as Task 1 did: the harness prints check lines only on divergence, so
  the gate line plus the direct run are the evidence.)

## range51 contract deviation (decided, documented)

The brief gave range51 `## opt: plain`. That contract is dead since phase
33: tiny.kiln's header states "every program has a kernel call for the
shared kLsys helper to take, so no such program exists" — range51 calls
exit(), so -O and plain bytes can never be equal, and the harness failed
range51 on the `plain` contract even before any phase-39 code change.
Decision: range51 carries `## opt: bless-plain` like range41-50, and its
goldens (range51.s, range51.plain.s, range51.os.s — the three faces
differ) are blessed. The fixture header records the reason so nobody
"fixes" it back. The refusal itself is pinned exactly as the brief wants:
the window law refuses the inner loop and the guard stays on every face.
