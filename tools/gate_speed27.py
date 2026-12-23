#!/usr/bin/env python3
"""gate_speed27.py - the CARD gate session runner for kiln phase 27 (the
speed rule, law 1 GATE LAW + law 8 CARD LAW):

  the realized win is the kiln -O card total drop across the 5 kbench twins,
  best-of-3 per face, the baseline re-timed in the SAME session on the SAME
  card, floor 1.0 percent of the in-session baseline (~830 ms of the ~82.8 s
  legA26 total). At or above the floor: GATE PASS. Below it: GATE FAIL, and
  the rule is killed (revert src + goldens, records only - a kill is the
  gate working, not an aborted session). A truncated or incomplete session
  is NEVER a verdict: it is GATE ABORT (exit 2), and the resume law picks
  it up where it stopped.

Exit codes: 0 GATE PASS, 1 GATE FAIL, 2 GATE ABORT (no verdict: port busy,
build/sanity refuse, a digest mismatch, a dead board, a missing leg set).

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

Session (one program on the port, run_session's checkpoint law imported
from probe_speed26_lega, never forked): baseline block first (5 twins,
best-of-3, spec session order), then the rule block, every put verified by
fetch-back hash, every run gated on the manifest check line (law 3: a
digest mismatch stops the session, timings over diverging work are
worthless). Binaries carry both an md5 and a sha256 in the plan; the
put-verify on the card is the probe's fetch-back sha256 law (strictly
stronger than md5; the md5 rides the journal-adjacent plan.json). The
session ends by fetching the card's /bin/kiln.bin and /bin/cc.bin back and
hashing them against the stamped phase-27 faces: a compiler byte that moved
during the session voids it (ABORT, never a KILL).

  python3 tools/gate_speed27.py --dry-run        build faces, pair-check,
      print the plan, write build/gate27/plan.json - no board, no journal
  python3 tools/gate_speed27.py                  the real card session
      [--port P] [--group rule27] [--journal F] [--results F] [--archive DIR]

/tmp-not-persistent law: pass --archive DIR and the tool copies the journal,
results and plan there at the end of EVERY run (abort included); the
CONTROLLER must still put the copy in the SAME shell command, e.g.

  python3 tools/gate_speed27.py --archive build/kb26/gate27; \
  cp -f /tmp/opencode/gate27.jsonl /tmp/opencode/gate27-results.json \
      build/kb26/gate27/ 2>/dev/null; true

Unit tests (offline, no board, no qemu): python3 tools/test_gate27.py.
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
import probe_speed26_lega as p26                                  # noqa: E402

OUT = os.path.join(ROOT, 'build', 'gate27')
JOURNAL_PATH = '/tmp/opencode/gate27.jsonl'
RESULTS_PATH = '/tmp/opencode/gate27-results.json'
REMOTE_FIXTURE = '%s/prose.txt' % p26.REMOTE_DIR   # CardRunner stages it
TWINS = attrib27.TWINS                             # the 5 kbench twins
STAMP = attrib27.STAMP
FLOOR_PCT = 1.0
SIDES = ('base', 'rule')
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
    return faces, stamps, compilers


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
                 'bin': f['bin'], 'bin_sha': f['bin_sha'],
                 'md5': f['md5'], 'face_sha': f['face_sha'],
                 'check': checks[twin], 'tag': '%s-%s' % (group, side)}
            if with_argv:
                j['argv'] = bk.argv_for(twin, REMOTE_FIXTURE)
            jobs.append(j)
    return jobs


# ------------------------------------------------------------- verdict
def load_verdict(journal_path, jobs, floor_pct=FLOOR_PCT):
    """the gate math over the journal: per-twin best-of-3 band deltas, the
    totals, the floor as floor_pct of the IN-SESSION baseline, the excess.
    Every leg needs a usable entry (both hashes match the plan) with a
    complete, well-formed best-of-3 - a missing or incomplete leg set is an
    ABORT, never extrapolated, never a FAIL."""
    by_id = {j['id']: j for j in jobs}
    twins = sorted({j['twin'] for j in jobs})
    problems = []
    if not twins:
        problems.append('the plan carries no twins: there is nothing to price')
    try:
        entries, _torn = p26.read_journal(journal_path)
    except p26.JournalError as e:
        return {'status': 'ABORT', 'exit': 2, 'problems': [str(e)],
                'rows': []}
    done = p26.usable(entries, by_id)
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
    return {'status': 'PASS' if ok else 'FAIL', 'exit': 0 if ok else 1,
            'problems': [], 'rows': rows, 'base_ms': base_ms,
            'rule_ms': rule_ms, 'cut_ms': cut, 'floor_ms': floor_ms,
            'excess_ms': excess, 'floor_pct': floor_pct}


def print_verdict(v, log):
    for p in v['problems']:
        log('  missing/incomplete: %s' % p)
    if v['status'] == 'ABORT':
        log('a truncated session is never a verdict: it is an abort, and '
            'the resume re-runs the unfinished legs (never a KILL)')
        log('GATE ABORT')
        return
    log('%-9s %11s %9s %9s' % ('twin', 'baseline ms', 'rule ms', 'delta ms'))
    for r in v['rows']:
        log('%-9s %11d %9d %9d' % (r['twin'], r['base'], r['rule'],
                                   r['delta_ms']))
    log('%-9s %11d %9d %9d' % ('TOTAL', v['base_ms'], v['rule_ms'],
                               v['cut_ms']))
    log('floor %.1f %% of the in-session baseline: %d ms'
        % (v['floor_pct'], v['floor_ms']))
    log('cut %d ms, EXCESS %+d ms over the floor'
        % (v['cut_ms'], v['excess_ms']))
    if v['status'] == 'FAIL':
        log('below the floor the rule is killed per law 1: revert src and '
            'the goldens to the stamped baseline, records only')
    log('GATE %s' % v['status'])


# ------------------------------------------------------------- digest pre-check
def precheck_qemu(faces, checks, log):
    """law 3 before any card ms: every face runs once under qemu and must
    print the referee check line, so baseline and rule digests are proven
    equal before the card pays for either."""
    host = os.path.join(ROOT, 'host_linux')
    if not (os.path.exists(host) and shutil.which('qemu-arm')):
        raise GateAbort('the digest pre-check needs ./host_linux (make host) '
                        'and qemu-arm; refusing to time unverified faces')
    tmp = os.path.join(ROOT, 'root', 'tmp', 'gate27')
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp)
    shutil.copy(bk.FIXTURE, tmp)
    try:
        for twin in sorted(TWINS):
            for side in SIDES:
                f = '%s_%s.bin' % (twin, side)
                shutil.copy(os.path.join(ROOT, faces[twin][side]['bin']), tmp)
                argv = bk.argv_for(twin, '/tmp/gate27/prose.txt')
                r = subprocess.run(['qemu-arm', host, '-r',
                                    os.path.join(ROOT, 'root'),
                                    '/tmp/gate27/' + f] + argv,
                                   capture_output=True, text=True,
                                   timeout=600, cwd=ROOT)
                got = bk.checks(r.stdout.splitlines())
                if r.returncode or got != [checks[twin]]:
                    raise GateAbort('%s (%s face): digest gate: check %r, '
                                    'referee %r (exit %d) - the session '
                                    'refuses to run'
                                    % (twin, side, got, checks[twin],
                                       r.returncode))
            log('digest pre-check %s: baseline == rule == referee %s'
                % (twin, checks[twin]))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


# ------------------------------------------------------------- card session
def face_check(runner, log):
    """end-of-session law: fetch the two compiler faces back and hash them
    against the stamped phase-27 bytes; a moved face voids the session."""
    bad = []
    for remote, (want, size) in sorted(PHASE27_FACE.items()):
        data = runner.b.fetch(remote)
        got = p26.sha_of_bytes(data)
        ok = got == want and len(data) == size
        log('card %s %s/%d B %s' % (remote, got[:8], len(data),
                                    'OK' if ok else 'MISMATCH'))
        if not ok:
            bad.append(remote)
    return bad


def archive(paths, dest, session, log):
    os.makedirs(dest, exist_ok=True)
    for p in paths:
        if os.path.exists(p):
            dst = os.path.join(dest, '%s.%s' % (session,
                                                os.path.basename(p)))
            shutil.copyfile(p, dst)
            log('archived %s -> %s' % (p, dst))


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
        faces, stamps, compilers = build_faces(log)
        checks = native_checks(log)
        jobs = plan_jobs(faces, checks, group)
        os.makedirs(OUT, exist_ok=True)
        with open(os.path.join(OUT, 'plan.json'), 'w') as f:
            json.dump({'tool': 'gate_speed27', 'session': session,
                       'group': group, 'floor_pct': FLOOR_PCT,
                       'compilers': compilers, 'stamps': stamps,
                       'jobs': jobs}, f, indent=1, sort_keys=True)
        for j in jobs:
            log('PLAN %s bin %s sha %s md5 %s argv %s'
                % (j['id'], j['bin'], j['bin_sha'][:12], j['md5'][:8],
                   ' '.join(j['argv'])))
        log('plan: %d legs (%d baseline then %d rule, best-of-3 each, one '
            'session, journal %s)' % (len(jobs), len(TWINS), len(TWINS),
                                      journal))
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
        precheck_qemu(faces, checks, log)
        import board
        runner = p26.CardRunner(bk.FIXTURE)
        entries, torn = p26.read_journal(journal)
        done = p26.usable(entries, {j['id']: j for j in jobs})
        if torn:
            log('journal: dropped a torn last line; that leg re-runs')
        try:
            p26.run_session(runner, jobs, journal, results, session=session,
                            done=done, log=log, compilers=compilers)
        except (p26.SessionAborted, p26.DigestError, board.BoardError) as e:
            log('gate session aborted: %s' % e)
            log('the journal at %s holds every finished leg: re-run the '
                'same command to resume (identical hashes only)' % journal)
            log('GATE ABORT')
            return 2
        if face_check(runner, log):
            log('the card compiler faces moved during the session: the leg '
                'is void, this needs a fresh session')
            log('GATE ABORT')
            return 2
        v = load_verdict(journal, jobs)
        print_verdict(v, log)
        rc = v['exit']
        return rc
    except (GateAbort, PortBusy, p26.JournalError) as e:
        log('GATE ABORT: %s' % e)
        log('GATE ABORT')
        return 2
    finally:
        if fd is not None:
            release_port_lock(fd)
        if dest and not dry:
            archive([journal, results, os.path.join(OUT, 'plan.json')],
                    dest, session, log)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
