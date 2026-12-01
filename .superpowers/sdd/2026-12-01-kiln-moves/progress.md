# SDD ledger — plan: docs/superpowers/plans/2026-12-01-kiln-moves.md

Branch kiln-p1. Spec: docs/superpowers/specs/2026-12-01-kiln-phase3-moves-design.md
(owner-approved 2026-12-01; builder-check questions all answered in the doc).
Phase-2 ledger: ../2026-11-30-kiln-memory/progress.md (fix-wave rulings stand
unless this phase's spec changes them - it changes exactly the named four).

## Pre-flight scan (2026-12-01)

| pair | what | finding -> ruling |
|---|---|---|
| T1 -> T2 | owned-param args accept anonymous values (T1) vs bare names (T2) | T1's bare-name path is dead until T2 removes the NVar refusal - harmless, no change. T1 test now also runs `first(Point { 4, 0 })` so the anonymous-at-argument mechanism is tested when built (plan fixed). |
| T3 vs spec | plan said exiting arms "still union"; spec says they contribute nothing | Spec wins: an arm exits only when its top-level statement list provably ends in return/break/continue (recursive for terminal ifs); otherwise it contributes (plan fixed). |
| T2 self | err_borrowassign RHS `b = clone ...` unparseable pre-T4 | Use `b = t;` (bare buf name, parses today) (plan fixed). |
| T1/T2/T3/T4 all touch check.c/emit.c/parse.c sequentially | serial execution, no parallel implementers | OK by process. |
| T1 test | field-store statement `p.x = ...` needs parse_stmt to accept NDot LHS | plan note added (parse.c Files line). |
| phase-2 pins | which cases flip? | err_move rewrites (T2); err_assign pins "no such name" (untouched); err_buflen pins the M-contract Buf refusal (untouched); err_useafter is region-close (untouched). |

## Tasks

- Task 1 (structs end-to-end): implementer dispatched 2026-12-01, BASE 0a55c45, model strata/strata (no cheaper tier identifiable in this environment; work is multi-file compiler surgery). Brief: task-1-brief.md, report: task-1-report.md.
- Task 1 (structs end-to-end): DONE. TDD RED (6 cases parse-error fail) -> GREEN; full suite 51/51; new golden struct.s (only golden change); kiln.bin double build byte-identical; make check green. KStructRef omitted (NBorrow keeps answering KRef/KRefMut, builder's call per plan). Rulings ledgered to docs/NOTES-kiln.md (parameter word-order swap; struct borrows lend bytes; reserved words).
- Task 1: implementer DONE (commit a876292, 51/51 suite, golden struct.s only change, double build + make check green). Reviewer dispatched (diff pkg review-0a55c45..a876292.diff). Implementer session ses_dcf53199cffelqofkjUW4qt57g (fix rounds resume it).
- Task 1: review = Needs fixes (1 Important: assignment-RHS checked-but-dead; 4 minor).
- Task 1: minor (deferred): multi-line err files exercise only first failing line (parse aborts at first perr) - split or note when touched.
- Task 1: minor (deferred): check-side no such struct guard unreachable (parse resolves the def); field_index duplicates field_find->off; emit def_find unguarded (no belt).
- Task 1: Ruling on Important #1: the brief's "assignment RHS works" is real work, not a deferral - KStruct rebind to a fresh literal opens in Task 1's check pass (emit already does it); Task 2 layers the move table on it, Task 3 the region rule. Fix round 1 dispatched to ses_dcf53199cffelqofkjUW4qt57g, FIX_BASE a876292.
- Task 1 review fix (assignment RHS): DONE. Controller ruling: allow rebind of an owned non-param KStruct name to a fresh NStructNew on the let region rule (shared lit_in_region helper); other compound targets keep "field by field"; bare struct name RHS keeps the move refusal. struct.kiln gained the rebind print (expect 7 3 7 4 5); golden re-blessed (sole golden change); 51/51; double build byte-identical; make check green. Commit: kiln: struct rebind to a fresh literal.
- Task 1: fix round 1/5 (1 addressed, 0 open — assignment RHS opened via lit_in_region; commits a876292..7ef33d6). Re-review: ADDRESSED, no new breakage. Extra closes verified correct (silent stores to &Point/buf params).
- Task 1: complete (commits 0a55c45..7ef33d6, review clean). Notes carried: (a) Task 2 must wire the move table through the Task-1-lit rebind path AND open KBufOwn/owned re-owns the fix round kept refusing; (b) Task 3 MUST add the deeper-region rule for the rebind path (nested-region dangling window booked at check.c:288-291 comment); (c) minor: unused char *rn in check_expr1.
- Task 2: implementer DONE (commit 38dd301, 56/56, only moves.s new, double build + make check green). Concerns carried to review: owned-buf-param gates (push/clear/index/len) still refuse KBufOwn in callee; bare compound at borrow param legal+non-moving; emit.c untouched (generic store path verified).
- Task 2: review = Needs fixes (2 Important, 3 minor).
- Task 2: Ruling on Important #1 (bare compound at &mut param): mutation needs the sigil - plain-& bare stays legal (non-moving, mv_use wired), &mut rejects bare names (new behavior in this diff, contradicts the explicit-ismut discipline). Fix round 1 dispatched to ses_dcf166233ffeO1H4tOxwHdMTus, FIX_BASE 38dd301.
- Task 2: Ruling on Important #2 (owned Buf param write-only in callee): real gap, NOT Task 2 code - plan Task 4 now carries the capability widen + a test line (plan commit follows the NOTES miscast "Task 4's shapes printer").
- Task 2: minor (deferred): stale NRet comment cites deleted "do not move" wording; double message for moved-name self-move (p = p after move); report "56/51" typo (really 56/56).
- Task 2: fix round 1/5 (1 addressed, 0 open - &mut sigil required; commits 38dd301..fe91583, includes controller docs commit 254381d). Re-review: ADDRESSED, no new breakage.
- Task 2: complete (commits 7ef33d6..fe91583, review clean).
- Task 2: Ruling (re-review out-of-scope): bare compound name at a BORROW param skips the sym-kind match (struct-at-&buf accepted, callee reads a struct base as a header). Real, small, Task 2-era. ASSIGNED to Task 4 (check.c scope): bare at KBuf param requires KBuf name, bare at KStructB requires KStruct; message reuses the wants/this-is family. Carry in Task 4 dispatch.
- Task 3 (branches, loops, rebind region rule): implementer DONE (61/61 suite; goldens gained ONLY branchok.s + loopreown.s, existing goldens byte-unchanged; kiln.bin double build byte-identical; make check green). Beyond the brief's letter: a sticky per-loop escape set (mvesc) closes the soundness hole where a break exits after a move while skipping the later top-level re-own that clears mvbody; continue keeps the spec's plain rule (documented conservative gap). Bare-name rebind `a = b`, param rebind `p = q` and cross-region rebinds verified end to end under qemu. NOTES line ruled in (union join, exit-arm conservatism, loop sticky/continue gap, rebind region rule).
- Task 3: review = Needs fixes (2 Important + 1 plan-mandated, 5 minor). Rulings verified sound: arm_exits null-else guard, cp suppression, mvesc concept, loop-line cite.
- Task 3: RULING on continue gap (Important #3): extend mvesc stickiness to `continue` (mark at continue like break). Why: the language's whole point is refusing double use; the false positive it adds is one restructurable pattern (re-own before the continue), while the false negative is a double take() on re-iteration - the exact class the checker exists for. Costs: one conservative pattern rejected; documented in NOTES.
- Task 3: fix round 1 dispatched to ses_dceebe29cffeyUJF3k4Yj9W5JA, FIX_BASE 9126219: (1) mvesc save -> per-loop stack (16x64 flat) + committed break-sticky test; (2) snapshot mvline with mvstate, restore before LIVE-zeroing, fix 0-vs-min; (3) continue stickiness + NOTES amendment.
- Task 3: minor (deferred): >16-nesting fallback comment overclaims "never under-reports"; both-arms-exit join forces LIVE (harmless, dead code); RHS-side rebind_region violation untested in commit; report RED block splices two runs.
- Task 3 review = Needs fixes (2 Important + continue ruling). Fix round 1: (1) mvesc save area -> flat 16x64 per-loop stack (mvesave/mvessp; slot clobbered under 3 nested loops), pinned by err_breakdeep; (2) mv_push/mv_pop snapshot+restore mvline (joined/propagated move cited "line 0"), pinned by err_moveline (## error matches the full stderr substring, line cite included); (3) CONTROLLER RULING implemented: continue marks mvesc like break (refuse double use > restructurable-pattern false positive), pinned by err_contmove. NOTES amended.
- Task 3: fix round 1/5 (3 addressed, 0 open - mvesc stack, mvline snapshot, continue stickiness; commits 9126219..0ea3944). Re-review: all ADDRESSED, three true REDs verified, no new breakage.
- Task 3: complete (commits fe91583..0ea3944, review clean).
- Task 4 (clone, shapes milestone, carried assignments): implementer DONE. TDD RED (clone/shapes parse errors; err_barekind compiled clean proving the bare-kind hole) -> GREEN, full suite 70/70; goldens gained ONLY clone.s + shapes.s, existing goldens byte-unchanged; kiln.bin double build byte-identical; make check green; ASAN/UBSAN clean over the suite and 1500+3000 token-soup cases. Carried items landed: owned Buf param capability (KBufOwn widened at push/clear/len/index/borrow, clone->let gives a local KBuf), bare-name kind match at borrow params (err_barekind), i-contract anonymous-compound hole (is_compound_value), chk_arg save/restore in check_expr (sibling borrow args). NOTES ruled in.
