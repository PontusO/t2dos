#!/usr/bin/env python3
"""The kiln-vs-cc twin benchmark: tests/kbench/NAME.c + NAME.kiln pairs,
built four ways (cc plain, cc -O, kiln plain, kiln -O) plus a gcc -O0 native
build for the check parity, mirroring tools/bench.py's contract.

Each pair runs the same algorithm (port-shaped work: file walks, byte loops,
argv scans) and prints exactly "check <digest>" then "time <ms>" (millis()).
The digest must be byte-identical across all five builds before any table is
printed - a matrix over diverging digests compares nothing. The harness
refuses the table (exit 1) on any check difference, or on any build that
fails, prints no check line, or exits nonzero.

  bench_kiln.py --pc       build and run under qemu-arm/host_linux (native
                           build on the host), fixtures staged into
                           root/tmp/kbench for the run and cleaned after
  bench_kiln.py --board    the same on the board: binaries and the fixture go
                           to /tmp/kbench (owner-gated, like bench.py --board)
  --only NAME              just that twin (may be repeated)
  --quick                  time each build once instead of three times (the
                           board leg always times once per build)
  --verbose                also print every run's ms behind each best

The table rows are the twins, the columns are cc, cc -O, kiln, kiln -O: ms
(best of the runs; qemu timings are noisy, bench.py's own words) and the
.bin's text bytes. Build scratch lives in build/kbench; nothing under
root/bin is touched.
"""
import glob
import os
import re
import shutil
import struct
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
BENCH = os.path.join(ROOT, 'tests', 'kbench')
WORK = os.path.join(ROOT, 'build', 'kbench')
CC = os.path.join(ROOT, 'src', 'compiler', 'cc')
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
QROOT = os.path.join(ROOT, 'root')
FIXTURE = os.path.join(BENCH, 'fixtures', 'prose.txt')
BUFFSZ = 32768                      # the twins' text buffer

# argv words after the program path; argv[1] slot carries the fixture path
# (the harness fills it in - it differs between the qemu and native legs).
# argwalk's fixture IS its argv list: fixed here, same for every build.
TARGETS = ['the', 'and', 'kernel', 'memory', 'buffer', 'value', 'runner', 'system']
ARGV = {
    'wordfreq': TARGETS,
    'argwalk': ['-l', '42runner', 'notes.txt', '-warn', '-z', '7', 'input.raw',
                '-nohex', '987654', '-q', '--fast-mode', '-verbose'],
}
TAGS = (('c', 'cc', '.bin'), ('co', 'cc -O', '.bin'),
        ('k', 'kiln', '.bin'), ('ko', 'kiln -O', '.bin'))


def fail(msg):
    print('FAIL: ' + msg)
    sys.exit(1)


def code_size(path):
    with open(path, 'rb') as f:
        hdr = struct.unpack('<5I', f.read(20))
    return hdr[1]


def checks(lines):
    return [l.strip() for l in lines if l.startswith('check')]


def ms(lines):
    for l in lines:
        m = re.match(r'time (-?\d+)', l)
        if m:
            return int(m.group(1))
    return None


def argv_for(name, path):
    words = ARGV.get(name, [])
    if name != 'argwalk':
        return [path] + words
    return list(words)


def check_fixture():
    if not os.path.exists(FIXTURE):
        fail('fixture missing: ' + os.path.relpath(FIXTURE, ROOT))
    data = open(FIXTURE, 'rb').read()
    if not (0 < len(data) < BUFFSZ):
        fail('fixture must be non-empty and under %d bytes, is %d' % (BUFFSZ, len(data)))
    if max(data) > 127:
        fail('fixture must stay pure ASCII (char signedness would split the twins)')


def build(names):
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK)
    shutil.copy(FIXTURE, os.path.join(WORK, 'prose.txt'))
    ref = {}
    for n in names:
        src = os.path.join(BENCH, n + '.c')
        ksrc = os.path.join(BENCH, n + '.kiln')
        if not os.path.exists(ksrc):
            fail('%s: no kiln twin at tests/kbench/%s.kiln' % (n, n))
        exe = os.path.join(WORK, n + '.native')
        subprocess.run(['gcc', '-w', '-O0', '-include', os.path.join(BENCH, 'native.h'),
                        '-o', exe, src], check=True)
        r = subprocess.run([exe] + argv_for(n, os.path.join(WORK, 'prose.txt')),
                           capture_output=True, text=True, timeout=120)
        out = r.stdout.splitlines()
        ref[n] = checks(out)
        if r.returncode or not ref[n]:
            fail('%s: gcc build prints no check line (exit %d)' % (n, r.returncode))
        for tag, flags in (('c', []), ('co', ['-O'])):
            r = subprocess.run([CC] + flags + ['-I', os.path.join(ROOT, 'src', 'lib'),
                                '-o', os.path.join(WORK, '%s_%s.bin' % (n, tag)), src],
                               capture_output=True, text=True, cwd=ROOT)
            if r.returncode:
                fail('%s: cc %s: %s' % (n, ' '.join(flags), r.stdout + r.stderr))
        # libt2 only when the twin reaches the path door (argz is an archive
        # member); match the call shape, not the bare word - argwalk.kiln's
        # comment says "arg, not argz" and arg is a kiln builtin. The -O
        # twin links the -O archive (phase 22 members gate: libt2o.a, the
        # same src/kiln/lib sources built kiln -c -O); the plain k leg stays
        # on -lt2, byte-frozen.
        lt2 = ['-lt2'] if 'argz(' in open(ksrc).read() else []
        for tag, flags in (('k', []), ('ko', ['-O'])):
            libs = ['-lt2o'] if (lt2 and tag == 'ko') else lt2
            r = subprocess.run([KILN] + flags + ['-o', os.path.join(WORK, '%s_%s.bin' % (n, tag)),
                                ksrc] + libs, capture_output=True, text=True, cwd=ROOT)
            if r.returncode:
                fail('%s: kiln %s: %s' % (n, ' '.join(flags), r.stdout + r.stderr))
    return ref


def run_qemu(bin_guest, argl):
    cmd = ['qemu-arm', os.path.join(ROOT, 'host_linux'), '-r', QROOT, bin_guest] + argl
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=300, cwd=ROOT)
    if r.returncode:
        fail('%s: exit %d: %s' % (bin_guest, r.returncode, (r.stdout + r.stderr).strip()))
    return r.stdout.splitlines()


def timed(out, name, label, ref_checks):
    # the honesty gate per run: any build whose check line differs from the
    # reference (the gcc native build) refuses the whole table, right here
    got = checks(out)
    if got != ref_checks:
        fail('%s (%s): check %s, reference %s - digests diverge, table refused'
             % (name, label, got, ref_checks))
    t = ms(out)
    if t is None:
        fail('%s (%s): no time line' % (name, label))
    return t


def run_pc(names, ref, quick):
    # host_linux sees only root/: run the builds and the fixture from a
    # temporary directory in it (bench.py's pattern, cleaned in the end)
    tmp = os.path.join(QROOT, 'tmp', 'kbench')
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp)
    shutil.copy(FIXTURE, tmp)
    runs = 1 if quick else 3
    res = {}                     # (name, label) -> list of ms, one per run
    try:
        for n in names:
            hargv = argv_for(n, os.path.join(WORK, 'prose.txt'))
            res[n, 'native'] = [timed(subprocess.run([os.path.join(WORK, n + '.native')] + hargv,
                                                     capture_output=True, text=True,
                                                     timeout=300).stdout.splitlines(),
                                      n, 'native', ref[n])
                                for _ in range(runs)]
            gargv = argv_for(n, '/tmp/kbench/prose.txt')
            for tag, label, _ in TAGS:
                f = '%s_%s.bin' % (n, tag)
                shutil.copy(os.path.join(WORK, f), tmp)
                res[n, label] = [timed(run_qemu('/tmp/kbench/' + f, gargv), n, label, ref[n])
                                 for _ in range(runs)]
                os.remove(os.path.join(tmp, f))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    return res


def run_board(names, ref):
    import board
    b = board.Board()
    try:
        b.run('echo hi', 5)                 # the first command after a reset may be misread
    except board.BoardError:
        pass
    b.run('mkdir /tmp', 5)
    b.run('mkdir /tmp/kbench', 5)
    b.put(FIXTURE, '/tmp/kbench/prose.txt')
    res = {}
    try:
        for n in names:
            argv = argv_for(n, '/tmp/kbench/prose.txt')
            for tag, label, _ in TAGS:
                f = '%s_%s.bin' % (n, tag)
                b.put(os.path.join(WORK, f), '/tmp/kbench/' + f)
                out = b.run(' '.join(['/tmp/kbench/' + f] + argv), 300)
                res[n, label] = [timed(out, n, label, ref[n])]
                b.run('rm /tmp/kbench/' + f, 10)
    finally:
        b.run('rm /tmp/kbench/prose.txt', 10)
        b.run('rmdir /tmp/kbench', 10)
    return res


def table(names, res, where, runs):
    print('%-9s %8s %8s %8s %8s %8s %8s %8s %8s' %
          ('', 'cc ms', 'cc-O ms', 'kiln ms', 'k-O ms', 'cc B', 'cc-O B', 'kiln B', 'k-O B'))
    tot = [0, 0, 0, 0]
    sz = [0, 0, 0, 0]
    for n in names:
        row = []
        sizes = []
        for i, (tag, label, _) in enumerate(TAGS):
            row.append(min(res[n, label]))
            sizes.append(code_size(os.path.join(WORK, '%s_%s.bin' % (n, tag))))
            tot[i] += row[-1]
            sz[i] += sizes[-1]
        print('%-9s %8d %8d %8d %8d %8d %8d %8d %8d' % (n, row[0], row[1], row[2], row[3],
                                                        sizes[0], sizes[1], sizes[2], sizes[3]))
    print('%-9s %8d %8d %8d %8d %8d %8d %8d %8d' %
          ('total', tot[0], tot[1], tot[2], tot[3], sz[0], sz[1], sz[2], sz[3]))
    print('kiln/cc %.2fx  kiln-O/cc-O %.2fx  kiln-O/cc %.2fx  (ms totals, %s)' %
          (tot[2] / tot[0] if tot[0] else 0, tot[3] / tot[1] if tot[1] else 0,
           tot[3] / tot[0] if tot[0] else 0, where))
    runlabel = 'one run' if runs == 1 else 'best of %d runs' % runs
    print('ok: %d twins, digests equal across all builds (%s, %s each)' %
          (len(names), where, runlabel))


def main(argv):
    mode = None
    only = []
    quick = False
    verbose = False
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ('--pc', '--board'):
            mode = a
        elif a == '--only' and i + 1 < len(argv):
            i += 1
            only.append(argv[i])
        elif a == '--quick':
            quick = True
        elif a == '--verbose':
            verbose = True
        else:
            print(__doc__)
            return 2
        i += 1
    if not mode:
        print(__doc__)
        return 2
    check_fixture()
    names = sorted(os.path.basename(p)[:-5] for p in glob.glob(os.path.join(BENCH, '*.kiln')))
    if only:
        names = [n for n in names if n in only]
        if not names:
            fail('no twin named ' + ', '.join(only))
    ref = build(names)
    res = run_pc(names, ref, quick) if mode == '--pc' else run_board(names, ref)
    labels = [l for _, l, _ in TAGS]
    if mode == '--pc':
        labels = ['native'] + labels     # run_board times no native leg
    runs = (1 if quick else 3) if mode == '--pc' else 1   # board always runs once
    if verbose:
        for n in names:
            print('runs %-9s %s' % (n, '  '.join(
                '%s %s' % (label, '/'.join(str(t) for t in res[n, label]))
                for label in labels)))
    table(names, res, 'qemu' if mode == '--pc' else 'board', runs)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
