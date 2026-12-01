# Task 4 report — clone, the only copy, and the shapes milestone

Status: DONE. Commit `13feb98` (base `0ea3944`), branch kiln-p1, not pushed.

## What landed

- **`clone`** — the only copy in the language. Parsed as a soft word in
  `parse_primary` (the `len` pattern): `clone x in r` yields `NClone{a=NVar,
  s=region}`. Checked as a USE, never a move: source passes `mv_use` and stays
  live; operand must be owned (`clone wants an owned value` — borrows,
  statics), compound (`clone wants a buf, struct or array`), live (`clone
  wants a live value: '%s' was moved (line %d)`), and in the innermost region
  (`lit_in_region`). Emitted by `emit_clone`: Buf clone bumps a 12-byte header
  at DCUR and takes a block of the source's `cap` from DGROW (never rewound —
  documented leak model; word copy rounds up to a power-of-2 cap ≥ len, so it
  stays in block); struct/int arrays copy by word, byte arrays by byte;
  arrays carry `size` and re-check pool fit. New header/base return in r0 so
  the existing let/arg/rebind stores ride.
- **Milestone tests**: `shapes.kiln` (expect `5 6 9`, labels/`T` asserts on
  fd 2 so stdout is exactly the three sums), `err_shapesdouble.kiln`
  (`moved`), plus `clone.kiln` (expect `ABAB 3 9`: owned-param capability,
  clone-of-clone, anonymous clone at an arg, clone rebind),
  `err_clonemoved.kiln`, `err_clonekind.kiln`.
- **Carried: owned Buf param capability** — KBufOwn widened at
  push/clear/len/index/index-store/borrow (check + emit); `let`/rebind of a
  clone from a KBufOwn binds a local `KBuf` in the receiving region; a clone
  at an owned param moves the fresh copy in while the source stays live; the
  `&mut` mint rule kept via `is_ref_param` (owned names mint, read-only `&`
  params may not).
- **Carried: bare-name kind match at borrow params** — a bare name at a
  borrow parameter must match the borrowed kind (`argument %d of '%s': wants
  %s, this is %s`); pinned by new `err_barekind.kiln`.
- **Adjacent hole closes** (both pre-Task-4): anonymous compound values
  (`NStructNew`, `NClone`) silently passed the builtins' `i` scalar contract
  — fixed with `is_compound_value()`; and `chk_arg` leaked — an argument's
  arm clearing it disabled the borrow-argument rules for later siblings
  (e.g. `area(Size{...}, &t2)`), now saved/restored in `check_expr`.

## TDD

RED (before implementation):
- `clone.kiln`, `shapes.kiln` failed with parse errors (`clone` not a word);
  `err_clonekind`/`err_clonemoved` found no error; `err_barekind` compiled
  clean — proving the bare-kind hole (a struct name silently accepted at a
  `&buf` param).

GREEN (after):
- `python3 tools/check_kiln.py --pc` → `ok: 70 case(s)` (re-run at HEAD
  after commit, still 70/70).
- Error honesty verified by hand: e.g. `err_clonemoved` prints
  `clone wants a live value: 'p' was moved (line 11)`; `err_clonekind`
  prints `clone wants a buf, struct or array`; `err_barekind` prints
  `argument 1 of 'area': wants buf, this is Point`.

## Gates

- Goldens: `--bless` added ONLY `golden/clone.s` + `golden/shapes.s`;
  `git diff --stat tests/kiln/golden` empty before bless — existing goldens
  byte-unchanged.
- Double build: `touch src/kiln/*.c && make root/bin/kiln.bin` twice →
  byte-identical (`28f156af68f803c4a29ff4187508914166173f3a`) — committed-cc
  bootstrap holds.
- `make check`: green.
- ASAN+UBSAN build of the compiler over all 70 cases: 0 hits; token soup
  (random Kiln-vocabulary sequences, seed 1234): 3000 cases pre-report +
  1500 fresh cases (with heads/tails that reach deeper parse arms): 0 hits,
  no hangs.

## Concerns / notes

- `err_clonemoved.kiln`'s expect substring `moved` also occurs in the
  filename; at RED it could in principle have matched the name rather than a
  message. The real pinned message now demonstrably fires (hand-checked
  stderr), so the case is honest — but the substring could be tightened to
  `was moved` if the harness ever stops printing the filename in failures.
- Clone growth is a deliberate leak (DGROW never rewinds): a cloned Buf can
  outgrow its source and neither is reclaimed until the region's pool
  generation resets. Ruled in NOTES; matches the push-grow model.
- Environment: mid-session, scratch files under /tmp/opencode from earlier
  calls vanished (soup2 fuzz driver among them); the fuzz was re-run as a
  self-contained command. No compiler impact; noted for the record.

## Files

`src/kiln/{parse,check,emit}.c`; `tests/kiln/{clone,shapes,err_shapesdouble,
err_clonemoved,err_clonekind,err_barekind}.kiln`;
`tests/kiln/golden/{clone,shapes}.s`; `docs/NOTES-kiln.md`; this ledger.
