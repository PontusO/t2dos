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
- Overflow behavior: event-prefix, fork-chain and discovery-cap overflow
  all set the sticky `len38prefix_bad`, which refuses every candidate (a
  truncated walk can hide a length-changing event; proving over it would
  be a misfire). The discovery-cap overflow used to skip the loop whole,
  on the argument that every earlier candidate's slice sits at earlier
  event indices — but W4's range reaches past the head to the enclosing
  loop's body end, and a skipped loop's events can fall in an earlier
  candidate's W4 range, absent from the list. Overflow refuses, never
  proves (fix round 1, review finding 3).
- `len38_window_ok`: W1 (last `let L = len fb` before the head, fb a direct
  non-param buf), W2 (exactly one `let m = 0` in the forward slice), W3
  (on-path events through the quiet whitelist `len38_win_expr`/
  `len38_win_stmt`; on-path = the event's fork chain is a prefix of the
  head's; fix round 1 adds: li itself must be on the head's path — an li
  inside an arm the head's path parts from is a capture some paths never
  re-run, and the law's "last execution of L's init" is unclear there),
  W5 (fix round 1: an off-path arm event is absorbed only when the fork
  is in the head's chain, li is strictly before the fork's condition in
  walk order, and li is dominated by the body top of the fork's innermost
  enclosing loop — li inside that loop's span, in no open arm, with no
  loop head between that loop's head and the fork's condition; else it
  must be quiet too), W4 (fix round 2: the skip tests only the candidate's
  INNERMOST enclosing loop — li inside that loop's body span means the
  window re-captures on re-entry, so W4 is not needed; an ancestor
  containing li does not make the skip vacuous, because the innermost
  back edge re-enters below li. When li lies outside the innermost span,
  W4 walks [li+1, the OUTERMOST enclosing loop's body end) minus the
  candidate's own span with W3's per-event treatment — on-path events must
  be quiet, off-path events absorbed or quiet: re-entry can happen at any
  ancestor's back edge and only the outermost range covers every ancestor's
  body; plain-quiet over that range would over-refuse argwalk's loop 43,
  whose else-arm break is off-path but absorbed). The
  read-kind check is spelled inline (base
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

## Fix round 1 (review): the window law's absorption and inloop tests

The reviewer found two Critical soundness holes and one Important one in
the 6a9aed1..8c1554b range. All three are fixed; the counterexample
shapes are pinned as refusal fixtures range59/60/61 (all
`## opt: bless-plain`, goldens blessed).

**Finding 1 (Critical) - W5 absorption was unsound.** The old rule
absorbed an off-path event when SOME loop enclosing the fork had li in
its body span. That drops events the law would judge: when the head is
not inside the fork's arm chain, the arm's join reaches the head on the
same pass with L stale (range59: li inside the enclosing loop,
`clear fb` in the off-path arm, head after the join -> accepted, then a
silent OOB read on the outer==1 trip). The fixed predicate, derived from
the law's "every path from its join back to the head re-passes L's
init": absorb only when (a) the fork is in the head's fork chain (the
head sits inside one of the fork's arms, so taking the off-path arm
skips the head on that pass), (b) li is strictly before the fork's
condition in walk order (li is not inside any arm of the fork - the
controller's corner, range60: li and the hazard in a sibling arm walked
before the head's arm), and (c) li is dominated by the body top of the
fork's INNERMOST enclosing loop: li inside that loop's span, li in no
open arm, and no loop head between that loop's head and the fork's
condition (a loop between li and the fork re-enters below li on its back
edge). Any failure: the event goes to the quiet whitelist.

**Finding 2 (Critical) - W4's inloop skip matched any ancestor.** The old
test set inloop when li lay inside ANY enclosing loop's span and then
skipped W4 entirely. An ancestor does not re-pass li on the innermost
loop's back edge: range61 (li in the outer loop, `clear fb` inside the
inner loop after the candidate) was accepted, then the inner back edge
re-entered with L stale. The fixed test uses only the candidate's
innermost enclosing loop - its discovery parent (`len38discpar[kc]`;
`len38evloop[hd]` would be the candidate itself, the head event is
recorded with curloop pointing at the loop being discovered).
(Round 2 correction: round 1 also shrank the W4 RANGE to the innermost
body end and claimed ancestors' tails needed no walk - that claim was
FALSE. Re-entry can happen at ANY ancestor's back edge, which skips li;
the range is restored to the OUTERMOST body end and judged with W3's
on-path/absorbed treatment. See "Fix round 2 (re-review)" below and
range62/range63.)

**Finding 3 (Important) - discovery-cap overflow proved over missing
events.** The skip-safety argument covered only the forward slice; W4's
range reaches past the head, and a skipped loop's events can fall in an
earlier candidate's W4 range. Overflow now sets the sticky
`len38prefix_bad`. Unreachable in today's corpus (needs 65+ loops in one
function).

**W1 addition.** li must also sit on the head's path (its fork chain a
prefix of the head's): an li inside an arm the head's path parts from is
a capture some paths never re-run, and the law's "last execution of L's
init" is unclear there. Refuse and say so - this is the constraint's
unclear-shape rule applied at the window's start. range60 is caught here.

Gate state, traced before and after (then traces removed, grep
LEN39DBG = 0): range59 ACCEPTED -> REFUSED W3/W5 (the arm's `clear fb`,
fork not in the head's chain); range60 ACCEPTED -> REFUSED W1 (li
off-path); range61 ACCEPTED -> REFUSED W4 (the inner loop's `clear fb`).
range50's inner flip HOLDS (inloop=1, li inside the innermost = the
outer loop), range51 still refuses at the same W3/W5 gate (li outside
the outer body span fails the new predicate's (c) too), and argwalk's
gate stack is unchanged: 43 window-ACCEPTED with inloop=0 (li :37 is not
inside L40; round 2: W4 walks to the end of the OUTERMOST body, L33, and
passes under W3's on-path/absorbed treatment - the else-arm break is
off-path but absorbed by if38) -> alias-risk; 56 window-ACCEPTED with
inloop=1 (li inside L35) -> alias-risk. argwalk stays byte-identical on
both faces, digest 758925. Goldens: only range59/60/61's nine new files;
nothing else moved. `--pc` 516; `--opt-asm` 40 opt cases, zero FAIL.

## Fix round 2 (re-review): the W4 range must cover every ancestor

The scoped re-review of afda6b8 found Finding 1 (W5 absorption), the
discovery-cap Important, and the W1 on-path addition all addressed/sound,
but Finding 2 (W4) not addressed in substance, and the round-1 fix
introduced a NEW Critical regression.

**The regression (S1, new Critical).** Round 1 did the right thing for the
inloop test - it tests only the candidate's innermost enclosing loop (via
`len38discpar[kc]`), and range61 pins that. But it ALSO shrank the W4
RANGE from the outermost body end to the innermost body end (`lk` became
the discovery parent). Re-entry can happen at ANY enclosing loop's back
edge, so the range must cover every ancestor's body. Probe S1 (li before
EVERY enclosing loop; `clear fb` in the MIDDLE ancestor's body after the
innermost loop; 3 nested loops): the base REFUSED it (inloop=0 -> W4 ran
to the OUTERMOST body end -> the hazard judged -> NClear -> refuse); the
round-1 head ACCEPTED it (the range ended at the innermost body end, the
hazard fell past it, guard elided). Runtime: the middle ancestor's second
trip re-runs the head with L stale - the exact misfire class range51/59/60/61
pin.

**The false claim (S2, pre-existing acceptance).** Probe S2 (li on the
OUTERMOST body trunk; same middle-ancestor hazard): the base accepted it
too (any-ancestor inloop=1 skipped W4), so it is pre-existing - but the
round-1 comment claimed "ancestors' tails above the innermost body need no
walk ... those re-pass li on the trunk", which is FALSE: the middle
ancestor's back edge re-enters below li and the path to the head skips li,
so L is stale there.

**The fix (controller-verified sound against every pin).**
1. Keep the innermost-only inloop test (round 1's correct part).
2. Restore the W4 range to the OUTERMOST enclosing loop's body end (walk
   `len38discpar` up to the last discovered ancestor, as the base did).
3. Judge that range with W3's per-event treatment - on-path events must be
   quiet, off-path events absorbed or quiet - over [li+1,
   discbody[outermost]) minus the candidate's own span. This is
   load-bearing: PLAIN-quiet over the outermost range would over-refuse
   argwalk's loop 43, because the else-arm `break` at argwalk.kiln:58
   falls inside the range. With the absorbed treatment, loop 43's else arm
   is off-path and ABSORBED (if38 satisfies the absorption predicate for
   hd43: if38 in the head's chain, li strictly before it, li dominated by
   L35's body top), so it is exempt and loop 43 stays window-ACCEPTED.
   Loop 56 stays accepted via inloop=1 (li :37 inside L35, its innermost
   enclosing loop).

Why the range must be outermost: a re-entry at an ancestor Lm's back edge
descends from Lm's head to the candidate; if li is not re-passed on that
descent (li above Lm's body top, or in a sibling branch), any hazard in
Lm's body between the candidate and Lm's latch runs with stale L. Only the
outermost range covers every ancestor's body. Both probes' hazard is a
straight-line `clear fb` in a middle ancestor - off-path, NOT absorbed (no
fork arm), NOT quiet (NClear) -> refuse.

**Fixtures.** range62.kiln (from probe S1) and range63.kiln (from probe
S2), both `## opt: bless-plain` + nominal `## exit: 1`. Over-admission
demonstrated on the afda6b8 build: both `cand: ACCEPTED`, 0 `bhs` on the
-O face (elided) vs plain's 3. Post-fix both REFUSE at W4 (on-path
`clear fb`, lk=0 = outermost), -O face carries 1 `bhs` (guard restored).

**Gate state, traced before and after (then traces removed, grep
LEN39DBG = 0):**
- range62 (S1): ACCEPTED (lk=2 innermost) -> REFUSED W4 onpath i=17 (lk=0).
- range63 (S2): ACCEPTED (lk=2 innermost) -> REFUSED W4 onpath i=17 (lk=0).
- range50 inner flip HOLDS: ACCEPTED (inloop=1), golden unmoved.
- range51 REFUSED W3/W5 offpath i=7 (same gate), golden unmoved.
- range59 REFUSED W3/W5 offpath i=8 (same gate), golden unmoved.
- range60 REFUSED W1 li off-path (same gate), golden unmoved.
- range61 REFUSED W4 onpath i=13 (now judged in the outermost range; was
  `W4 i=13 lk=1` innermost in round 1), golden unmoved.
- argwalk gate stack unchanged: 35 refuses at window; 43 window-ACCEPTED
  (inloop=0, lk=0 outermost, W4 passes with the absorbed else arm) ->
  alias-risk; 56 window-ACCEPTED (inloop=1) -> alias-risk. argwalk
  byte-identical both faces, digest 758925.

**Commands / results:** `make` exit 0 (kiln.bin 392333 B, +220);
`--bless-optasm` wrote only range62/63's six goldens, zero movement
elsewhere (261 = 259 + 2); `--opt-asm` `ok: 17 app(s), 202 golden(s), 42
opt case(s)` zero FAIL; `--pc` `ok: 516 case(s)`; bench honesty gate ok
(`ok: 1 twins, digests equal across all builds`), sizes 5262/2672 B;
direct qemu `check 758925`.

---

# Phase 39 notes — window-local call gate (Task 3)

Date: 2027-01-01. Branch: kiln-39, on top of 52da54f. The function-wide
alias scan is gone: `len38_cand` now calls `len38_fn_borrow_risk` (the
KBuf/KStructB param scan plus an NBorrow-only body scan) in place of
`len38_alias_risk`, and the window walk's quiet whitelist is the sole
call/borrow gate. Deleted in this commit: `len38_call_risk` (the
builtin-contract logic — user calls, pool/reserve, S/B/M contracts) and
`len38_alias_form`'s NCall arm (the function-wide call scan itself);
`len38_alias_risk` is replaced by `len38_fn_borrow_risk` plus the new
`len38_borrow_form` (the recursive NBorrow scan). The window walk is
untouched: `len38_ev_quiet` still refuses every NCall/NBorrow node on
the path, if/while conditions included.

## The range47/48/49 flip (controller ruling, post-probe)

These three phase-38 refusal pins now ACCEPT: their -O goldens moved
(range47.s/48.s/49.s — the elided-guard shape; the .plain.s and .os.s
faces did NOT move, the proof is -O-only). Their headers now record the
new pin state; `## exit: 133` and `## opt: bless-plain` unchanged.

The plan's Task 3 brief never mentions these fixtures; the dispatch's
"they stay refused (NBorrow)" bar was a controller pre-analysis, and a
debug probe proved its mechanism claim wrong before anything was
deleted:

- The probe (temporary prints on the refuse paths, reverted) shows all
  four phase-38 alias-risk refusals are the NCall arm with builtin_num
  -1 — user calls: range44 `wipe` (line 22), range47 `glob` (13),
  range48 `glob` (13), range49 `say` (12). Zero NBorrow hits, zero
  param hits in any of the four mains.
- Language fact: an NBorrow node exists only for explicit `&name` source
  syntax (kiln.h:59, parse.c's TRef arm). range47/48's `return &SB` /
  `return &fb` puts the NBorrow inside glob()'s body — a different Fn,
  and `len38_scan` runs per function. range49's `say(b)` passes a plain
  NVar (the fixture's own old header said so: "The call has no NBorrow
  node"). So the staying NBorrow-only scan cannot refuse these three;
  only the deleted call scan did.
- The flip is what the spec asks for: "`arg(i, fb)` no longer refuses
  the whole function; a call inside a window still refuses." range52
  (the new positive fixture) and 47/48/49 are the same shape — a user
  call before `let L = len ...`, clean window, clean body. argwalk's
  `arg(i, fb)` at argwalk.kiln:36 is the same shape before `let L = len
  fb` at :37: with the function-wide scan, argwalk's hot loops 43/56
  could never be proved.

Soundness of each flip (call before li; nothing touches the buf after
li): the call runs before the last `let L = len fb`, so li captures the
post-call length and no path from li to the guard re-runs the call. A
call in the candidate body refuses at the body grammar (len38_body_stmt
admits only NAssign/NLet; len38_expr admits no NCall). A call in an
enclosing structure is judged by W3/W4's per-event treatment over the
outermost range. Calls inside the window refuse at the quiet whitelist
(range53 and the r52c throwaway pin it). The staying NBorrow scan and
the param scan still refuse borrow lifetimes and caller-side aliases
function-wide. Runtime: the flipped -O faces exit 133 — the elision is
behavior-preserving on these shapes.

## New fixtures

- range52 (positive): user call `touch()` before the window; the -O face
  elides. Attribution (before-vs-after -O diff): the guard sequence and
  post-guard label gone, the relay tail `kLr0` gone, the index load
  re-spelled `ldr r3, [r9, #16]` -> `addw r1, r9, #8 / ldr r3, [r1, #8]`
  — range43's established elided shape. Three new goldens.
- range53 (negative): `touch()` after `let L = len fb`, on the path —
  refuses at the quiet whitelist; guards kept on all three faces.
  Contract deviation (like range51): the brief said `## opt: plain`;
  that contract is dead since phase 33 (every program with a kernel call
  has the shared kLsys helper, so -O and plain bytes can never be
  equal). Carries `## opt: bless-plain`; the refusal pin is unchanged —
  the blessed goldens pin the refused shape on all three faces.
- r52c throwaway (not committed): a call in an `if` condition between li
  and the loop — refuses, pinning that the window walk covers if
  conditions (the regression the function-wide scan used to cover).

## Gate stack after Task 3

argwalk's hot loops 43/56: window ACCEPTED -> fn_borrow_risk passes ->
body grammar refuses (the `if (...) { break; }` cells — Task 4's
target). argwalk byte-identical both faces. Everything else from the
Task 2 verdict table holds: 41/42 body-bad, 43 accepted, 44 refused
(body grammar — the wipe() NCall cell), 45 latch, 46 W1, 50 outer
head-shape / inner accepted, 51/59/60/61/62/63 at their window gates,
prelude fns head-shape/W1.

## Suite results

- `make`: exit 0, both faces (root/bin/kiln.bin rebuilt by the committed
  cc — the bootstrap subset proof).
- `--pc`: `ok: 516 case(s)`.
- `--opt-asm`: zero FAIL, 44 opt cases (42 + range52/53). Golden
  movement: range47/48/49's -O faces and range52/53's six new faces,
  nothing else.
- bench argwalk: honesty gate ok (`ok: 1 twins, digests equal across all
  builds`); sizes 5262/2672 B unchanged; a direct qemu run of the -O
  build prints `check 758925`. (The `grep -c 'check 758925'` reading is
  0: the harness prints check lines only on divergence.)

---

# Phase 39 notes — break-only if arms in the proved body (Task 4)

Date: 2027-01-01. Branch: kiln-39, on top of 4cd6343. `len38_body_stmt`
(src/kiln/emit.c) now admits exactly one new body shape on top of the
NAssign/NLet cells: an `NIf` with no else (`st->c == 0`), a then-list of
exactly one cell whose `a` is `NBreak` (and `b == 0`), and the condition
walked through the CURRENT `len38_expr`. Nothing else about the body walk
changed: the capture rule, guard recording (len38tmpg/len38tmpn/len38guards),
`len38_expr`, the elision site, the latch and `len38_final_latch`, and the
`len38clatch_seen` logic are all untouched. A break arm is not the latch and
records no guard of its own beyond the condition's reads; a second statement
in the arm, an else, a nested if, and a `continue` all still refuse.

## The new body rule

`len38_body_stmt` grew one branch ahead of the NAssign/NLet kind check
(emit.c, the `if (st->kind == NIf)` arm, ~1752-1764):

```c
if (st->kind == NIf) {
  if (st->c || !st->b || !st->b->a || st->b->a->kind != NBreak || st->b->b)
    { len38cbad = 1; return 0; }
  len38_expr(st->a);
  return 0;
}
```

`NBreak` carries no children (parse.c's TBreak arm builds a bare NBreak), so
the if condition is the only expression to walk. The condition runs through
the existing `len38_expr`, so an `fb[m]` read in it records its guard exactly
like any other body read — range54's condition is a bare `fb[m]`, accepted by
today's grammar, which is what keeps this task isolated from the expression
grammar (Task 5 widens that; this task does not).

## New fixtures

- range54 (positive): `if (fb[m]) { break; }` over a proved `while (m < L)`.
  The condition is a bare `fb[m]` read, inside the phase-38 grammar, so the
  body-grammar widening alone is what flips it: the candidate ACCEPTS with
  tmpn=2 (the condition read and the `total = total + fb[m]` read both record
  a guard), and the -O face elides both. `## exit: 1`, `## opt: bless-plain`.
- range55 (negative): the break arm holds a second statement
  (`break; total = total + 1;`). The arm is not the proved shape, so the
  candidate refuses (len38cbad) and the guard stays on every face.
  `## exit: 1`, `## opt: bless-plain`.

### range55 contract deviation (decided, documented)

The brief gave range55 `## opt: plain`. That contract is dead since phase 33
(same reason as range51/range53, recorded above): every program with a kernel
call has the shared kLsys helper, so -O and plain bytes can never be equal,
and range55 calls exit(). Decision (controller ruling 1): range55 carries
`## opt: bless-plain` like range51/range53, and its goldens
(range55.s, range55.plain.s, range55.os.s — the three faces differ) are
blessed. The fixture header records the reason. The refusal pin is unchanged:
the blessed goldens pin the refused shape (guards kept) on all three faces —
confirmed: the -O and -Os faces carry the 2 `bhs` guards, the plain face the
2 `cmp r0, r2 / blo.w / b.w dyntrap` pairs (the emit-site spelling; the
`bhs.w` on that face are the push-growth heap checks, not len38 guards).

## range54 elision attribution (before-vs-after -O diff, both guard sites)

range54 has TWO `fb[m]` sites — the if-condition read and the
`total = total + fb[m]` read. Both guards record (tmpn=2) and both elide.
Diffing the -O face before vs after (not a raw `blo` count — post-optk
spelling writes bounds checks as relays and array stores carry their own
checks), the fingerprint is range43's established elided shape at both sites:

1. Guard sequence gone at BOTH sites: the `ldr r2, [r9, #8] / cmp r4, r2 /
   bhs kLr0` bounds branch and the post-guard label are removed; the `blo`
   count is unchanged because those four `blo`s are the buf's own store-side
   capacity checks (the `push`/`strb` growth), not the len38 guards. The real
   signal is the `bhs` relay count: 2 before, 0 after.
2. Index load re-spelled to range43's elided shape at both sites:
   `ldr r3, [r9, #16]` -> `addw r1, r9, #8 / ldr r3, [r1, #8]`.
3. The second site's spill collapses: `mov r0, r5 / push {r0} / ... /
   pop {r1} / adds r5, r1, r0` becomes `adds r5, r5, r0` (the guard's
   clobber no longer forces the spill).
4. Relay tail gone: `kLr0: mov r0, r4 / b kL14` (optk's rule-36 relay) has no
   bounds branch left to relay and disappears; the `kL14` dyntrap tail remains
   but is unreferenced — same as range43's elided golden.
5. The break branch stays: `cmp r0, #0 / bne kL12` (the `if (fb[m]) break`)
   is still emitted — elision removes the bounds check, nothing else.

Runtime pin: range54 under -O exits 1 (the break fires at m=1: fb=[0,5],
`fb[1]` truthy) — `qemu-arm ./host_linux -r root /tmp/kiln39/range54.bin`
printed `exit 1`. The plain face exits 1 too (elision is behavior-preserving).

## Gate stack after Task 4 (debug-traced with temporary LEN39DBG prints, then reverted)

The argwalk hot loops' refusal cause moves, the verdict does not:

- argwalk loop 43 (`while (m < L)`): window ACCEPTED -> fn_borrow_risk passes
  -> body grammar: the `if (fb[m] != tb[toff[k] + m]) { break; }` arm is now
  admitted as a SHAPE, but its condition carries NEq + a second index, which
  the current `len38_expr` refuses -> `cbad=1 tmpn=0`, refused at body-bad.
  (Cause shifted from "NIf cell" to "if-condition fails len38_expr".)
- argwalk loop 56 (`while (j < L)`): same — the `if (c < 48 || c > 57)
  { break; }` arm's shape is admitted, but the condition carries TOr +
  comparisons the grammar refuses, and the `v = v * 10 + (c - 48)` accumulator
  carries TMul/TMinus -> `cbad=1 tmpn=1`, refused at body-bad.
- Neither hot loop elides: argwalk stays BYTE-IDENTICAL on both faces (the -O
  asm, the plain asm, and the -O binary all `cmp` clean against the pre-change
  build), digest `check 758925`.

Other pins, all traced and unchanged: range43 ACCEPTED (tmpn=1, no if cell);
range50-inner ACCEPTED; range52 ELIDED (Task 3 golden unmoved); range47/48/49
ACCEPTED with -O goldens unmoved (no if cells); range44 refused (the wipe()
NCall cell, `cbad=1`); range42 refused (condition `fb[m] != 0` carries NEq,
plus the body NClear); range41 refused (condition `fb[m] != 0` carries NEq);
range51/53/59/60/61/62/63 refused at their window gates (no cand print — they
never reach the body walk); range45 latch, range46 W1 (unchanged).

## Golden movements

`--bless-optasm` wrote exactly range54's and range55's six new faces
(range54.{s,os.s,plain.s}, range55.{s,os.s,plain.s}); `git status` shows no
other golden moved. range54's -O face (range54.s) carries 0 `bhs` (elided);
its .os.s face carries 2 `bhs` (the proof is -O-only) and its .plain.s face
carries the 2 `cmp r0, r2 / blo.w / b.w dyntrap` guard pairs (emit-site
spelling; the 2 `bhs.w` there are the push-growth heap checks, not len38
guards). range55's refusal is pinned the same way: 2 `bhs` on the -O/-Os
faces, 2 emit-site guard pairs on the plain face.

## Suite results

- `make`: exit 0, both faces (root/bin/kiln.bin rebuilt by the committed cc —
  the bootstrap subset proof; the edited emit.c stays inside the subset).
- `--pc`: `ok: 516 case(s)`.
- `--opt-asm`: `ok: 17 app(s), 202 golden(s), 46 opt case(s)`, zero FAIL
  (46 = 44 + range54/55); app .s size unchanged (616585 -> 434634).
- bench argwalk: honesty gate ok (`ok: 1 twins, digests equal across all
  builds`); sizes 5262/2672 B unchanged; a direct qemu run of the -O build
  prints `check 758925`. (The `grep -c 'check 758925'` reading is 0: the
  harness prints check lines only on divergence — controller ruling 3.)

---

# Phase 39 notes — expression grammar widening (Task 5): the payoff

Date: 2027-01-01. Branch: kiln-39, on top of 296fb7e. `len38_expr` now
admits the phase's target early-exit expressions: TNe/TLt/TGt/TLe/TGe/
TAnd/TOr/TMinus/TMul on top of TPlus (operands walk it recursively), plus
read-only NIndex reads on direct bases. New helper `len38_direct_read`
(non-param KBuf/KArrByte/KArrInt — the read rule's base test) sits beside
`len38_direct_buf`; the window walk's read clause now answers through it
(ruling 6 — Task 2's inline check converged, behavior-preserving, every
pin held). Argwalk's hot loops 43/56 are ADMITTED and their guards elide:
the phase's payoff. One attributed golden movement beyond the new fixtures:
range41's -O face (the ruling below).

## The new grammar (len38_expr)

- Operators: TPlus (unchanged) + TNe, TLt, TGt, TLe, TGe, TAnd, TOr,
  TMinus, TMul. Still refused, exactly the brief's set: TNot (NUn), TEq,
  TDiv, TPercent, TBitOr/TBitXor/TShl/TShr, unary ops (NUn), every
  NCall/NBorrow.
- Read rule: the base must be a bare NVar with `len38_direct_read(base)`.
  Base == the proved buf (len38cb) and the index exactly the counter
  (len38cm) → the guard-recording path, byte-for-byte (caps and the
  len38clatch_seen logic unchanged). Base == the proved buf, any other
  index → refuse (range58: its bounds cannot reuse the head's saved L).
  Any other direct base → a read: the index walks recursively through
  len38_expr, records nothing — the read keeps its own runtime bounds
  check. KArrStruct/KConst (the colliding kind 11) and param bases stay
  refused; the elision site's KBuf-only test means region-array reads are
  never elided anyway.
- Untouched: the capture rule (len38_body_stmt), guard recording
  (len38tmpg/len38tmpn/len38guards), the elision site (the len38_guard
  arm + len38_guard itself), len38_latch/len38_final_latch, the
  len38clatch_seen logic. The window walk's convergence replaced an
  inline three-test check with the one helper call; same predicate
  (s && !isparam && kind in {KBuf, KArrByte, KArrInt}). The index-STORE
  clause in len38_win_stmt keeps its own inline spelling — the ruling
  scoped convergence to the read clause.

## The range41 flip (controller ruling: the one attributed exception)

The dispatch's preservation bar listed range41's golden UNMOVED, but the
brief admits TNe — and range41's only body condition is
`if (fb[m] != 0) { break; }`, a bare TNe over the guard form. The two
cannot both hold. A TNe-only probe build (reverted, nothing committed)
confirmed the flip before implementation: range41.s moved, the full-corpus
sweep showed it the ONLY existing golden that moved (45/46 opt cases +
202 app goldens passed), and the flipped -O binary still exits 4.
Controller ruling: OPTION A — bless the flip; the bar's range41 entry was
an oversight, predicted by this file's Task 1 section ("range41/range42
currently pin the refusal; if the grammar widens, those pins change
meaning and their goldens must be re-examined") — and the early-exit
shape `if (fb[m] != x) { break; }` is the phase's target, range41 being
its x = 0 instance. Option B (refuse TNe-with-NInt-operand to hold the
golden) was ruled backwards: it weakens the proof to hold a golden.

Mechanism — the handover. Before phase 39, range41's -O guard removal was
optk RULE 37 ("the head bound and the guard bound stay equal"; the Task 1
table: "range41's -O guard removal is rule 37, not len38"). Now len38
admits the loop and elides the guard at the emit site. Same semantics,
different spelling: the hoisted index load `ldr r12, [r9, #16]` goes away,
the dead `kL21:` label goes away, and the index load re-spells to
`addw r1, r9, #8 / ldr r3, [r1, #8]` — range43's established elided shape.
The movement is -O-only (range41.plain.s/.os.s byte-identical; git status
shows only range41.s). range41 -O still exits 4 (qemu-verified, plain face
too). The fixture header now records the handover (its rule-37 framing was
stale); `## exit: 4` and `## opt: bless-plain` unchanged.

Rule 37 STAYS — its code is untouched. But range41 was its
runtime-bound-form pin, and range41 no longer pins it: rule 37's coverage
now rests on the app corpus and whatever other shapes hit it, with no
dedicated pin. Flagged per the ruling; no new fixture was created. If rule
37's behavior ever needs to change, this is the known gap.

## New fixtures

- range56 (positive — the loop-43 mini shape):
  `if (fb[m] != tb[toff[m]]) { break; }` — TNe plus a region-array read
  whose index is itself an array read (tb/toff are KArrByte/KArrInt; the
  read rule's kinds are what make the shape reachable). Both fb[m] sites
  (condition + accumulator) record and elide; the tb/toff reads keep their
  own bounds checks on every face (the -O face carries the toff[m] check
  as `cmp r4, #2 / bhs kLr0` and the tb check as `cmp r0, #4 / bhs kL10`).
  Exits 72 on -O and plain.
- range57 (positive — the loop-56 mini shape): `let c = fb[j]` +
  `if (c < 48 || c > 57) { break; }` + `v = v * 10 + (c - 48)`. The fb[j]
  guard elides (-O face: 0 kLr relays, vs 1 at HEAD; plain keeps the
  emit-site guard); the break compiles to two direct comparisons
  (`cmp r5, #48 / blt`, `cmp r5, #57 / bgt`); the accumulator uses
  muls/subs. Exits 14 on -O and plain.
- range58 (negative): `total = total + fb[k]` — an index on the proved
  base with the wrong counter. Refuses: the guard stays on all three
  faces (1 kLr relay before and after), exit 2.
  Contract deviation (ruling 1, like range51/53/55): the brief said
  `## opt: plain`; that contract is dead since phase 33 (every program
  with a kernel call has the shared kLsys helper, so -O and plain bytes
  can never be equal). Carries `## opt: bless-plain`; the refusal pin is
  unchanged — the blessed goldens pin the refused shape on all three
  faces. The fixture header records the reason.

## The argwalk payoff (ruling 4)

Gate stack: loops 43/56 move from window-ACCEPTED (refused at the body
grammar since Task 3) to ADMITTED — the body grammar was their last gate,
and the elision below is its direct evidence (len38_guard fires only on
admitted candidates). Loops 33/40 still refuse at head-shape (literal
bounds), loop 35 at W1 — unchanged. The prelude fns and the other apps'
loops are unchanged (sweep: every app golden passes).

-O-face attribution (before-vs-after diff; the whole change is 12 lines):

1. Loop 43's `fb[m]` guard gone: `ldr r2, [r9, #1044] / cmp r4, r2 /
   bhs kLr0` + the post-guard label `kL103:`; the hoisted index load
   `ldr r12, [r9, #1052]` is replaced by `addw r1, r9, #1044 / ldr r3,
   [r1, #8]` — range43's elided spelling.
2. Loop 56's `let c = fb[j]` guard gone: same shape (`bhs kLr1` + the
   `kL118:` label; index load re-spelled).
3. Both optk rule-36 relay tails gone (`kLr0: mov r0, r4 / b kL95`,
   `kLr1: mov r0, r10 / b kL95`) — no bounds branch left to relay.

Nothing else in the -O face changed. The plain face is byte-identical
(the proof is -O-only; its len38 guards keep the emit-site
`cmp / blo.w / b.w dyntrap` spelling — NOT bhs.w, per the ruling's note).

Digest: `check 758925`. Evidence: the bench honesty gate (`ok: 1 twins,
digests equal across all builds`) plus direct qemu runs of BOTH the HEAD
and the new -O builds with the bench argv — identical output
(`check 758925`, exit 0). (A first direct run that exited 1 was the
implementer's own mistake: argwalk exits 1 when n < 2 and the argv list
was left out; the bench passes it, a manual run must too.) Sizes: kiln -O
image 2672 -> 2644 B (-28, the elided guards); root/bin/kiln.bin 392333 ->
392573 B (+240, the widened grammar, rebuilt by the committed cc). Timing:
k-O 213 ms this run vs the 222-223 ms band Tasks 1-4 recorded (qemu noise
is real; Task 6 does the formal comparison).

## Golden movements

`--bless-optasm` wrote exactly: M range41.s + nine new faces
(range56/57/58 × .s/.os.s/.plain.s). git status shows nothing else. The
pre-bless sweep flagged exactly range41's -O face plus the three
missing-golden cases — no unexpected movement anywhere. range42 stays
refused (its NClear cell still refuses the body walk; golden unmoved),
range44/45/51/53/55/59/60/61/62/63 unmoved, range43/47/48/49/50-inner/52/54
unmoved (their -O faces already carried the elided shape).

## Suite results

- `make`: exit 0, both faces (root/bin/kiln.bin rebuilt by the committed
  cc — the bootstrap subset proof; the edited emit.c stays in the subset).
- `--pc`: `ok: 516 case(s)`.
- `--opt-asm`: `ok: 17 app(s), 202 golden(s), 49 opt case(s)` — zero FAIL
  (49 = 46 + range56/57/58); app .s size unchanged (616585 -> 434634).
- bench argwalk: honesty gate ok (`ok: 1 twins, digests equal across all
  builds`); sizes 5262 B (kiln) unchanged; direct qemu `check 758925` on
  both the HEAD and the new -O build.

---

# Phase 39 notes — flag-dead re-check, full validation, handover (Task 6)

Date: 2027-01-01. Branch: kiln-39, on top of 0f56c4c. The proof comment at
the top of the len38 section (emit.c) is rewritten for the in-context shape:
the window law (W1-W5, cited to the spec), the two-phase scan, the
absorption rule, and the flag-dead argument covering the real conditional
arms. No code behavior changed: the commit is the comment plus these two
docs. Everything below was run at this head.

## The flag-dead attribution pass (Step 2)

The elision removes the bounds-check load+cmp+trap-branch as one contiguous
pair (the len38_guard arm of the NIndex read, emit.c:2922), so nothing
between its cmp and branch can read its flags. Every remaining conditional
branch must set its own flags first. Checked over the five elided -O
goldens (range50/52/54/56/57): every conditional branch in each whole -O
file (a superset of the candidate loop's body) is immediately preceded by
its own cmp, or by an ite whose own cmp precedes it.

| golden | conditional branches | without their own cmp |
|---|---|---|
| range50.s | 13 | 0 |
| range52.s | 11 | 0 |
| range54.s | 12 | 0 |
| range56.s | 24 | 0 |
| range57.s | 17 | 0 |

The live case is range54's break branch: `cmp r0, #0 / bne kL12` (the
`if (fb[m]) break`), emitted by emit_if's own `cmp r0, #0` (emit.c:3967)
before its branch. The loop head emits its own cmp (emit_loop, :3996), and
the comparison operators emit their own cmp/ite (emit_cc :2730,
emit_logic :2756, emit_norm01 :2719). Spot-check on the refusal pins:
range51/53/55/58 keep their guards (1-2 `bhs` each on the -O faces).
Runtime spot check: `check_kiln.py --pc range35` PASS (the trap pin: the
index-writing loop keeps its check and traps at 7).

## The final gate stack (what refused what, before and after)

Before phase 39 (the Task 1 probe on the committed code): argwalk's hot
loops 43/56 refused at eligible (nested in if arms and loops, straight=0);
range47/48/49 refused at alias-risk (the function-wide call scan); range41
and range42 refused at body-bad.

After phase 39 (Task 5 head, traced in the task sections above):

| candidate | verdict | gate |
|---|---|---|
| argwalk 33 | refused | head-shape (literal bound 250000) |
| argwalk 35 | refused | W1 (bound n from argc, no len fb capture) |
| argwalk 40 | refused | head-shape (literal bound 6) |
| argwalk 43 | ADMITTED | window, fn_borrow_risk, body grammar all pass; guard elides |
| argwalk 56 | ADMITTED | same; guard elides |
| range41 | ADMITTED | flipped in Task 5 (rule 37 handover); guard elides |
| range42 | refused | body-bad (NClear cell; NEq condition) |
| range43 | accepted | the straight acceptance pin |
| range44 | refused | body grammar (the wipe() NCall cell) |
| range45 | refused | latch |
| range46 | refused | W1 |
| range47/48/49 | accepted | flipped in Task 3 (call before li); guards elide |
| range50 | outer head-shape / inner accepted | the nested pin |
| range51 | refused | W3/W5 (the off-path clear fb) |
| range52 | elided | Task 3 (call before the window) |
| range53 | refused | quiet whitelist (call in the window) |
| range54 | elided | Task 4 (break-only if arm) |
| range55 | refused | body grammar (second statement in the break arm) |
| range56 | elided | Task 5 (the loop-43 mini shape) |
| range57 | elided | Task 5 (the loop-56 mini shape) |
| range58 | refused | wrong-counter index on the proved base |
| range59/60/61 | refused | W3/W5, W1, W4 (the window-law counterexamples) |
| range62/63 | refused | W4 (ancestor re-entry; fix round 2) |
| prelude fns | refused | head-shape or W1 |
| edit/rmk | refused | W1 |

No loop that phase 38 refused for a soundness reason is admitted: the
admissions are exactly the shapes the spec targets (nested, branched,
window-local calls, break arms, the widened grammar), and every refusal pin
keeps its guard by construction. The probe had no negative result: the GO
ruling held and Tasks 2-5 all landed.

## The fixtures and what they pin

- range41 (exit 4): the len38 elision pin, flipped from optk rule 37 in
  Task 5; -O face elides, plain/-Os unchanged.
- range42 (exit 1): refusal (NClear cell + NEq condition); guards kept.
- range43 (exit 2): the straight acceptance pin.
- range44 (exit 1): refusal (user call wipe() in the body).
- range45 (exit 2): refusal (no final latch).
- range46 (compile-only): refusal (W1, no `let L = len fb`).
- range47/48/49 (exit 133): acceptance pins, flipped in Task 3 (a user call
  before `let L = len fb`, clean window, clean body); -O faces elide.
- range50 (exit 2): the nested pin; outer loop refuses at head-shape,
  inner loop accepted.
- range51 (exit 1): refusal (W3/W5: the off-path `clear fb`).
- range52 (exit 2): acceptance (a user call before the window); -O elides.
- range53 (exit 2): refusal (a call in the window, on the path).
- range54 (exit 1): acceptance (break-only if arm over a proved read);
  both fb[m] sites elide.
- range55 (exit 1): refusal (a second statement in the break arm).
- range56 (exit 72): acceptance (the loop-43 mini shape: TNe + region-array
  reads); both fb[m] sites elide, tb/toff checks kept.
- range57 (exit 14): acceptance (the loop-56 mini shape: TOr + comparisons
  + arithmetic); the fb[j] guard elides.
- range58 (exit 2): refusal (an index on the proved base with the wrong
  counter); guards kept on all three faces.
- range59/60/61 (exit 1): the window-law soundness counterexamples
  (fix round 1): W5 absorption with the head after the join, li off-path,
  W4 with li in the outer loop.
- range62/63 (exit 1): the W4 ancestor re-entry counterexamples (fix round
  2): a middle-ancestor `clear fb` after the innermost loop.
- range35 (pre-existing): the runtime trap pin (an index-writing loop keeps
  its check and traps at 7); re-run PASS at this head.

All new fixtures carry `## opt: bless-plain` (the phase-33 contract: every
program with a kernel call has the shared kLsys helper, so -O and plain
bytes can never be equal).

## Golden attributions

Elided -O faces (0 `bhs`, range43's established shape): range41.s,
range43.s, range47.s, range48.s, range49.s, range50.s, range52.s,
range54.s, range56.s, range57.s. Refusal faces keep their guards on all
three faces (range42/44/45/46/51/53/55/58/59/60/61/62/63: the -O/-Os faces
carry `bhs`, the plain face the `cmp r0, r2 / blo.w / b.w dyntrap` pairs).
The argwalk -O face moved in Task 5 (loops 43/56 guards + relay tails
gone); the plain face is byte-identical.

## Timing tables

PC, `bench_kiln.py --pc --only argwalk` (best of 3 runs each):

| build | ms | size B |
|---|---|---|
| cc | 634 | 2318 |
| cc -O | 202 | 1192 |
| kiln | 690 | 5262 |
| kiln -O | 212 | 2644 |

Honesty gate ok (`ok: 1 twins, digests equal across all builds`); direct
qemu run of the -O build prints `check 758925`, time 212, exit 0. The kiln
-O face CHANGED in Task 5 (the payoff: loops 43/56 elided), so this is
elided-vs-pre-phase-39, not byte-identity: 212 ms against the 222-223 ms
band Tasks 1-4 recorded is -10 to -11 ms (-4.5 to -5%), and -1 ms against
Task 5's first run (213). qemu noise is real (Task 1's spread was +-1 ms),
so the gain is at the edge of one sigma but consistent in direction with
the elision (the -O image also shrank 28 B). A neutral result would be
reported as found; this one is a small win, stated as such.

Board, `bench_kiln.py --board --only argwalk` (one run each):

| build | ms |
|---|---|
| cc | 15150 |
| cc -O | 5720 |
| kiln | 16152 |
| kiln -O | 5587 |

Honesty gate ok (`ok: 1 twins, digests equal across all builds (board, one
run each)`). kiln -O / cc -O is 0.98x: the board is where the elision's
per-iteration saving shows (the header-length load, the compare, and the
trap branch gone per guard read), and 5587 ms sits below the phase-38
board one-run band (5699-5768 ms). One run, not a stable benchmark claim.

## Suite results (Task 6)

- `make`: exit 0, both faces (root/bin/kiln.bin rebuilt by the committed
  cc; the edited emit.c stays in the bootstrap subset).
- `make ref`: exit 0. `check_ref.py`: 38 identical, 0 different.
- `check_kiln.py --pc`: `ok: 516 case(s)`.
- `check_kiln.py --opt-asm`: `ok: 17 app(s), 202 golden(s), 49 opt case(s)`
  — zero FAIL (49 = baseline 36 + the 13 phase-39 optcases); app .s size
  unchanged (616585 -> 434634).
- `check_edit.py --pc`: `ok: 14 case(s)`.
- `check_toolchain.py --pc`: `ok: 12 toolchain cases, 7 error cases,
  symbols, archive, driver`. (`--selfhost` is board-only; the board leg
  below covers it.)
- Board leg 1, `bench_kiln.py --board --only argwalk`: table above,
  digests equal across all four builds.
- Board leg 2, `check_edit.py --board`: `ok: 16 case(s)`.
- Board leg 3, `check_toolchain.py --selfhost`: `ok: selfhost` — the board
  rebuilt cc, as, ld, ar, nm, objdump and kiln byte-identically (kiln2.bin
  392573 bytes == root/bin/kiln.bin), and the board-built cc2 passed
  test4..test12 and test15.

## What stayed refused, and why

`continue`, `else` arms, nested `if` in a break arm, calls and borrows on
the window path, `TPercent`/`TNot`/`TEq`/bitwise/unary in bodies, and
`KArrStruct`/`KConst` read bases all still refuse: the proof's soundness
argument (window law + flag-dead + single-counter-write) does not cover
them, and every such shape keeps its runtime guard. The known gaps the
controller tracks: rule 37's runtime-bound-form pin lost its dedicated
fixture when range41 flipped to len38 (its code is untouched; coverage now
rests on the app corpus); a guard-form read nested inside another read's
index (tb[fb[m]]) has no fixture; len38_win_stmt's index-store clause keeps
the inline predicate spelling (the read clause converged in Task 5); and
range52/53's fixtures lack trailing newlines (cosmetic).

## Fix round 3: nested initializers must run on every path

The final whole-branch review found two Critical `-O` miscompiles after the
earlier ready-to-merge verdict. That verdict is superseded.

- `/tmp/opencode/len38-nested-zero.kiln`: the `let L = len fb` was inside a
  nested `p` loop. On the second outer pass that loop had zero trips, `L` was
  stale after `clear fb`, and the optimized guard was gone. Before the fix,
  plain exited 1 with `kiln: index out of bounds: 0 (length 0)` while `-O`
  exited 130. After the fix, `-O` also exits 1 with that bounds trap.
- `/tmp/opencode/len38-nested-counter.kiln`: the `let m = 0` was inside a
  nested `q` loop and could be skipped with a stale counter. Before the fix,
  plain exited 1 with `kiln: index out of bounds: 1 (length 0)` while `-O`
  exited 0. After the fix, `-O` also exits 1 with that bounds trap.

The cause was that `len38_ev_onpath` checked only the `if` fork chain. It did
not check whether the initializer's innermost loop could be skipped. W1 and
W2 both used text order, and W4 could then skip the hazard range.

`len38_init_onpath` now requires both the existing fork-path check and an
initializer loop that is an ancestor of the candidate loop (or no loop).
W1 and W2 both use it. Ancestor re-entry is still judged by W4; a sibling
nested loop is refused instead of being treated as a capture or reset.

Permanent pins:

- `tests/kiln/optcases/range64.kiln`: the W1 runtime repro; the guard stays
  on plain, `-O`, and `-Os`.
- `tests/kiln/optcases/range65.kiln`: an isolated W2 pin with a valid outer
  `L` capture and a nested `m` init. It pins refusal even though this shape
  does not need a runtime trap. Its optimized assembly retains the bounds
  check. The original combined counter repro is also covered by the direct
  qemu check above.

Validation after the fix: `make` and `make check` passed (including
`check_ref`: 38 identical, 0 different, and the PC toolchain checks);
`check_kiln.py --pc` passed 516
cases; `check_kiln.py --opt-asm` passed 17 apps, 202 goldens, and 51 opt
cases; `check_edit.py --pc` passed 14 cases; `check_edit.py --board` passed
16 cases; `check_toolchain.py --selfhost` passed with kiln 392833 bytes
byte-identical to `root/bin/kiln.bin`. `range50`'s optimized golden is
unchanged. The direct optimized argwalk run still prints `check 758925`
(time 210 ms). An independent read-only review found no critical soundness
issue. It suggested two non-blocking coverage additions: a positive branched-
ancestor pin and a permanent W2-only runtime counterexample. The branch
remains unmerged and unpushed.

## Review fix round 4: direct optimizer safety

The direct optimizer harness (`tools/check_kiln_opt.py`,
`tests/kiln/optdirect/`) now covers the optimizer without going through the
source front end. Three confirmed findings are fixed:

- `@prom` parsing now requires digits, a separator, one flag letter, and the
  end of the line. Malformed lines stay as `L_UNK` text instead of being
  recorded and dropped; a forged flag can no longer authorize a slot.
- The promote call closure runs until a complete pass makes no change, not
  until 32 rounds. The 40-window chain therefore propagates the `r4` hazard
  to every caller.
- Dead-trap deletion asks `fdead` after the dead branch. If a later conditional
  branch still needs the compare's flags, the site and its tail stay intact.

All 60 optimizer allocations now use the driver's fatal `domalloc` helper, so
an allocation failure reports `kiln: out of memory` and exits 1 instead of
writing through a null pointer or emitting partial output. The direct suite
also injects that failure and checks the diagnostic. The optimized-assembly
leg now runs every optcase with an explicit `## exit` or `## expect` pin on
plain, `-O`, and `-Os`; `range66` is the W2-only runtime counterexample and
`range67` pins the branched-ancestor trap on every face.

Checks completed in this round: `make`, `make check`,
`check_kiln.py --pc` (520 cases), `--opt-asm` (17 apps, 202 goldens, 53 opt
cases), `--asan` (8 fixtures), `check_kiln_faults.py` (5 checks), and the
4 direct optimizer checks. The branch remains unmerged and unpushed.

Boundary note: the trailing-backslash report was not confirmed as a current
source-reachable bug. The related scanner paths remain latent or false-positive
review findings; no production change was made for that report.

## Review fix round 5: matcher and writeback hardening

The last read-only reviews found more optimizer issues. Each got a red direct
or source regression before the fix:

- `tidy_dw`, `range_pass`, and `loop_body_safe` now share
  `range_word_writeback`. It refuses both `!` writeback and a post-index comma
  after `]`, including whitespace and C-style block comments. The comment-form
  straight-line case runs on `-O` and `-Os`; two loop cases keep their guards.
  These shapes are direct-capture findings: the current `.kiln` emitter does
  not emit them.
- `fin_stub` now accepts only the emitter's exact stack dance and two ordered
  `movs` argument lines, with instruction kinds and one live window. Extra
  instructions, reversed or extra arguments, and data-section lookalikes stay
  unchanged. `fin_narrow` now removes `.w` only from real branch mnemonics, not
  from `bl.w`.
- `internal_name` reserves `kLsys`. This one is source-reachable: a defined or
  extern function with that name could bind to the optimizer's helper. The
  `err_ksys_def` and `err_ksys_extern` cases pin the refusal on `-O` and `-Os`.

The multi-register `pop` observation remains latent: the review found no
semantic repro, and the body/setup paths already reject the relevant shapes.
No production change was made for it.

Final checks on this source: `make`, `make check`, `check_kiln.py --pc`
(522 cases), `--opt-asm` (17 apps, 202 goldens, 53 opt cases), `--asan`
(8 fixtures), `--bump27` (14 fixtures), `check_kiln_opt.py` (7 direct groups),
and `check_kiln_faults.py` (5 checks) all pass. `check_toolchain.py --selfhost`
also passes: all seven tools are byte-identical, `kiln` is 431176 bytes, and
the board-built test4 through test12 and test15 pass. The branch remains
unmerged and unpushed.
