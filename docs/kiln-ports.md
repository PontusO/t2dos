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
| free | heap numbers vary run to run (law 1's mask rule), and the useful names (`sysinfo` fields beyond the mock) are wave 2's | not ported in wave 1; one masked case (`free/digits`, `mask: free-digits`) runs the C binary on both legs — the mask's reason lives in the harness's MASKS table | honest gap, shipped as the wave's ONE masked case: the mask is proven on same-binary bytes before any port rides it |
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

**4. Source sharing: `argz` repeats, because kiln cannot share source.**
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
per-port inline (`88099f1`); the repetition itself is the gap: what kiln
lacks is a way to share source between programs (library/prelude linkage,
wave 2's candidate). The review round deepened it: `rec` and `msg`, the
record-cap pair, now ship TEN times by the same law for the same reason —
a second identical copy of what sharing would save.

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
