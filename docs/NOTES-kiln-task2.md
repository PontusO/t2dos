# NOTES: kiln Task 2 (phase 10) — the owning-field mechanism

Goal: replace the five `internal: owning fields land in the next task` doors
with the real mechanism (literal arms, place-widened Buf surface, seeding at
every owning materialization), executed pins, goldens A-only.

## Settled readings (do not re-investigate)

- Helper = `emit_src_addr`-walk PLUS final `ldr` (walk alone = &field, one load
  short). Written as `emit_hdr_addr(rd, place)` because several doors must park
  it in r1 with r0 live (index, push, fit tail) — same sequence: var_base root,
  summed stamped offsets, one final ldr. Never var_addr on a field Sym.
- Field Syms carry BYTE offsets (parse.c sym_link off = running byte offset;
  KBuf field size 4). Seeding recursion: nested KStruct field recurs with
  base = that field's offset.
- emit_bump clobbers r0-r3, never the stack → every seed store reloads the dest
  from [sp] after each bump (dest parked below by each site).
- Fresh `-> buf` call at an owning field: args, bump 12, push dest, bl, reload
  dest from [sp], store dest ADDRESS at [base+off] — "same shape as
  emit_sret_bind" (which runs args BEFORE the bump; bump-before-args is not
  possible without an extra stash since emit_args clobbers r0).
- `-> P` named/literal return keeps emit_unwind UNCHANGED: the pins use factory
  bodies whose Buf claims are bumped before any region the fn opens (or with no
  region at return — unwind(0) is a no-op at regn==0, and the caller's dest and
  the pre-bl seeds live BELOW the callee's first region mark, so fallthrough
  and normal returns both keep them). No emit_ret_value change: goldens and the
  spec's "existing machinery unchanged" both stay honest.
- emit_expr's bare NDot-over-KBuf read door STAYS a refusal (the law keeps it
  closed: expr_kind stamps KBuf, so let/wants/contracts/split refuse first —
  `let x = p.b;` must never compile). Reworded to the permanent law message.
- NBorrow emit: names load [hdr,#8] when `!e->off` (bytes at B/M), lend the
  header when off==1 (fn's own borrow param, stamped at check.c). The place arm
  mirrors that gate exactly after the walk+ldr.
- Check-side fit: m_is_place_borrow must EXCLUDE KBuf terminals (else &p.b gets
  the 4-byte compile-time fit); the dyn tail then bounds the count by the live
  len read through the field's header (emit_len_check place dyn = dpl).
- reserve: bare place `reserve p.b, n` marks the M position (203 only); the
  bare-name machinery elsewhere stays name-keyed.
- Whole-place store into an owning place: moved names only (chk_litfresh is 0
  there), one load + one push in emit_pstore_words; emit_pstore seeds before
  the pop loop (law 6's fourth site, defensive: the literal overwrites every
  field word anyway; the seed headers leak 12B/store — documented model).
- Arrays-of-owning refuse at parse (law 5) → a KBuf place chain never crosses
  an index: emit_hdr_addr refuses NIndex under it as an internal bug.

## Gates (measure, paste verbatim)

make; make host; check_kiln --pc; check_sh --pc; check_edit --pc; goldens:
--bless then `git status --short -- tests/kiln/golden` must show A-only.

## Status

- [x] mechanism implemented
- [x] executed pins: ownfresh, ownborrow, ownnamed, ownrebind, ownretlit
      rewritten as accepts; new ownsurface, ownfall (exit 1), owngrown,
      ownleak, ownpoison; tests/sh/kilnown end-to-end
- [x] gates green: check_kiln ok: 278 case(s); check_sh ok: 9 cases;
      check_edit ok: 14 case(s); goldens 9 untracked additions, zero tracked
      goldens changed (existing emission byte-identical)
- leak model, measured (ownleak + fit probes): each `let p = mkp()` turn
  claims 312 bytes in the caller's region = 8 (bind dest) + 16 (seed bump,
  12 on the 8-byte pool quantum) + 16 (fresh-call field-header bump in mkp)
  + 272 (mk's -> buf literal return: header 16 + block 256, retbuf_reuse's
  number). 400 turns: max [byte; S] fitting with r open = 923776 = 1048576
  - 124800 exactly; 100 turns leave 1017376 (linear). r's close reclaims it
  all (whole pool free after).
- trap rcs executed: fallen-off field index read -> "index out of bounds:
  0 (length 0)" rc 1 (ownfall); &p.b fit trap "9 bytes does not fit the 4
  byte target" rc 1 (probe); poison/closed-region refusals rc 1 at compile
  (ownpoison).
- [x] committed
