#!/usr/bin/env python3
"""test_gate27.py - offline unit fixtures for tools/gate_speed27.py (the
phase-27 speed gate tool). No board port, no serial, no qemu (the board
module is imported for BoardError and the prompt/exit regexes, and stub
boards record the trap-leg and run_exit laws): pure math on fake
journals, the pair-diff sanity classifier on hand-written .s texts, the
FULL plan order pins (Kcal co/ko first, baseline twins, rule twins, trap
byte legs, split-band evidence, face-hash end), the trap mkdir-before-put
law, the exit-line parse law, the no-leak exit-code contract, the
port-lock law, and one --dry-run subprocess walk of the plan.

  python3 tests/probes/speed27/test_gate27.py   prints 'ok: N ...' on success

The verdict math is hand-computed per the GATE LAW: an 82800 ms in-session
baseline puts the 1.0 percent floor at 828 ms; a 750 ms cut is a KILL, a
900 ms cut is a PASS. A missing or incomplete leg set is an ABORT (exit 2,
never a FAIL and never a KILL): a truncated session is no verdict.
"""
import contextlib
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import types

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import bench_kiln as bk                                            # noqa: E402
import board as board_mod                                          # noqa: E402
import gate_speed27 as g                                           # noqa: E402
import probe_speed26_lega as p26                                   # noqa: E402

TMP = tempfile.mkdtemp(prefix='gate27-test-')
FAILS = []
N = [0]


def check(name, cond, detail=''):
    N[0] += 1
    if not cond:
        FAILS.append('%s: %s' % (name, detail))
        print('FAIL %s %s' % (name, detail))


# ------------------------------------------------------------- classifier
# synthetic faces: two functions, stamps ride the file tail (the shape the
# committed rule emits, see tests/kbench/checksum.kiln -O -S)
def face(body_main, body_other='', stamp_lines=()):
    out = ['\t.code']
    if body_other:
        out += ['\t.global\tother', 'other:'] + body_other
    out += ['\t.global\tmain', 'main:'] + body_main
    out += ['\t.data', 'pool:'] + list(stamp_lines)
    return '\n'.join(out) + '\n'

BASE_S = face(['\tpush {r7, lr}', 'kL1:', '\tldr r0, [r7, #-8]', '\tb kL1'])


def entry_lines(base_text, rule_text):
    return g.classify_pair(base_text.splitlines(), rule_text.splitlines())


FIRED_S = face(['\tpush {r7, lr}', 'kL1:', '\tadd r3, r3, #4', '\tb kL1'],
               stamp_lines=['# KOPTFIRE 19 main txt stride 1 step 1'])
OUTSIDE_S = face(['\tpush {r7, lr}', 'kL1:', '\tldr r0, [r7, #-8]', '\tb kL1'],
                 body_other=['\tmov r0, r0', '\tmov r1, r1'],
                 stamp_lines=['# KOPTFIRE 19 main txt stride 1 step 1'])


def t_classifier():
    ok, n, probs = entry_lines(BASE_S, BASE_S)
    check('identical pair', ok and n == 0 and not probs, str(probs))
    ok, n, probs = entry_lines(BASE_S, FIRED_S)
    check('firing pair attributed', ok and n == 1 and not probs, str(probs))
    ok, n, probs = entry_lines(FIRED_S, FIRED_S)
    check('stamps on the BASELINE face refuse (the NO-OP rebuild trap)',
          (not ok) and any('NO-OP' in p for p in probs), str(probs))
    ok, n, probs = entry_lines(BASE_S, OUTSIDE_S)
    check('moved lines outside a stamped function refuse',
          (not ok) and any('outside' in p for p in probs), str(probs))
    moved_no_stamp = face(['\tpush {r4, r7, lr}', 'kL1:', '\tldr r0, [r7, #-8]',
                           '\tb kL1'])
    ok, n, probs = entry_lines(BASE_S, moved_no_stamp)
    check('a moved face with zero stamps refuses (collateral)',
          (not ok) and any('zero stamps' in p for p in probs), str(probs))
    stamped_identical = face(['\tpush {r7, lr}', 'kL1:', '\tldr r0, [r7, #-8]',
                              '\tb kL1'],
                             stamp_lines=['# KOPTFIRE 19 main txt stride 1 step 1'])
    ok, n, probs = entry_lines(BASE_S, stamped_identical)
    check('stamps with no moved line refuse', (not ok) and bool(probs),
          str(probs))


# ------------------------------------------------------------- verdict math
TWINS = ['checksum', 'wordfreq']


def mkjob(twin, side, bin_sha='aa', face_sha='bb'):
    return {'id': '%s_%s' % (twin, side), 'twin': twin, 'face': side,
            'bin': 'build/gate27/%s_%s.bin' % (twin, side),
            'bin_sha': bin_sha, 'face_sha': face_sha,
            'check': 'check 42', 'tag': 'rule27-' + side, 'argv': []}


def mkplan(twins=TWINS):
    jobs = []
    for side in ('base', 'rule'):
        for t in twins:
            jobs.append(mkjob(t, side))
    return jobs


def mkle(twin, side, runs, bin_sha='aa', face_sha='bb', best=None):
    return {'id': '%s_%s' % (twin, side), 'bin_sha': bin_sha,
            'face_sha': face_sha, 'runs': runs, 'best_ms': min(runs)
            if best is None else best, 'ts': 1, 'tag': 'rule27-' + side}


def write_journal(lines):
    p = os.path.join(TMP, 'j.jsonl')
    with open(p, 'w') as f:
        for l in lines:
            f.write(l if isinstance(l, str) else
                    json.dumps(l, sort_keys=True) + '\n')
    return p


def entry_journals(base_runs_a, base_runs_b, rule_runs_a, rule_runs_b=None):
    """a journal for the 2-twin plan; pass rule_runs_b=None to leave that
    leg out entirely (the missing-leg fixture)"""
    out = [mkle('checksum', 'base', base_runs_a),
           mkle('wordfreq', 'base', base_runs_b),
           mkle('checksum', 'rule', rule_runs_a)]
    if rule_runs_b is not None:
        out.append(mkle('wordfreq', 'rule', rule_runs_b))
    return out


def t_verdict_math():
    jobs = mkplan()
    # hand-computed floor: baseline bests 50000 + 32800 = 82800, floor 828.
    # a 900 ms cut (450 + 450) clears it: PASS, excess +72.
    v = g.load_verdict(write_journal(entry_journals([50003, 50001, 50000],
                                                    [32805, 32800, 32802],
                                                    [49600, 49550, 49700],
                                                    [32400, 32350, 32500])),
                       jobs)
    check('900 ms cut PASSes', v['status'] == 'PASS' and v['exit'] == 0,
          json.dumps(v))
    check('totals and floor math', v['base_ms'] == 82800
          and v['rule_ms'] == 81900 and v['cut_ms'] == 900, json.dumps(v))
    # 900 - 828 = 72; pin the floor and excess split
    check('floor/excess math', v['floor_ms'] == 828 and v['excess_ms'] == 72,
          json.dumps(v))
    # a 750 ms cut (450 + 300) sits under the 828 floor: KILL
    v = g.load_verdict(write_journal(entry_journals([50000, 50002, 50001],
                                                    [32800, 32803, 32801],
                                                    [49600, 49550, 49560],
                                                    [32600, 32500, 32550])),
                       jobs)
    check('750 ms cut KILLs', v['status'] == 'KILL' and v['exit'] == 1,
          json.dumps(v))
    check('KILL excess is negative', v['cut_ms'] == 750
          and v['excess_ms'] == -78, json.dumps(v))
    # the verdict line, hand-computed drop values: 800/80000 = 1.00 PASS,
    # 720/80000 = 0.90 KILL (floor 800 / 830 ms constants both print; the
    # drop prints two decimals so a 0.96 cut never renders '1.0 -> KILL')
    v = g.load_verdict(write_journal(entry_journals([50000, 50002, 50001],
                                                    [30000, 30001, 30003],
                                                    [49800, 49750, 49790],
                                                    [29650, 29450, 29500])),
                       mkplan())
    check('verdict line PASS',
          g.verdict_lines(v)[-1] == 'GATE: baseline 80000 rule 79200 '
          'drop 1.00 floor 1.0 -> PASS', json.dumps(v))
    v = g.load_verdict(write_journal(entry_journals([50000, 50002, 50001],
                                                    [30000, 30001, 30003],
                                                    [49800, 49750, 49790],
                                                    [29530, 29560, 29550])),
                       mkplan())
    lines = g.verdict_lines(v)
    check('verdict line KILL',
          lines[-1] == 'GATE: baseline 80000 rule 79280 drop 0.90 '
          'floor 1.0 -> KILL', json.dumps(v))
    check('both floors print', any('800 ms' in l for l in lines)
          and any('830 ms' in l for l in lines), str(lines))
    # the reviewer's render trap: a 768/80000 = 0.96 % cut prints '0.96',
    # never a one-decimal '1.0' glued to '-> KILL'
    v = g.load_verdict(write_journal(entry_journals([50000, 50002, 50001],
                                                    [30000, 30001, 30003],
                                                    [49800, 49750, 49790],
                                                    [29482, 29490, 29500])),
                       mkplan())
    check('drop prints two decimals',
          g.verdict_lines(v)[-1] == 'GATE: baseline 80000 rule 79232 '
          'drop 0.96 floor 1.0 -> KILL', json.dumps(v))
    check('ABORT ends with GATE ABORT',
          g.verdict_lines(g.load_verdict(write_journal([]), []))[-1]
          == 'GATE ABORT')


def t_verdict_abort():
    jobs = mkplan()
    # one rule leg missing entirely: ABORT (exit 2), never FAIL
    v = g.load_verdict(write_journal(entry_journals([50000, 50001, 50002],
                                                    [32800, 32801, 32802],
                                                    [49000, 49001, 49002],
                                                    )[:3]), jobs)
    check('missing leg ABORTs not FAILs', v['status'] == 'ABORT'
          and v['exit'] == 2 and 'wordfreq_rule' in ' '.join(v['problems']),
          json.dumps(v))
    # an incomplete run set (2 runs) is the same class
    v = g.load_verdict(write_journal(entry_journals([50000, 50001, 50002],
                                                    [32800, 32801, 32802],
                                                    [49000, 49001],
                                                    [32100, 32101, 32102])),
                       jobs)
    check('incomplete runs ABORT', v['status'] == 'ABORT'
          and any('run set' in p for p in v['problems']), json.dumps(v))
    # a best_ms that is not the min of its runs is a corrupt entry
    v = g.load_verdict(write_journal(entry_journals([50000, 50001, 50002],
                                                    [32800, 32801, 32802],
                                                    [49000, 49001, 49002],
                                                    [32100, 32101, 32102],
                                                    )[:3] + [mkle('wordfreq', 'rule', [32100, 32101, 32102], best=39999)]),
                       jobs)
    check('best_ms != min(runs) ABORTs', v['status'] == 'ABORT'
          and any('best_ms' in p for p in v['problems']), json.dumps(v))
    # an entry whose hashes no longer match the plan (a stale resume) never
    # counts: the face was rebuilt, the twin has no usable baseline
    v = g.load_verdict(write_journal([mkle('checksum', 'base', [50000, 1, 2],
                                           bin_sha='stale'),
                                      mkle('wordfreq', 'base', [32800, 1, 2]),
                                      mkle('checksum', 'rule', [49000, 1, 2]),
                                      mkle('wordfreq', 'rule', [32100, 1, 2])]),
                       jobs)
    check('stale-hash entry never counts', v['status'] == 'ABORT'
          and 'checksum_base' in ' '.join(v['problems']), json.dumps(v))
    # a torn last line drops that leg: the session never finished it
    p = write_journal([mkle('checksum', 'base', [50000, 1, 2]),
                       '{"id": "wordfreq_base", "runs": [7, '])
    v = g.load_verdict(p, jobs)
    check('torn tail never extrapolates', v['status'] == 'ABORT',
          json.dumps(v))
    # zero twins in the plan: nothing to price, ABORT (never a silent PASS)
    v = g.load_verdict(write_journal([]), [])
    check('zero-twin plan ABORTs', v['status'] == 'ABORT' and v['exit'] == 2,
          json.dumps(v))


# ------------------------------------------------------------- plan order
def t_plan_order():
    faces = {}
    checks = {}
    for i, t in enumerate(['wordfreq', 'checksum', 'argwalk', 'hexfmt',
                           'linecount']):
        checks[t] = 'check %d' % (40 + i)
        faces[t] = {'base': {'bin': 'b/%s_base.bin' % t, 'bin_sha': 'a%d' % i,
                             'md5': 'm%d' % i, 'face_sha': 'kilnoff'},
                    'rule': {'bin': 'b/%s_rule.bin' % t, 'bin_sha': 'r%d' % i,
                             'md5': 'n%d' % i, 'face_sha': 'kilnon'}}
    jobs = g.plan_jobs(faces, checks, 'rule27')
    check('ten legs planned', len(jobs) == 10, str(len(jobs)))
    sides = [j['face'] for j in jobs]
    check('baseline block first, rule block second (spec session order)',
          sides == ['base'] * 5 + ['rule'] * 5, str(sides))
    names = [j['twin'] for j in jobs]
    check('twins sorted inside each block',
          names[:5] == sorted(names[:5]) and names[5:] == names[:5],
          str(names))
    check('ids unique', len({j['id'] for j in jobs}) == 10)
    ck = [j for j in jobs if j['twin'] == 'checksum'][0]
    aw = [j for j in jobs if j['twin'] == 'argwalk'][0]
    import bench_kiln as bk
    want = bk.argv_for('checksum', g.REMOTE_FIXTURE)
    check('checksum argv carries the card fixture path',
          ck['argv'] == want, '%r want %r' % (ck['argv'], want))
    check('argwalk argv is its target list',
          aw['argv'] == bk.argv_for('argwalk', ''), str(aw['argv']))
    check('face_sha separates baseline from rule faces',
          {j['face_sha'] for j in jobs} == {'kilnoff', 'kilnon'})


# ------------------------------------------------------------- full plan order
def fake_faces(prefix='b'):
    faces, checks = {}, {}
    for i, t in enumerate(['wordfreq', 'checksum', 'argwalk', 'hexfmt',
                           'linecount']):
        checks[t] = 'check %d' % (40 + i)
        faces[t] = {s: {'bin': '%s/%s_%s.bin' % (prefix, t, s),
                        'bin_sha': '%s%d' % (s[0], i), 'md5': 'm%d' % i,
                        'face_sha': 'kiln' + s} for s in ('base', 'rule')}
    return faces, checks


def fake_kcal():
    return {f: {'bin': 'b/kcal_%s.bin' % f, 'bin_sha': 'k' + f, 'md5': 'm',
                'face_sha': 'f' + f, 'check': 'check 100000069'}
            for f in ('co', 'ko')}


def fake_bands():
    return {t: {s: {'bin': 'b/%s_s%s.bin' % (t, s),
                    'bin_sha': 's%s%s' % (t[0], s), 'md5': 'm',
                    'face_sha': 'kiln' + s}
                for s in ('base', 'rule')} for t in g.BAND_TWINS}


def t_full_plan():
    faces, checks = fake_faces()
    kjobs = g.kcal_jobs(fake_kcal(), 'rule27')
    jobs = g.plan_jobs(faces, checks, 'rule27')
    bjobs = g.band_jobs(fake_bands(), checks, 'rule27')
    order = ([j['id'] for j in kjobs + jobs] + list(g.TRAP_NAMES)
             + [j['id'] for j in bjobs] + ['face-hash end'])
    check('Kcal co/ko legs come FIRST',
          order[:2] == ['kcal_co', 'kcal_ko'], str(order))
    check('traps run after the twins',
          order[12:14] == ['trap_boundary', 'trap_wrap'], str(order))
    check('split-band legs after the traps',
          order[14:18] == ['checksum_sbase', 'checksum_srule',
                           'linecount_sbase', 'linecount_srule'], str(order))
    check('face-hash check ends the session', order[-1] == 'face-hash end',
          str(order))
    check('kcal legs are kernel jobs with the x argv',
          all(j['kind'] == 'kernel' and j['argv'] == ['x'] for j in kjobs))
    check('kcal check is the pinned expect line',
          all(j['check'] == 'check 100000069' for j in kjobs))
    check('band legs are split jobs with the twin argv',
          all(j['kind'] == 'split'
              and j['argv'] == bk.argv_for(j['twin'], g.REMOTE_FIXTURE)
              for j in bjobs))
    check('band tags carry group and side',
          {j['tag'] for j in bjobs} == {'rule27-band-base',
                                        'rule27-band-rule'})


def t_exec_contract():
    """CardRunner.exec_job keys the argv choice off job['kind']: every plan
    leg must carry one (kernel -> its own argv, baseline/split -> the
    twin's argv); a missing kind is a KeyError ON the card"""
    class StubB:
        def run(self, cmd, wait):
            self.cmd = cmd
            return []
    runner = p26.CardRunner.__new__(p26.CardRunner)
    runner.bk = bk
    runner.b = StubB()
    kj = {'id': 'kcal_ko', 'kind': 'kernel', 'argv': ['x']}
    tj = {'id': 'checksum_base', 'kind': 'baseline', 'twin': 'checksum'}
    bj = {'id': 'checksum_srule', 'kind': 'split', 'twin': 'checksum'}
    runner.remote = [(kj['id'], '/tmp/kb26/kcal_ko.bin'),
                     (tj['id'], '/tmp/kb26/checksum_base.bin'),
                     (bj['id'], '/tmp/kb26/checksum_srule.bin')]
    runner.exec_job(kj, 0)
    check('kcal leg runs with its own argv',
          runner.b.cmd == '/tmp/kb26/kcal_ko.bin x', runner.b.cmd)
    runner.exec_job(tj, 0)
    check('twin leg runs with the twin argv',
          runner.b.cmd == '/tmp/kb26/checksum_base.bin ' + g.REMOTE_FIXTURE,
          runner.b.cmd)
    runner.exec_job(bj, 0)
    check('band leg runs with the twin argv',
          runner.b.cmd == '/tmp/kb26/checksum_srule.bin ' + g.REMOTE_FIXTURE,
          runner.b.cmd)


def t_kcal_first():
    """harness sanity: a Kcal leg missing its pinned check kills the
    session while it is the FIRST job - no twin leg may have run"""
    timed1 = g.kcal_jobs(fake_kcal(), 'rule27') + mkplan()
    journal = os.path.join(TMP, 'kcalabort.jsonl')
    try:
        p26.run_session(p26.FakeRunner(digests={'kcal_co': 'check WRONG'}),
                        timed1, journal, journal + '.res', session='t',
                        compilers={})
        check('kcal mismatch aborts', False, 'no DigestError raised')
    except p26.DigestError as e:
        check('kcal mismatch aborts', 'kcal_co' in str(e), str(e))
    except Exception as e:                          # noqa: BLE001
        check('kcal mismatch aborts', False, 'wrong error: %r' % (e,))
    entries, _ = p26.read_journal(journal)
    check('no twin leg ran before the Kcal gate passed', entries == [],
          json.dumps(entries))


def t_trap_pins():
    for name in g.TRAP_NAMES:
        rc, out = g.trap_pin(name)
        check('trap %s pins exit 1' % name, rc == 1, str(rc))
        check('trap %s pins the trap line bytes' % name,
              b'index out of bounds' in out and out.endswith(b'\n'),
              repr(out[:60]))


# ------------------------------------------------- trap legs on a stub board
class StubBoard:
    """Records put/fetch/run/read events in ORDER for trap_legs, answers
    each trap face with its pinned bytes plus the [exit N, T ms] line, and
    keeps the fetch-back sha honest by returning the bytes that were put.
    Nothing here opens a port: the port law lives in board.Board itself."""

    def __init__(self, pins):                   # name -> (exit, out bytes)
        self.pins = pins
        self.events = []
        self.files = {}
        self._cmd = ''
        self.s = self                           # run_exit calls b.s.reset

    def reset_input_buffer(self):
        pass

    def run(self, cmd, wait=3.0):
        self.events.append(('run', cmd))
        return []

    def put(self, local, remote):
        self.files[remote] = open(local, 'rb').read()
        self.events.append(('put', remote))

    def fetch(self, remote, local=None, size=None):
        self.events.append(('fetch', remote))
        return self.files[remote]

    def _write(self, data):
        self._cmd = data.decode('latin-1')[:-1]     # drop the \r

    def _read(self, wait=3.0, quiet=0.3, until_prompt=False):
        name = self._cmd.rsplit('/', 1)[1][:-4]     # /tmp/kb26/<name>.bin
        rc, out = self.pins[name]
        body = out.decode('latin-1').replace('\n', '\r\n')
        return (self._cmd + '\r\n' + body + '\r\n[exit %d, 42 ms]\r\n'
                'T2>' % rc).encode('latin-1')


def t_trap_session_order():
    """CRITICAL law: the twin session that runs before the traps ENDED
    (run_session's finally -> CardRunner.end rm's the binaries and rmdir's
    /tmp/kb26), and the kernel's recv_file never makes a parent directory:
    trap_legs must re-mkdir BEFORE its first put or every real session
    lands 'cannot write' and aborts"""
    pins = {n: g.trap_pin(n) for n in g.TRAP_NAMES}
    traps = {}
    for n in g.TRAP_NAMES:
        p = os.path.join(TMP, n + '.face')
        with open(p, 'wb') as f:
            f.write(b'\x7fELF fake trap face ' + n.encode())
        traps[n] = {'bin': os.path.relpath(p, ROOT), 'bin_sha': g.sha_file(p),
                    'md5': '', 'face_sha': 'f', 'exit': pins[n][0],
                    'out': pins[n][1]}
    stub = StubBoard(pins)
    g.trap_legs(types.SimpleNamespace(b=stub), traps, lambda msg: None)
    mkdirs = [i for i, e in enumerate(stub.events)
              if e == ('run', 'mkdir %s' % p26.REMOTE_DIR)]
    puts = [i for i, e in enumerate(stub.events) if e[0] == 'put']
    check('trap_legs re-creates /tmp/kb26 before any put (the end-of-'
          'session rmdir law)', mkdirs and mkdirs[0] < min(puts),
          str(stub.events[:4]))
    check('both trap faces put, fetch-verified and answered their pins',
          all(('put', '%s/%s.bin' % (p26.REMOTE_DIR, n)) in stub.events
              and ('fetch', '%s/%s.bin' % (p26.REMOTE_DIR, n)) in stub.events
              for n in g.TRAP_NAMES), str(stub.events))
    # the byte pin binds: one byte of the stdout pin, changed, is a
    # TrapMismatch (ABORT territory), never a silent pass
    bad = dict(pins)
    rc, out = pins['trap_wrap']
    bad['trap_wrap'] = (rc, out.replace(b'1073741824', b'1073741823'))
    try:
        g.trap_legs(types.SimpleNamespace(b=StubBoard(bad)), traps,
                    lambda msg: None)
        check('a card byte differing from the .run pin aborts', False,
              'no TrapMismatch raised')
    except g.TrapMismatch as e:
        check('a card byte differing from the .run pin aborts',
              'trap_wrap' in str(e), str(e))


def t_run_exit():
    """the exit-line law board.run cannot give: [exit N, T ms] parsed to
    rc, echo/prompt stripped, console CRLF folded, trailing blanks trimmed
    (all on a stub board, no port)"""
    def stub(raw):
        class B:
            def __init__(self):
                self.s = self

            def reset_input_buffer(self):
                pass

            def _write(self, data):
                pass

            def _read(self, wait, quiet, until_prompt):
                return raw
        return B()

    rc, out = g.run_exit(stub(b'prog\r\nalpha\r\nbeta\r\n\r\n'
                              b'[exit 1, 42 ms]\r\nT2>'), 'prog', 5,
                         board_mod)
    check('run_exit parses [exit 1, 42 ms]', rc == 1, str(rc))
    check('run_exit strips echo/prompt/exit, folds CRLF, trims blanks',
          out == ['alpha', 'beta'], str(out))
    rc, out = g.run_exit(stub(b'prog\r\ndone\r\nT2>'), 'prog', 5,
                         board_mod)
    check('no exit line is exit 0', rc == 0 and out == ['done'],
          '%d %r' % (rc, out))
    try:
        g.run_exit(stub(b'prog\r\ndone\r\n'), 'prog', 5, board_mod)
        check('a prompt that never comes back raises BoardError', False,
              'no error raised')
    except board_mod.BoardError:
        check('a prompt that never comes back raises BoardError', True)
    try:
        g.run_exit(stub(b'noise without echo\r\nT2>'), 'prog', 5,
                   board_mod)
        check('a missing echo raises BoardError', False, 'no error raised')
    except board_mod.BoardError:
        check('a missing echo raises BoardError', True)


def t_abort_contract():
    """the exit-code contract has no leaks: an unexpected error (JobError
    from a no-time-line console glitch mid-twins, BoardError from a
    face_check fetch-back, a serial-open failure) must leave GATE ABORT
    exit 2 with the reason stamped - never a traceback escaping to exit 1,
    which is the KILL code for exit-code-only tooling"""
    faces, checks = fake_faces()
    journal = os.path.join(TMP, 'abort-main.jsonl')
    patched = {'build_faces': lambda log: (faces, {}, {},
                                           {'base': 'off', 'rule': 'on'}),
               'native_checks': lambda log: checks,
               'build_kcal': lambda log: fake_kcal(),
               'build_traps': lambda log: {
                   n: {'bin': 'b/t.bin', 'bin_sha': 'a', 'md5': 'm',
                       'face_sha': 'f', 'exit': 1, 'out': b'x\n'}
                   for n in g.TRAP_NAMES},
               'build_bands': lambda kilns, compilers, log: fake_bands(),
               'find_port': lambda: '/dev/fake-port',
               'acquire_port_lock': lambda p: -7,
               'release_port_lock': lambda fd: None,
               'precheck_qemu': lambda *a: None,
               'trap_legs': lambda runner, traps, log: None,
               'face_check': lambda runner, log, remedy=False: []}
    orig_g = {k: getattr(g, k) for k in patched}
    orig_p = {k: getattr(p26, k) for k in ('run_session', 'CardRunner')}
    orig_board_cls = board_mod.Board
    board_mod.Board = lambda *a, **kw: types.SimpleNamespace(
        run=lambda cmd, wait=3.0: [])
    try:
        for k, v in patched.items():
            setattr(g, k, v)
        p26.CardRunner = lambda fixture: types.SimpleNamespace(b=None)

        def job_error(*a, **kw):
            raise p26.JobError('FAKE checksum_base run 2: no time line '
                               '(console glitch)')
        p26.run_session = job_error
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = g.main(['--journal', journal])
        lines = buf.getvalue().splitlines()
        check('a JobError mid-twins is ABORT exit 2, never a KILL exit 1',
              rc == 2 and lines[-1] == 'GATE ABORT'
              and any('JobError' in l for l in lines), '%d %r' % (rc, lines))

        p26.run_session = lambda *a, **kw: []

        def face_dies(runner, log, remedy=False):
            # the early face check (remedy=True) passes; the end-of-session
            # fetch-back is what dies: faces moved mid-session
            if not remedy:
                raise board_mod.BoardError('FAKE board died on the '
                                           'fetch-back')
            return []
        g.face_check = face_dies
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = g.main(['--journal', journal])
        lines = buf.getvalue().splitlines()
        check('a BoardError at the face-hash end is ABORT exit 2',
              rc == 2 and lines[-1] == 'GATE ABORT'
              and any('BoardError' in l for l in lines), '%d %r' % (rc,
                                                                    lines))
    finally:
        for k, v in orig_g.items():
            setattr(g, k, v)
        for k, v in orig_p.items():
            setattr(p26, k, v)
        board_mod.Board = orig_board_cls


# ------------------------------------------------- the whole card on a stub
def realify(obj, tag):
    """give every fake face a real file on disk and an honest sha256: the
    real CardRunner.begin hashes the local binary next to the fetch-back"""
    if isinstance(obj, dict):
        if 'bin' in obj and 'bin_sha' in obj:
            p = os.path.join(TMP, tag + '.bin')
            with open(p, 'wb') as f:
                f.write(b'\x7fELF fake face ' + tag.encode())
            obj['bin'] = os.path.relpath(p, ROOT)
            obj['bin_sha'] = g.sha_file(p)
        else:
            for k, v in obj.items():
                realify(v, '%s_%s' % (tag, k))


class PortStub:
    """A whole-card stub of the serial port for the full main() flow: it
    answers shell commands and staged-binary runs, keeps put bytes for an
    honest fetch-back, serves the run_exit raw-read contract for the trap
    legs, and hands out the /bin compiler faces. The test counts Board()
    constructions by installing it as board.Board."""

    def __init__(self, outs, face_bytes, pins, first_fails=False):
        self.outs = outs                    # job id -> output lines
        self.face_bytes = face_bytes        # /bin remote -> bytes
        self.pins = pins                    # trap name -> (exit, bytes)
        self.first_fails = first_fails      # misread the first answer
        self.events = []
        self.files = {}
        self.s = self
        self._cmd = ''

    def reset_input_buffer(self):
        pass

    def run(self, cmd, wait=3.0):
        self.events.append(('run', cmd))
        if self.first_fails:
            self.first_fails = False
            raise board_mod.BoardError('FAKE first answer after the open '
                                       'was misread')
        base = cmd.split()[0]
        if base in self.files and base.endswith('.bin'):
            jid = base.rsplit('/', 1)[1][:-4]
            if jid in self.outs:
                return list(self.outs[jid])
        return []

    def put(self, local, remote):
        self.events.append(('put', remote))
        with open(local, 'rb') as f:
            self.files[remote] = f.read()

    def fetch(self, remote, local=None, size=None):
        self.events.append(('fetch', remote))
        if remote in self.files:
            return self.files[remote]
        return self.face_bytes[remote]

    def _write(self, data):
        self._cmd = data.decode('latin-1')[:-1]

    def _read(self, wait=3.0, quiet=0.3, until_prompt=False):
        name = self._cmd.rsplit('/', 1)[1][:-4]
        rc, out = self.pins[name]
        body = out.decode('latin-1').replace('\n', '\r\n')
        return (self._cmd + '\r\n' + body + '\r\n[exit %d, 42 ms]\r\n'
                'T2>' % rc).encode('latin-1')


def main_card_stubs():
    """the fake plan data + no-op locks/pre-check patch set that feeds
    main() a session against a PortStub (the real run_session, trap_legs
    and face_check all run)"""
    faces, checks = fake_faces()
    realify(faces, 'f')
    kcal = fake_kcal()
    realify(kcal, 'k')
    bands = fake_bands()
    realify(bands, 'b')
    pins = {n: g.trap_pin(n) for n in g.TRAP_NAMES}
    traps = {}
    for n in g.TRAP_NAMES:
        p = os.path.join(TMP, n + '.face')
        with open(p, 'wb') as f:
            f.write(b'\x7fELF fake trap face ' + n.encode())
        traps[n] = {'bin': os.path.relpath(p, ROOT),
                    'bin_sha': g.sha_file(p), 'md5': '', 'face_sha': 'f',
                    'exit': pins[n][0], 'out': pins[n][1]}
    patched = {
        'build_faces': lambda log: (faces, {}, {},
                                    {'base': 'off', 'rule': 'on'}),
        'native_checks': lambda log: checks,
        'build_kcal': lambda log: kcal,
        'build_traps': lambda log: traps,
        'build_bands': lambda kilns, compilers, log: bands,
        'find_port': lambda: '/dev/fake-port',
        'acquire_port_lock': lambda p: -7,
        'release_port_lock': lambda fd: None,
        'precheck_qemu': lambda *a: None}
    outs = {'kcal_co': ['check 100000069', 'time 1200'],
            'kcal_ko': ['check 100000069', 'time 1200']}
    for t in g.TWINS:
        outs['%s_base' % t] = [checks[t], 'time 20000']
        outs['%s_rule' % t] = [checks[t], 'time 19000']
    outs['checksum_sbase'] = [checks['checksum'], 'time roll 400',
                              'time passes_net 10', 'time outside 5',
                              'time 500']
    outs['checksum_srule'] = [checks['checksum'], 'time roll 360',
                              'time passes_net 10', 'time outside 5',
                              'time 460']
    outs['linecount_sbase'] = [checks['linecount'], 'time scan 500',
                               'time passes_net 8', 'time outside 4',
                               'time 600']
    outs['linecount_srule'] = [checks['linecount'], 'time scan 495',
                               'time passes_net 8', 'time outside 4',
                               'time 595']
    return patched, outs, pins


def main_on_port_stub(journal_name, first_fails=False):
    """Walk the whole main() against a PortStub installed as board.Board;
    -> dict(rc, lines, out, stub, built, journal)"""
    patched, outs, pins = main_card_stubs()
    face_bytes = {'/bin/kiln.bin': b'K27', '/bin/cc.bin': b'C27'}
    stub = PortStub(outs, face_bytes, pins, first_fails=first_fails)
    built = []
    orig_g = {k: getattr(g, k) for k in patched}
    orig_g['PHASE27_FACE'] = g.PHASE27_FACE
    orig_board_cls = board_mod.Board
    patched['PHASE27_FACE'] = {
        '/bin/kiln.bin': (p26.sha_of_bytes(b'K27'), 3),
        '/bin/cc.bin': (p26.sha_of_bytes(b'C27'), 3)}
    journal = os.path.join(TMP, journal_name + '.jsonl')
    try:
        for k, v in patched.items():
            setattr(g, k, v)
        board_mod.Board = lambda *a, **kw: (built.append(1), stub)[1]
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = g.main(['--journal', journal,
                         '--results', journal + '.res'])
        return {'rc': rc, 'lines': buf.getvalue().splitlines(),
                'out': buf.getvalue(), 'stub': stub, 'built': built,
                'journal': journal}
    finally:
        for k, v in orig_g.items():
            setattr(g, k, v)
        board_mod.Board = orig_board_cls


def t_one_connection():
    """ONE port, one connection: the twin session and the band session
    share the single Board the face check opened (a second exclusive open
    is 'port busy' on the real card, which killed the band legs in the
    first real run), while every session still stages fresh (mkdir,
    fixture, puts + fetch-back verify) and the band ms annotate the
    verdict"""
    r = main_on_port_stub('one-conn')
    rc, lines, out, stub, built = (r['rc'], r['lines'], r['out'],
                                   r['stub'], r['built'])
    check('Board was constructed EXACTLY ONCE for twins+traps+bands',
          len(built) == 1, str(len(built)))
    check('the full stub session PASSes', rc == 0
          and lines[-1] == 'GATE: baseline 100000 rule 95000 '
          'drop 5.00 floor 1.0 -> PASS', '%d %r' % (rc, lines[-1]))
    puts = [e[1] for e in stub.events if e[0] == 'put']
    check('the band session re-staged on the shared connection after '
          'the traps (the end rm/rmdir made the mkdir+puts needed)',
          puts.index('/tmp/kb26/checksum_sbase.bin')
          > puts.index('/tmp/kb26/trap_wrap.bin')
          and sum(1 for e in stub.events
                  if e == ('run', 'mkdir %s' % p26.REMOTE_DIR)) >= 3,
          str(puts))
    check('band legs completed: no band_note, per-band deltas print',
          'split-band legs incomplete' not in out
          and 'no split timing' not in out
          and 'band roll (checksum): baseline 400 ms rule 360 ms '
          'delta 40 ms (evidence)' in out
          and 'band scan (linecount): baseline 500 ms rule 495 ms '
          'delta 5 ms (evidence)' in out, out[-500:])
    entries, _ = p26.read_journal(r['journal'])
    want = ['kcal_co', 'kcal_ko'] + \
        ['%s_%s' % (t, s) for s in ('base', 'rule')
         for t in sorted(g.TWINS)] + \
        ['checksum_sbase', 'checksum_srule',
         'linecount_sbase', 'linecount_srule']
    check('the journal holds all 16 timed legs in plan order',
          [e['id'] for e in entries] == want,
          str([e['id'] for e in entries]))
    band_e = {e['id']: e for e in entries if '_s' in e['id']}
    check('band ms landed in the journal record as annotation',
          band_e['checksum_srule']['bands'].get('roll') == 360
          and band_e['linecount_sbase']['bands'].get('scan') == 500,
          json.dumps({k: v.get('bands') for k, v in band_e.items()}))


def t_shielded_open():
    """the shield law (fix round 4): the frozen CardRunner.begin swallows
    a misread on the FIRST command after an open; making the face check
    early made its fetch first, so main must pay that shield itself. A
    stub that misreads the first answer still walks to a verdict, and the
    first command on the wire is the guarded echo, before any fetch"""
    r = main_on_port_stub('shielded', first_fails=True)
    check('the first command on the wire is the guarded echo',
          r['stub'].events[0] == ('run', 'echo hi'),
          str(r['stub'].events[:3]))
    fetches = [i for i, e in enumerate(r['stub'].events)
               if e[0] == 'fetch']
    check('no fetch runs before the shielded echo',
          fetches and fetches[0] >= 1, str(r['stub'].events[:2]))
    check('a misread first answer is absorbed: the walk still verdicts',
          r['rc'] == 0 and r['lines'][-1] == 'GATE: baseline 100000 rule '
          '95000 drop 5.00 floor 1.0 -> PASS' and len(r['built']) == 1,
          '%d %r' % (r['rc'], r['lines'][-1:]))


def t_early_face_check():
    """the stale-card lesson (real run: a phase-26 /bin/kiln.bin
    1549717f/414263 was found only at the face-hash end, after every leg
    had run): the face check runs BEFORE the card minutes and a mismatch
    aborts with ZERO timed legs journaled and the remedy printed"""
    patched, outs, pins = main_card_stubs()
    stub = PortStub(outs, {'/bin/kiln.bin': b'STALE-26-KILN',
                           '/bin/cc.bin': b'C27'}, pins)
    built = []
    orig_g = {k: getattr(g, k) for k in patched}
    orig_g['PHASE27_FACE'] = g.PHASE27_FACE
    orig_board_cls = board_mod.Board
    patched['PHASE27_FACE'] = {
        '/bin/kiln.bin': (p26.sha_of_bytes(b'K27'), 3),
        '/bin/cc.bin': (p26.sha_of_bytes(b'C27'), 3)}
    journal = os.path.join(TMP, 'early-face.jsonl')
    try:
        for k, v in patched.items():
            setattr(g, k, v)
        board_mod.Board = lambda *a, **kw: (built.append(1), stub)[1]
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = g.main(['--journal', journal,
                         '--results', journal + '.res'])
        out = buf.getvalue()
        check('a stale /bin face aborts BEFORE the card minutes',
              rc == 2 and out.splitlines()[-1] == 'GATE ABORT'
              and 'kiln.bin' in out and 'MISMATCH' in out,
              '%d %r' % (rc, out[-300:]))
        check('the remedy is printed', 'remedy' in out and 'resume' in out,
              out[-400:])
        check('zero timed legs ran', not os.path.exists(journal)
              and not any(e[0] == 'put' and 'kb26' in e[1]
                          for e in stub.events), str(stub.events[:6]))
    finally:
        for k, v in orig_g.items():
            setattr(g, k, v)
        board_mod.Board = orig_board_cls


def t_band_annotation():
    jobs = mkplan()
    bj = [mkjob(t, 's' + s) for t in g.BAND_TWINS for s in ('base', 'rule')]
    gate = entry_journals([50003, 50001, 50000], [32805, 32800, 32802],
                          [49600, 49550, 49700], [32400, 32350, 32500])

    def be(twin, side, band_ms):
        return {'id': '%s_s%s' % (twin, side), 'bin_sha': 'aa',
                'face_sha': 'bb', 'runs': [band_ms + 50, band_ms,
                                           band_ms + 10],
                'best_ms': band_ms, 'ts': 1, 'tag': 'rule27-band-' + side,
                'bands': {g.BAND_NAMES[twin]: band_ms, 'passes_net': 10,
                          'outside': 5}}
    v = g.load_verdict(write_journal(gate + [be('checksum', 'base', 400),
                                             be('checksum', 'rule', 360),
                                             be('linecount', 'base', 500),
                                             be('linecount', 'rule', 495)]),
                       jobs, band_jobs=bj)
    check('band roll delta', v['bands']['checksum']['delta_ms'] == 40,
          json.dumps(v['bands']))
    check('band scan delta', v['bands']['linecount']['delta_ms'] == 5,
          json.dumps(v['bands']))
    check('bands never change the verdict', v['status'] == 'PASS'
          and v['cut_ms'] == 900, json.dumps(v))
    v2 = g.load_verdict(write_journal(gate), jobs, band_jobs=bj)
    check('missing bands annotate, verdict unchanged',
          v2['status'] == 'PASS' and len(v2['band_notes']) == 2
          and g.verdict_lines(v2)[-1].endswith('-> PASS'), json.dumps(v2))
    # fix round 3: when the bands DO run their per-band ms deltas must
    # print in the verdict block (the real console showed the note path
    # only, because the band legs never got to run)
    lines_full = g.verdict_lines(v)
    check('band deltas print when the bands ran',
          any('band roll (checksum)' in l and 'delta 40 ms (evidence)' in l
              for l in lines_full)
          and any('band scan (linecount)' in l and 'delta 5 ms (evidence)'
                  in l for l in lines_full), str(lines_full))
    lines_miss = g.verdict_lines(v2)
    check('bands that never ran print only the note, no deltas',
          not any('(evidence)' in l for l in lines_miss)
          and any('no split timing' in l for l in lines_miss),
          str(lines_miss))


# ------------------------------------------------------------- port lock
def t_port_lock():
    port = os.path.join(TMP, 'ttyFAKE0')
    fd = g.acquire_port_lock(port)
    try:
        try:
            g.acquire_port_lock(port)
            check('second holder refused', False, 'no PortBusy raised')
        except g.PortBusy as e:
            check('second holder refused', 'busy' in str(e).lower())
    finally:
        g.release_port_lock(fd)
    fd2 = g.acquire_port_lock(port)   # a released lock is re-acquirable
    g.release_port_lock(fd2)
    check('lock released cleanly', True)


# ------------------------------------------------------------- dry run
def t_dry_run():
    out = subprocess.run(
        [sys.executable, os.path.join(ROOT, 'tools', 'gate_speed27.py'),
         '--dry-run', '--journal', os.path.join(TMP, 'gate27-dry.jsonl')],
        capture_output=True, text=True, cwd=ROOT, timeout=900)
    tail = out.stdout[-2000:] + out.stderr[-800:]
    check('dry run exits 0', out.returncode == 0, tail)
    check('dry run plans the full session',
          'plan: 16 timed legs' in out.stdout, tail)
    for t in ('checksum', 'hexfmt', 'linecount', 'wordfreq', 'argwalk'):
        check('dry run covers %s' % t, t in out.stdout, tail)
    check('dry run stamps fired twins', 'argwalk: pair identical' in out.stdout
          and 'checksum: 3 stamps' in out.stdout, tail)
    check('dry run puts Kcal first',
          out.stdout.index('PLAN kcal_co') < out.stdout.index(
              'PLAN argwalk_base'), tail)
    check('dry run lists the trap byte legs',
          'PLAN trap trap_boundary' in out.stdout
          and 'PLAN trap trap_wrap' in out.stdout, tail)
    check('dry run lists the split-band legs',
          'PLAN band checksum_sbase' in out.stdout
          and 'PLAN band linecount_srule' in out.stdout, tail)
    check('dry run ends with the face-hash check',
          'face-hash end' in out.stdout, tail)
    check('dry run touches no journal',
          not os.path.exists(os.path.join(TMP, 'gate27-dry.jsonl')), '')
    plan = os.path.join(ROOT, 'build', 'gate27', 'plan.json')
    text = open(plan).read() if os.path.exists(plan) else ''
    check('plan.json written with md5s', os.path.exists(plan)
          and 'md5' in text, '')
    check('plan.json carries the plan order', '"plan_order"' in text
          and '"kcal_co"' in text, text[:200])


def main():
    for fn in (t_classifier, t_verdict_math, t_verdict_abort, t_plan_order,
               t_full_plan, t_exec_contract, t_kcal_first, t_trap_pins,
               t_trap_session_order, t_run_exit, t_abort_contract,
               t_one_connection, t_shielded_open, t_early_face_check,
               t_band_annotation, t_port_lock, t_dry_run):
        fn()
    shutil.rmtree(TMP, ignore_errors=True)
    if FAILS:
        print('FAIL %d gate27 check(s) on %d' % (len(FAILS), N[0]))
        for f in FAILS:
            print('  ' + f)
        return 1
    print('ok: %d gate27 test(s)' % N[0])
    return 0


if __name__ == '__main__':
    sys.exit(main())
