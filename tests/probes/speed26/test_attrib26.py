#!/usr/bin/env python3
"""test_attrib26.py - the --attrib journal-reader refusals (no board). Two
pins, both run through the real CLI so a raw traceback cannot hide behind a
helper:

  (a) a corrupt INTERIOR journal line refuses the whole file with a clean
      FAIL attrib line and a nonzero exit (never a JSONDecodeError dump),
      the same law the LEG A resume uses;
  (b) a torn LAST line is dropped with a notice and the rest of the session
      still produces the table.

Run: python3 tests/probes/speed26/test_attrib26.py   (exit 0 = all green)
"""
import hashlib
import json
import os
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
TOOL = os.path.join(ROOT, 'tools', 'probe_speed26.py')
CASE = os.path.join(ROOT, 'tests', 'probes', 'speed26', 'attribcases', 'a_exact')
FIXTURE = os.path.join(ROOT, 'tests', 'kbench', 'fixtures', 'prose.txt')
FAILS = []


def check(name, ok, detail=''):
    if ok:
        print('PASS %s' % name)
    else:
        FAILS.append(name)
        print('FAIL %s%s' % (name, (': ' + detail) if detail else ''))


def run(journal, sm, km):
    return subprocess.run([sys.executable, TOOL, '--attrib',
                           '--results', '/nonexistent/legA26-results.json',
                           '--journal', journal,
                           '--split-manifest', sm, '--kernel-manifest', km],
                          capture_output=True, text=True)


def main():
    fix_sha = hashlib.sha256(open(FIXTURE, 'rb').read()).hexdigest()
    journal0 = open(os.path.join(CASE, 'journal.jsonl')).read()
    tmp = tempfile.mkdtemp(prefix='attrib26.')
    mans = {}
    for key, src in (('sm', 'split-manifest.json'), ('km', 'kernel-manifest.json')):
        m = json.load(open(os.path.join(CASE, src)))
        m['fixture_sha'] = fix_sha          # the live gate must pass
        p = os.path.join(tmp, src)
        json.dump(m, open(p, 'w'))
        mans[key] = p

    # (a) corrupt interior line: refuse the file cleanly
    lines = journal0.splitlines()
    bad = [lines[0], lines[1], '{"id": "torn_mid", "runs": [7,', lines[2], lines[3]]
    p = os.path.join(tmp, 'mid.jsonl')
    open(p, 'w').write('\n'.join(bad) + '\n')
    r = run(p, mans['sm'], mans['km'])
    out = r.stdout + r.stderr
    check('a.interior-refusal',
          r.returncode != 0 and 'FAIL attrib' in out and 'Traceback' not in out,
          'rc %d out %r' % (r.returncode, out[:160]))

    # (b) torn last line: notice + the session still drives a full pass
    # (the real plans find no baselines for their twins: each prints a
    # clean FAIL line, which proves the table ran past the torn tail)
    p = os.path.join(tmp, 'tail.jsonl')
    open(p, 'w').write(journal0.rstrip('\n') + '\n{"id": "Ktorn_co", "runs": [7, ')
    r = run(p, mans['sm'], mans['km'])
    out = r.stdout + r.stderr
    check('b.torn-notice', 'torn line' in out and 'Traceback' not in out,
          'rc %d out %r' % (r.returncode, out[:200]))
    check('b.table-ran-past-the-torn-tail',
          'FAIL attrib argwalk: no in-session baseline' in out
          and 'FAIL attrib wordfreq: no in-session baseline' in out
          and 'Traceback' not in out,
          'rc %d out %r' % (r.returncode, out[-200:]))
    print('attrib tests: %d FAIL' % len(FAILS))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
