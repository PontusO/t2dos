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

  check_libs.py --pc [NAME]      check every case (or only the named one) as
                                 described above. Exit 0 when all pass; a
                                 mismatch prints its unified diff or its
                                 want/got lines.
  check_libs.py --pc --bless-asm [NAME]
                                 rewrite NAME.expected.s (or every asm-diff
                                 or asm-with-archive case's) from today's
                                 compiler - the way the asm baselines move,
                                 mirroring check_ports.py.
                                 The -c kinds are never blessed: their
                                 expected files are written and reviewed by
                                 hand, and a bless run checks them as usual.

Later phases grow this harness with the run and link case kinds (the
end-to-end proofs against built objects and archives); a directory whose
shape this version does not know is a loud FAIL, never a silent skip.

  --bless-asm without --pc, an unknown flag, or more than one NAME refuse.
"""
import difflib
import glob
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KILN = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'kiln'), ROOT)
NM = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'nm'), ROOT)
AS = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'as'), ROOT)
LIBS = os.path.join(ROOT, 'tests', 'libs')


def case_names(names):
    """the cases the leg grades: every tests/libs/NAME/ directory holding a
    NAME.kiln, in sorted order; one optional name narrows the leg to that
    single case. An unknown name is LOUD, never a silent empty run."""
    cases = sorted(os.path.basename(os.path.dirname(p))
                   for p in glob.glob(os.path.join(LIBS, '*', '*.kiln')))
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
            if os.path.exists(exp_sym):
                why = symbols_case(name, tmp)
            elif os.path.exists(exp_asm) or bless:
                why = asm_case(name, bless, tmp)
            else:
                why = ('unknown case shape (no %s.expected.s and no '
                       '%s.expected.symbols)' % (name, name))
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
