#!/usr/bin/env python3
"""Differential parity harness for the editor: keystroke scripts replayed against the
C reference editor (root/bin/edit.bin) and, once it exists, the Kiln port (root/bin/
editk.bin). The byte stream IS the definition: the C side's raw stdout, exit code and
post-run data files are blessed as goldens, and the port must later reproduce every
one of them byte for byte. No semantic judgement, no text decoding - raw bytes only.

A case is tests/edit/NAME.txt. Its header lines say how to run it; sibling NAME.<ext>
data files (any extension, none of them .txt) are the files the editor opens:

  ## args: A B C    program arguments. FILE expands to the program-visible path of
                    the first data sibling, RUN to the program-visible run dir.
                    Default: just FILE (and no file argument at all when the case
                    has no data sibling, so `edit` with no args still gets tested).
  ## keys: BYTES    the raw key script sent to stdin, C escapes allowed (\x18 = ^X).
                    The FIRST byte is sacrificial BY CONVENTION: edit's startup
                    ESC[6n cursor-position probe eats the first piped byte (see the
                    quirks below), so every script starts with a throwaway \x00.
                    The harness sends keys raw and compensates for nothing.
  ## timeout: SEC   kill seconds, default 10. On timeout the run is killed and the
                    rc golden records TIMEOUT; stdout accumulated so far is still
                    part of the golden. See quirk 2.
  ## mkdir: NAME    a subdirectory created in the run dir before the run (the
                    dir-error case), visible as RUN/NAME. Repeatable.
  ## skip-4b2: WHY skipped in every mode, with a printed note (a case whose C bytes
                    are not reproducible belongs here, not in a flaky golden).
  ## kiln-pending: skip the PORT leg only - the C leg still verifies in --pc, the
                    port leg prints PENDING instead, --kiln skips the case. A
                    TEMPORARY dial while the port lands in stages (core T5,
                    find/clipboard/indent T6, ^R/EOF T7): the corpus must be at
                    ZERO pending marks by the end of phase 4b1.

Prose comments use a single '#': any line starting '## ' that is not one of the
headers above is a broken header (a typo'd ## tymout: or a misplaced colon) and is
rejected loudly - silently reading it as a comment would surface later as a
confusing run with the wrong keys or a TIMEOUT rc. Header values are right-stripped,
so a stray trailing space or CRLF can never append real key bytes.

The two stdin quirks of edit under qemu/host_linux, REPLICATED not worked around:
  1. term_size() asks the terminal for a cursor-position report (ESC[6n) and takes
     whatever byte arrives first as its answer: the first piped key byte is eaten.
     Hence the sacrificial first byte; scripts must begin with one.
  2. When stdin is exhausted without ^X/^Q the editor hangs forever (getkey polls a
     pipe at EOF, never readable). So every run must end with ^X, or the harness
     kills it at its timeout and the rc golden is TIMEOUT - that IS the defined EOF
     semantics, and both sides must agree on the sentinel (a port that "exits 0 at
     EOF" would break parity just as much as one that prints different bytes).

Goldens under tests/edit/golden/, written by --bless from the C editor only:
  NAME.out        the raw stdout bytes of the run (no decoding, ever)
  NAME.rc         the exit code as text, or TIMEOUT
  NAME.post<i>    the post-run bytes of data sibling #i (sorted by extension), one
                  per sibling, only while the file exists. A port that prints an
                  identical stream but saves a different file is exactly the parity
                  bug this harness exists to catch, and the data is free after a run.

stderr is captured (shown by -v) but deliberately NOT blessed or compared: the spec
pins the stdout streams, so a port emitting extra stderr noise would pass - on
purpose.

  check_edit.py --bless [case ...]     re-run the C editor and rewrite its goldens
  check_edit.py --pc    [case ...]     the C editor must reproduce every golden; if
                                       root/bin/editk.bin exists the port runs the
                                       same scripts against the same goldens
  check_edit.py --kiln  [case ...]     only the port, against the C goldens
  -v prints the commands and what each run returned.

Freshness: the run dir (root/tmp/edittest/NAME, program-visible as /tmp/edittest/
NAME, the same mapping check_kiln uses) is recreated and the data siblings re-copied
before EVERY run of EVERY binary - save scripts mutate the file, so the Kiln side
must start from byte-identical state. Exit status 0 when every case passed.
"""
import glob
import os
import re
import shutil
import signal
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOST = os.path.join(ROOT, 'host_linux')
CBIN = os.path.join(ROOT, 'root', 'bin', 'edit.bin')
KBIN = os.path.join(ROOT, 'root', 'bin', 'editk.bin')
CASES = os.path.join(ROOT, 'tests', 'edit')
GOLDEN = os.path.join(CASES, 'golden')
WORK = os.path.join(ROOT, 'root', 'tmp', 'edittest')   # run dirs; the programs' /tmp
RUNTMP = '/tmp/edittest'
HDR = re.compile(r'^##\s*(args|keys|timeout|mkdir|skip-4b2|kiln-pending)\s*:\s*(.*)$')
verbose = False


def unescape(s):
    """a header value: C escapes, every other byte as it stands in the file"""
    return s.encode('utf-8').decode('unicode_escape').encode('latin-1')


class Case:
    def __init__(self, path):
        self.path = path
        self.name = os.path.splitext(os.path.basename(path))[0]
        self.args = None                    # None = the default (just FILE)
        self.keys = b''
        self.timeout = 10.0
        self.mkdirs = []
        self.skip = None
        self.pending = False
        # data siblings: every sibling file, the .txt case itself excluded
        self.sibs = sorted(os.path.basename(p)[len(self.name) + 1:]
                           for p in glob.glob(os.path.join(CASES, self.name + '.*'))
                           if not p.endswith('.txt'))
        for lineno, line in enumerate(open(path, 'r', encoding='utf-8').read().split('\n'), 1):
            m = HDR.match(line)
            if not m:
                # prose comments use a single '#': a '## ' line that is not a known
                # header is a broken one (typo, misplaced colon) - fail loudly, a
                # silently-dropped ## keys: would surface as a confusing TIMEOUT rc
                if line.startswith('##'):
                    raise SystemExit('%s line %d: broken header (not one of args, keys, '
                                     'timeout, mkdir, skip-4b2, kiln-pending): %r'
                                     % (os.path.relpath(path, ROOT), lineno, line))
                continue
            key, val = m.group(1), m.group(2).rstrip()   # a stray space or CRLF must
                                                         # never append real key bytes
            if key == 'args':
                self.args = val.split()
            elif key == 'keys':
                self.keys = unescape(val)
            elif key == 'timeout':
                self.timeout = float(val)
            elif key == 'mkdir':
                self.mkdirs.append(val)
            elif key == 'kiln-pending':
                self.pending = True
            else:
                self.skip = val or 'skip-4b2'
        if self.args is None:
            self.args = ['FILE'] if self.sibs else []

    def run_dir(self):
        return os.path.join(WORK, self.name)

    def arg_list(self):
        run = RUNTMP + '/' + self.name
        out = []
        for a in self.args:
            if 'FILE' in a:
                if not self.sibs:
                    raise SystemExit('%s: FILE with no data sibling' % self.name)
                a = a.replace('FILE', run + '/' + self.name + '.' + self.sibs[0])
            out.append(a.replace('RUN', run))
        return out


def load_cases(only):
    paths = sorted(glob.glob(os.path.join(CASES, '*.txt')))
    if only:
        have = [os.path.basename(p) for p in paths]
        want = [os.path.basename(a) if a.endswith('.txt') else os.path.basename(a) + '.txt'
                for a in only]
        missing = [a for a in only if (a.endswith('.txt') and os.path.basename(a) not in have)
                   or (not a.endswith('.txt') and os.path.basename(a) + '.txt' not in have)]
        if missing:
            raise SystemExit('no such case: %s' % ', '.join(missing))
        paths = [p for p in paths if os.path.basename(p) in want]
    return [Case(p) for p in paths]


# ------------------------------------------------------------------ the run
def run_case(vpath, case):
    """one run on fresh state: qemu-arm host_linux -r root VPATH ARGS, keys piped.
    VPATH is the program-visible path (/bin/edit.bin: host_linux resolves it under
    -r root, like the shell's).

    start_new_session + killpg: a hung editor must die with everything it spawned
    (no stray qemu/host_linux survivors); exec in host_linux is in-process, but the
    group kill is reliable regardless."""
    rd = case.run_dir()
    shutil.rmtree(rd, ignore_errors=True)
    os.makedirs(rd, exist_ok=True)
    for ext in case.sibs:
        shutil.copyfile(os.path.join(CASES, case.name + '.' + ext),
                        os.path.join(rd, case.name + '.' + ext))
    for d in case.mkdirs:
        os.makedirs(os.path.join(rd, d), exist_ok=True)
    cmd = ['qemu-arm', HOST, '-r', os.path.join(ROOT, 'root'), vpath] + case.arg_list()
    if verbose:
        print('  $ %s\n      keys %s timeout %.0fs' % (' '.join(cmd), repr(case.keys), case.timeout))
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                         stderr=subprocess.PIPE, cwd=ROOT, start_new_session=True)
    timed_out = False
    try:
        out, err = p.communicate(case.keys, timeout=case.timeout)
    except subprocess.TimeoutExpired:
        timed_out = True
        try:
            os.killpg(os.getpgid(p.pid), signal.SIGKILL)
        except ProcessLookupError:
            pass                        # it died in the race: the kill was for nothing
        out, err = p.communicate()
    rc = 'TIMEOUT' if timed_out else str(p.returncode)
    if verbose:
        print('      -> %s, stdout %d bytes%s' % (rc, len(out),
              ', stderr ' + repr(err[:120]) if err else ''))
    posts = {}
    for i, ext in enumerate(case.sibs):
        p_path = os.path.join(rd, case.name + '.' + ext)
        posts[i] = open(p_path, 'rb').read() if os.path.exists(p_path) else None
    return out, rc, posts


# ------------------------------------------------------------------ goldens
def show(b):
    return repr(b.decode('utf-8', 'replace')) if isinstance(b, bytes) else repr(b)


def first_diff(want, got):
    """(offset, context window of both sides around it) or None when equal"""
    n = min(len(want), len(got))
    o = 0
    while o < n and want[o] == got[o]:
        o += 1
    if o == n and len(want) == len(got):
        return None
    lo = max(0, o - 24)
    return o, want[lo:o + 24], got[lo:o + 24]


def report(tag, case, what, want, got):
    print('FAIL %s/%s (%s)' % (case.name, tag, what))
    o, w, g = first_diff(want, got)
    print('  first difference at offset %d (want %d bytes, got %d bytes)' % (o, len(want), len(got)))
    print('    want: %s' % show(w))
    print('    got:  %s' % show(g))
    return False


def check_run(tag, case, out, rc, posts):
    """compare one run against the goldens"""
    ok = True
    gold = os.path.join(GOLDEN, case.name)
    want = open(gold + '.out', 'rb').read()
    if want != out:
        ok = report(tag, case, 'stdout', want, out) and ok
    want_rc = open(gold + '.rc', 'r').read().strip()
    if want_rc != rc:
        print('FAIL %s/%s (exit code): want %s, got %s' % (case.name, tag, want_rc, rc))
        ok = False
    for i, ext in enumerate(case.sibs):
        pg = gold + '.post%d' % i
        want_p = open(pg, 'rb').read() if os.path.exists(pg) else None
        if want_p != posts[i]:
            if want_p is None or posts[i] is None:
                print('FAIL %s/%s (post %s): want %s, got %s'
                      % (case.name, tag, ext, 'exists' if want_p is not None else 'absent',
                         'exists' if posts[i] is not None else 'absent'))
                ok = False
            else:
                ok = report(tag, case, 'post ' + ext, want_p, posts[i]) and ok
    return ok


def bless_run(case, out, rc, posts):
    os.makedirs(GOLDEN, exist_ok=True)
    gold = os.path.join(GOLDEN, case.name)
    for old in glob.glob(gold + '.*'):
        os.remove(old)
    open(gold + '.out', 'wb').write(out)
    open(gold + '.rc', 'w').write(rc + '\n')
    for i, ext in enumerate(case.sibs):
        if posts[i] is not None:
            open(gold + '.post%d' % i, 'wb').write(posts[i])
    if verbose:
        print('  blessed %s (.out .rc%s)'
              % (case.name, ''.join(' .post%d' % i for i, _ in enumerate(case.sibs)
                                    if posts[i] is not None)))
    return True


def missing_goldens(case):
    gold = os.path.join(GOLDEN, case.name)
    return not os.path.exists(gold + '.out') or not os.path.exists(gold + '.rc')


def main():
    global verbose
    verbose = '-v' in sys.argv
    args = [a for a in sys.argv[1:] if a != '-v']
    modes = [m for m in ('--bless', '--pc', '--kiln') if m in sys.argv]
    if len(modes) != 1:
        print(__doc__.strip())
        return 1
    mode = modes[0]
    cases = load_cases([a for a in args if not a.startswith('-')])
    if not cases:
        print('no cases in %s' % os.path.relpath(CASES, ROOT))
        return 1
    if not os.path.exists(HOST):
        print('no host_linux binary, run `make host`')
        return 1
    if mode != '--kiln' and not os.path.exists(CBIN):
        print('no %s, run `make`' % os.path.relpath(CBIN, ROOT))
        return 1
    if mode == '--kiln' and not os.path.exists(KBIN):
        print('no %s yet (make builds it from src/kiln/apps/edit.kiln)' % os.path.relpath(KBIN, ROOT))
        return 1
    bad_n = 0
    ran = 0
    for case in cases:
        if case.skip:
            print('SKIP %s (skip-4b2: %s)' % (case.name, case.skip))
            continue
        if mode == '--kiln' and case.pending:
            print('SKIP %s (kiln-pending: no port leg for this case yet)' % case.name)
            continue
        ran += 1
        ok = True
        if mode != '--bless' and missing_goldens(case):
            print('FAIL %s: no golden to compare against (run --bless)' % case.name)
            bad_n += 1
            continue
        if mode != '--kiln':
            out, rc, posts = run_case('/bin/edit.bin', case)
            if mode == '--bless':
                bless_run(case, out, rc, posts)
            else:
                ok = check_run('c', case, out, rc, posts)
        if mode in ('--pc', '--kiln') and os.path.exists(KBIN):
            if case.pending:        # the staged-port dial: the C leg passed above,
                print('PENDING %s (kiln-pending: port leg skipped)' % case.name)
            else:                   # the corpus must be at zero pending marks by
                ok = check_run('kiln', case, *run_case('/bin/editk.bin', case)) and ok
        print('%s %s' % ('PASS' if ok else 'FAIL', case.name))
        bad_n = bad_n + (0 if ok else 1)
    if mode == '--bless':
        print('blessed %d case(s) from %s' % (ran, os.path.relpath(CBIN, ROOT)))
        return 0
    if bad_n:
        print('FAIL: %d of %d case(s)' % (bad_n, ran))
        return 1
    print('ok: %d case(s)' % ran)
    return 0


sys.exit(main())
