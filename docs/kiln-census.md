# kiln census: the 19 unported C tools

Phase 21 Task 6. This document is DATA, not a plan: every row is a measured
fact with a citation (file:line, probe file + exact diagnostic, or a grep
count), and nothing here orders, prices, or proposes any work.

## Method

Inventory. The ported set is the 17 tools with a twin in `src/kiln/apps/`
(cat cmp cp echo edit free grep head hexdump ls mkdir mv rmdir rm tail wc
write, the sources `tools/check_ports.py` APPS compiles). `src/userland/`
holds 36 `.c` tools; the difference is exactly 19 files and matches the list
this census was handed, unchanged: blink date demosrv get make mount nc ping
put rcd rcp reboot rls send sh telnetd tz umount wifi. Two shared libraries
are prerequisites of several tools but are not tools: `src/lib/net.c` (264
lines) and `src/lib/mtab.c` (97 lines).

Per tool, three scans, each feeding one classification family:

  - `syscall`: a kernel surface the C tools call that kiln has not exported.
    The kernel surface is the enum in `sys.h:9-36` (numbers 0-130); what kiln
    exports is the one builtins string at `src/kiln/main.c:61` (write open
    close read seek exit putchar getchar kbhit conctl millis sleep sysinfo
    stat exec unlink rename mkdir rmdir opendir readdir closedir, plus the
    pseudo-builtins argc arg pool reserve at 200-203). A name in a tool that
    is in sys.h but not in that string is a syscall gap; the probe columns
    below confirm the absence at compile time ("no such function X").
  - `libc`: printf/sprintf-family, str*, atoi, malloc/free calls at the cited
    sites, checked against what prelude and libt2 ship: print, append_int,
    put_int, put_chunk (`src/kiln/prelude.kiln`), argz, digits, pad
    (`src/kiln/lib/digits.kiln`), rec, msg (`src/kiln/lib/rec.kiln`), and the
    per-port hand-rolls (e.g. `scmp` at `src/kiln/apps/rmk.kiln:38`).
    malloc and free are excluded from the builtin table on purpose
    (`main.c:29-30`: regions and Bufs own allocation).
  - `language`: a construct the kiln grammar rejects. Grammar of record: the
    keyword list `src/kiln/lex.c:10-20` (let if else while break continue
    return fn byte region in; no for, no switch, no goto, no do, no float)
    and the operator list `src/kiln/lex.c:159-184` (no `?`, no `++`, no
    compound assignment, no `sizeof`); file scope accepts only struct
    definitions, fns and Bufs (`src/kiln/parse.c:1035`, `prelude.kiln:8`);
    containers hold copyable scalars only (`docs/superpowers/specs/2026-11-30-kiln-language-design.md`
    section 5, lines 124-129). `README.md:1510-1601` documents the C subset
    of cc; README does not mention kiln at all (grep -c kiln README.md is 0),
    so this census cites compiler sources and the language spec for grammar.
  - `none`: the construct maps to something kiln has today.

Compile probes. Where a row turns on a question the greps cannot settle, the
smallest kiln program that carries the tool's characteristic construct was written
to `/tmp/opencode/census/probeNAME.kiln` and compiled with
`build/host/kiln -S`. A FAIL is the measured gap (exact diagnostic quoted); a
PASS closes a gap that its absence from table or prelude had made plausible.
The full probe table is below; probe sources reference their tool by file:line
in their own headers.

Verdicts are rungs, deepest blocker wins: PORTABLE NOW (nothing missing
today), LIBT2 AWAY (only helpers are missing: prelude/libt2/builtin-string
edits), NEEDS SYSCALLS (a sys.h number must be added to the builtins string,
possibly with an M-contract driver like stat/readdir), NEEDS LANGUAGE (the
checker must reject something no table edit can fix), KERNEL-BOUND (the
surface is board hardware or a kernel-hosted daemon, not a port concern).

## Probe results

All probes compiled 2026-12-12 with `build/host/kiln` from this branch head.

| probe | carries | result | diagnostic (exact) |
|---|---|---|---|
| probe_sh_token.kiln | sh.c:123-124 word splitter as `[byte; 4096]` read target, dynamic Buf, nested while, break | PASS | - |
| probe_jobbuf.kiln | sh.c:14 `struct job_t jb[8]`, sys.h:99 `char name[32]` as a buf field | FAIL | probe_jobbuf.kiln:7: a struct that owns Bufs does not live in an array yet: nothing fills its elements |
| probe_jobflat.kiln | same job table flattened to scalar fields + names outside | PASS | - |
| probe_symfield.kiln | as.c:39 struct-with-string as `struct Sym { int w; int sect; buf nm; }`, standalone | PASS | - |
| probe_make_vars.kiln | make.c:287-320 var table as file-scope Buf pool + `[int; N]` offsets, nested scan | PASS | - |
| probe_fscope_arr.kiln | make.c:59-71 file-scope fixed arrays (`let counts = [int; 64];` at depth 0) | FAIL | probe_fscope_arr.kiln:4: expected 'fn', got 'let' |
| probe_exec_args.kiln | make.c:671 `exec(cmd[0], nw, cmd)` with 7 words vs the SS*** contract (`main.c:61`) | FAIL | probe_exec_args.kiln:6: 'exec' takes 2 to 5 arguments, this call gives 8 |
| probe_time.kiln | date.c:8 `time(&v)` | FAIL | probe_time.kiln:4: no such function time |
| probe_tzset.kiln | tz.c:76 `tzset("UTC0")` | FAIL | probe_tzset.kiln:4: no such function tzset |
| probe_connect.kiln | lib/net.c:39,49,95 connect/send/recv | FAIL | probe_connect.kiln:7: no such function connect (also :9 send, :10 recv) |
| probe_ping.kiln | ping.c:17 `ping(host, ip)` | FAIL | probe_ping.kiln:5: no such function ping |
| probe_mountat.kiln | umount.c:10 `mountat(name, "", 0, "")` | FAIL | probe_mountat.kiln:3: no such function mountat |
| probe_kill.kiln | sh.c:590 kill (family: spawn 5, yield 6, jobs 7, kill 8, redirect 20, chdir 45, getcwd 46) | FAIL | probe_kill.kiln:5: no such function kill |
| probe_atoi.kiln | put.c:9 atoi | FAIL | probe_atoi.kiln:4: no such function atoi |
| probe_put_wait.kiln | put.c:7-20 fill loop: conctl, kbhit, getchar, millis, write, break | PASS | - |
| probe_fmt_width.kiln | date.c:21,24 `%04d`/`%02d` hand-rolled on put_int + putchar | PASS | - |
| probe_for.kiln | ping.c:15 plain C `for` head | FAIL | probe_for.kiln:5: expected a name, got 'let' |
| probe_fptr.kiln | first-class function value (`let f = twice;`) | FAIL | probe_fptr.kiln:6: no such name 'twice' (also :7 no such function f) |

## The table

LOC is `wc -l`. Syscall citations give the tool line and the sys.h number;
"not in main.c:61" means the name is absent from the builtins string.
printf/str/atoi/malloc counts are grep counts of call sites in the file.
The prose splits sprintf from printf; the libc total counts both through
one substring match and is reproducible per file, from `src/userland`, with:

    p=$(grep -o 'printf *(' F.c|wc -l); st=$(grep -oE 'str(len|cmp|cpy|chr|ncpy|ncmp|cat) *\(' F.c|wc -l)
    a=$(grep -o 'atoi *(' F.c|wc -l); m=$(grep -o 'malloc *(' F.c|wc -l); echo $((p+st+a+m))

| tool | LOC | constructs (citations) | classification | verdict |
|---|---|---|---|---|
| blink | 9 | gpio_mode (blink.c:6, sys.h 96), gpio_write (blink.c:7, sys.h 97), not in main.c:61; atoi x2 (blink.c:5); for (blink.c:7, lex.c:10-20) | syscall 2, libc 2, language 1 | KERNEL-BOUND (GPIO surface) |
| date | 28 | time/localtime (date.c:8, sys.h 105/106, probe_time FAIL), tzset (date.c:9, sys.h 107, probe_tzset FAIL); printf 3 with `%04d`/`%02d`/`%c` (date.c:21,24), strcmp 1 (date.c:7); ternary + `&v` out-param (date.c:8, lex.c:159-184); calendar math is pure int (date.c:10-19) | syscall 3, libc 4, language (sugar) | NEEDS SYSCALLS (format reachability measured: probe_fmt_width PASS) |
| demosrv | 176 | mkpipe (demosrv.c:133-134, sys.h 47), net_status (139, 81), listen (140, 86), accept (158, 87), send (113, 84), yield (165, 6), all not in main.c:61 (probe_kill/probe_connect FAIL); libc sites 21: printf/sprintf (65,90,95,111,127...), strlen (127), atoi (124); struct stat_t st (49) is stat's 12-byte M shape (main.c:46-48): no gap | syscall 6, libc 21 | NEEDS SYSCALLS |
| get | 23 (+net.c 264) | connect (lib/net.c:39, sys.h 83), send (49,53, 84), recv (19,95,108, 85), net_status (71, 81), not in main.c:61 (probe_connect FAIL); sprintf (get.c:13), strchr basename walk (10), strlen (net.c:49) | syscall 4 (shared lib), libc 7 | NEEDS SYSCALLS |
| make | 953 | printf 50 + str 13 call sites (make.c:293-516 passim), no libc equivalent in prelude+libt2; file-scope data segment `int tflag[MAXTARGETS * MAXARGS]` (59), `char *cmd[MAXARGS]` (71): probe_fscope_arr FAIL; exec argv width: up to 32 words (45,649,671) vs contract SS*** = 2 to 5 (main.c:61): probe_exec_args FAIL, widening is the star mechanism `main.c:49-54` describes, a table-string edit; word-walk pointer style, restated as Buf + offsets: probe_make_vars PASS | libc 63, language 2, syscall (table width) 1 | LIBT2 AWAY (argv widening is a builtins-string edit, not compiler work; both cited). probe_fscope_arr FAIL costs make nothing it cannot already carry: its file-scope tables are scalars and char arrays, restated as a Buf pool plus offset arrays (probe_make_vars PASS); the same probe is load-bearing for sh because sh's `jb[MAX_JOBS]` table needs an array of structs that own a name string, which the checker rejects outright (probe_jobbuf FAIL) - which is why sh lands at NEEDS LANGUAGE and make here |
| mount | 41 (+mtab.c 97) | mountat (mount.c:30, sys.h 49), not in main.c:61 (probe_mountat FAIL); printf 11 sprintf 2 str 5 atoi 1 (18-39); mtab.c is open/read/write/str* (exported syscalls + libc) | syscall 1, libc 19 | NEEDS SYSCALLS |
| nc | 32 | listen (nc.c:9, sys.h 86), accept (11, 87), connect (15, 83), recv (19, 85), send (28, 84), not in main.c:61 (probe_connect FAIL); printf 8, atoi 3 (9,10,15), strcmp 1; getchar/kbhit exported | syscall 5, libc 12 | NEEDS SYSCALLS |
| ping | 25 | ping (ping.c:17, sys.h 91), not in main.c:61 (probe_ping FAIL); writes char ip[20] as an out-param (3,17): M contract, the stat/readdir shape exists (main.c:46-48,57-60); printf 6, atoi 1 (9), strcmp 1 (9); for (15, probe_for FAIL) | syscall 1, libc 8, language (sugar) | NEEDS SYSCALLS |
| put | 23 | conctl (put.c:7), kbhit/getchar (16), open (10), write (17), close (20), millis (13,17,18): all exported, fill loop compiles today (probe_put_wait PASS); atoi (9): probe_atoi FAIL; printf 5 with `%d` (8,11,12,21) maps to print + put_int (prelude.kiln:6,30) | libc 6 (5 printf map to exports, atoi is the gap), none 7 syscalls | LIBT2 AWAY |
| rcd | 25 (+net.c) | net stack: net_load (rcd.c:9) is exported file reads; net_ask (17) rides connect/send/recv (net.c:39,49,19): probe_connect FAIL; printf 5 sprintf 1 strlen 2 (9-23) | syscall 4 (shared lib), libc 8 | NEEDS SYSCALLS |
| rcp | 176 (+net.c) | recv direct (rcp.c:82, sys.h 85) + net_ask (19,24): probe_connect FAIL; malloc 2 (78) free 4 (83,106): excluded on purpose (main.c:29-30), the Buf-growth answer exists (prelude.kiln:40-56); `list + k` pointer offset (82): no address arithmetic (spec 5, lines 124-129); stat (33, exported 37); printf 19 sprintf 3 str 22 | syscall 4, libc 46, language (rewrite of the recv target) | NEEDS SYSCALLS |
| reboot | 12 | reboot (reboot.c:9, sys.h 9), not in main.c:61; printf 3, strcmp 1 | syscall 1, libc 4 | KERNEL-BOUND (reset/bootloader surface) |
| rls | 15 (+net.c) | net_ask (rls.c:10) rides connect/send/recv (net.c:39,49,19): probe_connect FAIL; printf 1 sprintf 1 (10) | syscall 4 (shared lib), libc 2 | NEEDS SYSCALLS |
| send | 21 (+net.c) | stat (send.c:9, exported 37); net_ask (13) rides connect/send/recv (net.c:39,49,104-108): probe_connect FAIL; printf 4 sprintf 1 str 2 | syscall 4 (shared lib), libc 7 | NEEDS SYSCALLS |
| sh | 838 | job-control syscalls none exported: spawn (sh.c:623, sys.h 5), yield (627, 6), jobs (19, 7), kill (590, 8), redirect (572, 20), chdir (576, 45), getcwd (155, 46): probe_kill FAIL; `struct job_t jb[MAX_JOBS]` (14) whose sys.h:99 form carries `char name[32]`: probe_jobbuf FAIL (flattened form passes: probe_jobflat PASS); file-scope globals (14 passim): probe_fscope_arr FAIL; pointer-walking expanders (342-420): restated as Buf + integer indices: probe_sh_token PASS; malloc 4 (724,791,796,803) map to regions (main.c:29-30); strchr used as a pointer (243): no pointer values; printf 50 sprintf 7 str 96 atoi 5 | language 2 (checker), syscall 7, libc 162 | NEEDS LANGUAGE (spec 5 lines 124-129 cut; the 7 job-control syscalls are needed on the same row) |
| telnetd | 53 | telnetd (telnetd.c:26,35,47, sys.h 92), not in main.c:61: kernel-hosted daemon toggle; getchar echo loop (9-13) exported; printf 18 str 3 atoi 1 (42,46) | syscall 1, libc 22 | NEEDS SYSCALLS |
| tz | 108 | tzset only (tz.c:76,77,87,92,103; sys.h 107): probe_tzset FAIL (header comment line 3: "tz only talks to it through the tzset syscall"); printf 6 with `%c`/`%02d` (63): probe_fmt_width PASS; sprintf 1 (103), strcmp 2 (92,...); rule arithmetic is pure int (38-68) | syscall 1, libc 9 | NEEDS SYSCALLS |
| umount | 16 | mountat (umount.c:10, sys.h 49): probe_mountat FAIL; /etc/mount edit rides mtab.c (13), exported file syscalls; printf 4 | syscall 1, libc 4 | NEEDS SYSCALLS |
| wifi | 49 | net_join (wifi.c:33, sys.h 80), wifi_save (28,35, 89), net_status (39, 81), net_ip (40, 82), wifi_saved (44, 90), none in main.c:61; radio association and the OTP key store (src/kernel/vault.cpp) sit behind them; printf 13 str 6 | syscall 5, libc 19 | KERNEL-BOUND (radio + key store) |

## Summary

Counts by verdict (19 tools):

| verdict | count | tools |
|---|---|---|
| PORTABLE NOW | 0 | - |
| LIBT2 AWAY | 2 | put (23 LOC), make (953) |
| NEEDS SYSCALLS | 13 | rls, umount, get, ping, date, rcd, send, nc, mount, rcp, demosrv, telnetd, tz |
| NEEDS LANGUAGE | 1 | sh |
| KERNEL-BOUND | 3 | blink, reboot, wifi |

Counts by construct family across the 19 files: syscall gaps hit 17 tools
(18 counting make's exec argv widening; only put needs no syscall-surface
change); 27 distinct sys.h numbers are absent from the builtins string:
5 spawn, 6 yield, 7 jobs, 8 kill, 9 reboot, 20 redirect, 45 chdir, 46 getcwd,
47 mkpipe, 49 mountat, 80 net_join, 81 net_status, 82 net_ip, 83 connect,
84 send, 85 recv, 86 listen, 87 accept, 89 wifi_save, 90 wifi_saved, 91 ping,
92 telnetd, 96 gpio_mode, 97 gpio_write, 105 time, 106 localtime, 107 tzset
(each tool's own subset is in its row). libc hits all 19 tools (put's is
printf 5 + atoi 1); language hits 3 tools with checker-rejected constructs
(sh: probe_jobbuf, probe_fscope_arr; make: probe_fscope_arr, probe_exec_args;
rcp: pointer-offset recv target, rcp.c:82), plus `for`/ternary sugar in
blink, ping, date, which is mechanical, not blocking; none: 0 tools port
byte-parity today without any addition.

Cheapest next, rung-first (LIBT2 AWAY before NEEDS SYSCALLS), LOC-sorted
within each rung (LOC is the tool itself; shared-library cost is named):

1. put, 23 LOC: one libc helper (atoi); the fill loop already compiles
   (probe_put_wait PASS).
2. rls, 15 LOC (+net.c 264): the 4-number net family (81,83,84,85); the
   net.c port, paid once, carries the 5 tools whose transfer rides its
   net_ask helper (get, rcd, rcp, rls, send); nc and demosrv call the same
   syscalls directly (no net.c), and mount includes net.c without calling
   any of its helpers (mount.c:5; zero net_ask/net_connect/net_load sites).
3. umount, 16 LOC: one builtins entry (sys.h 49, probe_mountat names the
   exact absence).
4. get, 23 LOC (+net.c 264): same net family as rls; data-path file syscalls
   exported (get.c:16,17).
5. ping, 25 LOC: one builtins entry (sys.h 91) plus the M-contract out-param
   for the ip string, a shape stat (main.c:46-48) and readdir (57-60) already
   carry; date (28 LOC, sys.h 105/106/107) is sixth, its printf shapes
   measured reachable (probe_fmt_width PASS).

Rung-3 wall, as data. A toolchain rewrite in kiln faces what the toolchain
itself eats and kiln lacks. The toolchain is 4696 lines (`src/compiler/*.c`),
1636 (`assembler/as.c`), 373 (`linker/ld.c`). Grep of its own appetites
against the census families:

  - float: 29 hits, reproducible with `cat compiler/*.c assembler/as.c |
    grep -cE '\bfloat\b'` (per file: expr.c 7, lex.c 7, fp.c 4, emit.c 3,
    cc.c and as.c 2 each, licm/regs/stmt/types 1 each). kiln has no float
    type (keyword list lex.c:10-20; spec section 5: int and byte only) and
    the maths syscalls 112-130 (sys.h:34-36) are not exported. This is a
    language-family wall for cc's float paths and fp.c whole.
  - first-class functions: 0 uses. `grep -hE
    '\(\s*\*\s*[A-Za-z_][A-Za-z_0-9]*\s*\)\s*\(' compiler/*.c assembler/as.c
    linker/ld.c | wc -l` prints 0: the toolchain dispatches with if/else
    chains and numeric opcodes (all `(*` hits elsewhere are pointer
    dereferences), so the probe_fptr FAIL costs a rewrite nothing.
  - switch statements: 0, goto statements: 0, across compiler/*.c,
    assembler/as.c and linker/ld.c (`grep -h 'switch *(' ... | wc -l` and
    `grep -h 'goto ' ... | wc -l`, both 0): kiln's missing keywords
    (lex.c:10-20) are not walls here.
  - structs with string members and struct arenas: as.c:39-52 (`struct Sym {
    char *name; ... }`, `struct Sym *syms` grown by malloc at as.c:116).
    kiln passes the standalone shape (probe_symfield PASS) and fails the
    array shape (probe_jobbuf FAIL); flattening to scalar fields passes
    (probe_jobflat PASS). The census row-level wall for sh is this same cut
    (spec section 5, lines 124-129).
  - file-scope data segments. Definition: a column-0 line that declares a
    global (type `int`/`char`/`float`/`struct T`, then an identifier or `*`,
    then `;`), excluding function prototypes/definitions (the segment before
    the first `;` contains no `(`) and excluding struct type definitions (no
    `{`). One line = one count (a line like `struct Sym *syms; int nsyms;`
    is one). Command, from `src/`:

        grep -hE '^(int|char|float|struct [A-Za-z_][A-Za-z_0-9]*) [A-Za-z_*]' \
          compiler/*.c assembler/as.c linker/ld.c | awk -F';' '$1 !~ /[({]/' | wc -l

    which prints **96** (per file: cc.c 3, emit.c 10, fp.c 2, lex.c 2,
    licm.c 4, opt.c 7, regs.c 13, state.c 38, as.c 11, ld.c 6; `static` is
    used once, as a function at cc.c:136, so none are missed). 8 of the 96
    are array declarations (`T name[...]`). kiln file scope holds only Bufs,
    structs and fns (parse.c:1035; probe_fscope_arr FAIL), so each of these
    96 globals becomes a region array inside one function or a Buf pool
    (probe_make_vars PASS).
  - malloc/free growth: as.c:79-116 (arenas doubled with malloc + sizeof);
    kiln excludes both on purpose (main.c:29-30); reserve/pool are the
    exported growth path (main.c:40-42).
  - sugar the toolchain eats: `++` 127 hits (as.c 119), `sizeof` 9 hits
    (as.c); neither exists in kiln (lex.c:159-184). Mechanical, same class
    as `for`.

## Corrections and honesty notes

  - The 19-tool list handed to this census was verified exact against
    src/userland minus the 17 check_ports twins; no correction.
  - The task prompt pointed at "README.md ... the kiln/BASIC sections". BASIC
    has a section (README.md:1654); kiln does not appear in README.md at all
    (grep -c kiln README.md = 0; Task 7 adds that paragraph). Grammar
    citations therefore go to lex.c/parse.c/spec, and the C-subset citation
    (README.md:1510-1601) is cited only as documentation of cc's subset,
    which these tools are compiled by today.
  - README.md is self-contradictory about `static` in the C subset: it
    documents static storage as supported (README.md:1525-1531, the "Storage
    classes" paragraph) and lists `static` under "Not supported" (1598).
    Recorded because this census cites README for the C subset; it does not
    affect any kiln row (the 19 tools contain 0 static lines).
  - probe counts: 18 probes, 6 PASS, 12 FAIL; every FAIL diagnostic is
    verbatim from build/host/kiln, every PASS emitted .s without output.
    Sources are /tmp/opencode/census/probe*.kiln (uncommitted scratch, not
    part of the repo).
