#!/usr/bin/env python3
r"""check_ports - the byte-parity harness for the kiln command ports (phase 18).

Law 1: a port is byte-identical or it is not a port. For every case the C tool and
its kiln port must answer the SAME stdout bytes, the SAME stderr bytes and the SAME
exit code. Nothing is hand-written: --bless runs the C tool and writes the goldens,
and every port leg is compared against those committed bytes (the check_edit model,
not check_kiln's hand-written ## expect: one).

A case is tests/ports/cases/TOOL/NAME.case; '#' comments document what it pins:

  ## tool: wc        the C tool under test (root/bin/TOOL.bin, guest /bin/TOOL.bin):
                     the leg that GENERATES the golden
  ## port: wck       the kiln port (root/bin/PORT.bin, guest /bin/PORT.bin); 'none'
                     runs the C binary on both legs (the mask demo and the
                     C-behavior pins that ride ahead of their port)
  ## args: A B C     argv words after the program path, split on spaces, C escapes
  ## arg: WORD       ONE argv word per line (repeatable, kept in file order with the
                     args: line): an empty value is a real empty argv word, and a
                     value may contain spaces - what ## args: cannot say
  ## stdin: PATH     file under tests/ports/fixtures/ piped to stdin, or 'empty'
                     for /dev/null (default: empty)
  ## mkdir: PATH     repeatable: create this tree-relative directory in the leg's
                     fresh copy before the run - git cannot store an empty dir, so
                     this is how an rmdir-silence case gets one. An existing dir is
                     fine (idempotent); an existing FILE in the way, an empty PATH
                     or a path outside the tree is a LOUD harness error, never a
                     silent skip
  ## mtime: PATH S   repeatable: os.utime the tree-relative PATH (which must exist
                     AFTER the mkdir: staging) to epoch stamp S, both legs - git
                     cannot store an mtime, so this is how the ls sentinel cases
                     drive one. A PATH that is not in the staged tree, or one
                     outside it, is a LOUD harness error, never a silent skip
  ## mask: NAME      a named field mask (see MASKS, each with its reason) applied to
                     BOTH legs' stdout before the compare; stderr and rc never mask
  ## expect: BYTES   hazard pin: run the port leg alone and compare stdout against
                     these bytes (C escapes), stderr empty, rc 0 - for a behavior
                     pinned WITHOUT a C twin (the H2 arg hazard shape)
  # board: WHY       not a ## header: a prose comment to the PC harness AND a skip
                     DIRECTIVE to --board (the spawn-budget and host-quirk carve-
                     outs) - the board classifier lists every marked case by it

Every case, every leg, gets a FRESH copy of tests/ports/fixtures/ as the guest root:
ports mutate the filesystem (cp, write), so no leg may see another's writes. The
## mkdir:/## mtime: directives then stage what git cannot store - empty dirs and
mtimes - into that fresh copy, identically on every leg, before the run. The
leg's binary is copied into that root's bin/, so the case's data lives at its
/data/... paths and the program runs as /bin/NAME.bin. The rc is captured directly
from the process, never through a pipe. A signal death is rc < 0 and ONLY that:
subprocess.run reports a signal-killed child as -N (NEVER the shell-shaped 139 -
that number is how a SHELL prints the death) and the runners pass every guest
exit(n) through as a plain verdict, 124 and 255 included (measured: exit(255)
arrives as 255, exit(124) as 124), so >= 128 is verdict territory, not death.
A segfault is a HOLE escaping the checker and fails LOUDLY even if both legs
died identically - and --bless REFUSES a case whose C or port leg died, never
writing its golden. The harness's own 30-second timeout on a spun leg (run_leg
returns rc None for it - no exit code, since it never answered) is the other
non-verdict: its own loud category, and bless refuses it too.

TZ determinism law (the lsk review, ruling I3): host_linux reads getenv("TZ")
ONCE at startup and its tz offset defaults to UTC (unset), and every date-
bearing golden is blessed under that default. A host that exports a POSIX TZ
string would shift the C leg's date bytes and quietly poison goldens through
--bless (measured: bless ls/dir-dates under TZ=CET-1CEST,... bakes 22:13 ->
23:13 into the golden file), so BOTH PC legs spawn with TZ REMOVED from the
subprocess env (PC_ENV). A zone-NAME value ("Europe/Stockholm") never parses
there and shifts nothing, and until tzlocal reaches the frozen kiln table the
ports render UTC whatever the host says - the scrub protects --bless today
and the ports the moment tzlocal lands.

The --board leg (phase 19). Law 8 of the spec: ON HARDWARE THE BLESSED PC
GOLDENS ARE NOT THE ORACLE - directory iteration order follows the filesystem
(ext4 here, LittleFS there), so a golden could pin an order the card never
produces. The card leg therefore A/Bs: the C tool and its port run against
the same freshly restaged fixture tree and their receipts must match byte
for byte. A listing case whose legs diverge on ORDER is reported as a
failure for a ruling - never papered over with sorting or masking.

Receipts are FILES, never console capture (check_edit --board captures the
console because the editor DRAWS there; nothing here draws): a leg runs
`X <args> > /p/out` then `echo $? > /p/rc`, and both files are fetched raw.
These tools NEVER write fd 2 - every diagnostic is a printf to stdout, the
C convention this project ports unjudged - so card stderr is definitionally
empty and out+rc is the complete receipt set. File fetch dodges the cooked
console entirely: no 0a->0d 0a folding, no glued prompt, and sh prints its
own [exit N, T ms] line only after restoring stdout, so it can never land
inside the redirected bytes.

Per-leg restaging: the fixture tree is re-staged before EVERY leg - cd /,
rm -rf the run dir and the receipts, mkdir the run dir and every fixture
dir, put EVERY fixture file (board.py's put protocol is binary-safe for
the NUL-bearing fixtures), then the case's ## mkdir: dirs built by the
card's own /bin/mkdir.bin, then cd into the run dir. Several tools mutate
the tree (rm -r, mv), and the restage replays an IDENTICAL op sequence per
leg, which is what lets the LittleFS dir order reproduce between the legs.
Every staging command is typed as `cmd ; /bin/echo.bin rc $?` and must
answer rc 0 (sh splits an unquoted ';' at parse time and expands $? per
command at exec - sh.c:675,367): a failing staging op aborts ITS LEG
naming the op, instead of running a leg on a partial tree and making the
case wear the FAIL. The card run dir is /p/run; an argv word starting
with '/' gets it prefixed - the PC legs' guest root is the card's /p/run
- and a relative word rides the cd; a bare '/' stays '/' (the card root
on both legs alike). The kernel resolves every path through a 160-byte
buffer (kernel.ino:649) and kernel.ino:351 then SILENTLY TRUNCATES what-
ever is longer, at the last component boundary that fits - it does not
fail (a path that fits its tool but not the buffer creates what fits and
rc-0s). A TYPED argv word reaching that cap is a DISCLOSURE, not a skip
(mkdir/word-201 today): both legs are handed the SAME bytes, so the A/B
stays valid - but WHICH face the card grades is per case (kernel resolution
vs the tool capping the word by arithmetic before any door, mkdir.c:11) and
the case comment names it; every leg prints the WARN and the summaries
count them. A STAGING op the card cannot express at all - a ## mkdir:
argument at the card mkdir.bin's own 200-byte cap, or a fixture put at the
resolve cap (restage_caps) - is a restage-cap SKIP with its reason, decided
at PLAN time, because N4 turns it into an aborted leg, never a reduced
face. Either way the matrix never implies more was staged than was.
Both binaries per case (root/bin/X.bin and Xk.bin)
- plus the four card tools the restage and receipt mechanism itself runs
(rm, mkdir, echo, hexdump), which ride EVERY subset so a --board ls
sweep cannot restage with the card's stale rm.bin - are refreshed into
the card's /bin once per session, so a sweep grades exactly the bytes
`make` built; --dry-run prints the list. A FAIL (A/B mismatch) dumps all
four fetched receipts verbatim to
/tmp/openseo-dashboards/ports-board/TOOL-NAME.{c,k}.{out,rc} (sanitized)
and names them in the report: the retry restages the tree, and a
listing-ORDER divergence is nowhere near a fixed byte window.

Skips are LOUD with their reason class (the classifier: `# board:` carve-
outs, ## stdin:, ## mtime:, ## port: none, expect pins, argv a typed line
cannot carry, and a staging op the card cannot express (restage-cap) - a
>=160-B TYPED card path is NOT one of them: it is a disclosure, not a
skip) and the rc convention mirrors check_edit --board: exit 0 when
every non-skipped A/B matched, nonzero otherwise; skips never fail a run,
and a leg that never answers is a FAILURE with reason, never a hang.

  check_ports.py --pc             the full matrix under qemu-arm/host_linux
  check_ports.py --pc --opt       the optimized-flag legs (phase 21, both flag
                                  axes since phase 23): for EACH face -
                                  `kiln -O` and `kiln -Os` - every port binary
                                  the selected cases run is rebuilt with that
                                  flag and `... -lt2o` and staged over root/bin
                                  for the run, then restored, and the WHOLE
                                  matrix is graded under it. The goldens are
                                  the plain ones: an optimized face may change
                                  HOW a port works, never WHAT it prints. Both
                                  faces link the same -O archive (phase 22
                                  members gate: build/lib/libt2o.a, members
                                  built kiln -c -O; the archive is not the
                                  flag axis); the plain leg stays -lt2.
                                  Needs `make`.
  check_ports.py --pc NAME ...    only these cases: bare NAME, TOOL/NAME, or TOOL
                                  for the whole tool's directory
  check_ports.py --pc --bless     rewrite the goldens from the C leg into
                                  tests/ports/golden/TOOL/NAME.{stdout,stderr,rc}:
                                  stdout/stderr as the C leg's RAW bytes (a masked
                                  case's golden stores the POST-mask stream - the
                                  mask is idempotent, so the compare re-masks both
                                  sides and the stored bytes are what bless wrote).
                                  Goldens are BLESSED from C only -
                                  hand-writing one is the law-1 violation. A case
                                  whose C or port leg died on a signal or timed out
                                  is REFUSED loudly, its golden left untouched.
  check_ports.py --port X         run the port leg with root/bin/X.bin instead of the
                                  case's port: one case set grades two candidate
                                  binaries against the same C goldens
  check_ports.py --board          the on-card A/B leg (the section above): every
                                  case the classifier runs goes C twin vs port
                                  on fresh card state with their receipts equal;
                                  goldens are NEITHER read NOR written here, so
                                  --bless and --port refuse against --board
  check_ports.py --board --dry-run
                                  print the FULL run/skip decision matrix for
                                  every case plus the restage plan, and touch
                                  NOTHING: no serial, no qemu, no writes. This
                                  is the artifact a close-out board session is
                                  budgeted against.

  check_ports.py --asm [APP]       the phase-20 diff baseline: compile every
                                   port app (all of src/kiln/apps/ except the
                                   deferred edit.kiln, or just the ONE named
                                   APP) with build/host/kiln -S into a temp
                                   file and byte-compare it against
                                   tests/ports/asm/APP.s; a mismatch prints its
                                   unified diff and exits 1. Deterministic: two
                                   runs print the same lines.
  check_ports.py --bless-asm [APP] rewrite those .s baselines from today's
                                   build/host/kiln (all 16 apps, or the ONE
                                   named: a migration task re-blesses its own
                                   port once its moved face has been reviewed,
                                   the other 15 stay the pre-migration baseline)

The --asm leg (phase 20) is the pre-migration .s baseline the library-linkage
migration is reviewed against. It grades the COMPILER only - kiln -S of each
app, no qemu, no fixture staging, no C goldens - so it shares nothing with the
case legs and refuses --board, --bless, --port and --dry-run. The baselines
are blessed by build/host/kiln as it stands, which is why they are blessed
BEFORE any compiler change: every later migration diff is judged against
these exact bytes.

Exit status 0 when every case matched its golden bytes (on --board: when every
non-skipped A/B matched; on --board --dry-run: whenever the matrix is complete;
on --asm: when every graded app's assembly equalled its baseline).
"""
import atexit
import difflib
import glob
import os
import re
import shutil
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORTS = os.path.join(ROOT, 'tests', 'ports')
CASES = os.path.join(PORTS, 'cases')
FIX = os.path.join(PORTS, 'fixtures')
GOLDEN = os.path.join(PORTS, 'golden')
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')
                            # the port SOURCES the --asm leg compiles (the
                            # binaries this file's case legs grade are built
                            # from these by make)
ASM = os.path.join(PORTS, 'asm')
                            # the pre-migration .s baselines (phase 20): one
                            # per port app, kiln -S output, see asm_main
WORK = os.path.join(ROOT, 'root', 'tmp', 'portsrun-%d' % os.getpid())
                            # the fresh per-leg guest root, PID-UNIQUE (MINOR-4):
                            # two check_ports runs in one worktree share root/tmp,
                            # and a shared run dir means one run's fresh_tree
                            # rmtree pulls the tree out from under the other's
                            # leg - an rmtree crash and spurious cat deaths were
                            # both seen that way while an isolated rerun passed
                            # 228/0 twice. cleanup_work() removes THIS run's dir
                            # (and the empty parent it created), nothing else
HOST = os.path.join(ROOT, 'host_linux')
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
                            # the compiler the --asm leg blesses with: the
                            # baseline must be blessed and checked by the
                            # SAME binary, so `make` first if this is stale
TIMEOUT_RC = None                   # run_leg's rc for a leg IT killed at 30s:
                                    # None, a value no exit code can forge
PC_ENV = {k: v for k, v in os.environ.items() if k != 'TZ'}
                                    # the TZ determinism law (docstring): every
                                    # PC leg spawns with TZ REMOVED, so a host
                                    # exporting a POSIX zone cannot shift date
                                    # bytes out from under the UTC-blessed
                                    # goldens (or poison new ones via --bless)

MASKS = {                            # name -> (regex, replacement, reason): each is
    'free-digits': (                 # ONE field, applied to BOTH legs before compare
        rb'[0-9]+', b'N',
        'free prints heap numbers that move between runs of the SAME binary on the '
        'board (host_linux mocks them constant, the board does not); every other '
        'byte of free is stable'),
    'ls-mtime': (
        rb'[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}', b'DATE',
        'ls prints mtimes, which follow when the fixture tree was written; wave 2'),
    'date-clock': (
        rb'[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}', b'CLOCK',
        'every clock field moves per second; wave 3 (the clock names)'),
}

HDR = re.compile(r'^##\s*(tool|port|args|arg|stdin|mkdir|mtime|mask|expect)\s*:\s?(.*)$')


def unescape(s):
    """a header value: C escapes, every other byte as it stands in the file"""
    return s.encode('utf-8').decode('unicode_escape').encode('latin-1')


class Case:
    def __init__(self, path):
        self.file = path
        self.name = os.path.basename(path)[:-len('.case')]
        self.tool = os.path.basename(os.path.dirname(path))
        self.port = None              ## port: (## tool: defaults to the directory)
        self.args = []                ## args:/## arg:, in file order
        self.stdin = None             ## stdin: fixture-relative, or 'empty'
        self.mkdir = []               ## mkdir: dirs staged into the fresh tree
        self.mtime = []               ## mtime: (path, seconds) stamps, staged after
        self.mask = None              ## mask: a MASKS name
        self.expect = None            ## expect: hazard-pin bytes, no C twin
        for ln in open(path):
            m = HDR.match(ln.rstrip('\n'))
            if not m:
                continue
            key, val = m.group(1), m.group(2)
            if key == 'tool':
                self.tool = val
            elif key == 'port':
                self.port = val if val != 'none' else None
            elif key == 'args':
                self.args += [unescape(w) for w in val.split(' ') if w != ''] \
                    if val else []
            elif key == 'arg':
                self.args.append(unescape(val))
            elif key == 'stdin':
                self.stdin = val
            elif key == 'mkdir':
                self.mkdir.append(val)
            elif key == 'mtime':
                w = val.split()
                if len(w) != 2:
                    sys.exit('check_ports: %s: ## mtime: wants PATH SECONDS, got %r'
                             % (path, val))
                try:
                    secs = int(w[1])
                except ValueError:
                    sys.exit('check_ports: %s: ## mtime: SECONDS must be an integer, '
                             'got %r' % (path, w[1]))
                self.mtime.append((w[0], secs))
            elif key == 'mask':
                self.mask = val
            elif key == 'expect':
                self.expect = unescape(val)


def staged_path(case, key, p):
    """a ## mkdir:/## mtime: PATH resolved INSIDE this leg's fresh tree, or a LOUD
    exit: the directives may never stage outside (or escape) the guest root"""
    if not p:
        sys.exit('check_ports: %s/%s: ## %s: empty PATH' % (case.tool, case.name, key))
    full = os.path.normpath(os.path.join(WORK, p))
    if full != WORK and not full.startswith(WORK + os.sep):
        sys.exit('check_ports: %s/%s: ## %s: %s is outside the fresh tree'
                 % (case.tool, case.name, key, p))
    return full


def fresh_tree(host_bin, guest, case):
    """a pristine copy of fixtures/ as the guest root, this leg's binary in bin/,
    then the case's own staging: the ## mkdir: dirs (git cannot store an empty one)
    and the ## mtime: stamps (git cannot store an mtime), identically on every leg"""
    os.makedirs(os.path.dirname(WORK), exist_ok=True)   # root/tmp is gitignored
                                        # scratch another checker may have made
                                        # (or not made) before us
    if os.path.exists(WORK):
        shutil.rmtree(WORK)             # only ever THIS run's pid-suffixed dir
                                        # (MINOR-4): never a sibling's tree
    shutil.copytree(FIX, WORK)
    os.makedirs(os.path.join(WORK, 'bin'), exist_ok=True)
    shutil.copyfile(host_bin, os.path.join(WORK, guest.lstrip('/')))
    for p in case.mkdir:
        try:                                # an existing DIR is fine (idempotent);
            os.makedirs(staged_path(case, 'mkdir', p), exist_ok=True)
        except (FileExistsError, NotADirectoryError):
            sys.exit('check_ports: %s/%s: ## mkdir: %s: a FILE is in the way'
                     % (case.tool, case.name, p))
    for p, secs in case.mtime:              # after ALL staging: mtime: may name a
        f = staged_path(case, 'mtime', p)   # mkdir: dir just created
        if not os.path.exists(f):
            sys.exit('check_ports: %s/%s: ## mtime: %s: not in the staged tree'
                     % (case.tool, case.name, p))
        os.utime(f, (secs, secs))


def cleanup_work():
    """MINOR-4: this run leaves NOTHING of its guest root behind. Only WORK -
    the pid-suffixed dir this process created - is ever removed (a concurrent
    check_ports in the same worktree owns its own portsrun-<pid>), and then the
    parent root/tmp if and only if it is empty now: rmdir refuses a non-empty
    one (another checker's scratch is not ours to touch) and a missing one, so
    both are silently left as they are. Registered with atexit so every exit
    path of the PC legs, the failed ones included, cleans up."""
    shutil.rmtree(WORK, ignore_errors=True)
    try:
        os.rmdir(os.path.dirname(WORK))
    except OSError:
        pass


def run_leg(host_bin, guest, case):
    """one leg, rc captured directly (a piped echo $? would measure the pipe)"""
    fresh_tree(host_bin, guest, case)
    stdin = (open(os.path.join(FIX, case.stdin), 'rb')
             if case.stdin and case.stdin != 'empty' else open(os.devnull, 'rb'))
    try:
        r = subprocess.run(['qemu-arm', HOST, '-r', WORK, guest] + case.args,
                           stdin=stdin, stdout=subprocess.PIPE,
                           stderr=subprocess.PIPE, cwd=ROOT, timeout=30,
                           env=PC_ENV)
    except subprocess.TimeoutExpired:           # a spin (write with an EOF the tool
        return b'', b'', TIMEOUT_RC             # cannot answer): rc None, no verdict
    finally:
        stdin.close()
    return r.stdout, r.stderr, r.returncode


def apply_mask(data, name):
    if not name:
        return data
    rx, rep, _ = MASKS[name]
    return re.sub(rx, rep, data)


def gold_paths(case):
    name = os.path.basename(case.file)[:-len('.case')]
    base = os.path.join(GOLDEN, case.tool, name)
    return base + '.stdout', base + '.stderr', base + '.rc'


# ------------------------------------------------------------------ board leg
# The A/B model is in the docstring (law 8): C twin vs port on an identically
# restaged card tree, receipts fetched from FILES, goldens not in the loop.
# board.py/tdsession are imported ONLY on the live --board path, so importing
# this module and running --pc / --dry-run never opens a port and never needs
# pyserial.

RUNDIR = '/p/run'                     # the card run dir (the PC's longer
                                      # /tmp/portsrun will not fit the card's
                                      # path resolution - see RESOLVE_CAP)
OUTF = '/p/out'                       # the receipts sit OUTSIDE the staged
RCF = '/p/rc'                         # tree, as the PC pipes sit outside the guest
ECHO_RC = '/bin/echo.bin $? > ' + RCF # sh expands $? to the last program's rc -
                                      # UNQUOTED, an echoed '$?' never re-expands
STAGE_WAIT = 10.0                     # board.run() waits: staging ops / a leg
LEG_WAIT = 30.0                       # (the PC legs kill a spin at 30s too)

RESOLVE_CAP = 160                     # the kernel resolves every path through
                                      # char path[160] (kernel.ino:649) and
                                      # kernel.ino:351 appends component by
                                      # component, `if (n + l + 1 >= outsz)
                                      # break;` STOPPING at the last boundary
                                      # that fits: silent TRUNCATION, not an
                                      # error. long_card_paths discloses a TYPED
                                      # word that reaches it (both legs get the
                                      # same bytes, so the A/B holds); restage_-
                                      # caps SKIPS a staging op the card cannot
                                      # express at all
MKDIR_ARG_CAP = 200                   # src/userland/mkdir.c:11 (and the join in
                                      # rm.c:8, the same cap family) caps the path
                                      # ARGUMENT by arithmetic - `strlen(arg) >=
                                      # 200` prints "mkdir: path too long" and
                                      # returns 1 - BEFORE any path reaches the
                                      # kernel's resolve, so a staging ## mkdir:
                                      # word this long is not a REDUCED face: the
                                      # card's own mkdir.bin refuses it, N4 (the
                                      # rc probe) aborts the leg, and the tree
                                      # never stages. restage_caps turns that into
                                      # a loud skip instead of a board-session FAIL
STAGE_PROBE = ' ; /bin/echo.bin rc $?'  # tacked onto every staging command
                                        # (N4): sh splits an unquoted ';' at
                                        # parse time (sh.c:675) and expands $?
                                        # per command AT EXEC (sh.c:367), so
                                        # the echo prints ITS command's own rc
                                        # - and rm/mkdir/cd are silent when
                                        # they work, so 'rc 0' is the only
                                        # answer board_stage accepts
STAGE_BINS = ('echo', 'hexdump', 'mkdir', 'rm')
                                      # the card tools the restage and the
                                      # receipt mechanism themselves run: every
                                      # leg stages with rm+mkdir, fetch decodes
                                      # through hexdump and $? lands through
                                      # echo - they ride EVERY subset (M2), or
                                      # a --board ls sweep silently restages
                                      # with the card's stale rm.bin
FAILDUMP = '/tmp/openseo-dashboards/ports-board'
                                      # a FAIL's receipts are the evidence (N3):
                                      # the retry restages the tree and the
                                      # divergence is gone. Local files only,
                                      # never the card

BOARD_SKIP_CLASSES = ('carve-out', 'expect-pin', 'stdin', 'mtime', 'port-none',
                      'argv-unsafe', 'restage-cap')
                                      # fixed order: the ONE class a skip reports
board = None                          # tools/board.py, bound by board_main
                                      # (check_edit's pattern: lazy, so --pc and
                                      # --dry-run never need pyserial or a port)


def board_carve_out(case):
    """the case's `# board:` marker lines - prose to the PC harness, a skip
    DIRECTIVE to the board leg (spawn budget, host-only quirk, no card clock)"""
    return [ln.rstrip('\n') for ln in open(case.file) if ln.startswith('# board:')]


def console_unsafe(case):
    """argv bytes a TYPED console line cannot carry: ' closes the quote the
    runner wraps every word in; NUL/CR/LF end (or are eaten from) the line;
    Tab and ESC drive readline's completion/cursor keys and 127 is its
    Backspace - all silently rewrite the argv under test. So does any byte
    >= 128 (N1): the console is a cooked, latin-1-ish line discipline, so a
    high byte comes back mangled (and, since board.run sends its command as
    UTF-8, goes out as TWO bytes for one) - the leg would A/B a different argv
    than the case names, silently and identically wrong on both legs.
    None in today's corpus - the guard exists so a future case can never turn
    the console into a silent argv rewriter under test."""
    return [a for a in case.args if b"'" in a
            or any(b < 32 or b > 126 for b in a)]   # 127 (readline Backspace)
                                                    # rides the >= 128 test


def board_skip(case):
    """the classifier, a PURE read of the case file and the fixture tree it
    stages (no hardware, no writes): (reason class, detail) when the card
    cannot A/B this case, None when it can. The fixed order picks the one class
    a multiply-marked case reports - the author's own `# board:` marker is an
    explicit voice and wins over an inferred one."""
    mark = board_carve_out(case)
    if mark:
        return ('carve-out', ' '.join(ln[len('# board:'):].strip() for ln in mark))
    if case.expect is not None:
        return ('expect-pin', 'a hazard pin graded WITHOUT a C twin - the card '
                'leg IS the C-vs-port A/B, so there is nothing to A/B')
    if case.stdin is not None:
        return ('stdin', 'stdin on the card is the console and sh has no "<": '
                'replaying keys would A/B the console, not the tool (and the '
                'binary fixtures are untypeable anyway)')
    if case.mtime:
        return ('mtime', 'no clock or mtime knob on the card: the ## mtime: '
                'stamps cannot be staged there')
    if case.port is None:
        return ('port-none', '## port: none (or no port at all): two C legs '
                'prove a mask on the PC; there is no port to A/B on the card')
    bad = console_unsafe(case)
    if bad:
        return ('argv-unsafe', 'argv bytes a typed console line cannot carry: %r'
                % bad[0][:32])
    caps = restage_caps(case)
    if caps:
        src, path, why = caps[0]
        return ('restage-cap', 'the card cannot stage this tree: %s is a %d-B '
                'card path and %s - every live leg must run that op, so N4 '
                'aborts both legs instead of a reduced face being graded, and '
                'the case is skipped, not failed (its face stays PC-graded)'
                '%s: %s' % (src, len(path), why,
                            '' if len(caps) == 1 else ' (+%d more such op(s))'
                            % (len(caps) - 1), path))
    return None


def shq(w):
    """a word for the card sh: '...' is literal there - no $ expansion, no * ?
    globbing - over the console-safe bytes board_skip has proven quote-free"""
    return "'" + w + "'"


def card_word(a):
    """a PC argv word as the card sees it: a tree-absolute word gets the run
    dir prefixed (the PC legs' guest root is the card's /p/run), a relative
    word rides the cd, a bare '/' stays the card root on both legs alike"""
    w = a.decode('latin-1')
    if w.startswith('/') and w != '/':
        return RUNDIR + w
    return w


def card_effective(w):
    """the path resolve() computes for a typed word: a '/'-prefixed word IS
    it; a relative word's is the /p/run the leg cd'd into, plus it"""
    return w if w.startswith('/') else RUNDIR + '/' + w


def card_cmd(binary, case):
    """this leg's command line: every word quoted, and the argv words land on
    the card as card_word sees them (see there)"""
    return ' '.join([shq(binary)] + [shq(card_word(a)) for a in case.args])


def long_card_paths(case):
    """(source, resolved card path) for this case's TYPED argv words (and the
    ## mkdir: words that still fit the card's mkdir cap) reaching RESOLVE_CAP.
    kernel.ino:351 truncates path RESOLUTION at the component boundary and does
    NOT fail; both legs are typed the SAME bytes, so the A/B stays valid and
    this is a DISCLOSURE (law 8: state exactly what ran), never a skip or a
    failure. WHICH face the card grades is the case's own business and its
    comment names it: a word that reaches a door gets the kernel's reduced
    resolution, while a tool that caps the word by ARITHMETIC before any door
    (mkdir.c:11 / rm.c:8 - mkdir/word-201 is that case: the 201-byte word trips
    C's own 200-byte cap on BOTH runners, so the FULL face grades) sees no
    truncation at all. A staging op the card cannot express is not here:
    restage_caps skips that case instead of disclosing it."""
    out = []
    for p in case.mkdir:
        cp = RUNDIR + '/' + p
        if RESOLVE_CAP <= len(cp) < MKDIR_ARG_CAP:
            out.append(('## mkdir: %s' % p, cp))   # the expressible band: the
            # card's mkdir.bin takes the word and resolve() shortens it - the
            # same reduced tree on both legs. Past MKDIR_ARG_CAP there is no
            # tree at all, which is a skip (restage_caps), not a disclosure
    for a in case.args:
        w = card_effective(card_word(a))
        if w != '/' and len(w) >= RESOLVE_CAP:
            out.append(('argv %r' % a[:32], w))
    return out


def restage_caps(case):
    """(src, path, why) for every op of THIS case's restage plan (the very ops
    restage_plan emits, so the answer is decided at PLAN time and --dry-run
    prints it) that a live board leg MUST execute but the card CANNOT express:

      - a ## mkdir: word, or a shared fixture dir, whose prefixed card path
        reaches the card mkdir.bin's own MKDIR_ARG_CAP: mkdir.c:11 caps the
        argument by arithmetic and answers "mkdir: path too long" rc 1 before
        resolve is ever reached, so nothing stages, N4's rc probe aborts the
        leg and the case would wear a board-session FAIL for a limit the card
        can never lift (B1: rm/join-too-long's 207-B staging word);
      - a fixture put whose prefixed card path reaches RESOLVE_CAP: resolve()
        truncates it at the component boundary, so the bytes land at a name the
        case never asked for and the A/B would grade a tree that is not the
        fixture.

    A TYPED argv word is not one of these - it goes to the tool, both legs get
    the same bytes, and long_card_paths discloses it."""
    mkdir_why = ("the card's own /bin/mkdir.bin caps its argument at %d B by "
                 'arithmetic (src/userland/mkdir.c:11) and refuses it rc 1 '
                 'before the %d-B resolve is reached'
                 % (MKDIR_ARG_CAP, RESOLVE_CAP))
    out = []
    for p in case.mkdir:
        cp = RUNDIR + '/' + p
        if len(cp) >= MKDIR_ARG_CAP:
            out.append(('## mkdir: %s' % p, cp, mkdir_why))
    dirs, files = fixture_tree()
    out += [('fixture dir %s' % d, RUNDIR + '/' + d, mkdir_why) for d in dirs
            if len(RUNDIR) + 1 + len(d) >= MKDIR_ARG_CAP]
    out += [('fixture put %s' % f, RUNDIR + '/' + f,
             'kernel.ino:351 truncates the resolution at the component '
             'boundary, so the bytes land at a name the case never named')
            for f in files if len(RUNDIR) + 1 + len(f) >= RESOLVE_CAP]
    return out


def fixture_long_paths():
    """the SHARED restage ops in the EXPRESSIBLE long band - fixture dirs whose
    prefixed card path reaches RESOLVE_CAP but stays under the mkdir cap (every
    case stages them): the same disclosure law as long_card_paths. Fixture puts
    are not here, because a put at the resolve cap stages nothing the case
    named: restage_caps skips every case that stages it (loudly, and there are
    no such fixture paths in the corpus today)"""
    dirs, _ = fixture_tree()
    return [RUNDIR + '/' + d for d in dirs
            if RESOLVE_CAP <= len(RUNDIR) + 1 + len(d) < MKDIR_ARG_CAP]


def disclose(tag, paths):
    """print one WARN line per >=RESOLVE_CAP card path (M1) and return how many
    were disclosed: LOUD on the console before the leg runs, counted in the
    summary like the skips are - never a skip or a FAIL. The claim is exactly
    this (B2): kernel.ino:351 truncates path RESOLUTION at the component
    boundary, and both legs are handed the SAME typed bytes, so the A/B stays
    valid; WHICH face the card grades - the reduced resolution, or the tool's
    own cap firing on the word before any door - is named in the case comment.
    Ops the card cannot express at all never get here: restage_caps skipped the
    case first."""
    for src, path in paths:
        print('WARN %s: %s -> card path %d B >= %d: kernel.ino:351 truncates '
              'path RESOLUTION at the component boundary; both legs are typed '
              'the SAME bytes, so the A/B holds, and which face the card '
              'grades - its reduced resolution, or the tool capping the word '
              'itself before any door - is named in the case comment '
              '(disclosure, not a failure): %s'
              % (tag, src, len(path), RESOLVE_CAP, path))
    return len(paths)


def fixture_tree():
    """(dirs, files) of tests/ports/fixtures/ as tree-relative sorted paths:
    the dirs a card restage must mkdir before any put lands, and the files
    every restage replays in exactly this order - the identical op sequence
    per leg is what lets the LittleFS dir order reproduce between legs"""
    dirs, files = [], []
    for base, sub, names in os.walk(FIX):
        rel = os.path.relpath(base, FIX).replace(os.sep, '/')
        if rel != '.':
            dirs.append(rel)
        files += [rel + '/' + n if rel != '.' else n for n in names]
    return sorted(dirs), sorted(files)


def restage_plan(case):
    """the EXACT op sequence one card leg stages before it runs, mirroring
    fresh_tree(): ('run', cmd) / ('put', local, remote). The receipts are rm'd
    with the tree so a fetch can never read a previous leg's stale bytes.
    Every run op carries STAGE_PROBE, so this is exactly the line the console
    sees - the dry-run artifact budgets the typed length with it."""
    dirs, files = fixture_tree()
    ops = [('run', 'cd /' + STAGE_PROBE),
           ('run', '/bin/rm.bin -rf %s %s %s%s' % (RUNDIR, OUTF, RCF, STAGE_PROBE)),
           ('run', '/bin/mkdir.bin -p ' + shq(RUNDIR) + STAGE_PROBE)]
    if dirs:
        ops.append(('run', '/bin/mkdir.bin -p '
                    + ' '.join(shq(RUNDIR + '/' + d) for d in dirs) + STAGE_PROBE))
    ops += [('put', os.path.join(FIX, f), RUNDIR + '/' + f) for f in files]
    ops += [('run', '/bin/mkdir.bin -p ' + shq(RUNDIR + '/' + p) + STAGE_PROBE)
            for p in case.mkdir]
    ops.append(('run', 'cd ' + RUNDIR + STAGE_PROBE))
    return ops


def plan_text(plan):
    """a plan as printable lines (the dry-run artifact); puts show their
    repo-relative source, not a 90-char absolute path"""
    return ['put %s %s' % (os.path.relpath(op[1], ROOT), op[2])
            if op[0] == 'put' else op[1] for op in plan]


class Latin1Cmd(str):
    """a command (or a put's remote path) for board.py as the BYTES the console
    must see (N1): board.run and board.put do `cmd.encode()`, which is UTF-8,
    so a latin-1 character from card_word's decode - a byte >= 0x80 - would go
    out as TWO bytes and the leg would A/B an argv, or land a put at a path,
    the case never named. This str answers encode() with the raw latin-1 bytes
    the command was built from, so the wire carries exactly the plan's bytes.
    The argv-unsafe guard screens every byte >= 128 out of argv and every
    fixture/dir name in the corpus is ASCII, so a corpus command is pure ASCII
    and the two encodings agree - this is the belt, not the guard."""

    def encode(self, encoding='utf-8', errors='strict'):
        return str.encode(self, 'latin-1')


def board_stage(brd, cmd):
    """one staging command (a restage_plan run op, so it carries STAGE_PROBE):
    its answer must END in 'rc 0'. rc is NOT discarded (N4) - anything else
    (mkdir's or rm's own error line, an rc other than 0, no answer line) is a
    restage that did not stage, and running the leg on that partial tree would
    make the CASE wear a harness FAIL. Raised as a BoardError naming the op it
    travels the existing path: one retry before the FAIL is believed, then a
    loud abort of that leg. The retry-on-BoardError is the check_edit stage_run
    precedent (every staged op is idempotent or preceded by a wipe); a real
    card failure is deterministic and the retry reports it with its reason."""
    try:
        out = brd.run(Latin1Cmd(cmd), STAGE_WAIT)
    except board.BoardError:
        time.sleep(0.5)
        out = brd.run(Latin1Cmd(cmd), STAGE_WAIT)
    if not out or out[-1] != 'rc 0':
        raise board.BoardError('restage op failed (answered %r, not rc 0): %s'
                               % (out[-1:] or 'no output', cmd))


def board_restage(brd, plan):
    for op in plan:
        if op[0] == 'put':
            try:                        # board.py's put already reports its
                brd.put(op[1], Latin1Cmd(op[2]))   # handshake (N4): name the
            except board.BoardError as e:   # failed op too, so the FAIL says
                raise board.BoardError('restage put %s -> %s failed: %s'
                                       % (op[1], op[2], e))   # WHERE the leg
                                        # died (Latin1Cmd: the bytes on the
                                        # wire are the plan's bytes, N1)
        else:
            board_stage(brd, op[1])


def board_leg(brd, binary, case):
    """one card leg: restage, `binary <args> > /p/out`, `echo $? > /p/rc`,
    fetch both raw. Returns (stdout bytes, rc bytes). The rc file is the
    completion proof: sh opened (and so CREATED) the out file before exec,
    so once the rc answers, a fetch 'no data' on out means EMPTY, not
    missing. A board.BoardError - the leg never answered within LEG_WAIT -
    propagates: a timeout is a failure with a reason, never a hang."""
    board_restage(brd, restage_plan(case))
    brd.run(Latin1Cmd(card_cmd(binary, case) + ' > ' + OUTF), LEG_WAIT)
    brd.run(Latin1Cmd(ECHO_RC), STAGE_WAIT)
    try:
        rc = brd.fetch(RCF)             # the completion proof (N4): a fetch
    except board.BoardError as e:       # failure here says WHICH receipt died
        raise board.BoardError('receipt fetch %s failed: %s' % (RCF, e))
    try:
        out = brd.fetch(OUTF)
    except board.BoardError as e:
        if 'no data' not in str(e):
            raise
        out = b''
    return out, rc


def first_diff(want, got):
    """(offset, first 200 B of each side) - the FAIL line's context shows the
    whole front of both receipts, not a fixed window that could miss the very
    entry names an ORDER divergence swapped (N3); the FULL receipts go to
    dump_receipts, and the byte counts ride in the FAIL report itself"""
    n = min(len(want), len(got))
    o = 0
    while o < n and want[o] == got[o]:
        o += 1
    return o, want[:200], got[:200]


def dump_receipts(case, cout, crc, pout, prc):
    """all four fetched receipts, verbatim, under FAILDUMP as
    TOOL-NAME.{c,k}.{out,rc} with TOOL-NAME sanitized for filenames, and the
    {leg.kind: path} map for the FAIL report (N3): the retry restages the
    tree, so this is the only chance to keep the evidence. Local files only;
    the pass path writes nothing."""
    os.makedirs(FAILDUMP, exist_ok=True)
    stem = re.sub(r'[^A-Za-z0-9._-]+', '-', '%s-%s' % (case.tool, case.name))
    paths = {}
    for leg, out, rc in (('c', cout, crc), ('k', pout, prc)):
        for kind, data in (('out', out), ('rc', rc)):
            p = os.path.join(FAILDUMP, '%s.%s.%s' % (stem, leg, kind))
            open(p, 'wb').write(data)
            paths[leg + '.' + kind] = p
    return paths


def board_ab(brd, case):
    """(ok, why): the C twin, then the port, each on its freshly restaged
    tree; receipts byte-for-byte. The case's mask (the one on the card today
    is free-digits) applies to both stdout receipts; the rc receipt compares
    RAW - echo's text of each rc, parsed by nobody. A mismatch dumps the
    receipts first and names the two that diverged: the FAIL is judged after
    the fact, on files, not on a console window (N3)."""
    cout, crc = board_leg(brd, '/bin/%s.bin' % case.tool, case)
    pout, prc = board_leg(brd, '/bin/%s.bin' % case.port, case)
    if apply_mask(cout, case.mask) != apply_mask(pout, case.mask):
        o, w, g = first_diff(apply_mask(cout, case.mask), apply_mask(pout, case.mask))
        p = dump_receipts(case, cout, crc, pout, prc)
        return False, ('stdout differs at byte %d (C %d B, port %d B): '
                       'C %r | port %r | receipts dumped: %s vs %s'
                       % (o, len(cout), len(pout), w, g,
                          p['c.out'], p['k.out']))
    if crc != prc:
        p = dump_receipts(case, cout, crc, pout, prc)
        return False, ('rc differs: C %r, port %r | receipts dumped: %s vs %s'
                       % (crc.strip(), prc.strip(), p['c.rc'], p['k.rc']))
    return True, ''


def board_bins(cases):
    """every card binary the run list needs: the C twin and the port of each
    case, plus STAGE_BINS - the restage engines ride whatever subset was
    chosen (M2: a --board ls sweep that grades with the card's stale rm.bin
    grades bytes `make` did not build). A subset naming rm just dedups:
    these are C tools, their ports ride only when the tool is in the subset,
    via its cases as always. Each exactly once."""
    return sorted({b for c in cases for b in (c.tool, c.port) if b}
                  | set(STAGE_BINS))


def board_main(cases):
    """the live session: serial staging, serial run, raw fetch - the console
    stream itself is never captured, so tdsession is not needed here at all.
    Unreachable board: LOUD exit 1, never a hang (check_edit's convention)."""
    global board
    sys.path.insert(0, os.path.join(ROOT, 'tools'))
    import board                      # lazy: only the live leg needs the port
    decisions = [(c, board_skip(c)) for c in cases]
    for c, sk in decisions:           # the skips print before any hardware is
        if sk:                        # touched: they belong to the matrix, not
            print('SKIP %s/%s (%s: %s)' % (c.tool, c.name, sk[0], sk[1]))
    run = [c for c, sk in decisions if sk is None]
    if not run:                         # an all-skip subset exits 0 WITHOUT
        print('ok: 0 case(s) A/B, %d skipped' % (len(decisions)))
        return 0                        # ever constructing Board() or bins
    bins = board_bins(run)              # (M2): the STAGE_BINS union rides even
                                        # when the subset names no staging tool
    missing = [b for b in bins if not os.path.exists(
        os.path.join(ROOT, 'root', 'bin', b + '.bin'))]
    if missing:
        print('no root/bin/%s.bin, run `make`' % ', root/bin/'.join(missing))
        return 1
    try:
        brd = board.Board()
    except board.BoardError as e:
        print('board.py: %s' % e)
        return 1
    # the deterministic binary refresh (the dry-run plan states it too): the
    # card's rootfs twins are replaced from the PC's root/bin once per session,
    # so a sweep grades exactly the bytes `make` just built.
    for b in bins:
        local = os.path.join(ROOT, 'root', 'bin', b + '.bin')
        print('refresh /bin/%s.bin (%d B)' % (b, os.path.getsize(local)))
        try:
            brd.put(local, '/bin/%s.bin' % b)
        except board.BoardError as e:
            print('board.py: refreshing /bin/%s.bin failed: %s' % (b, e))
            return 1
    print('board %s: %d case(s), %d skipped' % (brd.port, len(run),
                                                len(decisions) - len(run)))
    bad = []
    disclosed = disclose('fixtures', [('shared fixture staging', p)
                                      for p in fixture_long_paths()])
    for c in run:
        tag = '%s/%s' % (c.tool, c.name)
        disclosed += disclose(tag, long_card_paths(c))
        dead = None
        ok, why = False, ''
        for attempt in (1, 2):              # one retry before a divergence is
            try:                            # believed (flaky serial or one
                ok, why = board_ab(brd, c)  # garbled staging retry), logged
            except board.BoardError as e:   # either way; a leg that never
                ok, why = False, 'board: %s' % e    # answered is a FAILURE
            if ok or attempt == 2:          # with its reason, never a hang
                break
            try:                            # the retry runs only on a console
                brd.run('pwd', 3.0)         # proven alive: a ghost aborts the
            except board.BoardError as e:   # sweep instead of feeding it 100
                dead = 'console stopped answering (%s): reset the board' % e
                break
            print('RETRY %s (%s)' % (tag, why))
        print('%s %s%s%s' % ('PASS' if ok else 'FAIL', tag,
                             '' if ok else ' (%s)' % why,
                             '' if not dead else ' - ' + dead))
        if not ok:
            bad.append((tag, why))
        if dead:
            print('check_ports --board: aborting after %s: reset the board '
                  'and run again' % tag)
            return 1
    if bad:
        print('FAIL: %d of %d A/B case(s), %d skipped, %d card-path '
              'disclosure(s); FAIL receipts are dumped under %s'
              % (len(bad), len(run), len(decisions) - len(run), disclosed,
                 FAILDUMP))
        return 1
    print('ok: %d A/B case(s), %d skipped, %d card-path disclosure(s)'
          % (len(run), len(decisions) - len(run), disclosed))
    return 0


def board_dry_run(cases):
    """--board --dry-run: the full decision matrix and the restage plan, built
    from the case files ALONE - board.py is never imported, no port opened, no
    qemu spawned, no file written. The artifact the close-out session budgets
    against, so it prints the per-leg byte and op counts too."""
    print('check_ports --board --dry-run: the full matrix (nothing touched)')
    counts = dict.fromkeys(BOARD_SKIP_CLASSES, 0)
    run_n = 0
    per_tool = {}
    tools = set()
    disclosed = disclose('fixtures', [('shared fixture staging', p)
                                      for p in fixture_long_paths()])
    for c in cases:
        tag = '%s/%s' % (c.tool, c.name)
        sk = board_skip(c)
        tools.add(c.tool)
        if sk is None:
            run_n += 1
            per_tool[c.tool] = per_tool.get(c.tool, 0) + 1
            disclosed += disclose(tag, long_card_paths(c))
            cmd = card_cmd('/bin/%s.bin' % c.tool, c) + ' > ' + OUTF
            print('RUN   %-28s %s' % (tag, cmd))   # never truncated: this is
            # the artifact a board session is budgeted against, and the longest
            # command line is exactly the number it must see (256-B typed lines)
        else:
            counts[sk[0]] += 1
            print('SKIP  %-28s %s: %s' % (tag, sk[0], sk[1]))
    dirs, files = fixture_tree()
    fix_bytes = sum(os.path.getsize(os.path.join(FIX, f)) for f in files)
    run_cases = [c for c in cases if board_skip(c) is None]
    bins = board_bins(run_cases) if run_cases else []
                                        # (M2): the staging engines ride every
                                        # non-empty subset; an all-skip one
                                        # stages nothing, so list nothing
    missing = [b for b in bins if not os.path.exists(
        os.path.join(ROOT, 'root', 'bin', b + '.bin'))]
    print('\nmatrix: %d case(s): %d run, %d skipped'
          % (len(cases), run_n, len(cases) - run_n))
    print('skips by class: ' + ', '.join('%s %d' % (k, counts[k])
                                         for k in BOARD_SKIP_CLASSES))
    print('card-path disclosures: %d op(s) with a card path reaching the %d-B '
          'resolve cap (kernel.ino:351 truncates path RESOLUTION at the '
          'component boundary; both legs are typed the SAME bytes, so the A/B '
          'holds, and which face the card grades - the reduced resolution or '
          'the tool capping the word itself before any door - is named in the '
          'case comment; a staging op the card cannot express is a restage-cap '
          'skip above, not a disclosure: the WARN lines name each disclosure)'
          % (disclosed, RESOLVE_CAP))
    print('run cases per tool: ' + ', '.join('%s %d' % (t, per_tool.get(t, 0))
                                             for t in sorted(tools)))
    print('card run dir %s (cd before each leg; argv words starting with / '
          'prefixed with it; a bare / stays the card root)' % RUNDIR)
    print('receipts: %s and %s, outside the staged tree, fetched raw; card '
          'stderr is definitionally empty (no tool writes fd 2)' % (OUTF, RCF))
    n_run_ops = 4 + (1 if dirs else 0)   # cd /, rm, mkdir run dir, mkdir fixture
    print('restage before EVERY leg: %d + per-case ## mkdir: ops, %d puts '
          '(%d B of fixtures, same order per leg), then cd %s'
          % (n_run_ops, len(files), fix_bytes, RUNDIR))
    print('binaries refreshed into /bin once per session (%d): %s'
          % (len(bins), ', '.join('%s.bin (%d B)'
                                  % (b, os.path.getsize(os.path.join(
                                      ROOT, 'root', 'bin', b + '.bin')))
                                  for b in bins if b not in missing)))
    if missing:
        print('note: the board session REFUSES to start until make has built: %s'
              % ', '.join('root/bin/%s.bin' % b for b in missing))
    if run_cases:                     # one full example plan, the richest
        ex = max(run_cases, key=lambda c: (len(restage_plan(c)), c.tool, c.name))
        print('\nfull restage plan of the richest run case %s/%s:' % (ex.tool, ex.name))
        for line in plan_text(restage_plan(ex)):
            print('  ' + line)
    return 0


# ----------------------------------------------------------------------- asm leg
# The phase-20 diff baseline (docstring): kiln -S of every port app, blessed
# into tests/ports/asm/APP.s or byte-compared against it. Only the compiler's
# output is graded, so nothing here touches the case machinery above.

APP_DEFERRED = ('edit',)    # edit.kiln is deferred out of phase 20 (spec
                            # Non-goals): it gets no baseline, named or not,
                            # so the leg covers the 16 migrating apps


def asm_apps(names):
    """the apps the asm leg grades: every src/kiln/apps/*.kiln except the
    deferred ones, in sorted order; one optional name narrows the leg to that
    single app - that is how a migration task re-blesses its own port against
    the baseline. An unknown or deferred name is LOUD, never a silent empty
    run."""
    apps = sorted(os.path.splitext(os.path.basename(p))[0]
                  for p in glob.glob(os.path.join(APPS, '*.kiln')))
    if not names:
        return [a for a in apps if a not in APP_DEFERRED]
    if len(names) > 1:
        sys.exit('check_ports --asm: name ONE app (or none for all), got %s'
                 % ' '.join(names))
    n = names[0]
    if n in APP_DEFERRED:
        sys.exit('check_ports --asm: %s.kiln is deferred (phase 20 Non-goals), '
                 'it has no .s baseline' % n)
    if n not in apps:
        sys.exit('check_ports --asm: no src/kiln/apps/%s.kiln' % n)
    return [n]


def asm_diff(want, got):
    """the unified diff a failing --asm prints (check_kiln's golden-diff
    shape): baselines are assembly text, decoded leniently so a stray byte
    still shows up in the diff instead of hiding it in an undecodable line"""
    return '\n       '.join(difflib.unified_diff(
        want.decode('utf-8', 'replace').split('\n'),
        got.decode('utf-8', 'replace').split('\n'),
        'baseline', 'kiln -S', lineterm=''))


def asm_main(bless_asm, names):
    """the --asm / --bless-asm leg: compile each app with `kiln -S`. Blessing
    writes straight onto the baseline path; the check compiles into a PID-
    unique scratch under the gitignored root/tmp (removed on every exit path,
    like cleanup_work does for the guest root) and byte-compares, so --asm
    never touches a baseline byte. A kiln that fails to compile an app is a
    FAIL naming stderr - a baseline only ever stores assembly the compiler
    actually answered with, and --bless-asm leaves such an app's old baseline
    untouched."""
    if not os.path.exists(KILN):
        sys.exit('check_ports --asm: %s is not built (make)'
                 % os.path.relpath(KILN, ROOT))
    apps = asm_apps(names)
    tmp = None
    if bless_asm:
        os.makedirs(ASM, exist_ok=True)
    else:
        tmp = os.path.join(ROOT, 'root', 'tmp', 'portsasm-%d' % os.getpid())
        os.makedirs(tmp, exist_ok=True)   # root/tmp is scratch another
                                        # checker may have made (or not) before us
    ok = 0
    fails = []
    try:
        for app in apps:
            out = (os.path.join(ASM, app + '.s') if bless_asm
                   else os.path.join(tmp, app + '.s'))
            r = subprocess.run(
                [KILN, '-S', '-o', out,
                 os.path.relpath(os.path.join(APPS, app + '.kiln'), ROOT)],
                capture_output=True, text=True, cwd=ROOT, timeout=60)
            if r.returncode != 0:
                fails.append((app, 'kiln -S exit %d: %s'
                              % (r.returncode, r.stderr.strip())))
                continue
            if bless_asm:
                ok += 1
                continue
            gold = os.path.join(ASM, app + '.s')
            if not os.path.exists(gold):
                fails.append((app, 'no baseline %s (run --bless-asm first)'
                              % os.path.relpath(gold, ROOT)))
                continue
            want = open(gold, 'rb').read()
            got = open(out, 'rb').read()
            if want == got:
                ok += 1
                print('  ok   %s' % app)
            else:
                fails.append((app, 'assembly differs:\n       %s'
                              % asm_diff(want, got)))
    finally:
        if tmp:
            shutil.rmtree(tmp, ignore_errors=True)
            try:
                os.rmdir(os.path.dirname(tmp))
            except OSError:
                pass                # root/tmp holds another checker's scratch
    for app, why in fails:
        print('  FAIL %s\n       %s' % (app, why))
    if bless_asm:
        print('blessed: %d app(s) -> %s (%d refused)'
              % (ok, os.path.relpath(ASM, ROOT), len(fails)))
    elif fails:
        print('FAIL: %d of %d app(s) differ from %s'
              % (len(fails), len(apps), os.path.relpath(ASM, ROOT)))
    else:
        print('ok: %d app(s)' % ok)
    return 1 if fails else 0


def select_cases(argv, port_override=None):
    """the case files named on the command line (bare NAME, TOOL/NAME or TOOL;
    none = the whole corpus), sorted - the SAME selection for --pc, --board
    and --dry-run, so the dry-run matrix is exactly what a --board sweep runs"""
    cases = sorted(glob.glob(os.path.join(CASES, '*', '*.case')))
    names = [a for a in argv if not a.startswith('--')
             and a != (port_override or '\0')]
    if names:
        def picked(c):
            stem = c[:-len('.case')]
            return any(stem == n or stem.endswith('/' + n)
                       or os.path.basename(os.path.dirname(c)) == n
                       for n in names)
        cases = [c for c in cases if picked(c)]
    return cases


def stage_opt_bins(cases, flag):
    """the --opt leg's builder for ONE flag axis (phase 23: both faces ride it,
    `kiln -O` and `kiln -Os`): rebuild every port binary the selected cases run
    with that flag and stage it over root/bin/PORT.bin; returns the restore
    callable - the caller runs the whole matrix under the staged binaries and
    then restores. The goldens are the plain ones on purpose: the leg's claim
    is the optimized binaries answer the same matrix, so an optimized face can
    only ever change HOW, never WHAT, a port prints. Both faces link the SAME
    build/lib/libt2o.a (phase 22 members gate): the ruling for the split is
    that the archive is not this axis - no second archive."""
    if not os.path.exists(KILN):
        sys.exit('check_ports --opt: no %s, run `make`' % KILN)
    ports = sorted({c.port for c in (cases if isinstance(cases[0], Case)
                                     else [Case(c) for c in cases]) if c.port})
    if not ports:
        sys.exit('check_ports --opt: no port among the selected cases')
    # fresh_tree() rmtree-s WORK before every case, so the staged binaries
    # live in their own pid-suffixed scratch (MINOR-4 law: own dir, own exit)
    tmp = os.path.join(ROOT, 'root', 'tmp', 'portsopt-%d' % os.getpid())
    os.makedirs(os.path.dirname(tmp), exist_ok=True)
    if os.path.exists(tmp):
        shutil.rmtree(tmp)
    os.makedirs(tmp)
    saved = {}
    for p in ports:
        src = os.path.relpath(os.path.join(APPS, p + '.kiln'), ROOT)
        if not os.path.exists(os.path.join(APPS, p + '.kiln')):
            sys.exit('check_ports --opt: no app source %s for port %s' % (src, p))
        out = os.path.join(tmp, p + '.bin')
        # -lt2o: both optimized faces link the -O archive (phase 22 members
        # gate); the plain root/bin builds stay on -lt2, byte-frozen
        r = subprocess.run([KILN, flag, '-o', out, src, '-lt2o'],
                           capture_output=True, text=True, cwd=ROOT)
        if r.returncode != 0:
            sys.exit('check_ports --opt: kiln %s failed on %s: %s'
                     % (flag, src, (r.stdout + r.stderr).strip()))
        dst = os.path.join(ROOT, 'root', 'bin', p + '.bin')
        bak = os.path.join(tmp, p + '.plain')
        if not os.path.exists(dst):
            sys.exit('check_ports --opt: no staged %s to replace (run `make`)' % dst)
        shutil.copy2(dst, bak)
        saved[p] = (dst, bak)
        shutil.copy2(out, dst)
    print('%s leg: %d port binaries staged from kiln %s' % (flag, len(ports), flag))

    def restore():
        for dst, bak in saved.values():
            shutil.copy2(bak, dst)
        shutil.rmtree(tmp, ignore_errors=True)
    return restore


def grade_cases(cases, port_override, bless):
    """run the whole selected matrix once against the CURRENTLY staged
    root/bin - the plain build, or one --opt face's staged binaries - and
    grade every leg against the plain goldens; returns
    (ok, fails, deaths, timeouts). Split out of main() so the --opt leg can
    stage and grade every flag axis exactly the same way (phase 23)."""
    ok = 0
    fails = []
    deaths = []
    timeouts = []
    for cf in cases:
        case = Case(cf)
        tag = '%s/%s' % (case.tool, case.name)
        port_bin = os.path.join(ROOT, 'root', 'bin',
                                (port_override or (case.port or case.tool)) + '.bin')
        c_bin = os.path.join(ROOT, 'root', 'bin', case.tool + '.bin')
        if case.expect is None and not os.path.exists(c_bin):
            fails.append((tag, 'no golden generator: %s is not built (make)'
                          % os.path.relpath(c_bin, ROOT)))
            continue
        if (case.expect is not None or case.port is not None) \
                and not os.path.exists(port_bin):
            fails.append((tag, 'no port binary: %s is not built (make)'
                          % os.path.relpath(port_bin, ROOT)))
            continue
        if case.expect is not None:                 # hazard pin: the port leg alone
            got = run_leg(port_bin, '/bin/' + os.path.basename(port_bin), case)
            want = (case.expect, b'', 0)
        else:
            cout, cerr, crc = run_leg(c_bin, '/bin/%s.bin' % case.tool, case)
            if case.port is None:                   # both legs C: the mask demo and
                pout, perr, prc = run_leg(          # the C-behavior pins ahead of
                    c_bin, '/bin/%s.bin' % case.tool, case)   # their port's wave
            else:
                pout, perr, prc = run_leg(port_bin, '/bin/' +
                                          os.path.basename(port_bin), case)
            got = (apply_mask(pout, case.mask), perr, prc)
            want = (apply_mask(cout, case.mask), cerr, crc)
        void = None
        for rc in (got[2], want[2]):
            if rc is TIMEOUT_RC:               # the harness killed a spun leg: no
                void = (timeouts, 'leg timed out (30s)')   # answer arrived, so there
                break                                    # is nothing to grade
            if isinstance(rc, int) and rc < 0:
                # a signal death is never a verdict, even if both legs died
                # identically: subprocess reports -N for signal N (the shell
                # prints 128+N); every 0..255 the guest exits with IS a verdict
                void = (deaths, 'leg died rc=%r' % rc)
                break
        if void is not None:
            void[0].append(tag)
            if bless:                          # a dead leg blesses NOTHING:
                fails.append((tag,             # no golden for a non-verdict
                              'NOT BLESSED: %s - a hole, not a verdict'
                              % void[1]))
            continue
        if bless and case.expect is None:
            g = gold_paths(case)
            os.makedirs(os.path.dirname(g[0]), exist_ok=True)
            open(g[0], 'wb').write(want[0])
            open(g[1], 'wb').write(want[1])
            open(g[2], 'w').write('%d\n' % want[2])
        if case.expect is None:
            g = gold_paths(case)
            try:
                want = (open(g[0], 'rb').read(), open(g[1], 'rb').read(),
                        int(open(g[2]).read()))
            except (FileNotFoundError, ValueError):
                fails.append((tag, 'no golden (run --bless first)'))
                continue
            want = (apply_mask(want[0], case.mask), want[1], want[2])
        if got == want:
            ok += 1
            print('  ok   %s' % tag)
        else:
            fails.append((tag, 'want rc=%r out=%r err=%r\n'
                             '       got  rc=%r out=%r err=%r'
                          % (want[2], want[0][:96], want[1][:64],
                             got[2], got[0][:96], got[1][:64])))
    return ok, fails, deaths, timeouts


def main():
    argv = sys.argv[1:]
    if not argv or ('-h' in argv or '--help' in argv):
        sys.exit(__doc__)
    dry = '--dry-run' in argv
    if '--asm' in argv and '--bless-asm' in argv:
        sys.exit('check_ports: --asm compares the .s baselines, --bless-asm '
                 'rewrites them - name one')
    if ('--asm' in argv or '--bless-asm' in argv) \
            and ('--board' in argv or '--bless' in argv or '--port' in argv
                 or dry):
        sys.exit('check_ports: the asm leg compiles only - it takes no '
                 '--board, --bless, --port or --dry-run')
    if '--asm' in argv or '--bless-asm' in argv:
        sys.exit(asm_main('--bless-asm' in argv,
                          [a for a in argv if not a.startswith('--')]))
    if '--board' in argv and ('--bless' in argv or '--port' in argv):
        sys.exit('check_ports --board: the card leg is the C-vs-port A/B - it '
                 'has no goldens to bless and no single port to override')
    if '--board' in argv:
        cases = [Case(c) for c in select_cases(argv)]
        if not cases:
            sys.exit('check_ports: no case matched (see --help)')
        sys.exit(board_dry_run(cases) if dry else board_main(cases))
    if dry:
        sys.exit('check_ports: --dry-run is the --board decision matrix - run '
                 '--board --dry-run (the PC legs are --pc)')
    bless = '--bless' in argv
    port_override = None
    if '--port' in argv:
        port_override = argv[argv.index('--port') + 1]
    cases = select_cases(argv, port_override)
    names = [a for a in argv if not a.startswith('--')
             and a != (port_override or '\0')]
    if not cases:
        sys.exit('check_ports: no case matched %s' % ' '.join(names))
    atexit.register(cleanup_work)       # MINOR-4: the pid-suffixed guest root is
                                        # this process's own scratch, and it goes
                                        # with it - every exit path, failures and
                                        # bless refusals included
    if '--opt' in argv:
        if bless:
            sys.exit('check_ports --opt: the optimized legs grade the SAME '
                     'goldens the plain legs do - they bless nothing')
        # both flag axes (phase 23 Task 1): stage and grade the whole matrix
        # once per face - each face's port binaries are built with that kiln
        # flag and link the same libt2o.a (the archive is not the axis), and
        # the SAME plain goldens judge every face: an optimized face may
        # change HOW a port works, never WHAT it prints
        ok = 0
        fails = []
        deaths = []
        timeouts = []
        for face in ('-O', '-Os'):
            restore_opt = stage_opt_bins(cases, face)
            try:
                f_ok, f_fails, f_deaths, f_timeouts = grade_cases(
                    cases, port_override, False)
            finally:
                restore_opt()
            ok += f_ok
            fails += f_fails
            deaths += f_deaths
            timeouts += f_timeouts
    else:
        ok, fails, deaths, timeouts = grade_cases(cases, port_override, bless)
    for tag, why in fails:
        print('  FAIL %s\n       %s' % (tag, why))
    for tag in deaths:
        print('  SIGNAL DEATH in %s: a negative rc is a hole, not a verdict '
              '(subprocess reports -N for signal N)' % tag)
    for tag in timeouts:
        print('  TIMEOUT in %s: a leg the harness killed at 30s never answered, '
              'so it is no verdict' % tag)
    if bless:
        print('blessed: %d case(s) from the C leg -> %s (%d refused)'
              % (ok, os.path.relpath(GOLDEN, ROOT), len(fails)))
    else:
        print('ok: %d case(s), %d fail, %d signal death(s), %d timeout(s)'
              % (ok, len(fails), len(deaths), len(timeouts)))
    sys.exit(0 if not fails and not deaths and not timeouts else 1)


main()
