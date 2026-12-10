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

| tool | kiln lacked / was awkward at | the port paid (kiln L vs C L) | verdict |
|---|---|---|---|
| echo | nothing but argv access | `echok` 18 vs 7; no helpers (no path door, so the bare `arg` copy is the whole contract) | byte-green on 10 cases; the floor price of a kiln tool |
| wc | argv paths (H2), width/padding, atoi-free width rule | `wck` 154 vs 83; `argz`, `digits`, `pad`, `show_line`, the buffered word-count loop, "total" spelled by `push` bytes | byte-green on 12 cases incl. the width-from-total and total-with-failed-file rules |
| cat | argv paths; no way to write a partial buffer except `write(fd, &arr, n)` | `catk` 38 vs 12; `argz` only | byte-green on 10 cases; even the first-failure-stop quirk needs no helper — C's `return 1` is kiln's `exit(1)` |
| head | argv paths; **atoi** (no builtin: `atoi` refuses as `no such function`); option glue | `headk` 108 vs 34; `argz`, `scan` (C atoi over a Buf: blanks, sign, digits), `name` | byte-green on 15 cases; -n N / -N / zero / negative / bad-option and the mid-chunk 197-line cutoff |
| tail | head's list **plus an offset write** — `write` has no offset argument, so `write(1, buf + k, n - k)` cannot be said | `tailk` 137 vs 43; `argz`, `scan`, `name`, and a hand-rolled restart: the chunk tail travels through a scratch Buf via `push` | byte-green on 14 cases; the mid-chunk restart of a 6600-byte file is the shape that costs the extra 94 lines over C |
| cmp | argv paths ×2 at once; no string compare (names live in two Bufs); message assembly without printf | `cmpk` 126 vs 49; `argz`, `say`, `open_file` (region-inside-fn for the stat array), the two-buffer byte loop with line counter and differ-vs-EOF discrimination | byte-green on 14 cases; all three rc classes and the prefix-less differ line verbatim |
| write | argv path; **Buf cannot pop** — the erase backs a length up, but `push` only grows, so the line buffer is `reserve` + index-writes | `writek` 64 vs 23; `argz`, the `reserve(line, 256)` editing scheme, the `"\b \b"` triple as three `putchar`s | byte-green on 8 cases; the DEL-on-empty-line, dot-not-written and 254-cap quirks ride as measured |
| hexdump | **printf formats** (`%06x`, `%02x`): no formatting builtin at all | `hexdumpk` 71 vs 18; `argz`, the 16-byte lowercase digit table (recon's `hex2.kiln` shape), the >= 6-digit width loop, the 3-space pad counters, the ASCII pane | byte-green on 9 cases; the contract receipt (5-byte file, 11 pads, `alph.`) byte-exact |
| grep | **the whole matcher**: no regex, no strcmp, no string borrows for arrays (only Bufs carry length); `icase` cannot be a global (top level is `buf` only, so the flag threads as a parameter) | `grepk` 196 vs 101; `argz`, `low`/`same`/`mh`/`ms`/`mch` — mutual recursion over `&`Buf parameters (recon's `matchbuf.kiln` extended to `. * ^ $`), line building with the 1023 cap, the `\r` skip, the synthesized final line, per-file prefix bookkeeping | byte-green on 27 cases; the rc-2-beats-found and 1023-truncation quirks are the two no-paper-port would survive |
| cp | argv paths; **no strchr, no sprintf** — the directory join (`"%s/%s"`) is a manual basename walk + `push` into a Buf; the S doors need the joined name re-terminated | `cpk` 88 vs 19; `argz`, `keep`-Buf rebuild of `dst`, the byte-wise basename scan | byte-green on 8 cases; see the deviation note below on C's 160-byte join buffer |
| free | heap numbers vary run to run (law 1's mask rule), and the useful names (`sysinfo` fields beyond the mock) are wave 2's | not ported in wave 1; one masked case (`free/digits`, `mask: free-digits`) runs the C binary on both legs — the mask's reason lives in the harness's MASKS table | honest gap, shipped as the wave's ONE masked case: the mask is proven on same-binary bytes before any port rides it |
| statp | not a tool: no source has ever existed in the repository, no consumer | not ported — ruled out of scope by the spec | left alone (an unreferenced binary is nobody's problem to fix in a language phase) |

Twelve rows: the ten wave-1 ports, `free` as the masked-nondeterminism case,
and `statp` as the ruled-out entry. The remaining rootfs tools are waiting
on names, not on syntax: `ls mv rm mkdir rmdir` for the seven
file-mutating/directory syscalls (wave 2), `date tz` for the clock/zone
family (wave 3). Each is a `no such function NAME` refusal (`NAME` ∈
`rename unlink mkdir rmdir opendir readdir closedir time localtime tzset
...`), all 33 probes executed by recon.

## The phase's two named gaps, with receipts

**1. Source sharing: `argz` repeats, because kiln cannot share source.**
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
wave 2's candidate).

**2. The two hazards the ports would have hit silently, pinned.**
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
  - The `cmp`/`grep` `read error` sentences compile and carry C's bytes but
    cannot be cased under `host_linux`: no fixture makes `read(2)` fail on a
    successfully-opened regular file.
  - `write`'s EOF-without-dot spin is the documented C behavior; casing it
    would burn two 30-second harness timeouts to pin a hang, so the pin
    stays in the comment of `write/eof-dot.case` ("a fixture that never
    says . would SPIN FOREVER") and the harness's TIMEOUT rc stands behind
    it if anyone ever tries.
  - `headk tailk cmpk grepk writek` re-express C's `break`/`continue`-heavy
    loops as guarded `if/else` chains (kiln has both keywords, but the C
    loop heads carry `let` state kiln would re-declare); the shapes differ,
    the bytes do not - every such loop is graded against the blessed golden.
