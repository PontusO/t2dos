# Kiln phase 19: the command ports, wave 2 — the OS edits its own filesystem, byte for byte

## Summary

Phase 18 ported the ten read-only commands and wrote down, as fact, what the rest of
the rootfs waits on. Wave 2 cashes the first entry of that list: the seven filesystem
names — `unlink` `rename` `mkdir` `rmdir` `opendir` `readdir` `closedir` — become kiln
builtins, and the five tools that wait on them (`mv rm mkdir rmdir ls`) plus `free` are
ported, under every law phase 18 proved: byte-identical stdout+stderr+rc, goldens
blessed from the C twin only, ports ride beside the C tool as `Xk.bin`, no kernel or
runner change anywhere (the OS already HAS all seven syscalls; what lacks is the NAME
in kiln's table, `src/kiln/main.c`'s `builtins` string).

Recon (this phase, all claims executed or read in place, not assumed):

  - All seven syscalls exist and agree between the two runner, `kernel.ino:815-826`, `host_linux.c:362-390`). `readdir` writes a FIXED
    76-byte `dirent_t` (name[64] + size + isdir + mtime, `sys.h:104`) into the
    caller's buffer. Two runner differences hide in those cases and neither reaches
    this wave's tools: the kernel does NOT skip dot entries where `host_linux` does
    (LittleFS has none, so the trees agree), and `host_linux`'s `opendir` succeeds on
    a FILE where the kernel answers -1 (unreachable here: `ls` and `rm` both `stat`
    before opening).
  - kiln's checker has a compile-time fit rule for exactly this shape — a builtin whose
    `M` position is the LAST argument writes a fixed number of bytes — and it is
    hardcoded to stat's 12 (`check.c:1286-1317`, its own comment: "stat is the only
    such builtin today"). `readdir` is the second member of the family; the rule must
    know 76 for it.
  - The refusal sentence the generalized rule needs ALREADY EXISTS:
    `"argument %d of '%s': %d bytes does not fit the %d byte target"` (`check.c:1329`,
    the counted-position arm). The hardcoded-12 arm renders identically when the size
    rides as an argument, so the pins that quote "the 12 byte target" keep answering
    byte-identically.
  - `emit.c` needs NOTHING: builtin calls emit generically as `sys_call(num, n)`
    (`emit.c:1595-1597`); only pseudo-builtins and exec are special-cased. A bare Buf
    name at an `S` slot and a `&mut` array at a trailing `M` slot are the shapes `open`
    and `stat` already emit. The `emit.c` diff vs `03eeee7` stays EMPTY.
  - Recursion works (grepk's matcher is the shipped proof), so `rm`'s rescan-recursion
    port can be shaped like the C.
  - `host_linux` mocks EVERY `sysinfo` field except console/preempts as one constant
    (`host_linux.c:299`), so `freek` is byte-green on the PC harness even unmasked; the
    `free-digits` mask rides because the BOARD's numbers move (its reason text already
    says so).
  - `ls`'s timestamp prefix: the phase-18 spec called it "a second, separate blocker".
    Recon resolves it: the blocker is only the ZONE (`tzlocal`, a wave-3 name). The
    civil-date arithmetic in `ls.c`'s `stamp()` is pure integer math — provably
    kiln-expressible (the Hinnant civil-from-days chain is `+ - * /` only). The C twin
    renders the zone-adjusted stamp, the port renders the UTC one; where those differ
    is EXACTLY the date field the pre-registered `ls-mtime` mask replaces on BOTH legs
    (`check_ports.py` MASKS, reason "...follow when the fixture tree was written;
    wave 2"). The sentinel `----------` and every other byte are unmasked and graded —
    and grading the sentinel (or `rmdir`'s rc-0 silence, or `ls` of an empty dir) needs
    NEW case vocabulary: git stores neither empty directories nor mtimes (checkout
    stamps everything "now"), so no fixture can produce either today. Two directives
    land in this wave, `check_kiln.py`'s `## mkdir:` being the precedent, applied to
    BOTH legs' fresh trees so nothing is graded on one leg alone:

        ## mkdir: PATH     make an empty directory in the fresh tree
        ## mtime: PATH N   set that path's mtime to N seconds after staging

    so the sentinel's two faces (`N <= MTIME_UNKNOWN`, and the int ceiling) are
    GRADED. Neither is stageable on hardware — no syscall or tool sets a file's mtime
    and `date` only reads the clock — so `mtime:` cases carry the loud `# board:`
    skip, while an empty directory IS stageable on the card (with `mkdir` itself) and
    needs no skip.

## The law

Phase 18's laws 1–5 carry UNCHANGED (byte-identity with harness-blessed goldens; the
awkwardness absorbed IN KILN; no faking when incapable; ports ride beside the C tool;
toolchain binaries not ported). This phase adds three:

6. **Zero new compiler sentences, and the fit rule generalizes by REUSE.** The literal
   multiset stays at 290 BOTH directions. The fixed-write `M` arm extends: a small
   per-builtin byte count (stat 12, readdir 76) joins the existing arm, and readdir's
   refusal rides the ALREADY-EXISTING `%d byte target` sentence (`check.c:1329`),
   byte-for-byte render-identical to today's for stat. No pin that quotes the fit
   message moves. REJECTED: rewriting the hardcoded-12 sentence to the `%d` form —
   it would DELETE a literal the frozen multiset counts and churn the 9 quoting pins
   for zero byte change in what users see.

   The gate is STRICTER than "no new sentence", and this is a trap that passes every
   pin: the audit is a SORTED MULTISET md5 of extracted literals
   (`docs/NOTES-kiln.md:2490,2551-2554`) — duplicates count, and a `"` even inside a
   comment counts. So (a) the generalized arm funnels into the ONE existing print at
   `check.c:1329`, the way phase 18's H1 close rode an existing print site: adding a
   SECOND physical `sprintf` of that same string passes every pin and fails the
   multiset anyway; (b) new checker comments carry NO `"` character; (c) the multiset
   is checked AT THE FIT-ARM COMMIT, not discovered at close-out.

7. **The ABI addition is a table entry, not an emitter feature.** New `builtins`
   entries, names exactly as `sys.h` spells them, contracts from the syscall shapes:
   `unlink:38:S  rename:39:SS  mkdir:40:S  rmdir:41:S  opendir:42:S  readdir:43:iM
   closedir:44:i`. Nothing else enters the table (no `chdir`/`getcwd` — no tool needs
   them; the wave ships what the tools need, measured). `sys.h`, both runners, and
   `cc.c` stay untouched; `src/kiln/main.c`/`check.c` stay inside the cc subset
   (bootstrap: the committed cc and `build/ref/cc` must build kiln unchanged).

8. **`check_ports --board` lands in this wave, as an A/B leg.** On hardware the
   blessed PC goldens are NOT the oracle: directory iteration order follows the
   filesystem (ext4 here, LittleFS there), so a golden could bake an order the card
   never produces. The board leg therefore compares the C tool against its port ON
   THE BOARD — same fresh fixture tree, three receipts (stdout, stderr, rc) compared
   byte-for-byte — over the WHOLE matrix (wave-1's 159 cases plus this wave's), with
   the fixture tree re-staged before EVERY leg (`rm -r` the tree, `put` it back:
   several tools mutate it, and A/B needs identical inputs). Skips are LOUD in the
   report, each with its reason: the 18 spawn-budget/long-path cases marked `# board:`
   (phase 18's carve-outs); every `## mtime:` case (no clock or mtime knob on the
   card); and the STDIN family — a tool's stdin on the card is the console only, `sh`
   redirects `>`/`>>` but not `<` (`sh.c:415`), and the binary/NUL-bearing fixtures
   cannot be typed at all: replaying text fixtures as keystrokes would A/B the console
   and the line discipline, not the tool, so the whole stdin family skips and the
   gap is stated. `check_edit --board` (telnet, `tdsession`) is the harness precedent.
   The `--board` stub's "UNSUPPORTED until the close-out phase-leg work lands it" is
   that landing; should the session budget explode, the close-out states exactly
   which subset ran rather than rounding up.

## Scope

Ports (six): `mvk rmdirk mkdirk rmk lsk freek`, ranked by how hard they press the
language, not by ease:

  - `freek` — the cheapest: `sysinfo` is already a name; pays the `digits`/pad family
    (wck's shape) and the record pair. Rides the `free-digits` mask (its reason:
    board heap numbers move; host mocks them constant).
  - `rmdirk` — argv loop + one door; pays `argz` and `msg` (its sentence carries the
    name: `rmdir: %s failed (not empty?)`).
  - `mvk` — two `S` words at one door (`rename`); `mv failed` carries NO name, so mv
    is the `echok` of this wave: record pair only where the usage line needs one.
  - `mkdirk` — the `-p` walk: a 200-byte cap C enforces by ARITHMETIC on argv lengths
    (never by the FS answering), so the port copies the arithmetic, not a buffer;
    interior-`/` NUL-and-restore into a Buf (writek's index-write scheme); `stat` +
    `isdir` (already names); two capped sentences.
  - `rmk` — the wave's `grepk`: option-run parsing, a hand-rolled `strlen`/`strcmp`/
    `strcpy` family (gap 4 grows by one port — recorded), recursion through `&mut`
    Buf parameters (grepk-proven shape), the rescan-first-entry loop (open/readdir/
    close never iterating a mutating dir), the same-name spin guard, the join with
    C's 200-byte arithmetic (its `rm: path too long: %s/%s` is ONE printf = ONE record,
    two names inside one cap), and all three rc classes.
  - `lsk` — opendir/readdir/closedir through a `[byte; 76]` (M is an array, never a
    Buf: `check.c:1290` refuses Bufs there for read, same rule for readdir), the
    dirent decode (name = bytes 0..63 terminated by the first 0 — the strlen world,
    phase-18 gap 2's rule again; size/isdir/mtime = the little-endian int words at 64
    and 68 and 72), the `stamp()` civil-date chain in kiln math (which DOUBLES as wave
    3's measurement that `date.c`'s body is portable), per-line TWO records (stamp and
    the `%8d  %s` line are separate printfs in C — separate caps), the directory
    prefix line, and the `ls-mtime` mask over the one field where port-UTC and
    C-zone may differ.

Cases: the wave adds its cases to `tests/ports/cases/<tool>/` under the existing
harness (plus the two new directives above, which the HDR grammar at
`check_ports.py:97` must grow to accept), goldens blessed from the C legs; every case
whose argv exceeds the kernel spawn budget (words past the 1022-byte family, >15 args,
>256 total bytes —
`kernel.ino:43`) carries the `# board:` marker from day one, and long-name probes that
ride the host long-path quirk likewise. The wave-1 159 cases run untouched.

Also in scope: the readdir fit arm + pins (below), the two case directives and the
`--board` leg, and the gap doc
(`docs/kiln-ports.md` grows a wave-2 section: per port, what kiln lacked and what the
port paid, including what the six new copies of `argz`/`rec`/`msg` add to gap 4's
tally — nine copies shipped in wave 1 (`echok` touches no door), five more from this
wave's argv-reading ports, fourteen by the close; `freek` reads no argv at all and
copies nothing, which is itself the tally's sharpest edge).

Out of scope (recorded, not answered): wave 3 (`date tz`, `tzlocal`/`time`/`tzset`
names, `lsk`'s zone — at which point the `ls-mtime` mask's zone half RETIRES and the
mtime half stays for copy-time variance); source sharing (gap 4); `statp` (phase 18's
ruling stands); shipping policy of which bins the rootfs boots with (owner's).

## Pins and gates

New suite pins (`tests/kiln/`, the phase-18 once-pins' style): readdir accepts a
`[byte; 76]` and a `&mut` over it, refuses a smaller one with the `%d byte target`
sentence quoting the LENT count (exact-render quoted, so a regression to 12 dies),
refuses a Buf at readdir's M (existing sentence), and accepts an `S` bare-Buf word at
each new name (the acceptance half of the ABI rides one pin that COMPILES and runs a
round trip: mkdir/rename/unlink/opendir-readdir-closedir through the real doors under
the PC runner — an executed ABI proof, not just a compile). Parity and suite counts
are RE-COUNTED and stated at close-out (487 + N; every new refusal sentence the suite
quotes is one an existing literal already renders).

Gates, the phase-18 list carried plus its own: `make` green (bootstrap: committed cc +
`build/ref/cc` build kiln; prelude image byte-stable — the table lives in `main.c`,
NOT the prelude, so no golden moves); kiln suite green at its new count, parity
re-counted and stated; `check_ports` green with its zero-mismatch count and its new
case count stated; the bless audit names what moved (only the NEW tools' goldens;
zero movement in the 159 wave-1 goldens — a movement there is a bug, stop); `sh` 9;
`edit-pc` 14 and `editk.bin` `227f09f8` UNCHANGED; `check_ref` 38/0; `.bss` EXACTLY
69880 (the wave adds NO checker storage); the literal multiset 290 both directions;
`emit.c` diff vs `03eeee7` EMPTY; san + soup runs stated with a FRESH seed
(≥ 20261225); rootfs headroom reported before/after (six new bins against
5,878,583 B, the number stated, not discovered on hardware); the selfhost baseline
`kiln.bin` RE-BASELINED with a stated reason (main.c's table grew) and verified on
hardware at the `--selfhost` leg; and the board legs: `check_toolchain.py --selfhost`,
`check_edit.py --board`, and the NEW `check_ports.py --board` (every non-skipped case
A/B byte-identical on the card, skip list printed with reasons), one at a time on
the standing go-ahead.
