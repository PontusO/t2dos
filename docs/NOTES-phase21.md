# NOTES - kiln phase 21: the measured -O mirror

## goal

Decide, by measurement rather than by guess, which of cc's `-O` peephole
rules are worth mirroring into `kiln -O` (Stage A of the phase-21 spec).
Task 0 emits the 17-app kiln corpus as `.s`, fingerprints every rule from
`src/compiler/opt.c` + `src/compiler/licm.c` (the `peep()` driver at
licm.c:510) against it, and adjudicates the Stage A list from the hit counts.

## current hypothesis

kiln already emits in cc's peep-friendly dialect (subw/addw r7-address
materialization, push {r0}/pop {r1} spill windows, ite/movC pairs), so a
line-array peephole pass over kiln's emitted text - the spec's captured-
output mirror design - has real work to do: three rules alone (peep_ld,
peep_push, peep_ite) fire on ~3000 of the corpus's 31.7k instruction lines.

## ruled out

- Rules keyed on shapes kiln never emits: the `mov r1, r0` address-copy
  family (peep_tor1/peep_store/peep_mov), `[r7, #off]` memory forms
  (peep_reload), indexed adjacency (peep_idx), `add.w rA, r9, rA` (peep_gidx),
  register promotion (peep_hsrc/peep_tohi), the indirect-call idiom
  (peep_icall) and the whole VFP family (peep_fp*/fmov/vstr/fpush). All zero
  hits, see the table and the adjudication below.
- That peep_mov could fire compositionally after peep_push: 516 compare
  windows would fold, but 0 end in the single `movw r0, #N` line peep_mov
  needs (kiln's windows hold LD sequences, which peep_ld folds instead).
- That peep_idx could fire after the push window closes: all 203
  `adds r0, r1, r0` sites are followed by `pop {r1}` or `push {r0}`, never an
  adjacent `LD r0, [r0]`.

## next step

Task 2 landed the line-array builder in optk.c (kinds, barriers, windows,
kL decode) with the round-trip law pinned byte-exact (see the classifier
audit below). Task 3 implements the Stage A mirror with the KEEP list below
(in cc's driver dispatch order - peep_astore must run from the froff line
before peep_push claims the same window, and the unreferenced-label cleanup
of licm.c:520-522 comes along - except that kiln keeps every label, so the
cleanup is deliberately NOT mirrored; the 17 unreferenced kL labels survive
and check_kiln's optcases/twofn shape pin proves it). Flag the one ADD
candidate (pool-slot fold, 273 sites) to the spec owner; it is beyond the
mirror and not in Stage A unless adjudicated in.

## the fingerprint table

Corpus: `build/host/kiln -S` on the 16 NAMEk apps + edit.kiln (the
check_ports.py --bless-asm invocation, run from the repo root, -S links
nothing), 17 files, 38696 lines, 31737 instruction lines, HEAD 108865e.
Reproduce: `make && python3 tools/fingerprint_opt.py --emit`.
Every number below is from that one run (2026-12-12); the guards are cc's
real dead()/fdead() path-following liveness ported to Python, so "hit" means
pattern AND liveness, not raw shape. Cross-checks: peep_ld matched an
independent grep count exactly (1381); peep_ite 464 against a guard-free
shape upper bound of 465; peep_push 1174 equals its guard-free bound.

| rule         | src       | hits | pattern |
|--------------|-----------|------|---------|
| peep_ld      | opt.c:428 | 1381 | subw/addw r0, r7, #N ; LD r0,[r0] -> LD r0,[r7,#off] |
| peep_push    | opt.c:221 | 1174 | push {r0} pxline+ pop {r1} -> mov r1, r0 |
| peep_ite     | opt.c:389 | 464  | ite C ; movC r0,#1 ; mov!C r0,#0 ; cmp r0,#0 ; beq/bne -> b!C/bC |
| peep_br      | opt.c:407 | 219  | branch fold / dead code / thunk shapes |
| peep_astore  | licm.c:438| 80   | subw r0,r7 ; push{r0} ; X ; pop{r1} ; str r0,[r1] -> str r0,[r7,#off] |
| peep_r1fr    | opt.c:304 | 34   | subw/addw r1, r7, #N ; [r1] access -> [r7, #off] |
| peep_dce     | fp.c:242  | 25   | dead mov r0-r3 |
| peep_push2   | opt.c:257 | 10   | push/pop window where X uses r1 (cc's fallback) |
| peep_tor1    | opt.c:279 | 0    | X r0 ; mov r1\|r2, r0 -> X r1\|r2 |
| peep_mov     | opt.c:356 | 0    | mov r1,rS ; movw r0,#N ; cmp/adds/subs r1,r0 |
| peep_store   | opt.c:373 | 0    | subw r0,r7 ; mov r1,r0 ; X ; str r0,[r1] |
| peep_reload  | opt.c:344 | 0    | str r0,[r7,#off] ; ldr rX,[r7,#off] -> mov |
| peep_idx     | opt.c:336 | 0    | adds r0,rA,r0 ; LD r0,[r0] -> LD r0,[rA,r0] |
| peep_gidx    | licm.c:475| 0    | add.w rA,r9,rA ; LD/ST [rA] -> [r9,rA] |
| peep_hsrc    | licm.c:405| 0    | mov rA, promoted rP ; X (kiln has no promotion) |
| peep_tohi    | licm.c:420| 0    | X rA ; mov rP, rA (promotion N/A) |
| peep_icall    | licm.c:502| 0    | push{r0} ; ldr r1,[sp,#0] ; blx r1 ; add sp,#4 |
| peep_fp*     | fp.c:279  | 0    | any VFP line (fmov/vstr/fpush/fp-dce family) |

peep_br breakdown: br_fold 116 (bC L1 ; b L2 ; L1:), br_next_label 75
(b L ; L:), br_thunk 28 (branch to a branch retargets), br_samecond 0,
br_unreachable 0 (kiln emits no code after an unconditional b).

Extra shape counts (Task 0 brief list):

| shape | count |
|-------|-------|
| push {rN} lines / pop {rM} lines | 4515 / 2791 |
| push/pop pairs (depth-matched; calls, sp moves, back-edges end a pair) | 1585 |
| ... adjacent (no instruction between push and pop) | 0 |
| dead str (same location written twice before any load of it; base-register window check is an approximation, see fingerprint_opt.py) | 0 |
| movw r0,#N<=255 ; <=2 lines ; cmp r1\|r2, r0 | 0 |
| movw r0,#N<=255 ; <=2 lines ; cmp r0, #imm | 0 |
| mov sp, r7 / pop {r7, pc} / epilogue pair | 92 / 92 / 92 |
| cmp r1\|r2, r0 right after pop {r1} | 525 |
| ... inside a peep_push-foldable window | 516 |
| ... window exactly movw r0,#N<=255 (would chain into peep_mov) | 0 |
| unreferenced kL labels | 17 of 1850 |
| directive line share | 3203 of 38696 content lines (8.3%), 3003 of them .byte |
| top mnemonics | push 4515, mov 3331, ldr 2988, pop 2791, movw 2520, addw 1928, cmp 1848, subw 1731, str 1497, add 1285 |

Beyond-mirror candidates (shapes with no rule in cc's set):
`addw r0, r9, #N ; LD/ST r0, [r0]` (pool slot -> one `[r9, #N]` access):
273 sites, subject to the 12-bit unsigned offset encoding.

## Stage A adjudication

Per-rule keep/drop for the `kiln -O` mirror, against the spec's Stage A list.
This deviates from the spec (which pre-supposed mirroring cc's set as-is);
per the Task 0 brief the zero-hit rules are dropped and the spec correction
goes into the close-out.

KEEP (in rough value order):
1. peep_ld - 1381 hits. The workhorse: kiln materializes every frame address
   with subw/addw r0, r7 and never uses the [r7,#off] memory form, so almost
   every local access is a fold candidate.
2. peep_push - 1174 hits (guard-free bound equals the guarded count).
3. peep_ite - 464 hits; kiln's bool materialization (ite + moveq/movne pairs,
   672 ite lines) is built for this rule.
4. peep_br - 219 hits across four cheap control-flow shapes; mirror together
   with the driver's unreferenced-label cleanup (17 dead kL labels).
5. peep_astore - 80 hits; kiln's assignment idiom IS the subw/push/X/pop/str
   window. Must dispatch from the froff line before peep_push claims the
   shared window (cc's order at licm.c:535), which is also why the raw
   peep_push count and this one overlap by design.
6. peep_r1fr - 34 hits, small but real (r1 frame aliases folded to [r7,#off]).
7. peep_dce - 25 hits; one-line rule, general value, keep.
8. peep_push2 - 10 hits; only worth its cost as the fallback stub cc has.
   Lowest priority; drop from Stage A if the mirror budget is tight.

DROP (zero hits in this dialect; re-fingerprint if codegen changes):
- peep_tor1 (0) - kiln's 39 `mov r1, r0` lines all follow stores or labels,
  never an r0-writing line.
- peep_mov (0) - raw and compositional both zero (0 of 516 folded compare
  windows end in the single movw line the rule needs).
- peep_store (0) - no address-copy idiom; kiln spills through push/pop.
- peep_reload (0) - kiln emits zero `str/ldr rX, [r7, #off]` lines.
- peep_idx (0) - all 203 `adds r0, r1, r0` sites hit pop/push, not LD.
- peep_gidx (0) - kiln indexes globals as addw r0, r9, #N, never add.w rA,r9,rA.
- peep_hsrc, peep_tohi (0) - no register promotion and no locals in
  r4-r6/r10-r11 in kiln's dialect; guards N/A by construction.
- peep_icall (0) - kiln's calls are bl/blx r8 (553 syscalls through r8), not
  cc's ldr r1,[sp,#0]; blx r1 four-liner.
- peep_fmov, peep_vstr, peep_fpush, peep_fp (fp.c family, 0) - kiln emits no
  VFP instructions at all.

ADD candidate (beyond the mirror, flag to the spec owner, NOT pre-approved):
- pool-slot fold `addw r0, r9, #N ; LD/ST r0, [r0]` -> `LD/ST r0, [r9, #N]` -
  273 sites; the single highest-value non-mirror rule.

## surprises about kiln's dialect (for the record)

- kiln already speaks cc's peep dialect on the hot paths, which is why the
  mirror route works at all; but it never mixes immediate and memory peep
  shapes the cc front end makes (no [r7,#off] accesses, no add.w rA,r9,rA).
- The syscall convention (`push {r4}`, 8-align with bic.w/mov sp, `movs r1,#n`
  arg count, `blx r8`, `mov sp, r4`, `pop {r4}`) is opaque to the peep rules
  by construction: peep_astore's `mov r2, sp` window guard (port kept) is the
  only part that knows about it, and kiln's `mov sp, r3/r4` lines reject it
  via oprd==13, so syscall blocks are never rewritten. Keep that behavior.
- 8.3% of emitted lines are directives, 3003 of them `.byte` string data in
  the .data section: any kiln -O pass must fingerprint-and-skip data lines;
  the peep corpus is the .text lines only.
- All 92 functions end in the textbook `mov sp, r7 ; pop {r7, pc}` tail -
  uniform enough for the trimframe task to key on it.

## Task 2: the classifier audit (optk.c)

Every line shape emit.c can emit, classified. The mnemonic list was grepped
from every `oput/ol1/ol2/ols` and raw `sprintf` first-argument literal in
emit.c (helpers included: `imm`/`imm2` emit movw/movs/mov, `r9_addr` the
movw/movt #:lower16/#:upper16 pair, `r9_off`/`var_base` the addw/subw forms,
`emit_cc`/`emit_norm01` the `ite`+`mov<cc>` pair, `sys_call` the blx r8
block). The kind column is optk.c's; the count column is the 17-app corpus
(same 38696-line corpus as the fingerprint table, `build/host/kiln -S`).

| kind  | members (per emit.c literal grep) | corpus lines |
|-------|-----------------------------------|--------------|
| L_INS | add add.w adds addw ands asr.w bic.w cmn cmp eors ite ldr ldrb lsl lsl.w mls mov mov<cc> (eq ge gt le lt ne) movs movt movw muls mvns negs orrs pop (non-return) push sdiv str strb sub sub.w subs subw | 30301 |
| L_LAB | `kL%d:` (decode -> llab), `<name>:` function heads (named, llab -1); all kept, law 1 | 1942 |
| L_DIR | .syntax, .thumb, .text, .global (132), .data (opens data mode) | 200 |
| L_DAT | every line after .data: `.Ldata:` (17), `.byte` image lines (3003), kargc:/kargv: labels (linkarchive face) | 3020 |
| L_BAR | bl (395), blx (553; the r8 syscall shape; blx rX generically), bx lr (never emitted today, barred by law anyway), pop {r7, pc} (92, exact operand) | 1040 |
| L_BR  | b.w beq.w bge.w bgt.w bhi.w ble.w blo.w bls.w bne.w (targets kL-decoded into llab, conditions into lcond; kiln emits b.w/beq.w/bhs.w/blo.w/bls.w/bne.w/ble.w - the wider cc family is decode-ready, 0 hits) + bhs.w | 2193 |
| L_UNK | everything else: the default safe (never matchable, never deletable, a barrier) | **0** |
| total | | 38696 |

Notes on the audit:

- The classifier's C builder and an independent Python mirror agreed on
  every kind count above; the first run disagreed by 571 lines and that is
  how the missing `bic.w` (571 in the corpus, emit.c's 8-align/sp-clear
  helper) was caught. L_UNK 0 means the audit is complete: every line of
  the corpus is a recognized kind.
- pop is split on its operand: `pop {r7, pc}` is the epilogue return (L_BAR,
  92 lines = the 92 function tails), every other pop is a plain L_INS spill
  (the 2699 corpus `pop {rN}` lines the peep_push family fires on).
- mov<cc> (moveq/movne/movge/movlt/movle/movgt, 1344 lines) is matched as
  whole mnemonics, not a `mov` prefix: a prefix match would let `movw`/
  `movt` leak into the wrong arm, and ite blocks need the cc spelled out.
- `mls` (10), `ands` (2), `asr.w` (2) are the long tail of the app corpus:
  one emit.c site each, all recognized; `eors`/`lsl.w` have one emit.c site
  each and show up in the case goldens (bitand/bitops), not in the apps.
- `cmn` and the bhi.w/bge.w/blt.w/bgt.w conditions are NOT emit.c grep
  hits: they sit in the classifier as decode-ready symmetry (one strcmp
  each), not as coverage of anything emitted today.
- Task 3's poison pins are committed as tests/kiln/optcases/ (see the leg 3
  docstring in check_kiln.py): twofn.kiln carries an unused kL (kL2), a
  .byte literal, a trap tail right after a pop {r7, pc}, and a mov after a
  pop {rN}; deadstore.kiln carries the dead-store pair across a bl and the
  function boundary right after an epilogue. kiln cannot compile a mov
  literally after its own epilogue pop (measured: every corpus epilogue is
  followed by a trap label, .global or .data), so that pin spells the
  closest realizable shape and says so in its header.

## Task 3: the Stage A rules (optk.c engine)

The KEEP rules are in: peep_br, peep_push, peep_push2, peep_r1fr, peep_ite,
peep_astore, peep_ld, peep_dce and the controller-approved tor9
(`addw r0, r9, #N` + adjacent `LD/ST rX, [r0]` -> direct `[r9, #N]`; word
offsets 0..4092 % 4, bytes <= 255, `str r0, [r0]` refused - that one stores
the address itself). The driver mirrors cc's peep(): sweep until quiescent,
16 rounds capped, cc's dispatch order (astore before push's window), and the
pool guard `lppos + 2400 > lpcap` ends the rounds before a rewrite could
overflow the text pool. Deletions are L_DEL marks; the re-emitter prints
every non-deleted line's bytes verbatim, so no-fire output is the capture
byte-for-byte (the tiny.kiln identity contract pins it).

Laws that diverge from cc on purpose:

- every label is KEPT (cc's licm.c label deletion is not mirrored), and
  dead()'s label arm answers "alive": a label mid-span may be a branch
  target from a line the scan did not visit. peep_ite's at-target query
  starts at nx(k) instead: the branch's own target label is the entry being
  analysed, not a mid-span unknown (without that skip the fold refused on
  every corpus site; with it, 422 firings).
- function windows (lwin) are never spanned; movw/movt #:lower16/#:upper16
  pairs are never split; bl/blx/bx/epilogue-pop are L_BAR and stop both the
  patterns and the liveness walks; dead() at a syscall answers "r0-r2 live"
  (the blx r8 shape reads them - cc's 256->7 rule checked before the
  reg<=3||reg==12 arm).
- tor9's liveness law: the folded-away address must be dead UNLESS the
  folded line itself rewrites r0 (`ldr r0, [r0]` kills the address in the
  act of loading: rd == 0 folds unconditionally). The first cut required
  dead(0) always, which declined every real anchor - kiln loads statics to
  consume them - and fired 0 times; rd == 0 is now exempt and tor9 folds
  1334 anchors over the corpus.

## Task 3 measurements

App .s size under -O (check_kiln.py --opt-asm ledger, the 17 apps):
616585 -> 559888 bytes, -56697, -9.2%. Largest single win edit:
179103 -> 155985 (-12.9%); smallest mvk -146 (-1.2%).

Firing census (KOPT_TRACE build over 224 sources: 17 apps + 199 goldened
cases + 8 optcases; 222 files change under -O, 2 answer plain bytes -
optcases/tiny.kiln and the `exit` case - and have zero firings, which is
exactly the contract those two files state):

  ld 4554, push 2661, br 2638, tor9 1334, r1fr 749, astore 562, ite 422, push2 159

Attribution proof: every changed file has at least one rule firing in the
trace (tools run: /tmp attribution + the KOPT_TRACE build in-tree). The
earlier plan of a Python mirror matching the C output byte-for-byte was
dropped: the trace comes from the engine itself, so it cannot drift from
what the goldens bless, and the mirror had already drifted (it lagged the
final peep_push2/peep_astore shapes). The Python builder in the mirror is
still how the Task 2 kind-audit cross-check worked; the rules side now
answers to the trace only.

Mutation probe (each rule disabled via -DKOPT_MUT=<id>, all 224 sources
recompiled with -O and byte-compared against the enabled build):

  peep_br 214/224   peep_push 192/224   peep_push2 131/224
  peep_r1fr 179/224 peep_ite   55/224   peep_astore 156/224
  peep_ld 213/224   tor9      201/224   peep_dce  0/224 UNOBSERVABLE

The `-DKOPT_MUT` flag was a throwaway probe build, not an in-tree ifdef (only
`KOPT_TRACE` ships); the per-rule counts stand on their own and the firing
census corroborates them from the engine side.

peep_dce is honest dead weight for now, and stays in because it mirrors cc
and costs nothing: kiln never emits a `mov rX, ...` into r0-r3 whose result
nobody reads (the census and the probe agree from two directions). It is
kept behind the same laws so that if kiln's allocator ever grows that shape,
the fold is already correct there; nothing in the tree claims otherwise.

Gate summary (all PC): check_kiln --pc 495; --opt-asm 17 apps + 199 goldens
+ 8 optcases green; check_ports --pc 228/0 and --pc --opt 228/0 (the -O leg
rebuilds every port binary with `kiln -O -lt2`, stages it over root/bin,
grades the SAME goldens, and restores); check_edit --pc 14; check_libs 12;
check_make 57. ASAN+UBSAN (leaks off per the deliberate-arena law): 672
runs (plain, -O -S, -O per corpus file) 0 hits; soup_kiln.py --opt leg green.
Committed-cc double build of kiln.bin byte-identical; editk.bin sha1
unchanged (ea0d46ec3b587138358ff3c232d43a0a95c8251a).

Blessing law held: the 223 blessed -O goldens (199 cases + 17 apps + 6 bless
optcases; tiny is a `## opt: plain` contract and has no -O golden) were
written only after every corpus delta was attributed to a named rule firing
in the trace above.

## Task 3 gotchas found the hard way

- the double-backslash trap: an editor pass rewrote `"mov\tr"` string
  literals into `"mov\\tr"` inside the dispatch, silently killing every
  preins/isins arm (the trace showed only the builder-kind arm firing);
  caught by the trace's own census (push arm dead on a corpus of 2661
  pushes). Any future edit into optk.c matcher strings: re-run
  attribution_trace.py, whose census is the tripwire.
- kiln's emit NEVER spells a dead `mov r0-r3`; `ite` sites are only dead
  at the target when the target writes r0 first (the itefold optcase is the
  minimal && chain that gets one fold and pins the neighbouring refusal);
  tor9 anchors that push the address (`addw r0, r9, #N` + `push {r0}`) are
  correctly not folded - the push consumes the address itself.

## Task 3 fix round 1: the ccchr(9) condition spelling

ccchr(k, s) spells condition k's two name letters; the k == 9 (le) row fell
through to `return 'e'` for BOTH halves, so le spelled `ee`. Effects, as
found in review and now fixed in one line plus this note: peep_ite's
mov<cc> match and ccidx lookup could never see gt/le (every `ite gt`/`ite
le` site refused the fold: 135 foldable pairs in the case corpus), and any
future peep_br rewrite of a bgt.w/ble.w line would have emitted `bee.w`
(as rejects it loudly, so never a silent miscompile).

After the fix: the firing census over the same 224 sources is
ld 4554, push 2661, br 2638, tor9 1334, r1fr 749, ite 601, astore 562,
push2 160 (ite was 422 before: 179 recovered firings), attribution stays
complete (every changed file has a firing, same 2 identity files), and the
app .s ledger deepens to 616585 -> 557767 (-58818, -9.5%). Re-bless moved
exactly 110 case goldens, 14 app goldens (mvk, rmdirk, writek unchanged)
and the extended itefold golden; every one of the 124 corpus moves carries
an ite (id 5) firing in the KOPT_TRACE trace, so no move is unattributed.
itefold.kiln now folds ONE `blt.w` and ONE `bgt.w` (the gt/le family pin the
rule lacked) with two &&-join ite blocks surviving beside them.

## Task 4: the Stage B trimframe mirror (optk.c)

cc's trimframe (regs.c:932) mirrored into optk.c, called from opt_pass after
the peep rounds converge - the same placement cc has (stmt.c:390: trimframe
rides after peep/promote, so frames the folds made dead trim dead). kiln's
prologue is a fixed five lines (emit.c:2580-2583, imm2 always spells both
halves - no movt-omitted case), so the anchor is exact and the size parses
back out of the movw/movt pair (cc compares the pair against its own sz;
-O only has the text).

The two rules and their guards, with the law decisions:

- SHRINK (trace id 10): sz > 0 becomes `sub sp, #sz` when sz <= 508 and
  sz % 4 - exactly as.c's SUB SP,SP,#imm6 predicate (as.c:586: emit16
  0xB080 | v >> 2, gated at 508 and % 4; cc reaches the same gate with its
  % 8 sizes). No liveness check, same as cc: the reservation is the same
  size, every r7-relative slot and [r7, #off] fold lands where it was.
- DROP (trace id 11): sz == 0 deletes the trio. The honest answer to the
  dispatch's question "does a frame-reserved-but-r7-never-read shape
  exist?": a frame > 0 that nothing reads does NOT exist in the language -
  a frame is exactly 4 bytes per local plus the hidden word, and every
  local is reached through `subw/addw rX, r7, #N` (emit.c:189-190), so
  frame > 0 implies r7 reads. The real dead-frame shape is the other one:
  frame == 0, where emit still spells `movw r1, #0` / `movt r1, #0` /
  `sub.w sp, sp, r1` - three lines computing zero and subtracting it, the
  corpus's most common frame (241 of 758 windows). That is exactly cc's
  sz == 0 arm, which deletes the trio UNCONDITIONALLY (regs.c:941): r7
  reads survive because they read r7 (set by the kept `mov r7, sp`), not
  the reservation - a param's `addw r0, r7, #8` (folded [r7, #8]) still
  addresses the caller's words. kiln's DROP mirrors that: r7-dead is NOT
  required; dropframe.kiln pins a zero-local fn whose param reads through
  r7 and whose -O binary behaves (check_ports --pc --opt).
- kiln KEEPS the frame-pointer dance that cc's sz == 0 arm dismantles
  (`mov sp, r7` and, at nor7, `mov r7, sp` go in cc; regs.c:944-949, plus
  its branch-to-pop duplication at regs.c:950-968). Justification: with
  sz == 0 the reservation moved nothing, so `mov sp, r7` drains mid-body
  pushes to exactly the same sp it did with the trio - byte-stable for the
  Stage A laws (the epilogue pop {r7, pc} is the return barrier dead()
  answers at) and for every blessed shape, and mirroring the dismantle is
  a second, branch-rewriting rule for two bytes a function. If a future
  round wants them, that is the mirror to write, not a tweak of DROP.
- Park (trace id 12 declines): the RETStruct/RETBuf hidden-slot park
  (emit.c:2584-2589) declines the trim for its whole function - the task
  law. Note SHRINK+park is provably safe (same-size reservation), so the
  decline is conservatism, priced at 121 windows. Detection is positional
  at the body head, because park is emitted in four adjacent lines and
  the Stage A folds only rewrite/delete in place: the raw four (`addw r0,
  r7, #8` / `ldr r0, [r0]` / `subw r1, r7, #N` / `str r0, [r1]`), the
  head-folded three, or the fully folded pair (`ldr r0, [r7, #8]` +
  `str r0, [r7, #-N]`). A body CAN mimic the folded pair (param 0 copied
  into local 0, both folds complete): a false decline costs one function's
  trim. On the 228-source corpus the engine declined exactly the 121 raw
  parks an independent plain-side classification finds: zero false
  positives, zero misses there.
- main is conservative: DROP is disabled by window name (its entry glue,
  emit_arg_save, reads the entry sp - [sp] and [sp, #4]; the brief rules
  main conservative and arg_save does reference sp). Three faces, all
  honest: (a) an app-mode main WITH argv glue never trims at all - the
  glue lines precede the push, so the window's first instruction is not
  `push {r7, lr}` and the anchor refuses (22 corpus windows); (b) a
  glue-less main gets SHRINK (same-size, nothing at entry reads through
  the frame) but never DROP (24 zero-frame mains kept); (c) arg_save runs
  BEFORE the push, so even DROP is probably safe there - the guard is
  prescribed conservatism, and it costs nothing on the corpus.
- the > 508 gate needs 128+ locals to exercise: kiln sizes a frame as
  4*(locals+hidden) rounded to 8 (parse.c:1153) and every compound value
  lives in a region, never in the frame - no source shape hits > 508
  naturally (0 of 758 corpus windows), so bigframe.kiln hand-builds a 131
  -local fn (frame 528) as the pin.

Hit census (KOPT_TRACE over 228 sources: 17 apps + 199 goldened cases + 12
optcases; trace ids 10 SHRINK / 11 DROP / 12 park decline):

  SHRINK 349 (206 files), DROP 241 (167 files), park declines 121 (86 files)

Independent plain-side decomposition of the same corpus, 758 function
windows: 349 fits-SHRINK + 241 zero-frame-DROP + 121 park + 24 zero-frame
main (DROP-disabled) + 22 glue-protected main heads + 1 over-508 (the
bigframe optcase). Every engine count equals its plain-side class exactly.

Attribution (the bless gate): 216 of the 227 blessed goldens moved (10 apps
+ 195 cases + all 11 `bless` optcases); every move carries an id 10/11
firing in the trace, zero moves unattributed, zero fired-but-unchanged.
The 11 unchanged blessed goldens: catk, cpk, echok, hexdumpk,
mvk, rmdirk, writek (single main, argv glue, app mode - nothing trims) and
the cases bytes, exit, hello, movedalive_doors (zero stage-B firings).
optcases/tiny.kiln (no golden, `## opt: plain`) still answers plain bytes
EXACTLY because the main guard exists: its only fn is a zero-local main,
so a DROP-enabled kiln would have broken its identity contract here.

Stage B size table (.s bytes, plain / -O stage A / -O A+B; A column from
the HEAD goldens before this change):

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

  (corpus = apps + 199 goldened cases + 12 optcases, the .s bytes each leg
  grades; the app ledger's seven B +0.00% apps are the glue-main face of
  app-mode `-S` - the shipped `-lt2` binaries have no glue in the member
  and do get the main SHRINK, graded behaviorally by check_ports --pc --opt.)

Gate summary (all PC, real runs): check_kiln --pc 495; --opt-asm 17 apps +
199 goldens + 12 optcases; check_ports --pc 228/0 and --pc --opt 228/0;
check_edit --pc 14; check_libs --pc 12; san_kiln 1980 runs 0 hits (plain
and -O legs); soup --opt 500 cases seed 20261212, 0 hits 0 timeouts;
committed-cc double build of kiln.bin cmp-identical; editk.bin sha1
ea0d46ec3b587138358ff3c232d43a0a95c8251a unmoved.

## Task 5: the kbench harness (tests/kbench + tools/bench_kiln.py)

Five C/kiln twin pairs printing bench.py's contract (`check <digest>`,
`time <ms>`), built four ways plus a gcc -O0 native check reference:
linecount (wc shape), wordfreq (grep string wall, targets via argv),
hexfmt (byte -> hex digits, /16 and %16, no shifts), checksum (bounded
roll h = (h * 31 + b) % 1000003), argwalk (argv walk + strcmp + atoi,
argv fixture fixed in the harness). The matrix below is the real run,
qemu-arm/host_linux, best of 3 runs per build, fixtures staged into
root/tmp/kbench per run and cleaned after (build scratch: build/kbench).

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

Headline: on qemu the kiln plain build is 1.14x the cc plain time and
kiln -O is 0.82x it (kiln -O beats cc plain on these shapes); the honest
gap is kiln-O vs cc-O: 2.27x, cc has licm/peel moves the peephole mirror
does not. Size stays the bigger story: kiln -O text is 5.6x cc-O text
(23894 B vs 4268 B); -O itself trims 13.3% of kiln text and 27.9% of the
kiln plain time.

Fix round 1 moved argwalk's kiln columns: the -lt2 trigger used to be a
whole-file 'argz' substring, and argwalk.kiln's comment contains the word
"(arg, not argz)", so the first recorded matrix had linked libt2's unused
argz member into argwalk's kiln binaries (kiln 6046 -> 5262 B, kiln -O
5200 -> 4534 B). Dropping the dead member also reproducibly dropped the
qemu kiln -O argwalk times (~603-653 -> ~452-487 ms over 9 probe runs, a
link-layout effect under TCG); the other four twins source argz( for
real and moved neither bytes nor times. The table above is the fixed
harness, best of 3.

Measurement quality (honest, per build, 3 runs, /-separated):

```
argwalk   cc 672/594/649   cc-O 201/201/201  kiln 736/692/714  kiln-O 478/487/452
checksum  cc 663/660/668   cc-O 234/243/235  kiln 753/757/753  kiln-O 527/528/532
hexfmt    cc 541/531/533   cc-O 156/156/155  kiln 667/664/664  kiln-O 457/457/460
linecount cc 708/711/712   cc-O 321/322/323  kiln 792/793/792  kiln-O 517/516/514
wordfreq  cc 645/634/640   cc-O 219/218/218  kiln 690/653/671  kiln-O 612/612/634
```

qemu noise is real: the worst single spread here is argwalk cc
(672/594/649, 1.13x); an earlier run's cc-O checksum outlier hit 2.5x
(229 -> 569). Typical spread is under 10%. That is why the table
takes the best of 3 (--quick runs once, --verbose prints the runs; the
board leg always times once per build). The
board leg was NOT run (owner-gated): the slowest timed section is 792 ms
here, so even 10x slower silicon lands ~8 s per build, well under 30 s
per the plan's cap; PASSES were sized to half the 200-2000 ms qemu window
target accordingly.

Digest honesty: all five digests agree byte-for-byte across gcc -O0,
cc plain, cc -O, kiln plain and kiln -O on the first run - no wraparound
divergence to report. The dialect that makes that work: kiln has no
bitwise operators or shifts, so every twin keeps its arithmetic bounded
positive (% 1000003 guards, /16 and %16 instead of shifts) and the
fixture is pure ASCII, so C char signedness and int wrap never enter.
The gate bites: perturbing checksum.kiln's seed (5381 -> 5382) made
bench_kiln --pc refuse with `FAIL: checksum (kiln): check ['check
419427'], reference ['check 935344']` and exit 1, table refused; the twin
was restored byte-identical (sha256 verified).

Harness notes: the fixture is tests/kbench/fixtures/prose.txt (27538 B,
666 lines, deterministic via gen_prose.py, seed 20261212); the twins read
at most 32768 B and bench_kiln.py re-checks the size and ASCII purity
before any run. The file twins take the fixture path as argv[1] (argz
path door in kiln: -lt2 is linked exactly when the twin sources argz;
argwalk needs no archive). Native ref: gcc -O0 -include
tests/kbench/native.h (millis/open/read/close shims). No compiler source
touched; no committed root/bin binary touched. Gates after the change:
check_kiln --pc 495 cases; --opt-asm 17 apps + 199 goldens + 12
optcases; git status shows only the new files.

## Board close-out (2026-12-12, owner go-ahead): the four legs, all PASS

1. `check_toolchain.py --selfhost`: seven tools byte-IDENTICAL on the card;
   kiln2.bin 333727 B == the restated baseline (sha256 `fd3ad433...`, the
   final-review fix wave's dead-code removal). test4..test15 PASS. Needed
   ~590 KB of stale `/src` scratch removed first (the `*2.bin`/`test*` pair
   set the harness itself regenerates).
2. `check_ports.py --board`: `ok: 178 A/B case(s), 50 skipped, 1 card-path
   disclosure(s)`, rc 0. 6 flaky-serial legs recovered on the harness's
   built-in retry; zero FAILs. The 50 skips are the documented carve-out
   classes (spawn budget, host-only quirks, console stdin, no card clock).
3. `check_edit.py --board`: `ok: 16 case(s)` - keystroke parity on real
   hardware incl the board-only legs. The board needed WiFi for the telnet
   legs: a `reboot` auto-joined the sealed saved network (ip 192.168.1.150).
4. `bench_kiln.py --board` (the fixed harness, post-556b85e): digests equal
   across all five builds ON THE CARD, one timed run each:

```
workload      cc ms  cc-O ms  kiln ms  kiln-O ms   (bytes as the PC table: the same bins)
argwalk       15245     5682    16160     13585     2318  1192  5262  4534
checksum      26307    14835    28510     24010      764   430  4470  3942
hexfmt        16589     8194    18238     14990     1826  1016  6146  5354
linecount     20679    10852    21842     18033     1186   646  4982  4314
wordfreq      15980     6153    17253     13751     2058   984  6698  5750
total         94800    45716   102003     84369     8152  4268 27558 23894
kiln/cc 1.08x  kiln-O/cc-O 1.85x  kiln-O/cc 0.89x  (ms totals, board)
```

Reading: real silicon is KINDER to kiln -O than qemu said (1.85x vs 2.27x
behind cc -O; 0.89x vs 0.82x of cc plain), and the argwalk TCG effect stayed
a qemu artifact: the board's argwalk kiln -O gain is a plain 16% (16160 to
13585), exactly the close-out flag's prediction. One run each, so treat the
per-row ms as single samples; the totals are the report line.
