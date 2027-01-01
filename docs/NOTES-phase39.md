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