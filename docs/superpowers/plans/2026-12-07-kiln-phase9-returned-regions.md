# Kiln phase 9: returned regions — implementation plan

**Spec:** `docs/superpowers/specs/2026-12-07-kiln-phase9-returned-regions-design.md` (binding — read it first).

**Goal:** `-> Buf` parses and means "the fn builds a Buf in the caller's region": the return skips the DCUR rewind, the header triple copies into a caller-bumped zero-filled destination riding the phase-8 sret plumbing, `return <name>;` moves (poisons) the source, and the bound Buf behaves exactly like a literal-bound one. No new runtime words, no builtins. `edit.kiln` port untouched (`editk.bin 227f09f8` stays).

**Architecture:** widen the phase-8 RET* keys from `RETStruct` to `RETStruct || RETBuf` at the three plumbing sites (frame +1 word, param `extra = 4`, sret-bind destination bump — 12 bytes for Buf), add the RETBuf arms to parse/check, and make exactly one emit decision new: `emit_unwind` is skipped at a RETBuf fn's NRet.

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c`, `tests/edit/**`, pre-existing `tests/kiln/golden/*.s` and `prelude.kiln`. Goldens do NOT move (phase-8 law; a pin that forces a move = wider-than-spec path: STOP and report).
- cc-subset C in `src/kiln` (no switch/static/goto/do-while/float; top-of-fn declarations) — the board cc must build it.
- Byte identity: `check_ref` 38/0; every pre-existing program emits unchanged (`Llocaln`/frame/param offsets key on the return kind — no old fn returns a Buf).
- Error wording from the spec verbatim where quoted; one mistake speaks once; whole-fn laws ride the `nerr == nb` suppression pattern.
- Gates per commit: `make` + `python3 tools/check_kiln.py --pc` + `python3 tools/check_edit.py --pc`; close-out adds `check_sh.py --pc`, `check_ref.py`, `make check`, san, soup (FRESH seed), board legs (`--selfhost`, `check_edit.py --board` — standing go-ahead; port `/dev/ttyACM2`).
- Commits from the worktree: `kiln: Task N (phase 9) - <summary>`.

## Review Focus (every task reviewer)

The no-rewind return: prove by executed pins that (a) a returned region-borne block SURVIVES the callee's would-be unwind and dies (with the name) exactly when the caller's region closes; (b) the leak model is what the spec says — loops inside a RETBuf fn close their own regions on fallthrough, and a caller-side close after a factory loop returns the space (bump-and-fit pin like the existing reuse ones); (c) the fallen-off path hands the null Buf `{0,0,0}` and reads through it TRAP (executed, honest rc recorded); (d) poison-at-return cites the return line, and the moved source cannot reach the caller under any name. Header-shape: every downstream Buf surface (fit tail, push, index, len, reserve, borrow, clone, owned-param move) reads the returned value through its slot — pin a program that touches ALL of them on one returned Buf.

---

### Task 1: Law — parse RETBuf + the checker family

**Files:** `src/kiln/parse.c` (`-> Buf` accepted: RETBuf kind, `main -> Buf` refused, `-> &buf` still refused), `src/kiln/kiln.h` (RETBuf kind), `src/kiln/check.c` (NRet law for RETBuf: named owned-Buf move + `mv_move` poison [KBuf locals and KBufOwn params only, EXPLICIT isstatic guard first - mv_move no-ops silently for statics; borrows/statics/arrays/scalars/structs refuse with the spec wordings; canonical spelling is the lowercase type word `-> buf`], literal-string return accepted, `return f();` forward, whole-fn witness "this fn returns a Buf - return one" with the suppression pattern; bind-first: `sret_call`/`bind_first` keys widened to RETBuf calls, rebind-of-call refused), tests (refuse-cases for every message + the `-> buf` accept flip of the phase-8 placeholder case).
**Interfaces:** Produces `Fn.ret == RETBuf` + all check-time laws; emit untouched (Task 2) — until then every RETBuf program is refused or unpinned by the "emit" TODO? NO: land the CHECKER with the EMIT stub that refuses at codegen (`internal: RETBuf emit lands next task`) so nothing silently compiles wrong.
Steps: refuse-cases first; parse; checker; flip the placeholder case; commit.

### Task 2: Mechanism — sret plumbing widened + the no-rewind return

**Files:** `src/kiln/parse.c` (frame +1 word key `RETStruct || RETBuf`), `src/kiln/emit.c` (param `extra`, `emit_sret_bind` bump size 12 for RETBuf, prologue park; `emit_ret_value` RETBuf arms — named: park dest, 3-word header copy from the source slot, SKIP `emit_unwind`; literal: build the standard Buf at the return point then copy the header to the dest (no rewind either); forward: phase-8 forward shape), `emit_stmt` NRet (skip unwind only for RETBuf), tests: the consumption pins (all-header-surface program; grown-Buf return; null-Buf fallen-off pin with the executed trap rc; leak-model close-and-reuse pin; poison pins), `tests/sh` end-to-end programs.
**Interfaces:** Produces the full feature; goldens additions-only.
Steps: pins first (they fail at the emit stub), then the plumbing, run the goldens UNCHANGED, commit.

### Task 3: Close-out — gates, records, board legs, dogfood check

Full gate set incl. san + soup (FRESH seed — check the burned list first), goldens audit vs plan head, `editk.bin` identity (dogfood: expected no-op — record "port unchanged"; do NOT invent a use), spec corrections if any sentence was falsified (inline-marked, phase style), HANDOVER `0s.`-above-new entry (`0u.`), NOTES-kiln Phase-9 block, ledger, board legs one at a time, board-legs record. Commit/push per the standing rules; integration menu at the end.
