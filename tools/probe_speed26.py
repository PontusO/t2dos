#!/usr/bin/env python3
"""Kiln phase 26 speed probe (spec 2026-12-18-kiln-phase26-speed-probe-design.md).
Instrument 1: the static hot-loop diff. It CLASSIFIES and prices NOTHING: per
twin, disassemble the kiln -O and cc -O faces, find the hot loops (back edges;
trip counts from the twin sources), diff the per-iteration instruction profile
loop by loop, and name candidate cause classes with their static deltas. The
CARD prices; a static count is never a price (PRICE LAW).

PROBE-ONLY: reads src/compiler/cc, build/host/kiln, build/lib/libt2o.a,
tests/kbench and tools/bench_kiln (its build path, imported read-only), writes
scratch under build/kb26 and build/kbench only. No src/, root/, golden or
bench_kiln change.

Usage (every NOTES table prints the command that regenerates it):
  python3 tools/probe_speed26.py --fixtures        tests/probes/speed26 pins
  python3 tools/probe_speed26.py --static          all twins, static tables
  python3 tools/probe_speed26.py --static --twin N one twin
  python3 tools/probe_speed26.py --splitcases      synthetic split-gate pins
  python3 tools/probe_speed26.py --splits          build + gate the split twins
(later phase tasks add --kernels / --leg-a / --attrib to this dispatch;
--static stays self-contained.)

Cause-class checklist (spec law 5): licm (loop-invariant constants and r9-base
addresses remade every pass), addr (addressing depth: extra add/mov feeding an
access base), mul (multiply/divide shapes), call (bl in the loop vs inline),
width_b/width_w (byte vs word access width), spill (spill/move density: push/
pop/mov/frame-slot traffic), tab (indexed table access shapes), branch (compare
and conditional-branch granularity). Shapes no seed class claims are
DISCOVERED_n with their differing lines quoted (NOTES appendix, spec law 5:
discovered classes are first-class results).

Tagging law: every instruction slot of a loop body gets exactly one tag
(licm/addr/mul/call/spill/tab/branch/guard/access/ctrl) or lands in the
residual pool; width_b/width_w additionally count every non-slot memory
access. Per-iteration instructions = slots inside the loop's curated back
edges minus slots inside another loop's edges. Guard = conditional branch into
the kiln raise stub (addw rX, r9, #msg within 3 lines of the target): a seed
checklist miss, so it lands as a DISCOVERED class.

Loop rows are curated per face by back-edge address: if a rebuild moves the
code, the tool REFUSES with the edges it found (never a silent relabel).
"""
import glob
import hashlib
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
SCRATCH = os.path.join(ROOT, 'build', 'kb26')
FIXDIR = os.path.join(ROOT, 'tests', 'probes', 'speed26')
OBJDUMP = os.path.join(ROOT, 'build', 'host', 'objdump')
REGEN_STATIC = 'python3 tools/probe_speed26.py --static'
REGEN_FIX = 'python3 tools/probe_speed26.py --fixtures'

CLASSES = ['licm', 'addr', 'mul', 'call', 'width_b', 'width_w', 'spill', 'tab', 'branch']
DISCOVER_MIN = 3         # residual lines one side must out-carry to name a class
LINE = re.compile(r'^ *([0-9a-f]+):\t([0-9a-f]{4}(?: [0-9a-f]{4})?) *\t(\S+)(?:\t(.*))?$')
BR_MN = re.compile(r'^b(al|cc|cs|eq|ge|gt|hi|le|lo|ls|lt|mi|ne|pl|vc|vs)?(\.w|\.n)?$')
UNCOND_B = re.compile(r'^b(\.w|\.n)?$')
MOV_MN = ('mov', 'movs', 'mov.w', 'movs.w')
MOV_IMM = MOV_MN + ('movw', 'movt')
ARITH_MN = ('add', 'adds', 'add.w', 'adds.w', 'addw', 'sub', 'subs', 'sub.w', 'subs.w', 'subw')
MUL_MN = ('mul', 'muls', 'mul.w', 'muls.w', 'mla', 'mls', 'udiv', 'sdiv')
BYTE_MN = ('ldrb', 'ldrb.w', 'ldrsb', 'ldrsb.w', 'strb', 'strb.w')
MEM_RE = re.compile(r'\[([a-z0-9]+)(?:, ?(?:#-?\d+|([a-z0-9]+)(?:, lsl #\d+)?))?(?:, #-?\d+)?\]')
REG_RE = re.compile(r'^(?:r\d+|sl|fp|ip)$')


def fail(msg):
    print('probe_speed26: ' + msg)
    sys.exit(1)


def sha_of(path):
    with open(path, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


# ---------------------------------------------------------------- disassembly
def parse_lines(text):
    """Objdump listing lines (our own format, GNU column noise dropped)."""
    ins = []
    for l in text.splitlines():
        m = LINE.match(l)
        if not m:
            continue
        ops = re.sub(r'\s*<[^<>]*>$', '', m.group(4) or '')
        ins.append({'addr': int(m.group(1), 16), 'mn': m.group(3), 'ops': ops, 'raw': l})
    return ins


def disasm(path):
    if not os.path.exists(OBJDUMP):
        fail('missing %s (run make)' % os.path.relpath(OBJDUMP, ROOT))
    r = subprocess.run([OBJDUMP, path], capture_output=True, text=True)
    if r.returncode != 0:
        fail('objdump %s: %s' % (path, (r.stdout + r.stderr).strip()[:200]))
    return parse_lines(r.stdout)


def branch_target(ins):
    """The 0x.. target of a plain/conditional b (never bl/bx), or None."""
    if ins['mn'] in ('bl', 'bx') or not BR_MN.match(ins['mn']):
        return None
    m = re.match(r'^0x([0-9a-f]+)$', ins['ops'])
    return int(m.group(1), 16) if m else None


def find_edges(ins):
    """Back-edge (head, tail) address pairs, an unconditional loop-closer or
    a conditional exit check that jumps below itself."""
    at = {x['addr'] for x in ins}
    return [(t, x['addr']) for x in ins
            for t in [branch_target(x)]
            if t is not None and t <= x['addr'] and t in at]


def body_of(ins, lo, hi):
    return [x for x in ins if lo <= x['addr'] <= hi]


def span_t(edges):
    return min(h for h, _ in edges), max(t for _, t in edges)


def span(edges):
    lo, hi = span_t(edges)
    return '0x%x..0x%x' % (lo, hi)


# ---------------------------------------------------------------- classification
def mem_access(ins):
    """(base, index, is_byte) for a load/store line, or None."""
    if not re.match(r'^(ldr|str)', ins['mn']):
        return None
    m = MEM_RE.search(ins['ops'])
    if not m:
        return None
    return m.group(1), m.group(2), ins['mn'] in BYTE_MN


def def_of(body, idx, reg):
    """Index of the last write to reg before body[idx] (in-body only), or None."""
    for j in range(idx - 1, -1, -1):
        d = body[j]
        if d['mn'] == 'pop' and re.search(r'\b%s\b' % re.escape(reg), d['ops']):
            return j
        if not d['ops'] or d['mn'] in ('push', 'cmp', 'tst', 'b', 'bl', 'bx') \
                or d['mn'].startswith('b') and BR_MN.match(d['mn']):
            continue
        dst = d['ops'].split(',')[0].strip()
        if dst == reg and REG_RE.match(dst):
            return j
    return None


def stub_guard(order, at, target):
    """kiln raise-stub signature: addw rX, r9, #msg (the trap line's message
    pointer) within the first 3 instructions AT the target. Lines beyond a
    12-byte address gap are a different block, not the branch's target body."""
    if target not in at:
        return False
    for x in order[at[target]:at[target] + 3]:
        if x['addr'] > target + 12:
            break
        if re.match(r'^addw r\d+, r9, #', '%s %s' % (x['mn'], x['ops'])):
            return True
    return False


def tally(body, order, at, lo, hi):
    """Tag every body slot; return (class counts, guard count, residual lines)."""
    cnt = dict.fromkeys(CLASSES, 0)
    tag = [None] * len(body)
    guard = []

    # pass A: control flow, guards (before their feeder cmps read as branch)
    for i, x in enumerate(body):
        if x['mn'] in ('bl', 'blx'):
            tag[i] = 'call'
            cnt['call'] += 1
            continue
        t = branch_target(x)
        if t is None:
            continue
        if lo <= t <= hi:
            tag[i] = 'ctrl'
        elif UNCOND_B.match(x['mn']):
            tag[i] = 'ctrl'
        elif stub_guard(order, at, t):
            tag[i] = 'guard'
            guard.append(x['addr'])
            for j in range(i - 1, -1, -1):
                if tag[j] is None and body[j]['mn'] in ('cmp', 'tst'):
                    tag[j] = 'guard'
                    guard.append(body[j]['addr'])
                    break
        else:
            tag[i] = 'branch'
            cnt['branch'] += 1

    # pass B: simple instruction shapes
    for i, x in enumerate(body):
        if tag[i]:
            continue
        src = re.sub(r'^\S+?, ', '', x['ops'])
        if x['mn'] in ('movw', 'movt') or x['mn'] in MOV_MN and '#' in x['ops']:
            tag[i] = 'licm'
            cnt['licm'] += 1
        elif x['mn'] in ARITH_MN and re.search(r'r9, #|r9$', src):
            tag[i] = 'licm'                       # r9 is the data base: invariant
            cnt['licm'] += 1
        elif x['mn'] in ('push', 'pop'):
            tag[i] = 'spill'
            cnt['spill'] += 1
        elif x['mn'] in ARITH_MN and re.search(r'\b(?:r7|sp), #', src):
            tag[i] = 'spill'                      # frame-slot address math
            cnt['spill'] += 1
        elif x['mn'] in MUL_MN:
            tag[i] = 'mul'
            cnt['mul'] += 1
        elif x['mn'] in ('cmp', 'tst'):
            tag[i] = 'branch'
            cnt['branch'] += 1

    # pass C: memory accesses - frame-slot traffic is spill, the rest tab/width
    accesses = []
    for i, x in enumerate(body):
        if tag[i]:
            continue
        mem = mem_access(x)
        if mem is None:
            continue
        base, index, is_byte = mem
        d = def_of(body, i, base)
        slot = base in ('r7', 'sp') or d is not None and (
            body[d]['mn'] == 'pop'
            or re.search(r'\b(?:r7|sp), #', re.sub(r'^\S+?, ', '', body[d]['ops'])))
        if slot:
            tag[i] = 'spill'
            cnt['spill'] += 1
            continue
        tag[i] = 'tab' if index else 'access'
        if index:
            cnt['tab'] += 1
        cnt['width_b' if is_byte else 'width_w'] += 1
        accesses.append((i, base))

    # pass D: addressing depth - an in-loop add/mov feeding an access base
    for i, base in accesses:
        d = def_of(body, i, base)
        if d is not None and tag[d] is None and body[d]['mn'] in ARITH_MN + MOV_MN:
            tag[d] = 'addr'
            cnt['addr'] += 1

    # pass E: leftover register-to-register moves are move density
    for i, x in enumerate(body):
        if tag[i] is None and x['mn'] in MOV_MN and '#' not in x['ops']:
            tag[i] = 'spill'
            cnt['spill'] += 1
    grows = [x for x in body if x['addr'] in guard]
    return cnt, grows, [x for i, x in enumerate(body) if tag[i] is None]


def classify_pair(kiln, cc, ke, ce):
    """Seed class rows (name, kiln_n, cc_n) plus discovered rows
    (signature, kiln_n, cc_n, evidence lines, description)."""
    klo, khi = span_t(ke)
    clo, cchi = span_t(ce)
    kb, cb = body_of(kiln, klo, khi), body_of(cc, clo, cchi)
    ko = {x['addr']: i for i, x in enumerate(kiln)}
    co = {x['addr']: i for i, x in enumerate(cc)}
    kc, kg, kres = tally(kb, kiln, ko, klo, khi)
    cc_, cg, cres = tally(cb, cc, co, clo, cchi)
    rows = [(n, kc[n], cc_[n]) for n in CLASSES if kc[n] != cc_[n]]
    disc = []
    if len(kg) != len(cg):
        disc.append(('guard', len(kg), len(cg), (kg if len(kg) > len(cg) else cg),
                     'bounds trap guard run every pass (cmp + b.cc into the raise stub)'))
    if abs(len(kres) - len(cres)) >= DISCOVER_MIN:
        side = kres if len(kres) > len(cres) else cres
        mns = sorted({x['mn'] for x in side})
        disc.append(('residual', len(kres), len(cres), side,
                     'residual shapes: ' + ' '.join(mns)))
    return rows, disc


# ------------------------------------------------------------------ row print
def fmt_class(name, k, c):
    d = k - c
    return '%s %d/%d +%d' % (name, k, c, d) if d > 0 else '%s %d/%d %d' % (name, k, c, d)


def row_text(name, trip, kspan, kit, cspan, cit, cls_str):
    return 'loop %-9s trip %-44s kiln %-13s %4s  cc %-13s %4s  %s' % (
        name, trip, kspan, kit if kit is not None else '-', cspan,
        cit if cit is not None else '-', cls_str)


# ---------------------------------------------------------------- fixtures
def fixture_row(n, kiln, cc, disc_log):
    ke, ce = find_edges(kiln), find_edges(cc)
    if len(ke) != 1 or len(ce) != 1:
        return 'fixtures pin exactly one back edge per side (got %d/%d)' % (len(ke), len(ce))
    rows, disc = classify_pair(kiln, cc, ke, ce)
    for sig, k, c, lines, desc in disc:
        name = disc_log.setdefault(sig, 'DISCOVERED_%d' % (len(disc_log) + 1))
        rows.append((name, k, c))
    cls = ' '.join(fmt_class(*r) for r in rows)
    return '%s kiln %s %d cc %s %d %s' % (
        n, span(ke), len(body_of(kiln, *span_t(ke))),
        span(ce), len(body_of(cc, *span_t(ce))), cls)


def run_fixtures():
    names = sorted(os.path.basename(p)[:-7] for p in glob.glob(os.path.join(FIXDIR, '*_kiln.s')))
    if not names:
        fail('no fixtures in %s' % os.path.relpath(FIXDIR, ROOT))
    disc_log = {}
    npass = 0
    for n in names:
        kiln = parse_lines(open(os.path.join(FIXDIR, n + '_kiln.s')).read())
        cc = parse_lines(open(os.path.join(FIXDIR, n + '_cc.s')).read())
        want = open(os.path.join(FIXDIR, n + '.expect')).read().strip()
        got = fixture_row(n, kiln, cc, disc_log)
        if got == want:
            npass += 1
            print('%-9s PASS %s' % (n, got))
        else:
            print('%-9s FAIL got  %s' % (n, got))
            print('%-9s      want %s' % ('', want))
    print('fixtures: %d/%d PASS' % (npass, len(names)))
    return 0 if npass == len(names) else 1


# ------------------------------------------------------------------ split gate
# Instrument 2's honesty machinery (spec Method 2, plan Review Focus 1/2 and
# the coarse-phase rule for instrumentation). Three gates, pinned synthetically
# in tests/probes/speed26/splitcases/ before any of them worked:
#
#   digest: a split twin whose check line differs from the reference twin is
#     REFUSED - nonzero exit, refusal line, manifest entry refused and not
#     consumable. A split twin whose phase lines do not sum to its own time
#     line is the instrument lying about arithmetic: same refusal (kind sums).
#   overhead: phase totals vs the unmodified twin's same-face time, deviation
#     = round(|sum-unmod| x 100 / unmod); >5% prints OVERHEAD <twin> <pct> and
#     marks the twin SUSPECT; <=5% is within noise. unmod <= 0 (a 0 ms run,
#     qemu-smoke territory) SKIPs the check - no pct exists against 0.
#   coarse: a phase may only wrap a WHOLE loop from the Task 0 map. The wrap
#     anchor must match exactly one source line, that line must be a loop
#     header (while/for), and the wrapped span must close as one braced block
#     or one statement. A phase anchored inside a loop body would call
#     millis() per iteration and price the instrument, not the loop: refused
#     at generation. Nested phases must nest: a claimed parent inside its
#     claimed child is refused.
SPLITCASES = os.path.join(FIXDIR, 'splitcases')
SPLITDIR = os.path.join(SCRATCH, 'split')
REGEN_CASES = 'python3 tools/probe_speed26.py --splitcases'
TIME_RE = re.compile(r'^time (-?\d+)$')
BAND_RE = re.compile(r'^time ([a-z_0-9]+) (-?\d+)$')
LOOP_HDR = re.compile(r'^(while|for)\b')


def strip_comment(line):
    """Source line with its trailing comment dropped (// for C, # for kiln)."""
    out = re.split(r'//|#', line)[0].rstrip()
    return out


def parse_run(out):
    """(check_lines, win, bands) from a split twin's stdout lines."""
    checks = [l for l in out if l.startswith('check')]
    win = None
    bands = []
    for l in out:
        m = TIME_RE.match(l)
        if m and win is None:
            win = int(m.group(1))
            continue
        m = BAND_RE.match(l)
        if m:
            bands.append((m.group(1), int(m.group(2))))
    return checks, win, bands


def gate_digest(name, checks, want):
    if checks != [want]:
        got = checks[0] if checks else 'MISSING'
        return 'REFUSED digest %s got %s want %s entry refused consumable no' % (
            name, got, want)
    return None


def gate_sums(name, win, bands):
    if win is None:
        return 'REFUSED time %s no time line entry refused consumable no' % name
    s = sum(ms for _, ms in bands)
    if s != win:
        return 'REFUSED sums %s phases %d win %d entry refused consumable no' % (
            name, s, win)
    return None


def gate_overhead(twin, total, unmod):
    """RF-2 law: the split totals must reproduce the unmodified twin's time.
    pct is the rounded |deviation| in percent (signed); strictly more than 5%
    is a named OVERHEAD row and marks the twin SUSPECT. A 0 ms unmodified run
    (qemu-smoke territory) has no pct and SKIPs: the card leg is where this
    gate bites."""
    if unmod <= 0:
        return 'SKIP %s unmod %d' % (twin, unmod), False
    d = total - unmod
    pct = (abs(d) * 200 + unmod) // (2 * unmod)      # round-half-up on |dev|
    if d < 0:
        pct = -pct
    if abs(pct) > 5:
        return 'OVERHEAD %s %d SUSPECT' % (twin, pct), True
    return 'OK %s sum %d unmod %d pct %d' % (twin, total, unmod, pct), False


def find_loop_wrap(lines, anchor, pname):
    """Span (lo, hi) of the WHOLE loop whose header line matches anchor, or a
    REFUSED coarse message. Whole-loop means: unique header line, while/for,
    one balanced braced block or one line-ending statement."""
    bare = [strip_comment(l).strip() for l in lines]
    hits = [i for i, l in enumerate(bare) if l == anchor.strip()]
    if not hits:
        return None, 'REFUSED coarse %s anchor not found' % pname
    if len(hits) > 1:
        return None, 'REFUSED coarse %s anchor matches %d lines (not unique)' % (
            pname, len(hits))
    i = hits[0]
    if not LOOP_HDR.match(bare[i]):
        return None, ('REFUSED coarse %s anchor is not a whole-loop header '
                      '(fine-grained phase)' % pname)
    depth = 0
    for j in range(i, len(lines)):
        s = strip_comment(lines[j])
        depth += s.count('{') - s.count('}')
        if depth == 0 and j > i:
            return (i, j), None
        if depth == 0 and j == i and s.endswith('}'):
            return (i, j), None
        if depth == 0 and j == i and s.endswith(';'):
            return (i, j), None
        if depth < 0:
            break
    return None, 'REFUSED coarse %s loop never closes' % pname


def gate_tree(pspan, cspan, pname, cname):
    if pspan[0] <= cspan[0] and cspan[1] <= pspan[1] and pspan != cspan:
        return None
    return 'REFUSED coarse %s parent %d-%d inside child %d-%d' % (
        pname, pspan[0], pspan[1], cspan[0], cspan[1])


def splitcase_run(case):
    """Verdict line for one synthetic case (see tests/probes/speed26/splitcases/)."""
    kind = case['kind']
    if kind == 'digest':
        name = '%s_%s' % (case['twin'], case['face'])
        checks, win, bands = parse_run(case['output'])
        why = gate_digest(name, checks, case['want']) or gate_sums(name, win, bands)
        if why:
            return why
        return 'ACCEPT %s %s win %d sum %d bands %s' % (
            name, checks[0], win, sum(ms for _, ms in bands),
            ' '.join(n for n, _ in bands))
    if kind == 'overhead':
        line, _ = gate_overhead(case['twin'], case['sum'], case['unmod'])
        return line
    if kind == 'coarse':
        pspan, why = find_loop_wrap(case['source'], case['anchor'], case['phase'])
        if why:
            return why
        if 'child_anchor' in case:
            cspan, why = find_loop_wrap(case['source'], case['child_anchor'],
                                        case['child'])
            if why:
                return why
            why = gate_tree(pspan, cspan, case['phase'], case['child'])
            if why:
                return why
            return 'TREE %s contains %s' % (case['phase'], case['child'])
        return 'WRAPS %s lines %d-%d' % (case['phase'], pspan[0], pspan[1])
    return 'REFUSED case %s unknown kind %s' % (case['name'], kind)


def run_splitcases():
    import json
    import glob as gl
    paths = sorted(gl.glob(os.path.join(SPLITCASES, '*.json')))
    if not paths:
        fail('no splitcases in %s' % os.path.relpath(SPLITCASES, ROOT))
    npass = 0
    for p in paths:
        name = os.path.basename(p)[:-5]
        want = open(p[:-5] + '.expect').read().strip()
        got = splitcase_run(json.load(open(p)))
        if got == want:
            npass += 1
            print('%-16s PASS %s' % (name, got))
        else:
            print('%-16s FAIL got  %s' % (name, got))
            print('%-16s      want %s' % ('', want))
    print('splitcases: %d/%d PASS' % (npass, len(paths)))
    return 0 if npass == len(paths) else 1


def run_splits(twins):
    fail('--splits: the split harness is not implemented yet')


# -------------------------------------------------------------------- static
# Curated hot loops per twin, from reading the twin sources next to the two
# -O faces. An edge is (head, tail): tail is the branch instruction address,
# head the target. Trip counts come from the sources: outer loops state the
# PASSES constant, data-shaped loops say per-byte or per-word with the source
# line. Nothing here claims time or cycles (PRICE LAW).
LOOPS = {
    'checksum': [
        ('passes', 'C=2000 (checksum.c:31)',
         'k', [(0xaa4, 0xb4a)], 'c', [(0xde, 0x134)]),
        ('roll', 'per-byte (checksum.c:32)',
         'k', [(0xac0, 0xb30)], 'c', [(0xee, 0x100), (0xfa, 0x12a)]),
    ],
    'linecount': [
        ('passes', 'C=900 (linecount.c:29)',
         'k', [(0xac4, 0xc4e)], 'c', [(0xe6, 0x1b8)]),
        ('scan', 'per-byte (linecount.c:31)',
         'k', [(0xb00, 0xc34)],
         'c', [(0x106, 0x11a), (0x114, 0x198), (0x114, 0x1a0), (0x114, 0x1ae)]),
    ],
    'hexfmt': [
        ('passes', 'C=300 (hexfmt.c:35)',
         'k', [(0xd38, 0x1026)], 'c', [(0x206, 0x37e)]),
        ('fmt', 'per-byte (hexfmt.c:37)',
         'k', [(0xd64, 0x100c)],
         'c', [(0x21e, 0x230), (0x22a, 0x36c), (0x22a, 0x374)]),
    ],
    'wordfreq': [
        ('passes', 'C=300 (wordfreq.c:38)',
         'k', [(0xcec, 0x10b4)], 'c', [(0x156, 0x30e)]),
        ('cntinit', 'nt resets per pass (wordfreq.c:39)',
         'k', [(0xd08, 0xd50)], 'c', [(0x166, 0x17a), (0x174, 0x192)]),
        ('scan', 'per-byte (wordfreq.c:41)',
         'k', [(0xd60, 0xe2e), (0xd60, 0x109a)],
         'c', [(0x19a, 0x214), (0x19a, 0x304)]),
        ('table', 'nt slots per scan byte (wordfreq.c:52)',
         'k', [(0xe3e, 0xf0c)], 'c', [(0x21c, 0x250)]),
        ('match', 'per matched byte (wordfreq.c:55)',
         'k', [(0xf2c, 0x108a)],
         'c', [(0x25e, 0x272), (0x26c, 0x288), (0x26c, 0x2d4), (0x26c, 0x2fc)]),
        ('cntadd', 'per full match (wordfreq.c:57)',
         'k', [(0xf70, 0x100c)], 'c', [(0x290, 0x2ca)]),
    ],
    'argwalk': [
        ('argv', 'C=250000 (argwalk.c:38)',
         'k', [(0xb2c, 0xf1a), (0xb4c, 0xf00)], 'c', [(0x278, 0x416)]),
        ('isweep', 'words x passes (argwalk.c:39)',
         'k', None, 'c', [(0x28c, 0x2a0)]),
        ('argcopy', 'per word, kiln copies each argv word (argwalk.kiln)',
         'k', [(0xb86, 0xbb2), (0xbbc, 0xbd2)], 'c', None),
        ('strlen', 'per word (argwalk.c:42)',
         'k', None, 'c', [(0x2b2, 0x2c4)]),
        ('opt6', 'NT slots per word (argwalk.c:44)',
         'k', [(0xc44, 0xd84)],
         'c', [(0x29a, 0x2ea), (0x29a, 0x378), (0x29a, 0x38e), (0x29a, 0x3a4),
               (0x29a, 0x40c)]),
        ('strcmp', 'per compared byte (argwalk.c:47)',
         'k', [(0xc94, 0xd22)],
         'c', [(0x2e2, 0x2f8), (0x2f2, 0x30a), (0x2f2, 0x34e), (0x2f2, 0x36c),
               (0x312, 0x344)]),
        ('atoi', 'per digit-leading word (argwalk.c:54)',
         'k', [(0xe20, 0xebe)], 'c', [(0x3b4, 0x3f0)]),
    ],
}

# Back edges that sit outside every named loop, curated per face with a kind:
# runtime = linked helper region below wmain; setup = runs before t0=millis();
# output = the check/time prints after the timed window. An edge that shows up
# but is not listed here fails the run, so stale curation cannot pass quietly.
UNTRACKED = {
    ('checksum', 'c'): [((0x56, 0x9a), 'setup')],
    ('checksum', 'k'): [
        ((0xee, 0x104), 'runtime'), ((0x1aa, 0x1c0), 'runtime'),
        ((0x1fc, 0x236), 'runtime'), ((0x28e, 0x2a4), 'runtime'),
        ((0x23a, 0x30c), 'runtime'), ((0x4d0, 0x4e6), 'runtime'),
        ((0x47e, 0x542), 'runtime'), ((0x434, 0x5aa), 'runtime'),
        ((0x852, 0x85e), 'runtime'), ((0x88c, 0x898), 'runtime'),
        ((0x966, 0x9d0), 'setup'), ((0x8ee, 0xa00), 'setup'),
        ((0x8ee, 0xa4a), 'setup'),
        ((0xdae, 0xdda), 'output'), ((0xde4, 0xdfa), 'output'),
        ((0xe52, 0xe68), 'output')],
    ('linecount', 'c'): [((0x58, 0xa4), 'setup')],
    ('linecount', 'k'): [
        ((0xee, 0x104), 'runtime'), ((0x1aa, 0x1c0), 'runtime'),
        ((0x1fc, 0x236), 'runtime'), ((0x28e, 0x2a4), 'runtime'),
        ((0x23a, 0x30c), 'runtime'), ((0x4d0, 0x4e6), 'runtime'),
        ((0x47e, 0x542), 'runtime'), ((0x434, 0x5aa), 'runtime'),
        ((0x852, 0x85e), 'runtime'), ((0x88c, 0x898), 'runtime'),
        ((0x966, 0x9d0), 'setup'), ((0x8ee, 0xa00), 'setup'),
        ((0x8ee, 0xa4a), 'setup'),
        ((0xf1e, 0xf4a), 'output'), ((0xf54, 0xf6a), 'output'),
        ((0xfc2, 0xfd8), 'output')],
    ('hexfmt', 'c'): [((0x176, 0x1c4), 'setup')],
    ('hexfmt', 'k'): [
        ((0xee, 0x104), 'runtime'), ((0x1aa, 0x1c0), 'runtime'),
        ((0x1fc, 0x236), 'runtime'), ((0x28e, 0x2a4), 'runtime'),
        ((0x23a, 0x30c), 'runtime'), ((0x4d0, 0x4e6), 'runtime'),
        ((0x47e, 0x542), 'runtime'), ((0x434, 0x5aa), 'runtime'),
        ((0x852, 0x85e), 'runtime'), ((0x88c, 0x898), 'runtime'),
        ((0x8c6, 0x8d2), 'runtime'), ((0x900, 0x90c), 'runtime'),
        ((0xbfa, 0xc64), 'setup'), ((0xb82, 0xc94), 'setup'),
        ((0xb82, 0xcde), 'setup'),
        ((0x1332, 0x135e), 'output'), ((0x1368, 0x137e), 'output'),
        ((0x13d6, 0x13ec), 'output')],
    ('wordfreq', 'c'): [
        ((0x32, 0x46), 'runtime'), ((0x4e, 0x6e), 'runtime'),
        ((0x40, 0x82), 'runtime'), ((0xc8, 0x114), 'setup'),
        ((0x31c, 0x32e), 'output'), ((0x32a, 0x35e), 'output')],
    ('wordfreq', 'k'): [
        ((0xee, 0x104), 'runtime'), ((0x1aa, 0x1c0), 'runtime'),
        ((0x1fc, 0x236), 'runtime'), ((0x28e, 0x2a4), 'runtime'),
        ((0x23a, 0x30c), 'runtime'), ((0x4d0, 0x4e6), 'runtime'),
        ((0x47e, 0x542), 'runtime'), ((0x434, 0x5aa), 'runtime'),
        ((0x88c, 0x898), 'runtime'), ((0x8c6, 0x8d2), 'runtime'),
        ((0x900, 0x90c), 'runtime'), ((0x93a, 0x946), 'runtime'),
        ((0x974, 0x980), 'runtime'), ((0x9ae, 0x9ba), 'runtime'),
        ((0x9da, 0xae4), 'setup'), ((0xa60, 0xac0), 'setup'),
        ((0xbae, 0xc18), 'setup'), ((0xb36, 0xc48), 'setup'),
        ((0xb36, 0xc92), 'setup'),
        ((0x10cc, 0x113c), 'output'), ((0x1496, 0x14c2), 'output'),
        ((0x14cc, 0x14e2), 'output'), ((0x153a, 0x1550), 'output')],
    ('argwalk', 'c'): [],
    ('argwalk', 'k'): [
        ((0xee, 0x104), 'runtime'), ((0x1aa, 0x1c0), 'runtime'),
        ((0x1fc, 0x236), 'runtime'), ((0x28e, 0x2a4), 'runtime'),
        ((0x23a, 0x30c), 'runtime'), ((0x514, 0x520), 'runtime'),
        ((0x54e, 0x55a), 'runtime'), ((0x588, 0x594), 'runtime')],
}


def loop_range(edges):
    return min(h for h, t in edges), max(t for h, t in edges)


def per_iter_body(ins, edges, kids):
    """Slots inside the loop span minus slots owned by nested named loops."""
    lo, hi = loop_range(edges)
    return [x for x in ins if lo <= x['addr'] <= hi
            and not any(a <= x['addr'] <= b for a, b in kids)]


def validate_face(name, tag, ins, disc_ok=False):
    """Every back edge is either a named loop edge or curated untracked."""
    all_edges = find_edges(ins)
    named = {}
    kid_spans = []
    for entry in LOOPS[name]:
        edges = dict((entry[i], entry[i + 1]) for i in (2, 4)).get(tag)
        if edges:
            for e in edges:
                named.setdefault(e, entry[0])
            kid_spans.append((entry[0], loop_range(edges)))
    errs = []
    for e in named:
        if e not in all_edges:
            errs.append('%s_%s: named edge %s..%s is not a back edge on this face'
                        % (name, tag, hex(e[0]), hex(e[1])))
    for entry in LOOPS[name]:
        edges = dict((entry[i], entry[i + 1]) for i in (2, 4)).get(tag)
        if edges:
            kid_spans.append((entry[0], loop_range(edges)))
    for e in all_edges:
        if e in named:
            continue
        inside = None
        for lname, (lo, hi) in kid_spans:
            if lo <= e[0] <= hi and lo <= e[1] <= hi and (lo, hi) != loop_range([e]):
                inside = lname
                break
        if inside:
            errs.append('%s_%s: back edge %s..%s sits inside loop %s but is '
                        'not named' % (name, tag, hex(e[0]), hex(e[1]), inside))
        elif e not in dict(UNTRACKED[(name, tag)]):
            errs.append('%s_%s: untracked back edge %s..%s is not curated'
                        % (name, tag, hex(e[0]), hex(e[1])))
    if errs:
        for m in errs:
            print('ERROR ' + m)
        fail('stale curation in %s' % name)


def pair_diff(kiln, kb, klo, khi, cc, cb, clo, chi):
    ko = {x['addr']: i for i, x in enumerate(kiln)}
    co = {x['addr']: i for i, x in enumerate(cc)}
    kc, kg, kres = tally(kb, kiln, ko, klo, khi)
    cc_, cg, cres = tally(cb, cc, co, clo, chi)
    rows = [(n, kc[n], cc_[n]) for n in CLASSES if kc[n] != cc_[n]]
    disc = []
    if len(kg) != len(cg):
        disc.append(('guard', len(kg), len(cg), (kg if len(kg) > len(cg) else cg),
                     'bounds trap guard run every pass (cmp + b.cc into the '
                     'raise stub)'))
    if abs(len(kres) - len(cres)) >= DISCOVER_MIN:
        side = kres if len(kres) > len(cres) else cres
        mns = sorted({x['mn'] for x in side})
        disc.append(('residual', len(kres), len(cres), side,
                     'residual shapes: ' + ' '.join(mns)))
    return rows, disc


def run_static(twins):
    sys.path.insert(0, os.path.join(ROOT, 'tools'))
    import bench_kiln as bk
    names = twins or list(LOOPS)
    for n in names:
        if n not in LOOPS:
            fail('no curation for twin %s' % n)
    bk.build(names)
    print('regenerate: python3 tools/probe_speed26.py --static'
          + (' --twin %s' % twins[0] if twins and len(twins) == 1 else ''))
    print('compilers: cc %s  kiln %s' % (sha_of(bk.CC)[:12], sha_of(bk.KILN)[:12]))
    KBENCH = os.path.join(ROOT, 'build', 'kbench')
    for n in names:
        faces = {}
        for tag in ('k', 'c'):
            path = os.path.join(KBENCH, '%s_%s.bin' % (n, tag + 'o'))
            faces[tag] = (path, disasm(path))
        print('')
        print('twin %s  kiln_O %s %s  cc_O %s %s' % (
            n, os.path.basename(faces['k'][0]), sha_of(faces['k'][0])[:12],
            os.path.basename(faces['c'][0]), sha_of(faces['c'][0])[:12]))
        for tag in ('k', 'c'):
            validate_face(n, tag, faces[tag][1])
        ins_k, ins_c = faces['k'][1], faces['c'][1]
        disc_log = []
        for entry in LOOPS[n]:
            lname, trip = entry[0], entry[1]
            edges = dict((entry[i], entry[i + 1]) for i in (2, 4))
            ked, ced = edges['k'], edges['c']
            mine = {'k': ked, 'c': ced}
            kids = {'k': [], 'c': []}
            for e2 in LOOPS[n]:
                if e2 is entry:
                    continue
                e2d = dict((e2[i], e2[i + 1]) for i in (2, 4))
                for tag2 in ('k', 'c'):
                    if not e2d[tag2] or not mine[tag2]:
                        continue
                    lo2, hi2 = loop_range(e2d[tag2])
                    lo1, hi1 = loop_range(mine[tag2])
                    if (lo1, hi1) != (lo2, hi2) and lo1 <= lo2 and hi2 <= hi1:
                        kids[tag2].append((lo2, hi2))
            ktxt = ctxt = '-'
            cls = ''
            if ked:
                klo, khi = loop_range(ked)
                ktxt = '%s..%s %d' % (hex(klo), hex(khi),
                                      len(per_iter_body(ins_k, ked, kids['k'])))
            if ced:
                clo, chi = loop_range(ced)
                ctxt = '%s..%s %d' % (hex(clo), hex(chi),
                                      len(per_iter_body(ins_c, ced, kids['c'])))
            if ked and ced:
                kb = per_iter_body(ins_k, ked, kids['k'])
                cb = per_iter_body(ins_c, ced, kids['c'])
                klo, khi = loop_range(ked)
                clo, chi = loop_range(ced)
                rows, disc = pair_diff(ins_k, kb, klo, khi, ins_c, cb, clo, chi)
                parts = [fmt_class(*r) for r in rows]
                for sig, k, c, lines, desc in disc:
                    if sig not in [d[0] for d in disc_log]:
                        disc_log.append((sig, len(disc_log) + 1, desc, lname, lines))
                    nm = [d[1] for d in disc_log if d[0] == sig][0]
                    parts.append(fmt_class('DISCOVERED_%d' % nm, k, c))
                cls = '  ' + ' '.join(parts) if parts else ''
            print('loop %-8s trip %-46s kiln %-18s cc %-18s%s'
                  % (lname, trip, ktxt, ctxt, cls))
        for tag in ('k', 'c'):
            for e, kind in UNTRACKED[(n, tag)]:
                n_ = sum(1 for x in faces[tag][1] if e[0] <= x['addr'] <= e[1])
                print('untracked %s_%s %s..%s %3d slots (%s, not attributed)'
                      % (n, tag + 'o', hex(e[0]), hex(e[1]), n_, kind))
        for sig, num, desc, lname, lines in disc_log:
            print('DISCOVERED_%d (first seen in loop %s): %s' % (num, lname, desc))
            for x in lines[:3]:
                print('    %s: %-8s %s' % (hex(x['addr']), x['mn'], x['ops']))
            if len(lines) > 3:
                print('    (+%d more)' % (len(lines) - 3))
    return 0


def main(argv):
    mode = None
    twin = None
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ('--static', '--fixtures', '--splitcases', '--splits'):
            mode = a
        elif a == '--twin' and i + 1 < len(argv):
            i += 1
            twin = argv[i]
        else:
            print(__doc__)
            return 2
        i += 1
    if mode == '--fixtures':
        return run_fixtures()
    if mode == '--static':
        run_static([twin] if twin else None)
        return 0
    if mode == '--splitcases':
        return run_splitcases()
    if mode == '--splits':
        run_splits([twin] if twin else None)
        return 0
    print(__doc__)
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
