# NOTES: kiln phase 28 task 3 — crash cures (laws 5 + 6)

Goal: message buffers sized to what names can spell; the const fold wraps
like the machine on INT_MIN / -1; an ASan leg in check_kiln.py.
Branch kiln-28. Full report: .superpowers/sdd/2026-12-26-kiln-phase28-honesty-sweep/task-3-report.md

## Buffer audit (law 5)

Names are cut at NAMEMAX-1 = 255 by the lexer. A place spelled by
place_name is root + one part per NDot/NIndex, so a place can be LONGER
than any fixed buffer (chains are as deep as the source is long). Ruling:
cap place_name at PLACESMAX (3 * NAMEMAX + 2, the three-part worst case
the review named) — a part that does not fit is dropped — and size every
buffer that receives a place or names to the worst it can actually spell.

Overflowing sites found (beyond the review's three):
- parse.c parse_ret cm[NAMEMAX+80]: TWO names ("X: unknown return type &Y") -> 2*NAMEMAX+80
- check.c check_expr1 m/w3/pk/fk (m up to place + two type words)
- check.c mv_use_place m[NAMEMAX+128]: prints a place key
- check.c mv_carry k[2*NAMEMAX+16]: dst + carried tail can exceed it; also
  SKIP a carry whose key would not fit (an entry longer than PLACESMAX is
  unreachable: lookups come from the capped place_name)
- check.c check_fn: m (name+place, name+two words), w1p[place], fk[place],
  and w1 gets mv_borrow_gate's TWO-name sentence into NAMEMAX+16
- check.c mv_use m: mv_borrow_gate/bth_speak print TWO names
- check.c ret_value: m (name+place), w1 gets a dead-field place key
- check.c check_ret_struct m[NAMEMAX+128]: "wants X, this is Y" two names
- check.c check_ret_buf pk[2*NAMEMAX+64] (review's :3453): a place
- check.c place_root_dead_s key[NAMEMAX+32]: a place

Fold (law 6): parse.c fold_mul, right == -1 gives what the machine gives:
'/' is 0 - left (host wrap: INT_MIN -> INT_MIN), '%' is 0. No message.

## Status log (DONE - commit list and evidence in task-3-report.md)

- RED recorded: err_longname rc 134 (buffer overflow detected), err_longmove
  rc 134 (stack smashing detected), fold const repro rc 136 (SIGFPE in
  fold_mul). The verbatim constintmin fixture is rc 0 today: the fold fires
  only at `const NAME = expr`, so it pins fold==runtime honesty, not the RED.
- GREEN: check_kiln --pc 506/506, --asan 6 fixtures clean (and provably
  catching the old bugs: stack-buffer-overflow x2 + FPE in fold_mul), kiln.bin
  double-build and rebuild-from-scratch identical, check_ref 38/0, goldens
  unmoved, check_edit --pc 14/14.
- Pre-existing red at HEAD: tests/kiln/ok_fnames.kiln pinned `## expect: 10`
  while the program prints "10\n". Re-pinned to `10\n` (its own put_int +
  putchar(10)); separate commit.
