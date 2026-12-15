#!/usr/bin/env python3
"""Phase-24 size probe: the chores census (column 3) over the kiln `-Os` corpus.

One command, reproducible (the fingerprint_promote law): every table in
docs/NOTES-phase24.md must equal this probe's printed output byte-for-byte.
The probe is READ-ONLY over the corpus; --emit writes the .s text it reads.

Corpus: all 17 src/kiln/apps/*.kiln + all 5 tests/kbench/*.kiln compiled with
`build/host/kiln -Os -S` into build/fp24/{apps,kbench}/NAME.s. The `-Os` text
is POST-opt_pass: the co-aligned rules (peep ids 1-9, trim 10/11) already ran,
the speed set (13-16) never did - so what still stands in the text is exactly
what the size face keeps, and the column-3 recognizers re-read the optk laws
from that text.

The recognizers are a TEXT mirror: nothing is imported from optk.c; the line
kinds (INS LAB DIR DAT BAR BR UNK, optk.c:93), the window law (.global NAME +
NAME: opens a window, optk.c:109/358), the branch-cond table (brcond,
optk.c:165-178), the mnemonic set (mnemok, optk.c:207-226), the operand scan
(opinfo, optk.c:509-550) and the liveness walk (dead, optk.c:560-611) are
re-implemented here from the assembly text, pinned by tests/probes/sz24/.

Column 3 - chores (spec 2026-12-15-kiln-phase24-size-probe-design.md):
  park_decline  windows whose trim declined on the hidden-slot park: the
                `push {r7, lr}` + `mov r7, sp` + `movw r1, #sz` + `movt r1, #hi`
                + `sub.w sp, sp, r1` prologue STILL present (a firing SHRINK
                rewrote it to `sub sp, #sz`, a DROP deleted the trio) followed
                at the first body line by the park in one of its three folded
                shapes (optk park_at, :1351, head offset 8: -Os has no promote
                channels, so the anchor is only the plain push and sh is 0).
                This is what trace id 12 fires on (optk.c:1396-1401); the
                phase-21 census read 121 declines on the -O face.
  sz0_pairs     the frame-pointer pair the sz==0 trim keeps by decision
                (optk.c:1240-1248): window-head `push {r7, lr}` + `mov r7, sp`
                with no reservation line after it (neither the `movw r1, #N`
                trio start nor a shrunk `sub sp, #N`), and the window-tail
                `mov sp, r7` + `pop {r7, pc}` epilogue kept.
  dce_firable   TEXT APPROXIMATION of peep_dce (optk.c:990, peep arm id 9):
                `mov rX, ...` with X in r0-r3 whose X is dead at the next line
                (dead()'s walk via the mirrored opinfo). The approximation:
                labels, branches, it-blocks and foreign kinds stop the walk at
                "alive" (optk's walk answers alive at a label too, but a
                branch is resolved there; here any BR is alive), and there are
                no visit marks. The print labels it approx.

Usage (every table prints the command that regenerates it):
  python3 tools/fingerprint_size24.py --emit         emit the corpus to build/fp24
  python3 tools/fingerprint_size24.py --fixtures     run tests/probes/sz24 pins
  python3 tools/fingerprint_size24.py --column 3     one column over the corpus
  python3 tools/fingerprint_size24.py                full run (all shipped columns)
"""
import glob
import hashlib
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FP = os.path.join(ROOT, 'build', 'fp24')
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')
KBENCH = os.path.join(ROOT, 'tests', 'kbench')
FIXDIR = os.path.join(ROOT, 'tests', 'probes', 'sz24')
REGEN = ('python3 tools/fingerprint_size24.py --emit && '
         'python3 tools/fingerprint_size24.py --column 3')

# line kinds, literal mirror of optk.c's enum { L_INS..L_DEL } (:93) minus
# L_DEL (a text-only probe never sees a deletion mark)
INS, LAB, DIR, DAT, BAR, BR, UNK = 'INS', 'LAB', 'DIR', 'DAT', 'BAR', 'BR', 'UNK'

# the branch family kiln emits: condition index, -1 unconditional b/b.w,
# absent: not a branch. Literal mirror of optk.c brcond() (:165-178); only the
# .w spellings land in the dialect.
BRCOND = {'b.w': -1, 'beq.w': 0, 'bne.w': 1, 'bhs.w': 2, 'blo.w': 3, 'bhi.w': 4,
          'bls.w': 5, 'bge.w': 6, 'blt.w': 7, 'bgt.w': 8, 'ble.w': 9}

# every non-branch mnemonic emit.c can emit. Literal mirror of optk.c
# mnemok() (:207-226); bl/blx/bx and the epilogue pop classify as BAR and
# branches as BR before this set is consulted.
MNEMOK = frozenset('''add add.w adds addw ands asr.w bic.w cmn cmp eors ite ldr
    ldrb lsl lsl.w mls mov moveq movge movgt movle movlt movne movs movt movw
    muls mvns negs orrs pop push sdiv str strb sub sub.w subs subw'''.split())


def _islabname(s):
    if not s or not (s[0].isalpha() and s.isascii() or s[0] == '_'):
        return False
    return all(c.isalnum() and c.isascii() or c == '_' for c in s)


def _kldig(s):
    """s is kL plus digits and nothing else: the label id, None if not one
    (optk kldig, :134; leading zeros parse by value there, mirrored)."""
    if len(s) < 3 or not s.startswith('kL'):
        return None
    d = s[2:]
    if not d.isdigit():
        return None
    v = int(d)
    return v if v <= 65535 else None


def _regword(t):
    """t as a register number, None if it is not one (optk regword, :495)."""
    if t in ('sp', 'lr', 'pc'):
        return {'sp': 13, 'lr': 14, 'pc': 15}[t]
    if len(t) == 2 and t[0] == 'r' and '0' <= t[1] <= '9':
        return ord(t[1]) - 48
    if len(t) == 3 and t[0] == 'r' and t[1] == '1' and '0' <= t[2] <= '5':
        return 10 + ord(t[2]) - 48
    return None


def opinfo(text):
    """(mnemonic, kind, written reg, read mask) for an instruction line -
    literal mirror of optk.c opinfo() (:509-550). kind: 0 plain, 1 call,
    2 return, 3 it block (optk's kind 4: opinfo never sets it)."""
    t = text[1:] if text[:1] == '\t' else text
    tab = t.find('\t')
    if tab >= 0:
        mn, ops = t[:tab], t[tab + 1:]
    else:
        mn, ops = t, ''               # optk folds the newline into the mnemonic:
    rd, mask, kind, b = -1, 0, 0, False   # no match, kind stays 0 like there
    if mn[:2] == 'it':
        return mn, 3, -1, 0
    first, nops, i = True, 1, 0
    while i < len(ops):
        c = ops[i]
        if c == '#':
            while i < len(ops) and ops[i] not in ',]':
                i += 1
        elif c == ',':
            if not b:
                nops += 1
            i += 1
        elif c in '[{':
            b, i = True, i + 1
        elif c in ']}':
            b, i = False, i + 1
        elif c.isalpha() and c.isascii():
            j = i
            while j < len(ops) and (ops[j].isalnum() and ops[j].isascii() or ops[j] == '_'):
                j += 1
            r = _regword(ops[i:j])
            if r is not None:
                if first and not b and rd < 0:
                    rd = r
                else:
                    mask |= 1 << r
                if b and mn == 'pop':
                    if r == 15:
                        kind = 2
                    elif rd < 0:
                        rd = r
                    else:
                        mask |= 1 << r
                elif b:
                    mask |= 1 << r
            first = False
            i = j
        else:
            i += 1
    if mn == 'pop':
        mask = 0
    elif mn == 'push':
        rd = -1
    elif mn == 'blx':
        if rd >= 0:
            mask |= 1 << rd
        rd, kind = -1, 1
        if mask & 256:
            mask |= 7                 # the blx r8 syscall leg reads r0-r2
    elif mn in ('str', 'strb', 'strh', 'cmp', 'cmn', 'tst'):
        if rd >= 0:
            mask |= 1 << rd
        rd = -1
    else:
        purew = (nops >= 3 or mn in ('mov', 'movs', 'movw', 'mvns', 'ldr', 'ldrb')
                 or (len(mn) == 5 and mn.startswith('mov')))
        if rd >= 0 and not purew:
            mask |= 1 << rd
    return mn, kind, rd, mask


def load_lines(path_or_text):
    """Split emitted .s text into line dicts {kind, text, target, cond, win}
    mirroring optk build_lines() (:266): the datamode latch (.data to the end),
    the directive/label/branch/call/barrier classification, and the window law
    (.global NAME + a following NAME: head opens a window; lines before the
    first head sit in window 0). optk DROPS @prom flag lines from the arrays;
    the -Os face never emits them, so here one would classify UNK - a barrier,
    never a false hit.

    Takes a PATH or the emitted text itself (the brief's interface names
    load_lines(path); callers may hand either): a newline-free string naming an
    existing file is read first, so a path never degrades into one UNK line."""
    text = path_or_text
    if '\n' not in text and os.path.exists(text):
        with open(text) as f:
            text = f.read()
    out = []
    datamode = False
    pend = None                       # the .global name a head may still open
    wid = 0
    for raw in text.splitlines(keepends=True):
        s = raw[1:] if raw[:1] == '\t' else raw
        kind, target, cond = UNK, None, None
        if datamode:
            kind = DAT                # the image: .Ldata:, .byte, kargc:
        elif s.startswith('.'):
            kind = DIR                # .syntax, .thumb, .text, .data, .global
            rest = s[5:]
            if s.startswith('.data') and (not rest or rest[0] in '\n\t '):
                datamode = True
            if s.startswith('.global'):
                rest = s[7:]
                if not rest or rest[0] in '\n\t ':
                    name = rest.strip().split('\t')[0].split(' ')[0]
                    pend = name
        else:
            nl = s.find('\n')
            body = s if nl < 0 else s[:nl]
            if body.endswith(':') and _islabname(body[:-1]):
                kind = LAB
                target = _kldig(body[:-1])
                if pend is not None:         # optk: a label line consumes the
                    if body[:-1] == pend:    # pending .global, matched or not
                        wid += 1
                    pend = None
            else:
                words = body.split('\t', 1)
                m = words[0].split(' ')[0]     # optk: the mnemonic ends at \t,
                operands = body[len(m):].lstrip('\t ')   # a space or the newline
                if m in ('bl', 'blx'):
                    kind, cond = BAR, 1        # every call is a barrier
                elif m == 'bx':
                    kind, cond = BAR, 3        # barred by law
                elif m == 'pop' and operands.startswith('{r7, pc}') \
                        and operands[8:] in ('', '\n'):
                    kind, cond = BAR, 2        # the epilogue pop returns
                elif m in BRCOND:
                    kind, cond = BR, BRCOND[m]
                    target = _kldig(operands.rstrip('\n'))
                elif m in MNEMOK:
                    kind = INS
                else:
                    kind = UNK                 # default safe: inert, a barrier
        out.append({'kind': kind, 'text': raw, 'target': target,
                    'cond': cond, 'win': wid})
    # optk clears pend only at the next label line; mirror the window opening
    # exactly as build_lines does (pend resets on any non-dot line there too).
    return out


def n_fns(lines):
    """the number of function windows the text opens."""
    return lines[-1]['win'] if lines else 0


def _win_first_ins(lines):
    """per window id > 0: the window's first INS line index (trim_frames
    considers the prologue there only, optk.c:1421-1436)."""
    first = {}
    for i, l in enumerate(lines):
        if l['win'] and l['kind'] == INS and l['win'] not in first:
            first[l['win']] = i
    return first


def _same_win(lines, i, w):
    return i < len(lines) and lines[i]['win'] == w


def _is_exact(lines, i, s):
    return _same_win(lines, i, lines[i - 1]['win']) and lines[i]['kind'] == INS \
        and lines[i]['text'] == s


def _num_after(lines, i, prefix):
    """line i is TAB prefix <decimal> NEWLINE (optk pnum): the number or None."""
    if not (0 <= i < len(lines)) or lines[i]['kind'] != INS:
        return None
    t = lines[i]['text']
    if not t.startswith('\t' + prefix):
        return None
    rest = t[1 + len(prefix):]
    if not rest.endswith('\n'):
        return None
    rest = rest[:-1]
    if not rest or not rest.isdigit():
        return None
    v = int(rest)
    return v if v <= 100000 else None


def _pre(lines, i, prefix):
    if not (0 <= i < len(lines)) or lines[i]['kind'] != INS:
        return False
    return lines[i]['text'].startswith('\t' + prefix)


def _prnum_bracket(lines, i, prefix):
    """line i is TAB prefix <decimal> ] NEWLINE (optk prnum, :1340): the number
    or None."""
    if not (0 <= i < len(lines)) or lines[i]['kind'] != INS:
        return None
    t = lines[i]['text']
    if not t.startswith('\t' + prefix) or not t.endswith(']\n'):
        return None
    rest = t[1 + len(prefix):-2]
    if not rest or not rest.isdigit():
        return None
    v = int(rest)
    return v if v <= 100000 else None


def _park_at(lines, e, w, head):
    """the window's first body line opens the hidden-slot park (optk park_at,
    :1351): the raw four, the head-folded three or the fully folded pair."""
    if not _same_win(lines, e, w) or lines[e]['kind'] != INS:
        return False
    if _num_after(lines, e, 'addw\tr0, r7, #') == head:      # the raw park
        j = e + 1
        if not _is_exact(lines, j, '\tldr\tr0, [r0]\n') or lines[j]['win'] != w:
            return False
        j += 1
        if not (_pre(lines, j, 'subw\tr1, r7, #') and _same_win(lines, j, w)):
            return False
        j += 1
        return _is_exact(lines, j, '\tstr\tr0, [r1]\n') and lines[j]['win'] == w
    if _prnum_bracket(lines, e, 'ldr\tr0, [r7, #') == head:  # peep_ld folded
        j = e + 1
        if not _same_win(lines, j, w):
            return False
        if _pre(lines, j, 'str\tr0, [r7, #-'):               # fully folded pair
            return True
        if not _pre(lines, j, 'subw\tr1, r7, #'):            # head-folded tail
            return False
        j += 1
        return _is_exact(lines, j, '\tstr\tr0, [r1]\n') and lines[j]['win'] == w
    return False


def col_park_decline(lines):
    """the trace-id-12 fingerprint (optk trim_fn, :1371-1401): window-head
    anchor push + mov r7, sp + movw/movt r1 + sub.w sp, sp, r1 with the park at
    the first body line. -Os runs no promote, so the anchor is the plain push
    (trim_grown's grown lists cannot appear) and the park head is 8."""
    n = 0
    for w, p in _win_first_ins(lines).items():
        if lines[p]['text'] != '\tpush\t{r7, lr}\n':
            continue
        if not _is_exact(lines, p + 1, '\tmov\tr7, sp\n') or lines[p + 1]['win'] != w:
            continue
        if _num_after(lines, p + 2, 'movw\tr1, #') is None or lines[p + 2]['win'] != w:
            continue
        if _num_after(lines, p + 3, 'movt\tr1, #') is None or lines[p + 3]['win'] != w:
            continue
        if not _is_exact(lines, p + 4, '\tsub.w\tsp, sp, r1\n') or lines[p + 4]['win'] != w:
            continue
        if _park_at(lines, p + 5, w, 8):
            n += 1
    return n


def col_sz0_pairs(lines):
    """the sz==0 frame-pointer pair kept by decision (optk.c:1240-1248): the
    trim deleted the reservation trio, the prologue `mov r7, sp` and the
    epilogue `mov sp, r7` + `pop {r7, pc}` stand."""
    n = 0
    for w, p in _win_first_ins(lines).items():
        if lines[p]['text'] != '\tpush\t{r7, lr}\n':
            continue
        if not _is_exact(lines, p + 1, '\tmov\tr7, sp\n') or lines[p + 1]['win'] != w:
            continue
        b = p + 2
        if _same_win(lines, b, w) and (_num_after(lines, b, 'movw\tr1, #') is not None
                                       or _num_after(lines, b, 'sub\tsp, #') is not None):
            continue                 # the trio stands (a declined window) or
                                     # the frame was SHRUNK: not sz==0
        i = p + 2
        while _same_win(lines, i, w):
            if lines[i]['kind'] == INS and lines[i]['text'] == '\tmov\tsp, r7\n' \
                    and _same_win(lines, i + 1, w) \
                    and lines[i + 1]['text'] == '\tpop\t{r7, pc}\n':
                n += 1              # the epilogue pop is a BAR: match on text
                break
            i += 1
    return n


def _dead(lines, x, i, w):
    """is the value rX holds before line i dead at line i - the text-side
    approximation of optk dead() (:560): the walk stays in the window, opinfo
    decides read/write, the barriers answer per lcond. Approximations (the
    print says approx): a label answers alive (optk's does too), ANY branch
    answers alive instead of resolving the target, an it block answers alive
    instead of walking its arms, and leaving the window answers alive."""
    while i < len(lines):
        if lines[i]['win'] != w:
            return False
        k = lines[i]['kind']
        if k == BAR:
            if lines[i]['cond'] == 2:
                return x != 0                    # epilogue pop: r0 is the result
            if lines[i]['cond'] == 1:
                _, _, _, mask = opinfo(lines[i]['text'])
                if mask & (1 << x):
                    return False                 # the syscall leg reads r0-r2
                return x <= 3 or x == 12
            return False                         # bx: nothing dies past it
        if k != INS:
            return False                         # LAB/BR/DIR/DAT/UNK: alive
        _, kind, rd, mask = opinfo(lines[i]['text'])
        if kind != 0:
            return False                         # it block (3): the walk stops
        if mask & (1 << x):
            return False
        if rd == x:
            return True
        i += 1
    return False                                 # window ended: no say


def col_dce_firable(lines):
    """peep_dce's arm grammar (optk.c:990, :1192): `mov rX, ...` with X in
    r0-r3 whose X is dead from the next line on - TEXT APPROXIMATION, the
    strict rule also ran on -Os (id 9 is co-aligned), so any hit here is the
    keep-or-drop question's residue."""
    n = 0
    for i, l in enumerate(lines):
        if l['kind'] != INS or not l['win']:
            continue
        t = l['text']
        if not t.startswith('\tmov\tr') or len(t) < 8 or t[6] not in '0123' \
                or t[7] != ',':
            continue
        x = ord(t[6]) - 48
        if _dead(lines, x, i + 1, l['win']):
            n += 1
    return n


def col3(text):
    lines = load_lines(text)
    return {'park_decline': col_park_decline(lines),
            'sz0_pairs': col_sz0_pairs(lines),
            'dce_firable': col_dce_firable(lines)}


# ------------------------------------------------------------------ corpus
def kiln(args, out, src):
    r = subprocess.run([KILN] + args + ['-o', out, src], capture_output=True,
                       text=True, cwd=ROOT, timeout=120)
    if r.returncode != 0:
        sys.exit('fingerprint_size24: kiln %s failed: %s'
                 % (args, r.stderr.strip() or r.stdout.strip()))


def emit_corpus():
    if not os.path.exists(KILN):
        sys.exit('fingerprint_size24: %s is not built (make)' % KILN)
    for g in ('apps', 'kbench'):
        os.makedirs(os.path.join(FP, g), exist_ok=True)
    for group, srcdir in (('apps', APPS), ('kbench', KBENCH)):
        for src in sorted(glob.glob(os.path.join(srcdir, '*.kiln'))):
            name = os.path.basename(src)[:-5]
            kiln(['-Os', '-S'], os.path.join(FP, group, name + '.s'),
                 os.path.relpath(src, ROOT))


def corpus_paths():
    paths = sorted(glob.glob(os.path.join(FP, '*', '*.s')))
    return [p for p in paths if os.sep + 'apps' + os.sep in p
            or os.sep + 'kbench' + os.sep in p]


def corpus_digest():
    """sha256 over the corpus: sorted (name NUL bytes), name relative to FP."""
    h = hashlib.sha256()
    for p in sorted(corpus_paths(), key=lambda p: os.path.relpath(p, FP)):
        h.update(os.path.relpath(p, FP).encode())
        h.update(b'\0')
        with open(p, 'rb') as f:
            h.update(f.read())
    return h.hexdigest()


# ------------------------------------------------------------------ fixtures
# each NAME.s holds the column view its name selects; NAME.expect is compared
# byte-exactly against the printed line.
def fixture_view(name, lines):
    if name == 'parkdecl':
        return 'park: fns=%d declines=%d\n' % (n_fns(lines), col_park_decline(lines))
    if name == 'sz0fp':
        return 'sz0: fns=%d pairs=%d\n' % (n_fns(lines), col_sz0_pairs(lines))
    if name == 'dcefix':
        return 'dce: fns=%d firable=%d approx\n' % (n_fns(lines), col_dce_firable(lines))
    sys.exit('fingerprint_size24: fixture %s.s names no column view' % name)


def run_fixtures():
    files = sorted(glob.glob(os.path.join(FIXDIR, '*.s')))
    if not files:
        sys.exit('fingerprint_size24: no fixtures in %s' % FIXDIR)
    ok = True
    npass = 0
    for path in files:
        name = os.path.basename(path)[:-2]
        exp_path = os.path.join(FIXDIR, name + '.expect')
        if not os.path.exists(exp_path):
            sys.exit('fingerprint_size24: fixture %s.s has no .expect' % name)
        lines = load_lines(path)      # the path form: what Tasks 2-4 call
        if len(lines) < 2 or all(l['kind'] == UNK for l in lines):
            ok = False
            print('%-12s FAIL  load_lines(path) read no real lines from %s'
                  % (name, path))
            continue
        got = fixture_view(name, lines)
        with open(exp_path) as f:
            exp = f.read()
        if got == exp:
            npass += 1
            print('%-12s PASS  %s' % (name, got.rstrip('\n')))
        else:
            ok = False
            print('%-12s FAIL  expected %r, got %r' % (name, exp, got))
    print('fixtures: %d/%d PASS' % (npass, len(files)))
    if not ok:
        sys.exit(1)


def _path_form_check():
    """pin the load_lines(path) contract on real .s files: the path form must
    read the file (never the one-UNK-line degradation), on both corpus groups
    when emitted and always on the fixtures."""
    probes = sorted(glob.glob(os.path.join(FP, 'apps', '*.s')))[:1] \
        + sorted(glob.glob(os.path.join(FP, 'kbench', '*.s')))[:1] \
        + sorted(glob.glob(os.path.join(FIXDIR, '*.s')))[:1]
    for path in probes:
        lines = load_lines(path)
        if len(lines) < 2 or all(l['kind'] == UNK for l in lines):
            sys.exit('fingerprint_size24: load_lines(%s) read no real lines - '
                     'the path contract is broken' % path)


# ------------------------------------------------------------------ report
def col3_census():
    paths = corpus_paths()
    if not paths:
        sys.exit('fingerprint_size24: no .s files in %s (run with --emit)' % FP)
    print('== column 3: chores over the kiln -Os corpus (park decline, sz==0 '
          'frame pairs, peep_dce approx) ==')
    print('regenerate: %s' % REGEN)
    hdr = '%-22s %12s %10s %12s' % ('name', 'park_decline', 'sz0_pairs', 'dce_firable')
    print(hdr + ' (dce is an approx text count)')
    tot = {'park_decline': 0, 'sz0_pairs': 0, 'dce_firable': 0}
    for p in paths:
        with open(p) as f:
            rec = col3(f.read())
        for k in tot:
            tot[k] += rec[k]
        print('%-22s %12d %10d %12d'
              % (os.path.relpath(p, FP), rec['park_decline'],
                 rec['sz0_pairs'], rec['dce_firable']))
    print('%-22s %12d %10d %12d' % ('TOTAL', tot['park_decline'],
                                    tot['sz0_pairs'], tot['dce_firable']))
    print('corpus %s' % corpus_digest())


def main():
    argv = sys.argv[1:]
    _path_form_check()               # load_lines(path) must work before anything
    columns = []
    if '--fixtures' in argv:
        argv.remove('--fixtures')
        run_fixtures()
        if not argv:
            return
    if '--emit' in argv:
        argv.remove('--emit')
        emit_corpus()
    while '--column' in argv:
        i = argv.index('--column')
        if i + 1 >= len(argv):
            sys.exit('fingerprint_size24: --column needs a number')
        columns.append(argv[i + 1])
        del argv[i:i + 2]
    if argv:
        sys.exit('fingerprint_size24: unknown argument %s' % argv[0])
    if not columns:
        columns = ['3']              # every column shipped so far
    for c in columns:
        if c == '3':
            col3_census()
        elif c in ('1', '2'):
            sys.exit('fingerprint_size24: column %s lands in a later task '
                     '(1: licm mirror, 2: trap census)' % c)
        else:
            sys.exit('fingerprint_size24: no column %s' % c)


if __name__ == '__main__':
    main()
