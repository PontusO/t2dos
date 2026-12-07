# Kiln phase 10: owning fields — implementation plan

**Spec:** `docs/superpowers/specs/2026-12-07-kiln-phase10-owning-fields-design.md` (binding — read it first; it carries the builder-check corrections like phase 9's did).

**Goal:** `struct Line { int n; buf b; }` parses; the Buf field is the header-address word (size 4, kind KBuf); the struct moves and the field rides (whole-name moves/returns unchanged, poison keeps uniqueness); the field is filled only by a fresh `-> buf` call or a moved live name; the field is USED through the place (`len p.b`, index, push, reserve, clear, `&p.b` lend) via the `emit_src_addr` walk; the sret bind site seeds null-Buf headers into owning fields of the destination (zero-fill alone would hand out flash address 0 — NOT a trap); `clone`/statics/array-of-owning refuse honestly. `edit.kiln` untouched (`editk.bin 227f09f8` stays).

**Architecture:** parse + `def_owns` helper + checker arms (Task 1, with an emit stub for the new shapes), then the emit mechanism (Task 2): the literal-field arms in `emit_fields`/`emit_pstore_words`, the place-widening of the Buf mutators/fit tail/NBorrow, the bind-site seeding, and the mandatory `chk_litfresh`/`emit.c:388` RETBuf-blindness fixes.

## Global Constraints

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c`, `tests/edit/**`, pre-existing `tests/kiln/golden/*.s` and `prelude.kiln`. Goldens do NOT move (a pin that forces a move = wider-than-spec: STOP and report).
- cc-subset C in `src/kiln` (no switch/static/goto/do-while/float; top-of-fn declarations).
- Byte identity: `check_ref` 38/0; pre-existing programs emit byte-identically — `def_owns` is false for every old def, so every new path is new-shape-only.
- Error wording verbatim from the spec; one mistake speaks once (the `chk_litfresh` double-report fix is IN scope); whole-fn laws ride `nerr == nb`.
- Gates per commit: `make` + `python3 tools/check_kiln.py --pc` + `python3 tools/check_edit.py --pc`; close-out adds `check_sh.py --pc`, `check_ref.py`, `make check`, `san_kiln.sh`, `soup_kiln.py` (FRESH seed — burned through 20261215), bless audit (MUST end EMPTY — phase-9 lesson), board legs (`--selfhost`, `check_edit.py --board`, standing go-ahead, port `/dev/ttyACM2`, one at a time).
- Commits from the worktree: `kiln: Task N (phase 10) - <summary>`. Push per task.
- Reports/commit bodies: verbatim command output only; every number re-measured by the controller.

## Review Focus (every task reviewer)

Poison-is-uniqueness: prove by executed pins that after every struct move (`let q = p;`, `q = p;`, owned-param, `-> P` return) exactly ONE live name reaches the header, and a use of `p.b` after `p` moved reports the root poison citing the move line. Seeding: the fallen-off `-> P` hands `len p.b` == 0 AND `p.b[0]` TRAPS (executed rc) — and a named return overwrites the seed (no leaked extra header visible). The literal law: `mk()`-field legal ONLY at fresh positions (fresh let, literal return, whole-place store — the `chk_litfresh` audit), the hole pins speak the field-kind truth ONCE. Place-widening regression: every pre-existing Buf-name surface (push/reserve/fit tail/borrow incl. the dyn fit path) still byte-identical (goldens + base-build cmp). Split-field refusals at ALL four positions. `clone` refusals vs green non-owning clone. Array-of-owning: index-place use green, clone refused.

---

### Task 1: Law — parse `buf` fields, `def_owns`, literal/split/static refusals, chk_litfresh hole

**Files:** `src/kiln/parse.c` (`buf` lifts out of the field refusal `parse.c:364-367`; field Sym KBuf size 4; static-with-owns refusal), `src/kiln/kiln.h` (`def_owns` decl if shared), `src/kiln/check.c` (literal arm: fresh `-> buf` call + moved-name arms, refusal family; split-field refusals at let/owned-param/return/`clone p.b`; `clone` refusals for owning struct/owning-element array; the `chk_litfresh`/`check.c:881-888` key fix on `sret_call(...)->ret` incl. killing the double-report), tests (refuse-cases for every message; accept-cases as check-clean or emit-stub pins). **Emit STUB** for every new codegen shape (owning-field literal arms, place-use of a KBuf field, `&p.b`, bind-site seeding): one helper refusing `internal: owning fields land in the next task` at the earliest choke points, pinned. **Interfaces:** `def_owns(d)` (transitive), field Syms with `kind == KBuf`, checker laws; emit refuses the new shapes. Steps: refusals first; parse; checker; stub; commit `kiln: Task 1 (phase 10) - the law: buf fields parse, def_owns, fresh-call-or-moved-name fills them, the struct moves not the field, chk_litfresh keyed on the return kind`.

### Task 2: Mechanism — literal arms, place-widened Buf surface, bind-site seeding

**Files:** `src/kiln/emit.c` (+ `check.c` place-keys where the mutators/NBorrow/fit tail need them): `emit_fields`/`emit_pstore_words` owning-field arms (bump-12 + call + store-address; moved-name load+store; `emit.c:388` branches on `g->ret`); mutators/len/index/reserve/clear/fit-tail-dyn place form via the `emit_src_addr` walk; NBorrow place law for KBuf fields; `emit_sret_bind` seeding (transitive offsets, only when `def_owns`); tests: the executed consumption pins (all field uses through a fresh, a moved-to, and a returned name; grown field; `&p.b` syscall lend; array-of-owning index use; poison-through-field; fallen-off seed pin with trap rc; split-refusals stay), `tests/sh` end-to-end. Goldens: additions only. Commit `kiln: Task 2 (phase 10) - the mechanism: the header-address word rides the block, the place reads it, the bind site seeds the null Buf`.

### Task 3: Close-out — gates, records, board legs, dogfood check

Full PC gates incl. san + soup (FRESH seed ≥ 20261216), **bless audit EMPTY over every accept case** (count tracked goldens vs compiling cases — the phase-8 gap must not recur), `editk.bin` identity (record "port unchanged", no invented use), spec corrections if falsified (inline-marked), NOTES-kiln Phase-10 block, HANDOVER `0v.` entry above `0u.`, ledger, board legs one at a time, records LAST as one commit with verbatim gate lines. Integration menu at the end.
