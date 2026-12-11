# NOTES phase 20 — kiln library linkage (working notes per task)

## Task 4 — `kiln -c`: the data-symbol probe (Step 1), and the trap-area ruling

Probe files: /tmp/opencode/probe4/{a,b,c,d}.s, assembled and linked with the
repo's own `build/host/{as,ld,nm}`.

**Q1: does `ld` resolve an r9-relative cross-object DATA global?** YES.
File A defines it (`kargc`/`kargv`), file B references it in cc's `lea_ext`
form (src/compiler/emit.c:146-151 — the template cc uses for `extern` data
under `-S`/`-c`; kiln's `r9_sym` copies the `movw #:lower16:`/`movt
#:upper16:` pair identically, its tail is kiln's own `adds rD, r9, rD`
shape — cc uses `add.w r0, r9, r1`):

```
	.data                          (A:)
	.global	kargc
	.global	kargv
kargc:
	.byte	0, 0, 0, 0
```
```
	movw	r1, #:lower16:kargc      (B:, the working operand form)
	movt	r1, #:upper16:kargc
	add.w	r0, r9, r1
	ldr	r0, [r0]
```

`as` accepts it; `nm` shows `D kargc` in A and `U kargc` in B; `ld -o out.bin
a.o b.o` links (ld.c:9: a data symbol's value is its object's data base +
value, so the resolved addend is r9-relative). `ld` on B alone refuses loudly:
`ld: undefined symbol: kargc`-class messages exist for every undefined
symbol — the linker-enforced contract holds.

**Q2: what do T2OB data relocations do for an object's OWN data (the
message/oom/trap-string question, spec item 5)?** They resolve to the object's
linked data base: `movw r1, #:lower16:.Ldata+5` / `movt r1, #:upper16:.Ldata+5`
/ `add.w r0, r9, r1` in the second object resolved to **13** (the first
object's 8 data bytes + 5) in the linked image — verified by disassembling
`out.bin` (`movw r1, #13`). This is exactly cc's `dlong` mode (cc.c:268,
src/compiler/emit.c:126-142): when where the data lands is unknown, every
own-data reference carries a relocation instead of a baked immediate.

**Ruling (spec item 5): library objects carry their own message data through
ordinary T2OB data relocations.** `-c` code keeps its own copies of the oom/
bounds/fit strings in its own `.data` (self-contained member, no app symbol);
every `.Ldata` reference in `-c` mode uses the `#:lower16:.Ldata+off` /
`#:upper16:.Ldata+off` pair instead of the baked `addw r9, #off`. Only the
argv slots take the app-provides-symbol route (`kargc`/`kargv`), because
they must name the APP's save words, not the member's own bytes.

**Q3: DCUR/DGROW stay baked.** A `push`-using library fn compiled with the
grow path references ONLY `addw rX, r9, #0`/`#4` (architectural, kiln.h:131)
plus the caller's Buf header — it addresses the APP image's pool (the first
data object, so its base is r9+0). No relocations, no symbols: `push b, 0`
on a caller `&mut` Buf lifts verbatim, hence it is NOT on the refusal list.

**Q4: `bl` to an undefined name** with no `.global` stamp: `nm` shows
`U name` and `ld` refuses it loudly when nothing defines it
(`ld: undefined symbol: helper (in c.o)`). So `-c` leaves prelude names as
plain undefined references — no stamping emitted for them; the app defines
them from its own image (Task 5's force-mark), not from the archive.

## Task 5 — the app-side runtime face (flag `linkarchive`)

An input path ending in `.o`/`.a` sets `linkarchive` (main.c scans, kiln.h
carries, emit.c reads). Flag ON: emit force-marks the WHOLE prelude (all
four fns; `pnum`/`wscratch` ride the marking of the fns that name them) so
member `bl put_int`s resolve, and lays `kargc:`/`kargv:` labels — globals —
at the very bytes the baked `argcoff`/`argvoff` glue already refers to
(`nm`: `D kargc`/`D kargv`; `ld` links a `lib_ok.o` against such an app,
and refuses loudly — `ld: undefined symbol: kargc (in lib_ok.o)` — against
one compiled without the flag). The app-side glue KEEPS its baked offsets:
the label form is only needed where a name is referenced (the `-c` side),
so when the force-mark leaves the data layout alone the app's instruction
bytes are identical with the flag on and off and the only additions are
the four label/global lines in `.data`. Where the mark does change the
layout the identity relaxes to the restated `.s` law's two wildcards -
wck's case, the flag-on face restoring `wscratch`, shifts every `r9,#imm`
data offset by the withdrawal (HANDOVER `0af.`: `kL\d+` renumbering AND
`r9,#imm` shifts). Flag OFF (every
existing invocation) is byte-identical by construction — probed: the same
argv-naming app compiles identically to the pre-Task-5 binary.

`-c` refusal grown (review addendum A): naming a prelude file-scope static
(`pnum`, `wscratch`) from a `-c` source is refused — it would silently give
the member a private copy in its own `.data`. The legal library face is the
prelude FNS + `kargc`/`kargv` + the member's own code and data
(`tests/libs/lib_static` pins the exact refusal).

The asm-with-archive fixture is a checked-in text `.s` assembled to `.o` by
`check_libs.py` at test time (rebuilt from source every run; a checked-in
binary object would be unreviewable and drift).

## Task 6 — the driver links objects and archives

`kiln [flags] app.kiln [objs/archives...] [-L dir] [-l name] -o out.bin`:
one `.kiln` source (the source-count law now counts SOURCES; a second
`.kiln` meets the reworded refusal, objects and archives are not sources),
every `.o`/`.a` input joins the `ld` line in command-line order after the
app's `.o`, and every `-l` archive joins last (cc's face: objects in order,
then the `-l` archives; `ld` searches archives iteratively itself).

**`-l` resolution (implemented, documented here as required):** `-l NAME`
(searched as `libNAME.a`, cc's convention) and `-lNAME`; `-L DIR`/`-LDIR`
add search dirs. Order: each `-L` dir in order, then the current directory,
then kiln's own library directory - `build/lib/` of this tree on the PC
(derived from `/proc/self/exe` the way `toolsdir` is; `build/lib` relative
under `$T2_TOOLS`), `/lib` on the board. Resolution happens right after
`init_tools`, BEFORE any compile: a missing archive refuses with
`kiln: library NAME not found` (cc's order - no work wasted on a typo).

**Stances made loud (the review carries):**
  - `.o`/`.a`/`-l` with `-c`: refused (`-c` compiles a library and links
    nothing). `-l` with `-S`: refused (`-S` writes assembly, no link to
    join). `.o`/`.a` with `-S` stay LEGAL - Task 5's asm-with-archive face
    is exactly that (flag on, no link).
  - A link input that cannot resolve speaks at `ld`: `tests/libs/
    argv_missing` pins the argv hazard's exact two-line refusal, graded
    through BOTH the driver and check_link.py-style direct `ld` over a
    no-flag app image - the pre-Task-6 silent drop is exactly what the
    driver face refuses now (it failed with the WRONG message, naming
    `argz` in the app's tmp object instead of `kargc` in the member).
  - `check_libs.py` stages the link kinds under `build/libs/NAME/` (stable,
    like `check_link.py`'s `build/link/NAME/`): `ld` echoes the object path
    it is given into its message, so a pid-scratch dir could not be pinned.

The removed driver string is `kiln: one source file per program (no
separate compilation)`; the multiset DELTA (all main.c driver strings) is
recorded in the Task 6 commit body.

## Task 7: libt2.a - lifts, split decision, measurements

**Lifts (raw line diffs all EMPTY - bytes and comment columns exact):**
  - `argz` from `mvk.kiln` lines 16-20 (`src/kiln/lib/argz.kiln`)
  - `rec` from `mvk.kiln` 22-26, `msg` from `lsk.kiln` 55-60 (`rec.kiln`)
  - `digits` (the sign-aware `while (t <= -1 || t >= 10)` superset) and
    `pad` from `lsk.kiln` 62-89 (`digits.kiln`)
The audit's "byte-identical" holds for CODE across all copies; the port
files differ only in comment COLUMNS (argz ships two column styles), so the
lift names its source file and takes its bytes as-is. mkdirk's `p2` rename
stays behind: `msg` ships the majority (lsk/cpk/rmdirk/rmk) spelling.

**Split decision: `rec`+`msg` stay ONE member.** `msg` CALLS `rec`, so rec
is live for every msg consumer - a msg-only user drags ZERO dead rec
weight. Measured (bytes): members `argz.o` text 498 / data 119, `rec.o`
424/119, `digits.o` 358/119. Simulating a split (`rec_split.o` text 272 +
`msg_split.o` 152, two members): the msg-only app links to a 6655 B file
(code 3132, data 3503) versus 6535 B (3132/3383) bundled - the split is
120 B WORSE, because every extra -c member drags kiln's 119 B standard
error-string statics plus alignment. `tests/libs/member_split` pins the
law instead: the msg-only image holds `rec.o`'s text and NOT `argz.o`'s or
`digits.o`'s (members_in/members_out), and `twin` holds all three.

**Per-object standard statics (measured, NOT fixed - the compiler is
done):** every `kiln -c` object emits the 119 B error-string data whether
it names it or not; `digits.o` has NO relocation into it (119 B dead in
every pull; `argz.o` references it 4x, `rec.o` 2x). A future -c face could
emit it only when reached, like the prelude's fns. Recorded, untouched.

**The archive's nm face:** `T argz` (argz.o), `T digits T pad` (digits.o),
`T msg T rec` (rec.o); `U kargc U kargv` (argz's `arg` reads the app's
argv slots) and `U put_int` (pad). `print/append_int/put_chunk` do NOT
appear - no member references them; the contract that matters (no member
DEFINES a prelude name; everything it reaches stays undefined for the app
image) holds.

**Force-mark cost of the archive face (Task 5 law, seen in the twin):** an
app linked with an archive input pays the FULL prelude whether it reaches
them or not - and the two `kargc`/`kargv` slot words only under Task 5's
own `needsargs` conjunction (the app's own source naming `argc`/`arg`; the
slots are not unconditional, `linkarchive` only labels slots that already
exist): msg-only 3132/3383 code/data versus its
inline twin's 1096/1192; the full twin 3664/3639 versus 2660/2240. stdout
is byte-identical either way - that is the contract `tests/libs/twin`
pins. Migrations (Tasks 8-11) will see per-port .bin sizes grow; rootfs
budget takes that with them.
