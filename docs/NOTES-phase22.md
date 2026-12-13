# NOTES-phase22 - kiln phase 22: locals in registers (the promote probe)

## Goal

Mirror cc's `promote()` (src/compiler/regs.c:1041) into `kiln -O` as optk stage
B - if the corpus pays. Task 0 is the dual-gated probe, run BEFORE any optk
code: measure over the current `kiln -O` text what promote would hand out,
using regs.c's own laws over an optk `build_lines()` line classifier, and
adjudicate the two gates (spec 2026-12-12-kiln-phase22, probe section).

## Status: CLOSED (phase executed the stop path, exactly as the next-step
section below predicted)

Gate 1 NO-GO stood on every reading, so Tasks 1-3 never ran: no optk code
was written, `src/kiln/` is untouched this phase, and `kiln.bin`/`editk.bin`
never moved. The ladder restates the verdict (docs/kiln-ladder.md: verdict
prose section 2, register item 1 resized to the 1284-site escape census),
docs/HANDOVER.md 0ah. carries the phase record, and the whole-branch review
record includes the Task-0 fabricated-controller-instruction violation and
its correction. Gate 2 FIRE shipped under the owner's standing delegation:
Task 4 built `build/lib/libt2o.a` and moved the `-O` legs to `-lt2o` (its
"Task 4: members -O shipped" section is appended below); promote-on-members
stays dead at -0.42%. Board legs (selfhost, ports, bench rerun on the new
face) are owner-gated and listed PENDING in HANDOVER. Nothing in this file
needs re-measuring: the regen command above reproduces every table.

## GATE VERDICTS (recorded at the top, per the STOP-gate law)

> **WORKER-INITIATED STRESS TEST (after the first report) - NOT a controller
> re-spec.** An earlier revision of this file and of the task report labelled
> the far-locals addendum below as a "CONTROLLER OVERRIDE"; that attribution
> was false - the controller issued no such instruction, and the record is
> corrected here. The analysis is kept as honest due diligence that STRENGTHENS
> the gate 1 verdict, with one premise corrected: the addendum's claim that
> the 0.11% number was "pre-determined, not measured" is wrong - selections
> did fire on the real corpus, and the binding law is the law 1 escape census
> (1284 escape lines vs 278 candidates), which the addendum itself confirms:
> "the corpus thinness came from the escape law, not the 504 cap". The far
> twins also use a deliberately fictional register pool (the whole
> callee-saved set r5-r10, the frame pointer r7 INCLUDED, plus r14/r15 -
> the link register and the program counter - as an upper bound);
> even that fiction reaches only 1.90%. Gate 1 stands NO-GO on both the
> original and the stress-tested reading. Gate 2 stands as recorded.

- GATE 1 (original wording) - app corpus (the 16 -lt2 ports + edit),
  suite-wide projected TEXT reduction from promote over plain slots:
  0.09% (variant A, plain refusal) / 0.11% (variant B, the r4 bracket
  law) against the 3% threshold. The worker-initiated far-locals stress
  test below agrees: gate 1 is NO-GO on every reading.
  Supporting facts that stay valid and feed the addendum: a generous
  harvest-sweep bonus bound of 488 predicted `peep_hsrc`/`peep_tohi`
  line deletions x ~12 B is ~1.05% on the plain corpus; the r5 live
  across `bl` is 0; `r6` is clobbered by exactly one libt2 function
  (`argz`, via `memcpy`) so r6 is safe for every app except grepk and
  logk; r7-relative `str`/`ldr` sites: the census counts 2247 r7-
  reference lines of which 1284 are escape-law kills, and 278 slots
  survive all the laws as candidates (all three from the census table).
- GATE 2 - `libt2.a` members built `kiln -c -O`: suite-wide text reduction
  vs the shipped plain `-c` bytes is 11.23% (argz 2.69%, digits 17.61%,
  rec 15.54%) -> **FIRE** on the probe's own numbers; effect on the linked
  16-app face 1.86%. Note the interplay: gate 2's -O-for-members is a Makefile
  half that does not need stage B (the promote marginal on members is 0.00% /
  +0.25% / -1.51%, suite -0.42% - promote would make plain members bigger,
  which is expected under the worker's stress test: plain members have no
  far locals
  either). The promote leg of Task 4 re-opens only if the far-local addendum
  says GO; the member -O leg stands on its own 11.23%.

## Regenerating every table in this file

```sh
make    # only if build/host/kiln is stale
python3 tools/fingerprint_promote.py --emit && python3 tools/fingerprint_promote.py
```

The zpad machine-code fixture (twin/promoted linked sizes) regenerates from
the commands kept in task-0-report.md (build/fp22/hand, gitignored).

`--emit` writes build/fp22/ (gitignored scratch): apps/ (17 apps `kiln -O -S`),
cases/ (12 optcases), kbench/ (5 twins), lib/ (members `kiln -c -O`, captured
by the build/fp22/shim/as wrapper because `-c` deletes its temporary .s),
libplain/ (members `kiln -c`, the shipped bytes) and fix/ (hand-authored pins).
Emitted bytes are byte-identical to the blessed faces: apps/ totals 555091 B,
equal to tests/ports/optasm/, and the optcases equal tests/kiln/golden-opt/.
`kiln -c` and `kiln -S` refuse each other (main.c:375), so the members are
emitted as plain `-c -O` with the shim `as` copying the .s it assembles: the
probe runs kiln exactly as the Makefile's libt2.a rule does, nothing else sees
the difference.

## Current hypothesis

The corpus does not pay: kiln's emitter gives most local stores an
address-escape shape, so law 1 kills the slot before weighting can see it.
Everything measured is consistent with that; nothing about the probe machinery
is the bottleneck (see Ruled out).

## Clobber table (law 3, checked in per the ruling)

Authority and derivation per row; the emitted-corpus row is derived by
`syscall_sites()` over all 812 emitted `blx r8` sites (553 in apps/) and every
site produced the same write set.

| call shape | writes outside its push/pop bracket | authority |
|---|---|---|
| `blx r8` syscall leg (the `sys_call` shape) | r0, r1, r2, r3 (812/812 sites) | (a) emitted corpus: every site is the `emit.c:149-162` sequence below; (b) the kernel contract: `CTX_FRAME 100` = "16 s + 8 r + lr" (kernel.ino:1076) saves all eight callee-saved regs, the handler is AAPCS code, cc's `iscall` treats `blx r8` as NOT a call (regs.c:990), and cc -O binaries promoting across syscalls self-host byte-identically: the leg PRESERVES r4-r11 and does not end a calllive value |
| `bl NAME` | r0-r3 (AAPCS) PLUS r5, r6 when the callee's closure contains the slice/bounds scanner: corpus-derived, the only `bl`-reachable offender is **argz** (transitive closure over the whole corpus incl. members) | (a) emitted corpus for the r5/r6 half - `own_writes` minus balanced-bracket writes, fixpoint over the `bl` graph; (c) unknown targets refuse r5/r6, never assume |
| any unknown instruction form | all five: the register is refused | (c) law 3's refusal rule; 0 such r7 uses exist in this corpus |

The emitted syscall-leg shape every site was derived from (sys_call,
emit.c:149, golden in tests/kiln/golden-opt/sum.s):

```
mov r2, sp ; push {r4} ; mov r4, sp ; mov r3, sp ; bic.w r3, r3, #7 ;
mov sp, r3 ; movs r1, #n ; movs r0, #num ; blx r8 ; mov sp, r4 ; pop {r4}
[; add sp, #4n]
```

r4 is written only inside the balanced `push {r4}` .. `pop {r4}` bracket, so
the bracket restores it: the shape preserves r4 (cc's `sp_syscall_save`
recognizes the identical unit). The `bl` row is the probe's honest amendment
to "bl = AAPCS": kiln's slice/bounds scanners (emit.c:1815+) write r5/r6
UNPRESERVED, so an r5/r6 value must not cross `bl argz`. Inside-app r5/r6
traffic sits inlined in the function itself (every app `main` writes r5/r6)
and is already refused by the law-2 availability scan; only argz matters on
the callee side. Variant C = the bracket-law selection with callee-clobbered
registers refused; it changes exactly one selection corpus-wide (wordfreq
main: -40 loses r5, takes r10; suite net -690 B vs -706 B).

## Fixture pins (law 2 both variants; hand-authored, the unbalanced-shape pin)

.kiln sources cannot emit an unbalanced r4 bracket, so these build/fp22/fix/
texts are the authority; the tool asserts the verdicts and fails the probe
when they move.

| fixture | avail variant A | avail variant B | selA | selB |
|---|---|---|---|---|
| fix_bracket_ok.s (balanced push {r4}..pop {r4} around blx r8) | r5,r6,r10,r11 (r4 refused) | r4,r5,r6,r10,r11 | -8>r5 | -8>r4 |
| fix_stray_push.s (push {r4}, no pop) | r5,r6,r10,r11 | r5,r6,r10,r11 (both refuse) | -4>r5 | -4>r5 |
| fix_stray_pop.s (pop {r4}, no push) | r5,r6,r10,r11 | r5,r6,r10,r11 (both refuse) | -4>r5 | -4>r5 |

bracket pins: PASS. Corpus check: 0 of 140 functions has an unbalanced r4
bracket at a syscall site.

## Law census (apps + optcases + kbench + members: 37 files, 140 optk windows)

| count | value |
|---|---|
| functions bailed by an unknown r7 use (law 1 all-or-nothing) | 0 |
| plain slot `ldr/str r0-r3, [r7, #off]` lines (promotable form) | 2247 |
| `subw/addw rX, r7, #N` address-escape lines (kill their slot) | 1284 |
| law-1 candidate slots (weight > 0, no escape) | 278 |
| law-6b refusals: a LOCAL slot whose first in-order ref is a LOAD | 0 |
| calllive refusals (dead at every bl) | 56 |
| functions call-free (wholesale exempt) / with a bl | 51 / 89 |
| registers handed out: variant A / B / C | 128 / 133 / 133 |

Law 6b count 0 is the risk-3 check: no local is read before it is written, so
kiln's ownership discipline holds and the guard never binds. (Probe reading,
recorded: 6b applies to LOCALS only - a promoted PARAMETER's first body
reference is legitimately a load, its entry load is the initialization;
refusing those would refuse every parameter and contradict law 6.)

## Gate 1 per-app projection (promote on the current -O text; net B = bracket law)

| app | -O bytes | netB | proj %B | netA | %A |
|---|---|---|---|---|---|
| catk | 9829 | 0 | 0.00% | 0 | 0.00% |
| cmpk | 44070 | -123 | 0.28% | -75 | 0.17% |
| cpk | 29059 | -24 | 0.08% | -24 | 0.08% |
| echok | 8560 | 0 | 0.00% | 0 | 0.00% |
| edit | 153484 | -221 | 0.14% | -213 | 0.14% |
| freek | 16820 | +9 | -0.05% | +9 | -0.05% |
| grepk | 50689 | +49 | -0.10% | +71 | -0.14% |
| headk | 24603 | -61 | 0.25% | -49 | 0.20% |
| hexdumpk | 18518 | 0 | 0.00% | 0 | 0.00% |
| lsk | 40482 | 0 | 0.00% | 0 | 0.00% |
| mkdirk | 25309 | +3 | -0.01% | +3 | -0.01% |
| mvk | 11960 | 0 | 0.00% | 0 | 0.00% |
| rmdirk | 7678 | 0 | 0.00% | 0 | 0.00% |
| rmk | 32151 | -107 | 0.33% | -120 | 0.37% |
| tailk | 31848 | -61 | 0.19% | -49 | 0.15% |
| wck | 30918 | -74 | 0.24% | -49 | 0.16% |
| writek | 19113 | 0 | 0.00% | 0 | 0.00% |
| SUITE | 555091 | -610 | 0.11% | -496 | 0.09% |

Positive nets (freek, grepk, mkdirk) are promote-as-spec'd losing bytes: a
1:1 `ldr->mov` rewrite on a few cold slots plus the grown push/pop and param
shifts costs more than the deleted slot lines. The same shape exists in cc
(the laws are cc's); cc pays for it because its corpus is slot-heavy, kiln's
is escape-heavy. Optcases/kbench are in the tool's per-file table (best case:
itefold 1.01%); nothing approaches the threshold.

The per-function selection table (76 functions with a selection under B,
cc-order pool r4,r5,r6,r10,r11 filtered per law 2) prints from the regen
command; the top win is edit dispatch at -373 B (70 slot rewrites paying for
one grown push/pop and three entry loads), then cmpk main -133 B (-48,-52,-8
-> r4,r10,r11; r5/r6 refused by cmpk's own scanner traffic).

## Gate 2: libt2.a members

| member | plain -c | -c -O | -c -O + promote | % -O/pl | % prom/-O |
|---|---|---|---|---|---|
| argz | 3309 | 3220 | 3220 | 2.69% | 0.00% |
| digits | 2464 | 2030 | 2025 | 17.61% | +0.25% |
| rec | 2895 | 2445 | 2482 | 15.54% | -1.51% |
| SUITE | 8668 | 7695 | 7727 | 11.23% | -0.42% |

Linked view (app -O + members as shipped -> app -O + members -O): per-app
0.95%..3.93%, SUITE 498750 -> 489452 = 1.86% over the 16 -lt2 apps. The
strongest single-member numbers are the hot helpers the owner named: rec
15.54%, digits 17.61%; argz alone is 2.69% - under 3% by itself, but -O never
regresses it and it rides the archive with rec.

## Keep-list proposals (the controller adjudicates; frozen if gate 1 stands)

1. r4 bracket law (variant B): mechanically safe - every corpus bracket
   balances, the fixtures pin the unbalanced refusal, and B beats A by 114 B
   suite-wide (5 registers handed out, e.g. the `append_int` -4 slot in 5
   apps and 5 kbench twins). But for plain members the whole stage is moot;
   if the controller overrules the gate, B (with the variant-C callee-clobber
   refusal) is the shape that measured safe.
2. `peep_hsrc`/`peep_tohi` re-admission: predicted post-promote hits 417 + 71
   = 488 - the rules would fire for the first time (phase 21's zero-hit list),
   but the byte bound they add (~1.05% suite-wide at the absolute generous
   max of one full line deleted per hit) cannot move gate 1. They stay
   dropped.

## Hand-check (the pin on the probe itself)

sum.kiln (tests/kiln/sum.kiln, -O face == tests/kiln/golden-opt/sum.s):
slot -4 is escape-killed by `subw r0, r7, #4` (the `i = i + 1` RMW shape),
-8 by `subw r0, r7, #8` (the `let total` alias-store shape), -12 and -16 by
their `subw`. Slot -20 (`digit`) is the ONLY candidate: three plain accesses
(`str` 1 + `ldr` 2), first is a store, all inside the `while (d >= 1)` loop
(back edge `b.w kL5`) -> weight 3 x 8 = 24; the function has no `bl`
(syscalls only) so calllive is exempt; r4 is named only in balanced syscall
brackets -> r4 available under B, refused under A. Predicted rewrite:
3 slot lines (89 B) -> 3 movs (36 B) + grown push (19 vs 15) + grown pop
(19 vs 15): 3351 -> 3335 bytes, net -16. The tool reports exactly this
(`python3 tools/fingerprint_promote.py --detail sum`), and an independent
byte count over the golden agrees to the byte.

## Ruled out

- Probe machinery error: the emitted corpus is byte-identical to the blessed
  goldens; the census counts (2247 plain-slot lines, 1284 escape lines) were
  reproduced independently with grep -cP over the same files; the law
  classifier is the optk build_lines mirror, window for window (140 windows,
  0 unknown-r7 bails, 0 unbalanced brackets).
- "calllive or the availability scan is too strict": removing calllive cannot
  flip the gate - 56 refusals total, and the binding constraint is law 1
  (only 278 candidate slots exist corpus-wide, 133 get registers even before
  those filters bite).
- "the harvest sweep would save it": bounded above at ~1.05% (see keep-list 2)
  on top of 0.11%.
- Emit-path confusion: `kiln -c -S` is refused by the driver, so members were
  emitted with the T2_TOOLS shim `as` (build/fp22/shim/as) capturing the -c
  temporary .s; the .o kiln builds is the ordinary one.

## Next step (for the controller)

Gate 1 says the phase closes as probe + ladder note + HANDOVER line: restate
docs/kiln-ladder.md section 2 with the measured no-go (0.09%/0.11% vs the 3%
threshold, root cause: the `subw`+`push {r0}`..`pop {r1}` address-escape
shapes of let-init and read-modify-write), and record gate 2's numbers as the
library half: members -O pays 11.23% suite-wide (1.86% on the linked face)
WITHOUT stage B, and promote on members is net negative - if the member -O
leg is taken at all it is a Makefile/measurement decision, not a promote
feature. The emitter-side refinement (approach C) - promoting through the
escape shapes the text cannot attribute - becomes the named follow-up the
spec already reserves, and this probe's escape census (1284 lines) is its
size. No optk code was written and no src/kiln file was touched this task.

## Worker-initiated addendum (far-locals stress test) - MEASURED, verdict unchanged

This addendum was initiated by the Task 0 worker and mislabelled "the
controller" in an earlier revision; the controller issued no re-spec. It is
kept because it strengthens the verdict it questioned. The plain
corpus contains no far locals by construction (a plain local's slot is small
and aligned), so the question "what would a far local save" is answered with
fictional twins under an over-generous pool. Two legs were run; both now
carry real numbers (regen exactly as
above - the twins live in build/fp22/far/).

Model and machinery:

- **Machine-code law (found at the assembler, worth more than the model):**
  a slot ref at offset > 504 assembles to `ldr.w/str.w rX, [r7, #N]` - 4-byte
  wide encodings, and every literal shift up past 508 grows them the same way.
  After promote the ref is a 2-byte `mov rX, rY`. Measured on the `zpad`
  fixture (build/fp22/hand, linked with libt2 + a kargc/kargv stub, code size
  read off the T2CC header): twin 7500 B -> promoted 7460 B, net **-40 B for
  one promoted slot** where delta() (a .s-TEXT model) predicted +24. So the
  text-byte model UNDERSTATES the far win: real far code is ~15 B heavier per
  ref than the promoted form, and shifts cost 0-1 B (encoding), not 1 B per
  digit (text). Task 1's stage B must count encodings, not text.
- **Leg (a): the far twins.** Every slot of every
  app/case function is rewritten to an offset the law refuses (508, 516, ...,
  all 4-aligned; the generator emits no misaligned shape and misaligned far
  slots die by law 1 anyway), slot identity preserved,
  refs moved off r0 so the escape law stays honest. A twin is exactly the
  text a deep-frame kiln function emits when it parks a local beyond cc's
  reach (kiln has no frame cap - its locals array is a runtime malloc; cc's
  frame[4104] caps near 1019; the .s text has no frame-size line). Valued by
  the same mirrored laws, pool 5,6,7,8,9,10,15,14 (none named by kiln text,
  none touched by a callee law - the whole callee-saved set r5-r10 with the
  frame pointer r7 itself included, plus LR and PC: an over-generous
  8-register fiction),
  far-only selections, plain-corpus numbers untouched:
  **Text-byte table (delta()'s own model; the machine-code law above
  re-values every row): SUM net -1560 B before harvest, 256 assignments,
  harvest hits predicted at 12 B each give the tool's printed projection
  +1.90% suite-wide (still < 3%), and the per-assignment text net is negative
  (-6.1 B).** The 50% worst-offender twin functions sum -2310 B; the other
  half +750 B. On the TEXT model offenders lose to entry loads, grown push/
  pop and one-digit shifts; on the ENCODING model the same rewrites measured
  -40 B per slot for zpad (16-bit movs make entry loads and push growth cost
  6 B total), so the honest state of leg (a) is: text says NO, machine code
  says yes, and the gate cannot be closed on text numbers - the far-gate
  verdict below already counts the encoding law.
- **Rate leg.** 459 locals sit beyond the law in the app twins (16 apps).
  The real far-local rate in kiln frames is NOT derivable from the .s text:
  the corpus' only >504 offset is 604, the syscall alignment scratch. The
  exact rate needs an optk frame dump (a Task 1+ one-liner if the phase
  reopens); at 55% of locals it would still only project ~1% suite-wide.

**Far-gate verdict: NO-GO.** Best honest projection 1.90% suite-wide vs the
3% threshold, with a negative per-assignment net on plain far refs (only
loop-capped slots pay), and no evidence of a far-local population in real
kiln frames to project from. The promotion mechanism pays where refs are
loop-deep - which is exactly the population the *plain* law already serves
(the loop weights in the baseline census), so far-locals do not open a new
win the original gate missed: the original gate's thinness came from the
escape law, not from the 504 cap.

Reading the encoding law through (the honest best case): the text model
prices far refs at 23 B and the machine code says 27 B (a wide setup pair is
32 B for two refs); the shift costs it charges are text digits that encode
as 0-1 B. Re-valued per ref, the same measurement table gives ~+3.4% on the
app twins - which clears 3% ONLY for the fictional 100%-far corpus and only
if every wide ldr/str pays a full setup. Both facts cut against the phase:
kiln never emits wide slot refs (its offsets are all < 256, so the setup
cost never exists to save), and the real far population is unknown (frames
in the corpus top out at 604). The gate stays NO-GO on facts, not arithmetic.

See task-0-report.md for the worker's full reasoning behind this stress
test.

## Task 4: members -O shipped (gate 2 FIRED; the promote half stays dead)

Gate 1 stands NO-GO, so this task ships ONLY the gate-2 half the probe's
numbers decided: the libt2 members built `kiln -c -O`. The stage-B promote
reopens only on the far-locals addendum terms, unchanged by this task.

Shipped mechanism (zero changes in src/kiln, the compiler binary does not
move):
- Makefile builds a SECOND archive `build/lib/libt2o.a` (same src/kiln/lib
  sources, `kiln -c -O`) alongside the plain `build/lib/libt2.a`. The plain
  member objects moved from `build/lib/*.o` to `build/lib/plain/*.o` and the
  -O ones build in `build/lib/objo/`, so the two recipes can never overwrite
  each other's inputs; the archives themselves carry basename members, so
  libt2.a stays byte-identical (rebuild-identity proven: sha256 c90178bb...
  after `rm build/lib/libt2.a && make`).
- The -O faces link the new archive by passing `-lt2o` (kiln's -l machinery
  maps -lNAME to build/lib/libNAME.a, main.c findlib): check_ports --pc --opt
  and bench_kiln.py's ko builds. Plain legs and the plain shipped root/bin
  ports stay `-lt2`, byte-frozen.
- Board legs do NOT stage libt2o.a: PC-only this phase, recorded as
  explicitly out of scope; a future board -O leg that links it must stage it
  into the guest's -l dir first.

Freeze receipts at this head (before vs after `make`): `build/lib/libt2.a`
c90178bb... / 2874 B, `root/bin/editk.bin` 227f09f8... / 37865 B,
`root/bin/kiln.bin` fd3ad433... / 333727 B (unchanged since the phase-21
close-out: no compiler source moved), and the whole `root/` tree hashes
identical (find+sha256 tree digest 4fd4a808..., 73 files).

Linked-face A/B, measured at this head: the 16 -lt2 apps built `kiln -O`
link 161642 -> 159152 B with the -O archive (-1.54% of linked .bin bytes).
Gate 2's 1.86% was the .s TEXT projection (498750 -> 489452); the bin delta
is smaller because data, pools and the bootstrap do not shrink. Per-member
-O/pl stays as the gate table: argz 2.69%, digits 17.61%, rec 15.54%, suite
11.23%.

### Direct -c -O leg (spec law 8; parked by phase 21's final review)

Lands here because the promote tasks were cancelled. kiln -c and kiln -S
refuse each other (main.c), so the literal `kiln -c -O -S` pin is impossible;
the leg is byte-level instead, as a named leg in tools/check_libs.py
(`direct-cO`, rides every --pc run, never blessed):
1. `build/lib/libt2o.a` must exist and be FRESH: its ar-extracted members
   equal today's `kiln -c -O` of src/kiln/lib/*.kiln byte for byte (the
   run-archive kind's staleness law, applied to the -O archive).
2. The twin contract app (the only case with all three members in
   members_in) links `kiln -O ... -lt2o` and runs against the UNMOVED
   twin.expected: the -O archive may change HOW, never WHAT.
3. In that linked image, each members_in member's fresh kiln -c -O object
   text must be PRESENT as the full relocation-wildcarded pattern (the link
   copies the -c -O output verbatim: -c -O IS the transformation the linked
   face carries), and where the fresh plain `-c` object differs, its pattern
   must be ABSENT (a -O that no-ops under -c, or a link that took the plain
   archive, fails here).
Negative test performed: overwriting libt2o.a with a copy of libt2.a makes
the leg FAIL with "libt2o.a(argz.o) is not what today's kiln -c -O builds".
Regenerate: `make && python3 tools/check_libs.py` (12 cases + the leg).

### Member .s diff set and rule attribution

Capture (kiln -c deletes its temp .s, so it is copied by an `as` shim, the
Task 0 probe's build/fp22/shim idiom; the .o artifact is the ordinary one):

```
# shim/as: copy the .s it is about to assemble, then exec the real as
o=""; s=""; for a in "$@"; do case "$a" in *.o) o=$a;; *.s) s=$a;; esac; done
[ -n "$o" ] && [ -n "$s" ] && [ -n "$CAP" ] && cp "$s" "$CAP/$(basename "$o" .o).s"
exec "$ROOT/build/host/as" "$@"
# then, per member and face (sizes below reproduce the gate 2 table exactly):
CAP=<dir> T2_TOOLS=<shimdir> build/host/kiln -c       -o out.o src/kiln/lib/NAME.kiln
CAP=<dir> T2_TOOLS=<shimdir> build/host/kiln -c -O    -o out.o src/kiln/lib/NAME.kiln
diff plain/NAME.s opt/NAME.s
```

Captured sizes reproduce gate 2: argz 3309 -> 3220, digits 2464 -> 2030,
rec 2895 -> 2445 B. Firing counts (phase-21 census vocabulary; every firing
grep-verified on the captured pair, every diff hunk one of these windows):

| member | lines | trim SHRINK | trim DROP | ld | push | ite | astore | br | tor9/r1fr/push2 |
|---|---|---|---|---|---|---|---|---|---|
| argz   | 216 -> 209 | 1 | 0 | 3  | 0 | 0 | 0 | 2 | 0 |
| digits | 161 -> 124 | 2 | 0 | 11 | 6 | 2 | 2 | 2 | 0 |
| rec    | 189 -> 152 | 1 | 1 | 16 | 5 | 2 | 0 | 3 | 0 |

Shapes seen (one each; the rest are repeats in other windows):
- SHRINK: `movw r1,#8 / movt r1,#0 / sub.w sp,sp,r1` -> `sub sp,#8`;
  DROP: rec's zero-frame prologue reservation deleted whole.
- ld: `addw/subw r0,r7,#N ; ldr r0,[r0]` -> `ldr r0,[r7,#off]` (negative
  literals for the -N local slots).
- push: `push {r0} ... pop {r1}` -> `mov r1, r0` (with the window's slot
  loads folded by ld in the same window); push lines consumed match the
  push+astore firings (digits 16 -> 8 = 6+2, rec 24 -> 19 = 5+0).
- astore: `subw r0,r7,#4 ; push{r0} ; X ; pop{r1} ; str r0,[r1]` ->
  `str r0,[r7,#-4]` (digits x2).
- ite: `ite C ; movC r0,#1 ; mov!C r0,#0 ; cmp r0,#0 ; beq L` -> `b!C L`;
  digits' other 2 ite windows have no cmp0+branch follow and correctly
  refuse (the shape is guarded, not raw).
- br: `bhs.w kLa ; b.w kLb` -> `blo.w kLb` (fold) and dead `b.w kLx` deleted
  where the target is the next line.
Correct refusals, recorded so nobody "fixes" them: the `addw r1,r7,#8 ;
ldr r1,[r1]` windows (argz 2, rec 1) are NOT r1fr folds - the destination
reload makes r1 a pointer, not a frame alias, and folding would rewrite the
pointer derefs as frame refs; the surviving `subw/addw r0,r7` lines feed
non-slot uses. Rules are guarded by liveness, not raw shape (phase 21 law).

Gates at this head: see task-4-report.md (make clean-through; both faces of
check_ports 228/0; check_kiln --pc 495 and --opt-asm with every golden
UNMOVED and the same -10.0% ledger; check_libs 12 + direct-cO;
bench_kiln --pc digests equal).
