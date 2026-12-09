# Kiln phase 17 plan — a dead PLACE speaks once (the one-sentence law reaches places)

Spec: `docs/superpowers/specs/2026-12-09-kiln-phase17-one-sentence-at-places-design.md`
(`3039a5e` + builder-check amendment committed with this plan). Branch `kiln-17` cut from
main at that commit. Recon `/tmp/opencode/sdd-kiln-17-recon/`; builder-check
`/tmp/opencode/sdd-kiln-17-bc/` — the VERIFIED shape is simD: full diff
`simD.diff`, compiler `build/host/kiln.simD` (sweep with `T2_TOOLS=/tmp/opencode/sdd-kiln-17-bc/build/host`
and cwd = the tree you sweep; sims find `as`/`ld`/`ar` there). RULINGS 3-4 (fill
per-field, per-use) are ZERO CODE — do not touch `own_field_want` or the move printers.

Baselines: suite 471 (195 accept <-> 195 goldens); sh 9; edit-pc 14; `.bss` EXACTLY
69880 (this phase adds NO storage — growth is a STOP); `editk.bin` sha256 `227f09f8…`
37865 B stays byte-identical; `kiln.bin` RE-BASELINES (checker code changes; pre-change
`e690f0bf…` 270347 B); soup seed >= 20261223; `git diff 03eeee7 -- src/kiln/emit.c` stays
empty; literal multiset of `check.c` frozen BOTH directions — and the audit counts `"`
inside COMMENTS: the new predicate comments must contain NO `"` characters.

## Task 1 — the predicate, the nine rides, the pins (one commit)

1. Implement simD VERBATIM (the amendment records why the list is nine, not four):
   the predicate block after `mv_place_root` (`:840`): `mv_bgate_dead_s` (mirrors
   `mv_borrow_gate` :359-374 refusal arms condition-for-condition over the same rows —
   SILENT, reads existing state only, speaker untouched), `place_root_dead_s` (NDot/
   NIndex: own row via `place_name`+`mv_find` non-LIVE, root row — borrow-rooted rows
   answer the gate question, plain rows answer mvstate — plus root `region_closed_s`;
   NVar answers `mv_bgate_dead_s` of its name), `nborrow_target_dead_s` (the same
   question of an NBorrow's TARGET: place under `a2->a`, root row `a2->sym`, region).
   Rides, `&& !pred(...)`: `:1115` LEND door, `:1122` S form, `:1158` B form, `:1229`
   generic M — all `!place_root_dead_s(arg->a)`; `:1346` (`!is_compound_name`) and
   `:1350` (`p->ismut`) — `!place_root_dead_s(a2)`; `:1375`, `:1394` (`(d || bs) && !ok`),
   `:1405` — `!nborrow_target_dead_s(a2)`. NO ride at `:1354`/`:1361`/`:1370` (mv_use
   short-circuits; measured). Do NOT touch `mv_dead_plain_s`, `mv_borrow_gate`, the
   phase-16 gate at :1016, or the sigil/NBorrow law. Bootstrap: gcc AND committed
   `./src/compiler/cc` (the sim's rc-0 receipt is at the builder-check dir).
2. Pins (every `## once:` line number counted from the file's FINAL shape; error pins
   get `## once:` the surviving death AND `## never:` the silenced sentence):
   a. `err_place_b_write_l` — moved struct, `write(1, s.n, 4)`: once the MOVE sentence,
      `## never: B contract` (the spec's headline shape, controller-verified double at
      head).
   b. `err_place_m_reserve_l` — dead place at `reserve`: once MOVE, `## never:`
      `the M contract wants a live Buf name`.
   c. `err_place_s_open_l` — `open(s.b, 0)`: once MOVE, `## never: S contract`
      (stat shares the ride — say so in the comment).
   d. `err_place_m_read_l` — `read(0, s.b, 4)`: once MOVE, `## never:` `M contract wants
      &mut`.
   e. `err_place_userparam_l` — `lendb(s.n)` at `fn lendb(&G s)`: once MOVE, `## never:`
      `this parameter borrows`.
   f. `err_place_useramp_l` — `bufp(&s.b)` at `fn bufp(&b)`: once MOVE, `## never:`
      `borrows a Buf`.
   g. `err_place_usermut_l` — dead place at `&mut` param (`lendm(s.n)`, `fn lendm(&mut G s)`):
      once MOVE, `## never:` `this parameter is &mut` — this pin EXECUTES the `:1350`
      ride (without it, silencing :1346 lets :1350 speak INSTEAD — builder-measured).
   h. `err_place_kind_l` — `lendb(&cs)` dead tethered borrow of the wrong struct
      (builder cell `param_mismatch_dead`): once `borrow 'cs' is dead`, `## never:`
      `wants a G` — the `:1394` ride.
   i. `err_place_region_l` — REGION-CLOSED root place at `write`: once the region
      sentence, `## never:` `B contract` (law 1 covers region death too).
   j. `err_place_split_l` — split-poison terminal (`let q = p.b;` then `write(1, p.b, 4)`,
      live root): once `use of 'p.b'`, `## never:` `a field lends through a borrow`.
   k. `err_borrowdead_b_l` — BARE dead struct-flavoured borrow name at `write`
      (`ctl_bare` shape): once `borrow 'cs' is dead`, `## never:` `B contract`.
   l. `moved_peruse_l` — RULING 4's executing pin: dead `b` used twice in one statement
      (`write(1, b, len b);` after a move): `## error:` the MOVE sentence, deliberately
      NO `## once:` (it refuses TWICE — two illegal uses, two mistakes), comment cites
      ruling 4 and the `fillstrlit` pattern.
   m. `place_live_leindoor_l` — GUARD pin: LIVE borrow field bare at `write` still earns
      the LEND advice ONCE (`## once: a field lends through a borrow`) — silence must eat
      only the dead.
   n. `place_live_parity_a` — ACCEPT: live places at the same doors in their legal
      spellings (`write(1, &p.b, n)`, `bufp(&live)`, user `&G` param with live struct)
      compile and run — gets a golden at bless.
3. Gates (spec Gates, non-close-out part): `make`; cc-bootstrap of `check.c`; suite green
   (471 + 14 new = 485; goldens 196); bless audit ZERO `M`, `A` only for the accept pin;
   parity BOTH directions (196<->196); sh 9; edit-pc 14; `editk.bin` byte-identical
   `227f09f8`; `.bss` 69880 EXACT; `emit.c` diff vs `03eeee7` empty; literal multiset vs
   parent EMPTY both directions (quote-free comments!); the 473-file differential vs a
   PARENT build in scratch (build at the plan commit; capture rc directly, never through
   a pipe): ZERO verdict flips, ZERO stderr changes expected (the corpus holds none of
   the leak shapes — builder-measured), any other DIFF is a STOP; parent A/B: every
   `## once:` place-pin (a-k) FAILS at the parent (it refuses TWICE there), `moved_peruse_l`
   and `place_live_parity_a` PASS at both (laws and guards, not flips).
4. Commit (repo voice, law-shaped subject), push `kiln-17`.

## Task 2 — close-out (one commit, NO board)

Full battery from clean (`make clean && make`, `make host`, `make check`, `make ref` +
check_ref 38/0, kiln suite 485, sh, edit-pc); san pass (NOTES Phase-15 command shape,
2 x 485 runs); soup FRESH seed >= 20261223 (STATE it); bless+audit re-run (zero `M`);
receipts (`size` .bss 69880; `editk.bin` hash; `kiln.bin` NEW hash + cc-determinism
`cmp`); records: `docs/NOTES-kiln.md` Phase-17 block (the law as built — nine rides,
the gate-question predicate, the `:1350` speak-instead trap, the quote-in-comment audit
trap; the ledger — builder-check found simA2 incomplete + the STOP; the DEFERRED list —
the fill and per-use entries CLOSED BY RULING with the ruling text, the NEW by-value
aliasing entry, the `param_barestruct` observation, everything else carried verbatim)
and HANDOVER `0ac.` above `0ab.`. Board legs NOT run here: the controller runs
`check_toolchain.py --selfhost` (re-baselines `kiln.bin` to the receipt hash) and
`check_edit.py --board` afterwards, one at a time. Commit, push.
