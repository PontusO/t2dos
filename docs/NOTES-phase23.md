# NOTES-phase23 - kiln phase 23: promote with emitter knowledge

## Goal

Make kiln's `-O` keep hot scalar locals in registers. The ruling on record
splits promote into two steps: 3a, a flag-gated reattribution of the
emitter's own park idioms (the `subw rA,r7,#N` address materializations the
emitter emits for scalar slots), then 3b, the phase-22 law port with the
side channel replacing law 1. Task 0 is the GATE 1 population probe run
BEFORE any compiler code: count, over the committed `kiln -O -S` text (which
pre-split IS the future `-Os` face), which scalar slots become promotable
once the park idioms are reattributed (the ELIGIBLE column) versus under the
strict phase-22 law (the STRICT column). No `src/` change; probe + verdict
only.

## GATE 1 VERDICT: PASS

    GATE 1: mean 3.036 >= 1.0 AND share 83.2% >= 30% -> PASS

Both thresholds clear with a large margin, on the literal (strict) reading
of the park law. The phase continues to Task 1 (the `-Os`/`-O` flag split).

## Command and determinism

    python3 tools/probe_promote23.py > /tmp/p23.txt && sort -k1 /tmp/p23.txt | md5sum

Run twice at head (kiln-23, `make` first): md5
`a02207d7679a8d5621964f0a0f09b831` both times, and the unsorted outputs are
byte-identical. The probe re-emits the corpus (`kiln -O -S`, deterministic)
into `build/probe23/` on every run; the full per-function table and the
per-function slot list (the cross-check input for Task 5) regenerate with
that one command.

## Corpus

`fingerprint_promote.py`'s emit convention for the app population: the 17
`src/kiln/apps/*.kiln` port apps plus the five kbench twins
`tests/kbench/*.kiln`, each emitted `kiln -O -S`. (`tests/ports/` turned out
to hold only the C ports' asm/cases/golden/optasm trees, no `.kiln` sources,
so the brief's "tests/ports app sources" reads onto `src/kiln/apps`.) The
emitted windows include the prelude functions an app keeps after `-O`
(print, append_int, put_int, ...); their frame layouts are parsed from
`src/kiln/prelude.kiln`, so 112/112 windows map to a source layout
(unknown-fn count: 0).

## Definitions used (both columns unless stated)

- Frame-cell layout mirrors emit.c `var_addr`: local k (every `let` AND every
  `region` KMark cell, parse.c:884) at `r7 - 4*(k+1)`, parameter p at
  `r7 + 8 + extra + 4*(nparams-1-p)`, `extra` 4 for `-> buf`/`-> struct`
  returns. All 112 windows mapped every observed slot (unmapped: 0, far: 0).
- Scalar means the declaration is a plain `let x = <expr>` (not
  `[byte; N]`/`[int; N]`, not `buf`, not a ` in region` binding, not
  `clone`) and the name never appears as `&name`/`&mut name` in the function
  (the source spell-check of the brief's "not `: B`/`: S`-passed": kiln
  spells the B/S-marked argument exactly as `&name`, and `&&` is not a
  borrow). Non-scalar cells (arrays, region bufs, KMark cells, borrow
  params) are vetoed out of both columns.
- ELIGIBLE (the new 3a-side law, on text): a slot's only address
  materializations are plain `ldr/str rV,[r7,#off]` accesses, or the idioms
  (i) `subw rA,r7,#N` then `ldr/str rV,[rA]`, (ii) the `mov rB,rA` handoff
  with no intervening write to A or B, or (iii) the park
  `subw rA,r7,#N ; push {rA} ; X ; pop {rB} ; ldr/str rV,[rB]` with X
  locally safe: every push inside X matched by a pop inside X, no bare
  `[sp`/`[sp,#N]` reference inside X, and no barrier line between the push
  and the pop. "Barrier" here is read literally as the build_lines K_BAR
  class (bl, blx including the `blx r8` syscall leg, bx, the epilogue pop).
  Any other use of a materialized address (pointer arithmetic, storing or
  pushing the address itself, an unclosed or unaccessed park) marks the slot
  strict-only.
- STRICT (the phase-22 ruling's column): the law-1 mirror from
  `tools/fingerprint_promote.py` - a slot dies on ANY subw/addw naming it,
  candidates are the plain-only slots. Cross-check: before vetoes the probe
  counts 188 such slots corpus-wide; `fingerprint_promote.py`'s own
  `weights()` mirror counts 188 candidates on the same emitted text. The
  mirror is exact, not approximate. The same scalar vetoes are then applied
  so the two columns are comparable (140 after vetoes).
- Selection column `sel`: law 5 weights (1 per access x8 per while-nest
  level, cc's cap), law 6b (first plain reference is a load), the calllive
  mirror (law 4), pool variant B, top 5, cc order. `sel` is informational
  for the gate (the gate counts eligible slots).
- Access share = (accesses on ELIGIBLE slots, park-idiom accesses included)
  / (plain `[r7,#off]` accesses corpus-wide). Since the numerator's idiom
  traffic never appeared as a plain line, a group's share can exceed 100%
  (kbench: 100.9%): the parks are net-new traffic the strict law simply
  loses.

## Corpus totals (the two-column table)

Per-function rows and the per-slot list: regenerate with the command above
(112 rows + 589 slot lines; classes: 200 eligible, 140 strict (plain-only,
eligible by construction), 99 escaped, 150 non-scalar cells).

    group apps   fns=92   sc=345  sl=113  el=260  pacc=1595  eacc=1251  mean 2.826 slots/fn, 78.4% of plain accesses
    group kbench fns=20   sc=94   sl=27   el=80   pacc=433   eacc=437   mean 4.000 slots/fn, 100.9% of plain accesses

    fns=112 bail=0 scalar_slots=439 strict=140 eligible=340 eligible*=367 pacc=2028 eacc=1688 eacc*=1811 iacc=369 sacc=445 sel=156 unmapped=0 far=0 parks_refused=149

    STRICT   column: mean 1.250 slots/fn, 21.9% of plain accesses
    ELIGIBLE column: mean 3.036 slots/fn, 83.2% of plain accesses
    SENSITIVITY (park across syscall leg): mean 3.277 slots/fn, 89.3%
    GATE 1: mean 3.036 >= 1.0 AND share 83.2% >= 30% -> PASS

The STRICT column is the phase-22 ruling's sensitivity on record: strict
alone would sit at 1.250 slots/fn and 21.9% of accesses - share already
under the 30% bar - which is exactly why the 3a reattribution step is the
phase's core rather than a refinement.

## Reading the numbers

- The park idioms are the emitter's own shape, not source noise: of the 340
  eligible slots, 369 accesses ride idioms, and 149 parks are refused by
  the literal park law: 122 because X crosses a call or syscall leg (the
  `let fd = open(...)`-style result parks - fd, rd, t0, ca, cb, written:
  the address is parked so the callee result can be stored through it
  afterwards) and 27 because X references `[sp` (parks around hand-built
  argument blocks).
- SENSITIVITY column (`el*`, `eacc*`): if the park law's "no barrier" is
  read as "no bl" (the syscall leg preserves r4-r11 and is not a call for
  calllive per the phase-22 law 3), 27 more slots and 123 more accesses
  become eligible (mean 3.277, 89.3%). The gate PASSES on both readings, so
  Task 3a can pick either law without touching the verdict; the strict
  literal reading is the probe's default and the one recorded for the gate.
- 99 scalar slots stay escaped under the literal park law (72 under the
  sensitivity reading): real address escapes like `&name` at a call plus
  the pointer-walking idioms the law must not touch, and 150 non-scalar
  cells (arrays, region bufs, region KMark cells, borrow params) are out
  by the source law.
- `sel=156` says the top-5 pool, law 6b and calllive thin the 340 eligible
  down to ~1.4 selected registers per function on average - enough for the
  promote leg to pay for its prologue, and the shape of what 3b should
  hand out.

## Flag split (Task 1): the `-Os`/`-O` axes

The axes landed with the speed set EMPTY, so both faces emit identically and
the existing `tests/kiln/golden-opt/` goldens now pin BOTH faces. What is in
place for Tasks 4/5 to hang promote and the reattribution off:

- `main.c` flag parse: `-O` sets `optO` and `optSpeed`; `-Os` sets `optO`
  only. `-O` wins when both appear (order-free: both set `optO`, only `-O`
  ever sets the speed bit; verified both orders emit the pinned bytes).
  `optSpeed` is a plain global (main.c) externed in `kiln.h`.
- `optk.c` flag-axes section: `in_speed_set(id)` (answers 0 for every id -
  the speed set is empty at the split) and the gate `rule_face(id)` reading
  `if (in_speed_set(id) && !optSpeed) return 0;`. Every `peep()` dispatch arm
  rides `rule_face(N)` with its kfire id (1 br, 2 push, 4 r1fr, 5 ite, 6
  astore, 7 ld, 8 tor9, 9 dce); the trim sweep asks ids 10/11 together since
  trim_fn answers SHRINK or DROP from inside. A speed-leaning rule joins by
  listing its id in `in_speed_set` and never otherwise; the `-Os` face then
  keeps answering these goldens forever.
- Harnesses: `check_kiln --opt-asm` compiles every app, goldened case and opt
  case with `kiln -O -S` AND `kiln -Os -S` and grades each face against the
  same golden/contract bytes (both faces: 17 apps, 199 goldens, 12 opt
  cases). `check_ports --pc --opt` stages and grades the WHOLE matrix once
  per face (16 port binaries per face, 456 = 2 x 228 case-legs, same plain
  goldens); both faces link the same `libt2o.a` (ruling: the archive is not
  this axis, no `libt2s`). `stage_opt_bins(cases, flag)` is the per-face
  builder and the grading loop is the extracted `grade_cases()` so every
  face runs the identical matrix.
- Freeze evidence: flag-off byte-frozen (`check_ref` identical 38 / different
  0; `make check`, `check_kiln --pc` 495, `check_edit --pc` 14,
  `check_ports --pc` 228/0, `check_libs` 12 all green); `editk.bin`
  227f09f8/37865 and plain `libt2.a` c90178bb/2874 unmoved; the committed cc
  builds `root/bin/kiln.bin` from the new sources (byte-identical to a
  standalone whole-corpus `src/compiler/cc` link). `build/ref/cc` refuses
  `src/kiln/optk.c` at its pre-existing line 216 on the UNCHANGED baseline
  too (ref predates kiln syntax; kiln's subset gate is the committed cc).

## Next

Task 2: the escape flags and the `@prom` side channel (strip verified first).

## Task 2: the esc flag - emit-site census (line numbers: src/kiln/emit.c at the Task 2 base)

Every site that materializes a named frame slot's address: the `var_addr`/
`var_base` call sites plus the four direct `r7, #%d` emitters (the helpers
compute the offsets; the direct sites carry no Sym). Classification rule
(brief, binding): INTERNAL sites leave `esc` alone; ESCAPING sites set
`esc = 1`; any site NOT in this table sets esc = 1 (nothing else may read a
scalar slot's address without marking it).

| Line | Site | Slot flows | Class |
|---|---|---|---|
| 183 | `var_addr` definition | the helper itself | NA |
| 196-198 | `var_base` definition (its inner `var_addr` call) | the helper itself | NA |
| 248 | `emit_dest_slot` direct `subw` | the hidden RETStruct/RETBuf destination word at `-4*(nlocals+1)`: no Sym, never a channel slot | NA |
| 279, 298 | `emit_src_addr` `var_base` | compound names only (Buf/struct source walks) | NA (compound: esc=1 via check's kind tag) |
| 339 | `emit_hdr_addr` `var_base` | compound only (field header walks) | NA (compound) |
| 409 | `emit_sret_bind` `var_addr(1, nd->sym)` | the let's KStruct/KBuf bind slot | ESCAPING: `esc = 1` at the site (compound anyway) |
| 643 | `emit_ret_buf` `var_base` | compound only (returned Buf's header) | NA (compound) |
| 669 | `emit_fields` `var_base` | compound only (struct-under-construction walk) | NA (compound) |
| 778 | `emit_alloc` `var_addr(1, nd->sym)` | the let's freshly-bound compound slot | ESCAPING: `esc = 1` at the site (compound anyway) |
| 811, 829 | `emit_fstore`/`emit_pstore_words` `var_base` | compound only (field-store base walks) | NA (compound) |
| 890 | `emit_pstore` `var_base` | compound only | NA (compound) |
| 935, 948, 960 | `emit_ixstore` `var_base` | compound only (index-store base walks) | NA (compound) |
| 977, 1020 | `emit_push` `var_base` | compound only (the Buf's block/cap words) | NA (compound) |
| 1033, 1078 | `emit_clear` `var_base` | compound only | NA (compound) |
| 1206, 1216 | `emit_clone` `var_base` | compound only (source header + block) | NA (compound) |
| 1253 | `emit_assign` split-value `var_addr(1, nd->sym)` | the split target's KBuf/KBufOwn slot | ESCAPING: `esc = 1` at the site (compound anyway) |
| 1278-1282 | `emit_assign` store park (`var_addr(0)` ; `push {r0}` ; value ; `pop {r1}` ; `str`) | any name incl. scalars; the address sits on the stack and nothing aliases it | INTERNAL (no esc, brief-pinned) |
| 1359 | `emit_eaddr` `var_base` | compound only (element address walks) | NA (compound) |
| 1380, 1493, 1509 | `emit_expr` `var_base(_, ebs)` | the builtin's escape-Buf scratch: compound | NA (compound) |
| 1400 | `emit_expr` NBorrow arm `var_base(0, e->sym)` | the borrow's root slot: arrays/structs/Bufs only (check: "borrow wants an array or a struct") | NA (compound; check also tags every `NBorrow` root esc=1) |
| 1439, 1471 | `emit_expr` `var_base` | compound only (place/lend walks) | NA (compound) |
| 1529 | `emit_expr` NVar read pair (`var_addr(0)` ; `ldr r0, [r0]`) | any name incl. scalars; the address dies at the load | INTERNAL (no esc, brief-pinned) |
| 1598 | `emit_args` `var_base` | a live Buf name lending its bytes | NA (compound) |
| 1717, 1731 | `emit_exec` `var_base` | S-marked live Buf names (exec table strings) | NA (compound; check also tags every B/S/M-marked name esc=1) |
| 1814, 1852 | `emit_arg` `var_base` | compound only (the Buf's block/cap words) | NA (compound) |
| 1963 | `emit_reserve` `var_base` | compound only | NA (compound) |
| 2298 | `emit_len_check` `var_base` | compound only (the Buf's len word) | NA (compound) |
| 2372 | `emit_unwind` direct `subw` (mark read) | the region's KMark cell via `regst[to]` (no Sym at this site) | ESCAPING: the cell is tagged at its `emit_region` open (2385), which always runs first on every emit path |
| 2385 | `emit_region` direct `subw` (mark park store) | the region's KMark cell (`nd->sym`) | ESCAPING: `esc = 1` at the site (KMark is not KScalar: check's kind tag is the belt) |
| 2585-2587 | `emit_fn` prologue dest park (direct `addw #8` / `subw nlocals+1`) | the hidden destination word, no Sym; the forward/return shapes find it there | NA: no slot line is ever emitted for it, so the channel's refuse-by-default covers it (the brief's esc=1, spelled as absence) |

Read of the table: no site that a SCALAR slot can flow through leaks its
address. The two scalar-capable sites (the store park, the NVar read pair)
are INTERNAL; every address-shaped consumer (B/S/M contract names, `&name`,
field/index/clone/lend walks, the borrow arms) is compound-typed by language
law and gets `esc = 1` from check's compound-kind tag. The emitter-side
`esc = 1` assignments (409, 778, 1253, 2385) are the brief's explicit
ESCAPING set: soundness belts, each on a slot the kind tag already refused.

## Task 2: the `@prom` channel grammar (emit and strip MUST agree byte-for-byte)

    @prom <off> <p|l>\n

  - One line per SCALAR slot (`kind == KScalar`, not `isstatic`) of the
    function whose `NAME:` label the line follows, with `esc == 0`. A slot
    with no line means esc=1: refuse-by-default on the strip side.
  - Position: immediately after the function's `NAME:` label line (the
    capture splices at the label's end); speed face only (`optSpeed`, i.e.
    `kiln -O`; `-Os` and plain emit no channel at all).
  - `<off>`: the signed r7 frame offset exactly as optk's `froff()` reads it
    from the TEXT, spelled in decimal without `+`:
      local at slot off o:   -(4*(o+1))            text: `subw rD, r7, #<4*(o+1)>`
      param at slot off o:   8 + e + 4*(np-1-o)    text: `addw rD, r7, #<...>`
    with `np = sym_count(params)` and `e = 4` when the fn returns Point or
    buf (the hidden destination word right above saved r7), else 0 - the
    same expression as emit.c's `var_addr`.
  - `<p|l>`: `p` for a parameter, `l` for a local.
  - optk's `build_lines` recognizes lines starting with the six bytes
    `@prom `, parses `off` (optional leading `-`, then digits) and the
    letter, records `{off, isparam}` into the flat per-window `PromFlag`
    table (`proms`/`promwin`, window id from the builder's `wid`), and
    DROPS the line: it never enters the line arrays, so it never reaches
    `opt_pass`'s answer, the assembler, or any `-S` text on any face. A
    malformed `@`-line is not dropped (it lands L_UNK, loud and inert, and
    the no-leak fixture fails it).
  - Trace: with `KOPT_TRACE=1` in the environment (PC build; the board has
    no env), the speed face prints per function close, to STDERR only, one
    line per parameter and local: `prom <name> off=<n> <p|l> esc=<0|1>`
    with `<n>` the same signed frame offset as the channel.

## Task 3a: idiom reattribution (reattr, speed face, rule id 13)

What: `reattr_pass()` (src/kiln/optk.c, after `peep()` converges, gated
`rule_face(13)` so ONLY -O runs it) folds address-materialization idioms of
`@prom`-flagged slots to plain `ldr/str rV, [r7, #off]`. Shapes:
  (i)   `subw/addw rX, r7, #N` ; access `mn rV, [rX]` ...
  (ii)  handoff: the anchor, an adjacent `mov rB, rX`, accesses via rB
  (iii) park: anchor ; `push {rX}` ; X ; `pop {rB}` ; accesses via rB
The law (all shapes): anchor off must be ATTESTED - `prom_flag(win, off)`
answers 1 (no flag: refuse RS_NOFLAG: compound/region/static slots have no
scalar flag, so their base idioms are structurally refused; a scalar with
esc = 1 cannot exist - the checker refuses `&name` for scalars). Every folded
access must pass `offok(off, sz)`. The chain from the line establishing B
records exact `mn rV, [rB]` accesses and refuses the WHOLE group (never
partial) if any line reads B outside the recorded accesses (RS_POISON: such
a read still wants the address the fold deletes); it ends clean (accepted)
where a line ONLY writes B (a later [rB] belongs to that new value), or stops
at a barrier (label, branch, call clobbering r0-r3, epilogue pop, bx, it) and
is then accepted only with `dead(B, stop)` - peep_astore's own tail law. A
branch a peep rewrite DEMOTED to L_INS (`pset` keeps its `b<cc>.w kL<n>` text
and its llab target) is barrier-like too, never an instruction: a label walls
a value's entries, not its exits, so the taken edge must be audited. The
chain crosses such a line only when `dead(B)` holds AT the branch AND at its
landing (the line after the target label); an undecodable target or a taken
path that reads B refuses the whole chain (RS_BRA), a live fall-through stops
it there under the same tail law. reattr_x collects demoted branches inside X
and audits them against the closing pop's target (both edges, `dead`) before
accepting the park. A
clean-write end is disqualified inside an it/ite block (`in_it`): `moveq r1,
#0` leaves r1 the address on the other path (dead() has the same ite law).
Park's X: instructions and `bl` only; NO line mentioning sp (a syscall's
`mov r2, sp`/`mov sp, r4` frame, an arg push's `add sp, #4`: the parked word
lives at those addresses - RS_XSP); no label/branch/epilogue/blx/bx (RS_XBAR:
a `||` short-circuit fences X); inner pushes/pops balanced by word count, a
single-register pop at depth 0 closes the park (any other closer: RS_XPOP);
`dead(X)` from after the push (peep_astore's law spelled for any register)
and from after the mov in (ii). Fires print `KOPTFIRE 13 <line>`, refusals
`KOPTSKIP <why> <line>` on the KOPT_TRACE face (codes RS_* in optk.c).

Why it survives the 12-case golden freeze: peep_astore refuses a park whose X
contains ANY L_BAR line - every `bl` is one - so the call-crossing parks are
exactly what peep leaves; the surviving label-tailed parks (the 12 goldens)
answer ENDDEAD under the same dead() wall both rules share. Nothing reattr
folds moved an -Os byte (the rule is gated off there) and no -O golden moved
except the 20 attributed folds below.

Corpus census (KOPT_TRACE build, `kiln -O -S` over 17 apps + 16 optcases +
199 goldened cases, one sweep each; recount AFTER the review-fix law):
  folds (FIRE 13) 19   NOFLAG 1913   OFF 198   XBAR 31   XSP 164
  POISON 198   ENDDEAD 803   BRA 2   (XUNK/XPOP/DEAD/NOACC/SPACE: 0)
ENDDEAD dominates (the label wall peep_astore also honors); NOFLAG is the
compound/region base pairs (every var_base/array anchor); OFF and POISON are
almost all bigframe (frame slots past -252 do not encode; its loops use r1
as scratch); XSP is syscall frames and arg-cleanup `add sp`; XBAR the
short-circuit parks. Shape (i) fires ZERO times: peep_ld/peep_r1fr already
eat the r0/r1 spellings and the rX>=2 bases are compounds (NOFLAG). Shape
(ii) also fires ZERO times under the review-fix law: its only old instance
(wck.kiln, `subw r0, r7, #72; mov r1, r0; str r0, [r1]` in a loop body)
crossed the demoted `bne.w kL74` loop edge transparently to reach the next
handoff's `mov r1, r0` as its clean end - a cross-rule window peep's own era
could not re-audit (peep_astore had refused the park while the ite block
after it was still an L_BR wall; peep_ite later rewrote that block into an
inert L_INS line). That crossing is exactly the Critical-1 shape: the taken
edge can skip the clean end, and the loop top reads [r1] each iteration, so
`dead(r1)` fails at the landing and the chain refuses (KOPTSKIP 12). The
second BRA refusal (writek, chain anchor 480 crossing a demoted edge at 485)
answers the same verdict the old walk reached as ENDDEAD - no fold was lost
there, its bytes are unmoved. The park shape (iii) accounts for all 19 folds.

Pins and the face split: 19 folds moved exactly four -O pins - edit 12,
bigframe 1, constok 1, retreg 1 (+ parkrmw 3, parkrefuse 1 fixtures)
- every diff line mechanically reviewed: ONLY deletions of `subw/push/pop/
mov` anchor lines and `str r0, [rB]` -> `str r0, [r7, #off]` rewrites. -Os
stayed byte-frozen; the four split sources carry the new NAME.os.s sibling
pins (check_kiln --bless-optasm writes/removes them; each equals the old
golden bytes exactly). The review fix dropped the wck fold delta: its -O pin
reverted to the pre-fold bytes (== its old golden, byte-identical to the
removed sibling) and wck rejoined faces. parkhand.kiln pins the handoff
REFUSAL arm (both
chains stop at the block-exit label alive, KOPTSKIP 9; its faces agree, so
one golden pins both). parkrmw/parkrefuse pin the fold + all three refusal
arms; the same binaries answer identically under qemu (parkrmw `46`/`46`,
parkrefuse `A1 2`, parkhand exit 20).

## Task 4: the cc-law promote port (promote_pass, rule 14, speed face)

promote_pass() rides the speed set as rule id 14, gated rule_face(14):
peep -> reattr -> promote -> trim, cc's promote-before-trimframe order.
The laws are a verbatim port of tools/fingerprint_promote.py (itself the
mirror of src/compiler/regs.c r7ref/weights/calllive/promote/reglist): the
per-window pm_weights walk (branch-back loop depths x8, law-1 kills, law-6b,
calllive), the top-5 selection over the pool {r4,r5,r6,r10,r11} (a parameter
costs one for its entry load), and pm_apply's rewrites: plain reads ->
`mov rD, rP`, plain writes -> `mov rP, rD`, every other above-r7 literal
shifted by sh = 4*channels, the grown `push {r7, lr}` / `pop {r7, pc}` in
cc's reglist order, and one `ldr rP, [r7, #off+sh]` per promoted parameter
after the frame trio (cc's hold area; the window declines without the
`mov r7, sp` anchor, cc's phold rule). The single-digit value-register
quirk (`t[5]`) is cc's own and was ported verbatim: the emitter only ever
reads/writes frame slots through r0-r3, so it cannot bite.

Ordering laws that the port added (the probe reads pristine .s, the pass
does not): (1) deleted lines compact away before any analysis, so a deleted
anchor cannot kill the slot whose idiom reattr just folded; (2) every
window's own-writes set and the bl-closure fixpoint run over pristine text
before ANY window rewrites; (3) the pass materializes its answer in one
splice (writing the new arrays, not the old ones - the first version wrote
the old arrays and the heap paid for it).

Probe fixes that had to land first: (a) reads_set kills slot mentions by
POSITION like the C scanner, not by text (the corpus case the probe's text
kill missed turned out absent - the fix is still the right law); (b) the
totals line carries plain_all=2040 inv=0 (the invariant the totals claimed
must be printed, not asserted silently); (c) the P_RE mov-only pin plus the
emit.c census comment. Post-fix baseline: fns=112 bail=0 scalar_slots=439
strict=148 eligible=348 (task 0 pre-fix: 340/3.036; post-fix 348/3.107,
share 84.4%) sel=159 unmapped=0 far=0 parks_refused=137 inv=0 GATE 1 PASS.

Cross-check (tools/tmp_xcheck.py, scratch for the round): the C pass's own
KOPTSEL picks over the whole corpus stay WITHIN the probe's eligible set -
c_selected=82, probe_eligible=348, out_of_eligible=0 over fns=112. The
divergences all run the other way and every class is understood: the probe
maps slots from SOURCE names (parse_kiln) and calls some `nonscalar` or
`esc` that the emitter's own @prom channel flags as scalar esc=0 and
legitimately flags (the channel is authoritative at compile time - the
probe is a floor, not a ceiling); law-1 slot kills (an unfolded park/handoff
anchor at a flagged slot's exact offset kills the SLOT, cc's slotw[n]=-1,
while a kind-2 unknown r7 use bails the WINDOW - the two-face reading is
cc's and the port keeps it); the cap-5 weight race (the probe counts
eligible, not selected); calllive (a slot dead at every call it spans gets
no register - a pure-read loop parameter whose first load precedes every
call is NOT live by cc's cl_reach, loop-carried liveness included); and the
syscall r4-bracket exception. Per-function register census: 49 of the 112
windows carry channels, 82 slots total (census table regenerated with the
cross-check).

The reglist quirk (r7 printed after the first three channel registers) was
verified SIZE-SAFE before porting: push and pop place words by register
NUMBER and the two lists are symmetric, so the pairing and the sh follow
from the grown word count alone.

The bug class the first build taught: in kiln's line model the epilogue
`pop {r7, pc}` is an L_BAR barrier line, so isins() never sees it - a grown
push with an ungrown pop returns into garbage (digits/rec -O members crashed
every app that linked them, both -O and -Os port legs, because the ARCHIVE
was poisoned while the per-TU bytes looked fine). pm_apply grows it with
pm_isbody instead; the fixture headers say "the pop must pair or nothing
returns at all". Corollary law for debug sessions: when a -O binary dies
but the -S text looks sane, rebuild build/lib/libt2o.a before believing
anything - a stale archive reproduces as "both faces die".

Fixtures (tests/kiln/optcases, all `## opt: bless`, graded under qemu on
plain, -O and -Os with identical answers): promsimple (base receipts:
grown push/pop pair, entry load, promoted read+write - and a law-1-killed
slot keeping its frame cell in the same window); promselect (8 hot slots,
cap 5: `push {r4, r5, r6, r7, r10, r11, lr}` - the quirk order pinned;
exit 54); promparam (the hidden `-> buf` destination read shifts #8 ->
#12 with the grown word count, constraint 8 never special-cases it);
promcall (extern digits() from libt2.a: the bl is unresolved IN the TU and
the resolved link still grades - r5/r6 refused, channels r4 and r10; the
`push {r4, r10, r7, lr}` fingerprint is the shape pin; exit 9); prom6b
(the load-first exemption as a contract: three pure-read parameters
promoted with entry loads and zero channel writes; exit 42 - and the LOCAL
arm of 6b is vacuous by construction: the emitter stores every local at its
cell before any body line can read it, `let x;` without an initializer is
a parse error, so the parameter exemption IS the whole law in practice).
check_kiln's link legs grew `extern_libs()`: a case that declares
`extern fn` links libt2.a, text legs never see the flag.

Pins: 132 of 216 -O pins moved, every line mechanically attributed
(0 residuals; the attributor pairs over the whole moved set because
SequenceMatcher walks the entry-load inserts as delete-here-insert-there):
grown push 170, grown pop 170, entry loads 147, promoted reads 599,
promoted writes 192, literal shifts +4..+108 = 1034 (790 of them +8),
trim-decline trio restorations 151, declined frame drops 8, hunk alignment
63. The -Os face stayed byte-frozen in the real sense: every new NAME.os.s
sibling pin (136 of them) cmp-identical to the case's HEAD golden - 136/136
plus the 5 new fixtures have no HEAD bytes by construction. Plain goldens
untouched; root/bin/editk.bin 227f09f8 37865 B and plain build/lib/libt2.a
c90178bb 2874 B unmoved; app .s ledger plain -> -O now 616585 -> 555348
(-9.9%, promote costs entry loads and pays back frame traffic and the
returns of the trim it declines).

Freeze for the round: make rc 0 (committed cc builds kiln.bin from the new
optk.c - the subset held: no getenv/strstr in the shipping pass, the
bisect-hack ban hook that used them is gone), make check rc 0, check_ref
38 identical / 0 different, check_kiln --pc 495, --opt-asm 17 apps + 199
goldens + 21 opt cases, check_edit --pc 14, check_libs 12, check_ports
--pc 228/0 and --pc --opt 456/0 with zero signal deaths.

## Task 5: trim recognition of the promoted frame, harvest peep pass

Trim recognition (recognition only, no new trim behavior). promote runs
before the trim (cc's order), so trim_fn now recognizes what promote grew:
  - the anchor accepts the exact `push {r7, lr}` (unchanged) or a grown
    list whose extras are exactly promote's pool channels (r4/r5/r6/r10/
    r11, lr printed last, r7 present, no doubles): trim_grown parses it
    into trim_push_mask and returns the channel count;
  - up to one entry load per channel, `\tldr\trP, [r7, #N]` with P one of
    THIS anchor's channels and N >= 8 + sh, is skipped after the trio
    before the first body line and the park guard are read (cc's hold
    area);
  - park_at takes the head offset 8 + sh: pm_apply shifted the park's
    addw/ldr head with every other above-r7 literal.
SHRINK and DROP answers are unchanged; a grown window now trims exactly
like its ungrown self. bufpark stays a park decline: the park SCAN keeps
its HEAD strictness (a relaxed scan made park fire where it declined, a
behavior change; reverted).

Parsing lesson: pnum requires digits at the line end, so `... #8]` lines
never match it; prnum parses `<digits>]` for the bracketed forms. A park
scan silently mis-parsing through the entry loads cost bufpark's park
decline until a shape-pin FAIL caught it. Same family: kiln line texts
carry the leading tab, so mov register operands start at text index 5;
an off-by-one there gave peep_tohi zero firings until fixed.

Harvest peep pass: peep_hsrc (rule id 15) and peep_tohi (rule id 16)
ported from licm.c as harvest arms that run in the final peep() after
trim_frames. They are stricter than the C originals: the source register
must be a channel of the window's OWN grown push (per-window hp_mask
table rebuilt by hp_channels() each peep() call), never bare pool
membership, which protects the emitter's syscall-bracket r4. Both ids
are in in_speed_set, so -Os never fires them; they cannot fire in the
first peep (no grown lists exist before promote), so first-pass bytes
are structurally unchanged.
Firings census over the corpus (KOPT_TRACE build): hsrc 552, tohi 210,
both > 0 so both arms stay dispatched. Phase 22's probe had predicted
417 + 71; the harvest pass fires where the probe counted frame
movs plus what promote newly created.

Pins: FOLD_SHAPES moved where the harvest legitimately folded shapes:
prom6b lost 'promoted read', promsimple and promselect lost 'promoted
write'; two harvest-fold detectors were added to check_kiln.py. Pin-delta
audit over all changed pins, 0 residuals: trim SHRINK 160 + DROP 9 (169
trios = 338 movw/movt + 169 sub.w deleted, exact), harvest mov deletions
752, register re-spells 731. The -Os face stayed byte-frozen: zero -Os
sibling pins moved; only the new promtrim pins are new files. Ledger
-O face 555348 -> 551676 (whole phase: 616585 -> 551676, -10.5%).

Fixture tests/kiln/optcases/promtrim.kiln (RED first, 2 shape-pin FAILs
pre-fix): leaf is a grown frame with a SHRINK target, thr a frame-0 grown
window with a DROP target; plain, -O and -Os all qemu-grade "46".

Push/pop pairing re-verified across every golden and golden-opt pin:
142 grown push/pop pairs and 1703 plain pairs, 0 mismatches (two scan
artifacts fixed on the way: a tab, not a space, precedes the register
brace, and inner kL labels must not close a window).

Freeze for the round: make rc 0 with the committed cc rebuilding
root/bin/kiln.bin from the new optk.c, make check rc 0, check_ref 38
identical / 0 different, check_kiln --pc 495, --opt-asm 17 apps + 199
goldens + 22 opt cases, check_edit --pc 14, check_libs 12, check_ports
--pc 228/0 and --pc --opt 456/0 with zero signal deaths; root/bin/
editk.bin 227f09f8 37865 B and plain build/lib/libt2.a c90178bb 2874 B
unmoved.
