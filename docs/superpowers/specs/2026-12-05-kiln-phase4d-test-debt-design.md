# Kiln phase 4d — test-debt closeout (design)

Owner-approved 2026-12-05 (short design, presented and accepted in conversation).

## Intent and why

The kiln phase series ended 4c with "4d owns nothing mandatory" (HANDOVER `0o`). What
it did leave is a short list of *documented but untested* behavior — legs that were
code-traced equal, guards everyone agreed to but never landed. The owner wants the
books balanced before any new build ("close out 1 before proceeding with anything
new"), so a future phase starts from tested truth rather than prose. Scope was
offered three ways; the owner picked the full items 1-3 including the `--selfhost`
re-run it costs.

## Goals

1. **`^R`'s `(exit N)` leg + basic-on-board `^R`** — one corpus change closes both
   4b1 deferrals. `tests/edit/rmbasexit.txt` exists (keys `^R q ^X`, sibling data
   `FOO BAR`), but is `## board-only:` with no golden, so the PC leg never runs:
   the leg is "unreached by a test". Recon measured the PC basic in FILE mode
   exiting rc 1 on exactly that input (`PATH:1: Syntax error` from
   `run_program()` returning `nerr != 0`, `src/basic/main.c:183`), and both sides
   accept numberless programs (same `src/basic`; `pcsys.c` is a shim). Un-mark the
   case, bless the C golden at PC, and the board sweep then compares BOTH board
   legs against the blessed golden — strictly stronger than today's board-only
   dual-leg equality. The case's comment block (which announces "there is no
   golden") is updated to describe the shipped reality; edit.kiln's runbas comment
   ("no script covers it", :448-470 area) likewise.
2. **`gen_bytes` width guard** — `tools/check_edit.py`: `## gen: lines <count>
   <width>` with `width < 10` is a parse-time `SystemExit` naming the constraint
   (the `'%08d '` prefix is already 9 chars + newline; smaller widths silently
   emit over-width lines). House voice of the existing `## gen:` refusals
   (`:200-202` area).
3. **`reserve` absurd-n guard** — `emit_reserve` (`src/kiln/emit.c`): today a huge
   `n` makes `subs r1, r1, r0` wrap and the unsigned `bhs` fit-check accepts the
   wrapped cursor. Add `blo.w` to the shared OOM label immediately after the `subs`
   (the subtraction's borrow *is* the absurd-n condition; the instructions before
   the old compare do not touch flags — recon-verified). One `blo` costs every
   reserve user 4 bytes; acceptable.

## Non-goals

- clip-accumulation past `RUNTIME_ROOM` (the port's known boundary vs C where C
  keeps going) — a sizing DESIGN item, ruled out of this phase; stays documented
  in NOTES `## 4c bigfile`.
- No new language surface, no size optimizations, no kernel/cc/compiler (cc!) edits.
- No re-marking churn: `bigfile`/`nawsresize` stay board-only as designed.

## Anti-goals

- A moving EXISTING edit golden (streams are the definition of done; only NEW
  goldens may appear). `rmbasexit` gets its first golden — a new file, allowed —
  but if blessing it requires any other golden to move, the mechanism is wrong.
- Silent acceptance of absurd `n` in exchange for the guard: the guard must land on
  the SAME shared OOM trap the cursors-meet path uses, not a new mechanism.
- Prose that outlives its measurement: every claim this phase touches (case
  comments, HANDOVER) must match what the suites now prove.

## Constraints (inherited, binding)

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c` (oracle),
  existing `tests/edit/golden/**` (rmbasexit's golden is NEW, all others untouchable).
- Goldens discipline: `reserve.s` + `reservenoop.s` move legitimately (guard adds
  one instruction); NO other `tests/kiln/golden` file moves.
- `--selfhost` SEVEN IDENTICAL must re-run at the phase head (emit.c changes — the
  rule 4c made binding).
- Bench: one serial port, never kill a screen, hub recovery ONLY
  `uhubctl -l 3-1.4 -p 4 -a cycle -d 3`, telnetd 2323/sesame at 192.168.1.150.
- Bootstrap: `emit.c` stays in the committed cc's subset (plain `make` proves).
- No push or merge without the owner's word. Worktree
  `.../worktree/59c0f9/kiln-4d`, branch `kiln-4d` from main `478ee02`.

## Approach (chosen — the alternatives and why they don't fit)

- **exit-N coverage:** ADD a new case file instead of un-marking `rmbasexit`?
  Rejected: duplicates an existing case's exact shape and leaves the stale
  board-only mark and its now-false comment in place. Keep one case, make it real.
- **`gen` guard at generate-time** (in `gen_bytes`)? Rejected: config errors die at
  parse in this file's idiom (all other `## gen:` refusals do), and parse-time
  refuses before any staging.
- **`reserve` guard as an explicit `cmp` against remaining room?** Rejected: the
  borrow flag is exactly that comparison for free, and a second compare invites
  flag-clobbering bugs; recon verified flag liveness to the branch point.
- **Pin `reserve`'s trap by stdout/rc case only:** stderr is fd 2 and check_kiln
  pins stdout (`## expect:`) + rc (`## exit:`) only — a committed run case with
  `## exit: 1` + empty expect pins the behavior; the message bytes are pinned as a
  throwaway qemu probe quoted into the commit body (Tasks 2-3 precedent).

## What is left to the builder

Exact wording of the two new SystemExit/error messages (house voice), the new case
name/`## expect:` shape, whether the rmbasexit PC-blessing needs the run-dir name
normalized (it must not — if the blessed stream differs from the board's by
environment, that is a FINDING: re-mark the case, record the measurement, stop).

## Gates (phase head)

`check_edit.py --pc` → 14 PASS + 2 SKIP (rmbasexit joins the PC set; 13+1) ·
`check_kiln.py --pc` → 122 (new reserve-trap run case) · `make check` rc 0 ·
`check_ref.py` `different: 0` · `san_kiln.sh` 0 hits (it re-derives the case count) ·
`soup_kiln.py` fresh seed 0 hits · `check_make.py --pc` · **`--selfhost` seven
IDENTICAL** · `check_edit.py --board` FULL **twice** (editk.bin changes → double
sweep per 4c ruling) with rmbasexit golden-equal both legs · goldens: existing
edit goldens + all non-allowed kiln goldens unmoved (`git diff 478ee02..HEAD`).
