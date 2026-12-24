# NOTES phase 27 - the SPEED RULE (rule 19 "bump"), task 1

Goal: an -O-only emitter rule that strength-reduces hot-loop array
addressing into compiler-synthesized cursor slots (spec
`docs/superpowers/specs/2026-12-20-kiln-phase27-speed-rule-design.md`,
law 1-10). Task 1 = recognition + emission + fixtures; the promote
pre-probe and the kbench gate belong to the later tasks.

## The rule as built (emit.c, all under `optO && optSpeed`)

`b27_scan(f)` runs from `emit_fn` before the prologue: sweep every while
at any depth (`b27_collect`), analyze each candidate (`b27_cand`), and for
each firing loop append one cursor slot per access group to `f->locals`
(`sym_link`, name `@19c<n>` - unspeakable in source, `KScalar`/`esc=0`, so
`emit_prom` lists it on the `@prom` channel as `<off> l`). Frame grows
with parse.c's own layout law, append-only: no pre-existing slot moves.

Emission (firing function, `kiln -O -S`):

    loop entry   per cursor: the access's own address formation runs ONCE
                 (index value, base fetch, lsl for stride 4, adds) -> str
                 into the cursor slot. The guard is NOT run at entry.
    per access   the guard stays today's emission, byte-identical (the
                 compare, the count source, the polarity, the raise
                 target, the trap tail, checked on the REAL index); then
                 the address comes straight from the cursor slot -
                 today's base fetch and the `adds` of the index are BOTH
                 gone (the cursor already holds base + index*stride):
                   load:  subw r1, r7, #cur / ldr r0, [r1] / ldrb r0,[r0]
                   store: subw r2, r7, #cur / ldr r2, [r2] / strb r0,[r2]
    latch        today's index store, then per cursor: slot += step*stride
    file tail    one `# KOPTFIRE 19 <fn> <base> stride <s> step <k>` comment
                 line per CURSOR, appended after opt_pass's answer. The fn
                 name is the attribution key task 3 asked for (app + fn +
                 cursor); grep `KOPTFIRE 19` still matches, one line per
                 cursor (a two-cursor loop stamps twice).

Cursor invariant: slot = base + index*stride (mod 2^32) at every access.
Entry computes it with the access's own arithmetic; inside the loop the
only write of the index is the latch (law 6), whose bump moves the cursor
beside it. A wrapped index lands wrong bits in the slot, but the
unchanged guard traps on the index before the slot is ever read.

## Recognition (law 6, fail closed; the refusal list and its fixture)

fire only when ALL hold: single top-level latch `i = i + <const>` (or
`- const`); every access of the loop either i-free (keeps today's code)
or indexed by exactly `i` or `E + i` (E loop-invariant in NInt/NVar
scalars, i once, never under `*`); base = fixed region/global array
(KArrByte/KArrInt), static length; no other while loop of the function
writes `i`; no NCont in the body (kiln has no goto, so continue-to-header
is the only extra entry edge a while label can gain - straight
fall-through means none); <= B27MAXC=4 groups per loop, <= B27MAXN=8
firing loops per fn. Unknown is refuse; refuse = today's bytes, exactly.

    fixture            verdict  pinned shape
    bump_scan1         FIRE     stride-1 byte scan
    bump_scan4         FIRE     stride-4 int scan (lsl folded into init)
    bump_twoarr        FIRE     two arrays one index: two cursors
    bump_offidx        FIRE     load through `o + i`
    bump_stidx         FIRE     STORE through `off + i` (the twins' copy shape)
    bump_inner         FIRE     inner scan inside a refusing outer (twins' shape)
    bump_ifwrite       REFUSE   index written under an if (no top-level latch)
    bump_varstride     REFUSE   stride/step not a compile-time constant
    bump_nested        REFUSE   candidate body contains a loop
    bump_basewrite     REFUSE   writable base (Buf): push in-loop + dyntrap path
    bump_nofall        REFUSE   NCont in the body (extra entry edge)
    bump_shared        REFUSE   two while loops latching the same i

`python3 tools/check_kiln.py --bump27` pins all twelve: expect line 1 is
FIRE/REFUSE, the rest are verbatim face lines (ordered subsequence), a
FIRE face must carry `KOPTFIRE 19`, a REFUSE face must carry none, and
every fixture's plain and -Os faces must be stamp-free (law 4). Expect
comments start with `;` because `#` is a live assembly comment (a pinned
stamp is a face line). Fixtures 1-6 scan DISTINCT non-zero data on
purpose (see the bug round below).

## Two rulings taken this task (ruling-by-reasoning, flagged for review)

1. STAMP PLACEMENT - the stamp is a file-TAIL comment block, not an
   inline line at the loop entry. Evidence: an inline `# ...` line is
   pure comment, which classifies `L_UNK` in optk (optk.c:406, a barrier);
   `pm_calllive()` then counts the hunk as "might be a call" (optk.c:2855)
   and the existing promote law newly promotes the index slot in the
FIRING function (`push {r7, lr}` -> `push {r4, r7, lr}`, a guard operand
    shifts to `mov r1, r4`). That would widen law 10's drift past the rule's
    own footprint. Feeding the stamp into the capture AFTER opt_pass removes
    THAT flip: no stamp line ever reaches optk, so the promote decision is
    made on the same text it would see without the stamp.
    What the tail write does NOT (and cannot) remove is the promote that
    rule 19 itself CAUSES by changing the frame footprint: adding cursor
    slots changes which slots rule 14 wins. In `file` and `grow` the firing
    function newly wins r4 for its index slot (`push {r7, lr}` ->
    `push {r4, r7, lr}`, and the index's guard operand becomes `mov r0, r4`
    instead of `ldr r0, [r7, #-32]`) purely because the footprint moved -
    an existing downstream effect of rule 14, not a stamp artifact. See the
    drift envelope below. A future optk round may classify comments as
    non-barriers; until then the tail block is the zero-extra-collision
    choice.

## The drift envelope (law 10's proof clause)

Rule 19's footprint (init block, cursor fetch for base fetch + adds, latch
bump, `sub sp` frame word) moves lines ONLY inside a firing function. Two
kinds of moved line live there:

  - the rule's own emission (always present where it fires), and
  - rule 14 promote RE-DECISIONS triggered by the changed footprint - in
    `file` and `grow` the firing `main` newly wins r4 for the scan index,
    so its prologue grows `push {r4, ...}`, the index's guard operand
    reads `mov r0, r4`, and the epilogue grows `pop {r4, ...}`. Semantics
    and digests are unchanged (bench_kiln --pc digests equal; the guard
    still traps identically - the compare constant, polarity and trap tail
    stay, only the index's source register moves; measured: the bhs/blo/
    bhi/bls polarity multiset is identical rule-off vs firing on both).

CONTROLLER RULING (recorded verbatim): "law 10's pin of existing scalars'
promote decisions is DEFINED by its proof clause - every app with zero
rule-19 firings byte-identical; inside a FIRING function, promote
re-selecting channels because the frame footprint moved is existing
downstream behavior of rule 14, not the carve-out widening the pool."

So the guard-byte-equality claim is scoped: BYTE-EQUAL (guard cmp/branch/
trap lines identical to the rule-off face) holds for the 6 firing fixtures
and for the corpus members lsk, rmk, wck, checksum, hexfmt, linecount,
wordfreq, borrowpush, fspath_roundtrip_a and termprog. It does NOT hold
for `file` and `grow`, whose firing `main` promote-reassigns the index to
r4 - expected drift under the ruling above. Task 2's pre-probe treats the
file/grow flips as expected, disclosed drift. NOTE for the next reader: a
rule-off baseline taken by `git stash` is a NO-OP once the rule is
committed - compare against `git show 90a42e4:src/kiln/emit.c` (the
pre-rule emit.c) instead; an early pass of this very check fooled itself
that way before the reviewer caught the truth.

2. SHARED-INDEX READING - law 6's "multiple loops sharing the index" is
   implemented as: another while loop whose BODY writes i refuses the
   candidate. Writes in an ENCLOSING loop body outside any inner loop (a
   `let k = 0` reset above the scan - exactly the kbench twins' shape,
   `while (p < 2000) { let k = 0; while (k < n) { txt[k] ... } }`) do NOT
   refuse: the cursor lives only inside its own loop body, and the entry
   rebuilds it from the real index, so no write can slip between index
   and cursor unscored. The strict alternative (any other function-level
   write of i refuses) kills the twins' hot loops, which carry the speed
   gate - the reading is fail-closed where drift is possible and permissive
   where it is provably not. bump_shared pins the refuse; bump_inner pins
   the fire.

## The bug round (what the digest gate caught)

First emission kept today's `adds r0, r0, r1` on top of the cursor fetch
- the cursor already carries the index, so every reduced access computed
`base + 2*(index*stride)`. All twelve fixtures still ran "identical"
because the first versions summed ZEROED arrays - a parity test on zeros
tests nothing. The real catch was `bench_kiln.py --pc`: checksum's
`kiln -O` digest came out 818556 against the reference 935344. Fix: the
fire arms load the cursor straight into the address register and drop the
adds (both the NIndex load arm and the emit_ixstore tail). Lessons, kept
on purpose:
  - parity fixtures must read/written data that is distinct and non-zero
    (fixtures now seed literal stores before every firing loop);
  - the store place `dst[E + i]` needed its own fixture (bump_stidx) -
    load-shape parity does not prove store-shape parity;
  - the law 3 digest gate is load-bearing, run it early (`bench_kiln --pc`).

## Verification receipts (head 90a42e4 + this work, PC only)

  - `--bump27`: 12/12 GREEN with the rule; RED with emit.c stashed:
    "FAIL: 12 bump27 check(s) on 12 fixture(s)" (all 6 FIREs fail, all 6
    REFUSEs pass).
  - runtime parity plain vs -O, every fixture under qemu host_linux with
    non-zero data: equal bytes + exit codes (nofall traps OOB identically
    on both faces - a trap-equivalence spot).
  - guard-line fingerprint (every cmp/branch/ite/trap line, ordered) rule-off
    face vs firing face, stamp lines dropped, baseline `90a42e4` emit.c
    (NOT a post-commit stash, which is a no-op): BYTE-EQUAL on all 6
    firing fixtures and on lsk, rmk, wck, checksum, hexfmt, linecount,
    wordfreq, borrowpush, fspath_roundtrip_a, termprog; DIFFER as
    expected, disclosed drift on file (77 of 207 guard lines shift) and
    grow (21 of 58) - the r4 promote re-decision, see the drift envelope.
  - refuse twins (all 6) `-O` faces byte-identical to the rule-off face.
  - `make check` green; `check_ref` identical: 38 / different: 0; plain
    goldens `git diff` empty; `check_kiln --pc` 495; `check_edit --pc` 14;
    `check_libs` 12; `bench_kiln --pc` digests equal across all builds.
  - firing app/twin census: apps lsk 2, rmk 2, wck 1 cursors; twins
    checksum 3, hexfmt 2, linecount 3, wordfreq 4 (argwalk 0); opt-cases
    borrowpush, file, fspath_roundtrip_a, grow, termprog fire once each.
  - `--opt-asm`: drift is exactly those 8 files (3 apps + 5 cases), every
    one carries named `KOPTFIRE 19 <fn> <base> stride <s> step <k>` lines;
    spot diffs (termprog, wck) show only the rule footprint + the frame
    size constant in the firing window; file/grow additionally carry the
    disclosed r4 promote re-decision (drift envelope above).
    Goldens NOT blessed (task 3's law 7 ledger re-baselines them).
  - bootstrap: full `make` clean, `root/bin/kiln.bin` double-built by the
    committed cc byte-identical (sha256 6900b07e..., 433579 bytes, after
    the fix round's stamp-format change; the pre-fix build was f92b3b47);
    frozen digests unmoved: editk.bin 227f09f8/37865, libt2.a c90178bb.
  - @prom channel: KOPT_TRACE build records `KOPTPROM <win> -20` for
    bump_scan1's cursor - visible to promote as an ordinary flagged scalar
    (law 10's pre-probe itself is task 2/3 work).
  - qemu speed taste (NOT the gate, card numbers are): checksum kiln -O
    time line 760 -> 515 ms on the fired build, digest equal.

## Task 2: the law 10 pre-probe - GO (cursors pay promote channels)

The pre-probe is `tools/preprobe27.py` (committed RED first at b3c2412,
honest NO-GO under promote law as shipped). It builds the five kbench twins
`kiln -O -S`, locates each twin's hot loop by a promote-invariant constant
fingerprint, and pins for every fired cursor inside it: zero r7 references
to the cursor offset in the firing window, the entry init `mov rP, r0`, the
in-loop access riding the channel (the `mov rD, rP` + `[rD]` pair, or the
folded shape where the peeper ate the shim and the access reads `[rP]`
outright - the shape the shipped pass produces), the latch `mov rP, rD`.

BEFORE (rule 19 + promote law unchanged, verbatim excerpts):

    cursor @19c2   off=-60   NOT promoted (3 frame ref(s), first at face line 866)
    HOT CURSOR @19c2 still frame-resident: law 10 declines
    cursor @19c2   off=-80   NOT promoted (3 frame ref(s), first at face line 882)
    HOT CURSOR @19c2 still frame-resident: law 10 declines
    PRE-PROBE 27: NO-GO - a stamped hot loop still pays [r7, #off]; kill the phase on the PC

Why nothing won (the diagnosis, via scratch PMTRACE instrumentation, since
reverted): two separate promote laws each block a cursor. (1) Rule 19's own
`subw rX, r7, #off` anchor emission survives reattr: fold chains stop at
loop labels and `dead()` reads a label as ALIVE (cc's wall, opt.c), so the
cursor's chain ends RS_ENDDEAD at the loop head, the anchor stays, and
promote's materialisation law kills the slot. (2) The one cursor reattr DID
fold (checksum -52, weight 1600, first ref a store) is zeroed by the
calllive economy law: a hot scan spans no call, so the callee-saved economy
witness can never exist.

Carve-out as built (minimal, the promote law otherwise verbatim):

  - emit.c spells a fired cursor slot's own accesses PLAIN frame form,
    `ldr/str rD, [r7, #off]` (b27_poff; var_addr's own local math, fail
    closed to the anchor form outside the |off| <= 252 encodable window -
    an out-of-range cursor then simply never promotes and the loop still
    runs the frame shape). Plain form is what reattr folds to and what
    promote's existing plain->mov machinery reads, so promote law needed
    no change to REWRITE them.
  - The @prom channel gains its third flag letter, `c` (rule-19 cursor
    slot; only b27_scan mints @19c names). pm_weights skips exactly ONE
    veto for 'c' slots - the calllive economy - and nothing else:
    candidacy, the materialisation kill, law 6b, the weights, the pool
    order and the escape law all stay. An 'l' slot keeps the economy in
    full, so non-firing windows are byte-identical by construction: they
    carry zero 'c' flags.

AFTER (verbatim excerpts):

    cursor @19c2   off=-60   r11          (checksum roll loop)
    VERDICT: stamped hot loop cursors register-direct (@19c2=r11)
    cursor @19c2   off=-80   r11          (linecount scan loop)
    VERDICT: stamped hot loop cursors register-direct (@19c2=r11)
    PRE-PROBE 27: GO - every stamped hot loop reads and bumps its cursor through a promote channel

Verdict facts: checksum roll (55.1M trips) and linecount scan (24.8M) carry
stamped cursors and both turn GO. hexfmt's hot copy loop REFUSES rule 19
(multiple latch-form statements, b27lat_multi) and wordfreq's hot walk
REFUSES (nested loops, law 6), so per law 10's wording those hot loops sit
outside the verdict; their stamped cursors do promote in the firing non-hot
loops (hexfmt r4/r10; wordfreq r4/r10, the two cnt cursors -128/-132 stay
frame - outside the hot loop, allowed). argwalk carries zero stamps and is
vacuously in order. All three checksum cursors promote (-60 r11, -56 r4,
-52 r10; main's pool is r4/r10/r11 - r5/r6 refused by the existing pool law).

Collateral (law 10 pin, proof clause form): every face with ZERO KOPTFIRE
19 stamps is byte-identical to the rule-off baseline - `kiln -O -S` against
the `git show 90a42e4:src/kiln/emit.c` worktree build: argwalk IDENTICAL,
and `check_kiln --opt-asm` fails on exactly the eight stamped files (lsk
rmk wck borrowpush file fspath_roundtrip_a grow termprog) and no other of
240 corpus entries; per-function attribution of the twin drifts: 74/48/74/
129 drift lines in the stamped `main` plus exactly the stamp-line tail,
zero lines anywhere else.

The six FIRE bump27 expects re-pin the new verbatim windows (channel
register init/load/latch); the k-latch side lines also moved shape (the
frame footprint changed by two lines flips peep_astore folding - same
disclosed class as task 1's file/grow promote flip, semantics pinned by
bench digests). Receipts after the change: preprobe GO; bump27 12/12;
check_kiln --pc 495; --opt-asm ok 17 apps 199 goldens 24 cases (after
--bless-optasm moved EXACTLY the eight drifted goldens, 380 of 388 golden
files byte-still-identical, plain goldens unmoved, and the two new
file.os.s/grow.os.s siblings are byte-equal to the pre-bless goldens -
the -Os faces did not move, the files only appear because -O split away);
check_edit --pc 14; bench_kiln --pc "digests equal across all builds";
make check ok; check_ref 38 identical 0
different; bootstrap double build of root/bin/kiln.bin by the committed cc
cmp-clean at sha256 471365d2 (435011 B); frozen digests unmoved (editk
227f09f8/37865, libt2.a c90178bb).

## Task 3: card-ready on the PC - attribution ledger, trap fixtures, size honesty, receipts

### The law 2 trap fixtures (RED first)

`tests/kiln/bump27/trap_boundary.kiln` (byte array length 6, the while runs to
8: the index crosses LENGTH mid-loop, iterations 0-5 print distinct non-zero
values, the seventh access traps) and `trap_wrap.kiln` (int array stride 4,
index starts at 2^30 so `index*4` is exactly 2^32: the cursor the rule forms
at loop entry wraps onto the array base - a cursor-guarded rule would read
a[0] here, the shipped unchanged guard on the REAL index traps). Both loops
are themselves FIRING shapes: each `.expect` pins the verbatim `-O` window
(cursor init with the guard NOT run, guard lines naming the baked length, the
access off the cursor channel, the latch bump by step*stride) plus the exact
`# KOPTFIRE 19 main a stride ...` stamp line; each ships a `.run`
expected-output file (first line `exit 1`, the rest the literal stdout both
faces must print byte for byte).

RED tail (fixtures committed before the wiring, 22a777f):

    FAIL trap_boundary (bad expect header)
    FAIL trap_wrap (bad expect header)
    bump27 trap_boundary: ... first line is 'RUN', want FIRE or REFUSE
    bump27 trap_wrap: ... first line is 'RUN', want FIRE or REFUSE
    FAIL: 2 bump27 check(s) on 14 fixture(s)

GREEN after the `--bump27` RUN mode landed in check_kiln.py (`ok: 14 bump27
fixture(s)`): the RUN mode keeps the face legs and adds `bump27_run_leg` -
build the program plain and with -O, run both images under qemu host_linux,
pin each face's exit and stdout bytes against NAME.run AND pin the two faces
equal to each other. Bitten: a corrupted trap line fails both faces with
their actual bytes shown (reverted). Evidence, both traps, all three builds
(plain face, -O face, and the rule-off baseline build): byte-identical
stdout, exit 1.

    trap_boundary stdout (57 B): '7\n11\n13\n17\n19\n23\nkiln: index out of bounds: 6 (length 6)\n'
    trap_wrap stdout (49 B):     'kiln: index out of bounds: 1073741824 (length 4)\n'

The printed index pins the trap iteration: boundary dies at iteration 6 of a
loop whose condition runs to 8; wrap dies at iteration 0, naming the wrapped
product's index.

### The law 7 attribution ledger (tools/attrib27.py)

Rebuilds the true rule-off baseline every run (repo kiln sources +
`git show 90a42e4:src/kiln/emit.c`, gcc; NOT a stash - that trap is in the
task 1 section above), compiles the whole -O corpus with both builds (17 apps
+ 199 goldened cases + 24 opt cases + 5 kbench twins = 245 files), and pairs
every file-tail `KOPTFIRE 19` stamp against the diff regions. Categories:
tail (the stamp lines themselves, one per cursor), footprint (the rule's own
lines: a reference to the file's cursor slots from the KOPT_TRACE=1 census,
the stride-4 `lsl #2`, the step*stride bump constant, or the frame-size
constant that grew by the cursor words), drift (inside the stamped fn but
carrying no rule line: the ACCEPTED rule 14 promote re-decision of the drift
envelope - prologue/epilogue push/pop flips, guard operand rewires, register
rebinds, frame offset shifts - tallied per shape and named, never folded
into the footprint count), and outside (an orphan). The footprint-drift
category is the ruling already recorded above: `file` and `grow` carry the
named push/pop r4 flip + guard operand rewrites, and the ledger now shows the
same class (register rebinds from the cursors winning pool slots r4/r10/r11)
on every stamped file, disclosed.

Full ledger output at head 086d8aa:

    rule-off baseline: repo sources + git show 90a42e4:src/kiln/emit.c, gcc-built every run
    corpus: 245 files (apps + goldened cases + opt cases + twins), kiln -O -S with both builds

      src/kiln/apps/lsk.kiln            stamps 2, hunks 26 (footprint 4, drift 21, tail 2), outside 0, owned 2/2
      src/kiln/apps/rmk.kiln            stamps 2, hunks 34 (footprint 2, drift 31, tail 2), outside 0, owned 2/2
      src/kiln/apps/wck.kiln            stamps 1, hunks 21 (footprint 3, drift 17, tail 1), outside 0, owned 1/1
      tests/kiln/borrowpush.kiln        stamps 1, hunks 10 (footprint 1, drift 8, tail 1), outside 0, owned 1/1
      tests/kiln/file.kiln              stamps 1, hunks 11 (footprint 1, drift 9, tail 1), outside 0, owned 1/1
      tests/kiln/fspath_roundtrip_a.kiln stamps 1, hunks 10 (footprint 1, drift 8, tail 1), outside 0, owned 1/1
      tests/kiln/grow.kiln              stamps 1, hunks 10 (footprint 1, drift 8, tail 1), outside 0, owned 1/1
      tests/kiln/termprog.kiln          stamps 1, hunks 14 (footprint 2, drift 11, tail 1), outside 0, owned 1/1
      tests/kbench/checksum.kiln        stamps 3, hunks 19 (footprint 3, drift 15, tail 3), outside 0, owned 3/3
      tests/kbench/hexfmt.kiln          stamps 2, hunks 12 (footprint 2, drift 9, tail 2), outside 0, owned 2/2
      tests/kbench/linecount.kiln       stamps 3, hunks 19 (footprint 3, drift 15, tail 3), outside 0, owned 3/3
      tests/kbench/wordfreq.kiln        stamps 4, hunks 37 (footprint 8, drift 28, tail 4), outside 0, owned 4/4

    233 file(s) byte-identical rule-off vs rule-on with zero stamps (the law 10 collateral)
    attrib27: 245 files, 22 stamps, 223 hunks, orphans 0    (exit 0)

Exactly the eight blessed golden files plus the four stamped twins move;
argwalk and every other file are byte-identical with zero stamps; every
stamp owns a moved region inside its stamped fn (per-stamp ownership lines
with face line numbers and the matching evidence print above each file's
drift tally - the full listing lives in the task 3 report). Bitten twice: a
corrupted wck golden fails as an unblessed drift (rc 1); a scratch run with
the baseline pointed at the rule-on emit.c orphans all 22 stamps (a firing
with no moved lines, rc 1). The per-stamp pairing keys on the census slot:
b27_scan mints @19c<n> names and appends the stamp lines in one pass in the
same (loop, group) order, so stamp i is slot @19c<i> by construction.

### Size honesty (law 9)

    apps .s ledgers (17 apps, sums of the emitted faces)
      -Os   552766 B rule-off  ->  552766 B rule-on   (0 B, unchanged;
            equals the pre-phase number recorded in NOTES-phase25, and every
            per-app -Os face is cmp-clean between the two builds)
      -O    551628 B rule-off  ->  552264 B rule-on   (+636 B = +0.1153 %;
            floor is +0.5 %: PASS. The rule-on number is the same the
            --opt-asm ledger line prints: 616585 -> 552264 (-10.4 %))
      plain 616585 B unmoved (both builds, byte-identical faces)

### PC speed preview (qemu times - NOT the gate, card numbers are)

bench_kiln --pc twin times, kiln -O ms best-of-3, rule-off baseline build vs
head, back-to-back in one session, digests equal on both (law 3):

    twin        rule-off  rule-on   delta
    argwalk          467       481     +14  (zero stamps, byte-identical
                                           face: pure qemu noise)
    checksum         537       507     -30  (-5.6 %, the promoted roll cursor)
    hexfmt           484       473     -11  (-2.3 %)
    linecount        533       492     -41  (-7.7 %, the promoted scan cursor)
    wordfreq         647       634     -13  (-2.0 %)
    total           2668      2587     -81  (-3.0 %)

### Verification receipts (head + this task's commits, PC only, no board)

  - `make check`: `ok: 14 case(s)`.
  - `check_ref` (build/ref/cc present): `identical: 38, ..., different: 0` (rc 0).
  - `check_kiln --pc`: `ok: 495 case(s)`.
  - `check_kiln --opt-asm`: `ok: 17 app(s), 199 golden(s), 24 opt case(s)`,
    `app .s size: 616585 -> 552264 bytes (-64321, -10.4%)`; zero further
    golden diff at head (the task 2 bless holds; plain and -Os golden dirs
    `git diff` empty since the bless commit).
  - `check_kiln --bump27`: `ok: 14 bump27 fixture(s)` (the trap cases wired
    as 13/14, RED proven above).
  - `tools/attrib27.py`: `attrib27: 245 files, 22 stamps, 223 hunks, orphans 0` (rc 0).
  - `check_edit --pc`: `ok: 14 case(s)`. `check_libs`: `ok: 12 case(s)`.
  - `check_basic --pc`: `ok: 140 cases`, `PASS asan: 140 cases, no leaks`.
  - `bench_kiln --pc`: `ok: 5 twins, digests equal across all builds (qemu, best of 3 runs each)`.
  - bootstrap: committed-cc double build of kiln (`src/compiler/cc -I src/kiln`
    over src/kiln/*.c, twice) cmp-clean and equal to `root/bin/kiln.bin`:
    sha256 471365d2... 435011 B (unchanged from task 2's receipt - this task
    touched no src). Frozen digests unmoved: editk.bin 227f09f8.../37865 B,
    libt2.a c90178bb.../2874 B.
  - Tooling lives outside src/ only (Python): check_kiln.py RUN mode,
    tools/attrib27.py, the trap fixtures. No bootstrap exposure.

## Task 4: the card gate tool (PC only - the controller runs the card session)

`tools/gate_speed27.py` is the one-command gate runner. Exit codes are the
verdict law: 0 PASS, 1 KILL, 2 `GATE ABORT` (no verdict: a truncated
session, a busy port, a sanity refuse, a trap mismatch, or a missing/
incomplete leg set is never extrapolated and never a KILL). It reuses phase
26's `probe_speed26_lega` machinery untouched (run_session checkpoint law,
torn tail, resume iff bin_sha AND face_sha match, best-of-3, the CardRunner
put+fetch hash staging, the end-of-session face-hash step) and attrib27's
baseline rebuild (repo kiln sources + `git show 90a42e4:src/kiln/emit.c`,
rebuilt fresh every run - a git stash baseline is the documented NO-OP trap).

The plan (task-4 brief, binding order, one session):
  1. Kcal co/ko FIRST - probe_speed26's calibration programs (Kcal.c with
     cc -O, Kcal.kiln with the shipped kiln -O, check pinned by
     Kcal.expect `check 100000069`): harness sanity; a Kcal leg missing its
     check aborts before any twin leg pays card time;
  2. the 5 twins, kiln -O BASELINE faces best-of-3, then the RULE faces
     best-of-3 (the gate legs; every put fetch-hash verified, every run
     gated on the manifest check line - law 3);
  3. the two law 2 trap programs (`tests/kiln/bump27/trap_boundary.kiln`,
     `trap_wrap.kiln`) built with the shipped kiln -O, put hash-checked,
     run on-card: stdout bytes AND exit must equal the `.run` pins (the PC
     qemu reference; `run_exit` keeps the `[exit N, T ms]` line board.run
     drops). A mismatch is GATE ABORT (a broken session, never a KILL).
     The twin session has ENDED by now (`CardRunner.end` rmdir's
     `/tmp/kb26`) and the kernel's recv_file never makes a parent dir, so
     trap_legs re-mkdir's the staging dir (begin's spelling) before its
     first put, contract-pinned with a stub board that records the order;
  4. the split-band faces for the two FIRING hot loops (checksum roll,
     linecount scan; the phase-26 `gen_split` harness re-instruments the
     twin source, both kilns build it) timed BASELINE then RULE best-of-3.
     EVIDENCE legs: the per-band ms deltas print in the verdict block, a
     band failure only annotates, it never changes PASS/KILL;
  5. the face-hash check, run TWICE (fix round 3): right after the port
     is taken, BEFORE the card minutes (the first real run found a stale
     phase-26 `/bin/kiln.bin` `1549717f`/414263 only at the end, after
     every leg had paid; a mismatch now aborts with zero timed legs and
     prints the remedy - put the stamped face, re-run to resume), and
     again at the session end (a face that moved mid-session is a
     different failure): the card's `/bin/kiln.bin` `471365d2`/435011 and
     `/bin/cc.bin` `d7257891`/230296 fetched back and hashed against the
     stamped phase-27 faces; a moved face voids the session (ABORT). The
     early check pays the frozen begin's shield law first (fix round 4):
     a guarded `echo hi` absorbs a misread first answer on a fresh open,
     so no fetch is ever the first command on the wire.

ONE port, ONE connection (fix round 3, from the first real run): the card
refuses a second exclusive open of its own serial port, and
`CardRunner.begin` builds a fresh `board.Board` every session (board.py
has no close) - so the band session died `port busy` while the twin
session's Board was still alive. `SharedPortRunner` (a subclass,
probe_speed26_lega stays frozen) re-presents the live board as
`board.Board` around the inherited begin, so every session still stages
fresh (the mkdir, fixture re-put and job puts + fetch-back sha verify are
genuinely needed again: the session end rm'd the binaries and rmdir'd the
dir); the inherited end only rm's files and never closes, so the single
connection outlives all sessions. The program opens its one Board right
after the port lock, before the early face check.

Before the port is touched: the port lock (O_EXCL lockfile + flock, held
before `board.Board` opens anything, second holder refused); the pair
sanity (`classify_pair`: stamps only on rule faces - stamps on a baseline
face scream the rebuild NO-OP, every moved line inside a stamped function,
zero-stamp pairs byte-identical, stamps with no moved line refuse); and the
qemu pre-check, now widened with the session: every twin and band face
prints the native-referee check line, every Kcal face its `.expect` line,
and every trap face its `.run` pin (exit + bytes), so a face that would
abort the card session never reaches the card. Journal
`/tmp/opencode/gate27.jsonl` (one JSON line per finished leg, `--group
rule27` tags), results `gate27-results.json`, plan with md5+sha256 per
binary and the full `plan_order` in `build/gate27/plan.json`; the
put-verify is the probe's fetch-back sha256 law with the md5s stamped
alongside. `--archive DIR` copies journal + results + plan at the end of
every run, abort included.

Verdict math (GATE LAW): per-twin best-of-3 deltas, TOTAL baseline and rule
ms, floor = 1.0 % of the IN-SESSION baseline (~82.8 s from legA26, so
~830 ms), plus the pre-registered 830 ms constant; both floors print for
the record. Final line exactly
`GATE: baseline <ms> rule <ms> drop <pct> floor 1.0 -> PASS|KILL` (the drop
prints two decimals: a 0.96 % cut says `drop 0.96 ... -> KILL`, never a
rounded `drop 1.0` glued to a KILL); an incomplete session ends with
`GATE ABORT`. Exit-code contract has NO leaks: main's catch-all turns any
unexcepted error (JobError console glitch, face_check BoardError,
serial-open failure) into GATE ABORT exit 2 with the reason stamped - a
traceback escaping with Python's exit 1 would read as KILL.

Receipts (fix round 4, PC only, no board touched):
  - a REAL card session ran between rounds and proved the laws bite: all
    12 timed legs (Kcal + baseline + rule, best-of-3) and both trap byte
    legs passed on-card, then the band session died `port busy` (second
    Board, see above) and the face-hash end found the stale card - both
    fixed in round 3. Round 3's re-review found the early face check had
    become the FIRST command on a fresh Board, losing the frozen begin's
    shield ("the first command after a reset may be misread"): main now
    pays a guarded `echo hi` itself before any fetch, and the suite pins
    that a stub card misreading the first answer still walks to a verdict
    with the echo as the first command on the wire.
  - unit tests `python3 tests/probes/speed27/test_gate27.py`:
    `ok: 91 gate27 test(s)`, no board port, no qemu (board.py is only
    imported for BoardError and the prompt/exit regexes; stub boards
    record the trap-leg order and the run_exit law). The old checks stay
    green; round 1 pinned the FULL plan order (Kcal co/ko first, traps
    after the twins, split bands last, face-hash end), the CardRunner
    `kind` exec contract, the Kcal-first abort (journal stays empty), the
    trap `.run` pins, the band annotation (verdict unchanged) and the
    verdict line; round 2 added the trap mkdir-before-first-put order,
    the trap byte mismatch, the run_exit law and the no-leak exit-code
    contract (JobError mid-twins and a face_check BoardError both leave
    GATE ABORT exit 2, never exit 1), two-decimal drop renders; round 3
    added the full-session stub walk (a PortStub installed as board.Board:
    Board constructed EXACTLY ONCE across face check + twins + traps +
    bands, the band session re-stages on the shared connection AFTER the
    traps, all 16 legs journal in plan order, the band ms land in the
    journal entries and print as `band roll (checksum): baseline 400 ms
    rule 360 ms delta 40 ms (evidence)` with no band_note, verdict PASS)
    and the early face check (a stub card serving a stale
    `/bin/kiln.bin` aborts exit 2 with the remedy printed and ZERO timed
    legs journaled or staged); round 4 adds the shielded open (the first
    command on the wire is the guarded echo, no fetch runs before it, and
    a misread first answer is absorbed: the walk still PASSes).
  - `--dry-run`: `plan: 16 timed legs ... 2 trap byte legs ... face-hash
    end`; pair sanity `argwalk: pair identical` (same sha both faces) and
    stamps `checksum 3, hexfmt 2, linecount 3, wordfreq 4`; referees
    758925/935344/82188/818224/643549; kcal pinned 100000069; trap pins
    exit 1 + 57/49 bytes.
  - split faces and traps verified under qemu by hand: both checksum split
    faces check 935344, both linecount split faces 818224, both traps
    answer their `.run` pins (exit 1 + the trap line).
  - `make check` unchanged green; goldens and all tracked files unmoved
    (tooling is Python outside src/).

The controller runs the card session (one command; the archive dir is made
inside the same command, and after a REAL run the controller also copies
the artifacts to `tests/probes/speed27/` for commit):

    cd <repo> && mkdir -p build/kb26/gate27 && python3 tools/gate_speed27.py \
        --archive build/kb26/gate27 \
      ; cp -f /tmp/opencode/gate27.jsonl /tmp/opencode/gate27-results.json \
        build/kb26/gate27/ 2>/dev/null; true

On KILL the law 1 revert applies: src + goldens back to the stamped
baseline commit, records only, the kill itself is the gate working.

## Task 5 close-out: the card gate is GATE PASS (session gate27-20261224-012829)

### The gate session (controller-run on the card, tools/gate_speed27.py, exit 0)

Two card sessions, one verdict. Session 1 `gate27-20261224-004654` is kept
as a record, not a verdict: its 12 timed gate legs and both trap byte legs
all passed on-card, then the laws aborted it exactly as designed - the band
session opened a second connection to the port (the card refuses it; fixed
in fix round 3 by `SharedPortRunner`) and the face-hash end found the card
still carrying the phase-26 `/bin/kiln.bin` `1549717f`/414263 (fixed two
ways: the controller put the stamped `471365d2`/435011 face, and the
fix-round-3/4 early face check now refuses a stale card with zero timed
legs). Its finished legs were not re-timed: session 2 resumed all 12 on
identical bin_sha + face_sha hashes.

Session 2 `gate27-20261224-012829` GATE PASS, exit 0. Kcal legs co 4698 ms
/ ko 12082 ms (check `100000069` pinned on-card). Twins, kiln -O,
best-of-3, baseline re-timed in the same session (ms):

    twin        baseline    rule   delta
    argwalk        13354    13354       0
    checksum       23356    22599    -757
    hexfmt         14834    14658    -176
    linecount      18001    17408    -593
    wordfreq       13493    13387    -106
    TOTAL          83038    81406   -1632

Drop 1.97 % against the floor of 830 ms - both readings, 1.0 % of the
in-session baseline AND the pre-registered constant - a cut of 1632 ms,
excess +802 ms over the floor. The DECIDING floor is law 8's: 1.0
percent of the baseline re-timed in-session; the 830 ms constant (1.0
percent of legA26's 82753 ms) prints as the pre-registered cross-check
only (controller ruling 2026-12-24, final review: law 8 reads "floor
1.0 percent" of the in-session re-timed baseline, the constant is its
parenthetical estimate; the two agreed here because the card re-timed
83038 ms, 0.3 % from the phase-26 total). The gate's final line verbatim:

    GATE: baseline 83038 rule 81406 drop 1.97 floor 1.0 -> PASS

Band evidence legs (split faces, per firing hot loop): roll (checksum)
baseline 24136 ms rule 22628 ms delta -1508 ms; scan (linecount) baseline
17554 ms rule 17216 ms delta -338 ms. These are the split programs'
internal band-timer readings (journal `bands.roll`/`bands.scan`), which
time the hot loop alone, not the whole-program best-of-3 totals that sit
in the same journal entries (24151/22646 and 17563/17228 ms). The two
law 2 trap programs answered their PC pins on-card byte-identically,
exit 1 (57 B / 49 B). The face
check ran early AND at the session end: card `/bin/kiln.bin`
`471365d2`/435011 and `/bin/cc.bin` `d7257891`/230296, unmoved across the
whole session.

Archives of BOTH sessions (journal + results + plan each) and BOTH
console logs (`gate27-console-1-abort.log`, `gate27-console-2-pass.log`)
are committed under `tests/probes/speed27/gate27/`. The twin
table and the bands are machine-readable in
`gate27-20261224-012829.gate27-results.json`; the regenerate command for a
timing block is the controller's card session (task 4 section), so the
archive is the record and this file the transcription - the table above
was re-read from the results JSON at close-out.

### Selfhost re-baseline at the new kiln.bin face (controller-run, PASS)

`python3 tools/check_toolchain.py --selfhost` exit 0 at the rule-19 face
`471365d2`/435011: the board cc rebuilds all seven tools byte-IDENTICAL to
the PC builds - cc.bin 230296, as.bin 81668, ld.bin 23777, ar.bin 14603,
nm.bin 9453, objdump.bin 41538, and the kiln.c suite to kiln2.bin 435011
B (38.5 s leg) identical to `root/bin/kiln.bin`; the cc2.bin-built
test4..test12 and test15 all PASS; tail `ok: selfhost`. The card now runs
the shipped phase-27 face.

### check_ports --board --opt (controller-run on the card, PASS)

`python3 tools/check_ports.py --board --opt`, full log
`/tmp/opencode/ports27.log`; tail verbatim:

    ok: 178 A/B case(s), 50 skipped, 1 card-path disclosure(s)

178 PASS lines, zero FAIL. The 50 skips are the documented carve-out
classes (argv words over the kernel spawn budget MAX_ARGS 15 / ARG_BYTES
256, the stdin legs (the card console is stdin and `sh` has no `<`), the
no-clock mtime legs, `free`'s runner constants, and the 207-B card path
the card's own `mkdir` refuses at 200 B by arithmetic), and the one
disclosure is the known card-path one - the same on-card face as the
phase-21 close-out's board leg.

### Close-out re-verify (PC only, no board touched by this task)

Every NOTES block whose regenerate command is cheap was re-run at the
close-out head; all green:
  - `check_kiln --bump27`: `ok: 14 bump27 fixture(s)`.
  - `tests/probes/speed27/test_gate27.py`: `ok: 91 gate27 test(s)`.
  - `tools/preprobe27.py`: `PRE-PROBE 27: GO - every stamped hot loop
    reads and bumps its cursor through a promote channel`.
  - `tools/gate_speed27.py --dry-run`: exit 0, the 16 timed legs + 2 trap
    legs + face-hash end; every plan bin_sha equals the archived card
    session's journal sha (checksum_rule `da8474f52f0e`, linecount_sbase
    `c7d12cefc250`, ...), trap pins exit 1 + 57/49 B.
  - `tools/attrib27.py`: `attrib27: 245 files, 22 stamps, 223 hunks,
    orphans 0` - every per-file stamps/hunks/footprint/drift/tail/outside/
    owned number equals the task 3 ledger block (that block's column
    padding is hand-aligned; the tool's own print differs in whitespace
    only); `make` is a no-op at close-out.
  - `bench_kiln --pc`: `ok: 5 twins, digests equal across all builds`
    (qemu best-of-3; that day's qemu matrix kiln-O/cc-O 2.23x).
  - `make check`: `ok: 14 case(s)`; `check_ref`: `identical: 38, ...,
    different: 0`; `check_kiln --pc`: `ok: 495 case(s)`; `check_kiln
    --opt-asm`: `ok: 17 app(s), 199 golden(s), 24 opt case(s)` at
    `616585 -> 552264 bytes (-64321, -10.4%)`, goldens unmoved.
  - Faces at close-out: `root/bin/kiln.bin` `471365d2`/435011,
    `root/bin/cc.bin` `d7257891`/230296; frozen `editk.bin`
    `227f09f8`/37865 and `libt2.a` `c90178bb` unmoved.
  - Typo fixed in the task 3 block: trap_boundary stdout is 57 B, not
    71 B (the `.run` pin, the qemu runs and the on-card legs all say 57).

### The phase's final record

  - RULE SHAPE: optk-era emitter rule 19 "bump", `optO && optSpeed` only
    (plain and `-Os` bytes byte-frozen). Hot-loop array addressing is
    strength-reduced into compiler-synthesized cursor slots (`@19c<n>`,
    slot = base + index*stride), the bounds guard stays verbatim on the
    REAL index, the latch bumps cursor beside index, and the `@prom`
    channel's `c` flag lets promote win a register for a hot cursor
    while every pre-existing slot's decision is pinned (law 10 + the
    controller ruling). Recognition is fail-closed with a named refusal
    list (multi-latch, nested loops, writable base, shared index,
    non-constant stride/step, non-fall-through entry), each refusal
    fixture-pinned byte-identical.
  - GATE VERDICT: PASS. Card twin total 83038 -> 81406 ms, -1.97 %
    against the pre-registered 1.0 % floor (830 ms), session
    `gate27-20261224-012829`, digests equal on every leg, traps
    byte-identical on-card, faces checked early and late.
  - SIZE LEDGER (law 9): apps `-Os` 552766 B unchanged; apps `-O`
    551628 -> 552264 B (+636 B, +0.1153 % against the +0.5 % ceiling);
    plain faces unmoved. Shipping faces: `root/bin/kiln.bin`
    `471365d2`/435011 (committed-cc double build, and now the card face
    selfhost-re-baselined); frozen faces unmoved all phase.
  - DRIFT ENVELOPE: the law 10 proof clause (zero-stamp faces
    byte-identical; inside a firing function the rule-14 promote
    re-decisions are accepted, disclosed drift) - spelled out in "The
    drift envelope" above, tallied per shape by `tools/attrib27.py`
    (233 zero-stamp files byte-identical, 22 stamps own 223 hunks,
    orphans 0), blessed once in task 2.
  - NEXT LEVERS (the gate passed; what the rule left on the table): the
    three twins whose HOT loops refuse rule 19 carry the remaining
    phase-26 hot bands argwalk 7714 ms (zero stamps - its walk shape
    carries no indexed bump at all), hexfmt 6673 ms (multi-latch
    statement forms, `b27lat_multi`), wordfreq 7286 ms (nested loops,
    law 6). Widening recognition to multi-latch and nested bump shapes
    is the named follow-up. Parked from task 4: optk comment
    classification (would let stamps go inline) and the CURSOR-counted
    stamp block (runners and ledger key on it).

## Open for the next task

  - the loop shapes rule 19 refuses in the three hot bands above
    (multi-latch, nested loops) - the next speed lever, priced by the
    LEG A bands in the final record;
  - optk comment classification (would let stamps go inline; measured
    interaction documented in the task 1 ruling);
  - the stamp block counts CURSORS, not loops (a two-cursor loop stamps
    twice) - the ledger and the runners key on that.
