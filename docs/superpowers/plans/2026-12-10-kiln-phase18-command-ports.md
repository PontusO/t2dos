# Kiln phase 18 plan — command ports wave 1: the H1 close, the harness, ten byte-identical tools

Spec: `docs/superpowers/specs/2026-12-10-kiln-phase18-command-ports-design.md`
(`9748363` + amendment `88099f1`). Branch `kiln-18` cut from main at `88099f1`.
Recon `/tmp/opencode/sdd-kiln-18-recon/REPORT.md`; builder-check
`/tmp/opencode/sdd-kiln-18-bc/` — verified sim at `simH1/` (the H1 condition hunk),
harness PROTOTYPE at `check_ports.py` (24/24 green), contracts at its REPORT.md Q4,
calibration vehicles `../sdd-kiln-18-recon/p/echok.kiln` `p/wck.kiln` (byte-green),
`wckz.kiln` (wck + inline argz, 12/12).

Baselines: suite 485 (196↔196); sh 9; edit-pc 14; check_ref 38/0; `.bss` EXACTLY 69880;
`editk.bin` `227f09f8…` 37865 B UNCHANGED (the H1 fix must not move it); `kiln.bin`
`1088b21b…` 272143 B — the H1 close moves it (+180 B measured): NEW hash is a close-out
receipt, `--selfhost` re-baselines; soup burned through 20261223 → fresh seed >=
20261224; `emit.c` diff vs `03eeee7` EMPTY; `check.c` literal multiset 290=290 BOTH
directions (comment-quote trap: no `"` in new comments); rootfs headroom 932,350 B
(re-measure at close-out; +10 bins ≈ 60-90 KB).

## Task 1 — the H1 close, the H2 pin, the harness, echo+wc ride (one commit)

1. `check.c`: the amendment's condition VERBATIM on the `:1391` family (predicate
   `p->kind==KBuf && !p->ismut && a2->sym && a2->sym->kind==KBuf && a2->sym->isstatic`
   OR'd into the bare-form refusal condition; comment quote-free, names the mechanism:
   a bare STATIC Buf pushes word 0 (data) where `&fb` pushes the header). NO other
   checker change. gcc + committed `cc` both build it.
2. Two pins ride `check_kiln`: `h1_static_buf_borrow_l.kiln` — the crash shape (static
   `buf`, `fn say(&s)`, bare call) now refuses: `## once: this parameter borrows`,
   comment cites the law + the parent behavior (COMPILED and SEGFAULTED rc 139);
   `h2_arg_nul_l.kiln` — the HAZARD pinned as law: `## args:` long-path then a shorter
   EXISTING path (fixture via `## mkdir:`), bare `arg` both, `stat` answer quoted
   (`-1` for the existing file), rc 0, comment cites the per-port `argz` rule and says
   plainly WHY the broken behavior is pinned (fillstrlit pattern).
3. Harness `tools/check_ports.py` — fold the PROTOTYPE into house style (docstring
   prints its flags; `--pc` now, `--board` flag accepted and reported unsupported until
   the close-out phase-leg work lands it). Format and decisions per the builder REPORT's
   Q3 list: cases under `tests/ports/` (name, argv, optional stdin, fixture files),
   FRESH fixture copy per leg, legs = C `root/bin/X.bin` (golden GENERATOR) and
   `root/bin/Xk.bin`, compare stdout BYTES + stderr BYTES + rc, loud fail on rc>=128;
   goldens COMMITTED under `tests/ports/golden/` (bless = run C leg; hand-writing one is
   a law-1 violation); masks ONLY where a field varies run-to-run — wave 1 ships exactly
   one (`free`); the fight-list is CASED not fixed: `cat` stops at first missing file,
   `grep` rc 2 on usage beats found, `cmp` differ line has no prefix, `write` EOF `.`
   rule, `wc` failed-file width rule — each gets a case pinning the C behavior verbatim.
4. Ports `src/kiln/apps/echok.kiln` `src/kiln/apps/wck.kiln` (from the calibration
   vehicles; wck gains the inline `argz` per `wckz`), Makefile rules `root/bin/echok.bin`
   `root/bin/wck.bin` riding the `editk` pattern, and their cases (~12 each from the
   prototype: no-args, usage, options, missing file, multi-file, stdin where relevant,
   the `wc` width-from-total and total-with-failed-file shapes).
5. Gates: `make`; suite `ok: 487` zero FAIL; bless audit (goldens: only NEW files, zero
   `M`); parity 196↔196; `check_ports --pc` green with case count stated; sh 9; edit-pc
   14; `editk.bin` byte-identical; `.bss` 69880; literals 290=290 both directions;
   `emit.c` 0; parent A/B: h1 pin COMPILES AT PARENT and the binary DIES rc 139 (this is
   the A/B — record the crash line), h2 pin identical both sides, echo/wc ports byte-
   green on all cases; `check_ref` 38/0; cc-bootstrap rc 0.
6. Commit (repo voice), push `kiln-18`.

## Task 2 — ports `cat head tail cmp write` (one commit)

Each: read the C source AND the builder REPORT Q4 contract; port to `src/kiln/apps/Xk.kiln`
(inline `argz` where argv reaches a path door); cases pin every contract sentence and rc
class (the `cmp` three-way rc, `cat` first-failure stop, `write`'s EOF rule etc. per the
fight-list); Makefile rules; goldens blessed from C; every gate re-run (suite, ports,
edit-pc, `.bss`, literals, emit, `check_ref`, parent A/B: ports pass BOTH sides by
construction — they are new files; the A/B here is the HARNESS failing at a missing
`Xk.bin` gracefully, and each port green on its first run is stated with counts).
No checker change is allowed in this task (law: the ports absorb awkwardness in kiln);
if a tool proves inexpressible, STOP with the refusal quoted, do not bend the contract.

## Task 3 — ports `hexdump grep cp` + the `free` masked case (one commit)

As Task 2. `hexdump` is the formatting stressor (digit tables, widths — the gap-table
row); `grep` the matching stressor (kiln substring matcher per recon's proven snippet);
`cp` the buffer/loop stressor; `free` rides the ONE mask (state the mask + reason in the
case file). The gap table `docs/kiln-ports.md` is WRITTEN here: per tool, what kiln
lacked, what the port paid (lines over C, hand-rolled helper), so wave 2's ABI list
grows from fact.

## Task 4 — close-out (one commit, NO board)

Full battery from clean (`make clean && make`, `make host`, `make check`, `make ref` +
check_ref 38/0; suite, ports, sh, edit-pc); san pass (house shape, both suites);
soup FRESH seed >= 20261224 (STATE it); bless+audit re-run (zero `M`); receipts:
`size` (`.bss` 69880), `editk.bin` hash UNCHANGED, `kiln.bin` NEW hash + cc-determinism
`cmp`, rootfs du + headroom before/after the ten bins; records: NOTES Phase-18 block
(the law as built — H1 static-only scope + the slot-word mechanism, argz per-port + the
needsargs landmine (naming `arg` anywhere taxes the unit), the blessed-from-C golden
law, the fight-list; the ledger — recon's two hazards, the builder's narrower H1 + the
191-golden cliff, review findings; DEFERRED — wave 2 the seven fs names, wave 3 the
clock names, H1's codegen alternative (make bare STATIC work: a feature), arg
termination (REJECTED with reasons), source-sharing between programs (the gap the inline
argz repeats), plus everything carried); HANDOVER `0ad.` above `0ac.` (state, gates,
hashes incl. the NEW selfhost baseline, newcomer clauses: goldens blessed from C only,
argz per port, the pinned hazards stay pinned). Board legs NOT run here — controller
runs `--selfhost` (re-baselines to the receipt) and `check_edit.py --board`, plus a
`check_ports --board` smoke if the harness's board leg landed; one at a time. Commit,
push.
