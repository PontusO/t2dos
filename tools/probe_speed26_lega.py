#!/usr/bin/env python3
"""probe_speed26_lega.py - LEG A: the checkpointed card-session runner for
the phase-26 speed probe (spec: LEG A rulings - ~2 h sized, stage once,
best-of-3 per binary, a journal line the moment each binary finishes,
resume inside the SAME leg on identical binary hashes, in-session
baseline re-times FIRST, then Kcal).

RED-phase stub: the names exist but the behaviour is stubbed; the pins in
tests/probes/speed26/test_lega26.py catch it. (Green commit implements.)
"""
import json
import os
import sys

JOURNAL_PATH = '/tmp/opencode/legA26.jsonl'
RESULTS_PATH = '/tmp/opencode/legA26-results.json'
REMOTE_DIR = '/tmp/kb26'

SPLIT_MANIFEST = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                              'build', 'kb26', 'split', 'manifest.json')
KERNEL_MANIFEST = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                               'build', 'kb26', 'kernel-manifest.json')


class JournalError(Exception):
    pass


class SessionAborted(Exception):
    pass


class DigestError(Exception):
    pass


def read_journal(path):
    return [], False


def trim_torn(path):
    return False


def usable(entries, manifest):
    return {}


def append_entry(path, entry):
    pass


def plan(manifests):
    return []


def build_results(journal_entries, results_path, session, compilers):
    return None


def run_session(runner, jobs, journal_path, results_path, session='s',
                done=None, log=None, compilers=None):
    return []


class FakeRunner:
    def __init__(self, timing=None, crash_after=None, digests=None):
        self.seen_journal_len = []


class CardRunner:
    pass


def main(argv):
    print('probe_speed26_lega: not implemented yet (RED)')
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
