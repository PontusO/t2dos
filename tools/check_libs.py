#!/usr/bin/env python3
"""Check kiln's library-linkage faces (phase 20) against the cases in tests/libs/.

A case is a directory tests/libs/NAME/. The case kind is the expected file:

  asm-diff    NAME.kiln + NAME.expected.s: compile the source with
              build/host/kiln -S into a scratch file and byte-compare it with
              NAME.expected.s. No link, no run - the case pins the emitted
              assembly (the shape an external symbol reference takes, the
              absence of a stub), which check_kiln.py cannot host: it
              compiles AND RUNS every non-## error case, and a program that
              CALLS an extern has an undefined symbol and cannot link or run.

  asm-with-archive  asm-diff with an object input: the case dir also holds
              tiny.s, the fixture source, which this script assembles to a
              tiny.o with build/host/as inside the case run - a text fixture,
              never a checked-in binary object, so the object is rebuilt from
              source every run and the case stays reproducible. kiln -S then
              compiles NAME.kiln beside the object, whose suffix sets kiln's
              archive flag: the face under test is the app image owning the
              whole prelude and naming kargc/kargv (phase 20 Task 5). The
              object is a real one (kiln reads only the suffix today; Task
              6's link driver consumes it for real). Detection: a tiny.s in
              the case dir.

  -c symbols  NAME.kiln + NAME.expected.symbols whose lines are `T name` /
              `U name`: compile the source with build/host/kiln -c into a
              scratch object, read build/host/nm and compare the object's
              defined (T) and undefined (U) symbols, sorted. This pins the
              symbol table a library object exposes WITHOUT linking: the
              non-prelude fns defined, the prelude's names and the argv slot
              symbols left undefined, no main.

  -c refusal  NAME.kiln + NAME.expected.symbols whose lines are not symbol
              lines (the file is the exact stderr kiln -c must print, the
              ## error: idiom's pin for a refusal compiled with -c): kiln -c
              must exit nonzero, print EXACTLY that stderr and write no
              object - the way a refused construct speaks once, proved.

  run         NAME.kiln + NAME.expected: the driver links and the .bin runs.
              Link inputs live in the case dir beside NAME.kiln: every
              EXTRA *.kiln is compiled with kiln -c to <base>.o (the
              preflight ruling: the harness runs the -c step, the driver
              consumes its object), every *.s fixture is assembled with
              build/host/as to <base>.o (text fixtures, rebuilt every run,
              tiny.s's idiom), and the objects join the driver line in
              sorted-name order: kiln NAME.kiln <objs> -o bin. The .bin
              then runs under qemu-arm host_linux with -r root, argv taken
              from the app's ## args: header line (check_kiln.py's run
              idiom). NAME.expected holds the exact stdout followed by a
              final `exit N` line (check_link.py's run pin). Objects and
              the linked .bin stage under build/libs/NAME/ and run from
              root/tmp (the guest's /tmp), never into a case dir.

  error/link  NAME.kiln + errors/NAME.expected + the same link inputs: the
              link must FAIL LOUDLY. The pinned bytes - ld's exact combined
              output - are graded against TWO constructions: the driver
              (kiln NAME.kiln <objs> -o out; before Task 6 this silently
              DROPPED the objects and linked an app whose calls went into
              nothing) and check_link.py-style with a NO-FLAG app image -
              kiln -S beside no object input, as, then build/host/ld with
              the objects joined directly. Each must exit 1, print exactly
              the pinned bytes and leave NO output file (an older one is
              planted first, as check_link.py's expect_error does). The
              pinned message names the staged object path as ld echoes it,
              so error/link inputs stage under the stable build/libs/NAME/.

  check_libs.py --pc [NAME]      check every case (or only the named one) as
                                 described above. Exit 0 when all pass; a
                                 mismatch prints its unified diff or its
                                 want/got lines.
  check_libs.py --pc --bless-asm [NAME]
                                 rewrite NAME.expected.s (or every asm-diff
                                 or asm-with-archive case's) from today's
                                 compiler - the way the asm baselines move,
                                 mirroring check_ports.py.
                                 The -c, run and error/link kinds are never
                                 blessed: their expected files are written
                                 and reviewed by hand, and a bless run
                                 checks them as usual.

A directory whose shape this version does not know is a loud FAIL, never a
silent skip.

  --bless-asm without --pc, an unknown flag, or more than one NAME refuse.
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
NM = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'nm'), ROOT)
AS = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'as'), ROOT)
LD = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'ld'), ROOT)
HOST = os.path.join(ROOT, 'host_linux')          # qemu-arm's runner (check_kiln.py)
LIBS = os.path.join(ROOT, 'tests', 'libs')
WORK = os.path.join(ROOT, 'build', 'libs')       # the link kinds' stable staging
                                                 # dir: ld echoes the object
                                                 # paths it is given, so the
                                                 # pinned refusal message needs
                                                 # a path without the pid
ARGS_RE = re.compile(r'^##\s*args\s*:\s*(.*)$')  # the run kind's ## args: line


def case_names(names):
    """the cases the leg grades: every tests/libs/NAME/ directory holding a
    NAME.kiln, in sorted order; one optional name narrows the leg to that
    single case. An unknown name is LOUD, never a silent empty run. Extra
    *.kiln link inputs in a case dir (hello_lib's helper.kiln) do not make
    a case: only a NAME.kiln named after the directory does."""
    cases = sorted({os.path.basename(os.path.dirname(p))
                    for p in glob.glob(os.path.join(LIBS, '*', '*.kiln'))
                    if os.path.basename(p) ==
                    os.path.basename(os.path.dirname(p)) + '.kiln'})
    if not names:
        return cases
    if len(names) > 1:
        sys.exit('check_libs: name ONE case (or none for all), got %s'
                 % ' '.join(names))
    if names[0] not in cases:
        sys.exit('check_libs: no case %s (tests/libs/%s/%s.kiln is missing)'
                 % (names[0], names[0], names[0]))
    return names


def asm_diff(want, got):
    """the unified diff a failing case prints (check_ports --asm's shape):
    baselines are assembly text, decoded leniently so a stray byte still
    shows up in the diff instead of hiding it in an undecodable line"""
    return '\n       '.join(difflib.unified_diff(
        want.decode('utf-8', 'replace').split('\n'),
        got.decode('utf-8', 'replace').split('\n'),
        'expected', 'kiln -S', lineterm=''))


def asm_case(name, bless, tmp):
    """one asm-diff (or asm-with-archive) case: kiln -S the source; bless
    writes straight onto the expected path, the check compiles into the
    scratch dir and byte-compares, so --pc never touches a baseline byte. A
    case dir holding tiny.s is the asm-with-archive kind: the fixture is
    assembled with build/host/as into the scratch dir first and joins the
    kiln line, setting the archive flag under test. A kiln that fails to
    compile the source is a FAIL naming stderr - an expected file only ever
    stores assembly the compiler actually answered with."""
    src = os.path.relpath(os.path.join(LIBS, name, name + '.kiln'), ROOT)
    exp = os.path.join(LIBS, name, name + '.expected.s')
    out = exp if bless else os.path.join(tmp, name + '.s')
    cmd = [KILN, '-S', '-o', out, src]
    fix = os.path.join(LIBS, name, 'tiny.s')
    if os.path.exists(fix):               # asm-with-archive: a real fixture
        obj = os.path.join(tmp, 'tiny.o')  # object, built from text at test
        ra = subprocess.run(               # time (docstring: the reproducible
            [AS, '-o', obj, os.path.relpath(fix, ROOT)],
            capture_output=True, text=True, cwd=ROOT, timeout=60)
        if ra.returncode != 0:
            return 'as tiny.s exit %d: %s' % (
                ra.returncode, ra.stderr.strip())
        cmd.append(os.path.relpath(obj, ROOT))
    r = subprocess.run(
        cmd, capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r.returncode != 0:
        return 'kiln -S exit %d: %s' % (r.returncode, r.stderr.strip())
    if bless:
        return None
    if not os.path.exists(exp):
        return 'no %s (run --pc --bless-asm first)' % os.path.relpath(exp, ROOT)
    want = open(exp, 'rb').read()
    got = open(out, 'rb').read()
    if want != got:
        return 'assembly differs:\n       %s' % asm_diff(want, got)
    return None


def nm_symbols(obj):
    """the (T, U) symbol lines build/host/nm prints for an object, sorted:
    '<letter> <name>' per symbol; locals (the section symbols and the like)
    drop out - the case pins the GLOBAL face the linker sees"""
    r = subprocess.run([NM, obj], capture_output=True, text=True,
                       cwd=ROOT, timeout=60)
    if r.returncode != 0:
        return None, 'nm exit %d: %s' % (r.returncode, r.stderr.strip())
    syms = []
    for ln in r.stdout.splitlines():
        parts = ln.split()
        if len(parts) == 2 and parts[0] in ('T', 'U'):
            syms.append('%s %s' % (parts[0], parts[1]))
        elif len(parts) == 3 and parts[1] in ('T', 'U'):
            syms.append('%s %s' % (parts[1], parts[2]))
    return sorted(syms), None


def symbols_case(name, tmp):
    """one -c case: kiln -c -o the source into the scratch dir. An expected
    file that holds only symbol lines grades the nm face; one that holds any
    other text grades the refusal face: kiln -c must fail, print exactly
    those bytes on stderr and write no object."""
    src = os.path.relpath(os.path.join(LIBS, name, name + '.kiln'), ROOT)
    exp = os.path.join(LIBS, name, name + '.expected.symbols')
    if not os.path.exists(exp):
        return 'no %s' % os.path.relpath(exp, ROOT)
    want = open(exp, 'r').read().strip()
    want_lines = [ln for ln in want.split('\n') if ln]
    is_symbols = all(len(ln.split(' ')) == 2 and ln.split(' ')[0] in ('T', 'U')
                     for ln in want_lines)
    out = os.path.join(tmp, name + '.o')
    r = subprocess.run(
        [KILN, '-c', '-o', out, src],
        capture_output=True, text=True, cwd=ROOT, timeout=60)
    if not is_symbols:                          # the refusal face
        if r.returncode == 0:
            return 'kiln -c exit 0, expected the refusal %r' % want[:60]
        if os.path.exists(out):
            return 'the refusal still wrote %s.o' % name
        if r.stderr.strip() != want:
            return 'refusal differs:\n       want: %s\n       got:  %s' % (
                want.replace('\n', '\n             '), r.stderr.strip())
        return None
    if r.returncode != 0:
        return 'kiln -c exit %d: %s' % (r.returncode, r.stderr.strip())
    got, why = nm_symbols(out)
    if why:
        return why
    if got != sorted(want_lines):
        return 'symbols differ:\n       want: %s\n       got:  %s' % (
            sorted(want_lines), got)
    return None


# ------------------------------------------------------------------ the link kinds
def stage_objs(name, quiet=False):
    """the run/error-link case's link inputs, staged into build/libs/NAME/:
    every *.s in the case dir assembled with as, every EXTRA *.kiln (any
    name but NAME.kiln, the app) compiled with kiln -c - the preflight
    ruling: the HARNESS runs the -c step, the driver consumes the objects.
    Returns (ROOT-relative object paths in sorted-name order, None) or
    (None, why); a fresh dir, so a rerun never inherits a stale object"""
    wd = os.path.join(WORK, name)
    shutil.rmtree(wd, ignore_errors=True)
    os.makedirs(wd)
    d = os.path.join(LIBS, name)
    objs = []
    for f in sorted(glob.glob(os.path.join(d, '*.s')) +
                    glob.glob(os.path.join(d, '*.kiln')),
                    key=os.path.basename):
        base = os.path.basename(f)
        if base == name + '.kiln':
            continue                         # the app: the driver compiles it
        o = os.path.join(wd, os.path.splitext(base)[0] + '.o')
        cmd = ([AS, '-o', o] if f.endswith('.s') else [KILN, '-c', '-o', o])
        r = subprocess.run(cmd + [os.path.relpath(f, ROOT)],
                           capture_output=True, text=True, cwd=ROOT,
                           timeout=60)
        if r.returncode != 0:
            return None, '%s exit %d: %s' % (
                'kiln -c' if f.endswith('.kiln') else 'as',
                r.returncode,
                (r.stdout + r.stderr).strip())
        objs.append(os.path.relpath(o, ROOT))
    if not objs:
        return None, ('no link inputs in tests/libs/%s (an extra *.kiln or '
                      '*.s beside %s.kiln stages the library object)'
                      % (name, name))
    return objs, None


def case_args(name):
    """the run kind's argv: the ## args: line of the app source (check_kiln.py
    splits it on spaces); a case without one runs with no arguments"""
    src = os.path.join(LIBS, name, name + '.kiln')
    for line in open(src, 'r', encoding='utf-8').read().split('\n'):
        m = ARGS_RE.match(line)
        if m:
            return m.group(1).split()
    return []


def run_case(name, tmp):
    """one run case: stage the objects, let the DRIVER link app+objects into
    root/tmp/libs-<pid>/NAME.bin, run it under qemu-arm host_linux (guest
    path /tmp/libs-<pid>/NAME.bin, the root mapping check_kiln.py runs with),
    and compare stdout and the exit code with NAME.expected = the exact
    stdout followed by the final exit N line."""
    exp = os.path.join(LIBS, name, name + '.expected')
    if not os.path.exists(exp):
        return 'no %s' % os.path.relpath(exp, ROOT)
    data = open(exp, 'rb').read()
    lines = data.split(b'\n')
    if lines and lines[-1] == b'':
        lines.pop()
    m = re.match(rb'^exit (\d+)$', lines[-1] if lines else b'')
    if not m:
        return ('%s must end with an "exit N" line (check_link.py\'s run '
                'pin), got %r' % (os.path.relpath(exp, ROOT), data[-30:]))
    want_out = b'\n'.join(lines[:-1])
    if lines[:-1]:
        want_out += b'\n'
    want_code = int(m.group(1))
    objs, why = stage_objs(name)
    if why:
        return why
    src = os.path.relpath(os.path.join(LIBS, name, name + '.kiln'), ROOT)
    binp = os.path.join(tmp, name + '.bin')
    r = subprocess.run([KILN, '-o', binp, src] + objs,
                       capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r.returncode != 0:
        return 'kiln (driver link) exit %d: %s' % (
            r.returncode, (r.stdout + r.stderr).strip())
    guest = '/' + os.path.relpath(binp, os.path.join(ROOT, 'root'))
    rb = subprocess.run(['qemu-arm', HOST, '-r', os.path.join(ROOT, 'root'),
                         guest] + case_args(name),
                        capture_output=True, cwd=ROOT, timeout=30)
    if rb.stdout != want_out or rb.returncode != want_code:
        return ('run differs:\n       want: stdout %r exit %d\n       got:  '
                'stdout %r exit %d' % (want_out, want_code,
                                       rb.stdout, rb.returncode))
    return None


def error_link_case(name):
    """one error/link case: the pinned ld message, LOUD through two faces.
    Face 1 is the driver (kiln NAME.kiln <objs> -o out) - before Task 6 it
    silently DROPPED the objects, so the refusal it prints today names the
    wrong thing. Face 2 is check_link.py's direct ld over a NO-FLAG app
    image (kiln -S beside no object input, as, then ld with the objects
    joined). Each face: exit 1, combined output byte-exactly the pinned
    bytes, and the planted older output file gone."""
    exp = os.path.join(LIBS, name, 'errors', name + '.expected')
    if not os.path.exists(exp):
        return 'no %s' % os.path.relpath(exp, ROOT)
    want = open(exp, 'rb').read()
    objs, why = stage_objs(name)
    if why:
        return why
    src = os.path.relpath(os.path.join(LIBS, name, name + '.kiln'), ROOT)
    wd = os.path.join(WORK, name)
    # face 1: the driver links the app beside the objects and must refuse
    binp = os.path.join(wd, name + '.bin')
    open(binp, 'w').write('an older output\n')      # check_link.py's plant
    r = subprocess.run([KILN, '-o', binp, src] + objs,
                       capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r.returncode != 1:
        return ('driver link exit %d, want 1 (the silent drop built a '
                'bin instead of refusing?)' % r.returncode)
    if os.path.exists(binp):
        return 'the driver refusal still left %s' % os.path.relpath(binp, ROOT)
    got = (r.stdout + r.stderr).encode('utf-8', 'replace')
    if got != want:
        return ('driver refusal differs:\n       want: %r\n       got:  '
                '%r' % (want, got))
    # face 2: no-flag app image + the objects joined to ld directly
    s = os.path.join(wd, name + '.s')
    o = os.path.join(wd, name + '.o')
    r2 = subprocess.run([KILN, '-S', '-o', s, src],
                        capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r2.returncode != 0:
        return 'kiln -S (no object inputs) exit %d: %s' % (
            r2.returncode, (r2.stdout + r2.stderr).strip())
    r3 = subprocess.run([AS, '-o', o, s], capture_output=True, text=True,
                        cwd=ROOT, timeout=60)
    if r3.returncode != 0:
        return 'as %s: %s' % (os.path.relpath(s, ROOT),
                              (r3.stdout + r3.stderr).strip())
    raw = os.path.join(wd, name + '.raw.bin')
    open(raw, 'w').write('an older output\n')
    r4 = subprocess.run([LD, '-o', raw, os.path.relpath(o, ROOT)] + objs,
                        capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r4.returncode != 1:
        return 'ld exit %d, want 1' % r4.returncode
    if os.path.exists(raw):
        return 'the ld refusal still left %s' % os.path.relpath(raw, ROOT)
    got = (r4.stdout + r4.stderr).encode('utf-8', 'replace')
    if got != want:
        return ('ld refusal differs:\n       want: %r\n       got:  '
                '%r' % (want, got))
    return None


def main(bless, names):
    if not os.path.exists(KILN):
        sys.exit('check_libs: %s is not built (make)'
                 % os.path.relpath(KILN, ROOT))
    cases = case_names(names)
    tmp = os.path.join(ROOT, 'root', 'tmp', 'libs-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)   # root/tmp is scratch another checker
                                      # may have made (or not); a bless
                                      # writes straight onto the case dir,
                                      # the -c kinds always compile into
                                      # this one and never touch a baseline
    ok = 0
    fails = []
    try:
        for name in cases:
            exp_sym = os.path.join(LIBS, name, name + '.expected.symbols')
            exp_asm = os.path.join(LIBS, name, name + '.expected.s')
            exp_run = os.path.join(LIBS, name, name + '.expected')
            exp_err = os.path.join(LIBS, name, 'errors', name + '.expected')
            if os.path.exists(exp_sym):
                why = symbols_case(name, tmp)
            elif os.path.exists(exp_run):
                why = run_case(name, tmp)      # never blessed: hand-reviewed
            elif os.path.exists(exp_err):
                why = error_link_case(name)    # never blessed: hand-reviewed
            elif os.path.exists(exp_asm) or bless:
                why = asm_case(name, bless, tmp)
            else:
                why = ('unknown case shape (no %s.expected.s, '
                       '%s.expected.symbols, %s.expected or errors/%s.expected)'
                       % (name, name, name, name))
            if why:
                fails.append((name, why))
            else:
                ok += 1
                print('  ok   %s' % name)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
        if not bless:
            try:
                os.rmdir(os.path.dirname(tmp))
            except OSError:
                pass                      # root/tmp holds another scratch
    for name, why in fails:
        print('  FAIL %s\n       %s' % (name, why))
    if bless:
        print('blessed: %d case(s) -> tests/libs (%d refused)'
              % (ok, len(fails)))
    elif fails:
        print('FAIL: %d of %d case(s) differ from their expected files'
              % (len(fails), len(cases)))
    else:
        print('ok: %d case(s)' % ok)
    return 1 if fails else 0


if __name__ == '__main__':
    argv = sys.argv[1:]
    flags = [a for a in argv if a.startswith('--')]
    names = [a for a in argv if not a.startswith('--')]
    if set(flags) - {'--pc', '--bless-asm'}:
        sys.exit('check_libs: unknown flag %s (this version knows --pc and '
                 '--pc --bless-asm)' % ' '.join(set(flags) - {'--pc', '--bless-asm'}))
    if '--bless-asm' in flags and '--pc' not in flags:
        sys.exit('check_libs: --bless-asm only rides --pc (it rewrites the '
                 'expected .s files --pc compares against)')
    sys.exit(main('--bless-asm' in flags, names))
