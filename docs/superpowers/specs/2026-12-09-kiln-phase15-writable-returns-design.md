# Kiln phase 15: writable borrows out — `-> &mut` returns

## Summary

Phase 14 made a returned borrow a kinded, tethered, READ-ONLY name, and
deferred the writable flavour with its reason: "the signature exports no
mutability, so writing back could violate a lender's `&`". This phase
exports exactly that mutability: `-> &mut buf` / `-> &mut T` says *I was
given write access, and I hand it back*. The caller's bound name is a
tethered borrow with WRITE rights — push, clear, stores, reserve — under
the phase-14 lifetime law UNCHANGED: same tethers ((name, row,
bind-line) + region generation), same absolute join death, same loop-
body death, same move/clone/reassign/forwarding refusals. The recon
measured the whole phase as a REUSE play: the grammar is one parse point
(`-> &mut` dies today at "unknown return type &mut"); the flag is a
widened `mvbflag` value (1 = shared, 2 = mut — every reader today is
truthiness, zero new arrays, zero BSS growth); the write doors are the
existing `ismut` doors re-keyed to the row flavour; and the tether gate
already fires at EVERY write door before the rights test, so all the
b-family killers die at compile for writes exactly as they did for reads
(measured: k1-k8 refuse with the phase-14 sentences). Emit: ZERO new
instructions (the word shape is the arrow's business, not mutability's;
R1 fit tail, R2 S-flavour, R3 region rule and the builtin-`i` closure
all inherit by keying on what they already key on). Moving set measured
under a hacked compiler: ZERO goldens move, zero existing verdicts move;
~21 new pins are the phase.

## Design

### The law

1. **Grammar and signature.** `-> &mut buf` and `-> &mut Struct` parse
   (one touch point: `parse_ret`, copying the `mut` idiom of the param
   and lend spellings); `Fn` gains ONE field, `retmut`, exported to
   callers through `fn_find`/`borrow_call` like `retstruct` is.
   Malformed spellings (`-> &mut int`) fall into the EXISTING "a borrow
   return wants a struct" sentence (measured). `-> buf`/`-> T`/`-> &`
   keep their shapes; `borrow_call` sees both flavours by construction
   (`ret == RETBorrow` is the kind, `retmut` the rights).
2. **The spelling matches the arrow (symmetric, and it TIGHTENS).**
   A `-> &mut` fn returns `return &mut name;` (new refuse otherwise,
   "this fn returns a writable borrow - return &mut name" family); a
   `-> &` fn returns `return &name;` — and today `return &mut b;` under
   a `-> &` arrow COMPILES (measured leniency at head, unpinned): it now
   REFUSES with the symmetric sentence. Both directions pinned. The
   leniency that STAYS (and gains its pin): a `&mut` param may
   `return &b;` under `-> &` — a shared view of a writable referent is
   sound and is how phase-14 code already works.
3. **Callee referent set (law (iii), the recon's measured choice).**
   `return &mut name` is legal exactly when `name` is a `&mut` PARAM,
   an OWNED PARAM, or a STATIC — the same referent set the shared law
   already has (`isparam || isstatic` + `retownparam`'s precedent),
   with mutability enforced by the EXISTING mint door: `return &mut b;`
   where `b` is a SHARED `&` param refuses "cannot mint &mut from a &"
   (measured k11). Owned params stay writable-sound for the reasons the
   recon executed: the caller's name MOVED in, so nobody alive aliases
   (single writer), and R3's empty-tether region rule refuses the write
   after the bind region closes (measured k10/k10b). Statics are
   writable TODAY (measured) and never move: a zero-param `-> &mut`
   provably borrows a static, its `{static}` tether is immortal, and the
   bound name WRITES forever (pin k9).
4. **Flavour follows the ARROW, not the return expression.** Binding a
   `-> &mut` call result stamps the row `mvbflag = 2` (mut); `-> &`
   stamps 1 (shared). Every phase-14 law reads the row unchanged; only
   the RIGHTS doors test `== 1` (read-only) vs `== 2` (writable).
5. **What a mut bound name may DO that a shared one may not** — each an
   executed accept-mut/refuse-shared pair, same program differing ONLY
   in the arrow:
   - `push c, x` / `clear c` (name and place forms) — the existing
     "a returned borrow is read-only" refusals stay for flavour 1 and
     OPEN for flavour 2;
   - index-store `c[i] = v`, field store `cp.f = v`;
   - `reserve(&mut c, n)` at M (mint door opens for flavour 2; flavour
     1 keeps the pinned mint refusal);
   - the BARE NAME at M (`reserve(c, n)`): flavour 2 takes the same
     bare-name mark a `&mut` param takes — but the mark MUST arrive in
     the SAME commit as a `mv_borrow_gate` call on the marked row
     (today the bare door refuses borrow rows by omission — "the M
     contract wants a live Buf name"; adding rights without the gate
     would open the phase-14 k7 dangling-write hole; mark+gate atomic,
     pinned live-accept and dead-refuse);
   - `&mut c` into a `&mut` param (re-lend);
   - `&c` / `&mut c` into a SHARED `&` param: BOTH flavours, both
     sigils — the `&mut`->`&` coercion already exists (measured), pinned
     for the new door.
   A shared-sigil-at-M on a MUT row (`reserve(&c, n)`) must refuse with
   an HONEST new sentence (today's would say "a returned borrow is
   read-only" — a LIE for a writable name; something like "M wants a
   &mut borrow: &c is a read-only lend"), pinned (e6).
6. **What stays SHUT for both flavours** (no guard edits — generic
   sentences, each pinned once more through the mut flavour): move
   ("a borrow does not move"), clone ("clone wants an owned value"),
   reassign ("a bound borrow keeps its target"), `return &mut c;`
   forwarding (escape law — a bound name is not param/static), splits,
   int-laundering incl. builtin `i`, DIRECT-result at M (unchanged
   refusal), joins (absolute death, both flavours), loop-body births
   (death outside the loop, both), and every tether-death channel — the
   WRITE channel needs no new law because every write door already
   calls `mv_use` before its rights test (measured: after-move,
   region, rebind, join, loop, laundering all refuse).
7. **Join flavour preservation.** The absolute join KILL stays as
   phase 14 built it; the merge's row bookkeeping must PRESERVE the
   flavour of rows a branch did not touch (the recon caught a downgrade
   line — an untouched `let c = idp(&o);`-style row crossing a branch
   keeps flavour AND life; regression pin both flavours).
8. **R1/R2/R3 inherit by construction** (fit tail keys on the header
   word, S on the buf-flavour, region rule on the tether set — the hack
   executed the 1 MB write through a MUT direct result trapping, and
   the empty-tether owned-param write after region close refusing).
   Direct-result doors accept both flavours at B/S exactly as phase 14.

### Codegen

Zero new emit: the return route keys on `ret == RETBorrow` (mut keeps
the header/base word law), the write-door emits key on the stamped kind
(KBuf/KStruct — identical slot shape to a `&mut` param), and every
mut-door accept above RAN under qemu with correct values. If emit moves
at all, the commit must justify why.

### What must keep working

- Moving set measured at this head under a hacked compiler: goldens
  ZERO move; suite 380 green; sh/edit green; `kilnown.kiln` has two
  SHARED `-> &` lines (unaffected by flavour), `edit.kiln` has zero
  `-> &`, `prelude.kiln` has no borrow returns (regen gate untouched).
  The ONLY verdict moves are the new pins — plus the ONE tightening of
  law 2 (`-> &` + `return &mut b` refuse), corpus-free by grep (no
  existing program uses it). Any other M or verdict shift = STOP.
- `err_borrow*` read-only-sentence pins (push/clear/reserve/
  reserve_ref/store_name + `err_borrowreserve_mut`) keep speaking for
  the SHARED flavour — they are the refuse half of the new pairs; the
  sentences must not change (the pins stay green = the law kept).
- `editk.bin 227f09f8`, kilnown byte-identity, `sret_call`/
  `borrow_call` boundary, `bind_first`, cap pins: untouched.
- kiln.bin re-baselines (check.c/parse.c change); BSS must NOT grow
  (no new arrays by design — record the real number anyway); bootstrap
  via committed cc (one struct field + parse/check lines are subset-
  safe).

## Testing

- Executed accept-mut/refuse-shared pairs, same program differing only
  in the arrow: push, clear, index-store, field-store, reserve via
  `&mut`, reserve bare-name (live + dead-tether halves), re-lend
  `&mut c` into `&mut`, both sigils into `&`, static-forever writes,
  owned-param writes (with the after-region refuse), inner-region
  bind + write, loop-body write inside the loop (accept) and after
  (refuse), direct-result B with a mut result + fit-trap half.
- Callee-side: `-> &mut` + `return &mut` of &mut/owned/static (accept,
  run), of a shared `&` param (mint refusal), of a local (escape
  refusal), of a nonparam name (escape); spelling mismatches BOTH
  ways (refuse, pinned); the `&mut`-param-shared-return leniency
  (accept, now pinned).
- Tether/lifetime killers in WRITE form: after-move, after-rebind,
  region, sibling/fresh-region laundering, join both-arms, one-arm,
  loop-after, never-runs, dead chain (F2), self-tether guard — each
  refusing at COMPILE with the phase-14 sentence (writes ride the
  same gate; pins show the gate fires BEFORE the rights test).
- Join flavour preservation pin (untouched borrow crosses a branch,
  still writable, still alive).
- Gates per norm: make (bootstrap), suite 380 + new pins, sh 9 +
  kilnown proofs, edit 14 + editk, bless audit EMPTY + parity, close-
  out adds `make check`, `make ref` + `check_ref` 38/0, san, soup FRESH
  seed (>= 20261221), board legs (`--selfhost` key, `check_edit
  --board`) one at a time.

## Out of scope (recorded with reasons)

- `&mut` bindings of plain lends (`let q = &mut x;`) — unchanged
  refusal ("borrow wants a call argument"): the bound-RESULT already
  gives the motivating power (phase-14 deferral carried).
- Mutability of `&mut` through the direct-result doors beyond what
  law 5 lists; array/struct returns' write-rights are the arrow's
  (no element-lending element-writes — the field/index doors cover
  what the referent's kind allows).
- The standing deferred list carried forward verbatim from phase 14
  (join-slot unification, same-line rebirth, rebind_region depth
  family, writable-param aliasing notes, table capacity economy,
  `check_telnetd` exposure, b2a leniency, twice-spoken string-fill
  refusal, the `check_edit --board` continuation-prompt reclaim gap).
