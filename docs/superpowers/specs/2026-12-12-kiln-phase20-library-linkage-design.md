# Kiln phase 20 — library linkage: `extern fn`, one shared archive, and the fourteen copies die

## Intent and the why

gap 4 (docs/kiln-ports.md) is the corpus's clearest named gap, and after wave 2 it
is this many lines of duplicated helper: `argz` ships in **14 of 16 ports**, `rec`
in **15**, `msg` in **13** (plus `edit.kiln`), `digits`+`pad` in **3** — 48 helper
bodies in total. Audited at the merged head (2026-12-12, comment-stripped md5 per
body): all 14 `argz` bodies are BYTE-IDENTICAL, all 15 `rec`, all 3 `pad`; the 13
`msg` bodies differ in exactly one place (`mkdirk` names a parameter `p2` — same
body); `digits` has the one real fork, `lsk`'s sign-aware loop vs `wck`/`freek`'s
positive-only one, and it collapses: `while (t <= -1 || t >= 10)` is identical to
`while (t >= 10)` for every non-negative input, and `wck`'s byte counts and
`freek`'s sysinfo kinds never are negative. **48 bodies, five contracts, zero
irreducible disagreements.** A fix to `argz` today is fourteen fixes with a
fourteen-way drift risk; the ports prove the contract exists and enforce it
nobody wrote down.

The owner picked the door deliberately (this session): not source splicing, but
**real linked libraries** — `extern fn` declarations and a `T2DOS` archive
consumed by the shared `ld`. That is the same door that later opens reuse of C
libraries from kiln (the I2C conversation that framed this phase), and it makes
kiln a whole-system compiler: it already emits real `T2OB` objects and speaks
`cc`'s machine ABI; what it lacks is only the ability to NAME what it does not
define.

## Goals

- `extern fn name(&a, int n) -> int;` — a bodiless declaration. The parser
  reuses the `fn` signature parser; the checker files it as a callable with no
  body (like a builtin entry, but type-checked per signature); a call site
  type-checks exactly as a defined `fn` does today. `no such function`
  (check.c:1376) keeps its full authority over names nobody declared.
- `kiln -c` (compile-only): compile one `.kiln` library source to `.s` (then
  through the shared `as` to a real `.o`) — no `main` required, every defined
  top-level function kept (no reachability drop) and exported `.globl`
  (`as.c:1230` already honors it).
- The driver accepts object/archive inputs beside the one `.kiln` source and
  retires `kiln: one source file per program (no separate compilation)`
  (main.c:275) accordingly. Linking is the existing `ld`, whose archive search
  already pulls members on demand and iterates to a fixpoint (ld.c:17-19).
- **The argv contract is linker-enforced, with zero new app syntax.** The
  argv/argc save slots gain symbol names; the library's `arg`/`argc` glue
  references them as undefined symbols instead of baked r9 offsets (the
  glue's offsets live at emit.c:1683,1705-1731; the preamble that defines
  them is emit_arg_save, emit.c:2368, emitted in `main` at 2485 today only
  when the program's own source names `arg`/`argc`, check.c:1056). When a
  build links libraries, the app compile emits the preamble + slots + symbols;
  a library member naming those symbols and linked into an image that lacks
  them meets `ld`'s EXISTING undefined-symbol refusal. Silent breakage
  (library uses argv, `needsargs` never fired) becomes mechanically impossible.
- One shared archive, built by the Makefile from `src/kiln/lib/*.kiln` via
  `build/host/{kiln -c, as, ar}`: `argz.kiln`, `rec.kiln` (the `rec`+`msg`
  record-cap pair), `digits.kiln` (`digits`+`pad`). Bodies are lifted VERBATIM
  from the copies proven identical above; `digits` takes the sign-aware
  superset (goldens prove the byte-identity for `wck`/`freek`).
- **Full migration (owner's scope call): all 16 ports** link the archive and
  drop their inline copies. The ports corpus is the byte-law oracle throughout:
  every port's stdout/stderr/rc stays byte-identical to the C twin, goldens
  untouched (blessed from C only — unchanged law).
- **A pre-migration `.s` baseline is established first, because none exists.**
  `check_ports.py` has no `-S` leg and `tests/ports/asm/` does not exist — the
  16 port apps have stdout goldens but NO assembly goldens. Before ANY
  migration, the phase blesses a `-S` golden for each of the 16 apps (a new
  `tests/ports/asm/<app>.s` set, produced by `kiln -S src/kiln/apps/<app>.kiln`)
  and adds an `--asm` check to the harness. This is the baseline the migration
  diffs AGAINST; without it "review the diff" is unbacked. Each migrated port's
  golden `.s` is then re-blessed exactly once against this baseline, diff
  reviewed (expected: call targets become external symbols; the deleted inline
  bodies move into the linked member).
- **Size is NOT the goal and rootfs will likely NOT shrink — say so up front.**
  Every `.bin` is a standalone flat image loaded from SD (no runtime sharing);
  the helper code costs the SAME bytes whether it came from a source copy or a
  linked archive member, and force-marking the whole prelude when linking can
  make an app that reached only part of it today slightly LARGER. This phase
  buys SOURCE maintainability — 48 duplicated bodies collapse to 5 library
  files, one fix reaches all 16 — and the byte delta is measured per-bin and
  REPORTED (it may net slightly up), not promised as a win.
- A new link-face checker `tools/check_libs.py --pc` (see Gates).

## Non-goals

- **The C-facing direction ships nothing.** `cc` apps consuming `libt2.a` (or
  kiln calling into cc-built `.o`s) is the next phase's story; this phase
  builds and leaves unused the same machinery it grades. One boundary stays
  bright in every record: libraries share CODE; a HARDWARE capability (the
  I2C example) crosses at the KERNEL door — a syscall in all four places plus
  kiln's builtin table — and this phase adds no syscalls.
- **Library functions do not CREATE state their callers cannot name.**
  `kiln -c` REFUSES, loudly with its own sentences: `region`/Buf-creating
  declarations and the `pool`/`reserve` builtins — a library fn may not
  allocate for itself. What IS allowed, and `argz` proves it needed: `push`
  onto a CALLER-OWNED Buf. That works mechanically because the pool cursors
  are architectural fixed r9 offsets (`DCUR 0`/`DGROW 4`, kiln.h:131-132),
  not symbols — the growth path compiled into a library member addresses
  the app image's own pool, whose cost the caller already paid; the caller's
  own code could have done the same push on its behalf. The line is
  ownership, not touching the pool: `push b, 0` lifts verbatim; creating a
  new Buf does not.
- No callbacks (kiln has no function-as-value), no struct types across the
  boundary (word-layout agreements stay documented comments, as `sys.h`
  already does them), no variadics.
- `edit.kiln`'s `msg` copy stays inline THIS phase (first consumer after it —
  keeps `check_edit`'s two harnesses out of the blast radius).
- No kernel, no `cc`, no `as`/`ld`/`ar` changes (goal: zero diff; if a link
  face genuinely needs one, it is a reviewed exception that pulls `make check`
  and `check_link.py --pc` into the gates).
- No `.a` on the rootfs — build-time artifact, PC side only; the card keeps
  shipping finished bins. (Self-hosting library builds is a later story.)
- Wave 3 (`date tz`, `tzlocal`) is untouched; no mask retires.

## Anti-goals

- The prelude never hosts helpers. The `needsargs` landmine is unchanged
  (anything named there recomputes every program's preamble — 191/196 goldens
  moved when phase 18 tried). This phase deliberately puts the tax where the
  demand is: programs that LINK libraries pay the argv preamble, programs
  that don't, don't.
- Nothing crosses the boundary silently. Anything a library needs from
  app-owned runtime state is a NAMED symbol with `ld`'s existing loud refusal
  behind it — the `kargv` pattern is the template for every future case.
- A program that names no `extern fn` emits BYTE-IDENTICAL `.s` to today.
  This is the phase's quiet invariant, and the 198 `tests/kiln` goldens of
  single-file programs are its proof: they must not move by one byte.

## Constraints

- **Port law unchanged**: stdout+stderr+rc byte-identical vs the C twin;
  goldens blessed from C only. Migration changes HOW a port computes bytes,
  never WHICH bytes.
- **Bootstrap**: committed `cc` still builds `kiln` byte-identically —
  `kiln.bin` changes this phase (parser/checker/emit), so the selfhost
  baseline `834dd25a…/272647` is RESTATED at close-out and re-proven on
  hardware at the merge, as always. Kiln's C sources stay inside the subset
  the committed `cc` compiles. `build/ref/cc` still cannot build kiln —
  pre-existing extern gap, ruled not a regression.
- **Freezes restated at phase start, not broken mid-pass**: (1) the
  290-string literal multiset on check.c re-baselines with an explicit,
  reviewed-literal DELTA (new refusals: extern-with-body, duplicate extern,
  extern/builtin name clash, the two `-c` refusals, and the retired driver
  sentence counted out); (2) the `emit.c` diff-vs-`03eeee7` freeze point is
  restated to the phase-start commit — this phase MUST touch emit.c.
- Four-places rule: not exercised (no new syscalls). No absolute addresses;
  r7/r8/r9 model intact — the ABI is not touched: kiln's internal call
  convention already IS the machine convention, so an `extern fn` call is the
  code kiln already emits for an internal call, aimed at a link symbol.
- rootfs accounting at close-out: per-bin byte delta measured and reported
  (expected roughly flat, some bins up from full-prelude force-mark); the
  phase's win is SOURCE lines removed, not bytes.

## Approaches

- **A. Source splicing (`use "lib/x.kiln"`) — considered, not chosen.** The
  checker sees real bodies so no contract can drift, and emit's reachability
  mark (emit.c:2649) makes unused code free. Owner chose against it: it leaves
  separate compilation on the table and is not the door C libraries need.
- **B. Linked objects through `ld` — CHOSEN (the owner).** Real `.o`/`.a`,
  `extern fn`, separate compilation, and the exact seam a later phase walks
  into C. Accepted costs: the declaration-vs-`.o` trust gap (name-checked by
  `ld`, signature NOT — stated as the known limit; the mitigation is that the
  archive is always built from the same source tree by the Makefile, so drift
  is stale-build only), and every freeze restatement at once.
- **C. Prelude standard library — re-raised, rejected** (phase 18's ruling
  stands: the `needsargs` tax moves 191+ goldens for nothing A/B don't give).

## The how, as decided

1. **Syntax**: `extern fn` + the existing signature grammar + `;`. A body
   where the `;` belongs is a refusal. Duplicating a name (extern twice, or
   extern beside a defined `fn` or builtin) meets the existing redefinition
   vocabulary extended to the extern case. Allowed parameter kinds: exactly
   the ones `fn` accepts today (`int`, `byte`, `&`-Buf, `&mut` array).
2. **Checker**: extern entries live where the call path already looks;
   call-site checks are reused untouched. `needsargs` is NOT set by extern
   declarations — the demand travels in the library object, not the app.
3. **Emit**: an extern call is today's internal-call sequence with the target
   label emitted as an undefined global text symbol; nothing about argument
   order/popping changes.
4. **The prelude is NOT re-emitted in `-c`; the app image owns it.** Today
  every function, including the prelude's (`print`/`append_int`/`put_int`/
  `put_chunk`, statics `pnum`/`wscratch`), is stamped `.global` (emit.c:2483)
  and `ld` refuses a second global definition — so if `-c` emitted the prelude
  too, EVERY link would meet `ld: duplicate symbol` on `print`. The rule:
  `-c` compiles the prelude's source for the checker (so library code may CALL
  `print`/`put_int`, and `pad` may reach `put_int`) but NEVER defines it; those
  names stay undefined text symbols in the member. The APP resolves them: when
  a build links ANY archive, the app compile force-marks the WHOLE prelude (all
  four fns and their statics, `pnum`'s pool glue included) — not just what
  `mark_fn` reaches from `main`, since the app cannot know which prelude names
  its pre-built members call. One image, one prelude, always app-defined. This
  is what keeps `pad` liftable verbatim.
5. **Library mode (`kiln -c`)**: no `main`; all NON-prelude defined functions
  emitted and `.globl`-ed; no entry glue, no pool. `arg`/`argc` glue compiles
  against the slot SYMBOLS. Open mechanism, left to the builder below: the
  bounds/fit trap message areas are also app-image state — either library
  objects carry their own message data through ordinary T2OB data relocations,
  or the same symbol pattern (app provides, `ld` enforces) applies. Both
  satisfy the anti-goal; pick after probing what T2OB data relocations do.
6. **Driver**: `kiln [flags] app.kiln [objs/archives...] -o out.bin`, plus
   `-l NAME` resolving against the build's lib directory (exact flag/dir
   naming left to the builder, mirroring `cc`'s driver shape). RULE (owner's
   simplification): the app compile enables the argv preamble + symbols
   whenever the build links ANY library input. Programs that link libraries
   but never use argv pay ~two words + four instructions; every migrated port
   uses `argz` anyway.
7. **The archive**: one member per library file (`argz`, `rec`(+`msg`),
   `digits`(+`pad`)); `ld`'s iterative search handles inter-member references.
   Members are all-or-nothing: if a `msg`-only user visibly drags dead `rec`
   weight into a bin, split the member — measure first.
8. **Migration order** (cheapest proof first): `mvk`, `rmdirk` → `rmk`,
   `mkdirk` → `lsk`, `freek` → the ten wave-1 ports. Per port: drop inline
   copies, declare externs, link, prove `--pc` byte-green with stdout goldens
   byte-untouched, re-bless the port's golden `.s` with a reviewed diff.
9. **Gates**: everything at the phase-19 close-out, re-measured (ports `--pc`
   228/0, board legs at the merge, `check_ref`, `make check`, san, soup fresh
   seed, bless audits inert), PLUS `tools/check_libs.py --pc` with at least:
   declared-but-absent symbol → `ld` refusal (receipt pinned); extern with a
   body refused; duplicate extern refused; `-c` refusals (allocation, `main`
   not needed — a positive face); a toy app linked against `libt2.a` producing
   byte-identical output to its inline-copy twin (the end-to-end contract
   test); an unused member NOT in the image (size proof); the argv symbol face
   — a library naming the argv symbols linked into a preamble-less image
   refuses loudly (constructed deliberately); and the new `--asm` port golden
    set green (all 16 `.s` baselines reproduced, then post-migration reviewed).

## Out of scope (recorded, not answered)

C-facing linkage (both directions' typing story); pool symbols for allocating
libraries; the declaration-vs-`.o` SIGNATURE check (a build-time idiom, maybe a
`.kiln`-side audit tool — named, not answered); `edit.kiln` migration; which
bins the rootfs boots (owner's); wave 3's names; self-hosted library rebuilds
on the card.

## Left to the builder

Symbol names and T2OB section choices for the argv slots (and the trap-area
choice in item 4 — probe first: `nm`/`objdump` on existing `.o`s, ld's
undefined-DATA-symbol path); whether `as` needs its forward-reference story
verified for `bl` to an undefined `.globl` (cc objects already prove the
pattern — confirm, expect zero diff); the literal-delta list for the multiset
re-baseline (reviewed as a batch at first landing); suite/parity count
statements once the new corpus exists; `-c`/`-l` naming.

## Builder-check answers (this round)

A fresh builder read the first draft and asked three things; all are settled here,
no owner question remains.

1. **What happens to the prelude in `-c`, and can `pad` ship in `digits.kiln`?**
   Resolved by item 4: the prelude is the app's, never re-emitted by `-c`; its
   names stay undefined text symbols resolved from the app image, which
   force-marks the WHOLE prelude whenever a build links an archive. This closes
   the `ld: duplicate symbol` hole (`.global` on `print` in every object) AND
   keeps `pad` (which reaches `put_int`/`pnum`) liftable verbatim.
2. **Does the `-c` refusal catch `push` — is `argz` migratable at all?** No.
   The non-goal is about a library CREATING state, not touching the pool: the
   cursors are architectural fixed r9 offsets (`DCUR`/`DGROW`), so `push b, 0`
   on a caller-owned Buf compiles and runs against the app's pool exactly as the
   caller's own code would. `argz` lifts verbatim; the `-c` refusal list is
   `region`/Buf-creating declarations and the `pool`/`reserve` builtins only.
3. **The ports' golden `.s` files do not exist.** Confirmed — `check_ports.py`
   has no `-S` leg. Resolved by the new pre-migration goal: bless a `kiln -S`
   golden for all 16 apps into `tests/ports/asm/` and add a harness `--asm`
   check BEFORE migration, so the migration diff has a real baseline to review.
   (And the same audit corrected the draft's "rootfs will shrink" claim: bins
   are standalone, so bytes are flat-to-up, and the phase's true win is source
   deduplication, stated plainly in Goals and Constraints.)
