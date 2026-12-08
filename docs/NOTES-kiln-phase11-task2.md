# NOTES kiln phase 11 Task 2 (mechanism)

Goal: replace every `emit_splits_stub` in src/kiln/emit.c with real codegen;
clone-deep helper; `-> &buf` verify-or-record; executed pins; ZERO golden M.

Baseline (measured 2026-12-08): `make` exit 0; `check_kiln.py --pc` = "ok: 296
case(s)". Worktree tip 5918d33 (Task 1).

## Stub sites (grep -n emit_splits_stub src/kiln/emit.c at 5918d33)
- 354: the stub fn itself (delete).
- 418: emit_ret_buf `return p.b;` -> dest-slot push + emit_hdr_addr + wcopy(12).
- 646: emit_pstore_words fresh `-> buf` call at an owning field -> the
  emit_fields sret shape (args, bump-12 dest LAST, bl, stack reload, push word).
- 857: emit_clone place arm -> `clone p.b` = emit_hdr_addr(1, place) + recipe.
- 862: emit_clone owning-struct arm -> deep walk (seed-first, per-field recipe,
  recurse owning nested, word-copy the rest).
- 952: emit_assign NLet/NAssign split -> emit_hdr_addr into z's slot.
- 1294: emit_args bare NDot-KBuf (`own(p.b)`) -> emit_hdr_addr(0, a->a) + the
  common push (the stub's inner extra push{r0} must go: it double-pushed).

## Byte-identity constraints
- Buf-clone recipe is golden-pinned (tests/kiln/golden/clone.s `push {r1, r3}`):
  the helper must emit the CURRENT bytes when called for a name. Plan:
  helper `emit_clone_buf(struct Sym *src)`: r1 = source header on entry;
  post-bump reload = `var_base(1, src)` when src!=0, else the caller parked
  `{r1}` first and every `[sp, #N]` read shifts by 4 (`a = src ? 0 : 4`).
  When a==0 the strings stay byte-identical to today.
- All other legs are NEW shapes only (stub programs) - no pre-existing golden
  can contain them. Goldens: A only, ZERO M.

## Checker touches (allowed by the addendum, one each)
- mv_carry: pass the MOVING statement's line, bind with it (Minor 2); pin the
  64-cap message with a real line.
- Nothing else in check.c unless a `-> &buf` gap appears (record in body).

## Rulings (binding)
- No returned-borrow consumption leg; B-contract refusals are pins, not fixes.
- Conservative refusals stay: dead-`&p.b` lend, `let t2 = o.g;`, `&P` split.
- Revival `p.b = q;` verified EXECUTED (review ran it); verify, no stub there.

## Status (final)
- [x] tests: 8 stub-pins converted to executed accepts; new executed pins
      (placestore, loopdrain, branchsplit, splitdepth2, clonealias,
      bufamplend); new refusal pins (err_branch_early earliest-line merge,
      err_bufamp_contract deferred B law, capcarry 64-cap move line,
      err_splitarg_dead, err_splitret_poison); tests/sh/kilnown extended
      (split + revival + deep clone + -> &buf, all legs z-built).
- [x] gates: make 0; make host 0; check_kiln --pc ok: 307 case(s);
      check_sh --pc ok: 9 cases; check_edit --pc ok: 14 case(s).
- [x] goldens: --bless landed 14 new A, ZERO M.
- [x] second (same-law) checker line: mv_bind at the let-move site also
      cited nd->line, which lands late (`;` read before NLet built) - the
      cap overflow fires THERE, so it takes nd->a->line too (capcarry pins).

## Learnings (measured)
- Fresh-call field stores do NOT poison the base; whole-move field stores
  poison the SOURCE and revive the door; a `take(p)` after revival kills p
  (whole move) - revival_travel ends the move.
- Whole-place literal stores need a BARE literal (no `in`), revive every
  prefixed entry (mv_revive_prefix), and are the third fresh-call position.
- reserve(buf, n) sets len to n (its existing law, splitlet pins through a
  split name).
- A returned borrow (`-> &buf`) binds to a name today but a direct call at
  a B contract refuses - the deferred law; bufamplend runs the mechanism
  callee-side, err_bufamp_contract pins the refusal.
- PRE-EXISTING HOLE (reproduced at 5918d33 bare, probe pre1): a `-> P`
  struct return whose buf field was built in a CALLEE region - the sret law
  adopts the struct block only; the nested buf header frees with the callee
  region and the next allocation overwrites it (garbage len, then SIGSEGV).
  Out of this task's scope; kilnown's new legs build every byte in z.

## Done during codegen (round 1 log)
- [x] mv_carry line (check.c: mv_carry(src, dst, ln); let-site passes
      nd->a->line, rebind-site nd->line)
- [x] emit legs: split bind (hdr walk + slot store), own-arg (emit_hdr_addr
      into the common push), return p.b (dest-slot + hdr walk + wcopy12),
      pstore fresh-call (args/bump-12-dest-LAST/bl/stack reload/push word),
      clone helper emit_clone_buf(src) (name arm byte-identical; src==0 parks
      {r1} and unwinds 16), emit_clone_walk (seed-first, per-field recipe,
      owning nested recurse, word-copy the rest), emit_clone_struct.
- [x] -S self-read of every new shape (split bind/rebind/own-arg/return/
      pstore/clone-place/deep-clone/borrowret) + qemu smoke 9/9 exit 0.
- [x] `-> &buf` rides the generic path: NBorrow arm emit_hdr_addr + [r0,#8]
      (the lend word), zero new emit; the caller cannot consume it (deferred
      law) - pin one refusal with a comment.

## Notes for tests
- check_sh baseline "ok: 9 cases"; kiln baseline "ok: 296 case(s)"; the 8
  stub-pinned cases are the FAILs to convert (err_split_{let,rebind,param,ret,
  clone}, err_ownclone, rawlend_dead, revival_travel); err_split_fstore stays.
- Error format: `<file>:<line>: <msg>`; reserve(place, n) returns the capacity.
- Block-address observability: kiln cannot print a pointer; alias-freedom is
  shown by (a) fresh header: push through the clone moves ONLY the clone's
  len; (b) fresh block: index-store/push/reserve through the clone leave the
  source's bytes (distinguishable case-wise fills) and lengths intact incl.
  the DGROW-borne source; (c) allocation integrity: a fresh buf written after
  the clone's reserve reads back whole and the clone's reserved block intact.

