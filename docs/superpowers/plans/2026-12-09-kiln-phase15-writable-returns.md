# Kiln phase 15 implementation plan: writable borrows out (`-> &mut`)

**Binding spec:** `docs/superpowers/specs/2026-12-09-kiln-phase15-writable-returns-design.md`
(at `cb20e6e` + the builder-check amendments in this branch). Read it FIRST; this plan
does not restate the law, it sequences the work.

**Worktree:** `/home/pontus/.local/share/opencode/worktree/59c0f9/kiln-15`, branch `kiln-15`.
Build there (`make`), test there, commit there, PUSH per task. Never edit the spec.

**Prototype:** `/tmp/opencode/sdd-kiln-15-bc/` holds the builder-check's working scratch
patch (3 files: `kiln.h` +1 field, `parse.c` `parse_ret`, `check.c` the doors) and its 38
probes. It is a REFERENCE, not a commit: it has no pins, its comments are not in repo
voice, and it was verified against the un-amended spec. Where it and the amended spec
disagree (bare-name gate, `mvjb` leave-as-is, exec-family breadth), the SPEC wins.

## Ground rules (all tasks)

- Frozen: `src/kernel/**`, `src/compiler/**`, `src/userland/edit.c`, `tests/edit/**`,
  pre-existing `tests/kiln/golden/*.s`, `src/kiln/prelude.kiln`. `src/kiln/*.c` stays in
  the subset the committed `cc` compiles (bootstrap gate proves it).
- Goldens move ONLY for the measured moving set — which this phase measured as **ZERO**.
  Any other move: STOP, report, do not bless.
- Gates baseline at this head: suite 380 (+ new pins), `check_sh.py --pc` 9,
  `check_edit.py --pc` 14 with `editk.bin 227f09f8`, goldens 168↔168 parity, `check_ref`
  38/0, host `.bss` **67320 and it must not grow** (no new arrays — `Fn.retmut` rides the
  arena). Always `make` before measuring; `size build/host/kiln` after any struct/array
  touch.
- Every claim in a report: executed, quoted verbatim, with the command. UNDECIDED beats
  guessing. No board/serial work in Tasks 1–2.
- Error sentences the spec pins are LAW: existing `err_borrow*` wording must not change
  by one character (those pins are the refuse halves of the new pairs).

---

## Task 1 — grammar, signature, flavour, rights doors

**Goal:** `-> &mut buf` / `-> &mut T` compile and lend writes, under the spelling law and
the referent law, with the row flavour threaded to the doors. End state: the door pins
(spec §Testing, first two bullets + callee bullet) exist and pass; nothing else moves.

**Steps.**

1. `src/kiln/kiln.h`: one field on `struct Fn` (~:197), `int retmut;`. Comment it in repo
   voice (what the arrow exports). No other struct changes, no new arrays.
2. `src/kiln/parse.c` `parse_ret` (:955–1008): after the optional `TRef` (:964) accept a
   `mut` ID word using the idiom already used at :470 and :1050 (`tok == TId &&
   !strcmp(nm,"mut")`), set `f->retmut = 1`, then fall through to the existing type-word
   arms. Malformed `-> &mut int` and bare `-> &mut` must land in the EXISTING "a borrow
   return wants a struct: -> &Point" sentence (measured — verify, do not add a sentence).
3. `src/kiln/check.c` NRet `RETBorrow` arm (:2903–2953): the SYMMETRIC spelling law.
   `-> &mut` wants `return &mut name;`; `-> &` wants `return &name;` — the second
   direction TIGHTENS what head accepts silently. One new sentence each direction
   ("this fn returns a writable borrow - return &mut name" family), each spoken EXACTLY
   once (never stacked on "this fn returns a borrow - return &name"). The referent law
   itself is UNCHANGED (`isparam || isstatic`, owned params included); mutability comes
   from the existing mint door — `return &mut b;` where `b` is a shared `&` param must
   refuse with the pinned mint sentence.
4. Bind door (:2626-ish): stamp `mvbflag[i] = g->retmut ? 2 : 1` (the `-> &mut` flavour),
   reading the flavour through the caller's signature view (`borrow_call(...)->retmut`).
   Update the `mvbflag` comment at :98 to name both values.
5. Join preserve: the downgrade `mvbflag[i] = 1` for entry-level rows surviving a branch
   (:1808-family) becomes `if (mvbflag[i] != 2) mvbflag[i] = 1;`. Leave `mvjb[j] = 1`
   (~:1873, the absolute-kill path) ALONE — spec law 7 rules it benign.
6. Rights doors — flip each to test the flavour (refuse at 1, pass at 2) and nothing else:
   push name/place (:2122/:2106), clear name/place (:2152/:2139), index store place/name
   (:2193/:2293), field store (:2223), M name/place/spelling (:918–923/:928–935/:1000–1010),
   and the MINT door in `check_expr`'s NBorrow arm (`nd->val == 1 && is_ref_param(...) &&
   !ismut`) — let flavour 2 through.
7. Bare-name M door, mark + gate ATOMIC (spec law 5): `m_is_copy_target` stops refusing
   borrow rows so the mark reaches every M pseudo-builtin slot (reserve AND the exec/args
   copy family), and an explicit `mv_borrow_gate` call is added at that door for a marked
   row. The argument walk skips `mv_use` there (`if (!chk_arg && mv_use(...))`, `chk_arg`
   == 1 in argument position), so without this line a dead-tether `reserve(c, n)` would
   compile — the phase-14 k7 dangling-WRITE hole. The dead half must speak the TETHER
   sentence, not a rights sentence.
8. The one honest new sentence: shared sigil at M on a MUT row
   → `M wants a &mut borrow: &c is a read-only lend`. Same shape on a shared row keeps
   the existing pinned wording.
9. Pins (spec §Testing): the arrow-only-differ pairs for push (name+place), clear,
   index-store, field-store, `reserve(&mut c, n)`, bare `reserve(c, n)` live AND dead,
   one exec-family bare slot, shared-sigil-at-M, re-lend `&mut c`→`&mut`, both sigils
   →`&`; static-forever writes; owned-param writes + the after-region refuse (which
   speaks the R3 region sentence); param-tether pair; callee accepts (&mut/owned/static,
   incl. the FIELD form `return &mut q.b;`), callee refuses (shared param → mint
   sentence, local → escape); spelling mismatches both ways + the kept
   `&mut`-param/`-> &` leniency. Obey the traps: a field at a B/S contract needs `&`,
   `reserve` sets len, reassign-from-call says "bind the result first".
10. Verify before reporting: full suite, `--bless` + `diff -rq` (goldens ZERO), `check_sh
    --pc`, `check_edit --pc` + `editk` hash, bootstrap via the Makefile's `CCBIN` rule
    over `src/kiln`, `size` (BSS 67320), and `-S` on the owned-param FIELD form vs its
    shared twin (expect byte-identical; if not, explain in the report).

**Deliverable:** commit (repo voice, law-shaped message), `git push origin kiln-15`,
report: files+lines changed per step, every pin's verdict and output verbatim, gate
numbers, goldens-diff receipt, BSS, anything UNDECIDED.

---

## Task 2 — the lifetime law, in write form (pin corpus + audit)

**Goal:** prove the phase-14 law holds for WRITES with no new law, and pin it. Expect ZERO
compiler changes; anything this task finds that needs one is a finding to fix here.

**Steps.**

1. Write-channel killers (spec §Testing third bullet), each a `## exit`/stderr pin with
   the phase-14 sentence, and each showing the DEATH sentence fires before any rights
   sentence: after-move `push`, after-rebind field store, region exit, sibling-region and
   fresh-region laundering, join both-arms and one-arm, loop-after, never-runs, dead chain
   link (F2), self-tether guard.
2. The stay-shut list through the mut flavour: move, clone, reassign (the
   "bind the result first" wording), `return &mut c;` forwarding (escape), splits, int
   laundering incl. builtin `i`, DIRECT-result at M (existing sentence, judged honest),
   join absolute death of a MUT row (dies with the tether/join sentence — spec law 7's
   `mvjb` ruling), loop-body death outside the loop.
3. Join flavour-preservation regression: an untouched bind of EACH flavour crossing a
   branch keeps flavour AND life (the reverted-line proof in the spec is the template).
4. Emit audit: every accept that runs has already proven its emit, but re-check that the
   mut flavour added ZERO instructions repo-wide — diff `emit.c` (expect untouched) and
   spot-check two `-S` outputs (bound mut buf push; struct field store) against the
   `&mut`-param equivalents.
5. Grep audit: every remaining `mvbflag` reader/writer is either truthiness or explicitly
   flavour-aware (enumerate in the report, file:line, one word each).
6. R1/R2/R3: direct-result B/S with a mut result (both flavours), the 1 MB fit trap, the
   S-flavour rule, and the empty-tether region refusal — as pins.

**Deliverable:** commit + push, report per step (pins verbatim, the mvbflag enumeration,
emit diff receipt), gate numbers as in Task 1.

---

## Task 3 — close-out (gates, records; board legs separately)

1. `make` from clean, `make check`, `make ref` + `check_ref.py` (38/0),
   `check_kiln.py --pc`, `check_sh --pc`, `check_edit --pc`, sanitizer run, soup fuzz with
   a **FRESH seed ≥ 20261221**, goldens parity + `diff -rq` audit (expect ZERO moved by
   this phase), `size` BSS receipt, `editk.bin 227f09f8`, `kilnown` byte identity.
2. Board legs — ONLY on the controller's word, ONE leg at a time, port by the by-id rule
   (`/dev/ttyACM2`), never kill a screen, hung board → STOP and report (power-cycle rule:
   `uhubctl -l 3-1.4 -p 4 -a cycle -d 3`, nothing else; never a SIGSEGV-shaped probe on
   the board): `check_toolchain.py --selfhost` (the board's `cc` rebuilds the patched kiln
   byte-identically — `root/bin/kiln.bin` re-baselines here), `check_edit.py --board`, and
   the phase-15 legs the spec's Testing section books.
3. Records: `docs/NOTES-kiln.md` gains the Phase-15 block (the law as built, the measured
   moving set, the deferred list carried forward + anything new this phase found);
   `docs/HANDOVER.md` gains entry `0aa.` ABOVE `0z.` (state, gates, what a newcomer must
   know: the flavour values, the manufactured bare-name gate, the symmetric spelling law).
4. Final commit + push; the integration menu (merge to main) is the CONTROLLER's and needs
   the owner's word — never merge or push `main` from a task.
