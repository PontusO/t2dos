# NOTES: kiln phase 31, the phase-28 review leftovers

Branch `kiln-31`, cut from main `3eeb2c0` (phase 30). Phase 28's final review
closed READY-TO-MERGE with no Critical and no Important finding, and left
three items in its "NEXT PHASE QUEUE". This pass does those three and nothing
else: the other seven deferred minors were triaged ship-as-is and stay
untouched.

The point of the ordering was to stay clear of phase 29 and 30, which landed
on `main` while phase 28 was still open. Checked before starting: both
phases' `emit.c` edits are additive around `var_addr` and `slot_ok` (the
`optO && !isparam` fast load in `var_base`, and `emit_assign`'s direct-store
arm). Neither touches the parameter `addw` line, so the guard below lands in
a spot they did not move.

## 1. The parameter-side `addw` reach

This was the one with teeth.

Law 8 (phase 28) capped the frame side: `slot_ok` refuses `too many locals in
one function` at all five `subw r7` sites, because `subw` reaches 4095 and no
further. The parameter side was deliberately left out and queued here.

The gap was real at this head. `var_addr` emitted

    addw rd, r7, #(8 + extra + 4 * (nparams - 1 - off))

with no check, and nothing anywhere in `src/kiln` caps a parameter count (grep
for a ceiling: empty). Measured against the assembler to find the true bound:
`addw` accepts 0..4095 and no further - 4092 encodes, while 4096, 4100, 8188,
8192, 16380 and 16384 all fail with `immediate out of range`. Same bound as
`subw`, so the review's "shares the 4095 reach" holds.

What it did before the fix was worse than a crash but not a crash at all.
kiln exited 1 and left no corpse - law 9's `cleanup()`/`unlink` path works.
But the only words it said were `as`'s, and they went to STDOUT, naming a
temp file that was already deleted:

    root/tmp/kiln58893_1.err_manyparams.s:11: error: immediate out of range

So the defect had two halves: no kiln-level wording, and the wording that
existed landing on the wrong stream. The fix closes both, because `edie`
writes to stderr and counts `nerr`.

The guard is the `slot_ok` shape, in `var_addr`: build the immediate, refuse
with `kiln: too many parameters in one function` when it passes 4095. It sits
on the one parameter-address site there is - `isparam` appears four times in
`emit.c` and the other three uses exclude params.

### The boundary, checked by hand

(The numbers in this section are the first cut of the guard. The follow-up
at the end of this file moved the limit from 1022 to 1017 params.)

No fixture for the fits side: `err_farslots.kiln`, the locals twin, set the
precedent of an error case only, and a 1022-param case would be another 16 KB.
Four points, plus the `extra = 4` arm:

| params | immediate | result |
|---|---|---|
| 1021 | 4088 | compiles |
| 1022 | 4092 | compiles |
| 1023 | 4096 | refuses |
| 1024 | 4100 | refuses |

A `-> Point` or `-> buf` fn takes one hidden word, so `extra` is 4 and the
ceiling drops by one param: 1021 spells 4092 and compiles, 1022 spells 4096
and refuses. Checked the same way.

Every reachable immediate is a multiple of 4, so 4092 is the largest one `as`
accepts. The guard is not off by one in either direction.

### The case

`tests/kiln/err_manyparams.kiln`: 1023 params, `main` calls it with 1023
arguments so the function is reachable (kiln only emits reachable functions -
an earlier draft with a dead `f` produced no `addw` at all and proved
nothing), and `f` returns its first param, the one at the top of the frame.

RED before the guard, through the runner:

    FAIL err_manyparams (stderr)
      expected: 'too many parameters in one function'
      got:      ''

Empty, because `as`'s wording went to stdout. GREEN after.

## 2. `contline.kiln`

Phase 28 law 7 made `let`, `break` and `continue` name their own line instead
of the line of the token after their semicolon, which `nnew()` stamped after
`expect(TSemi)` had already read ahead. `letline.kiln` and `breakline.kiln`
pin the first two; the continue had no pin, so its arm at `parse.c:879` could
have lost the stamp again with nothing to say.

`tests/kiln/contline.kiln` pins it: a lone `continue;` on line 4 of `main`
must report `contline.kiln:4: continue outside loop`.

Proved the pin bites by taking the stamp back out and rebuilding:

    FAIL contline (stderr)
      expected: 'contline.kiln:4: continue outside loop'
      got:      'tests/kiln/contline.kiln:5: continue outside loop'

Line 5, the readahead line - the exact off-by-one law 7 was about. The stamp
went back in and `parse.c` is byte-identical to its committed state
(`git diff --stat src/kiln/parse.c` empty). No code change in this item.

## 3. The `mv_carry` skip

Doc only. Phase 28's close-out left one sentence to write down, about
`src/kiln/check.c:806`: when `let v = o;` carries `o`'s dead doors into `v`,
a door whose carried key would spell past PLACESMAX (770 bytes, 3*NAMEMAX+2)
is skipped silently.

Why that is the right behavior, so the next reader does not have to re-derive
it:

- Law 5 caps a place's spelling at PLACESMAX, and every buffer that receives a
  place is sized to PLACESMAX plus its own text. Carrying an over-long key
  would put a string in the move table that those buffers are not sized for.
  The skip is what keeps the lookups' capped invariant true.
- The review's reading of how far this reaches: only in programs that already
  crashed through UB. A door that long needs a chain of place names past 770
  bytes on a moved object, and law 5's work is what made such chains refuse
  cleanly instead of crashing.
- What is lost is the carried door and nothing else. `let v = o;` still moves
  `o`; only the deep key fails to appear in the table, so the move check does
  not see that key as moved.

The site already carries a comment; the review triaged this as NOTES polish,
so no code changed.

## Gates

PC first. `make` before anything, because `kiln.bin` is built by the committed
`cc` and the sources have to stay inside the subset it compiles - clean, and
`root/bin/kiln.bin` rebuilt at 337461 B, up from phase 30's 337377 B: the
guard added 84 bytes.

| gate | result |
|---|---|
| `check_kiln --pc` | 513 cases (511 + `err_manyparams` + `contline`) |
| `check_kiln --pc --opt-asm` | 17 apps, 202 goldens, 24 opt cases; app `.s` 616585 -> 490674 B, unmoved |
| `check_kiln --asan` | `err_manyparams` and `err_farslots`: no sanitizer report, exit pins held |
| `check_edit --pc` | 14 cases |
| `make check` | green |
| `check_ref` | 38 identical, 0 different |
| `check_toolchain --selfhost` (board) | `ok: selfhost` - seven tools byte-IDENTICAL, 10 test programs pass |

Goldens unmoved: `git status tests/kiln/golden/` is empty. The only tree
changes are `src/kiln/emit.c` and the two new fixtures.

The board leg is the one that matters here, and it was worth running even
though the change is a refusal path no accepted program reaches: `kiln.bin`
grew, so the fixed point had to be re-proved. The board's `cc -O` rebuilt it
from source in 204.8 s to 337461 B, byte-IDENTICAL to the PC build. The other
six tools are untouched by this pass and came back identical as expected.

## Follow-up: the limit under `-O` (branch `kiln-32`)

The first cut of the guard held for plain and `-Os` only. Under `-O` a
function with 1020 to 1022 params still died inside `as` with "offset out of
range". Cause: promote (`optk.c`) saves each pool register it uses in the
prologue (`push {r4, r7, lr}` and up), and every saved register moves the
params 4 bytes further from `r7`. That happens after `var_addr` has run, so
the guard could not see it. With three registers saved, 1020 params put the
first one at `[r7, #4096]`.

Fix: the guard holds back room for all five pool registers (r4, r5, r6, r10,
r11) and refuses when `imm + 20 > 4095`, in every mode. The limit is now
1017 params (1016 for a `-> Point` or `-> buf` fn), and a program compiles
or refuses the same way plain, `-O` and `-Os`. The other way, promote backing
off when an offset would pass 4095, is more code for a case nobody will hit.

Checked by building and running, plain, `-O` and `-Os`:

| params | plain | `-O` | `-Os` |
|---|---|---|---|
| 8, 500, 1015, 1016 | runs right | runs right | runs right |
| 1017 | runs right | runs right, all five pool registers saved, first param at `[r7, #4092]` | runs right |
| 1018 | refuses | refuses | refuses |

`err_manyparams.kiln` moved from 1023 to 1018 params, the first count that
refuses. PC: `make check`, `check_kiln --pc` 513, `--opt-asm`, `--bump27` 14,
`--asan` 6, `check_edit --pc` 14 pass; goldens unmoved. Board:
`check_toolchain --selfhost` rebuilds all seven tools identically; `kiln.bin`
is 337465 B, sha256 `b2f5f7e2e097f002...`, rebuilt on the board in 210.5 s.

## Not done

The seven other phase-28 deferred minors, triaged ship-as-is: `is_intmin` has
no kiln.h home; `err_strlong` relies on refusal order; `strbad` survives the
unterminated-string TBad path; `build_asan` rebuilds unconditionally; the
PLACESMAX over-match above 767; `emit_stmts` stops on any `nerr` (diag
granularity, deliberate as shipped); `emit_prom`'s return ignored at its call
site.

Carried forward from phase 30, untouched: rule 19 re-pricing, compound base
pointers as promote candidates, the trap-tail r0 read. `check_edit.py --board`
was still not run after phase 30 and still is not.