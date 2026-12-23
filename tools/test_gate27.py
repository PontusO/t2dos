#!/usr/bin/env python3
"""test_gate27.py - offline unit fixtures for tools/gate_speed27.py (the
phase-27 speed gate tool). No board, no serial, no qemu: pure math on fake
journals, the pair-diff sanity classifier on hand-written .s texts, the plan
order pins, the port-lock law, and one --dry-run subprocess walk of the plan.

  python3 tools/test_gate27.py        prints 'ok: N gate27 test(s)' on success

The verdict math is hand-computed per the GATE LAW: an 82800 ms in-session
baseline puts the 1.0 percent floor at 828 ms; a 750 ms cut is a FAIL, a
900 ms cut is a PASS. A missing or incomplete leg set is an ABORT (exit 2,
never a FAIL and never a KILL): a truncated session is no verdict.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import gate_speed27 as g                                             # noqa: E402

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
    # a 750 ms cut (450 + 300) sits under the 828 floor: FAIL
    v = g.load_verdict(write_journal(entry_journals([50000, 50002, 50001],
                                                    [32800, 32803, 32801],
                                                    [49600, 49550, 49560],
                                                    [32600, 32500, 32550])),
                       jobs)
    check('750 ms cut FAILs', v['status'] == 'FAIL' and v['exit'] == 1,
          json.dumps(v))
    check('FAIL excess is negative', v['cut_ms'] == 750
          and v['excess_ms'] == -78, json.dumps(v))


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
        [sys.executable, os.path.join(HERE, 'gate_speed27.py'),
         '--dry-run', '--journal', os.path.join(TMP, 'gate27-dry.jsonl')],
        capture_output=True, text=True, cwd=ROOT, timeout=600)
    tail = out.stdout[-2000:] + out.stderr[-800:]
    check('dry run exits 0', out.returncode == 0, tail)
    check('dry run plans ten legs', 'plan: 10 legs' in out.stdout, tail)
    for t in ('checksum', 'hexfmt', 'linecount', 'wordfreq', 'argwalk'):
        check('dry run covers %s' % t, t in out.stdout, tail)
    check('dry run stamps fired twins', 'argwalk: pair identical' in out.stdout
          and 'checksum: 3 stamps' in out.stdout, tail)
    check('dry run touches no journal',
          not os.path.exists(os.path.join(TMP, 'gate27-dry.jsonl')), '')
    plan = os.path.join(ROOT, 'build', 'gate27', 'plan.json')
    check('plan.json written with md5s', os.path.exists(plan)
          and 'md5' in open(plan).read(), '')


def main():
    for fn in (t_classifier, t_verdict_math, t_verdict_abort, t_plan_order,
               t_port_lock, t_dry_run):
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
