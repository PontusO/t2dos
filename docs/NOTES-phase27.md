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

## Open for the next task

  - law 7 attribution ledger (key it on the named stamps: app + fn +
    cursor off one grep) + the bench speed gate on the card.
  - optk comment classification (would let stamps go inline; measured
    interaction documented above).
  - the stamp block counts CURSORS, not loops (a two-cursor loop stamps
    twice) - task 3's grep convention should know.
