# the kiln ladder: how far can kiln go, measured

The owner's question, asked at the start of phase 21: how far can we take
kiln, can it be a viable replacement for C. This phase is the first probe
that answers it with numbers instead of vibes: `kiln -O` built as the
instrument, every shipped port benched against its C twin, and every
unported tool counted for what it actually needs.

**The verdict up front.** At this head kiln is a viable replacement for C
at the application-tool rung, and the measurement says it is close. All 17
app ports compile with `kiln -O`; the 16 `-lt2` ports answer byte-identically
to the goldens blessed from the C tools (228 cases, `check_ports --pc --opt`)
and the 17th, edit, is graded behaviorally plain-only by `check_edit`
(14 cases). On the board, `kiln -O` runs the port-shaped
workloads in 0.89x cc's plain time, meaning faster than cc without
optimization, at 1.83x cc `-O`'s time and 5.55x cc `-O`'s text size (the
kiln-23 board re-run, 2026-12-15; qemu says 0.82x and 2.30x; the board is
the authoritative timing). The
distance to "replace C completely" is three named, sized things, and they
are not the keywords the language lacks: cc's promote-grade register
allocation on the emitter side (that is the 1.85x board time gap; PHASE 23
RESTATEMENT: promote shipped on the `-O` face at kiln-23 - 82 slots in 49
windows, same-session time-neutral, app `.s` -10.5% - and the board
re-measurement has since ANSWERED on the shipping face: 1.83x,
time-neutral on silicon, so the shipped promote did not move the gap and
what is left of this lever is no longer a named cause - a fresh causal
probe, not more allocation, HANDOVER 0ai. PHASE 26 MEASURED (2026-12-20,
probe-only, nothing shipped): the speed probe legA26 priced the 1.83x -
it sits in each twin's ONE hot loop (band deltas +-5 ms outside), paid
as near-uniform per-iteration overhead (Kcal: kiln -O's own model loop
runs at 117.6 MHz vs cc -O's 149.0, 79 percent, before any shape is
carried); isolated-shape card bounds rank spill, loop addressing and
trap guards as the top three, no shape owns a proven share (bounds only,
cap law); LEG B's marginal pairs then priced shares NET of cc's own
cost (every trigger NOT-ISOLATING - cc pays 28-72% of each; the excess
ranking puts byte/word RMW widths and loop addressing on top and spill
near the bottom; hexfmt and wordfreq leave 31-59 cyc/iter uniform
unpriced after every carried shape is paid - the measured uniform
overhead is the named target); the follow-up speed phase gates at 1.0
percent of the card total or dies, HANDOVER 0al.), and PHASE 27 PASSED
that gate (2026-12-24, HANDOVER 0am.: emitter rule 19 "bump" ships on
the `-O` face only, strength-reducing hot-loop array addressing into
register cursors, and the card twin total drops 1.97 % against the
1.0 % floor in the gate session; the three hot bands the rule REFUSES
(argwalk 7714, hexfmt 6673, wordfreq 7286 ms, LEG A band prices) are
the named next lever),
the syscall surface exports that stand between kiln and 13 of the 19 unported
tools
(one plumbing phase), and two storage shapes (file-scope data segments,
arrays of owning structs) that stand between kiln and `sh` and between kiln
and any toolchain rewrite. The toolchain itself uses 0 `switch`, 0 `goto`
and 0 function pointers: what kiln lacks, that code does not miss; its real
walls are float (29 sites) and globals (96 lines). The kernel is out of
scope by ruling. Every number below cites its source file. The four board
legs ran and passed at close-out (receipts: NOTES board section, HANDOVER
`0ag.`): every byte of this program now has hardware behind it - sizes by
the card's own IDENTICAL rebuilds, behavior by 178 on-card A/B cases, and
the matrix below by its own on-card timing run.

Source shorthand used throughout:

| cite | file |
|---|---|
| NOTES | `docs/NOTES-phase21.md` (fingerprint table and adjudication: Task 0; Stage A: Task 3 and its fix round; Stage B: Task 4; the matrix: Task 5) |
| COUNT | `docs/kiln-census.md` |
| T3, T4, T5 | `task-3-report.md`, `task-4-report.md`, `task-5-report.md` under `.superpowers/sdd/2026-12-12-kiln-phase21-measured-probe/` |
| PORTS | `docs/kiln-ports.md` |
| spec | `docs/superpowers/specs/2026-12-12-kiln-phase21-measured-probe-design.md` |
| ladder probe | `/tmp/opencode/ladder` (uncommitted scratch, one build each, run at this head) |

Every size number in section 1 is a PC assembly size graded by
`tools/check_kiln.py --opt-asm`. Every time number in section 2's first
table is a qemu-arm/`host_linux` timing; the board's own timing table is
recorded below the caveats. Behavior is graded on `-O` binaries at the
binary level (`check_ports --pc --opt`) AND on hardware: the four board
legs ran at the phase-21 close-out and all passed - `--selfhost` seven
tools byte-IDENTICAL on the card (kiln at the restated baseline
`fd3ad433...`/333727), `check_ports --board` 178/178 on-card A/B,
`check_edit --board` 16 cases, `bench_kiln --board` digests equal across
all builds on the card. The kiln-23 shipping face re-ran its three
outstanding legs on 2026-12-15, all PASS: section 2's board matrix and
register item 1 carry the receipts.

## 1. What `-O` did

`kiln -O` is a post-pass over the emitted assembly (spec goal 1): Stage A
mirrors cc's `peep()` rule set, Stage B mirrors cc's `trimframe`, plus one
approved addition (tor9, below). Flag off, the emission path is untouched
code: the frozen face stays frozen.

The 17-app ledger, `.s` bytes, plain / after Stage A / after A+B (NOTES
Task 3 fix round and Task 4):

```
  catk          10330     9829     9829   B +0.00%
  cmpk          48056    44134    44070   B -0.15%
  cpk           30411    29059    29059   B +0.00%
  echok          8845     8560     8560   B +0.00%
  edit         179103   155256   153484   B -1.14%
  freek         17523    16896    16820   B -0.45%
  grepk         56708    50961    50689   B -0.53%
  headk         27344    24635    24603   B -0.13%
  hexdumpk      20024    18518    18518   B +0.00%
  lsk           44673    40718    40482   B -0.58%
  mkdirk        27330    25341    25309   B -0.13%
  mvk           12106    11960    11960   B +0.00%
  rmdirk         7913     7678     7678   B +0.00%
  rmk           35610    32279    32151   B -0.40%
  tailk         35422    31880    31848   B -0.10%
  wck           35070    30950    30918   B -0.10%
  writek        20117    19113    19113   B +0.00%
  app ledger   616585   557767   555091   A -9.5%, B -0.48%, total -10.0%
  corpus      3074907  2891508  2864626   A -5.96%, B -0.93%, total -6.84%
```

The app ledger is 616585 to 555091 bytes, -10.0%; the corpus line adds the
199 goldened cases and 12 optcases. The seven `B +0.00%` apps are the
app-mode `-S` face: their single `main` carries the argv glue, which refuses
the trimframe anchor; the shipped `-lt2` binaries have no glue in the member
and do get the main SHRINK, graded behaviorally by `check_ports --pc --opt`
(T4). Stage A did the work (-9.5%); Stage B adds -0.48%.

Phase 24 restatement (2026-12-15, HANDOVER 0aj., NOTES-phase24 CLOSE): the
size-axis probe shipped optk rule 17, the sz==0 frame-pointer pair dismantle
(`fp17`, the trim DROP arm, SIZE set - fires `-Os` AND `-O`, never plain, so
plain bytes stay byte-frozen). It moves one app file: edit.s loses 2 pairs
(`tlen`, `sels`), 48 B a face, fully attributed to KOPTFIRE 17. The `-Os`
ledger is 555091 -> 555043 B and the `-O` ledger 551676 -> 551628 B (the
`-O` number measured by `check_kiln --opt-asm` at close-out). The ladder's
size face entry for the compiler itself, `root/bin/kiln.bin`, restates to
396211 B, sha256 `3232829e8f6fa79a...`: forced committed-cc double build,
byte-identical; `root/bin` is gitignored, so this line plus the NOTES CLOSE
section and HANDOVER 0aj. are the receipt.

Phase 25 restatement (2026-12-18, HANDOVER 0ak., NOTES-phase25 After-rule
section + CLOSE): the dead-trap probe shipped optk rule 18 (`dead_traps`,
SIZE set - fires `-Os` AND `-O`, never plain): it deletes trap checks the
loader walk proves can never fire and the raise tails that die with them.
Apps `-Os` gives up 19 dead site pairs + 4 orphan tail blocks = 454
encoding B against the pre-registered 167 B gate floor (PASS, 2.7x, every
removed line attributed); the `-Os` ledger is 555043 -> 552766 B (-2277 B
of `.s`). The `-O` face fires nothing on today's corpus (its dead sites sit
in `main` too), so its ledger stays 551628 B and its whole probe corpus is
byte-identical (digest `6a2a674b` unmoved). The ladder's size face entry
for the compiler itself, `root/bin/kiln.bin`, restates to 414263 B, sha256
`1549717ff7f3b38d...`: forced committed-cc double build, `cmp` clean;
`root/bin` is gitignored, so this line plus the NOTES CLOSE section and
HANDOVER 0ak. are the receipt.

Phase 27 restatement (2026-12-24, HANDOVER 0am., NOTES-phase27 task 5
close-out): the speed rule shipped emitter rule 19 "bump" (the `-O`
speed face only - plain and `-Os` bytes are unmoved by construction):
hot-loop array addressing is strength-reduced into compiler-synthesized
cursor slots (slot = base + index*stride, formed once at loop entry,
bumped beside the index at the latch), the bounds guard stays verbatim
on the REAL index, and the `@prom` channel's `c` flag wins a promote
register for a hot cursor while every pre-existing slot's decision
stays pinned (233 zero-stamp corpus files byte-identical; the drift
inside firing functions is the disclosed rule 14 promote re-decision
envelope, attributed per shape). The phase-26 pre-registered card gate
(1.0 % of the twin total, re-timed in-session) came back PASS: card
session `gate27-20261224-012829` baseline 83038 ms rule 81406 ms, drop
1.97 % (cut 1632 ms vs the 830 ms floor), band evidence roll -1508 ms
and scan -338 ms, the law 2 trap programs byte-identical on-card,
digests equal on every leg; archives at
`tests/probes/speed27/gate27/`. The `-O` apps ledger moves 551628 ->
552264 B (+636 B, +0.1153 %, inside the +0.5 % size ceiling) and the
`-Os` ledger stays 552766 B. The ladder's size face entry for the
compiler itself, `root/bin/kiln.bin`, restates to 435011 B, sha256
`471365d28db15fff...`: forced committed-cc double build, `cmp` clean,
and now the card's own face (selfhost re-baselined there, seven tools
byte-IDENTICAL); `root/bin` is gitignored, so this line plus the NOTES
close-out section and HANDOVER 0am. are the receipt. What the rule left
on the table, priced: the three twins whose hot loops REFUSE it -
argwalk 7714 ms (zero stamps, no indexed bump), hexfmt 6673 ms
(multi-latch forms), wordfreq 7286 ms (nested loops).

Phase 28 restatement (2026-12-26, HANDOVER 0an., NOTES-phase28): the
honesty sweep - not a speed or size phase, and it moves no accepted
byte: all nine bugs of `Claude-review.md` are refused or cured on the
error paths (numbers/strings past the lexer's word, the `kL`/`kargc`/
`kargv` and builtin fn names, seven-plus name-fed message buffers, the
INT_MIN fold, statement lines, far frame slots, emit corpses). The
ladder's compiler-face line restates to `root/bin/kiln.bin` 438611 B,
sha256 `c449d533226a12ab...`: forced committed-cc double build, `cmp`
clean, the card fetched back byte-identical and selfhost re-baselined
there (seven tools IDENTICAL). The port face is untouched: apps,
`editk.bin` and the 228-case A/B all unmoved - the sweep made the
compiler no stronger at codegen and strictly harder to lie to.

Phase 29 restatement (2026-12-25, HANDOVER 0ao., NOTES-phase29): the
direct-store assignment. Under `-O` and `-Os` a scalar `x = expr` stores
straight to its slot, where the old shape parked the slot address across
the right side and so kept hot-loop variables out of promote. Board twin
total for `kiln -O` is 75796 ms against 45245 ms for `cc -O` (1.68x;
phase 27's gate run had 81406 ms, a different session). The `-O` apps
ledger moves 552264 -> 532112 B and the `-Os` ledger 552766 -> 538847 B.
Plain bytes are unmoved. `root/bin/kiln.bin` restates to 438999 B, sha256
`d218cd5c7e0e65b8...`, selfhost-checked on the card.
Step 2 of the same phase (promote by span, `-O` only): promote counts
loop depth once per loop head, lets a variable that is never live across
a call use the r5/r6 hazard registers, and shares one register between
variables whose spans do not overlap. Board twin total for `kiln -O` is
63142 ms against 45261 ms for `cc -O` (1.40x). The `-O` apps ledger moves
532112 -> 528949 B; `-Os` (no promote) stays at 538847 B. Plain bytes are
unmoved. `root/bin/kiln.bin` restates to 442679 B, sha256
`50522b31902d38f3...`, selfhost-checked on the card.

Phase 30 (tidy sweep rules 20 to 29 after promote, loop turn rule 30,
`xdead` across labels): board twin total for `kiln -O` 63142 to 42873 ms,
0.95x `cc -O`. App assembly `-O` 528949 to 490674 B. `root/bin/kiln.bin` is
built with `cc -O` from this phase on (code 377538 to 241700 B) and restates
to 337377 B, sha256 `dc066293a9250841...`, selfhost-checked. Details in
`docs/NOTES-phase30.md`.

Phase 33 (size: promote on both `-O` faces, rule 31 direct `[r9, #N]` access,
rule 32 one shared `kLsys` kernel-call helper per file, rule 33 `movs` for
small constants, rule 34 branches without `.w`): linked code of the 17 apps
`-O` 97624 to 79188 B, `-Os` 101918 to 78054 B, so `-Os` is the smaller mode
again. Board twin total for `kiln -O` 42873 to 41147 ms, 0.91x `cc -O`; twin
code 19338 to 14860 B. `root/bin/kiln.bin` restates to 341693 B, sha256
`6cdbc2aecbb71c4d...`, selfhost-checked. Details in `docs/NOTES-phase33.md`.

Phase 34 (`-O` only: rule 36 sends a bounds check through a relay so the
index copy leaves the hot path, rule 35 folds an `r9` address that is read
more than once): board twin total for `kiln -O` 41147 to 39951 ms, 0.88x
`cc -O`; hexfmt is level with `cc -O` now, argwalk 1.13x. Apps at `-O` grow
102 B, `-Os` is unmoved. `root/bin/kiln.bin` restates to 348597 B, sha256
`15e09eeb0639f239...`, selfhost-checked. Details in `docs/NOTES-phase34.md`.

Phase 35 (argwalk: the `arg()` scan reordered so the loop turn takes it,
the loop turn accepts an exit the thread rule moved, rule 37 drops bounds
checks a counting loop makes needless): board argwalk 6418 to 5805 ms,
1.13x to 1.03x `cc -O`; twin total 39337 ms, 0.87x `cc -O`.
`root/bin/kiln.bin` restates to 352013 B, sha256 `16079bed70480587...`,
selfhost-checked. Details in `docs/NOTES-phase35.md`.

Phase 36 (the shifted index: `as` and `objdump` learn `[rn, rm, lsl #n]`,
rule 38 folds an index shift into the load or store; and a wrong-code fix
in rule 19, which stepped the pointer of an index like `t[7 - k]` the wrong
way): apps 58 B smaller at `-O`, board twin total 39349 ms, level with
phase 35, 0.87x `cc -O`. `root/bin/kiln.bin` restates to 355317 B, sha256
`48430023bd5f49c2...`, selfhost-checked. Details in `docs/NOTES-phase36.md`.

Rule firings, KOPT_TRACE over 224 sources (17 apps + 199 cases + 8
optcases), after the `ccchr(9)` fix (NOTES Task 3 fix round):

    ld 4554, push 2661, br 2638, tor9 1334, r1fr 749, ite 601, astore 562, push2 160

The bless gate behind those numbers: every file that changed under `-O` has
at least one named rule firing in the trace, and the two files that answer
plain bytes have zero (T3). Stage B (NOTES Task 4): SHRINK 349 (206 files),
DROP 241 (167 files), park declines 121 (86 files), and an independent
plain-side classification of all 758 function windows equals every engine
count exactly.

Two findings about kiln's dialect, both from the fingerprint probe that ran
before the code (NOTES Task 0):

1. The best rule is one cc does not have. kiln materializes static-pool
   slots as `addw r0, r9, #N` plus an adjacent `LD/ST` through `[r0]`; cc
   never emits that shape, so no cc rule matches it. The probe counted 273
   such sites as the single highest-value beyond-mirror candidate; the fold
   (tor9, the one addition the controller approved beyond the mirror) now
   fires on 1334 anchors corpus-wide. Its liveness law took a measured
   correction: requiring the address to be dead refused every real anchor
   (kiln loads statics to consume them), and the `rd == 0` exemption is
   what made it fire at all (T3).
2. Parts of cc's rule set are structurally dead in kiln's dialect.
   Thirteen rules got 0 pattern hits on the 31737-instruction-line corpus
   (the nine non-VFP ones: tor1, mov, store, reload, idx, gidx, hsrc,
   tohi, icall; plus the four fp.c rules fmov, vstr, fpush, fp) and were
   dropped (NOTES Task 0 adjudication). The mutation probe
   then found `peep_dce` unobservable too: disabling it changes 0 of 224
   outputs, because kiln never emits a dead `mov` into r0-r3; it stays as
   the cc mirror, documented as unclaimed (T3). And push/pop pairs with
   nothing between them number 0 on the corpus: every foldable window has
   work inside it, which is why the windowed `peep_push` carries 2661
   firings and cc's fallback `peep_push2` is worth only its stub cost (160).

The honest tail of this section: these are PC assembly sizes, and they are
also the bytes the card now ships: `check_toolchain.py --selfhost` rebuilt
the whole toolchain byte-IDENTICALLY on the card at close-out, and
`check_ports --board` A/B-ed the ports on hardware, 178/178.

## 2. The speed/size matrix

Two tables: the qemu one (best-of-3, noise-averaged) and the card's own
one timed run per build. The card is the authoritative timing; the qemu
table stays because it is best-of-3 and its noise is measured.

The fixed harness, post-`556b85e` (NOTES Task 5): five twin pairs
(`tests/kbench/`), same algorithm in C and kiln, built four ways plus a gcc
`-O0` native reference, qemu-arm/`host_linux`, best of 3 runs per build.

```
             cc ms  cc-O ms  kiln ms   k-O ms     cc B  cc-O B   kiln B    k-O B
argwalk        594      201      692      452     2318     1192     5262     4534
checksum       660      234      753      527      764      430     4470     3942
hexfmt         531      155      664      457     1826     1016     6146     5354
linecount      708      321      792      514     1186      646     4982     4314
wordfreq       634      218      653      612     2058      984     6698     5750
total         3127     1129     3554     2562     8152     4268    27558    23894
kiln/cc 1.14x  kiln-O/cc-O 2.27x  kiln-O/cc 0.82x  (ms totals, qemu)
```

The same five twins on the card (one timed run per build; digests equal
across all builds there too):

```
workload      cc ms  cc-O ms  kiln ms  kiln-O ms   cc B  cc-O B  kiln B  kiln-O B
argwalk       15245     5682    16160     13585   2318    1192    5262     4534
checksum      26307    14835    28510     24010    764     430    4470     3942
hexfmt        16589     8194    18238     14990   1826    1016    6146     5354
linecount     20679    10852    21842     18033   1186     646    4982     4314
wordfreq      15980     6153    17253     13751   2058     984    6698     5750
total         94800    45716   102003     84369   8152    4268   27558    23894
kiln/cc 1.08x  kiln-O/cc-O 1.85x  kiln-O/cc 0.89x  (ms totals, board)
```

The four ratios (qemu, then board): `kiln / cc = 1.14x` / `1.08x`;
`kiln -O / cc -O = 2.27x` / `1.85x`; `kiln -O / cc = 0.82x` / `0.89x`;
and on bytes,
`kiln -O / cc -O = 5.6x` (23894 vs 4268, the same bins both
places). `-O` itself trims 13.3% of kiln's text and 27.9% of kiln's plain
time on these shapes (qemu; the board sees 13.3% and 17.3% - ms single
runs, bytes the same files).

The digest-equality law: before any time is printed, every twin's digest
must be byte-equal across all five builds (gcc -O0, cc, cc -O, kiln,
kiln -O). All five twins passed on the first end-to-end run, and the gate
bit for real: a one-digit seed change in `checksum.kiln` made the harness
refuse the table with `check 419427` vs `check 935344` (T5). So the columns
compare five builds of one program, not five near-programs.

The qemu caveats, stated before anyone quotes a ratio:

- Noise is measured (NOTES Task 5, 3 runs per build): typical spread under
  10%, worst single spread argwalk cc at 672/594/649 (1.13x), and an
  earlier run's cc-O checksum outlier hit 2.5x (229 to 569). That is why
  the table is best-of-3 and the board leg will time once per build.
- argwalk's kiln `-O` column carries an identified TCG link-layout effect:
  the first harness linked libt2's dead `argz` member into argwalk (the
  trigger matched a word in a comment), and dropping that member moved the
  kiln `-O` time from ~603-653 to ~452-487 ms over 9 probe runs (bytes:
  5262/4534). The other four twins source `argz(` for real and moved
  neither. Real silicon did not reproduce that magnitude: the board leg ran
  at close-out and argwalk's kiln `-O` column reads 13585 ms against the
  plain 16160 ms - an ordinary 16% `-O` gain, the TCG cliff gone (NOTES
  board close-out).
- The kiln columns are mildly `-O`-light on the library side: four of the
  five kiln bins (all but argwalk) call `argz(` and so link `-lt2`, and
  `libt2.a` is built plain - the flag reaches each twin's own app code only.
  The kiln `-O` bytes and ms therefore carry a few plain library lines: the
  2.27x and 5.6x gaps are if anything slightly wide, not narrow.
- Board numbers exist now, and they are kinder: the board matrix (single
  timed run per build, digests equal across all builds ON the card) lands
  at `kiln / cc = 1.08x`, `kiln -O / cc -O = 1.85x`, `kiln -O / cc = 0.89x`
  - the qemu 2.27x overstates the cc -O lead, a TCG-side effect. Bytes are
  unchanged (same bins) and the size law 5.6x holds verbatim.
- Phase 22 restatement (the same harness at this head): the `ko` builds now
  link the `-O` member archive (`build/lib/libt2o.a`, HANDOVER 0ah.), so
  the library-side caveat above stands only for the plain kiln column.
  Rerun, qemu best-of-3, digests equal across all five builds:
  `kiln / cc = 0.87x`, `kiln -O / cc -O = 2.09x`, `kiln -O / cc = 0.68x`,
  k-O text total 23782 B where phase 21 measured 23894 B (the -112 B are
  the optimized members). The ms ratios moved inside the noise band stated
  above; the headline ratio stays the board's 1.85x until a board rerun on
  this face runs (owner-gated, PENDING; since answered by the 2026-12-15
   kiln-23 card run in the next bullet).
- Phase 23 restatement (promote rides `-O`; same harness at this head):
  the `-O` face is now the speed set - the phase 21/22 rules plus reattr,
  cc-law promote (82 slots into r4/r5/r6/r10/r11 over 49 of 112 corpus
  windows) and the harvest sweep - and `-Os` is pinned byte-for-byte as
  the old co-aligned set. Rerun, qemu best-of-3, digests equal across all
  five builds:

  ```
               cc ms  cc-O ms  kiln ms   k-O ms     cc B  cc-O B   kiln B   k-O B
  argwalk        607      203      672      472     2318     1192     5262     4520
  checksum       659      228      748      524      764      430     4470     3906
  hexfmt         531      154      696      465     1826     1016     6146     5318
  linecount      711      321      791      517     1186      646     4982     4274
  wordfreq       628      217      649      605     2058      984     6698     5674
  total         3136     1123     3556     2583     8152     4268    27558    23692
  kiln/cc 1.13x  kiln-O/cc-O 2.30x  kiln-O/cc 0.82x  (ms totals, qemu)
  ```

  The k-O text total is 23692 B where phase 22 recorded 23782 B (-90 B,
  the promoted twins and the harvest); the size law against cc `-O` is
  5.55x where it was 5.6x. The ms ratios sit inside the noise band stated
  above, and the time reading that matters is Task 6's same-session pair:
  head 2552 against baseline `fbd9d92` timed beside it at 2561, so the
  speed set is TIME-NEUTRAL on these shapes (-0.35%) and the -16.7%
  landing on the recorded 3064 gate number is machine drift, not promote
  (HANDOVER 0ai., TIME GATE RECORD). The board answered the same question
  on 2026-12-15 (owner go-ahead; one timed run per build, digests equal
  across all five builds ON the card):

  ```
               cc ms  cc-O ms  kiln ms   k-O ms     cc B  cc-O B   kiln B   k-O B
  argwalk       15167     5689    16138    13388     2318     1192     5262     4520
  checksum      26171    14803    28459    23560      764      430     4470     3906
  hexfmt        16500     8183    18232    15020     1826     1016     6146     5318
  linecount     20600    10796    21779    18059     1186      646     4982     4274
  wordfreq      15886     6171    17206    13546     2058      984     6698     5674
  total         94324    45642   101814    83573     8152     4268    27558    23692
  kiln/cc 1.08x  kiln-O/cc-O 1.83x  kiln-O/cc 0.89x  (ms totals, board)
  ```

  The headline gap moves 1.85x -> 1.83x: `kiln -O` lands at 83573 ms
  against the phase-21 card's 84369 (-0.9%, inside the single-run noise
  stated above), so SILICON CONFIRMS the same-session reading: promote is
  TIME-NEUTRAL on the shipping face. The size law rides the same bins:
  k-O 23692 vs cc-O 4268 = 5.55x on the card too. No board `/lib` staging
  was owed: this leg builds and links all five faces on the PC and puts
  finished binaries to `/tmp/kbench`; the phase-22 reminder holds for legs
  that LINK on the card.

The honest reading. On time, kiln `-O` beats cc plain (0.89x on the board,
0.82x on qemu), which is the
result the ladder asked for: the optimized new language already outruns the
unoptimized incumbent on port-shaped work. The gap that matters is against
cc `-O`: 1.85x time on the board (2.27x on qemu; kiln-23 re-run: 1.83x and
2.30x) and 5.6x size. The time gap had a named cause, and phase 23 shipped
it to see what would happen: cc `-O`
runs `promote`, which keeps up to five word-sized locals and parameters in
registers (r4, r5, r6, r10, r11; README section 7, "Optimization"); kiln
keeps every local in its r7 frame slot and reloads it at every access (the
pre-phase-23 face; PHASE 23 RESTATEMENT: `-O` now runs the promote port
below). The Stage A folds make each access cheaper but never make the value
live in a
register across accesses, and that job belongs to the emitter, not to a
peephole over finished text (the builder check's correction, spec goal 1;
"approach C", named there as the follow-up and not implemented). Phase 22
tried to shortcut that from the text side and measured before writing: cc's
promote laws mirrored over kiln's emitted `-O` text project at best 0.11%
suite-wide against a 3% gate (tools/fingerprint_promote.py, NO-GO, see
docs/NOTES-phase22.md and the register below). Phase 23 built the emitter-side
promote for real, off the emitter's own escape flags (the `@prom` channel):
it ships on `-O` (82 slots in 49 of 112 windows), the PC time reading is
unchanged (same-session re-time -0.35%, TIME-NEUTRAL, HANDOVER 0ai.), and
the banked win is the -10.5% app `.s` ledger. The board gap on the
shipping face is now measured: 1.83x on the card (2.30x under qemu), and
`kiln -O` is -0.9% there against the phase-21 card - inside the single-run
noise, so the gap did NOT move with promote. The 1.83x stays the number to
beat, and beating it is no longer a promote question: register allocation
is in, and the residual gap is per-line codegen, the 93% side of the size
decomposition below.

The size gap decomposes into a runtime floor plus per-line codegen, and a
two-compile probe puts numbers on the floor (ladder probe, one build each,
ballpark not lab data): a main-only kiln program links to 313 bytes (309
with `-O`) against 48 bytes for an empty C `main`. So a kiln binary carries
roughly 265 bytes of entry glue plus reachable prelude per program: about
1.3 kB across the five twins, against a total size gap of 19626 bytes, so
around 7% of the gap. The remaining 93% is per-line codegen: frame traffic
at every access and no register allocation, the same missing lever as the
time gap (the pre-phase-23 face; post-23: promote rides `-O` over 49 of
112 windows and the app `.s` ledger is -10.5%; the board leg has since
priced what the lever left: 1.83x on the card, time-neutral, so the size
gap's 93% and the time gap now point at the same thing, per-line codegen).
The size story is
therefore not a runtime tax; it is the emitter.

## 3. The ladder verdict, rung by rung

The rungs are the spec's ladder table; the verdicts are the count and the
port records. The count is data, not a plan (its words): every count below
has its command or probe in `docs/kiln-census.md`.

Rung 1, the app ports: done, and measured done. 17 ports, 2377 lines of
kiln (the 16 `NAMEk` tools plus `edit.kiln`) against their 975 lines of C
(spec ladder table: 3598 userland lines minus the unported 2623), all
byte-identical to goldens blessed from the C tools: 228 cases
(`check_ports`), plus the editor's 14 (`check_edit`), with the behavior
byte-frozen (PORTS; the law is "a port is byte-identical or it is not a
port"). All 16 `-lt2` port binaries now also compile under `-O` and answer
the same goldens (`check_ports --pc --opt` 228/0, T3). Verdict: at this
rung kiln replaces C, at the price recorded in section 2.

Rung 2, the 19 unported tools (COUNT): the bulk is plumbing, with one real
wall and three non-portable concerns.

| verdict | count | tools |
|---|---|---|
| PORTABLE NOW | 0 | - |
| LIBT2 AWAY | 2 | put (23 LOC, one atoi-shape helper), make (953 LOC, helpers plus one `exec` argv-width entry in the builtins string) |
| NEEDS SYSCALLS | 13 | rls, umount, get, ping, date, rcd, send, nc, mount, rcp, demosrv, telnetd, tz |
| NEEDS LANGUAGE | 1 | sh |
| KERNEL-BOUND | 3 | blink (GPIO), reboot (reset), wifi (radio plus the OTP key store) |

The language wall is one shape: sh's job table, `struct job_t jb[MAX_JOBS]`
whose C form carries `char name[32]` per row, is an array of structs that
own Bufs, and the checker refuses it outright (probe_jobbuf FAIL: "a struct
that owns Bufs does not live in an array yet"); the flattened form compiles
(probe_jobflat PASS). sh additionally needs 7 job-control syscalls on the
same row. The 13 NEEDS SYSCALLS rows turn on sys.h numbers missing from
kiln's builtins string: the count counts 27 distinct absent sys.h
numbers across all 19 tools, and the net family
(81, 83, 84, 85) plus one port of `net.c` carries the five tools whose
transfers ride `net_ask` (get, rcd, rcp, rls, send). The count's
"cheapest next" list ranks them with LOC and citations.

Rung 3, the toolchain itself (COUNT, rung-3 section): the keywords kiln
lacks are not the keywords the toolchain uses. Across `compiler/*.c`,
`assembler/as.c` and `linker/ld.c`: `switch` 0, `goto` 0, function-pointer
uses 0 (each with its grep command in the count). The walls the count
names instead:

- float: 29 hits (`cat compiler/*.c assembler/as.c | grep -cE '\bfloat\b'`),
  and kiln has no float type at all (spec section 5: int and byte only),
  with the maths syscalls 112-130 unexported. This is the wall for a cc
  rewrite and for `fp.c` whole.
- file-scope data segments: 96 lines of column-0 globals (the count gives
  the exact grep/awk command and the per-file split), and kiln file scope
  takes only Bufs, structs and fns (probe_fscope_arr FAIL). Every one of
  the 96 becomes a region array or a Buf pool; the restatement compiles
  (probe_make_vars PASS).
- arrays of owning structs: the as.c:39-52 symbol arena (`struct Sym { char
  *name; ... }` malloc-grown) is the same cut as sh's job table (standalone
  PASS, array FAIL, flattened PASS).
- sugar the toolchain eats: `++` 127, `sizeof` 9 (both concentrated in
  as.c): mechanical, the same class as `for`, which the ports restructure
  today (PORTS).
- malloc/free growth: excluded from kiln on purpose, with reserve/pool as
  the exported growth path (COUNT, rung-3 section).

Verdict: a rung-3 rewrite is an expression problem in two storage shapes
and a non-starter only where float is load-bearing. It is a rewrite-appetite
decision, not a language-wall decision, except at float.

Rung 4, the kernel: out of scope by ruling (spec ladder table: C++ on
Arduino; this phase never touched it).

## 4. The bottleneck verdict

This data does not indict the missing keywords. The rung-3 target uses zero
of the three keywords kiln lacks (COUNT), and the ports already absorb
every ergonomic gap in kiln's favor (PORTS law 4). The real bottleneck is
three things, in the order the numbers put them:

(a) cc's promote-grade register allocation, on the emitter side. The
    peephole mirror took kiln to 0.89x cc plain on the card (0.82x under
    qemu) and stopped; the distance
    to cc `-O` is 1.85x in time (2.27x under qemu) and the bulk of 5.6x in size (section 2,
    decomposition included). This is approach C, pre-named as a follow-up
    by the spec; it now has its price tag. Emitter-side ownership work,
    not a line-array rule. PHASE 23 RESTATEMENT: this shipped on the
    `-O` face at kiln-23 - 82 slots in 49 windows, same-session
    time-neutral, app `.s` -10.5% (section 2, register item 1) - and
    what is left of (a) is the board re-measurement of the time gap,
    which ran on 2026-12-15: 1.83x, kiln -O -0.9% on the card,
    TIME-NEUTRAL on silicon. (a) is DELIVERED on size and REFUTED as the
    time cause: the gap kept its number while its named lever shipped;
    the residual 1.83x needs a new causal probe, not more allocation.

(b) Syscall surface exports, for rung 2's bulk. 13 tools stand on sys.h
    numbers that simply are not in kiln's builtins string (27 distinct
    absent numbers across the count's 19 tools; the net family pays for
    five tools at once). This is one
    plumbing phase: a table-string edit per number, an M-contract shape
    that stat and readdir already carry, and no compiler or language work
    (COUNT verdict column).

(c) Two language features, for `sh` and for rung 3: file-scope data
    segments (96 lines of toolchain globals; probe_fscope_arr FAIL) and
    arrays of owned structs (sh's `jb` table, as.c's Sym arena;
    probe_jobbuf FAIL). Until both exist, "replace C completely" has a
    named counterexample: sh, the biggest tool kiln cannot express at
    all, 838 LOC (COUNT).

The next rung the data points at is rung 2 by way of (b): thirteen tools
for one surface-export phase is the largest behavioral win per unit of
work anywhere on the ladder. (a) is the largest quality win and the one
that moves every shipped binary; it is compiler work with a measured pot.
(c) is what must become true before full replacement is even a claim, and
its price is now itemized. The named follow-ups, in priority order with
their sizes, are the register below.

## 5. Follow-up register

Priority order; sizes are the measurements above or the reviews' own words.

1. promote mirror, emitter-side only (approach C). Sized by
   the kiln-O vs cc-O time gap: 1.85x on the board (2.27x under qemu), plus most of the 5.6x size gap
   (section 2). The spec's builder-check correction says exactly why it is
   emitter work: it rewrites r7-slot traffic into register traffic
   (spec goal 1). RESIZED by phase 22's probe: the text-side mirror (cc's
   promote laws over the emitted `.s`) is measured NO-GO, 0.11% best
   variant against a 3% gate, and it GROWS text in 3 of 17 apps. The
   binding constraint is the escape count: 1284 escape lines against 278
   surviving candidate slots, because kiln's own read-modify-write idiom
   (`subw rX, r7, #N` alias materialization) counts as an escape under
   cc's law while the emitter knows an internal alias store is not one.
   The 1284 escape sites are the sized target of the emitter phase; the
   far-locals stress test caps even a fictional over-generous register
   pool at 1.90%, so the win must come from re-classifying escapes, not
   from a wider pool. Second measured fact for it: `bl` is not AAPCS for
   r5/r6 in the kiln dialect (the slice/bounds scanners write them
   unpreserved across calls; refusing the ambiguous registers costs almost
   nothing, -690 against -706 B suite-wide).
   OWNER RULING (2026-12-13), part of this phase: optimizer flags split
   by AXES, not levels. promote is kiln's first speed-leaning rule (it
   can GROW text, measured above), so the optk dispatch gains: `-O` stays
   the speed-union-size set, byte-identical to today's co-aligned rules
   (every existing golden and the both-face law hold by construction),
   size-leaning passes ride `-Os` per established convention, and naming
   deliberately avoids `-O1`/`-O2` (levels, and `-O2`-as-size inverts the
   convention cc's users carry). All stage A/B rules are deletion-only
   and co-aligned (every twin -12..-15% bytes and none slower, kbench at
   this head), which is why the split ships INSIDE this phase, not as a
   standalone: a split flag over today's set would emit two identical
   binaries. Each new face grades against the same committed goldens;
   every candidate rule gets priced on both axes (kbench ms and the app
   `.s` ledger bytes) before it joins a set.
   PHASE 23 RESTATEMENT (not closure): the emitter-side promote shipped
   on the PC face as `-O` rule 14 - the `@prom` side channel plus the
   cc-law port (HANDOVER 0ai.): 82 slots promoted into r4/r5/r6/r10/r11
   over 49 of 112 app-corpus windows, with the 3a reattribution and the
   harvest sweep behind it. The size side of this item is banked: `-O`
   app `.s` 616585 -> 551676 (-10.5% vs plain, -3415 B vs `-Os`), linked
   text 132262 -> 111990, `-O <= -Os <= plain` on every app with zero
   growth. The time side stays UNCLAIMED: the same-session qemu re-time
   reads the speed set as time-neutral on the kbench shapes (-0.35%),
   and the 1.85x board gap this item was sized by has NOT been
   re-measured on the shipping face. PENDING, owner-gated, one at a
   time: `bench_kiln --board` re-measuring the 1.85x vs cc `-O`,
   `check_toolchain --selfhost` seven tools IDENTICAL at the restated
   kiln baseline `5797e706...`/393803, `check_ports --board --opt`
   re-grading the ports on hardware. Any board `-O` link must stage
   `build/lib/libt2o.a` into the board's `/lib` first (phase-22
   reminder, still true). CLOSED 2026-12-15, the card answered: all three
   legs PASS with the owner's go-ahead, one at a time. `--selfhost`
   `ok: selfhost` twice back to back, seven tools byte-IDENTICAL at the
   restated `5797e706`/393803 baseline, test4..12 + test15 PASS (the
   first attempt died on `ld: cannot write /src/kiln2.bin` with the flash
   full, 6804/7168 KB: selfhost's `/src` scratch was never wiped and ~4.5
   MB of Dec scaffolding left no room for the 394 KB link - environment,
   not codegen; leftovers backed up, `/src` wiped, the checker now wipes
   first, commit `77253f2`). The rootfs was synced before the rest (owner
   ruling, all 61 `root/bin/*.bin`: the card had run kiln from Dec 2,
   143559 B). `check_ports --board` `ok: 178 A/B case(s), 50 skipped, 1
   card-path disclosure(s)`, zero FAIL, the phase-22 counts exactly;
   flag-trap recorded and PARKED: the `--board` path short-circuits
   before the `--opt` branch, so passing `--opt` there is silently
   ignored - the on-card `-O` face rides the bench digest gate (phase-22
   convention); wire it for real or refuse it loudly. `bench_kiln
   --board` digests equal across all five builds ON the card, totals ms
   cc 94324, cc -O 45642, kiln 101814, kiln -O 83573 = kiln-O/cc -O
   1.83x (the phase-21 card said 1.85x), kiln -O -0.9% against its own
   84369 - inside single-run noise, so THE CARD CONFIRMS TIME-NEUTRAL:
   the promote shipped and the gap held its number. What closes here is
   the item's premise: the residual time gap is NOT register allocation
   anymore, and the next probe of the 1.83x must not presuppose it.
   No board `/lib` staging was owed - `bench_kiln --board` links all
   five faces on the PC; the reminder holds for legs that link on the
   card. Full receipts: HANDOVER 0ai., NOTES-phase23 CLOSE.
2. Harvest liveness proof vs demoted peep branches (whole-branch review
   I1, 2026-12-14): `dead()`, the liveness proof behind the harvest folds
   `peep_hsrc`/`peep_tohi`, steps transparently over the `b<cc>.w` lines
   `peep_br`/`peep_ite` demoted - the hazard Task 3a legislated against
   in reattr (`bra_ins`/`bralab`: a label walls a value's ENTRIES, never
   its EXITS). Post-merge fix, either shape: reclassify the demoted
   branches so `dead()` sees their edges, or audit both edges at
   harvest's proof point. Accepted un-fixed: an in-branch fix moves the
   byte-frozen `-Os` pins; the fold is adjacent-pair-local, its 762
   firings line-audited 0 residuals, 456/0 graded behavior. Priority
   below the board-leg items unless the board numbers say otherwise.
3. park-decline widening (Stage B). The decline of RETStruct/RETBuf parked
   frames is prescribed conservatism, not safety: SHRINK with a park is
   provably safe (same-size reservation), and the cost is 121 windows kept
   wide (86 files, trace id 12) (T4 concerns, NOTES Task 4). Needs a law
   decision, and the folded-pair false-decline question rides with it.
   CLOSED 2026-12-15 (kiln phase 24, measured, no law decision needed):
   park_decline is 0 on the 22-file `-Os` gate corpus (no source there
   defines a RETStruct/RETBuf function), and the probe's text recognizer is
   engine-checked exact on the 517-file case corpus (123 vs 123 id-12
   firings). A SHRINK+park law buys nothing on the app corpus; the
   folded-pair question went with it. NOTES-phase24 column 3.
4. cc's full sz==0 frame-pointer dismantle. kiln keeps `mov sp, r7` and
   `mov r7, sp` where cc removes them plus a branch-to-pop duplication
   pass; four bytes a function and one real branch-rewrite rule left on
   the table by design, with the rationale written down (T4 concerns,
   NOTES Task 4). SHIPPED IN PART 2026-12-15 (kiln phase 24 rule 17, under
   the owner's gate-2 waiver of the 83 B floor): the pair itself now dies
   when the window is provably r7-clean and sp-balanced - 2 firings on the
   app corpus (edit.s `tlen`/`sels`), 8 B of encodings and 48 B of `-Os`
   `.s` (the audit's 12 B best case is what the floor was waived against);
   HANDOVER 0aj. The rest of this item stays OPEN and is the only road past
   that win: 30 of the 33 corpus pairs read parameters through r7 and can
   only go when a frameless rewrite makes those reads sp-relative, with
   cc's branch-to-pop form. NOTES-phase24 OWNER GATE 2 + CLOSE.
5. `check_ports --asm` raw-archive upgrade (carried from phase 20): the
   asm leg grades member `.s`, not the linked `-lt2` binary face.
6. `edit.kiln` libt2 migration (carried from phase 20): its `msg` copy
   stays inline (PORTS, gap 4 after phase 20); doing it moves the frozen
   `editk.bin` face, so it needs its own ruling.
7. count micro-fix: the rung-3 sugar bullet (`++` 127, `sizeof` 9) is the
   one count in the count shipped without its reproducible command; add
   it for completeness (COUNT rung-3 section).
8. `tests/kbench/hexfmt.c:5` self-reference comment ("it must match
   hexfmt.c" in hexfmt.c itself; should name the kiln twin): the same
   class as the stale comments T5's fix round cleaned, parked there.
9. `peep_dce` keep-or-drop at the next adjudication: structurally
   unobservable in the current dialect (mutation probe 0/224, T3), kept as
   the zero-cost cc mirror with no claim on it. Re-measured 2026-12-15
   (kiln phase 24): the engine fires id 9 zero times over the 517-file case
   corpus and the `-Os` text count is 0 too - keeping it leaves nothing on
   the table. Stays parked.
10. Column-2 emitter-phase on-ramp (kiln-24 column 2, priced;
    SHIPPED-IN-PART by kiln-25, HANDOVER 0ak.): 497 trap-check sites on
    `-Os`, avg idiom 6.10 B, ceiling ~3032 B = 0.55% of the ledger. DONE
    (rule 18): the channel-free const_idx text slice - 19 dead site pairs
    + 4 orphan tails deleted on apps `-Os`, 454 encoding B vs the 167 B
    gate; the surviving 25 apps + 53 kbench dead sites are all `main`
    (wmain refusal, NOTES-phase25 After-rule tables). STILL PARKED:
    loop_bounded 12, fresh_len 81 and other 307 (~2400 B) need an
    `@prom`-style emitter channel first. NOTES-phase24 column 2.
11. cc's licm is dead code: its livo guards (licm.c:319-324, 342-344)
    reject the marks pass 2 itself places, so committed cc hoists nothing.
    A cc-side finding worth its own look; kiln phase 24 found it by
    mirroring (column 1 priced that dormant law, confirmed twice in
    review). NOTES-phase24 column 1.
12. fp17 ABI call ride-through: let calls pass the r7/sp pair window on the
    ABI's word (a callee restores r7 and sp behind its own pair). It moves
    golden bytes, so it needs an owner call and its own attribution run;
    the shipped rule 17 refuses calls (pin: parkrmw's probe2, kiln-24
    commit `16700f9`).
13. The ls goldens pin the bless machine's ext4 dir order: `ls/dir-dates`,
    `dir-mixed`, `longname-1100`, `root-listing` fail on listing order
    alone on mounts whose directory hash order differs (this sandbox's repo
    mount; the 456-case `-O` matrix doubles the 4); binaries byte-identical,
    C leg == port leg. NOT re-blessed (they are correct on the bless
    machine). Possible papercut: sort `ls` output, owner's call.
14. `build/ref/cc` cannot compile `src/kiln/optk.c` at any recent head (the
    kiln C dialect postdates the ref dialect; it fails identically on the
    untouched file at the ref commit): the bootstrap proof for kiln is the
    committed-cc double build + `check_ref` 38/0, not the ref cc.
    kiln-24 close disclosure.

The phase-20 parked items that did not move this phase are carried in
`docs/HANDOVER.md`: the `emit.c` `!libmode` gate and the transport
flush-before-handshake note.
