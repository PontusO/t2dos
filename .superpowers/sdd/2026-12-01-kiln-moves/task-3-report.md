# Task 3 report: Branches, loops and the rebind region rule

Commit: `9126219 kiln: branch joins, loop rules, the rebind region rule` (on `kiln-p1`, base `fe91583`).

## What was implemented

All in `src/kiln/check.c` (no emit changes — moves are check-pass; verified: every existing golden byte-unchanged):

### Branch snapshot + union join
- `int mvsp; int mvsnap[1024]; int mvnlev[16];` — flat 16-level x 64-entry snapshot
  stack of `mvstate` (cc-subset: no multi-dim arrays, plain copy loops), plus
  scratch `mvsave[64]`/`mvlsave[64]` for the then-arm's end state and its move lines.
- `chk_if(nd)`: condition is checked against the entry state first (as before);
  `mv_push()` snapshots; the then-arm is checked, `mv_stash()` saves its end
  state + lines, `mv_pop()` restores the entry state (restored LIVE entries get
  their line reset to 0, so the then arm's moves cannot be cited by the
  else side); the else-arm is checked; the join is the UNION:
  `mvstate[i] = thenMoved || elseMoved`, absent else = the restored entry state
  on the skip path. A joined entry cites the FIRST arm that moved (the smaller
  line number — verified by scratch: both arms move `p`, the error cites the
  then-arm's line 8).
- Exiting arms contribute nothing: `arm_exits()` — the top-level list ENDS in
  `return`/`break`/`continue`, or ends in an `if`/`if`-`else` whose arms all
  recursively exit (an `if` without else never exits: the skip path reaches the
  join). Anything else — a mid-arm `return` followed by statements included —
  conservatively CONTRIBUTES; the conservatism is commented in the code and in
  the NOTES line.
- Arms are checked with `chk_top = 0; chk_ifn += 1` (restored after), so an
  arm's re-own never clears a loop's `mvbody`.
- Snapshot stack full (16 nested ifs): falls back to the linear walk — over-
  poisons, never under-reports (commented).

### Loop rule
- Body+condition checked once against the entry state. `mv_move` sets
  `mvbody[i]` whenever `chk_loop` (single source: the flag is raised exactly
  where moves fire). `mv_bind` clears `mvbody[i]` (and is LIVE) only when
  `chk_top && !chk_ifn` — re-owns at the loop body's TOP statement level.
- `chk_top` is 1 only for the outermost loop entered outside any if-arm
  (nested loops and loops inside arms check with `chk_top = 0` — conservative,
  commented); nested regions keep it true; `check_program` resets all walk
  flags per function.
- At loop exit: `mvbody[i]` implies MOVED (line fallback `nd->line` when a move
  inside an arm was followed by an arm-level rebind that reset the line).
- `mvbody` epoch: only the outermost loop zeroes it — an inner move poisons at
  the inner exit too (sound; the spec's "a body move invalidates wherever it
  sits").

### Break-stickiness (beyond the letter of the ruling — see Concerns)
Edge-probing found a soundness hole in the pinned rule: `while c { if c {
take(p); break; } p = Point {...} in r; } putchar(p.x)` — the top-level re-own
clears `mvbody`, but the break exits WHILE SKIPPING the re-own: the literal
rule (and the spec's "same rule" sentence) accepts a real double-pass. Fixed
with a sticky, per-loop escape set `mvesc[64]` (saved/restored around nested
loops via `mvsc[64]`): a `break` inside a loop marks every currently-MOVED
entry; the exit rule poisons on `mvbody[i] || mvesc[i]`; a top-level re-own
clears `mvbody` but NOT `mvesc` (the re-own the break skips is exactly the one
that clears `mvbody`). Scoped per loop so a nested loop's break (which lands
in the OUTER body, where a later outer re-own does cover it) does not leak —
scratch-verified: the false-positive variant compiles. `continue` deliberately
keeps the spec's plain rule (no sticky): its rescuable patterns (moved-at-
continue, re-owned on a later pass) are only provable with dataflow we refuse
to compute, and the controller's ruling did not ask for it. Noted in NOTES
and below as a known conservative gap in the OTHER direction.

### Rebind region rule
- `rebind_region(nd, target, src)`: compound assignment is legal only when the
  statement's `regchkn` equals the target's `mvdep`; a bare-name RHS must have
  the same. Message: `'<name>' does not live long enough: rebind it in its own
  region` (substring `live long enough`); target violation cites the target,
  RHS violation cites the source. Wired into both NAssign compound arms
  (fresh-literal and bare-name), before the move/bind so Task 2's sites stay
  the single source of the state change. Untracked names (table full) skip, as
  every other move rule. Params (dep 0) rebind at the body top (regchkn 0) —
  verified legal end to end (`fn give(p Point, q Point) { p = q; ... }` runs).
- `mvdep` (booked in Tasks 1-2) is now READ, closing the nested-region
  dangling window; the stale "Task 3 will widen both callers" comment at
  `lit_in_region` was updated to describe what landed.

## TDD

RED (before implementation):

```
$ python3 tools/check_kiln.py --pc branchok loopreown err_movebranch err_loopmove err_rebinddeep
FAIL branchok (compile)  ... use of 'q' after it was moved (moved at line 17)   <- exit-arm poison, as brief predicted
FAIL err_rebinddeep (compile)  expected nonzero/'live long enough', got exit 0  <- the dangling window, as booked
PASS err_loopmove / PASS err_movebranch / PASS loopreown
FAIL: 5 of 5 case(s)  (first run had all 5 fail: conditions need parens — parser takes `if (c)`, not `if c`)
```

Honest note: the brief predicted loopreown FAIL; the linear walk happens to
accept it (move then top-level rebind is exactly what it does). It is kept as
the precision pin for the new loop rule (a naive body-move-poisons rule without
the top-level re-own escape breaks it). err_movebranch/err_loopmove likewise
pass before and after — they pin that the union/loop rules keep firing.

GREEN (after implementation):

```
$ python3 tools/check_kiln.py --pc branchok loopreown err_movebranch err_loopmove err_rebinddeep
PASS branchok / PASS err_loopmove / PASS err_movebranch / PASS err_rebinddeep / PASS loopreown
ok: 5 case(s)

$ python3 tools/check_kiln.py --pc
ok: 61 case(s)
```

Error-case messages (fail BOTH `kiln` and `kiln -S`, no output written — runner-checked),
one message per mistake:

```
err_movebranch.kiln:13: use of 'p' after it was moved (moved at line 12)
err_loopmove.kiln:13:  use of 'p' after it was moved (moved at line 12)
err_rebinddeep.kiln:10: 'p' does not live long enough: rebind it in its own region
```

## Additional verified edges (scratch, not committed)

- break after move + later top-level re-own → poisoned (the hole closed); the
  nested-loop variant (inner break, outer re-own after inner loop) → accepted.
- Both-arms-exit (`if {if {take;return} else {return}} else {return}`) →
  following code checked live (recursive `arm_exits`).
- Union cites the then-arm's (smaller) line when both arms move.
- Re-own after a body-`if`-arm move at body top level → LIVE (the spec's own
  `while c { take(p); p = clone q in r; }` shape, if-arm variant).
- Rebind crossings: outer-target/inner-literal → cites target; same-region
  target + shallower bare source → cites source; param rebind at body top and
  same-region bare rebind (`a = b`, `p = q` param) → legal, run under qemu
  with expected output.

## Files

- `src/kiln/check.c` — all logic above (+221/-14).
- `tests/kiln/{branchok,loopreown,err_movebranch,err_loopmove,err_rebinddeep}.kiln` — the brief's five cases (parenthesized to the parser's `if (c)` syntax).
- `tests/kiln/golden/{branchok,loopreown}.s` — blessed; ALL existing goldens byte-unchanged (git status confirms).
- `docs/NOTES-kiln.md` — "Phase 3 Task 3 rulings" line (union join, exit-arm conservatism, loop top-level re-own, break-sticky + continue gap, rebind region rule).
- `.superpowers/sdd/2026-12-01-kiln-moves/progress.md` — ledger line.

## Gates

- `make` (committed `src/compiler/cc` builds `root/bin/kiln.bin`) = bootstrap proof: clean.
- `root/bin/kiln.bin` double build: byte-identical (`cmp` after rebuild).
- Full `check_kiln.py --pc`: `ok: 61 case(s)` (phase-2 positives unaffected;
  `err_useafter` etc. keep firing).
- `make check`: green (asm/objdump corpora, check_ref "different: 0", link
  tests, toolchain --pc, tz).
- Board: OFF-LIMITS, not touched.

## Self-review

- Every brief bullet implemented; pinned strings exact (`use of '...' after it
  was moved` untouched; new `'%s' does not live long enough: rebind it in its
  own region`); `moved`/`live long enough` substrings as specified.
- No `clone` built (Task 4). No emission changes. Conservatism commented in
  code (arm_exits, loop rule) and NOTES.
- cc-subset held: no multi-dim arrays, no static, one pointer per line, no
  ternaries in new code, `make` is the proof.
- Honest RED noted above (loopreown/err_movebranch/err_loopmove were already
  passing under the linear walk; branchok + err_rebinddeep were the true REDs).

## Concerns

1. **Break-stickiness** goes beyond the controller ruling's letter (mvbody +
   top-level clear only) to close a demonstrated soundness hole (break skips
   the clearing re-own). Scoped per loop to avoid false positives; comment +
   NOTES document it. If the controller prefers the literal rule, `mvesc` is
   self-contained (NBreak mark + the NWhile zero/save/restore/poison lines).
2. **continue gap (known, deliberate)**: `while c { if c>1 { take(p); continue;
   } p = re-own; }` stays LIVE (the literal rule) though the continue path
   exits-after-move is reachable with dataflow-dependent conditions. Sticky-
   continue would be sound but false-positives provably-safe loops; left as
   the spec's plain rule, flagged for the controller.
3. Loop-move cites `nd->line` for a move-then-arm-rebind-then-poison (line 0
   would look broken); honest approximation, commented.
4. Names bound INSIDE an if-arm keep entries in the table after the join (mvn
   is not snapped); their union is arms-only by construction (`mvsave` zeroing
   past entry-mvn). Not a new semantic (the linear walk poisoned them harder).
5. Early probe scare: `a = b` / 2-arg compound calls looked runtime-broken at
   HEAD — false alarm from running outside the `host_linux -r root` path
   mapping; they work end to end.

---

# Fix report (review round 1)

Commit (on top of 9126219): `kiln: escape marks ride a stack, move lines survive joins, continue marks too`.

## What changed (src/kiln/check.c)

1. **Important #1 - mvesc save area is now a stack.** `int mvsc[64]` (single
   slot) replaced by `int mvesave[1024]; int mvessp;` - flat 16 levels x 64
   like mvsnap, cc-subset copy loops. NWhile pushes its `mvesc` scope on entry
   and pops at exit (after the poison loop reads this loop's marks); the
   `mvessp >= 16` fallback shares the enclosing scope (over-poisons, never
   misses). `check_program` resets `mvessp` per function.
2. **Important #2 - mvline snapshots with mvstate.** `mv_push` copies `mvline`
   into a parallel flat stack `mvlsnap[1024]`; `mv_pop` restores the line
   first and zeroes only the LIVE entries - an entry MOVED before the `if`
   keeps its move line through an arm's re-own and the join's skip path, so
   the use cites the real line, never 0, and the join's min-of-arms line rule
   can no longer be outvoted by a clobbered 0.
3. **Controller ruling - continue marks like break.** The sticky `mvesc` mark
   at `NBreak`/`NCont` now fires for both (the mark stays inside the innermost
   loop's scope, which a continue never leaves). Rationale recorded in the
   ledger and the amended NOTES line.

NOTES-kiln.md: Task 3 rulings line amended (both marks + stack + move-line
snapshot). Ledger: fix-round line appended.

## Covering tests (all committed, all true RED -> GREEN)

| case | pins | RED (before fix) |
|---|---|---|
| `err_breakdeep.kiln` | break-stickiness through 3 nested loops (the review's repro shape) | compiles (exit 0) - outer escape mark lost |
| `err_contmove.kiln` | continue-stickiness (mirror shape) | compiles (exit 0) - no continue mark |
| `err_moveline.kiln` | joined move cites the real line | `## error: moved at line 7` vs actual `(moved at line 0)` |

`## error:` matching in tools/check_kiln.py is a plain substring of full
stderr (verified: it includes the `NAME:LINE: msg` prefix and the cite), so
the line-number cite is honestly pinnable and pinned.

## Commands and output

```
$ python3 tools/check_kiln.py --pc err_breakdeep err_contmove err_moveline   # before fix
FAIL err_breakdeep (compile)  expected nonzero/'moved', got exit 0
FAIL err_contmove  (compile)  expected nonzero/'moved', got exit 0
FAIL err_moveline  (stderr)   expected 'moved at line 7', got "...(moved at line 0)"
FAIL: 3 of 3 case(s)

$ make && python3 tools/check_kiln.py --pc err_breakdeep err_contmove err_moveline
PASS err_breakdeep / PASS err_contmove / PASS err_moveline
ok: 3 case(s)

$ ./build/host/kiln -S -o /tmp/x.s tests/kiln/err_moveline.kiln
tests/kiln/err_moveline.kiln:9: use of 'p' after it was moved (moved at line 7)

$ python3 tools/check_kiln.py --pc
ok: 64 case(s)                      # goldens: none touched (all three new cases are error cases)

$ cp root/bin/kiln.bin /tmp/k3 && touch src/kiln/check.c && make root/bin/kiln.bin && cmp /tmp/k3 root/bin/kiln.bin
double build identical

$ make check
... identical: 38 ... different: 0 ... ok: 12 toolchain cases ... ok
```

Edge re-check after the fixes: inner-break + outer re-own (`while c1 { while
c2 { take(p); break; } p = own; }`) still compiles - no false positive from
the stack; continue with the name LIVE at the continue point marks nothing;
full suite covers the phase-2 pins.
