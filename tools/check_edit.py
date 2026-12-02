#!/usr/bin/env python3
r"""Differential parity harness for the editor: keystroke scripts replayed against the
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
  ## board-only: WHY   no golden and no PC leg (4b2): the case needs the board's
                    telnet console (NAWS) or the board's basic exit semantics.
                    --pc/--kiln/--bless skip it; --board runs both legs and gates
                    on C-vs-Kiln equality only.
  ## naws: W H      announce a W x H window (IAC SB NAWS) once the editor's
                    startup draws go quiet, board legs only: getkey's
                    INFO_CONSOLE poll then returns K_RESIZE mid-run.
  ## keys-delay: SEC  send the sacrificial first key with the command line,
                    pause SEC seconds, then send the rest of the script - the
                    editor sits in its getkey poll loop the whole pause, so the
                    poll body REALLY runs (and must stay silent). Board legs
                    only: PC ignores the header (communicate() has nowhere to
                    pause, and the golden is byte-identical either way - the
                    poll loop draws nothing). The case timeout counts after
                    the pause. Ignored with ## naws:, whose keys ride the
                    NAWS packet instead.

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

The --board leg (4b2): the SAME corpus replays over telnet against the board's
/bin/edit.bin and /bin/editk.bin, and BOTH folded streams must equal the C
golden AND each other. Board facts this code encodes (docs/NOTES-kiln.md, 4b2
spike - do not re-probe): the console cooks every 0a to 0d 0a, so captures are
FOLDed (the exact inverse: a program's \r\n reaches the wire as \r\r\n and
folds back intact) before any compare; there is NO key echo inside the editor
(repaints only); the prompt is \r\n<cwd>> and GLUES onto output that lacks a
trailing newline, so the completion MARKER is `/\S*> ` (the spike's
`(?=\r\n\S*> |/> )` misses a glued prompt at a non-/ cwd), searched only
in bytes seen AFTER the command echo was consumed (the bare `/> ` alternative
would otherwise match the echoed prompt of the command line itself - false
completion); `[exit N, T ms]` prints only for rc != 0, so rc is the N of that
line or '0', and the line is stripped from the capture (sh wrote it, not the
program); the sacrificial first key byte MUST ride in the command-line packet
(the ESC[6n probe window is ~500 ms of exec); a timeout leg reclaims the hung
editor with a fresh login and TWO blind ^X (the second answers the dirty-buffer
"press again to quit" and is harmless on a clean prompt). Goldens are READ here
- --board has no bless path. A case that fails is retried ONCE before it is
called a divergence; retries are printed.

  check_edit.py --bless [case ...]     re-run the C editor and rewrite its goldens
  check_edit.py --pc    [case ...]     the C editor must reproduce every golden; if
                                       root/bin/editk.bin exists the port runs the
                                       same scripts against the same goldens
  check_edit.py --kiln  [case ...]     only the port, against the C goldens
  check_edit.py --board [case ...]     the board over telnet, both binaries, folded
                                       goldens (tools/board.py's port stages files
                                       and fetches posts; the board on WiFi)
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
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOST = os.path.join(ROOT, 'host_linux')
CBIN = os.path.join(ROOT, 'root', 'bin', 'edit.bin')
KBIN = os.path.join(ROOT, 'root', 'bin', 'editk.bin')
CASES = os.path.join(ROOT, 'tests', 'edit')
GOLDEN = os.path.join(CASES, 'golden')
WORK = os.path.join(ROOT, 'root', 'tmp', 'edittest')   # run dirs; the programs' /tmp
RUNTMP = '/tmp/edittest'
HDR = re.compile(r'^##\s*(args|keys-delay|keys|timeout|mkdir|skip-4b2|kiln-pending|board-only|naws)\s*:\s*(.*)$')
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
        self.board_only = None              # None, or the WHY of the board-only mark
        self.naws = None                    # None, or the (w, h) of a ## naws: window
        self.keys_delay = None              # None, or the SECS of a ## keys-delay:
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
                                     'keys-delay, timeout, mkdir, skip-4b2, kiln-pending, '
                                     'board-only, naws): %r'
                                     % (os.path.relpath(path, ROOT), lineno, line))
                continue
            key, val = m.group(1), m.group(2).rstrip()   # a stray space or CRLF must
                                                         # never append real key bytes
            if key == 'args':
                self.args = val.split()
            elif key == 'keys':
                self.keys = unescape(val)
            elif key == 'keys-delay':
                self.keys_delay = float(val)
            elif key == 'timeout':
                self.timeout = float(val)
            elif key == 'mkdir':
                self.mkdirs.append(val)
            elif key == 'kiln-pending':
                self.pending = True
            elif key == 'board-only':
                self.board_only = val or 'board-only'
            elif key == 'naws':
                w, h = val.split()
                self.naws = (int(w), int(h))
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


# ------------------------------------------------------------------ board
FOLD = lambda b: b.replace(b'\r\n', b'\n')    # the console's 0a->0d0a cook, inverted:
                                              # a program's \r\n reaches the wire as
                                              # \r\r\n and folds back exactly intact
MARKER = re.compile(rb'/\S*> ')               # where sh's prompt starts, own-line or glued.
                                               # Broader than the spike's `\r\n\S*> |/> `:
                                               # that misses a glued prompt at a non-/ cwd
                                               # (edit's quit tail then `/tmp/...> ` has no
                                               # CRLF and is not the bare `/> `); no golden
                                               # stream contains `/...> `, and it is still
                                               # searched only after the command echo went
                                               # out (the spike's false-completion rule)
EXIT_RC = re.compile(rb'\[exit (-?\d+),')     # sh's own line: printed iff the rc != 0
EXIT_LINE = re.compile(rb'\[exit -?\d+, \d+ ms\]\r?\n?\Z')

BOARD_PORT = 2323
board = None                                  # tools/board.py, imported by board_main
tdsession = None                              # tools/tdsession.py, likewise
brd = None                                    # serial: staging (put) and posts (fetch)
tip = None                                    # the board's telnet ip, parsed from wifi


class BoardWait(Exception):
    """tdsession's fail, raising: a wait that times out ends the run"""


def board_fail(msg):
    raise BoardWait(msg)


def board_quiet(c, quiet=0.4, wait=8.0):
    """True once a live stream has sent nothing for `quiet` seconds (its draws are done)"""
    t0 = time.time(); last = -1; last_change = t0
    while time.time() - t0 < wait:
        with c.r.lock:
            n = len(c.r.buf)
        if n != last:
            last = n; last_change = time.time()
        elif last > 0 and time.time() - last_change >= quiet:
            return True
        time.sleep(0.05)
    return False


def eat_eol(c, settle=0.5):
    """drop the run echo's own line ending at the stream head (cooked CR/LF run,
    at most 3 bytes): the capture must start at the program's first byte, and a
    program's first byte is ESC or text, never CR/LF, so the strip can never eat
    program output. The ending can trail the echoed bytes by a packet, hence
    the short settle."""
    t0 = time.time()
    while True:
        with c.r.lock:
            k = 0
            while k < 3 and k < len(c.r.buf) and c.r.buf[k] in (13, 10):
                k += 1
            if k:
                c.r.buf = c.r.buf[k:]
                return
            if c.r.buf or time.time() - t0 > settle:
                return
        time.sleep(0.02)


def wait_prompt(c, timeout):
    """the capture wait: the MARKER in the bytes accumulated since the (eaten) echo
    line, WITHOUT consuming - the region and its prompt position come from one
    locked slice, so nothing races the Reader. Reader.seen cannot serve here: it
    holds only the last wait's slice, it does not accumulate. Returns (region,
    hit); on a miss the region is everything so far (the TIMEOUT leg's stream)."""
    t0 = time.time()
    while time.time() - t0 < timeout:
        with c.r.lock:
            m = MARKER.search(c.r.buf)
            if m:
                return c.r.buf[:m.start()], True
            if c.r.eof:                       # the socket died: no prompt can come
                return c.r.buf, False
        time.sleep(0.02)
    with c.r.lock:
        return c.r.buf, False


def board_reclaim(name):
    """a TIMEOUT leg leaves the editor RUNNING and holding the console (spike 3):
    a fresh login still answers (telnetd precedes the console), TWO blind ^X end
    the editor - the second answers a dirty buffer's "press again to quit" and is
    a no-op at a clean prompt - and the prompt arriving on that session is what
    proves the console free before the next case stages."""
    c = tdsession.Client(tip, BOARD_PORT, board_fail)
    try:
        c.login('reclaim ' + name)
        c.send(b'\x18\x18\r')         # the \r re-prints the prompt when the console was
                                      # free after all (a false timeout: ^X echoes as
                                      # nothing and no prompt would ever come unprompted)
        c.r.wait(MARKER, 10.0, name='reclaim ' + name + ' prompt')
    finally:
        c.close()


def ensure_telnetd():
    """usually still on from the bench; if the connect is refused, ask over serial:
    `telnetd on 2323` prompts `password: ` then `again: ` (getpw does not echo)
    and answers `telnetd on port 2323`."""
    try:
        tdsession.Client(tip, BOARD_PORT, lambda m: None).close()
        return True
    except OSError:
        pass
    if verbose:
        print('  telnetd refused, starting it over serial')
    brd.s.reset_input_buffer()
    brd._write(b'telnetd on %d\r' % BOARD_PORT)
    got = brd._read(5.0, 0.5)
    if b'assword' not in got:
        return False
    brd._write(tdsession.PW.encode() + b'\r')
    got = brd._read(5.0, 0.5)
    if b'again' in got:
        brd._write(tdsession.PW.encode() + b'\r')
        got += brd._read(5.0, 0.5)
    return b'telnetd on port' in got


def stage_run(cmd):
    """serial staging command, once more on a garbled echo: a telnetd disconnect
    note is console output that can interleave the echo of a command written the
    moment after a Client close - rm/mkdir are idempotent, so one retry is safe."""
    try:
        brd.run(cmd, 10.0)
    except board.BoardError:
        time.sleep(0.5)
        brd.run(cmd, 10.0)


def run_board(binary, case):
    """one board run on fresh state, run_case's contract over telnet: the FOLDed
    stream, the rc as text ('TIMEOUT' on a timeout leg), the post-run siblings
    fetched over serial (absent -> None, fetch's no-data error). Staging is
    serial; cd + run are TWO command lines (board sh need not know &&); every
    run gets a fresh Client. The cd wait consumes up to and past its own prompt
    and the run capture searches only bytes after the command echo: an earlier
    prompt in the buffer would otherwise complete the capture before the editor
    ever ran (the spike's false-completion bug)."""
    rd = RUNTMP + '/' + case.name
    stage_run('rm -rf %s' % rd)
    stage_run('mkdir -p %s' % rd)
    for ext in case.sibs:
        brd.put(os.path.join(CASES, case.name + '.' + ext), rd + '/' + case.name + '.' + ext)
    for d in case.mkdirs:
        stage_run('mkdir -p %s/%s' % (rd, d))
    cmd = binary + ''.join(' ' + a for a in case.arg_list())   # argv exactly as bless
    if verbose:                                                # saw it (the title bar
        print('  $ %s\n      keys %s timeout %.0fs%s%s'        # prints the path!)
              % (cmd, repr(case.keys), case.timeout,
                 ' naws %dx%d' % case.naws if case.naws else '',
                 ' delay %.1fs' % case.keys_delay if case.keys_delay else ''))
    timed_out = False
    c = tdsession.Client(tip, BOARD_PORT, board_fail)
    try:
        c.login(case.name)
        c.send(('cd ' + rd + '\r\n').encode())
        c.r.wait(('cd ' + rd).encode(), 10.0, name=case.name + ' cd echo')
        c.r.wait(MARKER, 10.0, name=case.name + ' cd prompt')
        # ONE packet: command, line ending, script. The ending is \r\n on purpose:
        # telnetd's T_CR filter eats a \n and eats a NUL too, so `cmd\r` + \x00 loses
        # the sacrificial byte IN THE FILTER and the probe then eats the first REAL
        # key (measured: type.data saved `X\nhello\n`). After \r\n the filter is back
        # in T_DATA, \x00 reaches the console inside the ~500 ms ESC[6n probe window:
        # the probe eats it and the editor starts at keys[1:] - exactly the PC
        # communicate()-all-keys semantics.
        if case.naws or case.keys_delay:       # idle scripts split the script: keys[0]
            c.send(cmd.encode() + b'\r\n' + case.keys[:1])   # rides the command packet,
        else:                                          # the rest comes later (below)
            c.send(cmd.encode() + b'\r\n' + case.keys)
        c.r.wait(cmd.encode(), 10.0, name=case.name + ' run echo')
        eat_eol(c)                                   # the capture starts after the
                                                     # echo's own line ending
        if case.naws:                                # resize mid-run: quiet (startup
            board_quiet(c)                           # draws done), NAWS, quiet again
            c.send(tdsession.send_naws(*case.naws))  # (resize repaint behind the
            board_quiet(c)                           # keys), THEN the rest of the
            c.send(case.keys[1:])                    # script - so K_RESIZE really fires
        elif case.keys_delay:                        # the real idle: SECS of editor
            time.sleep(case.keys_delay)              # poll-loop SILENCE (the poll
            c.send(case.keys[1:])                    # body must draw nothing) before
                                                     # the rest of the script lands
        region, hit = wait_prompt(c, case.timeout)
        timed_out = not hit
    except BaseException:
        c.close()
        raise
    if timed_out:
        c.close()                      # the editor's last bytes are already in region:
        board_reclaim(case.name)       # it sits exactly where the MARKER never came
    else:
        c.close()
    time.sleep(0.4)                        # telnetd's login/disconnect notes are console
    brd.s.reset_input_buffer()             # output: let them flush, drop them off serial
                                           # before any staging or fetch echoes back
    if timed_out:
        rc = 'TIMEOUT'
    else:
        m = EXIT_RC.search(region)
        rc = m.group(1).decode() if m else '0'
    out = EXIT_LINE.sub(b'', FOLD(region))    # sh's [exit line is not program stdout
    posts = {}
    for i, ext in enumerate(case.sibs):
        try:
            posts[i] = brd.fetch(rd + '/' + case.name + '.' + ext)
        except board.BoardError:
            posts[i] = None
    if verbose:
        print('      -> %s, stdout %d bytes%s'
              % (rc, len(out), ' (reclaimed)' if timed_out else ''))
    return out, rc, posts


def board_case(case):
    """both legs on fresh state; the gate: goldens (every case that has any, both
    legs) AND C-vs-Kiln equality - folded streams always, rc and posts too.
    board-only cases have no golden: equality is all of it. (ok, first failure)"""
    legs = [run_board('/bin/edit.bin', case)]
    if not case.pending:
        legs.append(run_board('/bin/editk.bin', case))
    ok = True; why = ''
    if not case.board_only:
        for tag, leg in zip(['c', 'kiln'], legs):
            if not check_run(tag, case, *leg):
                ok = False; why = why or '%s leg vs golden' % tag
    if len(legs) == 2:
        if legs[0][0] != legs[1][0]:
            report('kiln', case, 'C-vs-Kiln stream', legs[0][0], legs[1][0])
            ok = False; why = why or 'stream'
        if legs[0][1] != legs[1][1]:
            print('FAIL %s/kiln (C-vs-Kiln exit code): c %s, kiln %s'
                  % (case.name, legs[0][1], legs[1][1]))
            ok = False; why = why or 'rc'
        for i, ext in enumerate(case.sibs):
            if legs[0][2][i] != legs[1][2][i]:
                print('FAIL %s/kiln (C-vs-Kiln post %s): c %s, kiln %s'
                      % (case.name, ext,
                         'exists' if legs[0][2][i] is not None else 'absent',
                         'exists' if legs[1][2][i] is not None else 'absent'))
                ok = False; why = why or 'post ' + ext
    return ok, why


def board_main(cases):
    global brd, tip, board, tdsession
    sys.path.insert(0, os.path.join(ROOT, 'tools'))
    import board
    import tdsession
    for path in (CBIN, KBIN):
        if not os.path.exists(path):
            print('no %s, run `make`' % os.path.relpath(path, ROOT))
            return 1
    try:
        brd = board.Board()
    except board.BoardError as e:
        print('board.py: %s' % e)
        return 1
    for name in ('edit.bin', 'editk.bin', 'basic.bin'):
        brd.put(os.path.join(ROOT, 'root', 'bin', name), '/bin/' + name)
    tip = None
    for line in brd.run('wifi', 5):
        m = re.match(r'connected, ip (\S+)', line)
        if m:
            tip = m.group(1)
    if not tip:
        print('the board is not on WiFi')
        return 1
    if not ensure_telnetd():
        print('telnetd is not reachable on %s:%d and did not start over serial' % (tip, BOARD_PORT))
        return 1
    print('board %s:%d, %d case(s)' % (tip, BOARD_PORT, len(cases)))
    bad_n = 0
    ran = 0
    for case in cases:
        if case.skip:
            print('SKIP %s (skip-4b2: %s)' % (case.name, case.skip))
            continue
        ran += 1
        ok, why = board_case(case)
        if not ok:                          # one retry before a divergence is
            print('RETRY %s (%s)' % (case.name, why))   # believed: flaky serial or
            ok, why = board_case(case)                  # telnet, logged either way
        print('%s %s%s' % ('PASS' if ok else 'FAIL', case.name,
                           '' if ok else ' (%s)' % why))
        bad_n += 0 if ok else 1
    if bad_n:
        print('FAIL: %d of %d case(s)' % (bad_n, ran))
        return 1
    print('ok: %d case(s)' % ran)
    return 0


def main():
    global verbose
    verbose = '-v' in sys.argv
    args = [a for a in sys.argv[1:] if a != '-v']
    modes = [m for m in ('--bless', '--pc', '--kiln', '--board') if m in sys.argv]
    if len(modes) != 1:
        print(__doc__.strip())
        return 1
    mode = modes[0]
    cases = load_cases([a for a in args if not a.startswith('-')])
    if not cases:
        print('no cases in %s' % os.path.relpath(CASES, ROOT))
        return 1
    if mode == '--board':                   # serial + telnet; board_main checks the
        return board_main(cases)            # binaries it stages itself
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
        if case.board_only:
            print('SKIP %s (board-only: %s)' % (case.name, case.board_only))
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
