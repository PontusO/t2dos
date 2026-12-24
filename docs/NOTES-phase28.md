# NOTES: kiln phase 28 — the honesty sweep

Goal: fix the nine bugs from `Claude-review.md` (verified at main `034c08a`)
as refusals and cures without moving one byte of accepted emission.
Branch `kiln-28`, spec `2026-12-26-kiln-phase28-honesty-sweep-design.md`,
plan `2026-12-26-kiln-phase28-honesty-sweep.md`. Full task reports:
`.superpowers/sdd/2026-12-26-kiln-phase28-honesty-sweep/` (gitignored).

## Law-by-law state (all shipped at head ff8a7de)

| law | cure | proof | commit |
|---|---|---|---|
| 1 number honesty | lexer refuses past INT_MAX (`number does not fit an int`), exact-span `2147483648` = INT_MIN idiom, sentinel 200000000 deleted | `err_bignum.kiln`, `intmax.kiln` re-pinned (the one exemption), `err_bigarr` rides via the `does not fit` substring | `e9d1550` |
| 2 compiler label space | `internal_name` refuses `kL`+digits/`kargc`/`kargv` at fn defs and externs | `err_fnlabel`, `err_fndef`, legal side pinned by `ok_fnames` | `d343f4b` + `ae5f315` |
| 3 builtins are not your fns | `reserved()` gate at the fn-name position (extern builtin guard keeps its message first) | `err_fnbuiltin`, `err_externlen`; `extern_builtin.kiln` unmoved | `d343f4b` + `ae5f315` |
| 4 strings are not cut | `strbad` flag, `string literal too long`, clamp dropped | `err_strlong` (4096) + `str4095.kiln` keep (4095 whole, goldens new) | `e9d1550` |
| 5 no buffer sees more than it holds | `cm`/`pk`/`fk`/`w3` + 7 audit-found sites sized to worst spelled place; `place_name` capped at PLACESMAX (whole parts only) | `err_longname`/`err_longmove` with honest messages + `## exit: 1`; `--asan` leg catches the old bugs (stack overflow x2) | `302c0b2` |
| 6 fold wraps like the machine | `right == -1`: `/` -> `0 - left`, `%` -> 0, before the host idiv | `constintmin` const-fold lines; pin bites (rc 136 SIGFPE with the arm reverted, ASan FPE in fold_mul) | `302c0b2` + `0e36cce` |
| 7 errors name their own line | `NLet`/`NBreak`/`NCont` stamp the statement's own `tkline` | `letline.kiln`, `breakline.kiln` pin the line inside `## error:` | `ff8a7de` |
| 8 frame reach is a kiln refusal | `slot_ok`: `4*(off+1) > 4095` refuses `too many locals in one function` at all five `subw r7` sites (three named + emit_unwind + prologue dest-park) | `err_farslots.kiln` (1100+ locals): refuses once, rc 1 | `ff8a7de` |
| 9 a failure leaves nothing | `edie` returns (counts `nerr`), `oflush`/`oput`/`ocap_*`/`emit_prom` counted returns, main's `unlink`+`cleanup` runs | hand-run: failed emit rc 1, no file at `-S` path, no temp kept; checker `-S` no-file leg verified pre-existing since `c84e316` and every error case passes it | `ff8a7de` |

## Rulings (this phase)

- Refuse user names instead of moving `kL` labels (goldens stay frozen).
- `2147483648` accepted as the INT_MIN idiom; beyond refused.
- Law 6 wraps silently like the runtime; no message.
- Law 8 is a kiln refusal riding the edie family, ordered after law 9 so it
  leaves no corpse.
- Fold pin: extend `constintmin.kiln` with const lines rather than a fourth
  file (brief's file count held).
- Checker `-S` no-residue leg: verified already present (`c84e316`), not
  duplicated.

## Gate receipts at close-out (2026-12-26, head ff8a7de)

- `check_kiln --pc` ok: 509 case(s) (495 -> 509: 14 new fixtures)
- `--asan err_longname err_longmove err_fnlabel err_bignum err_strlong`:
  5/5 no sanitizer report, every exit pin held
- `--opt-asm` 17 apps / 200 goldens / 24 opt cases (199 -> 200: the new
  `str4095` keep-case adds one; only `intmax`'s three faces moved, the
  pre-registered exemption)
- `check_edit --pc` 14; `check_basic --pc` 140 + ASan clean; `check_ref` rc 0
  (identical 38 / different 0); `make check` rc 0
- `bench_kiln --pc` 5 twins, digests equal across all builds
- faces: `root/bin/kiln.bin` **restates to c449d533 / 438611 B** (forced
  committed-cc double build, cmp-clean); frozen `editk.bin` `227f09f8`/37865
  and plain `libt2.a` `c90178bb`/2874 unmoved all phase
- board legs (controller, one at a time on the single port, 2026-12-26):
  the card got the new face (`put /bin/kiln.bin`, fetched back and `cmp`
  BYTE-IDENTICAL to `c449d533`/438611); `check_toolchain.py --selfhost`
  RE-BASELINED at it - `ok: selfhost`, seven tools rebuilt on the card
  byte-IDENTICAL (kiln2.bin 438611 == the shipping face, the kiln leg
  38.8 s), cc2-built test4..test12 and test15 all PASS; then
  `check_edit.py --board` (after a board reboot re-joined FarmNet) -
  `ok: 16 case(s)`, zero fails, both binaries, board-only legs included.
  Receipts: `tests/probes/honesty28/`.

## Deferred minors (rolled up for the final review)

T1: `is_intmin` has no kiln.h home; `err_strlong` relies on refusal order
(`puts` is not a builtin); `strbad` survives the unterminated-string TBad
path. T3: `build_asan` rebuilds unconditionally; `mv_carry` skip wants a
NOTES xref; PLACESMAX over-match >767 documented. T4: parameter-address
`addw` site shares the 12-bit reach but is uncapped (adjacent gap, future
sweep); no `contline.kiln` pin for NCont; `emit_stmts` stops on any `nerr`
(diag granularity); `emit_prom` return ignored at its call site (nerr
rides); `err_farslots` gapped var names cosmetic.

## Final-review close (2026-12-26, review READY-TO-MERGE YES, no Critical/Important)

The ASan close-out leg re-ran with the checker's full default fixture list
(6, including `constintmin`) - receipt `kiln-asan-default6.tail`.
`mv_carry` xref (T3 minor): a carried move-door whose spelled key exceeds
PLACESMAX is skipped silently; reachable only in programs that previously
crashed through UB, and the skip keeps the lookups' capped invariant true.
`emit_stmts` granularity (T4 minor, as shipped): after law 9 one emit-time
error stops the statement list, so multi-error functions print their first
message instead of several - deliberate (a far-slot refusal speaks once per
function), corpus-proven by the 509 green. NEXT PHASE QUEUE from the triage:
cap the parameter-side `addw` reach like `slot_ok` does for `subw`
(emit.c ~:344, the one with teeth), add `contline.kiln`, NOTES/doc polish on
`mv_carry`.
