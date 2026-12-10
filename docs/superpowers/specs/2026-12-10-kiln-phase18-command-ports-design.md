# Kiln phase 18: the command ports, wave 1 — ten real tools, byte for byte

## Summary

The deferred "port a second app to find language gaps" option, done properly: this OS's
**own existing command tools** are ported to kiln, and the owner ruled the scope — only
commands that already exist in this project. No classic-DOS name is invented (`ren`,
`more`, `sort`, `tree` stay absent), nothing is designed for the language's benefit. The
ports are the measurement: where a real, already-spec'd program cannot be written, or can
be written only at a cost, that is a gap on the record; where it can, the OS gains a
kiln-built binary that behaves IDENTICALLY to the C one.

Recon measured all 18 root-filesystem tools (~700 LOC of C) against what kiln can say
today, and the controller re-measured the load-bearing claims. The language is NOT the
blocker for ten of them: `arg`/`argc` reach argv (verified), and every string operation
the tools need — substring search, integer parsing, two-digit hex, field padding — is
provable in pure kiln with executed snippets. Seven tools wait on names kiln was never
given (the file-mutating and directory syscalls: `rename`, `unlink`, `mkdir`, `rmdir`,
`opendir`/`readdir`/`closedir`; and the clock/zone family for `date` and `tz`) — the OS
has all of them, so those are ABI additions, a different law, and a later wave. One
entry, `statp`, is not a tool: no source has ever existed in the repository, nothing
references it, and it is a hardcoded-path stat probe from before the real tools existed —
RULED out of scope, and left alone (it is not deleted: an unreferenced binary is nobody's
problem to fix in a language phase).

Recon also surfaced two hazards that outrank the port list, both confirmed by the
controller with its own programs, and both of which a port would have hit silently:

  - **H1, soundness: a bare Buf name passed to a user function's `&` parameter compiles
    clean and SEGFAULTS** (rc 139). The callee then reads the header as if it were data
    — wrong address, dead program — and the checker says nothing. It is a checker hole
    in one arm of the reference-parameter rule: every other arm of that arm-family
    already refuses, with `mv_use` reading the borrow row BEFORE the kind tests, which
    is why the same shape on a struct or an array answers the kind sentence instead of
    silently mis-emitting. A bare Buf is the one row that falls through to emit.
  - **H2, the argument contract: `arg(i, b)` copies the argument's bytes into a live Buf
    and does NOT terminate them.** The path doors (`open`/`stat`) read the bytes as a C
    string, so a Buf that previously held a LONGER path keeps the old tail and the door
    reads `newpath` + `oldpath`'s remainder as ONE name. Measured: three paths copied in
    sequence, the third and shortest — which exists — answered `-1`, and `clear` does not
    help. The project already knows the fix (`edit.kiln` copies its one argument then
    `push`es the terminator) but has never stated it as a rule, and a tool that loops
    over argv hits it on the second file name.

This phase therefore does three things: it CLOSES H1, it makes H2 a NAMED, ONCE-DEFINED
contract with teeth (a prelude helper, plus a pin that proves what happens without it),
and it SHIPS ten byte-identical ports with a golden harness that blesses its goldens
from the C tools.

## The law

1. **A port is byte-identical or it is not a port.** For every case, the kiln binary and
   the C binary produce the SAME stdout bytes, the SAME stderr bytes and the SAME exit
   code. Nothing is hand-written: the harness runs the C tool to PRODUCE the expectation
   (the `check_edit.py` golden model, not the `check_kiln.py` hand-written-`## expect:`
   model), and the C tools' conventions are therefore carried without being judged —
   including the ones a newcomer would call wrong: every C tool writes its diagnostics
   to STDOUT (the C `printf` is fd 1 and none of these tools touch fd 2, measured), and
   the exit conventions are not GNU-uniform (`wc`'s usage and missing-file codes differ
   from `grep`'s, and `cmp` reserves 1 to mean "differ"). Where a field genuinely varies
   between two runs of the SAME binary (the clock in `date`, mtimes in `ls`, the heap
   numbers in `free`), the harness masks exactly that field and nothing else — per field,
   by name, with the reason in the harness's own text.

2. **H1 is closed at the checker, not the emitter** — a new silent condition on the
   `&`-parameter arm, refusing the bare Buf form (the form that mis-emits) while leaving
   every form that already answers alone. Chosen because the fix then travels through the
   same frozen machinery as the phase-15/16/17 law work (silent predicate on an existing
   condition, zero emitter change, zero codegen risk) instead of teaching the emitter a
   new argument shape. The refusal sentence is NOT new: it REUSES the phase-14/15
   borrowed-kind sentence, the same one that arm-family already answers for the other
   kinds, because the phase's literal budget is frozen BOTH directions — this phase adds
   ZERO new compiler sentences. The pin EXECUTES the hole's death: the exact shape that
   compiled at the parent and segfaulted must now refuse, `## once:` and `## never:`
   free of any new wording, and its parent A/B is unusual in being a CRASH — the pin
   PASSES at head and the parent COMPILES IT AND DIES. The emitter-side question (should
   a bare Buf name at a reference parameter work, as struct and array names do?) is
   RECORDED and NOT answered: it is a codegen feature, not a soundness fix, and it
   belongs with the wave that widens the language on purpose.

3. **The argument contract gets a name and a rule: every argv word is copied through the
   prelude, and the prelude terminates it.** `argz(i, b)` joins the copy and the
   terminator the existing idiom already performs, and it is placed in the PRELUDE
   (`src/kiln/prelude.kiln`) rather than a new kernel-side builtin, because the prelude IS
   this language's stdlib and is the right home for a two-line sequence whose whole job
   is to make an existing builtin safe; the alternative — `arg` itself NUL-terminating —
   is REJECTED, since it would silently lengthen every existing `arg` pin, `edit.kiln`
   and (worse) any program that already pushes the terminator itself, and a builtin
   change would touch the frozen `emit.c` to change the shape of an argument nobody
   asked to change. Because the helper ADDS the terminator INSIDE the buffer's length,
   printing an argv word uses the length IT returns, not `len b` — one rule, stated in
   the helper's own text. And the shape that fails WITHOUT the helper is PINNED, not
   hidden: a program copying a long path then a shorter existing one through a bare `arg`
   still answers `-1`, quoted verbatim, so the hazard's evidence survives the fix
   (this deliberately mirrors `fillstrlit`'s pattern — a refusal pinned to document a
   law, not to be fixed). Every port takes arguments through `argz`.

4. **What a port may NOT do is a law too**: no port may read past the buffer it was
   given, may not print a diagnostic the C tool does not print, may not "improve" a
   message, a padding width, a column order or an exit code, and may not gain a feature
   the C tool lacks. Where kiln is awkward, the port absorbs the awkwardness IN KILN
   (a substring search is a kiln loop, two-digit hex is a digit table) — that is the
   phase's measurement. Where kiln is INCAPABLE, the port is NOT faked: the tool waits
   for its ABI wave, and the incapability is on the gap table.

5. **The toolchain's own binaries are not ported here, and no port replaces a C tool.**
   `cc as ld ar nm objdump` stay as they are: the self-hosting fixed point is defined
   against them, and a compiler that rebuilds itself byte-identically is the single most
   valuable fact this repository holds. Every port is a NEW root-filesystem entry beside
   its C tool (`Xk.bin`, the `editk` naming the project already uses), and the C tool
   keeps its name and its bytes. Which binaries the root filesystem SHIPS by default is
   the owner's decision, taken with the wave in hand, not a language-phase call.

## Scope of wave 1

Ten tools, all portable today, ranked by how hard they press the language rather than by
how easy they are to ship — the phase's purpose is the measurement: `echo cat head tail
wc hexdump cmp grep cp write`. (`free`, `date`, `tz` are the nondeterministic three:
`free` rides the harness mask and wave 2's `sysinfo`-only path, `date`/`tz` wait for the
clock names, so wave 1 ships ONE masked-nondeterminism case (`free`) and no clock case.)
`ls mv rm mkdir rmdir` wait for the seven file names (wave 2), `date tz` for the clock
names (wave 3), and `ls`'s timestamp prefix is a second, separate blocker even in wave 2.
Wave 1 also ships: the H1 close, `argz` in the prelude, the `check_ports` harness (its
first cases are the ten ports' — each case a fixture tree plus argv plus stdin, run
against the C tool and the port in identical fresh copies, all three receipts compared),
and the gap table AS A DOC (`docs/kiln-ports.md`: per tool, what kiln lacked and how the
port paid for it, so wave 2's ABI list is written from fact).

## Gates

`make` (bootstrap: the committed `cc` still builds `src/kiln/*.c`, the prelude image
regenerates identical, and `check_ports` cases pass under qemu-arm); the phase-17 suite
stays green at 485 with parity 196↔196; sh 9; edit-pc 14 and `editk.bin` byte-identical
(the H1 fix must not move it); `check_ref` 38/0; the new `check_ports` green with its
zero-mismatch count stated; goldens blessed from C runs, with the bless audit naming what
moved (nothing that existed before); `emit.c` diff vs `03eeee7` stays EMPTY (law 2's
promise); the `check.c` literal multiset EMPTY both directions (law 2's reuse, zero new
sentences); root-filesystem headroom reported before and after (the ten new binaries are
real bytes on a 7 MiB flash, and the phase must show the number rather than discover it
on hardware); `.bss` reported — wave 1 adds NO checker state, and `main.c`'s builtin
table grows by exactly the one `argz` name if (and only if) the builder-check shows the
prelude needs a builtin slot rather than a kiln-language function; a fresh soup seed;
board legs at close-out one at a time.

## Builder-check amendment (measured at `9748363`, controller-verified)

**The H1 close is REAL, and NARROWER than the arm as drafted.** Instruction-level
diagnosis: at the ref-param arm a `&fb` argument is MARKED (`a2->off = 1`) so emit pushes
the HEADER address; a bare `fb` arrives unmarked and emit loads word 0 of the slot —
DATA — into a header slot the callee dereferences (rc 139). But only STATIC bufs are
broken: an OWNED or region-born buf's slot word 0 already HOLDS the header, so the bare
form of those compiles AND RUNS correctly today — measured, parent and sim, byte-identical
output. Refusing those would break working programs, so the predicate is
`KBuf && !ismut param && arg is a STATIC KBuf name` riding the existing
`this parameter borrows, pass & or &mut` condition — controller re-ran: the crash shape
refuses with that cited sentence, the `&fb` twin still compiles+runs, owned-bare still
runs, 487-file sweep ZERO verdict/stderr/bin diffs (own run), `editk.bin` rebuilds
byte-IDENTICAL, literals 290=290, `.bss` 69880, committed cc builds the sim (kiln.bin
moves +180 B: the close-out re-baselines selfhost).

**The prelude cliff is REAL: `argz` does NOT ride the prelude; it is a per-port inline
fn, ruled.** Measured with a full corpus rebuild: adding it to `prelude.kiln` moves
**191 of 196 goldens** (controller re-counted: 191) and 192 of 198 accepted binaries.
The mechanism is a landmine worth its own record: `needsargs` is set when `arg` is named
ANYWHERE in the checked unit, and every prelude function is checked, so naming `arg` in
the prelude pays EVERY kiln program an argv-save preamble it may never use. Blessing
that avalanche is not this phase's to take; the six-line inline `argz` (proven on the
real `wck` vehicle, 12/12 byte-green) is the home, and the per-port repetition IS the
gap-table entry: what kiln lacks is a way to SHARE source between programs. The pinned
hazard stays as law: long-then-short through bare `arg` answers `-1` (quoted, rc 0);
through `argz` the same program answers `0`.

Wave-1 contract capture, harness prototype (24/24 green on the two proven vehicles),
and the accounting (932,350 B headroom today; the ten ports ≈59–93 KB) are at
`/tmp/opencode/sdd-kiln-18-bc/REPORT.md`; the harness fight-list (all diagnostics on
stdout, `cat` stops at first failure, `grep` rc 2 beats found, `cmp` prefix-less differ
line, `write` spins on EOF without `.`, wc failed-file width rule) rides into the plan.

## Out of scope (recorded with reasons)

The seven file-mutating/directory names and the clock-zone names (wave 2 and 3: an ABI
widening, needing its own syscall-contract discipline); H1's codegen alternative (make
the bare form WORK: a feature, belongs with an intentional widening); `arg` gaining
termination (would move every existing `arg` pin and `edit.kiln`, and touches the frozen
emitter); replacing any C tool on the root filesystem (owner's call, with the numbers);
porting the compiler toolchain (self-hosting fixed point); `statp` (no source, no
consumer — ruled not a tool); and any command name this OS does not already have.
