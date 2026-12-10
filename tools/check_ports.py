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

  check_ports.py --pc             the full matrix under qemu-arm/host_linux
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
  check_ports.py --board          accepted and DECLARED UNSUPPORTED until the
                                  close-out's phase-leg work lands the console leg
                                  (check_edit --board's precedent).

Exit status 0 when every case matched its golden bytes.
"""
import glob
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORTS = os.path.join(ROOT, 'tests', 'ports')
CASES = os.path.join(PORTS, 'cases')
FIX = os.path.join(PORTS, 'fixtures')
GOLDEN = os.path.join(PORTS, 'golden')
WORK = os.path.join(ROOT, 'root', 'tmp', 'portsrun')   # the fresh per-leg guest root
HOST = os.path.join(ROOT, 'host_linux')
TIMEOUT_RC = None                   # run_leg's rc for a leg IT killed at 30s:
                                    # None, a value no exit code can forge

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
    if os.path.exists(WORK):
        shutil.rmtree(WORK)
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


def run_leg(host_bin, guest, case):
    """one leg, rc captured directly (a piped echo $? would measure the pipe)"""
    fresh_tree(host_bin, guest, case)
    stdin = (open(os.path.join(FIX, case.stdin), 'rb')
             if case.stdin and case.stdin != 'empty' else open(os.devnull, 'rb'))
    try:
        r = subprocess.run(['qemu-arm', HOST, '-r', WORK, guest] + case.args,
                           stdin=stdin, stdout=subprocess.PIPE,
                           stderr=subprocess.PIPE, cwd=ROOT, timeout=30)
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


def main():
    argv = sys.argv[1:]
    if not argv or ('-h' in argv or '--help' in argv):
        sys.exit(__doc__)
    if '--board' in argv:               # accepted, unsupported: the console leg is
        print('check_ports --board: UNSUPPORTED until the close-out phase-leg work '
              'lands it (check_edit --board is the precedent); run --pc')
        sys.exit(2)                     # the close-out decides its board leg
    bless = '--bless' in argv
    port_override = None
    if '--port' in argv:
        port_override = argv[argv.index('--port') + 1]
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
    if not cases:
        sys.exit('check_ports: no case matched %s' % ' '.join(names))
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
