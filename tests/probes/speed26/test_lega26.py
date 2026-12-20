#!/usr/bin/env python3
"""test_lega26.py - the LEG A journal/resume unit tests (no board, fake
timings only). Pins the four laws Task 2 owes:

  (a) resume skips a binary iff its journal entry's bin_sha AND face_sha
      both match the CURRENT manifest (plan Review Focus 4);
  (b) a changed bin_sha (or face_sha) re-runs the binary instead of
      trusting the old number;
  (c) a torn last line is dropped and that binary re-runs; a corrupt
      INTERIOR line refuses the resume outright;
  (d) the session checkpoints per binary (entry lands the moment the
      binary finishes), best-of-3 is min(runs), the digest is gated at
      runtime, and the plan order is baselines FIRST, then Kcal, then the
      kernels, then the splits.

Run: python3 tests/probes/speed26/test_lega26.py   (exit 0 = all green)
"""
import json
import os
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


def entry(id_, bin_sha, face_sha, runs=(11, 9, 10), tag=None):
    e = {'id': id_, 'bin_sha': bin_sha, 'face_sha': face_sha,
         'runs': list(runs), 'best_ms': min(runs), 'ts': 1}
    if tag:
        e['tag'] = tag
    return e


def man_entry(id_, bin_sha, face_sha, kind, tag=None, timed=True, status='ok',
              check_line='check 7'):
    e = {'id': id_, 'bin_sha': bin_sha, 'face_sha': face_sha, 'kind': kind,
         'status': status, 'timed': timed, 'check': check_line,
         'bin': 'build/kb26/%s.bin' % id_, 'face': id_.rsplit('_', 1)[-1]}
    if tag:
        e['tag'] = tag
    return e


def spl_entry(id_, bin_sha, kind='split'):
    """A split manifest entry in its PRODUCTION shape: Task 1's manifest
    has no `timed` key and carries the twin name for argv_for."""
    e = man_entry(id_, bin_sha, 'f', kind)
    del e['timed']
    e['twin'] = id_.rsplit('_', 1)[0]
    return e


def write_journal(path, lines):
    with open(path, 'w') as f:
        for l in lines:
            f.write(l if isinstance(l, str) else json.dumps(l))
            f.write('\n')


def with_journal(fn):
    def run():
        d = tempfile.mkdtemp(prefix='lega26test')
        fn(os.path.join(d, 'j.jsonl'))
    return run


# ---- (a) resume skips entries whose bin_sha AND face_sha match now
@with_journal
def test_resume_skip(jp):
    write_journal(jp, [entry('Kx_co', 'aa', 'cc'), entry('Ky_ko', 'bb', 'dd')])
    man = {'Kx_co': man_entry('Kx_co', 'aa', 'cc', 'kernel'),
           'Ky_ko': man_entry('Ky_ko', 'bb', 'dd', 'kernel')}
    entries, _ = lega.read_journal(jp)
    done = lega.usable(entries, man)
    check('a.skip_both', sorted(done), ['Kx_co', 'Ky_ko'])


# ---- (b) a changed hash re-runs (bin_sha AND face_sha are checked)
@with_journal
def test_stale_hash_reruns(jp):
    write_journal(jp, [entry('Kx_co', 'OLD', 'cc'), entry('Ky_ko', 'bb', 'NEW')])
    man = {'Kx_co': man_entry('Kx_co', 'aa', 'cc', 'kernel'),
           'Ky_ko': man_entry('Ky_ko', 'bb', 'dd', 'kernel')}
    entries, _ = lega.read_journal(jp)
    done = lega.usable(entries, man)
    check('b.stale_reruns', sorted(done), [])


# ---- (c) torn last line: dropped, that binary re-runs
@with_journal
def test_torn_tail(jp):
    write_journal(jp, [entry('Kx_co', 'aa', 'cc'),
                       '{"id": "Ky_ko", "bin_sha": "bb", "runs": [12'])
    entries, dropped = lega.read_journal(jp)
    check('c.torn_dropped', dropped, True)
    man = {'Kx_co': man_entry('Kx_co', 'aa', 'cc', 'kernel'),
           'Ky_ko': man_entry('Ky_ko', 'bb', 'dd', 'kernel')}
    done = lega.usable(entries, man)
    check('c.torn_reruns', sorted(done), ['Kx_co'])
    # the torn line must not stay: after trimming the file parses whole
    lega.trim_torn(jp)
    again, dropped2 = lega.read_journal(jp)
    check('c.torn_trimmed', (len(again), dropped2), (1, False))


# ---- (c2) a corrupt INTERIOR line refuses the resume outright
@with_journal
def test_interior_corrupt(jp):
    write_journal(jp, [entry('Kx_co', 'aa', 'cc'), '}{ not json',
                       entry('Ky_ko', 'bb', 'dd')])
    try:
        lega.read_journal(jp)
        check('c2.interior_refused', 'no raise', 'JournalError')
    except lega.JournalError:
        check('c2.interior_refused', 'JournalError', 'JournalError')


# ---- (c3) a complete-but-missing-fields line counts as torn
@with_journal
def test_half_line(jp):
    write_journal(jp, [entry('Kx_co', 'aa', 'cc'), '{"id": "Ky_ko", "runs": [3, 4]}'])
    entries, dropped = lega.read_journal(jp)
    check('c3.half_dropped', dropped, True)


# ---- (d) plan order: baselines first, Kcal next, kernels, splits last;
#         only status ok AND timed entries are planned
def test_plan_order():
    kern = {'entries': [
        man_entry('Kb_co', '1', 'f', 'kernel'),
        man_entry('base_zeta_co', '2', 'f', 'baseline', tag='baseline'),
        man_entry('Kcal_ko', '3', 'f', 'kernel', tag='cal'),
        man_entry('base_alpha_ko', '4', 'f', 'baseline', tag='baseline'),
        man_entry('Kcal_co', '5', 'f', 'kernel', tag='cal'),
        man_entry('Kb_ko', '6', 'f', 'kernel'),
        man_entry('base_beta_co', '7', 'f', 'baseline', tag='baseline'),
        man_entry('Kdead_co', '8', 'f', 'kernel', status='refused'),
        man_entry('Kplain_c', '9', 'f', 'kernel', timed=False),
    ]}
    spl = {'entries': [
        # PRODUCTION shape: Task 1's split manifest carries no `timed`
        # key at all, and plan() must still time the -O faces; the un-O
        # faces have no card-side reference and must stay out.
        spl_entry('wordfreq_ko', 'a'),
        spl_entry('checksum_co', 'b'),
        spl_entry('checksum_c', 'c'),
    ]}
    ids = [j['id'] for j in lega.plan([kern, spl])]
    check('d.order', ids, ['base_alpha_ko', 'base_beta_co', 'base_zeta_co',
                           'Kcal_co', 'Kcal_ko', 'Kb_co', 'Kb_ko',
                           'checksum_co', 'wordfreq_ko'])


# ---- (e) session: checkpoint per binary, best-of-3 min, digest gate
@with_journal
def test_session_checkpoint(jp):
    res = jp + '.results.json'
    kern = {'compilers': {'cc': 'CC', 'kiln': 'KK'}, 'entries': [
        man_entry('base_alpha_co', '2', 'f', 'baseline', tag='baseline', check_line='check 7'),
        man_entry('Kx_co', 'aa', 'f', 'kernel', check_line='check 7'),
        man_entry('Ky_ko', 'bb', 'f', 'kernel', check_line='check 7'),
    ]}
    fake = lega.FakeRunner(timing={'base_alpha_co': (30, 28, 29),
                                   'Kx_co': (12, 14, 11),
                                   'Ky_ko': (9, 9, 21)})
    lega.run_session(fake, lega.plan([kern]), jp, res, session='test1',
                     compilers={'cc': 'CC', 'kiln': 'KK'})
    entries, _ = lega.read_journal(jp)
    check('e.count', [e['id'] for e in entries], ['base_alpha_co', 'Kx_co', 'Ky_ko'])
    check('e.best', [e['best_ms'] for e in entries], [28, 11, 9])
    check('e.tag', [e.get('tag') for e in entries], ['baseline', 'kernel', 'kernel'])
    # checkpoint law: after the FIRST job the journal already had 1 line:
    # FakeRunner records the journal size observed at each exec start.
    check('e.checkpoint', fake.seen_journal_len, [0, 1, 2])
    r = json.load(open(res))
    check('e.results', [e['id'] for e in r['entries']],
          ['base_alpha_co', 'Kx_co', 'Ky_ko'])
    check('e.compilers', r['compilers'], {'cc': 'CC', 'kiln': 'KK'})


# ---- (f) crash mid-session then resume: done ids SKIP, the rest re-run,
#          identical hashes are trusted
@with_journal
def test_crash_resume(jp):
    res = jp + '.results.json'
    man = {'entries': [
        man_entry('base_alpha_co', '2', 'f', 'baseline', tag='baseline'),
        man_entry('Kx_co', 'aa', 'f', 'kernel'),
        man_entry('Ky_ko', 'bb', 'f', 'kernel'),
    ]}
    fake1 = lega.FakeRunner(crash_after=1)      # dies during the SECOND job
    try:
        lega.run_session(fake1, lega.plan([man]), jp, res, session='s1')
        check('f.crash_raised', 'no raise', 'SessionAborted')
    except lega.SessionAborted:
        check('f.crash_raised', 'SessionAborted', 'SessionAborted')
    entries, _ = lega.read_journal(jp)
    check('f.journaled', [e['id'] for e in entries], ['base_alpha_co'])
    fake2 = lega.FakeRunner()
    fake2.man = man
    done = lega.usable(entries, {e['id']: e for e in man['entries']})
    lines = []
    lega.run_session(fake2, lega.plan([man]), jp, res, session='s2',
                     done=done, log=lines.append)
    check('f.skip_line', [l for l in lines if l.startswith('SKIP')],
          ['SKIP base_alpha_co resume (bin_sha+face_sha match)'])
    entries, _ = lega.read_journal(jp)
    check('f.resumed', [e['id'] for e in entries],
          ['base_alpha_co', 'Kx_co', 'Ky_ko'])
    # a crash that leaves a TORN line mid-write still resumes cleanly:
    with open(jp, 'a') as f:
        f.write('{"id": "Kz_co", "runs": [7, ')
    entries, dropped = lega.read_journal(jp)
    check('f.torn_after_crash', dropped, True)


# ---- (g) runtime digest gate: a wrong check line stops the session and
#          journals nothing for that binary
@with_journal
def test_digest_gate(jp):
    res = jp + '.results.json'
    man = {'entries': [
        man_entry('base_alpha_co', '2', 'f', 'baseline', tag='baseline'),
        man_entry('Kx_co', 'aa', 'f', 'kernel', check_line='check 7'),
    ]}
    fake = lega.FakeRunner(digests={'Kx_co': 'check 8'})
    try:
        lega.run_session(fake, lega.plan([man]), jp, res, session='s')
        check('g.digest_stop', 'no raise', 'DigestError')
    except lega.DigestError:
        check('g.digest_stop', 'DigestError', 'DigestError')
    entries, _ = lega.read_journal(jp)
    # main() turns this raise into the resume notice, so what the journal
    # holds at that moment IS the promise: finished binaries kept, the
    # mismatching one absent (it re-runs or the leg is re-planned).
    check('g.done_kept', [e['id'] for e in entries], ['base_alpha_co'])
    check('g.no_entry', 'Kx_co' in [e['id'] for e in entries], False)


def main():
    for fn in (test_resume_skip, test_stale_hash_reruns, test_torn_tail,
               test_interior_corrupt, test_half_line, test_plan_order,
               test_session_checkpoint, test_crash_resume, test_digest_gate):
        fn()
    print('journal tests: %d FAIL' % len(FAILS))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
