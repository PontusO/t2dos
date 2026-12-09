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
fires at EVERY write door before the rights test — with ONE exception the
builder-check caught (measured against this spec as first written): the
BARE-NAME M spelling. There the argument walk skips `mv_use` in argument
position (`if (!chk_arg && mv_use(nd, nd->sym)) return 1;` - `chk_arg` is
1 for arguments), so NO gate runs at that door today; the implementation
must MANUFACTURE one there. Every other door is gate-first as claimed, and
all the b-family killers die at compile for writes exactly as they did for
reads (measured: k1-k8 refuse with the phase-14 sentences). Emit: ZERO new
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
   sound and is how phase-14 code already works. **The advice must be
   followable** (review finding, executed): a `-> &mut` fn whose return
   is not a borrow at all (`return x;`) fell into the SHARED arrow's
   sentence "this fn returns a borrow - return &name" — and a
   programmer who obeyed it then hit "this fn returns a writable borrow
   - return &mut name". The non-borrow path is flavour-aware, so every
   sentence names its own arrow's spelling. Corollary for the corpus (a
   norm, not a nitpick): every new refusal sentence gets a pin that
   TAKES its advice and shows the result compiles (or meets the next
   real problem, not the same one).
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
   **The SIGNATURE, not the arguments, decides which law guards the row**
   (review 2's executed hole): a `&mut x` CO-ARGUMENT used to buy the row
   immunity, because the tether capture records EVERY lend argument and a
   non-empty tether is what exempts a row from R3 — so
   `fn heldm(q G, &mut x) -> &mut buf { return &mut q.b; }` judged a dead
   referent by an unrelated name (by an IMMORTAL one, when the co-argument
   is a static), and the write after the bind region closed COMPILED and
   RAN (`hey` / `heyA`) into a block whose owner had died. The caller
   cannot see which argument the callee returned — law 3 is exactly what
   makes a by-value referent legal — so the rule is: **a borrow-returning
   fn with at least one owned (by-value) parameter is REGION-GUARDED: it
   dies at the EARLIER of its tether deaths and its bind region closing,
   whatever else its parameters and its arguments are.** BOTH laws, never
   one instead of the other: the lend arguments are still captured, so
   move/rebind/region deaths of the referent the result really came from
   keep firing, AND the region rule applies even though the tether set is
   non-empty. (A first fix dropped the capture entirely — "R3 alone" —
   and the re-review executed the consequence: with
   `fn lr(q G, &mut x) -> &mut buf { return &mut x; }`, `let cb = lr(h,
   &mut o); let z = o; push cb, 65;` COMPILED and ran (`heyA`): the
   borrow's referent had MOVED, phase 14's `borrow 'cb' is dead: 'o' was
   moved` refusal had vanished, and a writable name was writing a buffer
   another live name owned. Memory-safe by accident of the arena, lawless
   by law — a guard set must not be traded for another.) Conservative by
   design: it also guards the case where the result really did come from a
   lend argument, which the caller cannot distinguish. A borrow-returning
   fn with NO owned parameter keeps today's tether law, and the
   zero-parameter `{static}` immortality above, unchanged.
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
   - `reserve(&mut c, n)` at M: the door that speaks here is the MINT
     door in `check_expr`'s NBorrow arm (`if (nd->val == 1 &&
     is_ref_param(nd->sym) && !nd->sym->ismut)`), and `is_ref_param`
     INCLUDES `mv_borrowed` — which is why THIS door, not the M door, is
     what refuses today's shared row (`err_borrowreserve_mut`). Flavour
     2 must be let through it; flavour 1 and a SHARED `&` param's
     `return &mut b` keep the pinned mint wording (both measured
     speaking exactly once);
   - the BARE NAME at M (`reserve(c, n)`): flavour 2 takes the same
     bare-name mark a `&mut` param takes — WHICH MEANS EVERY M
     PSEUDO-BUILTIN SLOT: the mark lives in `m_is_copy_target`, and that
     predicate feeds the whole family (reserve AND the exec/args copy
     builtins, `builtin_num >= 200`). RULING: the law is the whole
     family, not reserve alone — a bound writable borrow is writable
     wherever a `&mut` param is writable, and the manufactured gate
     protects every slot the same way. Reserve is pinned live + dead;
     ONE exec-family shape is pinned too so its emit shape is not a
     guess (they all ride the same header-word copy a `&mut` param
     already uses; if that shape does not work, STOP and report — do not
     narrow the law silently).
     The mark MUST arrive in the SAME commit as a `mv_borrow_gate` call
     on the marked row: today the bare door refuses borrow rows BY
     OMISSION and no gate runs there at all (see Summary), so rights
     without the gate would open the phase-14 k7 dangling-write hole.
     Mark+gate atomic, pinned live-accept and dead-refuse — and the dead
     half must speak the TETHER sentence, not the rights sentence;
   - `&mut c` into a `&mut` param (re-lend);
   - `&c` / `&mut c` into a SHARED `&` param: BOTH flavours, both
     sigils — the `&mut`->`&` coercion already exists (measured), pinned
     for the new door.
   A shared-sigil-at-M on a MUT row (`reserve(&c, n)`) must refuse with
   the honest sentence `M wants a &mut borrow: &c is a read-only lend`
   (measured speaking once; today's would say "a returned borrow is
   read-only" — a LIE for a writable name), pinned (e6). The same shape
   on a SHARED row keeps its pinned wording.
6. **What stays SHUT for both flavours** (no guard edits — generic
   sentences, each pinned once more through the mut flavour): move
   ("a borrow does not move"), clone ("clone wants an owned value"),
   reassign ("a bound borrow keeps its target"), `return &mut c;`
   forwarding (escape law — a bound name is not param/static), splits,
   int-laundering incl. builtin `i`, DIRECT-result at M (unchanged
   refusal — and the builder-check ruled its sentence does NOT lie for
   the mut flavour: `the M contract wants a live Buf name (the copy goes
   into its block)` speaks about the FORM, never about mutability),
   joins (absolute death, both flavours), loop-body births
   (death outside the loop, both), and every tether-death channel — the
   WRITE channel needs no new law because every write door calls
   `mv_use` (or the `check_expr` walk that reaches it) before its rights
   test — the bare-name M door being the one place where that call must
   be ADDED (measured: after-move, region, rebind, join, loop,
   laundering all refuse). One ordering note: at a name door the REGION
   check runs before the gate, so an owned-param write after the bind
   region closes speaks `this name's region is closed: move the use
   inside it` (one sentence, quoted from the executed refusal).
   **ORDER IS LAW** (the review's HOLE 1): at EVERY door the death gate
   runs before any flavour/rights test — a dead name's problem is
   death, not permissions — and the bare-name M arm is the executed
   counterexample (a both-arms join kill left the dead row answering
   flavour 1 and it said "read-only" where `push` said the truth). The
   fix is the door's order, never the data.
   **Corollary: one mistake speaks once** (measured after that fix): a
   door whose walk already refused the row says NOTHING ELSE about
   rights. `reserve(&c, 40)` on the join-killed row printed the honest
   tether sentence AND `M wants a &mut borrow: a returned borrow is
   read-only` — for a `-> &mut` row the second line is untrue twice
   (the row was writable, and its problem was death). The cascade
   itself predates phase 15 (identical output for a shared row at
   head), but the fix is this phase's: speak the rights sentence only
   when the row is ALIVE, so a live shared row keeps its pinned
   wording, a live mut row keeps `&c is a read-only lend`, and a dead
   row speaks death alone. Executed survey: this is the ONLY such door
   — `rd(&c)`, `write(1, &c, n)`, `reserve(&mut c, n)` and the bare
   name each speak the tether sentence alone. A following round measured
   the corollary was still broken one way: the RIGHTS sentence at the
   shared-sigil M door is gated on the tether gate, but REGION death is
   decided earlier and elsewhere (`region_open`), so a row whose region
   closed yet whose tether was never captured met
   `this name's region is closed…` + `M wants a &mut borrow: &cb is a
   read-only lend` — untrue twice for a dead WRITABLE row (executed; the
   shared twin behaves identically, and the same stacking exists at head
   for an owned-param row, so this is the corollary incompletely
   applied, not a new defect). The door's liveness question must be the
   SAME question the name doors ask — region open AND gate passed — and
   it speaks rights only when both hold.
7. **Join flavour preservation.** The absolute join KILL stays as
   phase 14 built it; the merge's row bookkeeping must PRESERVE the
   flavour of rows a branch did not touch. The line is the downgrade
   `mvbflag[i] = 1` for entry-level rows (`i < lev`) surviving a branch;
   the fix is local (`if (mvbflag[i] != 2) mvbflag[i] = 1;`). Executed
   proof it matters: with that line alone reverted, an untouched mut
   bind across a branch refuses `push wants a &mut borrow: a returned
   borrow is read-only`; with it, the write runs. A SECOND writer exists
   on the absolute-kill path (`mvjb[j] = 1`, ~:1904) and the review
   PROVED it observable: my ruling that "nothing prints flavour on a
   dead row" was FALSE. That column becomes the row's flavour again at
   the merge restore (`mvbflag[mvn] = mvjb[i]`, ~:1946), so a BOTH-ARMS
   join kill leaves a DEAD row answering flavour 1 - and the one door
   that tests flavour before the gate (the bare-name M arm) told a
   `-> &mut` row "a returned borrow is read-only". Executed:
   `if (t) { let c = idpm(&mut o); } else { let c = idpm(&mut o); }`
   then `reserve(c, 40)` says `M wants a &mut borrow: a returned borrow
   is read-only`, while `push c, 65` on the SAME row says the honest
   `must borrow the same thing on every path (branch at line 7)`.
   RULING (amended): the column stays - the row IS moved - and its
   flavour answer must simply never be reachable. The fix is the DOOR
   ORDER, which is now law rather than observation: **at every door the
   death gate runs before any flavour test**, because a dead name's
   problem is death, not permissions. Pin the join-killed mut row at
   the bare-name M door speaking the tether/join sentence, once.
   Regression pin: an untouched borrow of EACH flavour crossing a branch
   keeps flavour AND life.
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
  `&mut`, reserve bare-name (live + dead-tether halves), ONE exec-family
  bare-name slot (the copy builtins ride the same mark — pin the shape),
  re-lend `&mut c` into `&mut`, both sigils into `&`, static-forever
  writes, owned-param writes (with the after-region refuse), inner-region
  bind + write, loop-body write inside the loop (accept) and after
  (refuse), direct-result B with a mut result + fit-trap half, and the
  shared-sigil-at-M on a mut row (the honest sentence).
- PARAM-TETHER pin (phase 14 pinned none): `fn outer(&mut bb) -> int {
  let c = idpm(&mut bb); push c, 65; return len c; }` runs, and its
  shared-arrow twin refuses the read-only sentence. A param tether
  resolves to row -1 and is untracked-immortal (`bth_alive`'s
  `if (t->row < 0) return j < 0;`) — sound for the phase-14 reasons
  (a param cannot move, rebind or shadow), and `mv_tether_capture` tests
  only `arg->a->kind == NBorrow`, never `.val`, so `&mut` args are
  captured exactly like `&` ones (verified — a capture that skipped
  `&mut` would track writable borrows LOOSELY than read-only ones).
- Pin-corpus traps (measured, so pins are written true): a FIELD at a
  B/S contract needs the sigil (`write(1, &cp.b, n)`; bare `cp.b`
  refuses "a field lends through a borrow"); `reserve(x, n)` SETS the
  len to `n` (a later `len` reads n + pushes, and a bound mut name
  rewrites the SAME header so the caller sees it); a reassign of a bound
  name FROM A CALL says "bind the result first" BEFORE the "keeps its
  target" wording — pin law 6's reassign half to what actually speaks.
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
  refusal, the `check_edit --board` continuation-prompt reclaim gap),
  plus what phase 15's review measured and did not fix:
  - **dead place at M speaks twice** (`[tether sentence] + [the M
    contract wants a live Buf name]`): the walk's gate fires, the
    generic M arm stacks on it. Identical for the SHARED arrow and
    present at head — pre-existing, flavour-blind, and it bounds what a
    place-form pin may assert (Task 1's place pins use a live root).
   - **review 2's HOLE, FIXED in this phase (the new last sentence of law 3), executed at
     both arrows**: the tether capture recorded a
     tether for EVERY lend argument, and a non-empty tether is exactly what exempts a row
     from R3 — so `fn heldm(q G, &mut x) -> &mut buf { return &mut q.b; }` let an unrelated
     argument lend the row immunity, guarded instead by that name: a write after the bind
     region closed COMPILED and RAN, landing in a live unrelated object, and a static as the
     lend argument made the row immortal. The call's argument list cannot classify the row
     (law 3 makes a by-value argument a legal referent, so the caller cannot tell an owned
     referent from a lent one) — the SIGNATURE can, so the capture is skipped entirely when
     the callee has any owned parameter and R3 does the rest. Phase 14 had the read-channel
     form of this escape; phase 15 gave it a write channel, which is why it was findable now.
  - **the read doors ignore the moved flag the write doors enforce**: after `let z = o;`,
    `push o, 1` refuses (`use of 'o' after it was moved`) but `write(1, o, 3)` compiles and
    reads the bytes. Memory-safe (the block is still owned by the region), but the moved-name
    law is stated for stores only. Needs a ruling on the law's wording, not a patch in the
    dark.
  - **the shadow walk saves two columns it never restores**: the
    re-entry save writes `mvrgen`/`mvblp` into `mvssav` (~:2901) while
    the restore loop (~:2913) restores every column EXCEPT those two.
    Static fact; the reviewer could not build a program that reaches it
    (a borrow row is poisoned before a re-entry rebind), verdict
    UNDECIDED. Phase-14 machinery, latent, worth its own look.
