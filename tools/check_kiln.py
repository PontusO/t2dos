#!/usr/bin/env python3
"""Check the kiln compiler against the cases in tests/kiln/.

A case is tests/kiln/NAME.kiln. Its header lines (the '#' comments at the top) say what
must happen; everything after them is the program:

  ## expect: TEXT    the literal stdout the program must print (C escapes allowed,
                     nothing means it must print no output). Default: no output.
  ## exit: N         the exit code it must end with. Default: 0.
  ## error: TEXT     a substring expected in kiln's stderr: the case must fail to
                     compile (kiln exits nonzero, writes no .bin) and nothing runs.
                     With an explicit ## exit too, that value is the EXACT exit
                     code the failed compile must end with - a clean refusal is
                     1, so a crashing checker (a signal rc) fails the case.
  ## once: TEXT      a substring that must appear EXACTLY ONCE in that stderr (the
                     "one mistake speaks once" pins: with ## error it also counts
                     the reported wording; alone it still demands a failed compile).
  ## never: TEXT     a substring that must NOT appear in that stderr (the "death
                     alone" pins: with ## error it proves a dead row meets only
                     its death sentence at a door, the rights wording absent;
                     alone it still demands a failed compile).
  ## args: A B C     program arguments appended to the qemu-arm command line after
                     the .bin path (the program's argv[0] is that path, argc counts
                     it). Default: no arguments, the command stays as it was.
  ## mkdir: NAME     a subdirectory created inside the run dir before the run, so
                     the program finds it at /tmp/kilntest/NAME. The run dir is
                     recreated per check, so the directory is always fresh.
                     Default: no directory.

  check_kiln.py --pc [case ...]   compile each case (all of them, or only the ones
                       named: bare names or paths) with ./build/host/kiln into
                       root/tmp/kilntest/, run it under qemu-arm with host_linux as
                       /tmp/kilntest/NAME.bin, and compare stdout and the exit code.
                       A case may ship a sibling NAME.data: it is copied into the run
                       dir first, so the program finds it at /tmp/kilntest/NAME.data.
                       An ## error: case is only compiled, and never run.
  check_kiln.py --pc --bless      rewrite the golden assembly: every case that
                       compiles gets its `kiln -S` output in tests/kiln/golden/
                       NAME.s (the goldens are Task 5's; --bless is how they move).
  check_kiln.py --pc -v           print the commands, what each program printed and
                       exited with, and the golden diff when a golden differs.
  check_kiln.py --opt-asm         the phase-21 -O identity legs (no qemu, no goldens
                       written): (1) the app corpus - every src/kiln/apps/*.kiln is
                       compiled twice, `kiln -S` and `kiln -O -S`, into a PID-unique
                       scratch under root/tmp (removed on every exit path, like
                       check_ports --asm does) and the two .s files are byte-compared:
                       kiln -O is a pass-through until a rule lands, and the 20-40 KB
                       app assemblies flush the 4 KB writer many times over, so the
                       leg pins the whole capture path. (2) the case goldens - every
                       tests/kiln case that has a golden is compiled with `kiln -O -S`
                       and compared against the SAME golden: the goldened pin for the
                       identity, riding the golden set check_kiln already owns.
                       (3) the opt cases - every tests/kiln/optcases/*.kiln is
                       compiled twice and byte-compared like an app (the contract
                       for an opt case is the same: `kiln -O -S` bytes == `kiln -S`
                       bytes, identity is the golden until Task 3 changes it), and
                       its plain .s is checked to still carry the line shapes its
                       header names: the round-trip pin plus Task 3's poison pins,
                       and a case that stopped compiling to its shapes would pin
                       nothing, so that fails too.
                       Exit status 0 when every leg passed.

tests/kiln/golden/NAME.s, once it exists, is compared with the case's `kiln -S` output
too: that pins deterministic emission (our version of check_ref, since there is no
earlier kiln to diff against). Exit status 0 when every case passed.
"""
import difflib
import glob
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KILN = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'kiln'), ROOT)
HOST = os.path.join(ROOT, 'host_linux')
CASES = os.path.join(ROOT, 'tests', 'kiln')
GOLDEN = os.path.join(CASES, 'golden')
WORK = os.path.join(ROOT, 'root', 'tmp', 'kilntest')   # build output; the program's /tmp
RUNTMP = '/tmp/kilntest'
HDR = re.compile(r'^##\s*(expect|exit|error|once|never|args|mkdir)\s*:\s*(.*)$')
verbose = False
bless = False


def unescape(s):
    """a header value: C escapes, every other byte as it stands in the file"""
    return s.encode('utf-8').decode('unicode_escape').encode('latin-1')


class Case:
    def __init__(self, path):
        self.path = path
        self.name = os.path.splitext(os.path.basename(path))[0]
        self.rel = os.path.relpath(path, ROOT)
        self.expect = b''
        self.exit = 0
        self.exit_set = False             # ## exit given at all: on an error
                                          # case it pins the EXACT compile
                                          # exit (a refusal is 1, a crash
                                          # is a negative signal rc)
        self.error = None
        self.once = None                    # ## once: a substring that must count 1
        self.never = None                   # ## never: a substring forbidden in
                                            # the stderr (the death-alone pins)
        self.args = []                      # ## args: split on spaces, appended to
                                            # the run command after the .bin path
        self.mkdir = None                   # ## mkdir: a subdir to create in the
                                            # run dir before the run
        self.compiled = False             # --bless only rewrites what compiled
        # the '#' comments at the top are the header; the rest of the file is the
        # program, and it goes to kiln as it stands (kiln reads '#' as a comment)
        for line in open(path, 'r', encoding='utf-8').read().split('\n'):
            m = HDR.match(line)
            if not m:
                continue
            key, val = m.group(1), m.group(2)
            if key == 'expect':
                self.expect = unescape(val)
            elif key == 'exit':
                self.exit = int(val.strip(), 0)
                self.exit_set = True
            elif key == 'args':
                self.args = val.split()
            elif key == 'mkdir':
                self.mkdir = val.strip()
            elif key == 'once':
                self.once = val
            elif key == 'never':
                self.never = val
            else:
                self.error = val


def load_cases(only):
    paths = sorted(glob.glob(os.path.join(CASES, '*.kiln')))
    if only:
        have = [os.path.basename(p) for p in paths]
        want = []
        for a in only:
            b = os.path.basename(a)
            want.append(b if b.endswith('.kiln') else b + '.kiln')
        missing = [a for a in only if (a.endswith('.kiln') and os.path.basename(a) not in have)
                   or (not a.endswith('.kiln') and os.path.basename(a) + '.kiln' not in have)]
        if missing:
            raise SystemExit('no such case: %s' % ', '.join(missing))
        paths = [p for p in paths if os.path.basename(p) in want]
    return [Case(p) for p in paths]


def show(v):
    return repr(v.decode('utf-8', 'replace')) if isinstance(v, bytes) else repr(v)


def bad(where, case, want, got):
    print('FAIL %s (%s)' % (case.name, where))
    print('  expected: %s' % show(want))
    print('  got:      %s' % show(got))
    return False


# ------------------------------------------------------------------ the three steps
def compile_case(case, out, asm=False):
    """kiln [-S] -o out SRC; the CompletedProcess (kiln writes its errors to stderr)"""
    cmd = [KILN] + (['-S'] if asm else []) + ['-o', out, case.rel]
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT, timeout=60)
    if verbose:
        print('  $ %s -> %d' % (' '.join(cmd), r.returncode))
        if r.stderr:
            print('    ' + r.stderr.strip().replace('\n', '\n    '))
    return r


def run_case(case):
    """qemu-arm host_linux -r root /tmp/kilntest/NAME.bin"""
    data = os.path.join(CASES, case.name + '.data')
    if os.path.exists(data):      # a sibling .data rides into the run dir,
        shutil.copyfile(data, os.path.join(WORK, case.name + '.data'))
        # which the root mapping shows the program as /tmp/kilntest/NAME.data
    if case.mkdir:            # ## mkdir: the run dir gets a fresh subdir, visible
        os.makedirs(os.path.join(WORK, case.mkdir), exist_ok=True)
        # to the program as /tmp/kilntest/NAME (the run dir is recreated per check)
    r = subprocess.run(['qemu-arm', HOST, '-r', os.path.join(ROOT, 'root'),
                        RUNTMP + '/' + case.name + '.bin'] + case.args,
                       capture_output=True, cwd=ROOT, timeout=30)
    if verbose:
        print('  ran %s/%s.bin -> exit %d, stdout %s'
              % (RUNTMP, case.name, r.returncode, show(r.stdout)))
    return r


def check_error_case(case):
    """an ## error: case: kiln must fail, say the expected thing and write no .bin"""
    binp = os.path.join(WORK, case.name + '.bin')
    if os.path.exists(binp):
        os.remove(binp)
    r = compile_case(case, binp)
    if r.returncode == 0:
        return bad('compile', case, 'a nonzero exit, stderr with %r' % case.error, 'exit 0')
    if case.exit_set and r.returncode != case.exit:
        # an explicit ## exit on an error case pins the refusal's EXACT exit:
        # a clean checker answer is 1; a crash is a negative (signal) rc -
        # the case must fail where the checker core-dumps (guard round)
        return bad('compile exit', case, 'exit %d' % case.exit, 'exit %d' % r.returncode)
    if os.path.exists(binp):
        return bad('output of a failed compile', case, 'no %s' % os.path.relpath(binp, ROOT),
                   'it was written')
    if case.error is not None and case.error not in r.stderr:
        return bad('stderr', case, case.error, r.stderr)
    if case.once is not None:
        n = r.stderr.count(case.once)
        if n != 1:
            return bad('once', case, '%r exactly once' % case.once,
                       '%d occurrence(s) in %s' % (n, r.stderr))
    if case.never is not None and case.never in r.stderr:
        return bad('never', case, '%r absent from stderr' % case.never,
                   'found in %s' % r.stderr)
    # -S is the pre-board review gate: an error there too, and no assembly written
    sp = os.path.join(WORK, case.name + '.err.s')
    r2 = compile_case(case, sp, asm=True)
    if r2.returncode == 0:
        return bad('-S', case, 'a nonzero exit, stderr with %r' % case.error, 'exit 0')
    if case.exit_set and r2.returncode != case.exit:
        return bad('-S exit', case, 'exit %d' % case.exit, 'exit %d' % r2.returncode)
    if os.path.exists(sp):
        return bad('-S output of a failed compile', case, 'no %s' % os.path.relpath(sp, ROOT),
                   'it was written')
    return True


def check_golden(case):
    """the case's `kiln -S` output against tests/kiln/golden/NAME.s (--bless rewrites)"""
    gold = os.path.join(GOLDEN, case.name + '.s')
    tmp = os.path.join(WORK, case.name + '.s')
    r = compile_case(case, tmp, asm=True)
    if r.returncode != 0:
        return bad('kiln -S', case, 'assembly on the output path', r.stderr)
    got = open(tmp, 'rb').read()
    if bless:
        os.makedirs(GOLDEN, exist_ok=True)
        open(gold, 'wb').write(got)
        if verbose:
            print('  blessed %s' % os.path.relpath(gold, ROOT))
        return True
    if not os.path.exists(gold):
        return True                             # no golden for this case: nothing to pin
    want = open(gold, 'rb').read()
    if want != got:
        if verbose:
            for l in difflib.unified_diff(want.decode('utf-8', 'replace').split('\n'),
                                          got.decode('utf-8', 'replace').split('\n'),
                                          'golden', 'kiln -S', lineterm=''):
                print('  ' + l)
        return bad('golden assembly', case, want, got)
    return True


def check_case(case):
    """a positive case: compile, run it under qemu, compare stdout and the exit code"""
    binp = os.path.join(WORK, case.name + '.bin')
    r = compile_case(case, binp)
    if r.returncode != 0:
        return bad('compile', case, 'exit 0', 'exit %d: %s' % (r.returncode, r.stderr.strip()))
    if not os.path.exists(binp):
        return bad('compile', case, 'an output .bin', 'none was written')
    case.compiled = True
    q = run_case(case)
    ok = True
    if q.stdout != case.expect:
        ok = bad('stdout', case, case.expect, q.stdout)
    if q.returncode != case.exit:
        ok = bad('exit code', case, case.exit, q.returncode) and ok
    return ok


# ------------------------------------------------------------------ the --opt-asm legs
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')
OPTCASES = os.path.join(CASES, 'optcases')

KL_DEF = re.compile(r'^kL\d+:$')
KL_BR = re.compile(r'^\tb\w*\.w\t(kL\d+)$')


def opt_shape_problems(name, text):
    """the opt case's promised shapes (its header names them): identity is the
    contract, these keep the pins non-vacuous for Task 3. Returns problem lines,
    empty when every shape the case promises is present in the .s."""
    lines = text.split('\n')
    have = set()
    heads = 0
    for i in range(len(lines) - 1):
        if lines[i].startswith('\t.global\t') and lines[i + 1] == lines[i][9:] + ':':
            heads += 1
    if heads >= 2:
        have.add('two function heads')
    if any(l.startswith('\t.byte') for l in lines):
        have.add('a .byte literal line')
    defs = {l[:-1] for l in lines if KL_DEF.match(l)}
    refs = {m.group(1) for l in lines if (m := KL_BR.match(l))}
    if defs - refs:
        have.add('an unreferenced kL label')
    for i in range(len(lines) - 1):
        nxt = lines[i + 1] or ''
        if lines[i] == '\tpop\t{r7, pc}':
            if KL_DEF.match(nxt):
                have.add('a trap tail after a pop {r7, pc}')
            if nxt.startswith('\t.global\t'):
                have.add('a function boundary right after a pop {r7, pc}')
        if (lines[i].startswith('\tpop\t{r') and lines[i] != '\tpop\t{r7, pc}'
                and nxt.startswith('\tmov')):
            have.add('a mov-family line right after a pop {rN}')
    stores = [i for i, l in enumerate(lines) if l.startswith('\tstr')]
    for x in range(len(stores) - 1):
        i, j = stores[x], stores[x + 1]
        if (lines[i] == lines[j]
                and any(lines[k].startswith('\tbl') for k in range(i + 1, j))):
            have.add('a dead-store pair separated by a bl')
    if len(text.encode()) < 4096:
        have.add('an output under 4 KB')
    promised = OPT_SHAPES.get(name, [])
    return ['missing %s in the emitted .s (the source no longer exercises the shape)' % w
            for w in promised if w not in have]


# the shapes each opt case's header promises (keep in sync with its comments)
OPT_SHAPES = {
    'twofn': ['two function heads', 'a .byte literal line', 'an unreferenced kL label',
              'a trap tail after a pop {r7, pc}', 'a mov-family line right after a pop {rN}'],
    'deadstore': ['a dead-store pair separated by a bl',
                  'a function boundary right after a pop {r7, pc}'],
    'tiny': ['an output under 4 KB'],
}


def opt_compile(extra_args, out, src_rel):
    """kiln [-O] [-S] -o out SRC (the same invocation the check_ports --asm leg
    uses, plus the phase-21 -O); the CompletedProcess, errors on stderr"""
    cmd = [KILN] + extra_args + ['-o', out, src_rel]
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT, timeout=60)
    if verbose:
        print('  $ %s -> %d' % (' '.join(cmd), r.returncode))
    return r


def opt_asm_main():
    """the three -O identity legs (docstring): the app corpus A/B byte-compare,
    the case goldens re-read with -O, and the opt cases (A/B plus their shape
    pins). Scratch is a PID-unique dir under the gitignored root/tmp, removed
    on every exit path (check_ports --asm's shape)"""
    if not os.path.exists(os.path.join(ROOT, KILN)):
        print('no %s binary, run `make`' % KILN)
        return 1
    tmp = os.path.join(ROOT, 'root', 'tmp', 'kilnopt-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)
    fails = []
    n_app = 0
    n_gold = 0
    n_opt = 0
    try:
        # leg 1: every app compiles identically plain and with -O (these .s files
        # are 20-40 KB: the 4 KB writer flushes mid-stream many times, so the
        # leg pins the whole capture path, not just the final flush)
        for src in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
            rel = os.path.relpath(src, ROOT)
            name = os.path.splitext(os.path.basename(src))[0]
            a = os.path.join(tmp, name + '.plain.s')
            b = os.path.join(tmp, name + '.opt.s')
            ra = opt_compile(['-S'], a, rel)
            rb = opt_compile(['-O', '-S'], b, rel)
            if ra.returncode != 0:
                fails.append('app %s: kiln -S exit %d: %s'
                             % (name, ra.returncode, ra.stderr.strip()))
                continue
            if rb.returncode != 0 or rb.stderr != ra.stderr:
                fails.append('app %s: kiln -O -S exit %d (plain: %d), stderr %s'
                             % (name, rb.returncode, ra.returncode, rb.stderr.strip()))
                continue
            plain = open(a, 'rb').read()
            if plain != open(b, 'rb').read():
                fails.append('app %s: kiln -O -S bytes differ from kiln -S' % name)
                continue
            if len(plain) <= 4096:
                fails.append('app %s: plain .s is %d bytes, under the 4 KB writer: '
                             'the many-flush capture leg needs bigger assemblies'
                             % (name, len(plain)))
                continue
            n_app += 1
            print('  ok   %s' % name)
        # leg 2: the goldened cases - the -O compile must answer the SAME golden
        # bytes (the goldened pin for the identity, riding the golden set)
        for gold in sorted(glob.glob(os.path.join(GOLDEN, '*.s'))):
            name = os.path.splitext(os.path.basename(gold))[0]
            src = os.path.join(CASES, name + '.kiln')
            if not os.path.exists(src):
                continue                 # a golden whose case is gone pins nothing
            rel = os.path.relpath(src, ROOT)
            out = os.path.join(tmp, name + '.case.opt.s')
            r = opt_compile(['-O', '-S'], out, rel)
            if r.returncode != 0:
                fails.append('case %s: kiln -O -S exit %d: %s'
                             % (name, r.returncode, r.stderr.strip()))
                continue
            if open(gold, 'rb').read() != open(out, 'rb').read():
                fails.append('case %s: kiln -O -S differs from %s'
                             % (name, os.path.relpath(gold, ROOT)))
                continue
            n_gold += 1
        # leg 3: the opt cases - the same A/B byte-identity as an app, plus the
        # shape pins that keep Task 3's poison pins non-vacuous
        for src in sorted(glob.glob(os.path.join(OPTCASES, '*.kiln'))):
            rel = os.path.relpath(src, ROOT)
            name = os.path.splitext(os.path.basename(src))[0]
            a = os.path.join(tmp, name + '.optcase.plain.s')
            b = os.path.join(tmp, name + '.optcase.opt.s')
            ra = opt_compile(['-S'], a, rel)
            rb = opt_compile(['-O', '-S'], b, rel)
            if ra.returncode != 0:
                fails.append('opt case %s: kiln -S exit %d: %s'
                             % (name, ra.returncode, ra.stderr.strip()))
                continue
            if rb.returncode != 0 or rb.stderr != ra.stderr:
                fails.append('opt case %s: kiln -O -S exit %d (plain: %d), stderr %s'
                             % (name, rb.returncode, ra.returncode, rb.stderr.strip()))
                continue
            plain = open(a, 'rb').read()
            if plain != open(b, 'rb').read():
                fails.append('opt case %s: kiln -O -S bytes differ from kiln -S' % name)
                continue
            problems = opt_shape_problems(name, plain.decode('utf-8', 'replace'))
            for why in problems:
                fails.append('opt case %s: %s' % (name, why))
            if problems:
                continue
            n_opt += 1
            print('  ok   %s' % name)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
        try:
            os.rmdir(os.path.dirname(tmp))
        except OSError:
            pass                        # root/tmp holds another checker's scratch
    for why in fails:
        print('  FAIL %s' % why)
    if fails:
        print('FAIL: %d of %d check(s) (%d app(s), %d golden(s), %d opt case(s) passed)'
              % (len(fails), len(fails) + n_app + n_gold + n_opt, n_app, n_gold, n_opt))
        return 1
    print('ok: %d app(s), %d golden(s), %d opt case(s)' % (n_app, n_gold, n_opt))
    return 0


def main():
    global verbose, bless
    verbose = '-v' in sys.argv
    bless = '--bless' in sys.argv
    only = [a for a in sys.argv[1:] if not a.startswith('-')]
    if '--opt-asm' in sys.argv:
        if only:
            raise SystemExit('check_kiln --opt-asm: the leg takes no case names')
        return opt_asm_main()
    if '--pc' not in sys.argv:
        print(__doc__.strip())
        return 1
    if not os.path.exists(os.path.join(ROOT, KILN)):
        print('no %s binary, run `make`' % KILN)
        return 1
    cases = load_cases(only)
    if not cases:
        print('no cases in %s' % os.path.relpath(CASES, ROOT))
        return 1
    if not bless and not os.path.exists(HOST):
        print('no host_linux binary, run `make host`')
        return 1
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK, exist_ok=True)
    bad_n = 0
    for case in cases:
        if case.error is not None or case.once is not None or case.never is not None:
            ok = check_error_case(case)
        else:
            ok = check_case(case)
            if case.compiled:
                ok = check_golden(case) and ok
        if ok:
            print('PASS %s' % case.name)
        else:
            bad_n = bad_n + 1
    if bad_n:
        print('FAIL: %d of %d case(s)' % (bad_n, len(cases)))
        return 1
    print('ok: %d case(s)' % len(cases))
    return 0


sys.exit(main())
