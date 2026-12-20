#!/usr/bin/env python3
"""test_legb26.py - the LEG B journal/plan unit tests (no board, fake
timings only). LEG B reuses run_session, read_journal, trim_torn, usable
and the digest/face-hash laws untouched (LAW 5: reuse, do not fork), so
the journal pins here are LEG A's laws asserted over the marginal schema;
what is new and pinned here:

  (a) plan order: the 10 baseline re-times FIRST, Kcal co/ko next, then
      for each class the 4 faces B_co S_co B_ko S_ko (class-major, so a
      pair's faces sit adjacent for drift sanity);
  (b) GROUPS/WAIT carry 'marginal'; a marginal job runs with argv
      ['x'] like a kernel (the shared seed law);
  (c) resume on identical hashes, torn tail dropped, corrupt interior
      line refuses (imported laws, asserted here on LEG B ids);
  (d) the --leg-b --dry walk PASSes on the production manifest and
      FAILs a manifest carrying zero marginal jobs (the caught family).

Run: python3 tests/probes/speed26/test_legb26.py   (exit 0 = all green)
"""
import copy
import json
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import probe_speed26_lega as lega

FAILS = []


def check(name, got, want):
    if got == want:
        print('PASS %s' % name)
    else:
        FAILS.append(name)
        print('FAIL %s: got %r want %r' % (name, got, want))


def marg(class_, role, face):
    return {'id': '%s%s_%s' % (role, class_.replace('_', ''), face),
            'class': class_, 'role': role, 'face': face,
            'kind': 'marginal', 'tag': 'marginal', 'status': 'ok',
            'timed': True, 'bin_sha': 'aa', 'face_sha': 'bb',
            'check': 'check 158057', 'argv': ['x'], 'bin': 'x'}


def base(id_, tag):
    return {'id': id_, 'kind': tag, 'tag': tag, 'status': 'ok',
            'timed': True, 'bin_sha': 'aa', 'face_sha': 'bb',
            'check': 'check 1', 'bin': 'x'}


# (a) plan order: baselines first, Kcal next, class-major marginals with
# the four faces of a pair adjacent, B_co S_co B_ko S_ko.
classes = ['addr', 'branch', 'guard', 'width_b']
mentries = []
for c in classes:
    for role in 'BS':
        for face in ('co', 'ko'):
            mentries.append(marg(c, role, face))
man = {'entries': [base('base_argwalk_co', 'baseline'),
                   base('base_checksum_co', 'baseline'),
                   base('Kcal_co', 'cal'), base('Kcal_ko', 'cal')]
                  + mentries}
jobs = lega.plan([man])
ids = [j['id'] for j in jobs]
check('plan: baselines first', ids[:2],
      ['base_argwalk_co', 'base_checksum_co'])
check('plan: Kcal next', ids[2:4], ['Kcal_co', 'Kcal_ko'])
want_marg = ['Baddr_co', 'Saddr_co', 'Baddr_ko', 'Saddr_ko',
             'Bbranch_co', 'Sbranch_co', 'Bbranch_ko', 'Sbranch_ko',
             'Bguard_co', 'Sguard_co', 'Bguard_ko', 'Sguard_ko',
             'Bwidthb_co', 'Swidthb_co', 'Bwidthb_ko', 'Swidthb_ko']
check('plan: class-major B_co S_co B_ko S_ko', ids[4:], want_marg)
check('GROUPS/WAIT carry marginal',
      (lega.GROUPS['marginal'], lega.WAIT['marginal']), (2, 300))

# (b) resume laws over LEG B ids (the imported machinery, asserted here):
tmp = tempfile.mkdtemp(prefix='legb26-test-')
jp = os.path.join(tmp, 'j.jsonl')
entries = [{'id': 'Bguard_co', 'bin_sha': 'aa', 'face_sha': 'bb',
            'runs': [5, 4, 6], 'best_ms': 4, 'ts': 1}]
with open(jp, 'w') as f:
    f.write('\n'.join(json.dumps(e) for e in entries) + '\n')
plan_by_id = {j['id']: j for j in jobs}
done = lega.usable(entries, plan_by_id)
check('resume: identical hashes skip', sorted(done), ['Bguard_co'])
changed = [dict(entries[0], bin_sha='ff')]
check('resume: changed bin_sha re-runs',
      sorted(lega.usable(changed, plan_by_id)), [])
with open(jp, 'a') as f:
    f.write('{"id": "Sguard_ko", "runs": [7, ')
ents, torn = lega.read_journal(jp)
check('torn tail dropped', (torn, len(ents)), (True, 1))
lega.trim_torn(jp)
ents2, torn2 = lega.read_journal(jp)
check('trim_torn leaves a clean journal', (torn2, len(ents2)), (False, 1))
with open(jp, 'w') as f:
    f.write('{"id": "ok", "ts": 1}\nnot json at all\n')
try:
    lega.read_journal(jp)
    check('corrupt interior line refuses', 'no raise', 'JournalError')
except lega.JournalError:
    check('corrupt interior line refuses', 'JournalError', 'JournalError')
shutil.rmtree(tmp)

# (c) the --leg-b --dry walk on the production manifest, and the zero-
# marginal FAIL pin: a manifest whose marginal entries are dropped must
# exit 1 naming the zero (the caught family, LEG B variant).
mm = os.path.join(ROOT, 'build', 'kb26', 'marginal', 'manifest.json')
if not os.path.exists(mm):
    print('SKIP dry walk legs: no %s (run --marginal-kernels first)' % mm)
else:
    tmp2 = tempfile.mkdtemp(prefix='legb26-dry-')
    jp2 = os.path.join(tmp2, 'legB26.jsonl')
    rp2 = os.path.join(tmp2, 'legB26-results.json')

    def run_dry(manifest_path):
        code = ('import sys; sys.path.insert(0, %r); import probe_speed26'
                ' as p; sys.exit(p.main(["--leg-b", "--dry", "--journal",'
                ' %r, "--results", %r]))' % (os.path.join(ROOT, 'tools'),
                                             jp2, rp2))
        return subprocess.run([sys.executable, '-c', code],
                              capture_output=True, text=True, cwd=ROOT)
    r = run_dry(mm)
    tail = [l for l in r.stdout.splitlines() if l.startswith('dry walk')]
    check('dry walk on the production manifest exits 0', r.returncode, 0)
    check('dry walk reports marginals last', bool(tail) and
          'marginal last' in tail[0] and '10 baseline + 2 cal first'
          in tail[0], True)
    zero = json.load(open(mm))
    zero = copy.deepcopy(zero)
    zero['entries'] = [e for e in zero['entries'] if e['kind'] != 'marginal']
    zp = os.path.join(tmp2, 'zero.json')
    with open(zp, 'w') as f:
        json.dump(zero, f)
    code = ('import sys; sys.path.insert(0, %r); import probe_speed26_lega'
            ' as l; sys.exit(l.dry_walk(l.plan([l.load_manifest(%r, "x")]),'
            ' {}, %r, %r, "legB26-test", 2, "B"))'
            % (os.path.join(ROOT, 'tools'), zp, jp2, rp2))
    r2 = subprocess.run([sys.executable, '-c', code],
                        capture_output=True, text=True, cwd=ROOT)
    check('zero-marginal manifest FAILs the dry walk', r2.returncode, 1)
    check('zero-marginal names the reason',
          'positive multiple of 4' in r2.stdout, True)
    shutil.rmtree(tmp2)

print('leg-b: %d FAIL' % len(FAILS))
sys.exit(1 if FAILS else 0)
