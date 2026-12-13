# NOTES-phase22 - kiln phase 22: locals in registers (the promote probe)

## Goal

Mirror cc's `promote()` (src/compiler/regs.c:1041) into `kiln -O` as optk stage
B - if the corpus pays. Task 0 is the dual-gated probe, run BEFORE any optk
code: measure over the current `kiln -O` text what promote would hand out,
using regs.c's own laws over an optk `build_lines()` line classifier, and
adjudicate the two gates (spec 2026-12-12-kiln-phase22, probe section).

## GATE VERDICTS (recorded at the top, per the STOP-gate law)

> **CONTROLLER OVERRIDE (after the first report):** gate 1 as written
> measured the wrong thing. Its premise (measure what promote hands out
> on the plain corpus) is circular for this phase: a plain local's slot
> is always L<=8 and 4-aligned, so cc's promote law structurally refuses
> nearly every slot and the 0.11% verdict was pre-determined, not
> measured. The phase's thesis is that register locals enable
> *allocation*; the probe must ask "what would a local at an offset the
> law forbids (L > 504, the far-locals case) save if promoted", on the
> 50% worst-offenders, plus the allocator's far-local rate and average
> per-local win. Those legs run as an addendum; the app-corpus numbers
> below are the BASELINE it adds to, not a stop verdict. Gate 2 stands
> as recorded, and its "promote on plain members is negative" reading is
> expected under the re-spec (plain members have no far locals either).

- GATE 1 (original wording) - app corpus (the 16 -lt2 ports + edit),
  suite-wide projected TEXT reduction from promote over plain slots:
  0.09% (variant A, plain refusal) / 0.11% (variant B, the r4 bracket
  law) against the 3% threshold. Under the override this is a baseline
  measurement, not a NO-GO; the far-local addendum carries the verdict.
  Supporting facts that stay valid and feed the addendum: a generous
  harvest-sweep bonus bound of 488 predicted `peep_hsrc`/`peep_tohi`
  line deletions x ~12 B is ~1.05% on the plain corpus; the r5 live
  across `bl` is 0; `r6` is clobbered by exactly one libt2 function
  (`argz`, via `memcpy`) so r6 is safe for every app except grepk and
  logk; r7-relative `str`/`ldr` sites available for harvest are 2247
  minus 1284 escape-law kills, 963 raw (law-filtered 576).
- GATE 2 - `libt2.a` members built `kiln -c -O`: suite-wide text reduction
  vs the shipped plain `-c` bytes is 11.23% (argz 2.69%, digits 17.61%,
  rec 15.54%) -> **FIRE** on the probe's own numbers; effect on the linked
  16-app face 1.86%. Note the interplay: gate 2's -O-for-members is a Makefile
  half that does not need stage B (the promote marginal on members is 0.00% /
  +0.25% / -1.51%, suite -0.42% - promote would make plain members bigger,
  which is expected under the re-spec: plain members have no far locals
  either). The promote leg of Task 4 re-opens only if the far-local addendum
  says GO; the member -O leg stands on its own 11.23%.

## Regenerating every table in this file

```sh
make    # only if build/host/kiln is stale
python3 tools/fingerprint_promote.py --emit && python3 tools/fingerprint_promote.py
```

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
| registers handed out: variant A / B / C | 129 / 134 / 134 |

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
  (only 278 candidate slots exist corpus-wide, 134 get registers even before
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

## Controller addendum (gate re-specification, after first report)

Gate 1 was re-specified by the controller as the *far-locals* question: what
would promoting locals at slots the law forbids (L > 504 or misaligned) save,
what fraction of kiln locals are far locals, and what is the average win per
promoted far local. The addendum legs (`--far` analysis over the same
emitted corpus) carry the phase verdict; the baseline section above stays as
correct baseline data. See task-0-report.md for the full reasoning.
