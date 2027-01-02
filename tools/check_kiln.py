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
  ## flags: FLAGS    extra kiln flags for this case (for example `-O`), before -o.
                     Default: no extra flags.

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
  check_kiln.py --asan [case ...] the crash fixtures under AddressSanitizer
                       (phase 28 law 5's regression leg): build build/kiln-asan
                       (the Makefile's build/host/kiln sources with
                       -g -fsanitize=address on top) and compile the named
                       sources (default: err_longname, err_longmove,
                       constintmin, err_bignum, err_strlong, err_fnlabel)
                       with it. Any 'AddressSanitizer' or 'runtime error' text
                       in the output, or a broken ## exit pin, fails. Leak
                       detection stays off: kiln allocates on arenas and never
                       frees them, so this leg is the overflow check, not a
                       leak check. The default (--pc) flow is untouched.
  check_kiln.py --bump27 [case ...] the phase-27 rule-19 ("bump") fixtures: every
                       tests/kiln/bump27/NAME.kiln pairs with NAME.expect, whose
                       first line is FIRE, REFUSE or RUN and whose rest are
                       literal lines that must appear, in order, in the
                       `kiln -O -S` output. A FIRE or RUN face must carry a
                       `KOPTFIRE 19` stamp line; a REFUSE face must carry none,
                       and every fixture's plain and -Os faces must be stamp
                       free (law 4). A RUN fixture is a law 2 trap-equivalence
                       case: it also ships NAME.run (first line `exit N`, the
                       rest the literal stdout), the program is built plain and
                       with -O and both images run under qemu, and both faces
                       must answer the pinned exit and the pinned stdout bytes
                       byte for byte (the trap fires on the same access, at the
                       same index, on both faces).
                       Named cases (bare names or paths) run a subset. -v
                       prints the compile commands and each fixture's pin tally.
  check_kiln.py --opt-asm         the phase-21 -O legs, both flag axes since
                       phase 23 (no goldens written): every optimized
                       compile runs on BOTH faces - `kiln -O -S` (the speed
                       face) and `kiln -Os -S` (the size face) - and each face
                       must answer the SAME bytes the leg names. While a
                       source's faces agree, one golden pins both; once a
                       speed-set rule (reattr) fires there they split, and
                       NAME.s pins -O while the optional sibling NAME.os.s
                       pins -Os (--bless-optasm writes and removes it with
                       the faces).
                       (1) the app corpus - every src/kiln/apps/*.kiln is compiled
                       with `kiln -O -S` and `kiln -Os -S` and each face is
                       compared, byte for byte, against the blessed -O golden
                       tests/ports/optasm/NAME.s (its NAME.os.s sibling, when
                       the faces split, pins the -Os bytes); a missing golden
                       fails with a hint to run --bless-optasm. Per app it
                       also prints the
                       .s size delta (plain bytes - -O bytes) and a TOTAL line:
                       the size ledger for the phase-21 report.
                       (2) the case goldens - every tests/kiln case that has a
                       golden is compiled with `kiln -O -S` and `kiln -Os -S`:
                       each face's bytes must equal the plain golden
                       tests/kiln/golden/NAME.s (rules correctly refuse the
                       case) or the blessed -O golden
                       tests/kiln/golden-opt/NAME.s (rules legitimately fired).
                       (3) the opt cases - every tests/kiln/optcases/*.kiln is
                       compiled plain, with -O and with -Os, and its header
                       `## opt:` names the contract: `plain` pins that both
                       optimized faces answer the plain bytes (a no-fire or
                       poison pin: rules must refuse it), `bless` compares each
                       face against tests/kiln/golden-opt/NAME.s like a golden,
                       and `bless-plain` also requires NAME.plain.s to equal the
                       plain bytes. Every opt case's plain .s is also checked to still
                       carry the line shapes its header names: a case whose source
                       stopped exercising its shape pins nothing, so that fails.
                       A case with an explicit ## exit or ## expect also builds
                       and runs plain, -O and -Os under qemu, checking the same
                       exit and, when pinned, stdout bytes on every face. (4) the phase 23
                       channel fixtures - no emitted .s on any
                       face may carry a single @ byte (the @prom side channel
                       must die in optk), every opt case also builds its full
                       -O and -Os image so the assembler itself grades the
                       assembled input, and with KOPT_TRACE=1 `kiln -O` prints
                       `prom <name> off=<n> <p|l> esc=<0|1>` lines per function
                       to STDERR only (both esc faces present on promchan.kiln;
                       -Os and an env-less -O stay silent).
                       Exit status 0 when every leg passed.
  check_kiln.py --bless-optasm    write the -O goldens: every app's `kiln -O -S` to
                       tests/ports/optasm/NAME.s, every goldened case's and every
                       `## opt: bless` or `bless-plain` opt case's to
                       tests/kiln/golden-opt/NAME.s. `bless-plain` also writes
                       NAME.plain.s from `kiln -S`.
                       Where an app's or opt case's -Os bytes differ from its -O
                       ones the -Os face gets the NAME.os.s sibling pin (and a
                       sibling whose faces have agreed again is removed).
                       Bless only after attributing the -O bytes (a firing for
                       every delta), and re-run --opt-asm after it.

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
GOLDEN_OPT = os.path.join(CASES, 'golden-opt')        # blessed `kiln -O -S` bytes
OPTASM = os.path.join(ROOT, 'tests', 'ports', 'optasm')   # the same, for the apps
WORK = os.path.join(ROOT, 'root', 'tmp', 'kilntest')   # build output; the program's /tmp
RUNTMP = '/tmp/kilntest'
HDR = re.compile(r'^##\s*(expect|exit|error|once|never|args|mkdir|flags)\s*:\s*(.*)$')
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
        self.expect_set = False           # an explicit ## expect runtime pin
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
        self.flags = []                     # ## flags: extra kiln flags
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
                self.expect_set = True
            elif key == 'exit':
                self.exit = int(val.strip(), 0)
                self.exit_set = True
            elif key == 'args':
                self.args = val.split()
            elif key == 'mkdir':
                self.mkdir = val.strip()
            elif key == 'flags':
                self.flags = val.split()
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
def extern_libs(path):
    """['-lt2'] when the case source declares `extern fn` names: a library
    call keeps its bl unresolved in the TU (promote's unresolved-callee law
    pins on exactly that) and libt2.a supplies the definition at link time.
    Text legs (-S) never see it: nothing links, nothing changes in the .s."""
    try:
        with open(os.path.join(ROOT, path) if not os.path.isabs(path)
                  else path, 'r') as f:
            return ['-lt2'] if 'extern fn' in f.read() else []
    except OSError:
        return []


def compile_case(case, out, asm=False):
    """kiln [-S] -o out SRC; the CompletedProcess (kiln writes its errors to stderr)"""
    cmd = [KILN] + case.flags + (['-S'] if asm else []) + ([] if asm else extern_libs(case.rel)) \
        + ['-o', out, case.rel]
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
# a function's return pop: {r7, pc}, or the list promote grew ({r4, r7, pc})
EPI_POP = re.compile(r'^\tpop\t\{(r\d+, )*r7(, r\d+)*, pc\}$')
KL_BR = re.compile(r'^\tb\w*?(?:\.w)?\t(kL\d+)$')   # phase 33: the -O faces spell branches without .w


def opt_shape_problems(name, text, leg='plain'):
    """the opt case's promised shapes (its header names them): identity is the
    contract, these keep the pins non-vacuous for Task 3. Returns problem lines,
    empty when every shape the case promises is present in the .s. leg 'plain'
    pins OPT_SHAPES (shapes the rules must NOT destroy) against the kiln -S
    bytes; leg 'opt' pins FOLD_SHAPES (the folds' answer shapes) against the
    kiln -O -S bytes."""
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
        if EPI_POP.match(lines[i]):          # promote may grow the list
            if KL_DEF.match(nxt):
                have.add('a trap tail after a pop {r7, pc}')
            if lines[i] == '\tpop\t{r7, pc}' and nxt.startswith('\t.global\t'):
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
    LDST = ('\tldr', '\tstr', '\tldrb', '\tstrb', '\tldrh', '\tstrh')
    if any(any(l.startswith(m) for m in LDST) and '[r9, #' in l for l in lines):
        have.add('an [r9, #N] direct pool access')
    if any(any(l.startswith(m) for m in LDST) and '[r7, #' in l for l in lines):
        have.add('an [r7, #off] direct frame access')
    if '\tmov\tr1, r0' in lines:
        have.add('a push-fold mov r1, r0')
    for i in range(len(lines) - 1):
        if lines[i] == '\tpop\t{r1}' and lines[i + 1] == '\tstr\tr0, [r1]':
            have.add('a store park kept: pop {r1} straight into str r0, [r1]')
        if (lines[i].startswith('\tbl\t')
                and re.match(r'^\tstr\tr[0-9]+, \[r7, #(-)?[0-9]+\]$', lines[i + 1])):
            have.add('a reattribution fold: a frame store right after a call')
    if any(lines[i] == '\tmov\tr1, r0'
           and '\tstr\tr0, [r1]' in lines[i + 1:i + 5]
           for i in range(len(lines) - 1)):
        have.add('a handoff kept: mov r1, r0 ahead of a store through [r1]')
    if any(l.startswith('\tite\t') for l in lines):
        have.add('a surviving ite line')
    if any(l.startswith(('\tblt.w\t', '\tblt\t')) for l in lines):   # (-O: no .w since phase 33)
        have.add('a folded blt.w branch')
    if any(l.startswith(('\tbgt.w\t', '\tbgt\t')) for l in lines):   # (-O: no .w since phase 33)
        have.add('a folded bgt.w branch')
    if any(l.startswith(('\tbge.w\t', '\tbge\t')) for l in lines):   # (-O: no .w since phase 33)
        have.add('a folded bge.w branch')
    if any(l.startswith(('\tble.w\t', '\tble\t')) for l in lines):   # (-O: no .w since phase 33)
        have.add('a folded ble.w branch')
    if any(l.startswith('\taddw\tr0, r9, #') for l in lines):
        have.add('a surviving addw r0, r9 address anchor')
    # The narrow loop pass leaves two invariant loads immediately before the
    # preheader label, and the loop comparison reads their fresh registers.
    for i in range(len(lines) - 2):
        m1 = re.match(r'^\tldr\tr(\d+), \[r9, #8\]$', lines[i])
        m2 = re.match(r'^\tldr\tr(\d+), \[r9, #12\]$', lines[i + 1])
        if m1 and m2 and KL_DEF.match(lines[i + 2]):
            a, b = m1.group(1), m2.group(1)
            if any(l in ('\tcmp\tr%s, r%s' % (a, b), '\tcmp\tr%s, r%s' % (b, a))
                   for l in lines):
                have.add('a hoisted invariant load pair')
    # stage B (Task 4): the frame-trim shapes, keyed on the exact prologue lines
    if any(l.startswith('\tsub\tsp, #') for l in lines):
        have.add('a compact sub sp,#N frame reservation')
    trio = any(lines[i].startswith('\tmovw\tr1, #')
               and lines[i + 1].startswith('\tmovt\tr1, #')
               and lines[i + 2] == '\tsub.w\tsp, sp, r1'
               for i in range(len(lines) - 2))
    if trio:
        have.add('a surviving movw/movt/sub.w frame trio')
    for i in range(len(lines) - 1):
        if lines[i] == '\tmov\tr7, sp':
            if not lines[i + 1].startswith('\tmovw\tr1, #') \
                    and not lines[i + 1].startswith('\tsub\tsp, #'):
                have.add('a prologue whose reservation is gone')
        if lines[i] == '\tsub.w\tsp, sp, r1':
            if lines[i + 1] == '\taddw\tr0, r7, #8':
                have.add('a park head addw right below a trio')
            if lines[i + 1] == '\tldr\tr0, [r7, #8]':
                have.add('a trio kept right above the folded park head')
    # Task 4 (phase 23): the promote port's receipts. Channel registers are
    # the cc pool; a grown save list carries them in the prologue push and
    # the epilogue pop, entry loads materialize promoted parameters after
    # the frame trio, and the reads/writes ride movs.
    POOLR = ('r4', 'r5', 'r6', 'r10', 'r11')

    def chans(line, last1, last2):
        m = re.match(r'^\tpush\t\{(.*)\}$' if line.startswith('\tpush')
                     else r'^\tpop\t\{(.*)\}$', line)
        if not m:
            return None
        toks = m.group(1).split(', ')
        if last1 not in toks or last2 not in toks:
            return None
        return [t for t in toks if t in POOLR]

    saved = []
    for i, l in enumerate(lines):
        if l.startswith('\tpush\t{'):
            ch = chans(l, 'r7', 'lr')
            if ch:
                have.add('a grown save list: channel registers in the push')
                saved.append(ch)
                if len(ch) == 5:
                    have.add('a five-register grown save list')
                if 'r10' in ch and 'r5' not in ch and 'r6' not in ch:
                    have.add('the unresolved-call pool: r10 after r4, no r5/r6')
        if l.startswith('\tpop\t{') and saved:
            ch = chans(l, 'r7', 'pc')
            if ch and ch in saved:
                have.add('a grown return: the pop lists its push\'s channels')
        m = re.match(r'^\tmov\tr[0-3], (r[0-9]+)$', l)
        if m and m.group(1) in POOLR:
            have.add('a promoted read: mov rD, rP')
        m = re.match(r'^\tmov\t(r[0-9]+), r[0-9]$', l)
        if m and m.group(1) in POOLR:
            have.add('a promoted write: mov rP, rD')
        m = re.match(r'^\tldr\t(r[0-9]+), \[r7, #\d{2,}\]$', l)
        if m and m.group(1) in POOLR:   # an entry load: a channel register
            j = 1                       # reading its shifted cell straight
            while i - j >= 0 and j <= 4:  # out of the frame setup
                pj = lines[i - j]
                if pj in ('\tsub.w\tsp, sp, r1', '\tmov\tr7, sp') or \
                        re.match(r'^\t(movw\t|movt\t|ldr\tr[0-9]+, \[r7, #\d+\])',
                                 pj):
                    have.add('a promote entry load after the frame setup')
                    break
                j += 1
        if re.match(r'^\tldr\tr0, \[r7, #([1-9][0-9]|[2-9])\]$', l) and \
                re.match(r'^\tstr\tr0, \[r7, #-', lines[i + 1] or ''):
            m = re.match(r'^\tldr\tr0, \[r7, #(\d+)\]$', l)
            if int(m.group(1)) > 8:
                have.add('a hidden -> buf destination read shifted past [r7, #8]')
    # Task 5 (harvest): peep_hsrc/peep_tohi fold a promoted read/write into
    # the instruction that consumed it, so the channel register is spelled
    # right there in the data instruction (no mov rD, rP survives). Reads:
    # a channel as a source operand of a plain data op; writes: a channel
    # as the destination of an op neither the emitter nor promote ever
    # spells into a channel (a mov rP, rD stays a promoted-write shape).
    if any(re.match(r'^\t(?:adds|subs|cmp|cmn|ands|orrs|eors)\tr[0-9]+, .*'
                    r'\br(?:4|5|6|10|11)$', l) for l in lines):
        have.add('a harvest-folded channel read: an instruction operand spelling a channel register')
    if any(re.match(r'^\t(?:movw|adds|subs|ands|orrs|eors|muls|add\.w|sub\.w)'
                    r'\tr(?:4|5|6|10|11),', l) for l in lines):
        have.add('a harvest-folded channel write: an instruction destination spelling a channel register')
    # phase 24 (rule 17): the sz==0 frame-pointer pair, head and tail. plain
    # keeps every pair; the dismantle shows as push {r7, lr} going straight
    # into the body and the epilogue pop landing on its merge label.
    for i in range(len(lines) - 1):
        if lines[i] == '\tpush\t{r7, lr}':
            if lines[i + 1] == '\tmov\tr7, sp':
                have.add('a kept frame-pointer head: push {r7, lr} into mov r7, sp')
            else:
                have.add('a dismantled head: push {r7, lr} straight into the body')
        if lines[i] == '\tmov\tsp, r7' and lines[i + 1] == '\tpop\t{r7, pc}':
            have.add('a kept frame-pointer tail: mov sp, r7 into pop {r7, pc}')
        if (lines[i] == '\tpop\t{r7, pc}' and i >= 1
                and lines[i - 1] != '\tmov\tsp, r7' and KL_DEF.match(lines[i - 1])):
            have.add('a dismantled tail: pop {r7, pc} on its merge label')
    # phase 25 (rule 18): the trap idiom's shapes. A trap label is a kL defined
    # after its window's last epilogue pop (the probe's discriminator); a trap
    # check pair is a cmp right before a conditional b<cc>.w into one; a trap
    # tail run is a tail standing directly below another tail's body line -
    # the fallthrough shape whose deletion the rule must refuse.
    wnum = [0] * len(lines)
    w = 0
    for i in range(len(lines)):
        if (lines[i].startswith('\t.global\t') and i + 1 < len(lines)
                and lines[i + 1] == lines[i][9:] + ':'):
            w += 1
        wnum[i] = w
    epipos = {wnum[i]: i for i, l in enumerate(lines)
              if EPI_POP.match(l) and wnum[i]}
    traps = {}
    for i, l in enumerate(lines):
        if KL_DEF.match(l) and wnum[i] in epipos and i > epipos[wnum[i]]:
            traps.setdefault(wnum[i], set()).add(l[:-1])
    if any(lines[i].startswith('\tcmp\t') and (m := KL_BR.match(lines[i + 1]))
           and not lines[i + 1].startswith(('\tb.w\t', '\tb\t')) and wnum[i] == wnum[i + 1]
           and m.group(1) in traps.get(wnum[i], ())
           for i in range(len(lines) - 1)):
        have.add('a trap check pair: a cmp right before its conditional branch'
                 ' into a trap tail')
    if any(KL_DEF.match(lines[i]) and lines[i][:-1] in traps.get(wnum[i], ())
           and i >= 1 and lines[i - 1].startswith('\t')
           and not lines[i - 1].startswith('\t.global')
           and not KL_DEF.match(lines[i - 1])
           for i in range(1, len(lines))):
        have.add('a trap tail run: a trap tail standing directly below'
                 ' another tail\'s body')
    promised = OPT_SHAPES.get(name, []) if leg == 'plain' else FOLD_SHAPES.get(name, [])
    problems = ['missing %s in the %s .s (the source no longer exercises the shape)'
                % (w, 'plain' if leg == 'plain' else 'optimized')
                for w in promised if w not in have]
    refused = REFUSE_SHAPES.get(name, []) if leg == 'opt' else []
    problems += ['forbidden %s in the optimized .s' % w
                 for w in refused if w in have]
    return problems


# the shapes each opt case's header promises (keep in sync with its comments)
OPT_SHAPES = {
    'twofn': ['two function heads', 'a .byte literal line', 'an unreferenced kL label',
              'a trap tail after a pop {r7, pc}', 'a mov-family line right after a pop {rN}'],
    'deadstore': ['a dead-store pair separated by a bl',
                  'a function boundary right after a pop {r7, pc}'],
    'tiny': ['an output under 4 KB'],
    # stage B (Task 4): every plain prologue reserves through the trio
    'shrink': ['a surviving movw/movt/sub.w frame trio'],
    'dropframe': ['a surviving movw/movt/sub.w frame trio'],
    'bigframe': ['a surviving movw/movt/sub.w frame trio'],
    'bufpark': ['a surviving movw/movt/sub.w frame trio',
                'a park head addw right below a trio'],
    # stage C (Task 3): the reattribution fixtures' plain shape: parks intact
    'parkrmw': ['a store park kept: pop {r1} straight into str r0, [r1]'],
    'parkhand': ['a store park kept: pop {r1} straight into str r0, [r1]'],
    'parkrefuse': ['a store park kept: pop {r1} straight into str r0, [r1]'],
    # stage D (Task 4): the promote fixtures' plain shape: frame trios kept,
    # stores still riding the emitter's park, and (promparam) the hidden
    # destination park right below a trio. Plain spells every frame access
    # through a park anchor, so no direct [r7, #off] form exists yet: the
    # -O legs pin the folds and channels that create it.
    'promsimple': ['a surviving movw/movt/sub.w frame trio',
                   'a store park kept: pop {r1} straight into str r0, [r1]'],
    'promselect': ['a surviving movw/movt/sub.w frame trio',
                   'a store park kept: pop {r1} straight into str r0, [r1]'],
    'promparam': ['a surviving movw/movt/sub.w frame trio',
                  'a park head addw right below a trio'],
    'promcall': ['a surviving movw/movt/sub.w frame trio',
                 'a store park kept: pop {r1} straight into str r0, [r1]'],
    'prom6b': ['a surviving movw/movt/sub.w frame trio',
               'a store park kept: pop {r1} straight into str r0, [r1]'],
    # Task 5: plain keeps every trio (no promote, so nothing is grown)
    'promtrim': ['a surviving movw/movt/sub.w frame trio'],
    # phase 24 (rule 17): plain keeps every frame-pointer pair, head and tail
    'sz24fp': ['a kept frame-pointer head: push {r7, lr} into mov r7, sp',
               'a kept frame-pointer tail: mov sp, r7 into pop {r7, pc}',
               'a surviving movw/movt/sub.w frame trio'],
    # phase 25 (rule 18): plain keeps every trap check and every raise tail
    'deadtrap': ['a trap tail after a pop {r7, pc}',
                 'a trap tail run: a trap tail standing directly below'
                 ' another tail\'s body'],
}

# the shapes the -O answer must carry (the folds' receipts), checked against
# the kiln -O -S bytes of the named opt case
FOLD_SHAPES = {
    'loop39': ['a hoisted invariant load pair'],
    # kiln-30 (the tidy sweep): the copy rule reads through the push-fold's
    # mov r1, r0, so that line is gone from the -O face; the direct frame
    # access is the receipt that stays.
    'pushfold': ['an [r7, #off] direct frame access'],
    'ldfold': ['an [r9, #N] direct pool access', 'a promoted read: mov rD, rP'],
    'astore': ['an [r7, #off] direct frame access', 'an [r9, #N] direct pool access'],
    'tor9': ['an [r9, #N] direct pool access',
             'a surviving addw r0, r9 address anchor'],
    # kiln-30 (the tidy sweep): the walk that follows every path sees each
    # bool die on both sides, so all four tests fold and no ite line is
    # left. The branches jump to the else side, so they spell the inverted
    # conditions: bge.w for `<`, ble.w for `>`.
    'itefold': ['a folded bge.w branch', 'a folded ble.w branch'],
    # stage B (Task 4): the -O answers. shrink: scale's frame 8 shrinks to
    # sub sp,#8 while main (frame 0, DROP disabled) keeps its trio. bigframe:
    # wide's 528-byte frame stays a trio, main shrinks. bufpark: tag's park
    # keeps its trio (folded head right below it), main shrinks.
    # Task 4 update: scale's hot slot now rides a channel; the grown save
    # list made trim decline, so scale kept a trio too (attribution class
    # 'trim decline'). Task 5 recognition restores the answer: scale's frame
    # 8 shrinks again, now THROUGH the grown list (promtrim pins both
    # answers); the trio shape survives on main, whose DROP stays disabled.
    # kiln-30 (rule 29): scale's one slot rides a channel, nothing reaches
    # below r7 any more, and the tidy sweep drops the sub sp,#8 itself.
    'shrink': ['a grown save list: channel registers in the push',
               'a surviving movw/movt/sub.w frame trio'],
    'dropframe': ['a surviving movw/movt/sub.w frame trio'],
    # kiln-29 (promote by span): the slot bigframe stored right after its
    # call now rides a register, so the folded frame store is gone and the
    # grown save list is the answer.
    'bigframe': ['a compact sub sp,#N frame reservation',
                 'a surviving movw/movt/sub.w frame trio',
                 'a grown save list: channel registers in the push'],
    'bufpark': ['a compact sub sp,#N frame reservation',
                'a trio kept right above the folded park head'],
    # stage C (Task 3): reattr's -O answers. parkrmw: the parks across bl fold.
    # parkrefuse: the control folds while all three refused parks stay put.
    # parkhand: the handoffs refuse (label wall), bigframe: its bl park folds.
    # kiln-29 (direct-store assignment): under -O a scalar `x = expr` no longer
    # parks its slot address, so these three sources have no park left for
    # reattr to fold or refuse on the -O face (their plain faces still carry
    # every park, OPT_SHAPES above). With no address taken, promote now gives
    # their slots registers, and that is the shape the -O face answers with.
    'parkrmw': ['a grown save list: channel registers in the push'],
    'parkrefuse': ['a grown save list: channel registers in the push'],
    'parkhand': ['a grown save list: channel registers in the push',
                 'a grown return: the pop lists its push\'s channels'],
    # stage D (Task 4): the promote port's -O answers. promsimple: base
    # receipts; promselect: the cap; promparam: the shifted hidden dest;
    # promcall: the unresolved-call pool; prom6b: the load-first params.
    'promsimple': ['a grown save list: channel registers in the push',
                   'a grown return: the pop lists its push\'s channels',
                   'a promote entry load after the frame setup',
                   'a promoted read: mov rD, rP',
                   # Task 5 harvest: tohi folded this case's promoted writes
                   # into their producers (movw r4, #0 / adds r4, r4, r5).
                   'a harvest-folded channel write: an instruction destination spelling a channel register'],
    # kiln-30: the copy rule folds every promoted read into its reader
    'promselect': ['a five-register grown save list',
                   'a grown return: the pop lists its push\'s channels',
                   'a harvest-folded channel write: an instruction destination spelling a channel register'],
    'promparam': ['a grown save list: channel registers in the push',
                  'a promote entry load after the frame setup',
                  'a hidden -> buf destination read shifted past [r7, #8]'],
    'promcall': ['the unresolved-call pool: r10 after r4, no r5/r6',
                 'a grown return: the pop lists its push\'s channels',
                 'a promoted read: mov rD, rP'],
    'prom6b': ['a promote entry load after the frame setup',
               # Task 5 harvest: hsrc folded every promoted read into the
               # instruction that consumed it, so the -O answer no longer
               # carries a mov rD, rP here - the channel rides the adds.
               'a harvest-folded channel read: an instruction operand spelling a channel register'],
    # stage B ride (Task 5): the trim's two answers THROUGH a grown anchor.
    # leaf: SHRINK (frame 8) under the grown push, above the entry load;
    # thr: DROP (frame 0), mov r7, sp straight into the entry load. The
    # decline path refused both and kept the trios.
    'promtrim': ['a grown save list: channel registers in the push',
                 'a grown return: the pop lists its push\'s channels',
                 'a promote entry load after the frame setup',
                 'a compact sub sp,#N frame reservation',
                 'a prologue whose reservation is gone'],
    # phase 24 (rule 17): pick's pair is gone on both optimized faces, while
    # thrice (reads r7), scale (frame 8) and main (DROP disabled) still ride
    # their pairs - the refusals share the same golden bytes.
    'sz24fp': ['a dismantled head: push {r7, lr} straight into the body',
               'a dismantled tail: pop {r7, pc} on its merge label',
               'a kept frame-pointer head: push {r7, lr} into mov r7, sp',
               'a kept frame-pointer tail: mov sp, r7 into pop {r7, pc}'],
    # phase 25 (rule 18): the -O/-Os answer keeps the live checks and the
    # tails that still have a live brancher or a fallthrough above them, and
    # shows pick's kept live raise tail (kL2) standing right below the drain pop
    # where the deleted orphan tail stood; with a live tail still below every
    # drain, no pop ends up above a .global and the deletions themselves are
    # pinned by the byte golden.
    'deadtrap': ['a trap check pair: a cmp right before its conditional branch'
                 ' into a trap tail',
                 'a trap tail after a pop {r7, pc}',
                 'a trap tail run: a trap tail standing directly below'
                 ' another tail\'s body'],
}

# shapes which must not appear on the optimized face
REFUSE_SHAPES = {
    'loop40': ['a hoisted invariant load pair'],
}


def opt_compile(extra_args, out, src_rel, env=None):
    """kiln [-O] [-S] -o out SRC (the same invocation the check_ports --asm leg
    uses, plus the phase-21 -O); the CompletedProcess, errors on stderr. env
    overrides the child environment (the phase 23 KOPT_TRACE fixture)"""
    cmd = [KILN] + extra_args + (extern_libs(src_rel) if '-S' not in extra_args else []) \
        + ['-o', out, src_rel]
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT, timeout=60,
                       env=env)
    if verbose:
        print('  $ %s -> %d' % (' '.join(cmd), r.returncode))
    return r


def opt_contract(path):
    """the opt case's `## opt:` header: 'plain' (-O must answer the plain bytes),
    'bless' (-O has a blessed golden in golden-opt), or 'bless-plain' (also pin
    the plain bytes). No header is a bug: an opt case must say which contract
    it pins."""
    for line in open(path, 'r', encoding='utf-8').read().split('\n'):
        m = re.match(r'^##\s*opt\s*:\s*(\S+)', line)
        if m:
            return m.group(1)
    return None


def sync_os_pin(gold, outos):
    """keep the optional NAME.os.s sibling of a blessed -O golden in step with
    the -Os face: a speed-set rule firing on this source splits the faces, and
    then NAME.s pins -O while NAME.os.s pins the co-aligned -Os bytes; while
    the faces agree, one golden pins both and a stale sibling must go. Returns
    the bless line's suffix."""
    osb = open(outos, 'rb').read()
    pin = os.path.splitext(gold)[0] + '.os.s'
    if osb == open(gold, 'rb').read():
        if os.path.exists(pin):
            os.remove(pin)
            return ' (stale %s removed)' % os.path.relpath(pin, ROOT)
        return ''
    open(pin, 'wb').write(osb)
    return ' and %s' % os.path.relpath(pin, ROOT)


def opt_bless_main():
    """write every -O golden (docstring): apps to tests/ports/optasm, goldened
    cases and `## opt: bless` or `bless-plain` opt cases to tests/kiln/golden-opt;
    `bless-plain` also writes NAME.plain.s from the plain assembly"""
    if not os.path.exists(os.path.join(ROOT, KILN)):
        print('no %s binary, run `make`' % KILN)
        return 1
    tmp = os.path.join(ROOT, 'root', 'tmp', 'kilnobless-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)
    n = 0
    try:
        os.makedirs(OPTASM, exist_ok=True)
        os.makedirs(GOLDEN_OPT, exist_ok=True)
        for src in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
            rel = os.path.relpath(src, ROOT)
            name = os.path.splitext(os.path.basename(src))[0]
            out = os.path.join(tmp, name + '.opt.s')
            r = opt_compile(['-O', '-S'], out, rel)
            if r.returncode != 0:
                print('  FAIL app %s: kiln -O -S exit %d: %s'
                      % (name, r.returncode, r.stderr.strip()))
                return 1
            gold = os.path.join(OPTASM, name + '.s')
            open(gold, 'wb').write(open(out, 'rb').read())
            outos = os.path.join(tmp, name + '.os.s')
            r = opt_compile(['-Os', '-S'], outos, rel)
            if r.returncode != 0:
                print('  FAIL app %s: kiln -Os -S exit %d: %s'
                      % (name, r.returncode, r.stderr.strip()))
                return 1
            extra = sync_os_pin(gold, outos)
            print('  blessed %s%s' % (os.path.relpath(gold, ROOT), extra))
            n += 1
        for gold in sorted(glob.glob(os.path.join(GOLDEN, '*.s'))):
            name = os.path.splitext(os.path.basename(gold))[0]
            src = os.path.join(CASES, name + '.kiln')
            if not os.path.exists(src):
                continue
            rel = os.path.relpath(src, ROOT)
            out = os.path.join(tmp, name + '.case.opt.s')
            r = opt_compile(['-O', '-S'], out, rel)
            if r.returncode != 0:
                print('  FAIL case %s: kiln -O -S exit %d: %s'
                      % (name, r.returncode, r.stderr.strip()))
                return 1
            open(os.path.join(GOLDEN_OPT, name + '.s'), 'wb').write(open(out, 'rb').read())
            outos = os.path.join(tmp, name + '.case.os.s')
            r = opt_compile(['-Os', '-S'], outos, rel)
            if r.returncode != 0:
                print('  FAIL case %s: kiln -Os -S exit %d: %s'
                      % (name, r.returncode, r.stderr.strip()))
                return 1
            sync_os_pin(os.path.join(GOLDEN_OPT, name + '.s'), outos)
            n += 1
        for src in sorted(glob.glob(os.path.join(OPTCASES, '*.kiln'))):
            name = os.path.splitext(os.path.basename(src))[0]
            contract = opt_contract(src)
            if contract not in ('bless', 'bless-plain'):
                continue                 # a `plain` case has no -O golden by design
            rel = os.path.relpath(src, ROOT)
            out = os.path.join(tmp, name + '.optcase.opt.s')
            r = opt_compile(['-O', '-S'], out, rel)
            if r.returncode != 0:
                print('  FAIL opt case %s: kiln -O -S exit %d: %s'
                      % (name, r.returncode, r.stderr.strip()))
                return 1
            outos = os.path.join(tmp, name + '.optcase.os.s')
            r = opt_compile(['-Os', '-S'], outos, rel)
            if r.returncode != 0:
                print('  FAIL opt case %s: kiln -Os -S exit %d: %s'
                      % (name, r.returncode, r.stderr.strip()))
                return 1
            if contract == 'bless-plain':
                outplain = os.path.join(tmp, name + '.optcase.plain.s')
                r = opt_compile(['-S'], outplain, rel)
                if r.returncode != 0:
                    print('  FAIL opt case %s: kiln -S exit %d: %s'
                          % (name, r.returncode, r.stderr.strip()))
                    return 1
                plain_gold = os.path.join(GOLDEN_OPT, name + '.plain.s')
                open(plain_gold, 'wb').write(open(outplain, 'rb').read())
            open(os.path.join(GOLDEN_OPT, name + '.s'), 'wb').write(open(out, 'rb').read())
            extra = sync_os_pin(os.path.join(GOLDEN_OPT, name + '.s'), outos)
            print('  blessed %s%s' % (os.path.relpath(os.path.join(GOLDEN_OPT, name + '.s'), ROOT), extra))
            n += 1
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
        try:
            os.rmdir(os.path.dirname(tmp))
        except OSError:
            pass
    print('blessed %d -O golden(s)' % n)
    return 0


PROM_TRACE = re.compile(r'^prom \S+ off=-?\d+ [pl] esc=[01]$')


def opt_prom_fixtures(fails, tmp):
    """the phase 23 Task 2 positive fixtures on optcases/promchan.kiln: with
    KOPT_TRACE=1 the speed face prints `prom <name> off=<n> <p|l> esc=<0|1>`
    lines per function to STDERR only (the .s stays @-free), the -Os face and
    an env-less -O stay trace-silent, and the traced slot set carries both
    esc faces (the channel's refuse-by-default needs a witness of each)"""
    src = os.path.join(OPTCASES, 'promchan.kiln')
    if not os.path.exists(src):
        fails.append('prom fixtures: no optcases/promchan.kiln')
        return
    rel = os.path.relpath(src, ROOT)
    out = os.path.join(tmp, 'promchan.trace.s')
    env = dict(os.environ)
    env['KOPT_TRACE'] = '1'
    r = opt_compile(['-O', '-S'], out, rel, env=env)
    if r.returncode != 0:
        fails.append('prom fixtures: KOPT_TRACE=1 kiln -O exit %d: %s'
                     % (r.returncode, r.stderr.strip()))
        return
    lines = [l for l in r.stderr.split('\n') if PROM_TRACE.match(l)]
    if not lines:
        fails.append('prom fixtures: KOPT_TRACE=1 kiln -O printed no '
                     '"prom <name> off=<n> <p|l> esc=<0|1>" line')
    if not any(l.endswith(' esc=0') for l in lines):
        fails.append('prom fixtures: the trace printed no esc=0 slot')
    if not any(l.endswith(' esc=1') for l in lines):
        fails.append('prom fixtures: the trace printed no esc=1 slot')
    if b'@' in open(out, 'rb').read():
        fails.append('prom fixtures: the traced kiln -O .s carries an @ byte')
    r = opt_compile(['-Os', '-S'], out, rel, env=env)
    if not any(PROM_TRACE.match(l) for l in r.stderr.split('\n')):   # phase 33: -Os promotes too
        fails.append('prom fixtures: KOPT_TRACE=1 kiln -Os printed no @prom '
                     'flags (the channel rides both optimized faces)')
    if b'@' in open(out, 'rb').read():
        fails.append('prom fixtures: the traced kiln -Os .s carries an @ byte')
    r = opt_compile(['-O', '-S'], out, rel)
    if any(PROM_TRACE.match(l) for l in r.stderr.split('\n')):
        fails.append('prom fixtures: an env-less kiln -O traced the @prom flags')


def opt_runtime_leg(src, tmp, fails):
    """Run an opt case's explicit runtime pins on all three faces.

    The assembly legs prove the emitted bytes; these pins also prove that the
    optimized image has the same exit as the plain image, and the same stdout
    when ## expect is explicit. Only such a case takes this leg.
    """
    case = Case(src)
    if not case.exit_set and not case.expect_set:
        return
    for face, extra in (('plain', []), ('-O', ['-O']), ('-Os', ['-Os'])):
        binp = os.path.join(tmp, '%s.runtime.%s.bin' % (case.name, face))
        r = opt_compile(extra, binp, case.rel)
        if r.returncode != 0:
            fails.append('opt case %s: runtime %s build exit %d: %s'
                         % (case.name, face, r.returncode, r.stderr.strip()))
            continue
        q = subprocess.run(['qemu-arm', HOST, '-r', os.path.join(ROOT, 'root'),
                            '/tmp/' + os.path.basename(tmp) + '/' + os.path.basename(binp)],
                           capture_output=True, cwd=ROOT, timeout=30)
        if q.returncode != case.exit or (case.expect_set and q.stdout != case.expect):
            fails.append('opt case %s: runtime %s exit %d stdout %s, pin exit %d stdout %s'
                         % (case.name, face, q.returncode, show(q.stdout),
                            case.exit, show(case.expect) if case.expect_set else 'not pinned'))
        elif verbose:
            print('  %s: runtime %s -> exit %d, stdout %s'
                  % (case.name, face, q.returncode, show(q.stdout)))


# ------------------------------------------------------------------ the --asan leg
ASAN = os.path.join(ROOT, 'build', 'kiln-asan')   # the -fsanitize=address kiln
ASAN_FIXTURES = ('err_longname', 'err_longmove', 'constintmin',   # the phase 28
                 'err_bignum', 'err_strlong', 'err_fnlabel',      # crash cures
                 'const_wrap', 'lcap')                           # phase 39 review


def build_asan():
    """build/kiln-asan: the Makefile's build/host/kiln rule (same sources, same
    -w -I . -I src/kiln) with -g -fsanitize=address on top, check_basic.py's
    ASan build style. The --asan flag triggers it; no Makefile rule exists."""
    os.makedirs(os.path.dirname(ASAN), exist_ok=True)
    srcs = sorted(glob.glob(os.path.join(ROOT, 'src', 'kiln', '*.c')))
    r = subprocess.run(['gcc', '-g', '-fsanitize=address,undefined', '-fno-omit-frame-pointer',
                        '-w', '-I', '.', '-I', 'src/kiln', '-o', ASAN] + srcs,
                       capture_output=True, text=True, cwd=ROOT, timeout=600)
    if r.returncode != 0:
        print('the AddressSanitizer build of kiln failed:')
        print(r.stderr)
    return r.returncode == 0


def asan_main(only):
    """the crash fixtures compiled by the ASan kiln (docstring): a sanitizer
    report or a broken ## exit pin on ANY of them fails the leg"""
    if not build_asan():
        return 1
    paths = []
    for a in (only or ASAN_FIXTURES):
        b = os.path.basename(a)
        p = os.path.join(CASES, b if b.endswith('.kiln') else b + '.kiln')
        if not os.path.exists(p):
            raise SystemExit('no such case: %s' % a)
        paths.append(p)
    work = os.path.join(ROOT, 'root', 'tmp', 'kilnasen-%d' % os.getpid())
    os.makedirs(work, exist_ok=True)
    ok = True
    try:
        for path in paths:
            case = Case(path)
            binp = os.path.join(work, case.name + '.bin')
            if os.path.exists(binp):
                os.remove(binp)
            cmd = [ASAN] + case.flags + extern_libs(case.rel) + ['-o', binp, case.rel]
            env = dict(os.environ, ASAN_OPTIONS='detect_leaks=0',
                       T2_TOOLS=os.path.join(ROOT, 'build', 'host'))
            # T2_TOOLS: kiln finds its binutils by walking three levels up
            # from its own path, and build/kiln-asan sits one level shallow;
            # the tools stay the plain build/host ones - the leg grades kiln
            r = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT,
                               timeout=120, env=env)
            why = None
            for out in (r.stderr, r.stdout):
                for mark in ('AddressSanitizer', 'runtime error'):
                    if why is None and mark in out:
                        why = "%r in the output:\n%s" % (mark, out[:1500])
            refusal = case.error is not None or case.once is not None \
                or case.never is not None
            if not refusal:
                want = 0                          # a good program compiles clean
            elif case.exit_set:
                want = case.exit                  # the pinned EXACT refusal exit
            else:
                want = 1                          # a clean refusal is exit 1
            if why is None and r.returncode != want:
                why = 'compile exit %d, the pin wants %d: %s' \
                      % (r.returncode, want, r.stderr[:400])
            if why is not None:
                print('FAIL %s (asan)' % case.name)
                print('  ' + why.replace('\n', '\n  '))
                ok = False
            elif verbose:
                print('  $ %s -> %d' % (' '.join(cmd), r.returncode))
    finally:
        shutil.rmtree(work, ignore_errors=True)
    if ok:
        print('PASS asan: %d fixture(s), no sanitizer report and every exit pin held'
              % len(paths))
    return 0 if ok else 1


# ------------------------------------------------------------------ the --bump27 leg
BUMP27 = os.path.join(CASES, 'bump27')          # the phase 27 rule-19 fixtures
BUMP19 = 'KOPTFIRE 19'                          # the firing stamp, house id form


def bump27_run_leg(name, rel, tmp, fails):
    """the RUN leg of a law 2 trap fixture: NAME.run pins `exit N` (first
    line) and the literal stdout bytes (the rest). Build the program plain
    and with -O, run both images under qemu host_linux on the repo root, and
    pin that each face answers the pinned exit and prints the pinned bytes,
    and that the faces print each other's bytes: the bounds trap fires on
    exactly the same access, naming the same index, on both faces"""
    pin = os.path.join(BUMP27, name + '.run')
    if not os.path.exists(pin):
        fails.append('bump27 %s: RUN fixture, but no %s (the expected exit '
                     'line and stdout bytes both faces must answer)'
                     % (name, os.path.relpath(pin, ROOT)))
        return
    text = open(pin, 'r', encoding='utf-8', newline='').read()
    head, _, body = text.partition('\n')
    if not head.startswith('exit '):
        fails.append('bump27 %s: %s first line is %r, want "exit N"'
                     % (name, os.path.relpath(pin, ROOT), head))
        return
    want_exit = int(head[5:].split()[0])
    want_out = body.encode('utf-8')
    src = open(os.path.join(ROOT, rel), 'r', encoding='utf-8').read()
    libs = ['-lt2'] if 'extern fn' in src else []
    got = {}
    for face, extra in (('plain', []), ('-O', ['-O'])):
        binp = os.path.join(tmp, name + '.' + face + '.bin')
        r = subprocess.run([KILN] + extra + libs + ['-o', binp, rel],
                           capture_output=True, text=True, cwd=ROOT, timeout=60)
        if r.returncode != 0:
            fails.append('bump27 %s: kiln %s-o exit %d: %s'
                         % (name, (face + ' ') if face != 'plain' else '',
                            r.returncode, r.stderr.strip()))
            continue
        rr = subprocess.run(['qemu-arm', HOST, '-r', os.path.join(ROOT, 'root'),
                             '/tmp/' + os.path.basename(tmp) + '/'
                             + name + '.' + face + '.bin'],
                            capture_output=True, cwd=ROOT, timeout=30)
        got[face] = (rr.returncode, rr.stdout)
        if rr.returncode != want_exit or rr.stdout != want_out:
            fails.append('bump27 %s: the kiln %s face ran as exit %d stdout %s, '
                         '%s pins exit %d stdout %s (law 2: the trap must fire '
                         'identically on both faces)'
                         % (name, face, rr.returncode, show(rr.stdout),
                            os.path.relpath(pin, ROOT), want_exit, show(want_out)))
    if len(got) == 2 and got['plain'] != got['-O']:
        fails.append('bump27 %s: the faces disagree: plain exit %d stdout %s, '
                     '-O exit %d stdout %s'
                     % (name, got['plain'][0], show(got['plain'][1]),
                        got['-O'][0], show(got['-O'][1])))
    if verbose and len(got) == 2:
        print('  %s: ran both faces -> exit %d, stdout %s'
              % (name, got['-O'][0], show(got['-O'][1])))


def bump27_main(only):
    """the phase 27 rule 19 ("bump") fixtures: every tests/kiln/bump27/NAME.kiln
    pairs with NAME.expect, whose first line is FIRE, REFUSE or RUN and whose
    rest are literal lines that must appear, in order (a subsequence of the
    face's lines), in the `kiln -O -S` output. Blank and ';' lines in the
    expect are comments ('#' is a live assembly comment: a pinned `# KOPTFIRE`
    stamp is a real face line, not a note). A FIRE or RUN face must carry the
    KOPTFIRE 19 stamp; a REFUSE face must carry none of it, and every
    fixture's plain and -Os faces must be stamp free too (law 4: the rule is
    the speed face only). A RUN fixture adds the law 2 runtime leg: see
    bump27_run_leg"""
    if not os.path.exists(os.path.join(ROOT, KILN)):
        print('no %s binary, run `make`' % KILN)
        return 1
    srcs = sorted(glob.glob(os.path.join(BUMP27, '*.kiln')))
    if only:
        srcs = [s for s in srcs
                if os.path.splitext(os.path.basename(s))[0] in only
                or os.path.relpath(s, ROOT) in only]
    if not srcs:
        print('no cases in %s' % os.path.relpath(BUMP27, ROOT))
        return 1
    tmp = os.path.join(ROOT, 'root', 'tmp', 'kilnbump-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)
    fails = []
    try:
        for src in srcs:
            name = os.path.splitext(os.path.basename(src))[0]
            pin = os.path.splitext(src)[0] + '.expect'
            out = os.path.join(tmp, name + '.opt.s')
            rel = os.path.relpath(src, ROOT)
            if not os.path.exists(pin):
                fails.append('bump27 %s: no %s' % (name, os.path.relpath(pin, ROOT)))
                print('FAIL %s (no expect)' % name)
                continue
            mode = None
            want = []
            for line in open(pin, 'r', encoding='utf-8').read().split('\n'):
                if mode is None:
                    if line.strip() == '':
                        continue
                    mode = line.strip()
                    continue
                if line.strip() == '' or line.startswith(';'):
                    continue
                want.append(line)
            if mode not in ('FIRE', 'REFUSE', 'RUN'):
                fails.append('bump27 %s: %s first line is %r, want FIRE, '
                             'REFUSE or RUN'
                             % (name, os.path.relpath(pin, ROOT), mode))
                print('FAIL %s (bad expect header)' % name)
                continue
            r = opt_compile(['-O', '-S'], out, rel)
            if r.returncode != 0:
                fails.append('bump27 %s: kiln -O -S exit %d: %s'
                             % (name, r.returncode, r.stderr.strip()))
                print('FAIL %s (compile)' % name)
                continue
            face = open(out, 'r', encoding='utf-8').read().split('\n')
            fired = any(BUMP19 in l for l in face)
            if mode in ('FIRE', 'RUN') and not fired:
                fails.append('bump27 %s: %s fixture, but the -O face carries '
                             'no %s stamp (the trap must sit in a FIRING '
                             'shape)' % (name, mode, BUMP19))
            if mode == 'REFUSE' and fired:
                fails.append('bump27 %s: REFUSE fixture, but the -O face carries '
                             'a %s stamp' % (name, BUMP19))
            at = 0
            missing = None
            for w in want:
                while at < len(face) and face[at] != w:
                    at = at + 1
                if at >= len(face):
                    missing = w
                    break
                at = at + 1
            if missing is not None:
                i = face.index(missing) if missing in face else -1
                fails.append('bump27 %s: %s pinned line %r not found in the '
                             '-O face (last match before line %s)'
                             % (name, mode, missing,
                                'at %d' % i if i >= 0 else 'the end'))
            for extra in ([], ['-Os']):
                r = opt_compile(extra + ['-S'], out, rel)
                if r.returncode != 0:
                    fails.append('bump27 %s: kiln %s -S exit %d' % (name, ' '.join(extra), r.returncode))
                elif any(BUMP19 in l for l in open(out, 'r', encoding='utf-8').read().split('\n')):
                    fails.append('bump27 %s: the kiln %s face carries a %s stamp '
                                 '(law 4: the rule is -O only)'
                                 % (name, ' '.join(extra) or 'plain', BUMP19))
            if mode == 'RUN':
                bump27_run_leg(name, rel, tmp, fails)
            if verbose:
                print('  %s: mode %s fired %s pins %d missing %s'
                      % (name, mode, fired, len(want), missing is not None))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    for f in fails:
        print(f)
    if fails:
        print('FAIL: %d bump27 check(s) on %d fixture(s)' % (len(fails), len(srcs)))
        return 1
    print('ok: %d bump27 fixture(s)' % len(srcs))
    return 0


def opt_asm_main():
    """the three -O legs (docstring), graded on BOTH flag axes: every optimized
    compile runs as `kiln -O -S` and as `kiln -Os -S` and each face must equal
    the same blessed bytes (at the phase-23 split the speed set is empty, so
    the faces are byte-identical and one golden pins both): the app corpus
    against its blessed -O goldens (plus the size ledger), the case goldens
    (plain bytes or blessed -O bytes), and the opt cases by their `## opt:`
    contract plus their shape pins.
    Scratch is a PID-unique dir under the gitignored root/tmp, removed on every
    exit path (check_ports --asm's shape)"""
    if not os.path.exists(os.path.join(ROOT, KILN)):
        print('no %s binary, run `make`' % KILN)
        return 1
    tmp = os.path.join(ROOT, 'root', 'tmp', 'kilnopt-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)
    fails = []
    n_app = 0
    n_gold = 0
    n_opt = 0
    plain_tot = 0
    opt_tot = 0
    try:
        # leg 1: every app's -O .s against the blessed golden, with the size
        # delta: the .s stays the -O review surface, so the ledger goes to the
        # report through this leg's own output. Both faces must hit the golden.
        for src in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
            rel = os.path.relpath(src, ROOT)
            name = os.path.splitext(os.path.basename(src))[0]
            a = os.path.join(tmp, name + '.plain.s')
            b = os.path.join(tmp, name + '.opt.s')
            c = os.path.join(tmp, name + '.os.s')
            ra = opt_compile(['-S'], a, rel)
            rb = opt_compile(['-O', '-S'], b, rel)
            rc = opt_compile(['-Os', '-S'], c, rel)
            if ra.returncode != 0:
                fails.append('app %s: kiln -S exit %d: %s'
                             % (name, ra.returncode, ra.stderr.strip()))
                continue
            if rb.returncode != 0 or rb.stderr != ra.stderr:
                fails.append('app %s: kiln -O -S exit %d (plain: %d), stderr %s'
                             % (name, rb.returncode, ra.returncode, rb.stderr.strip()))
                continue
            if rc.returncode != 0 or rc.stderr != ra.stderr:
                fails.append('app %s: kiln -Os -S exit %d (plain: %d), stderr %s'
                             % (name, rc.returncode, ra.returncode, rc.stderr.strip()))
                continue
            plain = open(a, 'rb').read()
            optb = open(b, 'rb').read()
            osb = open(c, 'rb').read()
            if len(plain) <= 4096:
                fails.append('app %s: plain .s is %d bytes, under the 4 KB writer: '
                             'the many-flush capture leg needs bigger assemblies'
                             % (name, len(plain)))
                continue
            gold = os.path.join(OPTASM, name + '.s')
            if not os.path.exists(gold):
                fails.append('app %s: no blessed -O golden %s (run --bless-optasm)'
                             % (name, os.path.relpath(gold, ROOT)))
                continue
            goldb = open(gold, 'rb').read()
            if goldb != optb:
                fails.append('app %s: kiln -O -S differs from %s'
                             % (name, os.path.relpath(gold, ROOT)))
                continue
            ogold = os.path.splitext(gold)[0] + '.os.s'
            if os.path.exists(ogold):
                wantos = open(ogold, 'rb').read()   # speed set fired here: -Os
            else:                                   # keeps its own pinned bytes
                wantos = goldb
            if wantos != osb:
                fails.append('app %s: kiln -Os -S differs from %s (the -Os face '
                             'is the co-aligned rule set and must answer its '
                             'own pinned bytes)'
                             % (name, os.path.relpath(ogold if os.path.exists(ogold)
                                                      else gold, ROOT)))
                continue
            plain_tot += len(plain)
            opt_tot += len(optb)
            leaked = [face for face, data in (('plain', plain), ('-O', optb),
                                              ('-Os', osb)) if b'@' in data]
            if leaked:
                fails.append('app %s: the %s .s carries an @ byte: the @prom '
                             'channel leaked into emitted text (phase 23)'
                             % (name, '/'.join(leaked)))
                continue
            n_app += 1
            print('  ok   %-10s %7d -> %7d  (%+d)' % (name, len(plain), len(optb),
                                                      len(optb) - len(plain)))
        # leg 2: the goldened cases - the -O and -Os bytes are the plain golden
        # (rules refuse) or the blessed -O golden (rules fired); anything else
        # is a rules change nobody attributed
        for gold in sorted(glob.glob(os.path.join(GOLDEN, '*.s'))):
            name = os.path.splitext(os.path.basename(gold))[0]
            src = os.path.join(CASES, name + '.kiln')
            if not os.path.exists(src):
                continue                 # a golden whose case is gone pins nothing
            rel = os.path.relpath(src, ROOT)
            out = os.path.join(tmp, name + '.case.opt.s')
            out2 = os.path.join(tmp, name + '.case.os.s')
            r = opt_compile(['-O', '-S'], out, rel)
            r2 = opt_compile(['-Os', '-S'], out2, rel)
            if r.returncode != 0:
                fails.append('case %s: kiln -O -S exit %d: %s'
                             % (name, r.returncode, r.stderr.strip()))
                continue
            if r2.returncode != 0:
                fails.append('case %s: kiln -Os -S exit %d: %s'
                             % (name, r2.returncode, r2.stderr.strip()))
                continue
            want = open(gold, 'rb').read()
            ogold = os.path.join(GOLDEN_OPT, name + '.s')
            osgold = os.path.join(GOLDEN_OPT, name + '.os.s')
            bad = False
            for face, fn in (('-O', out), ('-Os', out2)):
                got = open(fn, 'rb').read()
                if b'@' in got:
                    fails.append('case %s: kiln %s -S carries an @ byte: the @prom '
                                 'channel leaked into emitted text (phase 23)'
                                 % (name, face))
                    bad = True
                    continue
                if want != got:
                    if not os.path.exists(ogold):
                        fails.append('case %s: kiln %s -S differs from %s and has no '
                                     'blessed -O golden (run --bless-optasm)'
                                     % (name, face, os.path.relpath(gold, ROOT)))
                        bad = True
                        continue
                    if face == '-Os' and os.path.exists(osgold):
                        pins = [osgold]    # the faces split: -Os grades STRICTLY
                                           # against its own pin - a rule-face
                                           # gate regression must not hide in
                                           # the -O golden's bytes
                    else:
                        pins = [ogold]
                    if not any(open(p, 'rb').read() == got for p in pins):
                        fails.append('case %s: kiln %s -S differs from %s and from '
                                     'the plain golden' % (name, face,
                                                           os.path.relpath(pins[0], ROOT)))
                        bad = True
                        continue
            if bad:
                continue
            n_gold += 1
        # leg 3: the opt cases - by their ## opt: contract, plus the shape pins
        # that keep the no-fire and poison pins non-vacuous; both optimized
        # faces must answer the contract's bytes
        for src in sorted(glob.glob(os.path.join(OPTCASES, '*.kiln'))):
            rel = os.path.relpath(src, ROOT)
            name = os.path.splitext(os.path.basename(src))[0]
            contract = opt_contract(src)
            if contract not in ('plain', 'bless', 'bless-plain'):
                fails.append('opt case %s: no ## opt: plain|bless|bless-plain contract header' % name)
                continue
            a = os.path.join(tmp, name + '.optcase.plain.s')
            b = os.path.join(tmp, name + '.optcase.opt.s')
            c = os.path.join(tmp, name + '.optcase.os.s')
            ra = opt_compile(['-S'], a, rel)
            rb = opt_compile(['-O', '-S'], b, rel)
            rc = opt_compile(['-Os', '-S'], c, rel)
            if ra.returncode != 0:
                fails.append('opt case %s: kiln -S exit %d: %s'
                             % (name, ra.returncode, ra.stderr.strip()))
                continue
            if rb.returncode != 0 or rb.stderr != ra.stderr:
                fails.append('opt case %s: kiln -O -S exit %d (plain: %d), stderr %s'
                             % (name, rb.returncode, ra.returncode, rb.stderr.strip()))
                continue
            if rc.returncode != 0 or rc.stderr != ra.stderr:
                fails.append('opt case %s: kiln -Os -S exit %d (plain: %d), stderr %s'
                             % (name, rc.returncode, ra.returncode, rc.stderr.strip()))
                continue
            plain = open(a, 'rb').read()
            optb = open(b, 'rb').read()
            osb = open(c, 'rb').read()
            leaked = [face for face, data in (('plain', plain), ('-O', optb),
                                              ('-Os', osb)) if b'@' in data]
            if leaked:
                fails.append('opt case %s: the %s .s carries an @ byte: the @prom '
                             'channel leaked into emitted text (phase 23)'
                             % (name, '/'.join(leaked)))
                continue
            # the assembled-input leg: the full -O and -Os builds run the .s
            # through as and ld, so a channel line that survived opt_pass dies
            # at the assembler instead of silently shipping (the image's own
            # 0x40 opcodes are no leak: the leak asserts grade the TEXT)
            for flag, stem in (('-O', 'o'), ('-Os', 'os')):
                ob = os.path.join(tmp, name + '.optcase.%s.bin' % stem)
                rbin = opt_compile([flag], ob, rel)
                if rbin.returncode != 0:
                    fails.append('opt case %s: kiln %s full build failed (an @prom '
                                 'line that survived opt_pass dies right here): %s'
                                 % (name, flag, rbin.stderr.strip()))
                    break
            if contract == 'plain':
                if plain != optb:
                    fails.append('opt case %s: ## opt: plain but kiln -O -S bytes '
                                 'differ from kiln -S (a rule fired where it must '
                                 'refuse)' % name)
                    continue
                if plain != osb:
                    fails.append('opt case %s: ## opt: plain but kiln -Os -S bytes '
                                 'differ from kiln -S (a rule fired where it must '
                                 'refuse)' % name)
                    continue
            else:
                if contract == 'bless-plain':
                    pgold = os.path.join(GOLDEN_OPT, name + '.plain.s')
                    if not os.path.exists(pgold):
                        fails.append('opt case %s: no plain golden %s (run --bless-optasm)'
                                     % (name, os.path.relpath(pgold, ROOT)))
                        continue
                    if plain != open(pgold, 'rb').read():
                        fails.append('opt case %s: kiln -S differs from %s'
                                     % (name, os.path.relpath(pgold, ROOT)))
                        continue
                ogold = os.path.join(GOLDEN_OPT, name + '.s')
                if not os.path.exists(ogold):
                    fails.append('opt case %s: no blessed -O golden %s (run --bless-optasm)'
                                 % (name, os.path.relpath(ogold, ROOT)))
                    continue
                goldb = open(ogold, 'rb').read()
                if goldb != optb:
                    fails.append('opt case %s: kiln -O -S differs from %s'
                                 % (name, os.path.relpath(ogold, ROOT)))
                    continue
                osgold = os.path.splitext(ogold)[0] + '.os.s'
                if os.path.exists(osgold):
                    wantos = open(osgold, 'rb').read()   # reattr fires here:
                else:                                    # -Os keeps its own pin
                    wantos = goldb
                if wantos != osb:
                    fails.append('opt case %s: kiln -Os -S differs from %s (the '
                                 '-Os face is the co-aligned rule set and must '
                                 'answer its own pinned bytes)'
                                 % (name, os.path.relpath(osgold if os.path.exists(osgold)
                                                          else ogold, ROOT)))
                    continue
            problems = opt_shape_problems(name, plain.decode('utf-8', 'replace'))
            problems += opt_shape_problems(name, optb.decode('utf-8', 'replace'),
                                           leg='opt')
            for why in problems:
                fails.append('opt case %s: %s' % (name, why))
            if problems:
                continue
            opt_runtime_leg(src, tmp, fails)
            n_opt += 1
            print('  ok   %s' % name)
        # the phase 23 Task 2 fixtures: the @prom channel's trace and its
        # speed-face-only and stderr-only discipline (docstring)
        opt_prom_fixtures(fails, tmp)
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
    print('app .s size: %d -> %d bytes (%+d, %.1f%%)'
          % (plain_tot, opt_tot, opt_tot - plain_tot, 100.0 * (opt_tot - plain_tot) / plain_tot))
    return 0


def main():
    global verbose, bless
    verbose = '-v' in sys.argv
    bless = '--bless' in sys.argv
    only = [a for a in sys.argv[1:] if not a.startswith('-')]
    if '--bless-optasm' in sys.argv:
        if only:
            raise SystemExit('check_kiln --bless-optasm: the mode takes no case names')
        return opt_bless_main()
    if '--opt-asm' in sys.argv:
        if only:
            raise SystemExit('check_kiln --opt-asm: the leg takes no case names')
        return opt_asm_main()
    if '--bump27' in sys.argv:
        return bump27_main(only)
    if '--asan' in sys.argv:
        return asan_main(only)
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
