#!/usr/bin/env python3
"""gate_speed27.py - the CARD gate session runner for kiln phase 27 (the
speed rule, law 1 GATE LAW + law 8 CARD LAW):

  the realized win is the kiln -O card total drop across the 5 kbench twins,
  best-of-3 per face, the baseline re-timed in the SAME session on the SAME
  card, floor 1.0 percent of the in-session baseline (~830 ms of the ~82.8 s
  legA26 total). At or above the floor: PASS. Below it: KILL, and
  the rule is reverted (src + goldens back to the stamped baseline, records
  only - a kill is the gate working, not an aborted session). A truncated or
  incomplete session is NEVER a verdict: it is GATE ABORT (exit 2), and the
  resume law picks it up where it stopped.

Exit codes: 0 PASS, 1 KILL, 2 GATE ABORT (no verdict: port busy,
build/sanity refuse, a digest mismatch, a trap mismatch, a dead board, a
missing leg set).

Faces (built PC-side every run, fresh; the same rebuild recipe attrib27
proves the ledger with): the BASELINE faces come from a scratch kiln rebuilt
from the repo kiln sources with emit.c replaced by
`git show 90a42e4:src/kiln/emit.c` (the rule-off emit, the true baseline -
a git stash after the rule commit is the documented NO-OP trap), the RULE
faces from the shipped kiln (build/host/kiln, run `make` first). Both from
the same twin sources at HEAD. Every pair is sanity-checked BEFORE the port
is touched: stamps only on rule faces, every moved line inside a stamped
function (outside is collateral: refuse), zero-stamp pairs byte-identical
(argwalk: the rule refuses it, so its faces must match byte for byte), and
a stamped-but-identical pair (a firing that moves nothing) is a refuse.

The plan (task-4 brief, binding, in this order, one program on the port,
run_session's checkpoint law imported from probe_speed26_lega, never
forked):
  1. Kcal co/ko FIRST (probe_speed26's calibration programs: Kcal.c built
     with cc -O, Kcal.kiln with kiln -O, check line pinned by the kernel
     .expect): harness sanity - a Kcal leg failing its check aborts the
     session before ANY twin leg pays card time;
  2. the 5 twins, kiln -O BASELINE faces best-of-3, then the RULE faces
     best-of-3 (the gate legs; every put verified by fetch-back hash,
     every run gated on the manifest check line - law 3, a digest
     mismatch aborts that face and stops the session);
  3. the two law-2 trap programs (tests/kiln/bump27/trap_boundary.kiln,
     trap_wrap.kiln) built with the shipped kiln -O, put hash-checked,
     run on-card: stdout bytes and exit status must equal the .run pins
     (the PC qemu reference); a mismatch is GATE ABORT, not a KILL. The
     twin session has ENDED by then (CardRunner.end rmdir's /tmp/kb26)
     and recv_file never makes a parent directory, so the trap legs
     re-mkdir the staging dir before their first put;
  4. the split-band faces for the two FIRING hot loops (the checksum roll
     and the linecount scan, built by the phase-26 split harness
     gen_split reused) timed BASELINE then RULE as their own best-of-3
     legs: EVIDENCE legs that annotate per-band ms deltas in the verdict
     block; a band leg that dies never changes PASS/KILL (the gate law
     prices the total);
  5. the face-hash check, run TWICE (fix round 3): right after the port
     is taken, BEFORE the card minutes (a stale /bin face must not be
     found after every leg ran; the remedy is printed), and again at the
     end of the session (faces that moved mid-session are a different
     failure): the card's /bin/kiln.bin and /bin/cc.bin fetched back and
     hashed against the stamped phase-27 faces (the probe_speed26_lega
     end-of-session law; every staged face is already fetch-hash-verified
     at put, trap faces included).
ONE port, ONE connection: the program opens its single board.Board after
the port lock and the face check, and every session reuses it
(SharedPortRunner re-presents the live board to the frozen CardRunner's
begin; the card refuses a second exclusive open of its own port).
Binaries carry both an md5 and a sha256 in the plan; the put-verify on the
card is the probe's fetch-back sha256 law (strictly stronger than md5; the
md5 rides the journal-adjacent plan.json). The verdict line:

  GATE: baseline <ms> rule <ms> drop <pct> floor 1.0 -> PASS|KILL

Both floors print for the record: 1.0 % of the in-session baseline and the
pre-registered 830 ms constant.

  python3 tools/gate_speed27.py --dry-run        build faces, pair-check,
      print the plan, write build/gate27/plan.json - no board, no journal
  python3 tools/gate_speed27.py                  the real card session
      [--port P] [--group rule27] [--journal F] [--results F] [--archive DIR]

/tmp-not-persistent law: pass --archive DIR and the tool copies the journal,
results and plan there at the end of EVERY run (abort included); the
CONTROLLER must still put the copy in the SAME shell command, e.g.

  mkdir -p build/kb26/gate27 && python3 tools/gate_speed27.py \
      --archive build/kb26/gate27 \
  ; cp -f /tmp/opencode/gate27.jsonl /tmp/opencode/gate27-results.json \
      build/kb26/gate27/ 2>/dev/null; true

Unit tests (offline, no board, no qemu):
python3 tests/probes/speed27/test_gate27.py.
board.py is imported only on the real path, so --dry and the tests need no
pyserial and no card.
"""
import difflib
import fcntl
import glob
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import attrib27                                                   # noqa: E402
import bench_kiln as bk                                           # noqa: E402
import probe_speed26 as ps26                                      # noqa: E402
import probe_speed26_lega as p26                                  # noqa: E402

OUT = os.path.join(ROOT, 'build', 'gate27')
JOURNAL_PATH = '/tmp/opencode/gate27.jsonl'
RESULTS_PATH = '/tmp/opencode/gate27-results.json'
REMOTE_FIXTURE = '%s/prose.txt' % p26.REMOTE_DIR   # CardRunner stages it
TWINS = attrib27.TWINS                             # the 5 kbench twins
STAMP = attrib27.STAMP
FLOOR_PCT = 1.0
FLOOR_CONST_MS = 830              # the pre-registered floor (legA26 82753 ms)
SIDES = ('base', 'rule')
# the calibration programs (probe_speed26's Kcal): Kcal.c with cc -O (co),
# Kcal.kiln with kiln -O (ko), check line pinned by the hand-derived expect
KCAL_DIR = os.path.join(ROOT, 'tests', 'probes', 'speed26', 'kernels')
KCAL_ARGV = list(ps26.KERNEL_ARGV)
# the law 2 trap fixtures and the on-card byte pins (the PC qemu reference)
BUMP27 = os.path.join(ROOT, 'tests', 'kiln', 'bump27')
TRAP_NAMES = ['trap_boundary', 'trap_wrap']
# the two FIRING hot loops the split harness prices (phase 26 SPLITS): band
# name -> the twin whose source gen_split instruments
BAND_TWINS = ['checksum', 'linecount']
BAND_NAMES = {'checksum': 'roll', 'linecount': 'scan'}
# the faces the session's final step hashes the card's /bin against (the
# stamped phase-27 restatement, NOTES-phase27: committed-cc double build):
PHASE27_FACE = {
    '/bin/kiln.bin': ('471365d28db15fff9e892facb12fe36ad00b67535c490a82dfa579d288629c91', 435011),
    '/bin/cc.bin': ('d7257891fd0fe156fcad8ce9f40d548829dd8175d2f0e3a92713c14cbbf8aa22', 230296),
}


class GateAbort(Exception):
    """No-verdict stop: the session never got to price the rule (or died on
    the way). Never a FAIL, never a KILL."""


class PortBusy(Exception):
    pass


class TrapMismatch(Exception):
    """law 2 on-card evidence gone wrong (or a trap face that did not land
    clean): a broken session, an ABORT, never a KILL."""


# ------------------------------------------------------------- port lock
def _lock_path(port):
    return os.path.join('/tmp/opencode',
                        't2dos-port-%s.lock' % re.sub(r'[^0-9A-Za-z]+', '_',
                                                      os.path.basename(port)))


def find_port():
    p = os.environ.get('T2DOS_PORT')
    if p:
        return p
    m = sorted(glob.glob('/dev/serial/by-id/*iLabs_CPico_2350*')
               + glob.glob('/dev/serial/by-id/*iLabs_Challenger_2350*'))
    if not m:
        raise GateAbort('no board found: set T2DOS_PORT or pass --port')
    return m[0]


def acquire_port_lock(port):
    """The one-program-on-the-port law (CARD LAW), held BEFORE the port is
    opened: O_EXCL creates the lock file fresh; flock is the live mutual
    exclusion (a dead holder's file is stale and gets taken over). Raises
    PortBusy while another program holds it - refused before anything
    touches the serial line."""
    os.makedirs('/tmp/opencode', exist_ok=True)
    path = _lock_path(port)
    try:
        fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_RDWR, 0o644)
    except FileExistsError:
        fd = os.open(path, os.O_RDWR)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        os.close(fd)
        raise PortBusy('the serial port %s is busy: another program holds '
                       '%s (one program on the port at a time) - nothing '
                       'was timed' % (port, path))
    os.ftruncate(fd, 0)
    os.write(fd, ('%d %s\n' % (os.getpid(), port)).encode())
    return fd


def release_port_lock(fd):
    try:
        fcntl.flock(fd, fcntl.LOCK_UN)
    finally:
        os.close(fd)


# ------------------------------------------------------------- faces
def sha_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def md5_file(path):
    h = hashlib.md5()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def classify_pair(base_lines, rule_lines):
    """The pair-diff sanity classifier: (ok, n_stamps, problems) for one
    twin's rule-off vs rule-on face. Rules:
      - stamps belong on the RULE face only: a stamp on the baseline face
        means the rule-off rebuild was a NO-OP (the stash trap) - refuse;
      - a byte-identical pair is clean only with zero stamps on both sides
        (the rule refuses this twin; collateral movement is law-10 poison);
      - every moved rule-face line sits inside a stamped function (or is a
        KOPTFIRE stamp tail itself) - outside is an orphan: refuse;
      - stamps with no moved line: a firing that moves nothing is a bug."""
    b_stamps = [l for l in base_lines if l.startswith(STAMP)]
    r_stamps = [l for l in rule_lines if l.startswith(STAMP)]
    if b_stamps:
        return False, len(r_stamps), [
            'the BASELINE face carries %d KOPTFIRE 19 stamps: the rule-off '
            'rebuild is a NO-OP (the documented stash trap) - the baseline '
            'kiln was not rebuilt from %s:src/kiln/emit.c'
            % (len(b_stamps), attrib27.BASE_EMIT)]
    n = len(r_stamps)
    if base_lines == rule_lines:
        if n:
            return False, n, [
                'the rule face carries %d stamps yet the pair is '
                'byte-identical: a firing that moves no line is a bug' % n]
        return True, 0, []
    if not n:
        return False, 0, [
            'the pair moved with zero stamps: collateral the rule must not '
            'cause (a zero-stamp twin must stay byte-identical, no '
            'KOPTFIRE 19 firing to own the movement)']
    fns = set()
    for l in rule_lines:
        m = attrib27.STAMP_RE.match(l)
        if m:
            fns.add(m.group(1))
    wins = attrib27.windows_of(rule_lines)
    problems = []
    moved_real = 0
    sm = difflib.SequenceMatcher(None, base_lines, rule_lines, autojunk=False)
    for tag, _i1, _i2, j1, j2 in sm.get_opcodes():
        if tag == 'equal':
            continue
        lo, hi = j1, max(j2, j1 + 1)
        for k in range(lo, min(hi, len(rule_lines))):
            line = rule_lines[k]
            if line.startswith(STAMP):
                continue
            moved_real += 1
            if not any(f in fns and a <= k < b for f, (a, b) in wins.items()):
                problems.append('rule face line %d moved outside any stamped '
                                'function: %s' % (k + 1, line.strip()))
    if not problems and not moved_real:
        problems.append('the rule face carries %d stamps yet no moved line '
                        'beyond the stamp tails: a firing that moves nothing '
                        'is a bug' % n)
    return not problems, n, problems[:8]


def kiln_face(exe, twin, out_s, out_bin, log):
    """one face of one twin: the -O -S listing for the pair check and the
    linked -O binary for the card (libt2o only when the twin reaches the
    path door, exactly the way bench_kiln builds it)"""
    ksrc = 'tests/kbench/%s.kiln' % twin
    r = subprocess.run([exe, '-O', '-S', '-o', out_s, ksrc],
                       capture_output=True, text=True, cwd=ROOT, timeout=300)
    if r.returncode:
        raise GateAbort('kiln -O -S %s failed: %s'
                        % (ksrc, r.stderr.strip() or r.stdout.strip()))
    libs = ['-lt2o'] if 'argz(' in open(os.path.join(ROOT, ksrc)).read() else []
    r = subprocess.run([exe, '-O', '-o', out_bin, ksrc] + libs,
                       capture_output=True, text=True, cwd=ROOT, timeout=300)
    if r.returncode:
        raise GateAbort('kiln -O %s failed: %s'
                        % (ksrc, r.stderr.strip() or r.stdout.strip()))


def build_faces(log):
    """rebuild both kilns and all ten faces fresh (a receipt tool never
    trusts a stale binary), pair-check every twin, return (faces, stamps,
    compilers). faces[twin][side] = {bin, bin_sha, md5}; stamps[twin] = the
    KOPTFIRE 19 count on the rule face."""
    on = attrib27.KILN
    if not os.path.exists(on):
        raise GateAbort('the shipped kiln is missing: run `make` first')
    log('baseline kiln: repo sources + git show %s:src/kiln/emit.c '
        '(rebuilt fresh this run)' % attrib27.BASE_EMIT)
    off = attrib27.build_baseline()
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    shutil.copy(bk.FIXTURE, os.path.join(OUT, 'prose.txt'))
    compilers = {'kiln_rule': sha_file(on), 'kiln_baseline': sha_file(off),
                 'kiln_rule_path': 'build/host/kiln',
                 'kiln_baseline_src': 'repo src/kiln + git show %s:src/kiln/emit.c'
                 % attrib27.BASE_EMIT}
    faces, stamps = {}, {}
    for twin in sorted(TWINS):
        faces[twin] = {}
        for side, exe in (('base', off), ('rule', on)):
            s = os.path.join(OUT, '%s.%s.s' % (twin, side))
            b = os.path.join(OUT, '%s_%s.bin' % (twin, side))
            kiln_face(exe, twin, s, b, log)
            faces[twin][side] = {'bin': os.path.relpath(b, ROOT),
                                 'bin_sha': sha_file(b), 'md5': md5_file(b),
                                 'face_sha': compilers['kiln_baseline'
                                                       if side == 'base'
                                                       else 'kiln_rule']}
        base_lines = open(os.path.join(OUT, '%s.base.s' % twin)).read().splitlines()
        rule_lines = open(os.path.join(OUT, '%s.rule.s' % twin)).read().splitlines()
        ok, n, problems = classify_pair(base_lines, rule_lines)
        stamps[twin] = n
        if problems:
            for p in problems:
                log('  SANITY %s: %s' % (twin, p))
            raise GateAbort('the %s face pair fails the rule-19 sanity law: '
                            'the gate session refuses to run' % twin)
        log('pair %s: %s' % (twin, ('%d stamps, all moved lines attributed'
                                    % n) if n else
                                    'pair identical (the rule refuses this '
                                    'twin, zero stamps)'))
    return faces, stamps, compilers, {'base': off, 'rule': on}


def native_checks(log):
    """the referee digest per twin (bench_kiln's law): the native gcc build
    of the C twin prints the check line every card run must equal."""
    checks = {}
    for twin in sorted(TWINS):
        exe = os.path.join(OUT, twin + '.native')
        subprocess.run(['gcc', '-w', '-O0',
                        '-include', os.path.join(ROOT, 'tests', 'kbench',
                                                 'native.h'),
                        '-o', exe, os.path.join(ROOT, 'tests', 'kbench',
                                                twin + '.c')],
                       check=True, capture_output=True)
        r = subprocess.run([exe] + bk.argv_for(twin, os.path.join(OUT,
                                                                  'prose.txt')),
                           capture_output=True, text=True, timeout=300)
        cl = bk.checks(r.stdout.splitlines())
        if r.returncode or len(cl) != 1:
            raise GateAbort('%s: the native referee prints no single check '
                            'line (exit %d)' % (twin, r.returncode))
        checks[twin] = cl[0]
        log('referee %s: %s' % (twin, cl[0]))
    return checks


# ------------------------------------------------------------- Kcal, traps, bands
def build_kcal(log):
    """probe_speed26's calibration programs, built fresh this run: Kcal.c
    with cc -O (the co face), Kcal.kiln with the shipped kiln -O (the ko
    face), check line pinned by the hand-derived Kcal.expect. The gate runs
    them FIRST: a Kcal leg that misses its check means the harness (or the
    card) is not sane, and the session aborts before any twin leg pays."""
    want = open(os.path.join(KCAL_DIR, 'Kcal.expect')).read().strip()
    if not want.startswith('check '):
        raise GateAbort('Kcal.expect is %r, want "check <digest>"' % want)
    cc_sha, kiln_sha = sha_file(bk.CC), sha_file(attrib27.KILN)
    kcal = {}
    for face, exe, flags, src, fsha in (
            ('co', bk.CC, ['-O', '-I', os.path.join(ROOT, 'src', 'lib')],
             os.path.join(KCAL_DIR, 'Kcal.c'), cc_sha),
            ('ko', attrib27.KILN, ['-O'],
             os.path.join(KCAL_DIR, 'Kcal.kiln'), kiln_sha)):
        binp = os.path.join(OUT, 'kcal_%s.bin' % face)
        r = subprocess.run([exe] + flags + ['-o', binp, src],
                           capture_output=True, text=True, cwd=ROOT,
                           timeout=300)
        if r.returncode:
            raise GateAbort('Kcal %s build failed: %s'
                            % (face, r.stdout.strip() or r.stderr.strip()))
        kcal[face] = {'bin': os.path.relpath(binp, ROOT),
                      'bin_sha': sha_file(binp), 'md5': md5_file(binp),
                      'face_sha': fsha, 'check': want}
        log('kcal %s: %s (pinned by Kcal.expect)' % (face, want))
    return kcal


def kcal_jobs(kcal, group):
    """the Kcal legs, FIRST in the session plan (harness sanity before the
    twins); CardRunner runs kind 'kernel' jobs with the job's own argv"""
    return [{'id': 'kcal_%s' % face, 'face': face, 'kind': 'kernel',
             'bin': kcal[face]['bin'], 'bin_sha': kcal[face]['bin_sha'],
             'md5': kcal[face]['md5'], 'face_sha': kcal[face]['face_sha'],
             'check': kcal[face]['check'], 'argv': list(KCAL_ARGV),
             'tag': '%s-cal' % group} for face in ('co', 'ko')]


def trap_pin(name):
    """the .run pin (check_kiln's bump27 RUN format): first line 'exit N',
    the rest the literal stdout bytes both faces print under qemu"""
    text = open(os.path.join(BUMP27, name + '.run'), 'r',
                encoding='utf-8', newline='').read()
    head, _, body = text.partition('\n')
    if not head.startswith('exit '):
        raise GateAbort('%s.run first line is %r, want "exit N"'
                        % (name, head))
    return int(head[5:].split()[0]), body.encode('utf-8')


def build_traps(log):
    """the two law 2 trap programs on the shipped kiln's -O face; the
    .run files are the reference bytes (read from the PC qemu runs)"""
    traps = {}
    kiln_sha = sha_file(attrib27.KILN)
    for name in TRAP_NAMES:
        binp = os.path.join(OUT, '%s.bin' % name)
        r = subprocess.run([attrib27.KILN, '-O', '-o', binp,
                            os.path.join(BUMP27, name + '.kiln')],
                           capture_output=True, text=True, cwd=ROOT,
                           timeout=300)
        if r.returncode:
            raise GateAbort('trap face %s -O build failed: %s'
                            % (name, r.stdout.strip() or r.stderr.strip()))
        want_exit, want_bytes = trap_pin(name)
        traps[name] = {'bin': os.path.relpath(binp, ROOT),
                       'bin_sha': sha_file(binp), 'md5': md5_file(binp),
                       'face_sha': kiln_sha, 'exit': want_exit,
                       'out': want_bytes}
        log('trap %s: pin exit %d, %d stdout bytes (the .run reference)'
            % (name, want_exit, len(want_bytes)))
    return traps


def build_bands(kilns, compilers, log):
    """the split-band faces for the two FIRING hot loops: gen_split (the
    phase-26 digest-gated split harness) re-instruments the twin source
    this run, and BOTH kilns build it, so the band legs compare baseline
    against rule exactly like the twins do. EVIDENCE legs: the verdict
    never depends on them."""
    bands = {}
    for twin in BAND_TWINS:
        src, rows = ps26.gen_split(twin, 'k')
        rel = os.path.relpath(src, ROOT)
        text = open(src).read()
        libs = ['-lt2o'] if 'argz(' in text else []
        bands[twin] = {}
        for side in SIDES:
            binp = os.path.join(OUT, '%s_s%s.bin' % (twin, side))
            r = subprocess.run([kilns[side], '-O', '-o', binp, rel] + libs,
                               capture_output=True, text=True, cwd=ROOT,
                               timeout=300)
            if r.returncode:
                raise GateAbort('split face %s (%s) build failed: %s'
                                % (twin, side,
                                   r.stdout.strip() or r.stderr.strip()))
            bands[twin][side] = {'bin': os.path.relpath(binp, ROOT),
                                 'bin_sha': sha_file(binp),
                                 'md5': md5_file(binp),
                                 'face_sha': compilers['kiln_baseline'
                                                       if side == 'base'
                                                       else 'kiln_rule']}
        log('band %s: split source %s (%s loops), both faces built'
            % (twin, rel, ','.join(n for n, _e, _w in rows)))
    return bands


def band_jobs(bands, checks, group):
    """the split-band legs, after the trap programs in plan order; the
    CardRunner runs kind 'split' jobs with the twin's argv, and the split
    twin prints one `time <band> <ms>` line per band, which run_session
    captures into the journal entry (the phase-26 band law)"""
    jobs = []
    for twin in BAND_TWINS:
        for side in SIDES:
            f = bands[twin][side]
            jobs.append({'id': '%s_s%s' % (twin, side), 'twin': twin,
                         'face': side, 'kind': 'split', 'bin': f['bin'],
                         'bin_sha': f['bin_sha'], 'md5': f['md5'],
                         'face_sha': f['face_sha'], 'check': checks[twin],
                         'argv': bk.argv_for(twin, REMOTE_FIXTURE),
                         'tag': '%s-band-%s' % (group, side)})
    return jobs


# ------------------------------------------------------------- plan
def plan_jobs(faces, checks, group, with_argv=True):
    """the session's ordered legs: the whole baseline block first, then the
    rule block (the spec's session order), twins sorted inside each block;
    resume law: an id is reused only if bin_sha AND face_sha still match."""
    jobs = []
    for side in SIDES:
        for twin in sorted(TWINS):
            f = faces[twin][side]
            j = {'id': '%s_%s' % (twin, side), 'twin': twin, 'face': side,
                 'kind': 'baseline',
                 'bin': f['bin'], 'bin_sha': f['bin_sha'],
                 'md5': f['md5'], 'face_sha': f['face_sha'],
                 'check': checks[twin], 'tag': '%s-%s' % (group, side)}
            if with_argv:
                j['argv'] = bk.argv_for(twin, REMOTE_FIXTURE)
            jobs.append(j)
    return jobs


# ------------------------------------------------------------- verdict
def load_verdict(journal_path, jobs, floor_pct=FLOOR_PCT, band_jobs=None):
    """the gate math over the journal: per-twin best-of-3 band deltas, the
    totals, the floor as floor_pct of the IN-SESSION baseline (and the
    pre-registered 830 ms constant beside it), the excess. Every GATE leg
    needs a usable entry (both hashes match the plan) with a complete,
    well-formed best-of-3 - a missing or incomplete leg set is an ABORT,
    never extrapolated, never a FAIL. The split-band legs are evidence:
    their data (or absence) annotates, it never changes PASS/KILL."""
    by_id = {j['id']: j for j in jobs}
    plan_all = dict(by_id)
    for j in band_jobs or []:
        plan_all[j['id']] = j
    twins = sorted({j['twin'] for j in jobs})
    problems = []
    if not twins:
        problems.append('the plan carries no twins: there is nothing to price')
    try:
        entries, _torn = p26.read_journal(journal_path)
    except p26.JournalError as e:
        return {'status': 'ABORT', 'exit': 2, 'problems': [str(e)],
                'rows': []}
    done = p26.usable(entries, plan_all)
    rows = []
    for t in twins:
        row = {'twin': t}
        for side in SIDES:
            jid = '%s_%s' % (t, side)
            e = done.get(jid)
            if e is None:
                problems.append('%s: no complete leg in the journal (never '
                                'run, or its face hashes no longer match '
                                'the plan)' % jid)
                continue
            if len(e['runs']) != 3:
                problems.append('%s: incomplete run set (%d of 3 runs)'
                                % (jid, len(e['runs'])))
            elif e['best_ms'] != min(e['runs']):
                problems.append('%s: best_ms %r is not min(runs) %r - a '
                                'corrupt journal entry'
                                % (jid, e['best_ms'], e['runs']))
            else:
                row[side] = e['best_ms']
        if 'base' in row and 'rule' in row:
            row['delta_ms'] = row['base'] - row['rule']
            rows.append(row)
    if problems:
        return {'status': 'ABORT', 'exit': 2, 'problems': problems,
                'rows': rows}
    base_ms = sum(r['base'] for r in rows)
    rule_ms = sum(r['rule'] for r in rows)
    cut = base_ms - rule_ms
    floor_ms = int(round(base_ms * floor_pct / 100.0))
    excess = cut - floor_ms
    ok = cut >= floor_ms
    v = {'status': 'PASS' if ok else 'KILL', 'exit': 0 if ok else 1,
         'problems': [], 'rows': rows, 'base_ms': base_ms,
         'rule_ms': rule_ms, 'cut_ms': cut, 'floor_ms': floor_ms,
         'excess_ms': excess, 'floor_pct': floor_pct,
         'floor_const_ms': FLOOR_CONST_MS,
         'excess_const_ms': cut - FLOOR_CONST_MS,
         'drop_pct': 100.0 * cut / base_ms if base_ms else 0.0,
         'bands': {}, 'band_notes': []}
    for twin in BAND_TWINS:
        band = BAND_NAMES[twin]
        ent = {}
        for side in SIDES:
            e = done.get('%s_s%s' % (twin, side))
            if e and e.get('bands') and band in e['bands']:
                ent[side] = e['bands'][band]
        if 'base' in ent and 'rule' in ent:
            v['bands'][twin] = {'band': band, 'base_ms': ent['base'],
                                'rule_ms': ent['rule'],
                                'delta_ms': ent['base'] - ent['rule']}
        else:
            v['band_notes'].append(
                'band %s (%s): no split timing (evidence only: the verdict '
                'stands on the ten gate legs)' % (band, twin))
    return v


def verdict_lines(v):
    """the verdict block; the LAST line is the verdict: 'GATE ABORT' or
    'GATE: baseline <ms> rule <ms> drop <pct> floor 1.0 -> PASS|KILL'"""
    lines = []
    for p in v['problems']:
        lines.append('  missing/incomplete: %s' % p)
    if v['status'] == 'ABORT':
        lines.append('a truncated session is never a verdict: it is an '
                     'abort, and the resume re-runs the unfinished legs '
                     '(never a KILL)')
        lines.append('GATE ABORT')
        return lines
    lines.append('%-9s %11s %9s %9s' % ('twin', 'baseline ms', 'rule ms',
                                        'delta ms'))
    for r in v['rows']:
        lines.append('%-9s %11d %9d %9d' % (r['twin'], r['base'], r['rule'],
                                            r['delta_ms']))
    lines.append('%-9s %11d %9d %9d' % ('TOTAL', v['base_ms'], v['rule_ms'],
                                        v['cut_ms']))
    for twin, b in sorted(v['bands'].items()):
        lines.append('band %-4s (%s): baseline %d ms rule %d ms delta %d ms'
                     ' (evidence)' % (b['band'], twin, b['base_ms'],
                                       b['rule_ms'], b['delta_ms']))
    for n in v['band_notes']:
        lines.append(n)
    lines.append('floor: %.1f %% of the in-session baseline %d ms = %d ms '
                 '(cut %d, excess %+d ms)'
                 % (v['floor_pct'], v['base_ms'], v['floor_ms'], v['cut_ms'],
                    v['excess_ms']))
    lines.append('floor: the pre-registered constant = %d ms (excess %+d ms)'
                 % (v['floor_const_ms'], v['excess_const_ms']))
    if v['status'] == 'KILL':
        lines.append('below the floor the rule is killed per law 1: revert '
                     'src and the goldens to the stamped baseline, records '
                     'only')
    lines.append('GATE: baseline %d rule %d drop %.2f floor %.1f -> %s'
                 % (v['base_ms'], v['rule_ms'], v['drop_pct'],
                    v['floor_pct'], v['status']))
    return lines


class SharedPortRunner(p26.CardRunner):
    """ONE port, one connection (the fix round 3 law): CardRunner.begin
    builds a fresh board.Board every session, and a second exclusive open
    of the live serial port answers 'port busy' (board.py has no close),
    so a second run_session in the same program could never stage. When a
    connection is already live this begin reuses it: the live board is
    briefly presented as board.Board around the inherited begin, so the
    staging loop runs UNCHANGED (mkdir, fixture re-put, job puts with the
    fetch-back sha256 verify - all genuinely needed again because the
    session end rm'd the binaries and rmdir'd the dir). end() stays as
    inherited: it only rm's files, never closes anything (verified: the
    inherited end runs rm/rmdir commands and board.Board has no close),
    so the shared connection outlives every session. probe_speed26_lega
    is the frozen phase-26 instrument and is NOT edited."""

    def begin(self, jobs, log):
        if self.b is None:
            return p26.CardRunner.begin(self, jobs, log)
        import board
        live = self.b
        saved = board.Board
        board.Board = lambda *a, **kw: live
        try:
            return p26.CardRunner.begin(self, jobs, log)
        finally:
            board.Board = saved


# ------------------------------------------------------------- digest pre-check
def precheck_qemu(faces, checks, kcal, bands, traps, log):
    """laws 2 and 3 before any card ms: every twin/band face runs once
    under qemu and must print the referee check line (baseline == rule
    digests proven before the card pays for either), every Kcal face must
    print its .expect line, and every trap face must answer its .run pin
    (exit + stdout bytes) - a face that would abort the card session never
    reaches the card."""
    host = os.path.join(ROOT, 'host_linux')
    if not (os.path.exists(host) and shutil.which('qemu-arm')):
        raise GateAbort('the digest pre-check needs ./host_linux (make host) '
                        'and qemu-arm; refusing to time unverified faces')
    tmp = os.path.join(ROOT, 'root', 'tmp', 'gate27')
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp)
    shutil.copy(bk.FIXTURE, tmp)

    def run(binp, argv, binary=False):
        shutil.copy(os.path.join(ROOT, binp), tmp)
        return subprocess.run(['qemu-arm', host, '-r',
                               os.path.join(ROOT, 'root'),
                               '/tmp/gate27/' + os.path.basename(binp)]
                              + argv, capture_output=True,
                              text=not binary, timeout=600, cwd=ROOT)

    try:
        for twin in sorted(TWINS):
            for side in SIDES:
                r = run(faces[twin][side]['bin'],
                        bk.argv_for(twin, '/tmp/gate27/prose.txt'))
                got = bk.checks(r.stdout.splitlines())
                if r.returncode or got != [checks[twin]]:
                    raise GateAbort('%s (%s face): digest gate: check %r, '
                                    'referee %r (exit %d) - the session '
                                    'refuses to run'
                                    % (twin, side, got, checks[twin],
                                       r.returncode))
            log('digest pre-check %s: baseline == rule == referee %s'
                % (twin, checks[twin]))
        for twin in BAND_TWINS:
            for side in SIDES:
                r = run(bands[twin][side]['bin'],
                        bk.argv_for(twin, '/tmp/gate27/prose.txt'))
                got = bk.checks(r.stdout.splitlines())
                if r.returncode or got != [checks[twin]]:
                    raise GateAbort('split band %s (%s face): the digest-'
                                    'gated split twin changed the digest: '
                                    'check %r, referee %r'
                                    % (twin, side, got, checks[twin]))
            log('band pre-check %s (%s loop): split digests hold'
                % (twin, BAND_NAMES[twin]))
        for face in ('co', 'ko'):
            r = run(kcal[face]['bin'], KCAL_ARGV)
            got = bk.checks(r.stdout.splitlines())
            if r.returncode or got != [kcal[face]['check']]:
                raise GateAbort('Kcal %s face: harness sanity: check %r, '
                                'expect %r (exit %d)'
                                % (face, got, kcal[face]['check'],
                                   r.returncode))
            log('kcal pre-check %s: %s' % (face, kcal[face]['check']))
        for name in TRAP_NAMES:
            t = traps[name]
            r = run(t['bin'], [], binary=True)
            if r.returncode != t['exit'] or r.stdout != t['out']:
                raise GateAbort('trap %s under qemu: exit %d and %r, the '
                                '.run pin is exit %d and %r - the PC '
                                'reference itself must hold before the '
                                'card leg' % (name, r.returncode,
                                              r.stdout[:120], t['exit'],
                                              t['out'][:120]))
            log('trap pre-check %s: exit %d, %d bytes == the .run pin'
                % (name, r.returncode, len(r.stdout)))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


# ------------------------------------------------------------- card session
def face_check(runner, log, remedy=False):
    """the compiler-face law (probe_speed26_lega's): fetch the two compiler
    faces back and hash them against the stamped phase-27 bytes; a moved
    face voids the session. Run TWICE: before the card minutes (fix round
    3 - a stale face must not be discovered after ~15 min of legs; with
    remedy=True the fix is printed) and again at the session end (faces
    that moved mid-session are a different failure). (Every staged binary,
    trap faces included, is already fetch-hash-verified at put.)"""
    bad = []
    for remote, (want, size) in sorted(PHASE27_FACE.items()):
        data = runner.b.fetch(remote)
        got = p26.sha_of_bytes(data)
        ok = got == want and len(data) == size
        log('card %s %s/%d B %s' % (remote, got[:8], len(data),
                                    'OK' if ok else 'MISMATCH'))
        if not ok:
            bad.append(remote)
            if remedy:
                log('remedy: put the stamped phase-27 face at %s (sha %s, '
                    '%d B), then re-run the same command: the journal '
                    'resumes where it stopped' % (remote, want[:12], size))
    return bad


def run_exit(b, cmd, wait, board):
    """board.run()'s law (write, read until the prompt, strip echo and
    prompt) but KEEPING the [exit N, T ms] line: the trap legs pin the exit
    status beside the stdout bytes. The console cooks LF to CRLF; all
    comparisons happen on the folded (LF) lines, the phase-4b2 house law.
    Returns (rc, stdout lines)."""
    b.s.reset_input_buffer()
    b._write(cmd.encode() + b'\r')
    raw = b._read(wait, 0.3, True).decode('latin-1')
    lines = [l.rstrip() for l in
             raw.replace('\r\n', '\n').replace('\r', '\n').split('\n')]
    if (not lines or not lines[0].strip().endswith(cmd.strip())
            or not board.PROMPT_RE.match(lines[-1])):
        raise board.BoardError('no answer from the board: it may have hung, '
                               'reset it (got %r)' % raw[-120:])
    rc, out = 0, []
    for l in lines[1:]:
        if board.PROMPT_RE.match(l):
            continue
        if board.EXIT_RE.match(l):
            rc = int(l.split()[1].rstrip(','))
            continue
        out.append(l)
    while out and not out[-1]:
        out.pop()
    return rc, out


def trap_legs(runner, traps, log):
    """law 2 on-card: put each trap face (fetch-back hash verified), run
    it, and the stdout bytes plus exit status must equal the PC qemu .run
    pin exactly. A mismatch is a broken session (TrapMismatch): GATE ABORT,
    never a KILL. The twin session that ran before this one ENDED (its
    run_session finally calls CardRunner.end, which rm's the staged
    binaries and rmdir's /tmp/kb26), and the kernel's recv_file opens the
    target plainly and never makes a parent directory: re-create the
    staging dir first, the same spelling CardRunner.begin uses, or every
    trap put lands 'cannot write'."""
    import board
    runner.b.run('mkdir %s' % p26.REMOTE_DIR, 5)
    for name in TRAP_NAMES:
        t = traps[name]
        local = os.path.join(ROOT, t['bin'])
        rname = '%s/%s.bin' % (p26.REMOTE_DIR, name)
        runner.b.put(local, rname)
        back = runner.b.fetch(rname)
        got = p26.sha_of_bytes(back)
        if got != t['bin_sha'] or len(back) != os.path.getsize(local):
            raise TrapMismatch('%s: the put did not land clean: the card '
                               'has %s (%d B), the plan says %s (%d B) - '
                               'nothing pinned'
                               % (name, got[:12], len(back),
                                  t['bin_sha'][:12],
                                  os.path.getsize(local)))
        rc, out = run_exit(runner.b, rname, 120, board)
        got_out = ('\n'.join(out) + '\n').encode('latin-1') if out else b''
        if rc != t['exit'] or got_out != t['out']:
            raise TrapMismatch('%s: the card answered exit %d, stdout %r; '
                               'the PC qemu pin is exit %d, %r - law 2 says '
                               'the trap fires on exactly the same access, '
                               'the session is broken'
                               % (name, rc, got_out[:120], t['exit'],
                                  t['out'][:120]))
        try:
            runner.b.run('rm %s' % rname, 10)
        except board.BoardError:
            pass
        log('trap %s: exit %d, %d stdout bytes identical to the PC pin '
            '(law 2 on-card)' % (name, rc, len(got_out)))


def archive(paths, dest, session, log):
    os.makedirs(dest, exist_ok=True)
    for p in paths:
        if os.path.exists(p):
            dst = os.path.join(dest, '%s.%s' % (session,
                                                os.path.basename(p)))
            shutil.copyfile(p, dst)
            log('archived %s -> %s' % (p, dst))


def _abort(log, journal, reason):
    log('gate session aborted: %s' % reason)
    log('the journal at %s holds every finished leg: re-run the same '
        'command to resume (identical hashes only)' % journal)
    log('GATE ABORT')
    return 2


def main(argv):
    dry = '--dry-run' in argv
    journal = p26._opt(argv, '--journal', JOURNAL_PATH)
    results = p26._opt(argv, '--results', RESULTS_PATH)
    dest = p26._opt(argv, '--archive', None)
    group = p26._opt(argv, '--group', 'rule27')
    port = p26._opt(argv, '--port', None)
    session = 'gate27-%s' % time.strftime('%Y%m%d-%H%M%S')
    log = print
    rc = 2
    fd = None
    try:
        faces, stamps, compilers, kilns = build_faces(log)
        checks = native_checks(log)
        kcal = build_kcal(log)
        traps = build_traps(log)
        bands = build_bands(kilns, compilers, log)
        kjobs = kcal_jobs(kcal, group)
        jobs = plan_jobs(faces, checks, group)
        bjobs = band_jobs(bands, checks, group)
        timed1 = kjobs + jobs    # Kcal first (harness sanity), then twins
        os.makedirs(OUT, exist_ok=True)
        with open(os.path.join(OUT, 'plan.json'), 'w') as f:
            json.dump({'tool': 'gate_speed27', 'session': session,
                       'group': group, 'floor_pct': FLOOR_PCT,
                       'floor_const_ms': FLOOR_CONST_MS,
                       'compilers': compilers, 'stamps': stamps,
                       'plan_order': ([j['id'] for j in timed1]
                                      + ['%s (trap, byte pin)' % n
                                         for n in TRAP_NAMES]
                                      + [j['id'] for j in bjobs]
                                      + ['face-hash end']),
                       'cal': kjobs, 'gate': jobs,
                       'traps': [{'name': n,
                                  **{k: traps[n][k] for k in
                                     ('bin', 'bin_sha', 'md5', 'face_sha',
                                       'exit')},
                                  'out_len': len(traps[n]['out']),
                                  'out_sha256': hashlib.sha256(
                                      traps[n]['out']).hexdigest()}
                                 for n in TRAP_NAMES],
                       'bands': bjobs}, f, indent=1, sort_keys=True)
        for j in timed1:
            log('PLAN %s bin %s sha %s md5 %s argv %s'
                % (j['id'], j['bin'], j['bin_sha'][:12], j['md5'][:8],
                   ' '.join(j['argv'])))
        for name in TRAP_NAMES:
            t = traps[name]
            log('PLAN trap %s bin %s sha %s md5 %s (one run, pin exit %d '
                'and %d stdout bytes)' % (name, t['bin'],
                                          t['bin_sha'][:12], t['md5'][:8],
                                          t['exit'], len(t['out'])))
        for j in bjobs:
            log('PLAN band %s bin %s sha %s md5 %s argv %s'
                % (j['id'], j['bin'], j['bin_sha'][:12], j['md5'][:8],
                   ' '.join(j['argv'])))
        log('plan: %d timed legs (Kcal co+ko FIRST, then %d baseline twin '
            'legs and %d rule twin legs best-of-3, %d split-band legs last '
            'as evidence), %d trap byte legs after the twins, then the '
            'face-hash end (one session, journal %s)'
            % (len(timed1) + len(bjobs), len(TWINS), len(TWINS), len(bjobs),
               len(TRAP_NAMES), journal))
        if dry:
            log('dry run: faces built, paired and stamped, plan written to '
                'build/gate27/plan.json - no board touched')
            rc = 0
            return 0
        if port:
            os.environ['T2DOS_PORT'] = port
        port = find_port()
        log('port %s: taking the one-program lock before touching it' % port)
        fd = acquire_port_lock(port)
        precheck_qemu(faces, checks, kcal, bands, traps, log)
        import board
        runner = SharedPortRunner(bk.FIXTURE)
        # fix round 3: the card's compiler faces are checked BEFORE the
        # card minutes (the real session found a stale phase-26
        # /bin/kiln.bin only at the face-hash end, after every leg had
        # run). This opens the one connection of the whole program; the
        # sessions reuse it (SharedPortRunner), never a second Board.
        runner.b = board.Board()
        # the shield law (fix round 4): the frozen CardRunner.begin
        # swallows a misread on the FIRST command after an open ("the
        # first command after a reset may be misread", probe_speed26_lega
        # begin). Making the face check early made its fetch the first
        # command, losing that shield, so pay it here: one guarded echo
        # before any fetch.
        try:
            runner.b.run('echo hi', 5)
        except board.BoardError:
            pass
        if face_check(runner, log, remedy=True):
            return _abort(log, journal, 'the card carries a stale compiler '
                                        'face before the card minutes: no '
                                        'leg is believed (the remedy is '
                                        'printed above; re-running the '
                                        'same command resumes)')

        def done_for(js):
            entries, torn = p26.read_journal(journal)
            if torn:
                log('journal: dropped a torn last line; that leg re-runs')
            return p26.usable(entries, {j['id']: j for j in js})

        try:
            p26.run_session(runner, timed1, journal, results,
                            session=session, done=done_for(timed1), log=log,
                            compilers=compilers)
        except (p26.SessionAborted, p26.DigestError,
                board.BoardError) as e:
            # a Kcal leg lands here too (its check is the session's first
            # digest gate): the harness or the card is not sane, and no
            # twin leg may run before that
            return _abort(log, journal, 'gate session: %s' % e)
        try:
            trap_legs(runner, traps, log)
        except (TrapMismatch, p26.SessionAborted,
                board.BoardError) as e:
            return _abort(log, journal, 'trap leg on-card (law 2 evidence): '
                                        '%s' % e)
        band_note = None
        try:
            p26.run_session(runner, bjobs, journal, results,
                            session=session, done=done_for(bjobs), log=log,
                            compilers=compilers)
        except (p26.SessionAborted, p26.DigestError,
                board.BoardError) as e:
            band_note = ('split-band legs incomplete: %s (evidence only: '
                         'the verdict stands on the ten gate legs)' % e)
            log(band_note)
        if face_check(runner, log):
            return _abort(log, journal, 'the card compiler faces moved '
                                        'during the session: the leg is '
                                        'void, this needs a fresh session')
        v = load_verdict(journal, jobs, band_jobs=bjobs)
        if band_note:
            v['band_notes'].append(band_note)
        for line in verdict_lines(v):
            log(line)
        rc = v['exit']
        return rc
    except (GateAbort, PortBusy, p26.JournalError) as e:
        log('GATE ABORT: %s' % e)
        log('GATE ABORT')
        return 2
    except Exception as e:
        # the exit-code contract has no leaks: a JobError (the no-time-line
        # console glitch), a BoardError from a face_check fetch-back, a
        # serial-open failure or anything unexpected must never escape as
        # a traceback with Python's exit 1 - the KILL code. No verdict:
        # ABORT (exit 2), journal kept, the reason stamped on the line.
        return _abort(log, journal, 'unexpected %s: %s'
                      % (type(e).__name__, e))
    finally:
        if fd is not None:
            release_port_lock(fd)
        if dest and not dry:
            archive([journal, results, os.path.join(OUT, 'plan.json')],
                    dest, session, log)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
