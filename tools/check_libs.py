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

  run-archive  NAME.kiln + NAME.expected (the run kind's pin) plus a
              members_in and/or members_out file listing build/lib/libt2.a
              member names, one per line: the app links through the DRIVER
              against the REAL archive with -lt2 - resolved exactly the way
              a user's build resolves it (kiln's own library dir is
              build/lib/ of this tree). The archive is a dependency, never
              a silent skip: a missing libt2.a fails LOUD (run `make`),
              and a STALE one fails too - the kind recompiles every
              src/kiln/lib/*.kiln with kiln -c and byte-compares the fresh
              objects against the members extracted with ar x before
              linking anything. members_in names members whose CODE must
              appear in the linked image, members_out names members whose
              code must NOT: the .bin carries no symbol table, so the test
              is the member's WHOLE text as a byte pattern with a wildcard
              at each relocation site ld rewrites - a pulled member matches
              it contiguously, and no boilerplate the app happens to share
              (a prologue, an inlined builtin) can fake one. A
              case dir may also hold
              inline.kiln - the inline twin: a second app carrying the
              library's helpers verbatim as private fns, compiled with NO
              library input and run with the same ## args; BOTH runs are
              graded against the one NAME.expected, which is the spec's
              contract pinned: linked == inline, byte for byte.

  check_libs.py --pc [NAME]      check every case (or only the named one) as
                                 described above. Exit 0 when all pass; a
                                 mismatch prints its unified diff or its
                                 want/got lines.
  check_libs.py --pc --bless-asm [NAME]
                                 rewrite NAME.expected.s (or every asm-diff
                                 or asm-with-archive case's) from today's
                                 compiler - the way the asm baselines move,
                                 mirroring check_ports.py.
                                 The -c, run, run-archive and error/link
                                 kinds are never blessed: their expected
                                 files are written and reviewed by hand, and
                                 a bless run checks them as usual.

Two directory shapes refuse before any grading, so a case kind is never
picked by silent precedence: a tests/libs/ subdir without its NAME.kiln app
source (a discovered dir is never silently skipped), and a case dir carrying
BOTH NAME.expected (a run kind) and errors/NAME.expected (the error/link
kind) - keep exactly one. A directory whose shape this version does not know
is a loud FAIL, never a silent skip.

  On top of the cases every --pc run grades ONE direct leg (phase 22, spec
  law 8; parked by phase 21's final review, it rides the members gate):
  -O under -c is pinned to be the SAME transformation the linked -O face
  gets. kiln -c and kiln -S refuse each other, so the pin is byte-level:
  build/lib/libt2o.a must exist and be fresh (members == today's
  kiln -c -O of src/kiln/lib, the run-archive kind's staleness law for the
  -O archive); the twin app then links `kiln -O ... -lt2o` and runs against
  the UNMOVED twin.expected, and in that image each members_in file's
  kiln -c -O text must appear as its full relocation-wildcarded pattern
  (the link copies the -c -O output verbatim) while its plain kiln -c
  pattern must be ABSENT where the two differ (a -O that silently no-oped
  under -c, or a link that took the plain archive, fails here). The leg
  is never blessed.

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
AR = os.path.relpath(os.path.join(ROOT, 'build', 'host', 'ar'), ROOT)
HOST = os.path.join(ROOT, 'host_linux')          # qemu-arm's runner (check_kiln.py)
LIBS = os.path.join(ROOT, 'tests', 'libs')
LIBT2 = os.path.join(ROOT, 'build', 'lib', 'libt2.a')   # the run-archive
LIBT2O = os.path.join(ROOT, 'build', 'lib', 'libt2o.a')  # the -O archive the
                                               # direct -c -O leg links
LIBSRC = os.path.join(ROOT, 'src', 'kiln', 'lib')       # kind's dependency
WORK = os.path.join(ROOT, 'build', 'libs')       # the link kinds' stable staging
                                                 # dir: ld echoes the object
                                                 # paths it is given, so the
                                                 # pinned refusal message needs
                                                 # a path without the pid
ARGS_RE = re.compile(r'^##\s*args\s*:\s*(.*)$')  # the run kind's ## args: line


def case_names(names):
    """the cases the leg grades: every tests/libs/NAME/ directory, in sorted
    order; each must hold a NAME.kiln named after the directory, and one
    without it is a LOUD FAIL, never a silent skip. Extra *.kiln link inputs
    in a case dir (hello_lib's helper.kiln) do not make a case: only a
    NAME.kiln named after the directory does. One optional name narrows the
    leg to that single case. An unknown name is LOUD, never a silent empty
    run."""
    cases = []
    for d in sorted(glob.glob(os.path.join(LIBS, '*'))):
        if not os.path.isdir(d):
            continue
        name = os.path.basename(d)
        if not os.path.exists(os.path.join(d, name + '.kiln')):
            sys.exit('check_libs: tests/libs/%s holds no %s.kiln - a '
                     'discovered case dir without its app source fails '
                     'loudly, never a silent skip' % (name, name))
        cases.append(name)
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


def run_pin(name):
    """NAME.expected split into (stdout bytes, exit code) the way the run
    and run-archive kinds pin it: the exact stdout followed by a final
    `exit N` line (check_link.py's run pin); (None, why) when the file is
    missing or malformed."""
    exp = os.path.join(LIBS, name, name + '.expected')
    if not os.path.exists(exp):
        return None, 'no %s' % os.path.relpath(exp, ROOT)
    data = open(exp, 'rb').read()
    lines = data.split(b'\n')
    if lines and lines[-1] == b'':
        lines.pop()
    m = re.match(rb'^exit (\d+)$', lines[-1] if lines else b'')
    if not m:
        return None, ('%s must end with an "exit N" line (check_link.py\'s '
                      'run pin), got %r' % (os.path.relpath(exp, ROOT),
                                            data[-30:]))
    want_out = b'\n'.join(lines[:-1])
    if lines[:-1]:
        want_out += b'\n'
    return (want_out, int(m.group(1))), None


def run_bin(name, binp):
    """run a staged .bin under qemu-arm host_linux with the case's ## args
    (the guest path through root/tmp, check_kiln.py's mapping): the run
    kind's runner, shared with run-archive."""
    guest = '/' + os.path.relpath(binp, os.path.join(ROOT, 'root'))
    rb = subprocess.run(['qemu-arm', HOST, '-r', os.path.join(ROOT, 'root'),
                         guest] + case_args(name),
                        capture_output=True, cwd=ROOT, timeout=30)
    return rb.stdout, rb.returncode


def run_case(name, tmp):
    """one run case: stage the objects, let the DRIVER link app+objects into
    root/tmp/libs-<pid>/NAME.bin, run it under qemu-arm host_linux (guest
    path /tmp/libs-<pid>/NAME.bin, the root mapping check_kiln.py runs with),
    and compare stdout and the exit code with NAME.expected = the exact
    stdout followed by the final exit N line."""
    pin, why = run_pin(name)
    if why:
        return why
    want_out, want_code = pin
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
    out, code = run_bin(name, binp)
    if out != want_out or code != want_code:
        return ('run differs:\n       want: stdout %r exit %d\n       got:  '
                'stdout %r exit %d' % (want_out, want_code,
                                       out, code))
    return None


def member_pattern(obj):
    """a regex for a member object's whole text as ld copies it into the
    image: verbatim between relocation sites, each text relocation's
    4-byte word replaced by a wildcard (ld rewrites exactly those, and the
    image is small enough for direct bl - no veneers shift anything). A
    member ld pulled matches the FULL pattern, so no boilerplate shared
    with the app - a function prologue, an inlined builtin sequence - can
    fake a member's presence, and a member ld did not pull cannot hide:
    this is the honest byte-level presence/absence test for a .bin that
    carries no symbol table."""
    import re
    from check_asm import parse_t2obj
    text, data, syms, rels = parse_t2obj(obj)
    if not text:
        return None
    wins = sorted((off, off + 4) for sect, off, sym, typ, addend in rels
                  if sect == 1)
    merged = []
    for lo, hi in wins:
        if merged and lo <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], hi)
        else:
            merged.append([lo, hi])
    parts, pos = [], 0
    for lo, hi in merged:
        parts.append(re.escape(text[pos:lo]))
        parts.append(b'.' * (hi - lo))
        pos = hi
    parts.append(re.escape(text[pos:]))
    return re.compile(b''.join(parts), re.DOTALL)


def archive_fresh(wd):
    """build/lib/libt2.a as a real dependency: it must EXIST (a missing
    archive is a loud FAIL naming make - the case never silently skips),
    its members, extracted with ar x into wd, must be exactly what today's
    kiln -c builds from src/kiln/lib/*.kiln, byte for byte (a stale archive
    fails the same way: the contract test must grade the artifact the
    migration will link, not its ancestor). Returns ({member: path}, None)
    or (None, why)."""
    if not os.path.exists(LIBT2):
        return None, ('%s is missing - run `make` (the run-archive kind '
                      'links this artifact; it does not build it behind '
                      'the Makefile\'s back)' % os.path.relpath(LIBT2, ROOT))
    if not os.path.exists(os.path.join(ROOT, 'build', 'host', 'ar')):
        return None, '%s is not built (make)' % AR
    os.makedirs(wd, exist_ok=True)
    # cwd is the extraction dir (ar x writes into its cwd), so the tool and
    # the archive go in as absolute paths - the AR constant is ROOT-relative
    r = subprocess.run([os.path.join(ROOT, 'build', 'host', 'ar'), 'x',
                        LIBT2],
                       capture_output=True, text=True, cwd=wd, timeout=60)
    if r.returncode != 0:
        return None, 'ar x %s exit %d: %s' % (
            os.path.relpath(LIBT2, ROOT), r.returncode,
            (r.stdout + r.stderr).strip())
    members = {os.path.basename(p): p
               for p in glob.glob(os.path.join(wd, '*.o'))}
    fresh = os.path.join(wd, 'fresh')
    os.makedirs(fresh, exist_ok=True)
    want = {}
    for f in sorted(glob.glob(os.path.join(LIBSRC, '*.kiln'))):
        base = os.path.splitext(os.path.basename(f))[0] + '.o'
        o = os.path.join(fresh, base)
        rc = subprocess.run([KILN, '-c', '-o', o, os.path.relpath(f, ROOT)],
                            capture_output=True, text=True, cwd=ROOT,
                            timeout=60)
        if rc.returncode != 0:
            return None, 'kiln -c %s exit %d: %s' % (
                os.path.relpath(f, ROOT), rc.returncode,
                (rc.stdout + rc.stderr).strip())
        want[base] = o
    if set(want) != set(members):
        return None, ('libt2.a holds members %s but src/kiln/lib builds %s '
                      '- run `make`' % (sorted(members), sorted(want)))
    for base in sorted(want):
        if (open(want[base], 'rb').read() !=
                open(members[base], 'rb').read()):
            return None, ('libt2.a(%s) is not what today\'s kiln -c builds '
                          'from src/kiln/lib - a stale archive, run `make`'
                          % base)
    return members, None


def run_archive_case(name, tmp):
    """one run-archive case (the docstring's contract face): the app links
    through the driver against the REAL build/lib/libt2.a with -lt2, after
    the archive is proved present and fresh; members_in/members_out pin the
    pulled and NOT-pulled members by byte-searching the linked image for
    their full relocation-wildcarded text patterns; an inline.kiln twin,
    compiled with no library at all, and the archive app are BOTH graded
    against the one NAME.expected - which is what makes linked == inline a
    pinned fact."""
    pin, why = run_pin(name)
    if why:
        return why
    want_out, want_code = pin
    wd = os.path.join(WORK, name)       # stable staging, like the other
    shutil.rmtree(wd, ignore_errors=True)   # link kinds (ar x needs a fresh
    os.makedirs(wd)                      # dir: it extracts into its cwd)
    members, why = archive_fresh(os.path.join(wd, 'members'))
    if why:
        return why
    src = os.path.relpath(os.path.join(LIBS, name, name + '.kiln'), ROOT)
    binp = os.path.join(tmp, name + '.bin')
    r = subprocess.run([KILN, '-o', binp, src, '-lt2'],
                       capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r.returncode != 0:
        return 'kiln (driver -lt2 link) exit %d: %s' % (
            r.returncode, (r.stdout + r.stderr).strip())
    out, code = run_bin(name, binp)
    if out != want_out or code != want_code:
        return ('archive run differs:\n       want: stdout %r exit %d\n'
                '       got:  stdout %r exit %d'
                % (want_out, want_code, out, code))
    image = open(binp, 'rb').read()
    for f, listed in ((os.path.join(LIBS, name, 'members_in'), True),
                      (os.path.join(LIBS, name, 'members_out'), False)):
        if not os.path.exists(f):
            continue
        kind = 'members_in' if listed else 'members_out'
        for m in [ln.strip() for ln in open(f) if ln.strip()]:
            if m not in members:
                return ('%s lists %s, which is not a member of libt2.a '
                        '(%s)' % (kind, m, ', '.join(sorted(members))))
            pat = member_pattern(members[m])
            if pat is None:
                return 'member %s has an empty text section' % m
            pulled = pat.search(image) is not None
            if listed and not pulled:
                return ('member %s is in members_in but its text does not '
                        'appear in the linked image (ld did not pull a '
                        'member the app names?)' % m)
            if not listed and pulled:
                return ('member %s is in members_out but its text appears '
                        'in the linked image (ld pulled an unused member, '
                        'all-or-nothing dead weight)' % m)
    tw = os.path.join(LIBS, name, 'inline.kiln')
    if os.path.exists(tw):              # the inline twin: same pin, no lib
        binp2 = os.path.join(tmp, name + '-inline.bin')
        r2 = subprocess.run([KILN, '-o', binp2, os.path.relpath(tw, ROOT)],
                            capture_output=True, text=True, cwd=ROOT,
                            timeout=60)
        if r2.returncode != 0:
            return 'kiln (inline twin) exit %d: %s' % (
                r2.returncode, (r2.stdout + r2.stderr).strip())
        out2, code2 = run_bin(name, binp2)
        if out2 != want_out or code2 != want_code:
            return ('inline twin differs from the archive app\'s pin:\n'
                    '       pin:  stdout %r exit %d\n'
                    '       twin: stdout %r exit %d (linked == inline is '
                    'the contract)' % (want_out, want_code, out2, code2))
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


# ------------------------------------------------------------------ the direct -c -O leg
def direct_cO_leg(tmp):
    """the parked direct -c -O leg (the docstring's law-8 face): -O under -c
    is the same transformation the linked -O face carries. Grades the REAL
    build/lib/libt2o.a (present + fresh like archive_fresh grades libt2.a),
    links the twin contract app against it with kiln -O -lt2o, runs it
    against the UNMOVED twin.expected, and byte-searches the image: every
    members_in file's fresh kiln -c -O text must be PRESENT (relocation
    sites wildcarded, the run-archive kind's pattern) and its fresh plain
    kiln -c text ABSENT wherever the two objects differ - so a stale archive,
    a link that quietly took libt2.a, and an -O that no-ops under -c while
    the linked face still optimizes each fail loudly. (A wholesale -O death
    that leaves both faces equal keeps this law's equality true by
    construction - that failure belongs to the opt-asm byte ledgers, not
    here; the shipped negative test exercises the freshness check.)
    Returns None or a why-string."""
    if not os.path.exists(LIBT2O):
        return ('%s is missing - run `make` (the direct -c -O leg links this '
                'artifact; it does not build it behind the Makefile\'s back)'
                % os.path.relpath(LIBT2O, ROOT))
    if not os.path.exists(os.path.join(ROOT, 'build', 'host', 'ar')):
        return '%s is not built (make)' % AR
    wd = os.path.join(WORK, 'direct-cO')
    shutil.rmtree(wd, ignore_errors=True)
    os.makedirs(wd)
    r = subprocess.run([os.path.join(ROOT, 'build', 'host', 'ar'), 'x',
                        LIBT2O],
                       capture_output=True, text=True, cwd=wd, timeout=60)
    if r.returncode != 0:
        return 'ar x %s exit %d: %s' % (
            os.path.relpath(LIBT2O, ROOT), r.returncode,
            (r.stdout + r.stderr).strip())
    shipped = {os.path.basename(p): p
               for p in glob.glob(os.path.join(wd, '*.o'))}
    fresh = {}                      # {'opt': {base: path}, 'plain': {...}}
    for tag, flags in (('opt', ['-c', '-O']), ('plain', ['-c'])):
        dd = os.path.join(wd, tag)
        os.makedirs(dd)
        fresh[tag] = {}
        for f in sorted(glob.glob(os.path.join(LIBSRC, '*.kiln'))):
            base = os.path.splitext(os.path.basename(f))[0] + '.o'
            o = os.path.join(dd, base)
            rc = subprocess.run([KILN] + flags + ['-o', o,
                                                  os.path.relpath(f, ROOT)],
                                capture_output=True, text=True, cwd=ROOT,
                                timeout=60)
            if rc.returncode != 0:
                return 'kiln %s %s exit %d: %s' % (
                    ' '.join(flags), os.path.relpath(f, ROOT), rc.returncode,
                    (rc.stdout + rc.stderr).strip())
            fresh[tag][base] = o
    if set(shipped) != set(fresh['opt']):
        return ('libt2o.a holds members %s but src/kiln/lib built with '
                '-c -O gives %s - run `make`'
                % (sorted(shipped), sorted(fresh['opt'])))
    for base in sorted(fresh['opt']):
        if (open(shipped[base], 'rb').read() !=
                open(fresh['opt'][base], 'rb').read()):
            return ('libt2o.a(%s) is not what today\'s kiln -c -O builds '
                    'from src/kiln/lib - a stale archive, run `make`' % base)
    pin, why = run_pin('twin')      # the contract app: all members in
    if why:                         # members_in, the -O run face reuses its
        return why                  # pin unchanged (WHAT may not move)
    want_out, want_code = pin
    src = os.path.relpath(os.path.join(LIBS, 'twin', 'twin.kiln'), ROOT)
    binp = os.path.join(tmp, 'twin-direct-cO.bin')
    r = subprocess.run([KILN, '-O', '-o', binp, src, '-lt2o'],
                       capture_output=True, text=True, cwd=ROOT, timeout=60)
    if r.returncode != 0:
        return 'kiln -O (driver -lt2o link) exit %d: %s' % (
            r.returncode, (r.stdout + r.stderr).strip())
    out, code = run_bin('twin', binp)
    if out != want_out or code != want_code:
        return ('direct -c -O run differs from the plain -lt2 pin:\n'
                '       pin:  stdout %r exit %d\n       got:  stdout %r '
                'exit %d (the -O archive may change HOW, never WHAT)'
                % (want_out, want_code, out, code))
    image = open(binp, 'rb').read()
    for m in [ln.strip() for ln in
              open(os.path.join(LIBS, 'twin', 'members_in')) if ln.strip()]:
        if m not in shipped:
            return ('twin/members_in lists %s, which is not a member of '
                    'libt2o.a (%s)' % (m, ', '.join(sorted(shipped))))
        pat_o = member_pattern(fresh['opt'][m])
        if pat_o is None:
            return 'member %s has an empty text section' % m
        if pat_o.search(image) is None:
            return ('member %s: the fresh kiln -c -O text does not appear in '
                    'the linked -O image (-c -O is not the transformation '
                    'the linked face carries?)' % m)
        if (open(fresh['opt'][m], 'rb').read() ==
                open(fresh['plain'][m], 'rb').read()):
            continue            # -O left this member alone: nothing absent
        pat_p = member_pattern(fresh['plain'][m])
        if pat_p is None:
            return ('member %s: the fresh plain object has no loadable text '
                    'section to compare against' % m)
        if pat_p.pattern == pat_o.pattern:
            return ('member %s: -c -O changed the object but its text '
                    'pattern equals plain\'s (every change sits on a '
                    'relocation site?)' % m)
        if pat_p.search(image) is not None:
            return ('member %s: the plain kiln -c text still appears in the '
                    'linked -O image (-O no-oped under -c, or the link took '
                    'the plain archive?)' % m)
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
    direct_why = None
    try:
        for name in cases:
            exp_sym = os.path.join(LIBS, name, name + '.expected.symbols')
            exp_asm = os.path.join(LIBS, name, name + '.expected.s')
            exp_run = os.path.join(LIBS, name, name + '.expected')
            exp_err = os.path.join(LIBS, name, 'errors', name + '.expected')
            mem_in = os.path.join(LIBS, name, 'members_in')
            mem_out = os.path.join(LIBS, name, 'members_out')
            if os.path.exists(exp_run) and os.path.exists(exp_err):
                why = ('tests/libs/%s holds both %s.expected (a run kind) '
                       'and errors/%s.expected (error/link) - the kind must '
                       'not be graded by silent precedence; keep exactly one'
                       % (name, name, name))
            elif os.path.exists(exp_sym):
                why = symbols_case(name, tmp)
            elif os.path.exists(exp_run) and (os.path.exists(mem_in) or
                                              os.path.exists(mem_out)):
                why = run_archive_case(name, tmp)   # never blessed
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
        # the direct -c -O leg rides every run (it pins an artifact and a
        # law, not a case dir, so --bless-asm never writes it and a NAME
        # filter still runs it)
        direct_why = direct_cO_leg(tmp)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
        if not bless:
            try:
                os.rmdir(os.path.dirname(tmp))
            except OSError:
                pass                      # root/tmp holds another scratch
    for name, why in fails:
        print('  FAIL %s\n       %s' % (name, why))
    if direct_why:
        print('  FAIL direct-cO\n       %s' % direct_why)
    else:
        print('  ok   direct-cO')
    if bless:
        print('blessed: %d case(s) -> tests/libs (%d refused)'
              % (ok, len(fails)))
    elif fails:
        print('FAIL: %d of %d case(s) differ from their expected files%s'
              % (len(fails), len(cases),
                 ', and the direct -c -O leg failed' if direct_why else ''))
    elif direct_why:
        print('FAIL: the direct -c -O leg failed (law 8: -O under -c vs the '
              'linked -O face)')
    else:
        print('ok: %d case(s)' % ok)
    return 1 if (fails or direct_why) else 0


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
