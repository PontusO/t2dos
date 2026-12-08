# Kiln phase 12: deep adoption - a `-> T` return takes its fields with it

## Summary

Phase 11 recorded the hole honestly: a `-> T` (owning struct) return that
executes with a region open copies only the struct's WORDS into the
caller's destination - every field header, and every block those headers
name, sits in the callee's DCUR bumps and dies at the return's rewind. The
caller gets live doors onto freed pool words: garbage lengths, zero traps,
silent aliases, OOM through clone-deep. The recon proved the checker CANNOT
close this statically - word provenance is not expressible: a split of a
param's field and a region-built name present identical table state (dep is
bind-region, not block-floor), and a revival `q.b = z;` recolors a param's
door with a dying word. It also proved the runtime ALREADY has the design:
a `-> buf` return skips the rewind ("builds in the caller's region"), a top
level `-> T` return rewinds nothing, and DGROW is the rewind-proof zone the
growth ladder and clone-deep already commit to. So the cure is completion
of the escape story, not a new refusal: **`-> T` returns that execute under
an open region DEEP-ADOPT - each owning field of the returned value is
copied into a committed header + block before the rewind, and the
destination's field words are rewritten to the fresh headers.** No verdict
changes: every program that compiles today keeps compiling and becomes
actually safe (kilnown's hole-riding legs, `ownnamed`/`owngrown`/
`ownretlit`/`ownfall`, all become correct rather than tolerated). The cost
is O(field bytes) per nested-region owning return - and the zero-cost
escape stays exactly where it always was: return at fn top level. Prelude,
kernel, runtime words: untouched; this is emit-only.

## Design

### The law (what happens)

1. **The hole, pinned as motivation.** A `-> T` return with a region open
   at the return site rewinds the callee's DCUR past the returned value's
   field headers (and their blocks); the destination's copies of those
   words then name pool memory the next bump re-claims (and zero-fills).
   The recon's reproductions (garbage len, `kiln: index out of bounds`,
   silent alias through `push`, OOM through clone-deep, second live name
   through a split) become EXECUTED PINS of the fixed behavior: same
   programs, right values, no corruption.
2. **Deep adoption.** A `-> T` return whose emit performs its unwind
   (i.e. a region is open at the return - the exact condition under which
   `emit_unwind(0)` is not a no-op) first walks the DESTINATION struct's
   owning fields. Per field, ONE DGROW commit of `12 + cap` bytes
   (CLOSE-OUT MARK: shipped as `12 + ceil(cap/4)*4` - the raw `12 + cap`
   was the Task 1 review's CRITICAL: `reserve(&mut g, 3)` lands
   len == cap == 3 EXACTLY, so the `ceil(len)` word-copy's padding wrote
   past a raw cap-sized block onto the PREVIOUS commit's first byte, a
   neighbouring fresh header's len; the identical flaw pre-existed in the
   clone recipe - proven on a compiler rebuilt from base `e8cfbe7` - and
   the fix wave rounded BOTH sites, pinned by `adoptspill`/`clonespill`)
   (fit test `DGROW - need >= DCUR`, the bump's own arithmetic - equality
   fits; the fresh header contiguous with its block, header first), then
   the header triple and `ceil(len)` words of bytes are copied in, and
   the fresh header address is stored into the destination's field word.
   CAP-SIZED allocation is mandatory (cap rounded UP to a word per the
   close-out mark - strictly more than cap, so the law stands): a
   len-sized block wearing the source's cap lets the next direct `push`
   (unchecked while len < cap) write past the committed block.
   - A SEEDED-EMPTY field is skipped, judged on the HEADER, not the word:
     the builder-check proved a destination field word is never raw 0
     (`emit_sret_bind` seeds real `{0,0,0}` header addresses before the
     bl), so the skip predicate is header `len == 0 && cap == 0` - an
     untouched seed whose header lives in the CALLER's region and stays
     live exactly as long as the destination's own words. Anything else
     copies - crucially INCLUDING `clear p.b; return p;` under a region
     (len 0, cap > 0: the header still names a live block, and skipping
     it on len alone would re-open the hole in a brand-new shape).
   - NO "already committed" optimization: a runtime `word >= DGROW` test
     is UNSOUND (fresh DCUR bumps fit while `new DCUR <= DGROW`, so live
     region words can sit at addresses a later commit drops DGROW below).
     When the leg fires, every non-seeded field commits - even if inner
     already adopted it (see law 3: a documented double-commit, never a
     wrong word).
   Nested owning structs recurse (their bytes ride the destination copy;
   their fields deep-adopt the same way); non-owning nested data is plain
   value bytes and travels untouched. The source words die with the
   rewind as before; the caller's struct is the SOLE owner of the fresh
   blocks - deep adoption aliases nothing (the same alias-free argument
   as clone-deep).
3. **When nothing fires (byte identity).** Returns with no region open
   (`emit_unwind` no-op) emit EXACTLY today's code - the top-level shape is
   the zero-cost escape and stays byte-identical. So do fns whose returned
   def does not own (`def_owns` false), `-> buf` returns (the no-rewind
   mechanism already transfers the header word into whatever region the
   caller binds - correct ownership today), and every borrow return (the
   escape law already confines them). FORWARD RETURNS FIRE THE LEG TOO
   (builder-check: the draft's exemption was FALSE, reproduced at runtime)
   - inner's adoption decision is inner's OWN lexical region: `fn mkm() ->
   P { return P { 1, fb() }; }` (top level, never adopts) called from
   inside the caller's region leaks the stale words straight through, and
   the checker composes the pair with no region condition. The hook sits
   where all three arms (named copy, literal build, forward) merge, before
   the shared `emit_unwind(0)`, so `regn > 0` fires there too; when inner
   already adopted, the field commits a SECOND time - correct (the first
   copy's words are copied like any source), one extra header+block in
   that shape only, the unsound alternative being the runtime skip above.
   Fire-test ORDER is `def_owns` first, THEN `regn > 0` - stated because
   non-owning `-> T` returns under regions exist in the corpus (retvalue
   family) and must stay byte-identical, never merely value-identical.
4. **The checker says nothing new.** Ownership, poison, the travel guard
   (law 4c) and the liveness family are UNCHANGED: the bug was never an
   ownership error - the doors were live and now they are truthful. No new
   error message exists in this phase.
5. **Leak model grows (documented).** Each deep adoption commits one header
   + one block per owning field to the DGROW zone, which no rewind ever
   reclaims - the exact entry clone-deep already documents. A loop that
   adopts a 300-byte-field struct per pass consumes 300+12 bytes per pass
   until `pool()` re-anchors (CLOSE-OUT MEASUREMENT at head `7ee0526`,
   pool-threshold bisection on the executed `adoptloop` shape with a
   cap-256 field: minimal fitting pool 6112 B at 20 passes and 9032 B at
   30 -> (9032 - 6112) / 10 = 292 B/pass; an independent second pair 15456
   B at 52 and 18088 B at 61 -> (18088 - 15456) / 9 = 292.4 B/pass; so the
   loop pays `12 + cap` = 268 committed to DGROW per adopted field per
   pass PLUS 24 B/pass of bind-destination + seed region bumps the loop's
   own region never reclaims until it closes - the 300+12 figure is the
   committed half only); this is the same documented model, pinned by
   an executed loop-adoption pin (values right every pass, pool healthy
   after).

### Codegen (how it lands)

- Hook: `emit_ret_value` (check-side `ret_value` unchanged), at the point
  the three arms merge, after every destination word is final and BEFORE
  the shared `emit_unwind(0)` - at that moment the destination's field
  words still point into live callee memory. The destination was bumped by
  the CALLER before the `bl`, below the callee's region mark, so neither
  the unwind nor anything else touches it; nothing after the hook writes
  destination words (verified: the epilogue only pops). The predicate is
  SHARED with the unwind, not duplicated: a tiny `unwind_pending(to)`
  helper (`to < regn`) used by `emit_unwind` and the fire-test - one
  predicate, two users, byte identity by construction.
- Recipe: the COMMITTED-HEADER SHAPE IS NEW ASSEMBLY (builder-check: the
  draft's "reuse the clone recipe" was FALSE - `emit_clone_buf` bumps its
  header from DCUR, which is right for clone and fatal here; push-growth
  and `reserve` commit blocks only). One field's deep-copy: single DGROW
  commit of `12 + cap` (CLOSE-OUT MARK: shipped word-rounded,
  `12 + ceil(cap/4)*4` - see the law-2 mark) (one fit test), header
  triple in, `ceil(len)` words
  via clone's word-copy pattern, destination word rewritten. The WALK is
  the reusable part: clone-deep's field recursion + offsets, destination
  slot reload. Label budget per field (`labn` uncapped); seed-first
  discipline never violated (the leg only REWITES destination words after
  fresh copies). Budget this as write-and-review NEW assembly, not wiring.
- Register discipline: everything clobbered is parked on the stack across
  any `bl` (the phase-11 discipline; read the -S before qemu).
- The fire-condition is the SAME predicate `emit_unwind(0)` uses to decide
  it does work (a region is open at the return) - not a second, slightly
  different test. One predicate, two users, so "no unwind => no copy" holds
  by construction and byte identity is structural.

### What the existing paths must keep doing

- **Byte identity where the leg does not fire**: all goldens of programs
  without an owning `-> T` return under a region are UNTOUCHED (CLOSE-OUT
  MARK: true for the LEG - the moving set is exactly ownretlit/ownnamed/
  owngrown/ownfall - but the fix wave additionally moved SIX base goldens
  (`clone` `clonealias` `deepclone` `splitclone` `retbuf_surface`
  `shapes`): the same cap-rounding flaw PRE-EXISTED in `emit_clone_buf`,
  reproduced identically on a compiler rebuilt from base `e8cfbe7`, and
  the reviewer ruled BOTH sites fixed - those six are a bug fix reaching
  every clone of a cap % 4 != 0 buf, not leg fallout). The moving
  set is MEASURED by the builder-check (ownretlit, ownnamed, owngrown,
  ownfall; kilnown is output-only, no golden) and CAPPED: a golden outside
  "fns returning a `def_owns` struct with a region open at the return
  point" that moves = wider-than-spec = STOP. Measured NOT to move despite
  looking like shapes: ownsurface, ownborrow, ownleak, ownrebind (their
  `-> P` returns are all at fn TOP LEVEL - and ownleak's pinned pool math
  actually REQUIRES top-level fields to stay region-claimed); retvalue,
  retlit, retelem, ret_fieldplace, ret_paramfield, argplace, kilnrun
  (non-owning defs - safe only because the fire-test checks `def_owns`
  first).
- `editk.bin` stays `227f09f8` (recon measured: `edit.kiln` contains no
  `-> Struct` return at all - the dogfood is not at risk and must not
  change).
- `tests/sh/kilnown.kiln` is NOT rewritten: its hole-riding `mkp` leg
  becomes genuinely safe and its outputs must match the EXISTING
  `kilnown.out` unchanged - proof that deep adoption is semantically
  invisible to correct programs.
- All 307 verdicts unchanged (this phase flips NO accept to refuse and
  back): suite grows by pins only. `check_ref` 38/0; frozen surfaces
  untouched (kernel, cc, edit.c, prelude, tests/edit/**, pre-existing
  `golden/*.s` except the measured moving set); cc-subset C in `src/kiln`.
- Phase 11's guard stays complementary: a struct with a DEAD door still
  refuses to travel (that is an ownership fact); a stale-but-live door no
  longer exists to worry about because adoption re-homes it.

## Testing

- `tests/kiln/check_kiln.py` - the recon's classes become EXECUTED
  accepts with truth-after-churn: the pre1 shape (field built in callee
  region, churn between return and read) prints the right values;
  fill-from-`-> buf`-name under a region (class p2) right; fresh-literal
  under a region (class p3) right; nested-struct adoption (class p9)
  right; churn-then-`push` through the adopted field writes the fresh
  block, not the churn buffer (kills the silent alias); split over an
  adopted field then churn (class 7a) right; clone-deep over an adopted
  struct (class 7b) no longer OOMs, values right; whole-struct move of an
  adopted struct right; the revival-return shape (`q.b = z; return q;`
  under a region - the recon's k3) right, and the caller cannot observe
  the copied-away block (param moved; a split beforehand is refused by the
  travel guard - pin that interaction).
- Zero-cost pin: the top-level (no region) shape stays byte-identical
  (its golden is in the UNMOVED set).
- Forward-return pin (the builder-check's program, now expecting truth):
  top-level literal-returning `-> P` called from under a region prints the
  RIGHT bytes after churn - the leg's forward arm is load-bearing; plus a
  double-commit shape (inner ALSO nested-region: both adopt) - values
  right, documented double leak.
- Seeded-empty pin: returning a literal with an UNFILLED... seeded owning
  field under a region: the caller reads len 0 (seed header survives,
  skipped) and can PUSH into that field successfully (it grows through the
  ladder onto committed ground) - pinning the law-2 skip choice.
- `clear p.b; return p;` under a region, then push through the adopted
  field: values right - the `len == 0 && cap == 0` skip must NOT fire on a
  cleared field (the builder-check's new-shape warning, pinned).
- Loop-adoption pin: adopt across passes, values right each pass, pool
  healthy after (leak-model evidence, measured, into NOTES).
- Goldens: moving set exactly as above (measured, listed per commit);
  everything else ZERO M; `--bless` then the bless audit EMPTY with
  accept<->golden parity both directions.
- `tests/sh`: kilnown.kiln and kilnown.out UNCHANGED (prove by git diff
  empty) and `check_sh.py --pc` green - the semantic-invisibility pin.
- Gates: `make`, suites, `make check`, `check_ref` 38/0, san, soup FRESH
  seed (>= 20261218), board legs at close-out (standing go-ahead):
  `check_toolchain.py --selfhost` (kiln.bin hash WILL differ from
  c99773ae - the compiler changed; selfhost must prove the board rebuilds
  it IDENTICAL) and `check_edit.py --board`.
- Rebuild hygiene (recon landmine): `build/host/kiln` can be stale against
  merged sources - every measurement runs `make` first.

## Out of scope

- Any checker verdict change (no new refusals this phase; a static
  provenance law is NOT attempted - the recon proved the information is
  not statically reachable, k2-vs-p3 and k3 stand as evidence for whoever
  revisits).
- Adoption for borrows (`-> &T`/`-> &buf` stay confined by the escape law)
  and for `-> buf` (already correct: the header word transfers into the
  caller's currently-open region, and the binding's region owns it).
- Copy elision or provenance-based skipping of the leg (always copy when
  the leg fires; a smarter skip needs the very provenance the checker
  cannot have).
- The deferred list carried forward: returned-borrow consumption law
  (both kinds), table capacity economy, `check_telnetd` exposure, b2a
  one-arm leniency.
