#!/usr/bin/env python3
"""Check kiln's library-linkage faces (phase 20) against the cases in tests/libs/.

A case is a directory tests/libs/NAME/. This first version knows one case kind:

  asm-diff    NAME.kiln + NAME.expected.s: compile the source with
              build/host/kiln -S into a scratch file and byte-compare it with
              NAME.expected.s. No link, no run - the case pins the emitted
              assembly (the shape an external symbol reference takes, the
              absence of a stub), which check_kiln.py cannot host: it
              compiles AND RUNS every non-## error case, and a program that
              CALLS an extern has an undefined symbol and cannot link or run.

  check_libs.py --pc [NAME]      check every case (or only the named one) as
                                 described above. Exit 0 when all pass; a
                                 mismatch prints its unified diff.
  check_libs.py --pc --bless-asm [NAME]
                                 rewrite NAME.expected.s (or every case's)
                                 from today's compiler - the way the asm
                                 baselines move, mirroring check_ports.py.

Later phases grow this harness with the run and error/link case kinds (the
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
    """one asm-diff case: kiln -S the source; bless writes straight onto the
    expected path, the check compiles into the scratch dir and byte-compares,
    so --pc never touches a baseline byte. A kiln that fails to compile the
    source is a FAIL naming stderr - an expected file only ever stores
    assembly the compiler actually answered with."""
    src = os.path.relpath(os.path.join(LIBS, name, name + '.kiln'), ROOT)
    exp = os.path.join(LIBS, name, name + '.expected.s')
    out = exp if bless else os.path.join(tmp, name + '.s')
    r = subprocess.run(
        [KILN, '-S', '-o', out, src],
        capture_output=True, text=True, cwd=ROOT, timeout=60)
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


def main(bless, names):
    if not os.path.exists(KILN):
        sys.exit('check_libs: %s is not built (make)'
                 % os.path.relpath(KILN, ROOT))
    cases = case_names(names)
    tmp = None
    if not bless:                         # a bless writes straight onto the
      tmp = os.path.join(ROOT, 'root', 'tmp', 'libs-%d' % os.getpid())   # case
      os.makedirs(tmp, exist_ok=True)     # dir; root/tmp is scratch another
                                          # checker may have made (or not)
    ok = 0
    fails = []
    try:
        for name in cases:
            why = asm_case(name, bless, tmp)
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
        print('FAIL: %d of %d case(s) differ from their expected .s'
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
