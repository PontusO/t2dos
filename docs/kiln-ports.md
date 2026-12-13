# kiln ports, wave 1 — the gap table as a doc (phase 18)

Every tool the phase put through the language, one row each: what kiln lacked
or found awkward at, what the port PAID (kiln lines vs C lines, every
hand-rolled helper named), and the verdict. The measurements are from the
committed ports (`src/kiln/apps/Xk.kiln`, cases under `tests/ports/cases/`,
goldens blessed from the C tools by `tools/check_ports.py`); where a number
was taken from the recon/builder-check rather than re-measured, it says so.
The law behind all of it: a port is byte-identical or it is not a port
(spec `2026-12-10-kiln-phase18-command-ports-design.md`, law 1); where kiln
is awkward the port absorbs the awkwardness IN KILN (law 4).
The line and case counts include the review-round fixes: every port now
emulates the kernel printf record cap, grep models C's strlen-world NUL
rule, and every argv Buf is reserved to the runner's whole per-word budget
(the three named gaps below; 159 cases run, all byte-green).

| tool | kiln lacked / was awkward at | the port paid (kiln L vs C L) | verdict |
|---|---|---|---|
| echo | nothing but argv access; then the PRINTF RECORD CAP (below) | `echok` 35 vs 7; `rec` (the capped-record writer; no `argz` - no path door) | byte-green on 16 cases; the floor price of a kiln tool, plus the per-arg record boundaries (1022/1023/1024/1025 and the two-arg straddle where the space eats the arg's last byte) |
| wc | argv paths (H2), width/padding, atoi-free width rule; printf records with the name in the MIDDLE | `wck` 174 vs 83; `argz`, `digits`, `pad`, `show_line`, `rec`+`msg` (the capped-record pair), the buffered word-count loop, "total" spelled by `push` bytes | byte-green on 14 cases incl. the width-from-total and total-with-failed-file rules and the long-path message record |
| cat | argv paths; no way to write a partial buffer except `write(fd, &arr, n)` | `catk` 55 vs 12; `argz`, `rec`+`msg` only | byte-green on 11 cases; even the first-failure-stop quirk needs no helper — C's `return 1` is kiln's `exit(1)` |
| head | argv paths; **atoi** (no builtin: `atoi` refuses as `no such function`); option glue; record-capped banners | `headk` 122 vs 34; `argz`, `scan` (C atoi over a Buf: blanks, sign, digits), `rec`+`msg` (the "==> name <==" banner is one record too) | byte-green on 16 cases; -n N / -N / zero / negative / bad-option, the mid-chunk 197-line cutoff, the long-path record |
| tail | head's list **plus an offset write** — `write` has no offset argument, so `write(1, buf + k, n - k)` cannot be said | `tailk` 150 vs 43; `argz`, `scan`, `rec`+`msg`, and a hand-rolled restart: the chunk tail travels through a scratch Buf via `push` | byte-green on 15 cases; the mid-chunk restart of a 6600-byte file is the shape that costs the extra lines over C |
| cmp | argv paths ×2 at once; no string compare (names live in two Bufs); message assembly without printf — and the differ/EOF records carry TWO names plus digits inside one 1023-byte cap | `cmpk` 148 vs 49; `argz`, `rec`+`msg` (the differ line is a `rec` chain with a `num` scratch for digits that may print only part-way), `open_file` (region-inside-fn for the stat array), the two-buffer byte loop with line counter and differ-vs-EOF discrimination | byte-green on 15 cases; all three rc classes and the prefix-less differ line verbatim, the long-name record rc 2 |
| write | argv path; **Buf cannot pop** — the erase backs a length up, but `push` only grows, so the line buffer is `reserve` + index-writes | `writek` 74 vs 23; `argz`, `rec`+`msg`, the `reserve(line, 256)` editing scheme, the `"\b \b"` triple as three `putchar`s | byte-green on 9 cases; the DEL-on-empty-line, dot-not-written and 254-cap quirks ride as measured |
| hexdump | **printf formats** (`%06x`, `%02x`): no formatting builtin at all | `hexdumpk` 86 vs 18; `argz`, `rec`+`msg` (only the not-found sentence is a record worth capping - see gap 1 for why the data pane is not), the 16-byte lowercase digit table (recon's `hex2.kiln` shape), the >= 6-digit width loop, the 3-space pad counters, the ASCII pane | byte-green on 10 cases; the contract receipt (5-byte file, 11 pads, `alph.`) byte-exact, the 1.1 MB pane unmoved |
| grep | **the whole matcher**: no regex, no strcmp, no string borrows for arrays (only Bufs carry length); `icase` cannot be a global (top level is `buf` only, so the flag threads as a parameter); then the NUL rule (gap 2) and the record cap (gap 1) | `grepk` 218 vs 101; `argz`, `rec`+`msg`, `low`/`same`/`mh`/`ms`/`mch` — mutual recursion over `&`Buf parameters (recon's `matchbuf.kiln` extended to `. * ^ $`) now carrying the line's C-string END past every `len`, the per-line NUL scan, line building with the 1023 cap, the `\r` skip, the synthesized final line, per-record capped prints (line, `file:` prefix, count) | byte-green on 43 cases; the rc-2-beats-found and 1023-truncation quirks are the two no-paper-port would survive, plus 8 NUL cases and the record-cap family (eaten newline, two full lines running together, independent per-record caps) |
| cp | argv paths; **no strchr, no sprintf** — the directory join (`"%s/%s"`) is a manual basename walk + `push` into a Buf; the S doors need the joined name re-terminated | `cpk` 102 vs 19; `argz`, `rec`+`msg`, `keep`-Buf rebuild of `dst`, the byte-wise basename scan; `dst` reserved to the doubled word budget (join = word + '/' + word + 0) | byte-green on 9 cases; see the deviation note below on C's 160-byte join buffer |
| free | heap numbers vary run to run (law 1's mask rule), and the useful names (`sysinfo` fields beyond the mock) are wave 2's | not ported in wave 1; one masked case (`free/digits`, `mask: free-digits`) runs the C binary on both legs — the mask's reason lives in the harness's MASKS table | honest gap, shipped as the wave's ONE masked case: the mask is proven on same-binary bytes before any port rides it (wave 2 ports `free` for real — see below) |
| statp | not a tool: no source has ever existed in the repository, no consumer | not ported — ruled out of scope by the spec | left alone (an unreferenced binary is nobody's problem to fix in a language phase) |

Twelve rows: the ten wave-1 ports, `free` as the masked-nondeterminism case,
and `statp` as the ruled-out entry. The remaining rootfs tools are waiting
on names, not on syntax: `ls mv rm mkdir rmdir` for the seven
file-mutating/directory syscalls (wave 2), `date tz` for the clock/zone
family (wave 3). Each is a `no such function NAME` refusal (`NAME` ∈
`rename unlink mkdir rmdir opendir readdir closedir time localtime tzset
...`), all 33 probes executed by recon.

## The phase's named gaps, with receipts

**1. The kernel printf RECORD: 1023 printable bytes, separators die first.**
C's `printf` is `SYS_printf`: the kernel formats into `char fmtbuf[1024]`
and writes `min(l, 1023)` of it (`src/kernel/kernel.ino:81,849`,
`host_linux.c:29,418` - the same rule both runners). kiln's `write()` has
no cap and no records at all, so EVERY printf path whose bytes can reach
1023 must re-derive the cap from the C source's printf STRUCTURE - which
bytes share one `printf` call shares one cap, greedily from the left. The
measured faces (`grep TAIL /m` etc., line = 1019 'k' + TAIL):
a 1023-char matching line prints 1023 bytes and the `"\n"` of
`printf("%s\n")` IS EATEN - two full lines concatenate (2046 bytes, zero
newlines); `printf("%d:")` and `printf("%s:")` are SEPARATE records, so
`-n` costs 1025 not 1026 and the `file:` prefix caps independently; a
1024-byte argv word in `echo` answers 1023 + newline (the trailing
`printf("\n")` is its own record and always survives) and in a later arg
the leading space of `printf(" %s")` rides the record and eats the ARG's
last byte; and `wc: %s: not found\n`-family messages lose the suffix first,
then the colon, then name bytes - C answering exactly 1023 of a
`wc: /p×2048` probe. The ports print through `rec` (write what fits,
return the room) and `msg` (prefix+name+suffix as one capped unit),
re-derived per tool from its C source; `cat head tail cmp write hexdump
cp` were checked there too: their DATA paths are `write`/`putchar`, and
`hexdump`'s pane is dozens of tiny records (`"%06x "`, `" %02x"`) that
cannot reach the cap - which is why the review's 1.1 MB sweep was already
byte-faithful - so only their one-message sentences got `msg`.

**2. The strlen world: a 0 byte ENDS a line's content.**
C's grep holds the line as raw bytes but MATCHES and PRINTS it as a C
string (`match`/`match_here` stop at `!*s`, `printf("%s\n")` stops at the
NUL, `line[len] = 0`); kiln Bufs are length-based, so length was the wrong
model. Executed at the review: line `ab\x00cd`, `grep cd` → C rc 1 silent,
`grepk` rc 0 printing the whole line. The cure is per-line, not per-file:
the bytes are still STORED raw (a NUL spends the 1023-char line cap like
any byte), but matching and printing stop at the first stored 0 - `$`
sees the pre-NUL end, `.*` cannot cross it, a match BEFORE the NUL prints
only the prefix, `printf`'s `"\n"` (part of the format, not of `%s`) still
prints, and `-v` counts the prefix. The synthesized final line obeys the
same rule. The NUL-vs-length split generalizes the H2 `argz` note: H2 is
about argv bytes NOT being terminated when they ENTER a Buf; this one is
about bytes the C twin treats as terminated wherever they meet a C-string
function - both faces of the same missing thing, C strings as a type.
A NUL inside an argv WORD cannot exist (execve splits at NULs) and cannot
be written in a case file, so the pattern side is not cased on either leg.

**3. The argv word budget: what the runner really delivers, measured.**
The ports used to copy argv into a default-1024 static `buf fb`, so
`argz`'s `push b, 0` turned a 1024-byte word into the kiln fit-trap prose
ON STDOUT where the C tool answered normally. The runner's real ceiling
(host_linux, rcs direct, C twin as oracle): argv words of 1023, 1024,
1025, 2047, 2048, 4095, 4096 and 131071 bytes all arrive byte-identically
for every tool; a 131072-byte word dies at `execve` with E2BIG (errno 7)
BEFORE either binary runs - the shared ceiling is 131071 bytes per word
(Linux `MAX_ARG_STRLEN`), and C itself never truncates or dies below it.
Every argv-carrying Buf is now `reserve`d to 131072 (word + argz
terminator; `cpk`'s join target `dst` to 262144: word + '/' + word + 0),
with `clear` after `reserve` where `push` writes (reserve pre-lengths the
Buf; `arg` resets len, `push` does not). The board's own spawn budget is
far smaller - 15 args in 256 bytes total, words past it dropped
(`kernel.ino` `MAX_ARGS`/`ARG_BYTES`) - so 131072 only ever lives in the
runtime pool under the PC harness; nothing reserves it at file scope.

**4. Source sharing: `argz` repeated, because kiln could not share source.
COLLAPSED in phase 20 — the wave-1/wave-2 text below is the state as shipped
then, and "Gap 4 after phase 20" at the end of wave 2's notes is the law.**
The argv contract (H2: `arg(i, b)` copies bytes but does NOT terminate them,
and the path doors read C strings) has a six-line cure — copy, `push 0`,
return the copy length. It lives IN EVERY PORT THAT READS A PATH: nine
copies ship (`wck catk headk tailk cmpk writek hexdumpk grepk cpk`; `echok`
touches no door and skips it), character-identical, 5 code lines plus
comments each. It is NOT in the prelude, and that is measured, not taste:
the builder-check's full-corpus rebuild showed `argz` in `prelude.kiln`
moves **191 of 196 goldens** (controller re-count: 191; 192 of 198 accepted
binaries) — the `needsargs` landmine sets the argv-save preamble when `arg`
is named ANYWHERE in the checked unit, and every prelude function is
checked, so the prelude home taxes every kiln program. The ruling is
per-port inline (`88099f1`); the repetition itself was the gap: what kiln
lacked was a way to share source between programs (library/prelude linkage,
wave 2's candidate; phase 20's `extern fn` + `kiln -c` + driver `-l` is
exactly that way, and the prelude is STILL not a home — the `needsargs` tax
measured here is why the cure is a linked archive, not a prelude name).
The review round deepened it: `rec` and `msg`, the record-cap pair, shipped
TEN times by the same law for the same reason — a second identical copy of
what sharing would save.

**5. The two hazards the ports would have hit silently, pinned.**
H1: a bare STATIC `buf` name at a user function's `&` parameter compiled
clean and SEGFAULTED (rc 139 — the callee reads the header as data). Closed
at the checker in Task 1 (static-only predicate, the existing "this
parameter borrows, pass & or &mut" sentence — zero new compiler sentences);
the pin `h1_static_buf_borrow_l.kiln` EXECUTES the hole's death (refuses at
head; at the parent it compiles and dies rc 139). H2: long-path-then-shorter
-existing-path through one bare `arg` answers `-1` for a file that exists —
pinned as law by `h2_arg_nul_l.kiln` (broken behavior quoted, rc 0, identical
parent and head), and every port above routes argv words through its own
`argz` so no port can re-discover it. The pins stay pinned: they document a
law, they are not to be "fixed" away.

## Deviations and uncased behaviors (stated, not hidden)

  - `cp`'s directory join writes into C's `char dst[160]` via `sprintf` —
    over-long names are undefined behavior IN C (the buffer is global, the
    overflow is silent). The port joins into a growing Buf, so it is never
    WORSE; it is deliberately NOT cased, because the C leg would be
    exercising UB, not a contract.
  - The record-cap emulation is CASED wherever `host_linux` can express
    the input. Existing-file names cannot: one path COMPONENT caps at 255
    bytes, and past ~200 bytes `host_linux`'s `stat` reports long paths as
    DIRECTORIES and its `open` reports them as OPENABLE (both legs, both
    legs' runners — the shared oracle, so no divergence hides behind it).
    The capped records over EXISTING names therefore cannot live in
    `tests/ports/fixtures`; they are PROBED over argv names instead and
    stand on those receipts: the `head` banner (`==> name <==` with a
    1200-byte argv name answering 1051 bytes CAPPED, byte-identical both
    legs), the `wc`/`cp` not-found messages and the `cmp` EOF record over
    long argv names. What has NO capped shape in C: `cp` prints no count
    line at all (its six printfs are usage, not-found and cannot-write),
    and its `cannot write` banner is cap-IMMUNE - `dst` is built by
    `sprintf` into C's global `char dst[160]`, so the names long enough
    to outgrow fmtbuf are exactly the names whose OVERFLOW aborts C
    (measured: rc 134/-6) before any banner prints. `cpk` answers a
    capped banner and rc 1 there - a disclosed NON-CRASHING CHOICE over
    C's UB, not a contract, uncased for the same reason as the join
    bullet above. (An earlier receipt here claimed a capped `cp` banner
    and count line byte-identical both legs; the C binary denies both -
    corrected by the review round that caught it.)
  - The `cmp`/`grep` `read error` sentences compile and carry C's bytes but
    cannot be cased under `host_linux`: no fixture makes `read(2)` fail on a
    successfully-opened regular file.
  - `write`'s EOF-without-dot spin is the documented C behavior; casing it
    would burn two 30-second harness timeouts to pin a hang, so the pin
    stays in the comment of `write/eof-dot.case` ("a fixture that never
    says . would SPIN FOREVER") and the harness's TIMEOUT category stands
    behind it if anyone ever tries — the harness now refuses to BLESS a
    timed-out or signal-dead leg and counts a timeout as its own loud
    non-verdict category (a segfaulted child reports rc < 0 through
    `subprocess`, never the shell-shaped 139, so a death is `rc < 0` and
    ONLY that: `exit(255)` and `exit(124)` arrive as plain verdicts and
    are gradable, measured through the harness's own subprocess call).
  - `headk tailk cmpk grepk writek` re-express C's `break`/`continue`-heavy
    loops as guarded `if/else` chains (kiln has both keywords, but the C
    loop heads carry `let` state kiln would re-declare); the shapes differ,
    the bytes do not - every such loop is graded against the blessed golden.

---

# kiln ports, wave 2 — the filesystem tools (phase 19)

Wave 1's table ended with "waiting on names, not syntax". Phase 19 shipped
the names: seven filesystem syscalls entered kiln's FFI table
(`unlink:38:S rename:39:SS mkdir:40:S rmdir:41:S opendir:42:S readdir:43:iM
closedir:44:i` — every one an existing call-shape (S/SS/iM/i) from the
`getxy` precedent, no new calling convention), and with them the ports of
`ls rm mkdir mv rmdir free`. The laws are unchanged (byte-identical or it
is not a port; awkwardness is absorbed IN KILN); what changed around the
ports is the harness, because the tools now MUTATE the tree: every case
re-stages its fixture before each leg, receipts come from the card's FILES
mechanism rather than console capture, `## mkdir:` lets the fixture-maker
create directories, `## mtime:` declares a case whose dates come from the
runner's clock, and `check_ports.py --board` became the whole-matrix on-card
A/B (spec `2026-12-12-kiln-phase19-filesystem-ports-design.md`). Corpus:
228 cases, all green (224 byte-exact, 4 riding masks: `free-digits` x2 and
`ls-mtime` x2), every pre-war wave-1 golden byte-unmoved.

| tool | kiln lacked / was awkward at | the port paid (kiln L vs C L) | verdict |
|---|---|---|---|
| ls | the directory doors, and `readdir`'s `struct dirent *` return — kiln FFI returns ints, so the name travels as BYTES into a caller-owned Buf, length-capped like everything else; then the date (`time`/`localtime`/`strftime`), and three separate printf records each under its own cap | `lsk` 195 vs 46; `argz rec msg digits pad zpad stamp file_line dir_line list` — `list` is C's `list` walk (readdir CREATION order — C's twin never sorted either, and the goldens prove it), `stamp`/`zpad` is the `strftime` chain (the days-from-civil date math mirrors Hinnant's algorithm token for token, out-of-range stamps rendering the `----------` sentinel), `dir_line`/`file_line`/`msg` are the three caps C has as three `printf`s | byte-green on 15 cases incl. the pinned date stamps graded value-exact (`2023-12-25 00:05`, `2023-11-14 22:13`, `2000-02-29 00:00`, the 2020 carried name nearly filling the line, ...) and both 1023-byte cap FACES C CAN PRESENT (the file line truncating inside the name via a `/.`-padded real path, the not-found sentence capped at 1023 rc 1); the dir-line face is STRUCTURALLY capped below the record by the 64-byte dirent name; see "what a golden's dates mean" below |
| rm | `unlink`; then `lstat`+`S_ISDIR` for the `-r` gate and the recursion — deleting while reading a directory is UB, and C's twin gets away with it by REOPENING after every delete, which the port must follow exactly | `rmk` 165 vs 59; `argz rec msg scmp cpys joinf rm1` — `rm1` is the walk (rescan, unlink-or-recurse in CREATION order, the slash-check after a failed unlink), `scmp` the full-word compare that is the SPIN GUARD (the just-freed entry handed back by a second readdir would loop forever), `cpys` strcpy-through-the-NUL, `joinf` the 200-byte join arithmetic | byte-green on 18 cases incl. the full-tree teardown with C's messages in directory order, the refused directory, and both cap faces (the message, and a name that stops at the `: ` separator — the cap lives in the SEPARATOR's loop, not the prefix's); root is `/`+name like C's join, and the `//` name refuses like C's lstat does |
| mkdir | `mkdir` — and no MODE argument is not a naming problem: the syscall is `mkdir(path)`, exactly as C's tool calls it; then the `-p` parent walk kiln must spell by hand | `mkdirk` 123 vs 47; `argz rec msg mkp` — `mkp` is C's function: the 200-BYTE ARITHMETIC cap first (`mkdir: path too long: NAME`, fires BEFORE any door), trailing-slash strip (empty after strip → usage, C's exact order), `strrchr`-style parent split, recursive ensure-parent, EEXIST-tolerant mkdir; C's `char p[200]` is a Buf reserved to the argv law's 131072 with the 200-cap as a length check, byte-identical outcomes | byte-green on 17 cases: the fused `-px` usage quirk and bare `-p` answering SILENT rc 0 (below), the word-900 sentence riding 948 bytes UNDER the record cap and the word-1100 one CAPPED at 1023, both long-parent faces, bare-`/` and `-p` + `''` |
| mv | `rename` — that was all | `mvk` 42 vs 6; `argz rec` | byte-green on 10 cases; the smallest port in the corpus, and still the full contract (argv copy, record cap on the usage line, three rc classes) |
| rmdir | `rmdir`; otherwise as mv | `rmdirk` 47 vs 6; `argz rec msg` | byte-green on 7 cases; a non-empty dir prints `rmdir: NAME failed (not empty?)` rc 1 and the FIRST failure stops the loop; silence means success; there is NO option parsing at all — `-p` is just a path that fails to remove, printing the same sentence |
| free | the `sysinfo` KINDS (wave 1 shipped `free/digits` masked against the C binary); plus no width formatting for the `%8d` columns | `freek` 46 vs 7; `digits pad` (shared shape with `wck`) — five `sysinfo(kind)` reads and the three lines spelled with `write`+`put_int`, no argz, no record pair (fixed text around numbers; the longest line is 40 bytes — gap 1's rule says nothing to do) | byte-green: `free/digits` (wave 1, unmoved), `free/port-masked` (the port under the `free-digits` mask, numbers pattern-checked), `free/strict` (LITERAL commas only — under the mock both legs answer `sram free    8388608 bytes` and the two sibling lines with `8388608` in every field); the kind mapping is a BOARD-only proof — gap 6 |

`write` keeps the stdin family (10 `## stdin:` cases, PC-only by
construction). With wave 2 every rootfs tool but the clock pair has a
kiln twin; `date tz` wait on the clock/zone names, and `statp` stays the
ruled-out entry.

## What a golden's dates mean on each leg

`ls` prints mtime through `localtime`+`strftime`; kiln has no `tzlocal`
(that is wave 3's naming), so `lsk` renders UTC. On the PC that is not a
divergence — it is the grader: `host_linux` gives BOTH legs the same clock
(the fixture's real mtime), and `check_ports.py` scrubs `TZ` from its whole
process at import, so the C leg's `localtime` is UTC too and the nine
`## mtime:` cases grade the date chain VALUE-EXACT: the stamp cases print
`2023-12-25 00:05`, `2023-11-14 22:13`, `2000-02-29 00:00` (leap),
`2024-03-01 00:00`, `1985-01-01 00:00`, `2000-01-01 00:00`,
`2020-09-13 12:26`, `2009-02-13 23:31` — each cross-checked byte-exact
against an independent UTC computation — while out-of-range stamps
(2100-era future, 1970-era stale, the exact bound at 315532800) render the
`----------` sentinel UNMASKED, one second inside that bound renders the
real earliest date under `mask: ls-mtime`. On the card the two legs never
share a clock (the FILES stamp lands at 1970 — the loader has no mtime to
give; the card's clock reads ~2022; the kernel `stat` answers
`st_mtime = 0`), so every `## mtime:` case is ALSO `# board:` — the whole
date family LOUDLY SKIPS on `--board`: no date face is graded there, by
design.

Two consequences, both handled where they bite. (1) The goldens are
host-dependent by construction — blessed under the scrub, they carry UTC
date bytes; `check_ports.py` scrubs its own process env before anything
runs, so bless and run share exactly the rendering the goldens hold, and a
bless on a TZ-set host cannot drift them. (2) The TZ bug the scrub closes
was demonstrated, not assumed: pre-scrub, `TZ=CET-1CEST,M3.5.0,M10.5.0/3
python3 tools/check_ports.py --bless ls/carried-dates` silently rewrites
the golden on disk (`2023-11-14 22:13` becomes `2023-11-14 23:13`);
post-scrub the same command leaves the file byte-identical.

## Deviations and hazards wave 2 added (stated, not hidden)

  - `mkdir`'s option quirks are C's, KEEPT: the option loop walks every
    char of a fused word, so `-px` sets `-p` on `p` and dies on `x` in the
    SAME scan — usage line `usage: mkdir [-p] dir...`, rc 1, pinned by
    `mkdir/bad-option-after-p`; and a bare `mkdir -p` is SILENT rc 0 (the
    flag is set, no dir word follows, the loop ends). There is no
    argv[1]-precheck quirk and `-p` is never itself an error.
  - `ls`'s root-listing golden (`ls/root-listing`) prints the rootfs in
    readdir (CREATION) order: adding ANY fixture under the listed root
    re-orders it and it must be re-blessed then — the corpus's only
    order-dependent golden, and the reason it carries `mask: ls-mtime`.
  - host `readdir` zero-fills names (`strncpy`), the kernel does not
    (`strlcpy`) — a known runner difference below the visible surface: no
    case can see it (a short name in a directory listing is read only to its
    own bytes) and each leg shares its own runner's fill, so the on-card
    A/B is the only grader of any future reliance on it.
  - host `opendir` succeeds on regular files where the kernel answers -1;
    `ls`/`rm` (both legs) `stat` first, so the difference is unreachable
    through any port.
  - Long path COMPONENTS resolve oddly, and the two runners differ in the
    oddity: `host_linux`'s `stat`/`open` report long paths as directories/
    openables (wave 1's note, which is why one path COMPONENT caps at 255
    for the corpus), while the kernel SILENTLY TRUNCATES the resolved path
    at a component boundary (`kernel.ino:351`, 160-byte path buffer) - it
    does not resolve them to `/`. Multi-component names containing `/.`
    walk C's component loop up to the 1023-byte record cap -
    `mv/moved-name-gone` lands exactly there and PC-grades it. These cap
    faces live in the ARGV print, not the filesystem; the card excludes
    them by its spawn budget (15 args in 256 bytes), so the affected cases
    carry `# board: UNSUPPORTED` and skip loudly on `--board`. One case's
    FIXTURE, not its argv, is card-inexpressible: `rm/join-too-long`'s
    207-byte `## mkdir:` path trips the CARD's `mkdir.bin` own 200-byte
    cap (`mkdir.c:11`) before resolve even matters, so `--board` skips it
    with class `restage-cap` - the tree cannot be staged there at all, and
    the face stays PC-graded.
  - `freek`'s five-kind `sysinfo` mapping is verified ONLY on the board
    (gap 6): the mapping shipped after a byte-check of the kernel's
    `INFO_*` wiring against `free.bin`, because no PC run can see a wrong
    kind.

**Gap 4 after wave 2 — the same gap, bigger numbers (the state phase 20
inherited).** `argz` now ships in
14 of 16 ports (five copies added this wave: `lsk rmk mkdirk mvk rmdirk`;
`freek` reads no argv), `rec` in 15 and `msg` in 13 ports (plus `edit.kiln`
carrying `msg` since wave 1), and `digits`/`pad` a second and third time
beside `wck`'s - where `lsk`'s copy now DIVERGES on purpose (its sizes can
int-wrap negative and `%8d` counts the sign; `wck`'s byte counts and
`freek`'s sysinfo kinds never can; phase 20 lifted precisely `lsk`'s
sign-aware copy into the library as the superset the audit proved identical
to the other two for every input they can see, and ALL per-port sign
copies are gone). The new helpers mostly do NOT repeat —
`scmp cpys joinf mkp rm1` are each one-offs shaped by their C
twins — but `lsk`'s directory walk and `rmk`'s rescan walk want the same
readdir-fill, and `lsk`'s `stamp` chain is a hand-written `strftime` that
every future tool printing a date will want verbatim. What sharing
would save was ~16 identical-shape bodies across 16 programs, and the prelude
is still not a home for them (the `needsargs` tax is unchanged — anything
named there recomputes every program's preamble). Library linkage was
the corpus's clearest named gap.

**Gap 4 after phase 20 — COLLAPSED: the ports share source.** Phase 20
built the missing mechanism (design `c5ec689`, plan `bd6f486`): `extern fn`
(a reference, never a definition — emit gives the name an undefined
`.global` and NO body, so a call can never land in a silent stub),
`kiln -c` (member mode: no entry glue, no pool, allocation refused, the
member's own data referenced through `.Ldata+off` relocations and the
argv slots through the `kargc`/`kargv` symbols the APP image exports when
it links an archive AND names `argc`/`arg` itself (the `needsargs`
conjunction: an app calling the library's `argz` must name argv -
`argv_ok`/`argv_missing` pin both faces), and a driver that links
`.o`, `.a` and `-l` (the app face pulls
the FULL prelude so a member's `bl put_int` resolves against the app
image). What sharing bought: all **48 inline copies** at `bd6f486`
(`argz` 14, `rec` 15, `msg` 13 + `edit.kiln`, `digits` 3, `pad` 3) are
gone from the ports, replaced by **3 library files / 5 helpers** —
`src/kiln/lib/argz.kiln`, `rec.kiln` (the `rec`+`msg` member) and
`digits.kiln` (the sign-aware `digits`+`pad` member) — archived by
plain `make` into `build/lib/libt2.a` (a BUILD artifact: `ar` members
`argz.o rec.o digits.o`, nothing on the rootfs; the board's `-l` dir is
`/lib`). Every one of the **16 port bins is now built `-lt2`**; each app
declares `extern fn` only for what it directly calls — 40 declarations
across the 16 ports (`argz` 14, `msg` 13, `rec` 8, `pad` 3, `digits` 2),
because a port that prints only through `msg` never names `rec` (its
member calls it) and `freek`'s `digits` retired into the one member.
`edit.kiln` stays inline (its `msg` copy is DEFERRED — no `extern`, no
`-lt2`), which is exactly why `root/bin/editk.bin` is byte-UNCHANGED
(`227f09f8...` 37865 B): the no-extern emit face is frozen (the phase's
quiet invariant — programs without `extern fn` emit byte-identical `.s`
at every commit), as is port STDOUT (228 cases byte-green, goldens NEVER
touched). What the collapse does NOT reach: `stamp` and the date chain,
the `scmp cpys joinf mkp rm1` one-offs and the `lsk`/`rmk` readdir-fill
walk — future members by the same route, whenever a second caller wants
them. The price is recorded honestly in the close-out: per-bin rootfs
bytes went UP (+2,177..+4,591 B per port, small ports up to 2.9x; rootfs
total +70,746 B) — source dedup, not binary shrink, was the goal (the
design corrected the draft's shrink claim).

**Member note (phase 22): the `-O` linked face uses `build/lib/libt2o.a`.**
The spec's second probe gate fired on its own numbers (members `kiln -c -O`
are 11.23% suite-wide, 1.86% projected on the linked 16-app `-O` face,
measured -1.54% of linked `.bin` bytes at the task head), so `make` builds
a SECOND archive, `build/lib/libt2o.a`, whose members are the same
`src/kiln/lib/*.kiln` sources built `kiln -c -O`. The plain `libt2.a` and
the plain link faces are byte-frozen and unchanged: every `root/bin` port
still builds `-lt2`. Only the `-O` faces of the PC harnesses pass `-lt2o`
(kiln's `-l` machinery maps `-lNAME` to `build/lib/libNAME.a`):
`check_ports --pc --opt` and `bench_kiln.py`'s `ko` builds. The board legs
do not stage `libt2o.a` - PC-only this phase, explicitly out of scope; a
future board `-O` leg that links it must stage it into the guest's `-l` dir
first. The law-8 pin that `-O` under `-c` is the same transformation the
linked face gets lives in `check_libs.py`'s `direct-cO` leg; the rule-level
attribution of every member diff line is in `docs/NOTES-phase22.md`
("Task 4: members -O shipped").

**6. `sysinfo` has no kind argument — in the oracle.** The syscall carries
a kind on both runners, but `host_linux`'s handler answers `8 << 20` for
EVERY kind except `INFO_CONSOLE`/`INFO_PREEMPTS` (`host_linux.c:299`):
SRAM free, PSRAM total, PSRAM free, disk KB total and disk KB used are the
same number under the mock. A port that maps the kinds wrong — prints the
disk KB where the SRAM bytes belong — passes `--pc` byte-green; only the
card, where the kinds differ, can grade the mapping. `freek` shipped with
its mapping verified against `free.bin` on the board for exactly this
reason, and it is the pattern: any future port that reads more than one
sysinfo kind carries a board leg as part of its definition of done. The
gap is the shared oracle's silence, the same family as the record cap and
the mock clock — the PC grades everything the mock can see, and the wave's
job is to know which numbers the mock cannot see.
