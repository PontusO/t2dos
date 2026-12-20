#!/usr/bin/env python3
"""probe_speed26_lega.py - LEG A: the checkpointed card-session runner for
the phase-26 speed probe (SPEC: docs/superpowers/specs/2026-12-18-kiln-
phase26-speed-probe-design.md, LEG A rulings: ~2 h sized, everything staged
once, best-of-3 per binary in ONE session, a journal line the moment a
binary finishes so a dead session resumes where it stopped instead of
re-paying, hang-resume stays INSIDE the same leg while no compiler byte
changes, in-session baseline re-times FIRST, then Kcal).

Session order (run_session's jobs list, from plan()):
  1. the unmodified kbench twins, both optimized faces (journal tag
     "baseline" - the mandatory same-session baselines, CARD LAW);
  2. Kcal, both optimized faces (tag "cal" - the clock calibration);
  3. the microkernels, optimized faces (tag "kernel");
  4. the whole-loop split twins, optimized faces (tag "split").
Only manifest entries with status ok AND timed true AND a bin_sha are
planned; every staged binary is put and fetched back with a sha256 check
against the manifest before anything runs; every run's check line must
equal the manifest's digest or the session STOPS (a timing table over
diverging digests compares nothing - bench_kiln's honesty gate at run
time). The last step fetches only /bin/kiln.bin and /bin/cc.bin and hashes
them against the shipped faces; nothing else is fetched back.

Journal (resume law): JSONL at /tmp/opencode/legA26.jsonl, one line per
finished binary: {id, bin_sha, face_sha, runs:[ms,ms,ms], best_ms, ts},
plus "tag" for baseline/cal/kernel/split. Resume reuses an entry iff its
bin_sha AND face_sha BOTH equal the current manifest's (a stale hash
re-runs; Review Focus 4). A torn LAST line is dropped and that binary
re-runs; a corrupt interior line refuses the resume outright.

  python3 tools/probe_speed26.py --leg-a             the real card session
  python3 tools/probe_speed26.py --leg-a --dry       fake runner, no board:
      walks staging order, baseline-first, checkpointing, a SIMULATED
      mid-session crash, the journal resume, and the results file
Unit tests: python3 tests/probes/speed26/test_lega26.py (no board).

The board runner imports tools/board.py (serial) ONLY on the real path,
so --dry and the unit tests need no pyserial and no card.
"""
import hashlib
import json
import os
import re
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
SCRATCH = os.path.join(ROOT, 'build', 'kb26')
JOURNAL_PATH = '/tmp/opencode/legA26.jsonl'
RESULTS_PATH = '/tmp/opencode/legA26-results.json'
JOURNAL_B_PATH = '/tmp/opencode/legB26.jsonl'
RESULTS_B_PATH = '/tmp/opencode/legB26-results.json'
REMOTE_DIR = '/tmp/kb26'
SPLIT_MANIFEST = os.path.join(SCRATCH, 'split', 'manifest.json')
KERNEL_MANIFEST = os.path.join(SCRATCH, 'kernel-manifest.json')
MARGINAL_MANIFEST = os.path.join(SCRATCH, 'marginal', 'manifest.json')
REQUIRED = ('id', 'bin_sha', 'face_sha', 'runs', 'best_ms', 'ts')
GROUPS = {'baseline': 0, 'cal': 1, 'kernel': 2, 'marginal': 2, 'split': 3}
# the shipped faces the session's final step hashes the card's /bin
# against (receipts: docs/HANDOVER.md 0ak./phase-25; root/bin as of the
# kiln-26 branch, sha256sum + size):
SHIPPED = {
    '/bin/kiln.bin': ('1549717ff7f3b38d63abae3167a8d373da51a15977de98189adc22f58811a441', 414263),
    '/bin/cc.bin': ('d7257891fd0fe156fcad8ce9f40d548829dd8175d2f0e3a92713c14cbbf8aa22', 230296),
}
# per-run board.wait ceilings (the session sizes single runs >= 100 ms and
# Kcal_ko at ~12 s; these are hang detectors, not budgets):
WAIT = {'baseline': 900, 'split': 900, 'cal': 900, 'kernel': 300,
        'marginal': 300}


class JournalError(Exception):
    pass


class SessionAborted(Exception):
    """The board died or hung; the journal holds every finished binary."""


class DigestError(Exception):
    """A run printed a different digest than the manifest: stop, nothing
    is journaled for that binary, timing over diverging work is worthless."""


class JobError(Exception):
    pass


def sha_of_bytes(data):
    return hashlib.sha256(data).hexdigest()


def _line_ok(tok):
    return isinstance(tok, dict) and all(k in tok for k in REQUIRED)


def read_journal(path):
    """-> (entries, torn): entries are the valid lines in order; torn is
    True when the LAST line was torn (truncated JSON or missing required
    keys: the crash hit mid-write) and was dropped. A corrupt INTERIOR
    line raises JournalError - silently dropping mid-file entries could
    double-count or skip work; the session refuses to guess."""
    if not os.path.exists(path):
        return [], False
    with open(path, 'r') as f:
        raw = [l for l in f.read().splitlines() if l.strip()]
    out = []
    torn = False
    for i, line in enumerate(raw):
        last = i == len(raw) - 1
        try:
            tok = json.loads(line)
        except ValueError:
            tok = None
        if not _line_ok(tok):
            if last:
                torn = True
                break
            raise JournalError('journal %s line %d is corrupt mid-file: %r'
                               % (path, i + 1, line[:80]))
        out.append(tok)
    return out, torn


def trim_torn(path):
    """Rewrite the journal without a torn last line, so appends land on a
    clean file (the dropped id is not in `done` and re-runs)."""
    if not os.path.exists(path):
        return False
    with open(path, 'r') as f:
        raw = [l for l in f.read().splitlines() if l.strip()]
    keep = list(raw)
    dropped = False
    if keep:
        try:
            tok = json.loads(keep[-1])
        except ValueError:
            tok = None
        if not _line_ok(tok):
            keep.pop()
            dropped = True
    if dropped:
        with open(path, 'w') as f:
            for l in keep:
                f.write(l + '\n')
    return dropped


def usable(entries, manifest):
    """id -> entry for every entry whose bin_sha AND face_sha both match
    the current manifest (Review Focus 4: identical hashes or it re-runs).
    Entries for ids the manifest no longer lists are ignored."""
    done = {}
    for e in entries:
        cur = manifest.get(e['id'])
        if cur and e['bin_sha'] == cur.get('bin_sha') \
                and e['face_sha'] == cur.get('face_sha'):
            done[e['id']] = e
    return done


def append_entry(path, entry):
    """Checkpoint law: the line is on disk (flush + fsync) the moment the
    binary finishes, before the next one starts."""
    with open(path, 'a') as f:
        f.write(json.dumps(entry, sort_keys=True) + '\n')
        f.flush()
        os.fsync(f.fileno())


def load_manifest(path, regenerate):
    if not os.path.exists(path):
        raise JobError('manifest missing: %s - regenerate with: %s'
                       % (path, regenerate))
    with open(path) as f:
        return json.load(f)


def plan(manifests):
    """The session's ordered job list: every status-ok manifest entry the
    card must time - baselines first, then Kcal, then kernels, then the
    split twins; within a group, by id (so each name's cc face runs right
    before its kiln face, the same-face pairs adjacent in the same
    session). Split entries carry no `timed` key at all (Task 1's schema
    predates it) and split twins ON the card is instrument 2, so plan()
    times them by default: only the -O faces, exactly like the baseline
    re-times - the card compares split co/ko against base co/ko, and the
    un-O faces have no card-side reference to compare against."""
    jobs = []
    for m in manifests:
        for e in m.get('entries', []):
            if e.get('status') != 'ok' or not e.get('bin_sha'):
                continue
            if e.get('timed'):
                jobs.append(e)
            elif e.get('kind') == 'split' and e.get('face') in ('co', 'ko'):
                jobs.append(e)
    def key(j):
        if j['kind'] == 'marginal':
            # LEG B order law: class-major, and within a class B_co S_co
            # B_ko S_ko, so a pair's faces sit adjacent for drift sanity.
            sub = '%s-%s-%s' % (j['class'], 0 if j['face'] == 'co' else 1,
                                j['role'])
            return (GROUPS.get(j.get('tag') or j['kind'], 9), sub, j['id'])
        return (GROUPS.get(j.get('tag') or j['kind'], 9), '', j['id'])
    return sorted(jobs, key=key)


def compilers_of(manifests):
    out = {}
    for m in manifests:
        out.update(m.get('compilers', {}))
    return out


def build_results(entries, results_path, session, compilers):
    """The totals file Task 3's --attrib consumes: every journal entry in
    session order, stamped with the session id and the compiler hashes.
    LEG B sessions (session id starts 'legB') get the --leg-b tool stamp;
    the schema is identical, so every reader stays single-code."""
    tool = ('probe_speed26 --leg-b' if str(session).startswith('legB')
            else 'probe_speed26 --leg-a')
    res = {'tool': tool, 'session': session,
           'ts': int(time.time()), 'compilers': compilers or {},
           'count': len(entries), 'entries': entries}
    os.makedirs(os.path.dirname(results_path) or '.', exist_ok=True)
    tmp = results_path + '.tmp'
    with open(tmp, 'w') as f:
        json.dump(res, f, indent=1, sort_keys=True)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, results_path)
    return res


TIME_RE = re.compile(r'^time (-?\d+)')
# The split twins print one extra `time <band> <ms>` line per phase (the
# band injections in probe_speed26.py --splits); kernel and baseline twins
# print only the total. A band name never starts with a digit or '-', so
# the two shapes cannot match each other's line.
BAND_RE = re.compile(r'^time ([A-Za-z_]\w*) (-?\d+)')


def parse_run(out, job_id, run_i, want_check):
    """The bench_kiln output contract, enforced per run: exactly one check
    line, equal to the manifest digest, and a time line. Returns
    (total_ms, bands): bands is the per-band split a split twin prints
    (`time argv 199`), {} for twins that print only the total."""
    cl = [l.strip() for l in out if l.strip().startswith('check')]
    if len(cl) != 1 or cl[0] != want_check:
        raise DigestError('%s run %d: check %r, manifest %r - session stops'
                          % (job_id, run_i, cl, want_check))
    total = None
    bands = {}
    for l in out:
        m = TIME_RE.match(l)
        if m:
            if total is None:
                total = int(m.group(1))
            continue
        m = BAND_RE.match(l)
        if m:
            bands[m.group(1)] = int(m.group(2))
    if total is None:
        raise JobError('%s run %d: no time line' % (job_id, run_i))
    return total, bands


def run_session(runner, jobs, journal_path, results_path, session='s',
                done=None, log=None, compilers=None):
    """The checkpointed session. Stage what must still run (hash-checked),
    then best-of-3 per binary in plan order, journaling each line the
    moment it finishes. On SessionAborted everything already finished is
    in the journal; re-run the same command and resume picks it up."""
    done = done or {}
    log = log or print
    needed = [j for j in jobs if j['id'] not in done]
    trim_torn(journal_path)
    os.makedirs(os.path.dirname(journal_path) or '.', exist_ok=True)
    log('session %s: %d jobs planned, %d done in the journal, %d to run'
        % (session, len(jobs), len(jobs) - len(needed), len(needed)))
    finished = []
    try:
        runner.begin(needed, log)
        for j in jobs:
            if j['id'] in done:
                log('SKIP %s resume (bin_sha+face_sha match)' % j['id'])
                continue
            runner.begin_job(j, journal_path)
            timed = [parse_run(runner.exec_job(j, i), j['id'], i, j['check'])
                     for i in range(3)]
            runs = [t for t, _b in timed]
            entry = {'id': j['id'], 'bin_sha': j['bin_sha'],
                     'face_sha': j['face_sha'], 'runs': runs,
                     'best_ms': min(runs), 'ts': int(time.time()),
                     'tag': j.get('tag') or j['kind']}
            # the band split of the BEST run (the one best_ms prices): the
            # --attrib table prints per-band rows from it; twins that print
            # no band lines get no bands key at all.
            bands = next((b for t, b in timed if t == entry['best_ms'] and b),
                         None)
            if bands:
                entry['bands'] = bands
            append_entry(journal_path, entry)
            log('RUN %s runs %s best %d ms' % (j['id'], runs, entry['best_ms']))
            finished.append(entry)
    finally:
        runner.end(log)
    entries, _ = read_journal(journal_path)
    build_results(entries, results_path, session, compilers)
    log('results: %s (%d entries)' % (results_path, len(entries)))
    return finished


# ------------------------------------------------------------------ fake
class FakeRunner:
    """The same interface the card runner implements (begin / begin_job /
    exec_job / end) with deterministic echo timings: it exists so --dry
    can prove the CONTROL FLOW - staging order, checkpoint-per-binary,
    crash, resume, results - without a board.

    timing: id -> (ms, ms, ms); default a stable per-id triple.
    digests: id -> check line to print instead (the runtime digest gate's
        test hook).
    crash_after=N: after N finished jobs, simulate a card hang on the
        next job (SessionAborted): exactly the mid-session death a resume
        must ride out."""

    def __init__(self, timing=None, crash_after=None, digests=None):
        self.timing = timing or {}
        self.crash_after = crash_after
        self.digests = digests or {}
        self.seen_journal_len = []
        self.staged = []

    def begin(self, jobs, log):
        log('FAKE begin: staging %d binaries to %s' % (len(jobs), REMOTE_DIR))
        for j in jobs:
            log('FAKE stage %s (hash checked, put+fetch)' % j['id'])
            self.staged.append(j['id'])

    def begin_job(self, job, journal_path):
        try:
            with open(journal_path) as f:
                n = len([l for l in f if l.strip()])
        except OSError:
            n = 0
        self.seen_journal_len.append(n)
        # n = entries already checkpointed: crash on the job AFTER the
        # Nth finished binary, the way a card hangs mid-session.
        if self.crash_after is not None and n >= self.crash_after:
            raise SessionAborted('FAKE simulated card hang during %s '
                                 '(journal holds %d finished binaries)'
                                 % (job['id'], n))

    def exec_job(self, job, run_i):
        digest = self.digests.get(job['id'], job['check'])
        ms = self.timing.get(job['id'])
        if ms is None:
            h = sum(job['id'].encode()) % 300
            ms = (100 + h, 90 + h, 110 + h)
        total = ms[run_i % len(ms)]
        out = [digest]
        # the split twins print one `time <band> <ms>` line per phase
        # before the total (exactly the card's contract): a fake split of
        # the total over the bands, last band carrying the remainder so
        # the bands always sum to the total.
        bands = [p['band'] for p in job.get('phases', [])]
        if bands:
            left = total
            for n, b in enumerate(bands):
                share = (left if n == len(bands) - 1
                         else max(1, total // (3 + n + run_i)))
                out.append('time %s %d' % (b, share))
                left -= share
        out.append('time %d' % total)
        return out

    def end(self, log):
        log('FAKE end')


# ------------------------------------------------------------------ board
class CardRunner:
    """The real session on the card: everything staged to /tmp/kb26 ONCE
    (put, then fetch back and compare sha256 against the manifest), then
    every binary run best-of-3 by path. board.py is imported only here,
    so the dry path and unit tests never touch pyserial."""

    def __init__(self, fixture_path):
        import bench_kiln as bk
        self.bk = bk
        self.fixture = fixture_path
        self.b = None
        self.remote = []

    def begin(self, jobs, log):
        import board
        self.board = board
        self.b = board.Board()
        try:
            self.b.run('echo hi', 5)          # the first command after a
        except board.BoardError:               # reset may be misread
            pass
        self.b.run('mkdir /tmp', 5)
        self.b.run('mkdir %s' % REMOTE_DIR, 5)
        self.b.put(self.fixture, '%s/prose.txt' % REMOTE_DIR)
        log('stage fixture %s -> %s/prose.txt' % (self.fixture, REMOTE_DIR))
        for j in jobs:
            local = os.path.join(ROOT, j['bin'])
            rname = '%s/%s.bin' % (REMOTE_DIR, j['id'])
            self.b.put(local, rname)
            back = self.b.fetch(rname)
            got = sha_of_bytes(back)
            if got != j['bin_sha'] or len(back) != os.path.getsize(local):
                raise SessionAborted('stage hash mismatch %s: card has %s '
                                     '(%d B), manifest %s (%d B) - the put '
                                     'did not land clean, nothing is timed'
                                     % (j['id'], got[:12], len(back),
                                        j['bin_sha'][:12],
                                        os.path.getsize(local)))
            self.remote.append((j['id'], rname))
            log('stage %s %s put+fetch sha256 ok' % (j['id'], got[:12]))

    def begin_job(self, job, journal_path):
        pass

    def exec_job(self, job, run_i):
        rname = dict(self.remote)[job['id']]
        if job['kind'] in ('kernel', 'marginal'):
            argv = job.get('argv', ['x'])
        else:
            argv = self.bk.argv_for(job['twin'], '%s/prose.txt' % REMOTE_DIR)
        return self.b.run(' '.join([rname] + argv),
                          WAIT.get(job.get('tag') or job['kind'], 300))

    def end(self, log):
        if self.b is None:
            return
        for _id, rname in self.remote:
            try:
                self.b.run('rm %s' % rname, 10)
            except self.board.BoardError:
                pass
        try:
            self.b.run('rm %s/prose.txt' % REMOTE_DIR, 10)
            self.b.run('rmdir %s' % REMOTE_DIR, 10)
        except self.board.BoardError:
            pass


def shipped_check(runner):
    """The final step fetches NOTHING but the two compiler faces, and
    hashes them against the shipped ones (task 4: stop and report on any
    face-hash mismatch - a changed compiler byte invalidates the leg)."""
    out = {}
    for remote, (want, size) in sorted(SHIPPED.items()):
        data = runner.b.fetch(remote)
        got = sha_of_bytes(data)
        out[remote] = {'sha256': got, 'bytes': len(data),
                       'ok': got == want and len(data) == size}
    return out


# ------------------------------------------------------------------ cli
def main(argv, leg='A'):
    """The card session: LEG A (baselines, Kcal, kernels, splits) or LEG B
    (baselines, Kcal, marginal pairs). Same journal/resume/digest/torn-tail/
    face-hash-end laws, same run_session; only the manifest, the paths and
    the session id differ (probe_speed26 --leg-a / --leg-b)."""
    dry = '--dry' in argv
    b = leg == 'B'
    journal = _opt(argv, '--journal',
                   JOURNAL_B_PATH if b else JOURNAL_PATH)
    results = _opt(argv, '--results',
                   RESULTS_B_PATH if b else RESULTS_PATH)
    crash_at = int(_opt(argv, '--dry-crash-at', '2'))
    session = 'leg%s26-%s' % (leg, time.strftime('%Y%m%d-%H%M%S'))
    if b:
        manifests = [load_manifest(MARGINAL_MANIFEST,
                                   'python3 tools/probe_speed26.py '
                                   '--marginal-kernels')]
    else:
        kern = load_manifest(KERNEL_MANIFEST,
                             'python3 tools/probe_speed26.py --kernels')
        spl = load_manifest(SPLIT_MANIFEST,
                            'python3 tools/probe_speed26.py --splits')
        manifests = [kern, spl]
    jobs = plan(manifests)
    comp = compilers_of(manifests)
    if dry:
        return dry_walk(jobs, comp, journal, results, session, crash_at, leg)
    import bench_kiln as bk
    import board
    entries, torn = read_journal(journal)
    done = usable(entries, {j['id']: j for j in jobs})
    if torn:
        print('journal: dropped a torn last line; that binary re-runs')
    runner = CardRunner(bk.FIXTURE)
    try:
        run_session(runner, jobs, journal, results, session=session,
                    done=done, compilers=comp)
    except (SessionAborted, DigestError, board.BoardError) as e:
        # a mid-session digest mismatch lands here too: the journal already
        # holds every finished binary, so the resume notice is the right
        # message, not a traceback (run_session's finally cleaned the card).
        print('LEG %s ABORTED: %s' % (leg, e))
        print('the journal at %s holds every finished binary: re-run the '
              'same command to resume this leg (identical hashes only)'
              % journal)
        return 2
    chk = shipped_check(runner)
    bad = [r for r, v in chk.items() if not v['ok']]
    for r, v in sorted(chk.items()):
        print('card %s %s/%d B %s' % (r, v['sha256'][:8], v['bytes'],
                                      'OK' if v['ok'] else 'MISMATCH'))
    if bad:
        print('LEG %s face check FAILED: %s differ from the shipped faces - ' % (leg,
              'the leg is void, this needs a fresh leg and fresh in-session '
              'baselines', ', '.join(bad)))
        return 1
    print('LEG %s complete: %d entries -> %s' % (leg, len(jobs), results))
    return 0


def _opt(argv, name, default):
    return argv[argv.index(name) + 1] if name in argv else default


def dry_walk(jobs, comp, journal, results, session, crash_at, leg='A'):
    """The no-board proof of the control flow, against the SAME runner
    interface the card session uses: staging order, baseline-first, the
    digest gate's inputs, checkpoint-per-binary, a SIMULATED mid-session
    crash, the journal resume on identical hashes, and the results file.
    The dry journal is a scratch file next to the real one."""
    journal = journal + '.dry'
    results = results + '.dry'
    if os.path.exists(journal):
        os.remove(journal)
    if os.path.exists(results):
        os.remove(results)
    print('=== dry pass 1: %d jobs, simulated hang after %d finished ==='
          % (len(jobs), crash_at))
    try:
        run_session(FakeRunner(crash_after=crash_at), jobs, journal, results,
                    session=session + '-p1', compilers=comp)
        print('DRY FAIL: the simulated crash never fired')
        return 1
    except SessionAborted as e:
        print('ABORTED as planned: %s' % e)
    entries, _ = read_journal(journal)
    print('journal checkpointed at %d entries: %s'
          % (len(entries), [e['id'] for e in entries]))
    print('=== dry pass 2: resume on identical hashes ===')
    done = usable(entries, {j['id']: j for j in jobs})
    run_session(FakeRunner(), jobs, journal, results,
                session=session + '-p2', done=done, compilers=comp)
    entries, torn = read_journal(journal)
    ids = [e['id'] for e in entries]
    res = json.load(open(results))
    fails = []
    if leg == 'B':
        # the same caught family as LEG A's zero-splits check: a LEG B
        # plan with zero marginal jobs times nothing the leg exists to
        # price, and a pair whose four faces are not adjacent loses the
        # drift-sanity law the class-major order exists for.
        marg = [j for j in jobs if j['kind'] == 'marginal']
        n_marg = len(marg)
        if n_marg == 0 or n_marg % 4:
            fails.append('LEG B plan carries %d marginal faces (want a '
                         'positive multiple of 4)' % n_marg)
        elif [j['id'] for j in marg] != ids[-n_marg:]:
            fails.append('marginal faces did not run last, in plan order')
        else:
            bad = []
            by_cls = {}
            for j in marg:
                by_cls.setdefault(j['class'], []).append(j['id'])
            for cls, got in sorted(by_cls.items()):
                stems = {i.rsplit('_', 1)[0][1:] for i in got}
                if len(stems) != 1:
                    bad.append('%s: mixed stems %s' % (cls, sorted(stems)))
                    continue
                s = stems.pop()
                exp = ['B%s_co' % s, 'S%s_co' % s, 'B%s_ko' % s, 'S%s_ko' % s]
                if got != exp:
                    bad.append('%s: %s want %s' % (cls, got, exp))
            if bad:
                fails.append('marginal pair order (want B_co S_co B_ko '
                             'S_ko per class): ' + '; '.join(bad))
        n_split = 0
    else:
        n_split = sum(1 for j in jobs if j['kind'] == 'split')
        if n_split == 0:
            # the caught family, fifth instance: a plan layer that passes every
            # test while production data (splits with no `timed` key) plans to
            # nothing. Instrument 2 is split twins ON the card: zero splits
            # means the dry walk walks a plan the card would never run.
            fails.append('LEG A plan carries 0 split twins (instrument 2 off)')
        elif [j['id'] for j in jobs if j['kind'] == 'split'] != ids[-n_split:]:
            fails.append('split twins did not run last, in plan order')
    if ids != [j['id'] for j in jobs]:
        fails.append('journal order != plan order')
    if torn:
        fails.append('torn line survived the resume')
    if [j['id'] for j in jobs if j.get('tag') == 'baseline'] \
            != ids[:sum(1 for j in jobs if j.get('tag') == 'baseline')]:
        fails.append('baseline re-times did not run first')
    if res['count'] != len(jobs) or [e['id'] for e in res['entries']] != ids:
        fails.append('results file does not match the journal')
    if not all(e['best_ms'] == min(e['runs']) and len(e['runs']) == 3
               for e in entries):
        fails.append('best-of-3 malformed')
    # the bands capture, same caught family as the zero-splits check: the
    # card prints `time <band> <ms>` lines, --attrib prints per-band rows
    # from them, and if the capture regressed the band rows would only
    # ever exist from hand-injected fixtures. Every split entry must carry
    # a bands dict covering its manifest phases and summing to best_ms.
    by_id = {e['id']: e for e in entries}
    band_bad = []
    for j in jobs:
        if j['kind'] != 'split':
            continue
        want = sorted(p['band'] for p in j.get('phases', []))
        e = by_id.get(j['id'])
        if not want:
            band_bad.append('%s: manifest carries no phases' % j['id'])
        elif e is None or not e.get('bands'):
            band_bad.append('%s: no bands captured' % j['id'])
        elif sorted(e['bands']) != want or sum(e['bands'].values()) \
                != e['best_ms']:
            band_bad.append('%s: bands %r vs phases %r at best_ms %d'
                            % (j['id'], e['bands'], want, e['best_ms']))
    if band_bad:
        fails.append('split bands capture: ' + '; '.join(band_bad))
    # a torn line left by a crash mid-write: the reader flags and drops it,
    # every finished entry survives, and trim_torn cleans the file so the
    # dropped id (never checkpointed fully) re-runs on the next resume:
    with open(journal, 'a') as f:
        f.write('{"id": "%s", "runs": [7, ' % 'Ktorn_co')
    entries2, torn2 = read_journal(journal)
    if not (torn2 and len(entries2) == len(jobs)):
        fails.append('torn-tail resume law failed in the dry walk')
    trim_torn(journal)
    entries3, torn3 = read_journal(journal)
    if torn3 or len(entries3) != len(jobs):
        fails.append('trim_torn did not leave a clean journal')
    tail = '%d split last' % n_split if leg == 'A' else \
        '%d marginal last' % sum(1 for j in jobs if j['kind'] == 'marginal')
    print('dry walk: %s (%d jobs, %d baseline + %d cal first, %s, '
          'resume proved, results %s)'
          % ('PASS' if not fails else 'FAIL: ' + '; '.join(fails),
             len(jobs), sum(1 for j in jobs if j.get('tag') == 'baseline'),
             sum(1 for j in jobs if j.get('tag') == 'cal'), tail, results))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
