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
  python3 tools/probe_speed26.py --kernels         microkernel corpus + parity
  python3 tools/probe_speed26.py --leg-a [--dry]   LEG A session runner (dry:
                                                   fake runner, no board)
  python3 tools/probe_speed26.py --attrib [--results F] [--journal F]
                              [--split-manifest F] [--kernel-manifest F]
                              the attribution matrix: kernel ms-per-iteration
                              x twin trip counts -> cause prices per twin,
                              vs the phase-split deltas (Task 3)
  python3 tools/probe_speed26.py --attribcases    synthetic attrib pins
                              (tests/probes/speed26/attribcases, no board)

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
import shutil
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
    12-byte address gap are a different block, not the branch's target body.
    Independent of tools/fingerprint_traps25.py's trap-site recognizer (a
    frozen phase-25 tool): same stub shape, separate code on purpose."""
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


# ------------------------------------------------------------ split generation
# Instrument 2 (spec Method 2): mechanically instrumented scratch copies of
# the twins. A phase wraps a WHOLE hot loop from the Task 0 map (coarse rule)
# with one temp = millis() before the loop and one accumulate after it; a
# loop that runs W times per run costs 2W millis() calls, so the wrapped set
# stays shallow (a grandchild-of-the-main-loop wrap would call millis() per
# token per pass and price the instrument, not the loop; those loops ride in
# their ancestor's band). Bands partition the twin's own time line EXACTLY:
# leaf loops print their own totals, a parent with wrapped children prints
# <parent>_net (parent total minus children), and outside = time - root, so
# sum(bands) == time by arithmetic and any difference is the instrument
# lying (gate: sums). Nothing here claims a price: qemu is smoke, the card
# times (CARD LAW, Task 4).
#
# (band name, source anchor = stripped comment-free loop header, parent,
#  wraps per run) per twin and dialect; the anchor set is fixed and refuses
# when a source moves. wraps comes from the Task 0 trip labels.
SPLITS = {
    'checksum': {
        'c': [('passes', 'while (p < PASSES) {', None, 1),
              ('roll', 'for (k = 0; k < n; k++) h = (h * 31 + txt[k]) % MOD;',
               'passes', 2000)],
        'k': [('passes', 'while (p < 2000) {', None, 1),
              ('roll', 'while (k < n) { h = (h * 31 + txt[k]) % 1000003; k = k + 1; }',
               'passes', 2000)],
    },
    'linecount': {
        'c': [('passes', 'while (p < PASSES) {', None, 1),
              ('scan', 'for (k = 0; k < n; k++) {', 'passes', 900)],
        'k': [('passes', 'while (p < 900) {', None, 1),
              ('scan', 'while (k < n) {', 'passes', 900)],
    },
    'hexfmt': {
        'c': [('passes', 'while (p < PASSES) {', None, 1),
              ('fmt', 'for (i = 0; i < n; i++) {', 'passes', 300)],
        'k': [('passes', 'while (p < 300) {', None, 1),
              ('fmt', 'while (i < n) {', 'passes', 300)],
    },
    'wordfreq': {
        'c': [('passes', 'while (p < PASSES) {', None, 1),
              ('cntinit', 'for (k = 0; k < nt; k++) cnt[k] = 0;', 'passes', 300),
              ('scan', 'while (i < n) {', 'passes', 300)],
        'k': [('passes', 'while (p < 300) {', None, 1),
              ('cntinit', 'while (z < nt) { cnt[z] = 0; z = z + 1; }', 'passes', 300),
              ('scan', 'while (a < n) {', 'passes', 300)],
    },
    'argwalk': {
        # argv only, deliberately. The i-sweep loop runs PASSES=250000 times
        # per run, and every wrap pair costs two millis() calls: at the ~2us
        # per call the qemu smoke measured (argwalk faces ran +18% to +69%
        # over the unmodified twin with isweep wrapped, argv_net swelled to
        # exactly the predicted wrap cost), the split twin would blow the 5%
        # overhead budget on the card too, and SUSPECT is worse than no split.
        # The loops deeper inside (opt6, strcmp, atoi, strlen, argcopy) are
        # entered per word (>=7 x 250000): un-instrumentable by budget. The
        # argwalk gap gets localized by the microkernels (instrument 3), not
        # by splits; its argv vs outside split still prices how much of the
        # window is outside the sweep (setup + prints).
        'c': [('argv', 'while (p < PASSES) {', None, 1)],
        'k': [('argv', 'while (p < 250000) {', None, 1)],
    },
}
DECL = {   # (declaration anchor, timed-window print anchor) per dialect
    'c': ('int main(int argc, char **argv) {', 'printf("time %d\\n", millis() - t0);'),
    'k': ('let t0 = millis();', 'put_int(millis() - t0);'),
}
FACES = {'c': (('c', []), ('co', ['-O'])), 'k': (('k', []), ('ko', ['-O']))}
SRC_EXT = {'c': 'c', 'k': 'kiln'}
REGEN_SPLITS = 'python3 tools/probe_speed26.py --splits'


class SplitRefuse(Exception):
    pass


def split_bands(loops):
    """(band, expression, wraps) rows: leaf loops, parents' _net bands,
    outside. sum of the expressions is pg_win by construction."""
    kids = {n: [m for (m, _, p, _) in loops if p == n] for (n, _, _, _) in loops}
    root = [n for (n, _, p, _) in loops if p is None]
    if len(root) != 1:
        raise SplitRefuse('phases need exactly one root loop, got %s' % root)
    bands = [(n, 'pg_' + n, w) for (n, _, _, w) in loops if not kids[n]]
    bands += [(n + '_net', 'pg_%s - (%s)' % (n, ' + '.join('pg_' + c for c in kids[n])), w)
              for (n, _, _, w) in loops if kids[n]]
    bands.append(('outside', 'pg_win - pg_' + root[0], 0))
    # the card prints one `time <band> <ms>` line per band and the LEG A
    # capture splits total from band on `^time (-?\d+)` vs `^time [A-Za-z_]
    # ...`: a digit-leading name would be read as the TOTAL (and a name
    # with a space or punctuation would die silently), so refuse it here,
    # at manifest build, not on the card.
    for b, _, _ in bands:
        if not re.fullmatch(r'[A-Za-z_]\w*', b):
            raise SplitRefuse('band name %r must be [A-Za-z_] followed by'
                              ' word characters (the time <band> line must'
                              ' not read as a total)' % b)
    return bands, root[0]


def gen_split(name, side):
    """Write build/kb26/split/{name}.{c,kiln} from the read-only twin plus the
    phase wraps; return (path, bands). SplitRefuse on anything stale or
    fine-grained (a coarse-rule refusal here is a manifest-refused face, never
    a silently relabeled one)."""
    src = os.path.join(ROOT, 'tests', 'kbench', '%s.%s' % (name, SRC_EXT[side]))
    text = open(src).read().splitlines()
    loops = SPLITS[name][side]
    spans = {}
    for (n, anchor, parent, _) in loops:
        span, why = find_loop_wrap(text, anchor, n)
        if why:
            raise SplitRefuse(why)
        spans[n] = span
    for (n, anchor, parent, _) in loops:
        if parent:
            why = gate_tree(spans[parent], spans[n], parent, n)
            if why:
                raise SplitRefuse(why)
    bands, root = split_bands(loops)
    decl_anchor, time_anchor = DECL[side]
    bare = [strip_comment(l).strip() for l in text]
    di = [i for i, l in enumerate(bare) if l == decl_anchor]
    ti = [i for i, l in enumerate(bare) if l == time_anchor]
    if len(di) != 1 or len(ti) != 1:
        raise SplitRefuse('declaration/timer anchors matched %d/%d lines in %s'
                          % (len(di), len(ti), os.path.basename(src)))
    di, ti = di[0], ti[0]
    band_after = ti if side == 'c' else ti + 1
    if side == 'k' and bare[band_after] != 'putchar(10);':
        raise SplitRefuse('time print shape changed in %s' % os.path.basename(src))
    names = [n for (n, _, _, _) in loops]
    ind = '  ' if side == 'c' else '    '
    before, after, ins_after = {}, {}, {}
    for (n, anchor, parent, _) in loops:
        i, j = spans[n]
        g = text[i][:len(text[i]) - len(text[i].lstrip())]
        before.setdefault(i, []).append(g + 'pg_t_%s = millis();' % n)
        after.setdefault(j, []).append(
            g + 'pg_v2 = millis() - pg_t_%s; pg_%s = pg_%s + pg_v2;' % (n, n, n))
    top = spans[root][0]
    if side == 'c':
        before[top].insert(0, '  pg_win = 0; pg_v = 0; pg_v2 = 0; '
                           + ' '.join('pg_%s = 0;' % n for n in names))
        ins_after[di] = ['  int pg_win; '
                         + ' '.join('int pg_%s; int pg_t_%s;' % (n, n) for n in names)
                         + ' int pg_v; int pg_v2;']
        band_fmt = lambda band, expr: ind + ('pg_v = %s; printf("time %s %%d\\n", pg_v);'
                                             % (expr, band))
    else:
        ins_after[di] = (['    let pg_win = 0;']
                         + ['    let pg_%s = 0;' % n for n in names]
                         + ['    let pg_t_%s = 0;' % n for n in names]
                         + ['    let pg_v = 0;', '    let pg_v2 = 0;'])
        band_fmt = lambda band, expr: ind + ('pg_v = %s; print("time %s "); put_int(pg_v); putchar(10);'
                                             % (expr, band))
    time_block = [text[ti][:len(text[ti]) - len(text[ti].lstrip())]
                  + 'pg_win = millis() - t0;',
                  text[ti].replace('millis() - t0', 'pg_win')]
    ins_after[band_after] = [band_fmt(band, expr) for band, expr, _ in bands]
    out = []
    for idx, line in enumerate(text):
        out.extend(before.get(idx, []))
        out.extend(time_block if idx == ti else [line])
        out.extend(after.get(idx, []))
        out.extend(ins_after.get(idx, []))
    os.makedirs(SPLITDIR, exist_ok=True)
    path = os.path.join(SPLITDIR, '%s.%s' % (name, SRC_EXT[side]))
    with open(path, 'w') as f:
        f.write('\n'.join(out) + '\n')
    return path, bands


def run_splits(twins):
    """Generate, build and gate the split twins, then smoke them under qemu
    once per face (digests asserted, times labeled SMOKE, nothing claimed)
    and write the manifest the LEG A journal keys on."""
    import json
    import bench_kiln as bk
    names = twins or sorted(SPLITS)
    for n in names:
        if n not in SPLITS:
            fail('no split phases curated for twin %s' % n)
    bk.check_fixture()
    ref = bk.build(names)                 # the five-face reference build, untouched
    cc_sha, kiln_sha = sha_of(bk.CC), sha_of(bk.KILN)
    print('regenerate: %s' % REGEN_SPLITS)
    print('compilers: cc %s  kiln %s' % (cc_sha[:12], kiln_sha[:12]))
    qroot = os.path.join(ROOT, 'root')
    stage = os.path.join(qroot, 'tmp', 'kb26')
    shutil.rmtree(stage, ignore_errors=True)
    os.makedirs(stage)
    shutil.copy(bk.FIXTURE, stage)
    entries = []
    twins_smoke = {}
    refused = 0
    try:
        for n in names:
            want = ref[n][0]
            print('SMOKE %s reference %s (gcc native)' % (n, want))
            gens, suspect = {}, False
            for side in ('c', 'k'):
                try:
                    gens[side] = gen_split(n, side)
                except SplitRefuse as e:
                    for face, _ in FACES[side]:
                        refused += 1
                        print('REFUSED generation %s_%s %s' % (n, face, e))
                        entries.append({'id': '%s_%s' % (n, face), 'twin': n,
                                        'face': face, 'kind': 'split',
                                        'status': 'refused',
                                        'refused': 'generation: %s' % e,
                                        'bin': None, 'bin_sha': None})
            for side in ('c', 'k'):
                if side not in gens:
                    continue
                spath, bands = gens[side]
                ktext = open(spath).read()
                lt2 = side == 'k' and 'argz(' in ktext
                for face, flags in FACES[side]:
                    eid = '%s_%s' % (n, face)
                    binp = os.path.join(SPLITDIR, '%s_%s.bin' % (n, face))
                    face_sha = cc_sha if side == 'c' else kiln_sha
                    if side == 'c':
                        cmd = [bk.CC] + flags + ['-I', os.path.join(ROOT, 'src', 'lib'),
                                                 '-o', binp, spath]
                    else:
                        libs = (['-lt2o'] if face == 'ko' else ['-lt2']) if lt2 else []
                        cmd = [bk.KILN] + flags + ['-o', binp, spath] + libs
                    r = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT)
                    if r.returncode:
                        refused += 1
                        why = 'build: %s' % (r.stdout + r.stderr).strip()[:160]
                        print('REFUSED %s %s' % (eid, why))
                        entries.append({'id': eid, 'twin': n, 'face': face,
                                        'kind': 'split', 'status': 'refused',
                                        'refused': why, 'bin': None, 'bin_sha': None})
                        continue
                    gargv = bk.argv_for(n, '/tmp/kb26/prose.txt')
                    out = qemu_out(binp, '/tmp/kb26/%s_%s.bin' % (n, face), gargv)
                    if out is None:
                        refused += 1
                        why = 'run: split twin exited nonzero'
                        print('REFUSED %s %s' % (eid, why))
                        entries.append({'id': eid, 'twin': n, 'face': face,
                                        'kind': 'split', 'status': 'refused',
                                        'refused': why, 'bin': os.path.relpath(binp, ROOT),
                                        'bin_sha': sha_of(binp)})
                        continue
                    checks, win, bs = parse_run(out)
                    why = gate_digest(eid, checks, want) or gate_sums(eid, win, bs)
                    if why:
                        refused += 1
                        print(why)
                        entries.append({'id': eid, 'twin': n, 'face': face,
                                        'kind': 'split', 'status': 'refused',
                                        'refused': 'gate: %s' % why,
                                        'bin': os.path.relpath(binp, ROOT),
                                        'bin_sha': sha_of(binp)})
                        continue
                    total = sum(ms for _, ms in bs)
                    unmod = unmod_time(n, face)
                    oh, susp = gate_overhead(eid, total, unmod)
                    suspect = suspect or susp
                    if susp:
                        print(oh)
                    print('SMOKE %s check ok time %d unmod %d sum %d pct %s'
                          % (eid, win, unmod, total, oh_pct(oh)))
                    for band, ms in bs:
                        print('SMOKE %s band %s %d' % (eid, band, ms))
                    entries.append({'id': eid, 'twin': n, 'face': face, 'kind': 'split',
                                    'status': 'ok', 'src': os.path.relpath(spath, ROOT),
                                    'bin': os.path.relpath(binp, ROOT),
                                    'bin_sha': sha_of(binp), 'face_sha': face_sha,
                                    'check': want,
                                    'phases': [{'band': b, 'wraps': w} for b, _, w in bands],
                                    'smoke': {'time': win, 'unmod': unmod,
                                              'bands': dict(bs), 'overhead': oh}})
            gb = gens['c'][1] if 'c' in gens else (gens['k'][1] if 'k' in gens else [])
            twins_smoke[n] = {'check': want,
                              'bands': [b for b, _, _ in gb],
                              'smoke_suspect_overhead': suspect}
    finally:
        shutil.rmtree(stage, ignore_errors=True)
    manifest = {'tool': REGEN_SPLITS,
                'compilers': {'cc': cc_sha, 'kiln': kiln_sha},
                'fixture_sha': sha_of(bk.FIXTURE),
                'twins': twins_smoke,
                'entries': entries}
    mpath = os.path.join(SPLITDIR, 'manifest.json')
    with open(mpath, 'w') as f:
        json.dump(manifest, f, indent=1, sort_keys=True)
        f.write('\n')
    print('manifest: %s (%d entries, %d refused)'
          % (os.path.relpath(mpath, ROOT), len(entries), refused))
    print('splits: digests asserted under qemu (SMOKE), no timings claimed - the card is the oracle (CARD LAW)')
    return 1 if refused else 0


def oh_pct(oh):
    """The pct token of a gate_overhead line (OK or OVERHEAD), skip if none."""
    t = oh.split()
    return t[7] if t[0] == 'OK' else (t[2] if t[0] == 'OVERHEAD' else 'skip')


def qemu_out(host_bin, guest, argv):
    """One qemu/host_linux run of a staged binary; stdout lines or None on a
    nonzero exit (the caller refuses, bench_kiln's gate spirit)."""
    import bench_kiln as bk
    shutil.copy(host_bin, os.path.join(ROOT, 'root', 'tmp', 'kb26'))
    r = subprocess.run(['qemu-arm', os.path.join(ROOT, 'host_linux'), '-r',
                        os.path.join(ROOT, 'root'), guest] + argv,
                       capture_output=True, text=True, timeout=600, cwd=ROOT)
    os.remove(os.path.join(ROOT, 'root', 'tmp', 'kb26', os.path.basename(host_bin)))
    return r.stdout.splitlines() if not r.returncode else None


def unmod_time(name, face):
    """The unmodified twin's time line once under qemu, the smoke totals
    cross-check's reference (the card session re-times it for real, Task 4)."""
    import bench_kiln as bk
    import re as _re
    binp = os.path.join(bk.WORK, '%s_%s.bin' % (name, face))
    out = qemu_out(binp, '/tmp/kb26/%s_%s.bin' % (name, face),
                   bk.argv_for(name, '/tmp/kb26/prose.txt'))
    if out is None:
        return -1
    for l in out:
        m = TIME_RE.match(l)
        if m:
            return int(m.group(1))
    return -1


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
        ('cntadd', 'per full match (wordfreq.c:56)',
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


# ------------------------------------------------------------------ kernels
# Instrument 3 (spec method): the microkernel corpus. tests/probes/speed26/
# kernels/ holds thirteen hand-derived kernels (K*.c + K*.kiln + K*.expect,
# the expects derived by kernels/derive.py BEFORE any build), plus two
# deliberately-broken mutant pairs under mutants/ that pin Review Focus 3:
# a dialect pair that does NOT do identical work is REFUSED into the corpus,
# never priced. Every kernel: same algorithm, same trip counts, one check
# digest across the gcc native referee and all four faces, and >= 100 ms of
# per-iteration work sized for a single run on silicon (kernel headers
# carry the arithmetic). The corpus never joins bench_kiln's twin set: it
# lives outside tests/kbench and this tool only READS bench_kiln's build
# path (PROBE-ONLY LAW).
KDIR = os.path.join(FIXDIR, 'kernels')
KOUT = os.path.join(SCRATCH, 'kernels')
BASEDIR = os.path.join(SCRATCH, 'legA', 'base')
REGEN_KERNELS = 'python3 tools/probe_speed26.py --kernels'
KERNEL_ARGV = ['x']          # one word after the program name: seed = 69
KCAL_ITERS = 100000000
KCAL_MODEL_DOC = 'cycles/iter = emitted instructions/iter + 1 (taken branch)'
# Curated countdown back-edge heads per optimized face (the --static
# curation law: a rebuild that moves the code makes kcal_model REFUSE, it
# cannot silently re-label). 2026-12-20 build: Kcal_co 0x36..0x42 (6 slots:
# cmp/beq/mov/subs/mov/b), Kcal_ko 0x528..0x54e (14 slots: the kiln -O
# countdown kept its counter in a stack slot - ldr/movw/cmp/beq/subs traffic
# around every decrement).
KCAL_HEADS = {'Kcal_co': 0x36, 'Kcal_ko': 0x528}


def kcal_model(name, path, iters):
    """Stamp Kcal's cycle model from ITS OWN emitted disassembly: the
    curated countdown back edge, its per-iteration instruction count, and
    cycles for the stated model (+1 taken-branch slot per iteration). The
    body must contain a subtract (the decrement) and a taken backward
    branch; anything else is a refusal, not a reinterpretation."""
    head = KCAL_HEADS[name]
    ins = disasm(path)
    edges = [(h, t) for (h, t) in find_edges(ins) if h == head]
    if len(edges) != 1:
        fail('Kcal model: %s has no single back edge at curated head 0x%x '
             '(-O shape moved, re-derive)' % (name, head))
    body = body_of(ins, edges[0][0], edges[0][1])
    if not [x for x in body if x['mn'] in ('sub', 'sub.w', 'subw', 'subs', 'subs.w')]:
        fail('Kcal model: %s loop %s has no subtract - not the countdown'
             % (name, span(edges)))
    instrs = len(body)
    return {'loop': span(edges), 'instrs_per_iter': instrs,
            'model': KCAL_MODEL_DOC, 'iters': iters,
            'cycles_model': (instrs + 1) * iters}


def gate_parity(name, builds, expect):
    """Review Focus 3 gate: REFUSE the kernel pair unless every built face
    AND the gcc native referee print one and the same check line, and that
    line equals the hand-derived .expect. Returns a refusal reason, or None
    for parity-clean. A mutant pair (expect 'refuse digest') is refused by
    exactly this gate - its reason names the mismatching builds."""
    if [b for b, v in builds.items() if not v]:
        return 'no check line from %s' % ','.join(sorted(
            b for b, v in builds.items() if not v))
    if len(set(builds.values())) > 1:
        return ('digest mismatch ' + ' '.join('%s %s' % (b, builds[b])
                                              for b in sorted(builds)))
    if not expect.startswith('refuse') and builds['native'] != expect:
        return 'digest %s != hand-derived expect %s' % (builds['native'], expect)
    return None


def run_kernels():
    """--kernels: build every kernel as five builds (gcc -O0 native parity
    referee + cc, cc -O, kiln, kiln -O), gate digest parity against the
    hand-derived expects, refuse the mutant pairs, stamp the Kcal cycle
    model from disassembly, build the LEG A baseline twins (unmodified,
    both optimized faces) read-only through bench_kiln, and write
    build/kb26/kernel-manifest.json for the LEG A journal."""
    import json
    import bench_kiln as bk
    cc_sha, kiln_sha = sha_of(bk.CC), sha_of(bk.KILN)
    print('regenerate: %s' % REGEN_KERNELS)
    print('compilers: cc %s  kiln %s' % (cc_sha[:12], kiln_sha[:12]))
    shutil.rmtree(KOUT, ignore_errors=True)
    os.makedirs(KOUT)
    stage = os.path.join(ROOT, 'root', 'tmp', 'kb26')
    shutil.rmtree(stage, ignore_errors=True)
    os.makedirs(stage)
    names = sorted(os.path.basename(p)[:-2] for p in glob.glob(os.path.join(KDIR, 'K*.c')))
    mutants = sorted(os.path.basename(p)[:-2] for p in glob.glob(os.path.join(KDIR, 'mutants', 'M*.c')))
    entries = []
    refused = 0
    fails = []
    kcal = {}

    def build_five(name, srcdir):
        builds = {}
        exe = os.path.join(KOUT, name + '.native')
        r = subprocess.run(['gcc', '-w', '-O0', '-include',
                            os.path.join(bk.BENCH, 'native.h'), '-o', exe,
                            os.path.join(srcdir, name + '.c')],
                           capture_output=True, text=True)
        if r.returncode:
            return None, 'build native: %s' % (r.stdout + r.stderr).strip()[:160]
        rr = subprocess.run([exe] + KERNEL_ARGV, capture_output=True,
                            text=True, timeout=600)
        cl = [l.strip() for l in rr.stdout.splitlines() if l.startswith('check')]
        if rr.returncode or len(cl) != 1:
            return None, 'run native: exit %d, check lines %r' % (rr.returncode, cl)
        builds['native'] = cl[0]
        for side, faces in FACES.items():
            for face, flags in faces:
                binp = os.path.join(KOUT, '%s_%s.bin' % (name, face))
                if side == 'c':
                    cmd = [bk.CC] + flags + ['-I', os.path.join(ROOT, 'src', 'lib'),
                                             '-o', binp, os.path.join(srcdir, name + '.c')]
                else:
                    cmd = [bk.KILN] + flags + ['-o', binp, os.path.join(srcdir, name + '.kiln')]
                rb = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT)
                if rb.returncode:
                    return None, 'build %s: %s' % (face, (rb.stdout + rb.stderr).strip()[:160])
                out = qemu_out(binp, '/tmp/kb26/%s_%s.bin' % (name, face), KERNEL_ARGV)
                if out is None:
                    return None, 'run %s: nonzero exit under qemu' % face
                cl = [l.strip() for l in out if l.startswith('check')]
                if len(cl) != 1:
                    return None, 'run %s: check lines %r' % (face, cl)
                builds[face] = cl[0]
        return builds, None

    for name in names + mutants:
        srcdir = KDIR if name.startswith('K') else os.path.join(KDIR, 'mutants')
        expect = open(os.path.join(srcdir, name + '.expect')).read().strip()
        builds, err = build_five(name, srcdir)
        if err:
            refused += 1
            print('REFUSED %s build/run: %s' % (name, err))
            entries.append({'id': name, 'kind': 'kernel', 'status': 'refused',
                            'refused': err, 'bin': None, 'bin_sha': None})
            continue
        why = gate_parity(name, builds, expect)
        digests = ' '.join('%s %s' % (b, builds[b].split()[-1])
                           for b in ('native', 'c', 'co', 'k', 'ko'))
        if expect.startswith('refuse'):
            # mutant pin: the gate MUST refuse this pair
            if why:
                print('PASS %s refused: %s' % (name, why))
                entries.append({'id': name, 'kind': 'mutant', 'status': 'refused',
                                'refused': why, 'bin': None, 'bin_sha': None})
                refused += 1
            else:
                fails.append(name)
                print('FAIL %s ACCEPTED, pin says %s (%s)' % (name, expect, digests))
            continue
        if why:
            refused += 1
            fails.append(name)
            print('FAIL %s REFUSED: %s (%s, expect %s)' % (name, why, digests, expect))
            entries.append({'id': name, 'kind': 'kernel', 'status': 'refused',
                            'refused': why, 'bin': None, 'bin_sha': None})
            continue
        print('PASS %s %s expect %s' % (name, digests, expect.split()[-1]))
        for face in ('c', 'co', 'k', 'ko'):
            binp = os.path.join(KOUT, '%s_%s.bin' % (name, face))
            entries.append({'id': '%s_%s' % (name, face), 'kernel': name,
                            'face': face, 'kind': 'kernel', 'tag': 'cal' if name == 'Kcal' else 'kernel',
                            'status': 'ok', 'timed': face in ('co', 'ko'),
                            'src': os.path.relpath(os.path.join(srcdir, name + ('.c' if face[0] == 'c' else '.kiln')), ROOT),
                            'bin': os.path.relpath(binp, ROOT),
                            'bin_sha': sha_of(binp),
                            'face_sha': cc_sha if face[0] == 'c' else kiln_sha,
                            'check': builds[face], 'argv': list(KERNEL_ARGV)})
        if name == 'Kcal':
            for face in ('co', 'ko'):
                kcal['Kcal_' + face] = kcal_model('Kcal_' + face,
                                                  os.path.join(KOUT, 'Kcal_%s.bin' % face),
                                                  KCAL_ITERS)
                k = kcal['Kcal_' + face]
                print('CAL Kcal_%s %s %d instr/iter model %s -> %d cyc / %d iters'
                      % (face, k['loop'], k['instrs_per_iter'], KCAL_MODEL_DOC,
                         k['cycles_model'], KCAL_ITERS))
    # the LEG A in-session baselines: the UNMODIFIED twins, both optimized
    # faces, built by bench_kiln's own reference path (read-only) and staged
    # as copies - the corpus and the oracle stay separate (PROBE-ONLY LAW).
    os.makedirs(BASEDIR, exist_ok=True)
    twins = sorted(os.path.basename(p)[:-5] for p in glob.glob(os.path.join(bk.BENCH, '*.kiln')))
    ref = bk.build(twins)
    for n in twins:
        for face in ('co', 'ko'):
            src = os.path.join(bk.WORK, '%s_%s.bin' % (n, face))
            dst = os.path.join(BASEDIR, '%s_%s.bin' % (n, face))
            shutil.copy(src, dst)
            entries.append({'id': 'base_%s_%s' % (n, face), 'twin': n, 'face': face,
                            'kind': 'baseline', 'tag': 'baseline', 'status': 'ok',
                            'timed': True, 'src': os.path.relpath(os.path.join(bk.BENCH, n + ('.c' if face[0] == 'c' else '.kiln')), ROOT),
                            'bin': os.path.relpath(dst, ROOT), 'bin_sha': sha_of(dst),
                            'face_sha': cc_sha if face[0] == 'c' else kiln_sha,
                            'check': ref[n][0], 'uses_fixture': True})
    manifest = {'tool': REGEN_KERNELS,
                'compilers': {'cc': cc_sha, 'kiln': kiln_sha},
                'fixture_sha': sha_of(bk.FIXTURE),
                'twins': twins,
                'kcal': {'iters': KCAL_ITERS, 'model': KCAL_MODEL_DOC, 'faces': kcal},
                'entries': entries}
    with open(os.path.join(SCRATCH, 'kernel-manifest.json'), 'w') as f:
        json.dump(manifest, f, indent=1, sort_keys=True)
    ok = [e for e in entries if e['status'] == 'ok']
    print('manifest: %d consumable entries, %d refused (%s)'
          % (len(ok), refused, os.path.relpath(os.path.join(SCRATCH, 'kernel-manifest.json'), ROOT)))
    if fails:
        print('kernels: %d FAIL of %d pins' % (len(fails), len(names) + len(mutants)))
        return 1
    print('kernels: %d pairs parity-clean, %d mutant pins refused'
          % (len(names), len(mutants)))
    return 0


# ------------------------------------------------------------------ attrib
# Instrument arithmetic (Task 3): kernel prices x iteration counts -> cause
# prices per twin, closed against the measured gap (ATTRIBUTION LAW) and
# checked against the phase-split locations (Method 3 consistency). ms is the
# authoritative unit; every cycle figure converts its own face's ms through
# that face's Kcal calibration and states the constant it came from (CARD
# LAW). Inputs: the LEG A journal or results file, the split manifest and the
# kernel manifest; the same reader runs over synthetic fixtures (--attrib-
# cases) and the archived real session files (Task 4).
ATTRIBDIR = os.path.join(FIXDIR, 'attribcases')
REGEN_ATTRIB = 'python3 tools/probe_speed26.py --attrib'
LEG_A_RESULTS = '/tmp/opencode/legA26-results.json'
LEG_A_JOURNAL = '/tmp/opencode/legA26.jsonl'
GROSS_PCT = 25.0          # |predicted - split delta| past this share of the
#                          split delta is gross, not noise: both split faces
#                          carry a 5% overhead budget each, so a quarter of
#                          the delta is beyond any instrument wiggle room
EPS = 1e-6                 # float slack for "sums exactly to the gap"


# The kernel corpus prices these classes (keyed per NOTES: the DISCOVERED
# labels are curated per twin block by their quoted signatures - D1 is the
# bounds-trap guard pair (Kguard), D2 the boolean remat (Kremat); a twin
# whose D2 carries a different shape curates it UNPRICED instead). width_w
# has no kernel: the corpus isolates byte width (Kbyte) only, so word-width
# rows ship UNPRICED with their static evidence (PRICE LAW).
KMAP = {'licm': 'Klicm', 'addr': 'Kaddr', 'mul': 'Kmul', 'call': 'Kcall',
        'width_b': 'Kbyte', 'spill': 'Kspill', 'tab': 'Ktab', 'branch': 'Kbranch',
        'DISCOVERED_1': 'Kguard', 'DISCOVERED_2': 'Kremat'}
# Total priced iterations per kernel (its SIZING header: inner trips x
# passes; Kcall counts calls per the corpus gate). A synthetic manifest may
# carry its own iters per entry; a real manifest without iters is priced
# from this table.
KITERS = {'Kaddr': 1536000, 'Kaddrlicm': 1536000, 'Kbranch': 1152000,
          'Kbyte': 1408000, 'Kcall': 1200000, 'Kguard': 2160000,
          'Kguardlicm': 1800000, 'Klicm': 2304000, 'Kmul': 1000000,
          'Kremat': 1088000, 'Kspill': 320000, 'Ktab': 1152000}
ATTRIB_INTERACTIONS = [
    {'name': 'addr+licm', 'kernel': 'Kaddrlicm', 'causes': ['addr', 'licm']},
    {'name': 'guard+licm', 'kernel': 'Kguardlicm', 'causes': ['DISCOVERED_1', 'licm']},
]
# Trip literals read off the twin sources over prose.txt (27,538 B, 4,860
# tokens; wordfreq targets the,and,kernel,memory,buffer,value,runner,system;
# argwalk's 12 bench_kiln argv words): the mirror loops count BODY
# executions, boundary condition tests are not tracked.
#   checksum roll   27,538 x 2000 passes            linecount scan  x 900
#   hexfmt fmt      27,538 x 300                    wordfreq scan   x 300
#   cntinit 8 targets x 300; table 4,860 tokens x 8 x 300; match 17,568
#   compared bytes x 300; cntadd 3,741 full matches x 300 (mirrored from
#   wordfreq.c:36-58 over the fixture); argwalk argv 250,000; opt6 6 slots
#   x 12 words x 250,000; strcmp 29 compared bytes per pass (-l 4, -warn 5,
#   -z 3, -nohex 6, -q 3, --fast-mode 0, -verbose 8) x 250,000; atoi 10 per
#   pass (42runner 3, 7 is 1, 987654 6) x 250,000.
def _cls(*pairs):
    """[(cause, k/c evidence string)] -> {cause: {'diff': n, 'ev': str}} from
    the byte-stamped static rows (the diff is the evidence's trailing +n/-n)."""
    out = {}
    for cause, ev in pairs:
        d = ev.split()[-1]
        out[cause] = {'diff': int(d.replace('+', '')), 'ev': ev}
    return out


def _loop(name, band, iters, pairs):
    return {'loop': name, 'band': band, 'iters': iters, 'classes': _cls(*pairs)}


ATTRIB_PLANS = [
    {'twin': 'argwalk', 'interactions': ATTRIB_INTERACTIONS, 'loops': [
        _loop('argv', 'argv', 250000, [
            ('licm', 'licm 32/3 +29'), ('addr', 'addr 7/0 +7'), ('mul', 'mul 2/0 +2'),
            ('width_b', 'width_b 3/0 +3'), ('width_w', 'width_w 16/0 +16'),
            ('spill', 'spill 38/3 +35'), ('branch', 'branch 15/2 +13'),
            ('DISCOVERED_1', 'DISCOVERED_1 6/0 +6'), ('DISCOVERED_2', 'DISCOVERED_2 21/1 +20')]),
        _loop('opt6', 'argv', 18000000, [
            ('licm', 'licm 9/12 -3'), ('addr', 'addr 2/3 -1'),
            ('width_b', 'width_b 0/3 -3'), ('width_w', 'width_w 2/0 +2'),
            ('spill', 'spill 26/12 +14'), ('tab', 'tab 0/3 -3'),
            ('branch', 'branch 6/5 +1'), ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2'),
            ('DISCOVERED_2', 'DISCOVERED_2 9/3 +6')]),
        _loop('strcmp', 'argv', 7250000, [
            ('addr', 'addr 3/0 +3'), ('mul', 'mul 0/2 -2'),
            ('width_b', 'width_b 2/1 +1'), ('width_w', 'width_w 3/2 +1'),
            ('spill', 'spill 19/17 +2'), ('tab', 'tab 0/3 -3'),
            ('branch', 'branch 5/6 -1'), ('DISCOVERED_1', 'DISCOVERED_1 6/0 +6')]),
        _loop('atoi', 'argv', 2500000, [
            ('licm', 'licm 7/2 +5'), ('width_w', 'width_w 2/0 +2'),
            ('spill', 'spill 25/10 +15'), ('tab', 'tab 0/1 -1'),
            ('branch', 'branch 7/6 +1'), ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2'),
            ('DISCOVERED_2', 'DISCOVERED_2 9/3 +6')]),
    ]},
    {'twin': 'checksum', 'interactions': ATTRIB_INTERACTIONS, 'loops': [
        _loop('passes', 'passes_net', 2000, [
            ('licm', 'licm 3/2 +1'), ('addr', 'addr 1/0 +1'),
            ('width_w', 'width_w 1/0 +1'), ('spill', 'spill 9/3 +6'),
            ('branch', 'branch 0/2 -2'), ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2')]),
        _loop('roll', 'roll', 55076000, [
            ('licm', 'licm 6/4 +2'), ('addr', 'addr 1/0 +1'),
            ('spill', 'spill 21/5 +16'), ('tab', 'tab 0/1 -1'),
            ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2')]),
    ]},
    {'twin': 'hexfmt', 'interactions': ATTRIB_INTERACTIONS, 'loops': [
        _loop('passes', 'passes_net', 300, [
            ('licm', 'licm 5/4 +1'), ('addr', 'addr 1/0 +1'),
            ('width_w', 'width_w 1/0 +1'), ('spill', 'spill 11/3 +8'),
            ('branch', 'branch 0/2 -2'), ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2')]),
        _loop('fmt', 'fmt', 8261400, [
            ('licm', 'licm 43/26 +17'), ('addr', 'addr 12/7 +5'),
            ('width_b', 'width_b 11/8 +3'), ('width_w', 'width_w 1/0 +1'),
            ('spill', 'spill 107/31 +76'), ('tab', 'tab 0/6 -6'),
            ('DISCOVERED_1', 'DISCOVERED_1 22/0 +22'),
            ('DISCOVERED_2', 'DISCOVERED_2 9/16 -7')]),
    ], 'unpriced': [
        {'loop': 'fmt', 'cause': 'DISCOVERED_2',
         'evidence': 'DISCOVERED_2 9/16 -7 cc-side address recompute (add.w/adds/addw):'
                     ' the kiln side is LIGHTER here and no kernel isolates the'
                     ' cc-side recompute shape'}]},
    {'twin': 'linecount', 'interactions': ATTRIB_INTERACTIONS, 'loops': [
        _loop('passes', 'passes_net', 900, [
            ('licm', 'licm 6/5 +1'), ('addr', 'addr 1/0 +1'),
            ('width_w', 'width_w 1/0 +1'), ('spill', 'spill 14/5 +9')]),
        _loop('scan', 'scan', 24784200, [
            ('licm', 'licm 15/7 +8'), ('addr', 'addr 2/0 +2'),
            ('width_w', 'width_w 1/0 +1'), ('spill', 'spill 41/13 +28'),
            ('tab', 'tab 0/1 -1'), ('branch', 'branch 15/14 +1'),
            ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2'), ('DISCOVERED_2', 'DISCOVERED_2 24/21 +3')]),
    ]},
    {'twin': 'wordfreq', 'interactions': ATTRIB_INTERACTIONS, 'loops': [
        _loop('passes', 'passes_net', 300, [
            ('licm', 'licm 4/3 +1'), ('addr', 'addr 2/0 +2'),
            ('width_w', 'width_w 2/0 +2'), ('spill', 'spill 10/3 +7')]),
        _loop('cntinit', 'cntinit', 2400, [
            ('licm', 'licm 5/2 +3'), ('spill', 'spill 12/4 +8'),
            ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2')]),
        _loop('scan', 'scan', 8261400, [
            ('licm', 'licm 11/6 +5'), ('addr', 'addr 4/0 +4'),
            ('width_w', 'width_w 3/0 +3'), ('spill', 'spill 33/12 +21'),
            ('tab', 'tab 0/1 -1'), ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2')]),
        _loop('table', 'scan', 11664000, [
            ('licm', 'licm 10/1 +9'), ('addr', 'addr 1/0 +1'),
            ('spill', 'spill 24/6 +18'), ('tab', 'tab 0/1 -1'),
            ('branch', 'branch 13/10 +3'), ('DISCOVERED_1', 'DISCOVERED_1 2/0 +2'),
            ('DISCOVERED_2', 'DISCOVERED_2 19/1 +18')]),
        _loop('match', 'scan', 5270400, [
            ('licm', 'licm 12/5 +7'), ('addr', 'addr 4/3 +1'),
            ('width_w', 'width_w 4/3 +1'), ('spill', 'spill 26/9 +17'),
            ('tab', 'tab 0/2 -2'), ('branch', 'branch 5/4 +1'),
            ('DISCOVERED_1', 'DISCOVERED_1 6/0 +6')]),
        _loop('cntadd', 'scan', 1122300, [
            ('licm', 'licm 8/2 +6'), ('addr', 'addr 3/0 +3'),
            ('width_b', 'width_b 2/1 +1'), ('width_w', 'width_w 1/0 +1'),
            ('spill', 'spill 23/11 +12'), ('tab', 'tab 0/1 -1'),
            ('branch', 'branch 5/4 +1'), ('DISCOVERED_1', 'DISCOVERED_1 6/0 +6')]),
    ]},
]


def attribute(entries, session, compilers, sm, km, plans):
    """THE arithmetic core: card ms in, the attribution table out. Prices
    are kernel ms-per-iteration (ko_best - co_best over the kernel's own
    iterations) times the twin loop's trip count, applied once per (loop,
    class) the STATIC table shows the loop carrying (static classifies the
    presence, the card prices it; instruction counts never scale a price).
    The sum closes against the in-session gap; INTERACTION rows come from
    paired kernels, overshoot caps at the gap with a named negative-
    coherence row, shortfall ships a sized UNATTRIBUTED row. Consistency
    columns print predicted vs the split delta (and per band when the
    journal carried band times). Returns (lines, rc); rc 1 says a gross
    mismatch or a missing input needs investigating."""
    L = []
    rc = 0
    by_id = {e['id']: e for e in entries}
    L.append('regenerate: %s' % REGEN_ATTRIB)
    L.append('attrib session %s %d entries compilers cc %s kiln %s'
             % (session, len(entries),
                compilers.get('cc', 'unknown')[:12],
                compilers.get('kiln', 'unknown')[:12]))
    kf = km.get('kcal', {}).get('faces', {})
    cal = {}
    stamp = {}
    for face in ('co', 'ko'):
        ke = by_id.get('Kcal_%s' % face)
        f = kf.get('Kcal_%s' % face)
        if ke is None or f is None or ke.get('best_ms', 0) <= 0:
            L.append('FAIL attrib: Kcal_%s has no usable journal entry and manifest'
                     ' cycle model - no calibration, no cycles, no table' % face)
            return L, 1
        cpm = float(f['cycles_model']) / ke['best_ms']
        cal[face] = cpm
        stamp[face] = ke['face_sha'][:12]
        L.append('calib %s %d model cycles / %d ms = %.3f MHz (instrs %d/iter'
                 ' iters %d loop %s face %s)'
                 % (face, f['cycles_model'], ke['best_ms'], cpm / 1000.0,
                    f['instrs_per_iter'], f['iters'], f['loop'], stamp[face]))
    cycstamp = '@co %s + ko %s' % (stamp['co'], stamp['ko'])
    kents = {}
    for e in km.get('entries', []):
        if (e.get('kind') == 'kernel' and e.get('status') == 'ok'
                and e.get('kernel') not in (None, 'Kcal')):
            kents.setdefault(e['kernel'], {})[e.get('face')] = e
    kprice = {}
    for name in sorted(kents):
        faces = kents[name]
        fe, ke = faces.get('co'), faces.get('ko')
        if not fe or not ke:
            continue
        je, jk = by_id.get(fe['id']), by_id.get(ke['id'])
        if je is None or jk is None:
            continue
        iters = fe.get('iters') or ke.get('iters') or KITERS.get(name)
        if not iters:
            L.append('kernel %s: no iteration count (manifest carries none and'
                     ' it is not in KITERS) - not priced' % name)
            continue
        co_ms, ko_ms = je['best_ms'], jk['best_ms']
        per = (ko_ms - co_ms) / float(iters)
        # cycles keep each face's own calibration: the delta in cycles is
        # ko_ms x cal_ko - co_ms x cal_co, never one face's clock applied
        # to both sides (CARD LAW: a cycle figure states its calibration).
        cyc = (ko_ms * cal['ko'] - co_ms * cal['co']) / float(iters)
        kprice[name] = (per, cyc)
        L.append('kernel %s iters %d co %d ms ko %d ms delta %d ms = %.6f'
                 ' ms/iter, %.1f cycles/iter %s'
                 % (name, iters, co_ms, ko_ms, ko_ms - co_ms, per, cyc, cycstamp))
    for plan in sorted(plans, key=lambda p: p['twin']):
        twin = plan['twin']
        skip_unpriced = {(u['loop'], u['cause']): u['evidence']
                         for u in plan.get('unpriced', [])}
        bc, bk = by_id.get('base_%s_co' % twin), by_id.get('base_%s_ko' % twin)
        if bc is None or bk is None:
            L.append('FAIL attrib %s: no in-session baseline re-time for %s -'
                     ' the gap is unknown, nothing is attributed' % (twin, twin))
            rc = 1
            continue
        gap = bk['best_ms'] - bc['best_ms']
        L.append('gap %s co %d ko %d gap %d ms' % (twin, bc['best_ms'], bk['best_ms'], gap))
        if gap <= 0:
            L.append('attributed %s gap %d ms coverage n/a (the card shows kiln'
                     ' -O NOT behind cc -O this session: investigate before'
                     ' attributing anything)' % (twin, gap))
            rc = 1
            continue
        rows = []

        def price_row(loop, band, iters, cause, kern, kind, name=''):
            per, cyc = kprice[kern]
            diff = loop['classes'][cause]
            diff = diff['diff'] if isinstance(diff, dict) else diff
            if (diff > 0) != (per > 0):
                L.append('UNPRICED %s %s %s kernel %s prices the %s direction,'
                         ' this loop carries it %s: the shapes disagree'
                         % (twin, loop['loop'], cause, kern,
                            'kiln-heavier' if per > 0 else 'kiln-lighter',
                            'heavier' if diff > 0 else 'lighter'))
                return
            amt = per * iters
            rows.append((band, amt))
            L.append('%s %s %s %s %s iters %d x %.6f ms/iter = %.3f ms |'
                     ' %.0f cycles %s'
                     % (kind, twin, loop['loop'], name or cause, kern,
                        iters, per, amt, cyc * iters, cycstamp))

        for loop in plan['loops']:
            band = loop.get('band')
            for cause in sorted(loop['classes']):
                if (loop['loop'], cause) in skip_unpriced:
                    L.append('UNPRICED %s %s %s %s (curated shape the kernel'
                             ' corpus does not isolate)'
                             % (twin, loop['loop'], cause,
                                skip_unpriced[(loop['loop'], cause)]))
                    continue
                kern = KMAP.get(cause)
                if kern is None:
                    L.append('UNPRICED %s %s %s %s (no kernel isolates this class)'
                             % (twin, loop['loop'], cause, _ev(loop, cause)))
                    continue
                if kern not in kprice:
                    L.append('UNPRICED %s %s %s kernel %s was not timed this'
                             ' session %s' % (twin, loop['loop'], cause, kern,
                                              _ev(loop, cause)))
                    continue
                price_row(loop, band, loop['iters'], cause, kern, 'price')
        for itc in plan.get('interactions', []):
            iso = [KMAP.get(c) for c in itc['causes']]
            if itc['kernel'] not in kprice or any(k not in kprice for k in iso):
                L.append('UNPRICED %s interaction %s: kernel %s or its isolated'
                         ' partners were not timed this session'
                         % (twin, itc['name'], itc['kernel']))
                continue
            ppi = kprice[itc['kernel']][0] - sum(kprice[k][0] for k in iso)
            cpi = kprice[itc['kernel']][1] - sum(kprice[k][1] for k in iso)
            for loop in plan['loops']:
                if not all(c in loop['classes'] for c in itc['causes']):
                    continue    # not classified for every cause: the loop
                                # was never this interaction's candidate
                diffs = [_diff(loop, c) for c in itc['causes']]
                bad = next(((c, d) for c, d in zip(itc['causes'], diffs)
                            if d <= 0), None)
                if bad:
                    c, d = bad
                    L.append('UNPRICED %s %s interaction %s: constituent %s is'
                             ' carried %s while the interaction prices %s:'
                             ' the shapes disagree'
                             % (twin, loop['loop'], itc['name'], c,
                                'lighter' if d < 0 else 'even', _pdir(ppi)))
                    continue
                if ppi <= 0:
                    # positive presence everywhere but no synergy left: the
                    # iso kernels already account for (or outweigh) the
                    # paired one - sub-additive noise, not an interaction.
                    L.append('UNPRICED %s %s interaction %s: the paired kernel'
                             ' costs %s its isos (%+.6f ms/iter): sub-additive,'
                             ' no synergy to price'
                             % (twin, loop['loop'], itc['name'],
                                'less than' if ppi < 0 else 'exactly', ppi))
                    continue
                amt = ppi * loop['iters']
                rows.append((loop.get('band'), amt))
                L.append('INTERACTION %s %s %s %s iters %d x %.6f ms/iter'
                         ' = %.3f ms | %.0f cycles %s'
                         % (twin, loop['loop'], itc['name'], itc['kernel'],
                            loop['iters'], ppi, amt, cpi * loop['iters'],
                            cycstamp))
        raw = sum(amt for _, amt in rows)
        if raw > gap + EPS:
            L.append('INTERACTION %s negative-coherence %.3f ms (isolated prices'
                     ' %.3f overshoot the gap %d; attribution capped at the gap)'
                     % (twin, gap - raw, raw, gap))
            attributed = float(gap)
        else:
            attributed = raw
            if gap - raw > EPS:
                L.append('UNATTRIBUTED %s %.3f ms' % (twin, gap - raw))
        cov = attributed / gap * 100.0
        L.append('attributed %s %.3f of gap %d ms coverage %.1f%%%s'
                 % (twin, attributed, gap, cov,
                    ' BELOW-80 (named residual above)' if cov < 80.0 else ''))
        # consistency vs instrument 2: the split twins' own card numbers
        sc, sk = by_id.get('%s_co' % twin), by_id.get('%s_ko' % twin)
        if sc is None or sk is None:
            L.append('split %s n/a (no card split entries: consistency vs'
                     ' splits unavailable)' % twin)
            continue
        suspect = False
        for face, je, base in (('co', sc, bc), ('ko', sk, bk)):
            pct = 100.0 * (je['best_ms'] - base['best_ms']) / base['best_ms']
            if abs(pct) > 5.0:
                L.append('OVERHEAD %s %s split %d baseline %d pct %.1f SUSPECT'
                         % (twin, face, je['best_ms'], base['best_ms'], pct))
                suspect = True
        ment = {e['id']: e for e in sm.get('entries', [])
                if e.get('kind') == 'split' and e.get('twin') == twin}
        for face, me in (('co', ment.get('%s_co' % twin)),
                         ('ko', ment.get('%s_ko' % twin))):
            if me and str(me.get('smoke', {}).get('overhead', '')).startswith('OVERHEAD'):
                L.append('OVERHEAD %s %s carried: the split build gate flagged'
                         ' it SUSPECT' % (twin, face))
                suspect = True
        delta = sk['best_ms'] - sc['best_ms']
        if delta == 0:
            L.append('split %s co %d ko %d delta 0 predicted %.3f mismatch n/a%s'
                     % (twin, sc['best_ms'], sk['best_ms'], raw,
                        ' SUSPECT' if suspect else ''))
            continue
        mm = 100.0 * (raw - delta) / abs(delta)
        L.append('split %s co %d ko %d delta %d predicted %.3f mismatch %.1f%%%s'
                 % (twin, sc['best_ms'], sk['best_ms'], delta, raw, mm,
                    ' SUSPECT' if suspect else ''))
        if abs(mm) > GROSS_PCT:
            L.append('GROSS %s predicted %.3f vs split delta %d mismatch %.1f%%'
                     ' over the %.0f%% gross threshold: report and investigate,'
                     ' never averaged away' % (twin, raw, delta, mm, GROSS_PCT))
            rc = 1
        bands_c, bands_k = sc.get('bands'), sk.get('bands')
        if bands_c and bands_k:
            by_band = {}
            for band, amt in rows:
                by_band[band] = by_band.get(band, 0.0) + amt
            for ph in ment.get('%s_co' % twin, {}).get('phases', []):
                b = ph['band']
                if b not in bands_c or b not in bands_k:
                    continue
                d_ms = bands_k[b] - bands_c[b]
                if b not in by_band:
                    L.append('band %s %s co %d ko %d delta %d predicted -'
                             ' (no priced rows)' % (twin, b, bands_c[b],
                                                    bands_k[b], d_ms))
                    continue
                pred = by_band[b]
                if d_ms == 0:
                    L.append('band %s %s co %d ko %d delta 0 predicted %.3f'
                             ' mismatch n/a' % (twin, b, bands_c[b], bands_k[b], pred))
                    continue
                bm = 100.0 * (pred - d_ms) / abs(d_ms)
                L.append('band %s %s co %d ko %d delta %d predicted %.3f'
                         ' mismatch %.1f%%' % (twin, b, bands_c[b], bands_k[b],
                                               d_ms, pred, bm))
                if abs(bm) > GROSS_PCT:
                    L.append('GROSS %s band %s predicted %.3f vs delta %d'
                             ' mismatch %.1f%% over the %.0f%% gross threshold:'
                             ' report and investigate, never averaged away'
                             % (twin, b, pred, d_ms, bm, GROSS_PCT))
                    rc = 1
    return L, rc


def _ev(loop, cause):
    cd = loop['classes'][cause]
    if isinstance(cd, dict) and cd.get('ev'):
        return cd['ev']
    return '%s %+d' % (cause, cd)


def _diff(loop, cause):
    cd = loop['classes'].get(cause)
    if cd is None:
        return 0
    return cd['diff'] if isinstance(cd, dict) else cd


def _pdir(ppi):
    """How an interaction residual reads in a refusal line: a zero residual
    is the paired kernel costing exactly what its isos do (neutral), never
    'kiln-lighter' (which means it costs LESS than the isos)."""
    if ppi > 0:
        return 'kiln-heavier'
    if ppi < 0:
        return 'kiln-lighter'
    return 'nothing over its isos'


def attrib_entries(path):
    """Results file ({session, compilers, entries}) or journal JSONL ->
    (entries, session, compilers), or None with a clean refusal line. One
    reader for both shapes (the journal lines are exactly the results file's
    entries); a torn last line is dropped with a notice and a corrupt
    interior line refuses the file, via the same read_journal the LEG A
    resume law uses (never a raw JSONDecodeError traceback)."""
    import json
    import probe_speed26_lega as lega
    with open(path) as f:
        text = f.read()
    try:
        doc = json.loads(text)
    except ValueError:
        try:
            entries, torn = lega.read_journal(path)
        except lega.JournalError as e:
            print('FAIL attrib: %s' % e)
            return None
        if torn:
            print('attrib: %s ended in a torn line; it was dropped and that'
                  ' binary is not in the table (resume the leg or re-time it)'
                  % path)
        session = 'synthetic' if 'attribcases' in path else 'journal'
        comp = {}
    else:
        entries = doc.get('entries', [])
        session = doc.get('session', 'unknown')
        comp = doc.get('compilers', {})
    for e in entries:
        if e.get('best_ms') != min(e.get('runs', [e.get('best_ms')])):
            fail('attrib %s entry %s: best_ms is not min(runs)' % (path, e.get('id')))
    return entries, session, comp


def run_attrib(argv):
    """--attrib: the real attribution table over the LEG A files."""
    import json

    def opt(name, default):
        return argv[argv.index(name) + 1] if name in argv else default
    results = opt('--results', LEG_A_RESULTS)
    journal = opt('--journal', LEG_A_JOURNAL)
    smpath = opt('--split-manifest', os.path.join(SCRATCH, 'split', 'manifest.json'))
    kmpath = opt('--kernel-manifest', os.path.join(SCRATCH, 'kernel-manifest.json'))
    for p, how in ((smpath, REGEN_SPLITS), (kmpath, REGEN_KERNELS)):
        if not os.path.exists(p):
            print('FAIL attrib: missing %s - regenerate with: %s' % (p, how))
            return 2
    path = results if os.path.exists(results) else journal
    if not os.path.exists(path):
        print('FAIL attrib: no results file (%s) and no journal (%s): run'
              ' python3 tools/probe_speed26.py --leg-a first (or point'
              ' --results/--journal at an archived session)' % (results, journal))
        return 2
    read = attrib_entries(path)
    if read is None:
        return 2
    entries, session, comp = read
    sm = json.load(open(smpath))
    km = json.load(open(kmpath))
    if 'fixture_sha' in sm and 'fixture_sha' in km and sm['fixture_sha'] != km['fixture_sha']:
        print('FAIL attrib: the split manifest and the kernel manifest were built'
              ' against different fixtures (%s vs %s): the twins and the kernels'
              ' do not share a session' % (sm['fixture_sha'][:12], km['fixture_sha'][:12]))
        return 2
    live = os.path.join(ROOT, 'tests', 'kbench', 'fixtures', 'prose.txt')
    want = km.get('fixture_sha') or sm.get('fixture_sha')
    if want and os.path.exists(live) and want != sha_of(live):
        print('FAIL attrib: the live fixture %s (%s) is not the manifests\' fixture'
              ' (%s): the trip counts were read off another corpus'
              % (os.path.relpath(live, ROOT), sha_of(live)[:12], want[:12]))
        return 2
    compilers = dict(sm.get('compilers', {}))
    compilers.update(km.get('compilers', {}))
    compilers.update(comp or {})
    lines, rc = attribute(entries, session, compilers, sm, km, ATTRIB_PLANS)
    for ln in lines:
        print(ln)
    return rc


def run_attribcases():
    """--attribcases: the synthetic pins. Each case dir holds a journal (or
    results) file, both manifests, a plan (case.json) and the hand-computed
    expect.txt; the SAME attribute() core runs on them as on the card files."""
    import json
    dirs = sorted(d for d in glob.glob(os.path.join(ATTRIBDIR, '*')) if os.path.isdir(d))
    if not dirs:
        fail('no attribcases in %s' % os.path.relpath(ATTRIBDIR, ROOT))
    npass = 0
    for d in dirs:
        name = os.path.basename(d)
        plan = json.load(open(os.path.join(d, 'case.json')))
        res = os.path.join(d, 'results.json')
        jn = os.path.join(d, 'journal.jsonl')
        read = attrib_entries(res if os.path.exists(res) else jn)
        if read is None:
            print('%-14s FAIL the case input was refused' % name)
            print('attribcases: %d/%d PASS' % (npass, len(dirs)))
            return 1
        entries, session, comp = read
        sm = json.load(open(os.path.join(d, 'split-manifest.json')))
        km = json.load(open(os.path.join(d, 'kernel-manifest.json')))
        compilers = dict(sm.get('compilers', {}))
        compilers.update(km.get('compilers', {}))
        compilers.update(comp or {})
        lines, rc = attribute(entries, session, compilers, sm, km, [plan])
        lines = lines + ['exit %d' % rc]
        want = open(os.path.join(d, 'expect.txt')).read().splitlines()
        bad = None
        for i in range(max(len(lines), len(want))):
            got_l = lines[i] if i < len(lines) else '<missing>'
            want_l = want[i] if i < len(want) else '<missing>'
            if got_l != want_l:
                bad = (i, got_l, want_l)
                break
        if bad is None:
            npass += 1
            print('%-14s PASS (%d lines)' % (name, len(want)))
        else:
            i, got_l, want_l = bad
            print('%-14s FAIL line %d' % (name, i + 1))
            print('%-14s      got  %s' % ('', got_l))
            print('%-14s      want %s' % ('', want_l))
    print('attribcases: %d/%d PASS' % (npass, len(dirs)))
    return 0 if npass == len(dirs) else 1


# ------------------------------------------------------------------ LEG B
# Marginal pricing (Task 6, owner go-ahead "Leg b"): the LEG A isolated
# kernel prices are UPPER BOUNDS (every one GROSSed the band that carries
# it), so LEG B prices what a shape ADDS inside a hot-loop-shaped body.
# Per class one pair: base B (provably shape-free) and variant S (the same
# body plus exactly one source trigger). The data is shaped so B and S
# fold identical values - every addend is 7 (G uniform 7, v = G[0] read
# once, folds single-subtract exact), so all sixteen faces print
# (69 + 7 x 6700 x 90) mod 1000003 = 221057 (derive.py mscan). Digest
# equality across all five builds is the SAME gate_parity law as --kernels;
# the static proof is that S's hot ko loop carries the class pattern and
# B's provably does not. The .expect pins the digest, the hot-loop span
# and the exact per-pattern counts per face, so a rebuild that MOVES the
# code refuses loudly instead of re-pointing the proof at another loop.
MDIR = os.path.normpath(os.path.join(FIXDIR, 'marginals'))
MOUT = os.path.join(SCRATCH, 'marginal')
REGEN_MARGINAL = 'python3 tools/probe_speed26.py --marginal-kernels'
REGEN_MARGINALS = 'python3 tools/probe_speed26.py --marginals'
MARG_ITERS = 6700 * 90                    # PASSES 6700 x 90 (every header)
MARG_CLASSES = ['addr', 'branch', 'guard', 'licm', 'remat', 'spill',
                'width_b', 'width_w']     # plan order, class-major
MARG_STEM = {c: c.replace('_', '') for c in MARG_CLASSES}
# The hot-loop pattern each class must prove (detector names in
# marg_counts): guard = cmp + b.cc into a raise stub, addr = per-iter base
# recompute feeding a mem access, licm = per-iter invariant
# materialisation, slot = stack-slot traffic (spill adds a live
# accumulator), ite = boolean recompute through ite/moveq/movne (the
# linecount ||-chain shape), cbranch = an extra conditional branch,
# strb/strnf = byte vs word RMW (non-frame store).
MARG_PROOF = {'guard': 'guard', 'addr': 'addr', 'licm': 'licm',
              'spill': 'slot', 'remat': 'ite', 'branch': 'cbranch',
              'width_b': 'strb', 'width_w': 'strnf'}
# Mutant pins: the role and class the pair CLAIMS, and the gate that must
# refuse it (digest parity vs the static shape proof).
MUTANT_CLAIMS = {'Mfold2': ('S', 'guard', 'digest'),
                 'Mshape': ('S', 'guard', 'shape')}


def marg_hot_loop(ins):
    """The pair's hot loop: the back edge whose per-iteration body mentions
    the #90 wrap literal (the shared body's only distinctive constant),
    taking the largest body on ties. Pinned per face in the .expect, so a
    rebuild that moves the loop REFUSES (the runtime put_int loop and the
    setup wrap loop are the near-misses this law keeps out)."""
    edges = find_edges(ins)
    hits = []
    for (h, t) in edges:
        kids = [loop_range([e]) for e in edges
                if e != (h, t) and h <= e[0] <= t and h <= e[1] <= t]
        body = per_iter_body(ins, [(h, t)], kids)
        if [x for x in body if '#90' in x['ops']]:
            hits.append((h, t, body))
    return max(hits, key=lambda x: len(x[2])) if hits else None


def marg_counts(ins, body):
    """Per-iteration pattern counts over the hot-loop body, house
    detectors only (stub_guard, mem_access, def_of): guard (b.cc into a
    raise-shaped stub), addr (recomputed base into a mem access), licm
    (per-iter invariant materialisations: movw/movt/immediates/r9),
    slot (stack-slot and push/pop traffic), ite (ite/moveq/movne),
    cmp/cbranch, strb, strnf/ldrnf (non-frame mem accesses)."""
    at = {x['addr']: i for i, x in enumerate(ins)}
    bidx = {x['addr']: i for i, x in enumerate(body)}
    lo, hi = body[0]['addr'], body[-1]['addr']
    backt = {t for (_h, t) in find_edges(ins)}
    c = dict(guard=0, addr=0, licm=0, slot=0, ite=0, cmp=0, cbranch=0,
             strb=0, strnf=0, ldrnf=0, slots=len(body))
    for x in body:
        mn, ops = x['mn'], x['ops']
        t = branch_target(x)
        if t is not None and not (lo <= t <= hi) and stub_guard(ins, at, t):
            c['guard'] += 1
            continue
        if x['addr'] in backt:
            continue
        if mn.startswith('ite') or mn in ('moveq', 'movne', 'moveq.w',
                                          'movne.w'):
            c['ite'] += 1
        if mn in ('cmp', 'tst'):
            c['cmp'] += 1
        elif BR_MN.match(mn) and mn not in ('b', 'b.w', 'b.n') \
                and t is not None:
            c['cbranch'] += 1
        if (mn in ('movw', 'movt') or (mn in MOV_MN and '#' in ops)
                or (mn in ARITH_MN and 'r9' in ops)):
            c['licm'] += 1
        if (('ldr' in mn or 'str' in mn) and ('r7' in ops or 'sp' in ops)) \
                or mn in ('push', 'pop'):
            c['slot'] += 1
        if mn.startswith('strb'):
            c['strb'] += 1
        mem = mem_access(x)
        if mem:
            base, index, is_byte = mem
            d = def_of(body, bidx[x['addr']], base)
            slot = ('r7' in ops or 'sp' in ops) or d is not None and (
                body[d]['mn'] == 'pop'
                or 'r7' in body[d]['ops'] or 'sp' in body[d]['ops'])
            if not slot:
                if mn.startswith('str'):
                    c['strnf'] += 1
                else:
                    c['ldrnf'] += 1
                if d is not None and body[d]['mn'] in ARITH_MN + MOV_MN:
                    c['addr'] += 1
    return c


def marg_expect(path):
    """Parse a marginal .expect: 'check <digest>' (or 'refuse digest' /
    'refuse shape' for a mutant pin), 'claim <class>' (mutants: the class
    they claim to price), 'hot <face> <lo>..<hi>' span pins and
    'count <face> <pattern> <n>' pins. Returns (digest_or_None, refuse,
    claim, hot, counts)."""
    digest, refuse, claim = None, None, None
    hot, cnt = {}, {}
    for line in open(path):
        w = line.split()
        if not w or w[0].startswith('#'):
            continue
        if w[0] == 'check':
            digest = line.strip()          # the whole check line, as
            #                               gate_parity compares it
        elif w[0] == 'refuse':
            refuse = w[1]
        elif w[0] == 'claim':
            claim = w[1]
        elif w[0] == 'hot':
            lo, hi = w[2].split('..')
            hot[w[1]] = (int(lo, 16), int(hi, 16))
        elif w[0] == 'count':
            cnt[(w[1], w[2])] = int(w[3])
        else:
            raise SystemExit('FAIL marginals: %s: unknown pin %r' % (path, w))
    return digest, refuse, claim, hot, cnt


def marg_build_five(name, srcdir):
    """One face-set as five builds: the gcc -O0 native referee plus cc,
    cc -O, kiln, kiln -O, each run under qemu/host_linux with the leg
    argv. Mirrors run_kernels' build_five exactly (the same law, kept
    separate so the LEG A instrument stays frozen)."""
    import bench_kiln as bk
    builds = {}
    exe = os.path.join(MOUT, name + '.native')
    r = subprocess.run(['gcc', '-w', '-O0', '-include',
                        os.path.join(bk.BENCH, 'native.h'), '-o', exe,
                        os.path.join(srcdir, name + '.c')],
                       capture_output=True, text=True)
    if r.returncode:
        return None, 'build native: %s' % (r.stdout + r.stderr).strip()[:160]
    rr = subprocess.run([exe] + KERNEL_ARGV, capture_output=True,
                        text=True, timeout=600)
    cl = [l.strip() for l in rr.stdout.splitlines() if l.startswith('check')]
    if rr.returncode or len(cl) != 1:
        return None, 'run native: exit %d, check lines %r' % (rr.returncode, cl)
    builds['native'] = cl[0]
    for side, faces in FACES.items():
        for face, flags in faces:
            binp = os.path.join(MOUT, '%s_%s.bin' % (name, face))
            if side == 'c':
                cmd = [bk.CC] + flags + ['-I', os.path.join(ROOT, 'src', 'lib'),
                                         '-o', binp, os.path.join(srcdir, name + '.c')]
            else:
                cmd = [bk.KILN] + flags + ['-o', binp, os.path.join(srcdir, name + '.kiln')]
            rb = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT)
            if rb.returncode:
                return None, 'build %s: %s' % (face, (rb.stdout + rb.stderr).strip()[:160])
            out = qemu_out(binp, '/tmp/kb26/%s_%s.bin' % (name, face), KERNEL_ARGV)
            if out is None:
                return None, 'run %s: nonzero exit under qemu' % face
            cl = [l.strip() for l in out if l.startswith('check')]
            if len(cl) != 1:
                return None, 'run %s: check lines %r' % (face, cl)
            builds[face] = cl[0]
    return builds, None


def marg_static(name, expect_path):
    """The static proof of one face against its .expect pins: identify the
    hot loop per timed face, refuse span drift, check every count pin.
    Returns (measured, refusal); measured = {face: counts} for the pins
    to be reused by the pair law."""
    digest, refuse, claim, hot, cnt = marg_expect(expect_path)
    measured = {}
    for face in sorted({f for (f, _p) in cnt} | set(hot)):
        binp = os.path.join(MOUT, '%s_%s.bin' % (name, face))
        if not os.path.exists(binp):
            return None, '%s: no built %s face to prove against' % (name, face)
        ins = disasm(binp)
        hit = marg_hot_loop(ins)
        if hit is None:
            return None, '%s_%s: no hot loop (a #90-mentioning back edge)' \
                % (name, face)
        h, t, body = hit
        if (h, t) != hot.get(face):
            return None, '%s_%s: hot loop 0x%x..0x%x drifted off the pinned ' \
                '0x%x..0x%x (curation law: re-verify and re-pin)' \
                % (name, face, h, t, hot[face][0], hot[face][1])
        measured[face] = marg_counts(ins, body)
    for (face, pat), want in sorted(cnt.items()):
        got = measured[face].get(pat)
        if got != want:
            return None, '%s_%s: %s %s, the .expect pins %s' \
                % (name, face, pat, got, want)
    return measured, None


def run_marginal_kernels():
    """--marginal-kernels: build all 8 marginal pairs as five builds, gate
    digest parity, prove the static shape against the .expect pins, refuse
    the two mutant pins with the gate each names, and write
    build/kb26/marginal/manifest.json: the 10 baseline re-times and the
    Kcal faces copied from the kernel manifest (the same binaries, so the
    legs' baselines stay comparable), then the four timed faces of every
    class, tag marginal, in the LEG A entry schema."""
    import json
    import bench_kiln as bk
    cc_sha, kiln_sha = sha_of(bk.CC), sha_of(bk.KILN)
    print('regenerate: %s' % REGEN_MARGINAL)
    print('compilers: cc %s  kiln %s' % (cc_sha[:12], kiln_sha[:12]))
    km_path = os.path.join(SCRATCH, 'kernel-manifest.json')
    if not os.path.exists(km_path):
        print('FAIL marginals: missing %s - run %s first (the marginal '
              'session re-times the SAME baselines and Kcal faces)'
              % (km_path, REGEN_KERNELS))
        return 2
    km = json.load(open(km_path))
    shutil.rmtree(MOUT, ignore_errors=True)
    os.makedirs(MOUT)
    stage = os.path.join(ROOT, 'root', 'tmp', 'kb26')
    shutil.rmtree(stage, ignore_errors=True)
    os.makedirs(stage)
    entries = []
    fails = []
    refused = 0
    for cls in MARG_CLASSES:
        stem = MARG_STEM[cls]
        meas = {}
        bad = None
        for role in ('B', 'S'):
            name = '%s%s' % (role, stem)
            digest, refuse, _cl, _h, _c = marg_expect(
                os.path.join(MDIR, name + '.expect'))
            if refuse:
                bad = '%s: a real pair may not carry a refuse pin' % name
                break
            builds, err = marg_build_five(name, MDIR)
            if err:
                bad = '%s build/run: %s' % (name, err)
                break
            why = gate_parity(name, builds, digest)
            if why:
                bad = '%s digest: %s' % (name, why)
                break
            m, why = marg_static(name, os.path.join(MDIR, name + '.expect'))
            if why:
                bad = why
                break
            meas[role] = m
            for face in ('c', 'co', 'k', 'ko'):
                binp = os.path.join(MOUT, '%s_%s.bin' % (name, face))
                entries.append({'id': '%s_%s' % (name, face), 'kernel': name,
                                'class': cls, 'role': role, 'face': face,
                                'kind': 'marginal', 'tag': 'marginal',
                                'status': 'ok', 'timed': face in ('co', 'ko'),
                                'iters': MARG_ITERS,
                                'src': 'tests/probes/speed26/marginals/%s.%s'
                                       % (name, 'c' if face[0] == 'c' else 'kiln'),
                                'bin': os.path.relpath(binp, ROOT),
                                'bin_sha': sha_of(binp),
                                'face_sha': cc_sha if face[0] == 'c' else kiln_sha,
                                'check': builds[face], 'argv': list(KERNEL_ARGV)})
        if bad:
            fails.append(cls)
            print('FAIL %s REFUSED: %s' % (cls, bad))
            continue
        pat = MARG_PROOF[cls]
        sk, bk_ = meas['S']['ko'][pat], meas['B']['ko'][pat]
        if not sk > bk_ or not sk > 0:
            fails.append(cls)
            print('FAIL %s REFUSED: static proof: S_ko %s %s, B_ko %s '
                  '(S must carry the pattern, B provably less)'
                  % (cls, pat, sk, bk_))
            continue
        print('PASS %s check %s | ko %s %d -> %d (S carries more, exact counts pinned)'
              % (cls, entries[-4]['check'].split()[-1], pat, bk_, sk))
    # the mutant pins: each claims role S of a class; the expect names the
    # gate that MUST refuse it. An accepted mutant means that gate is a
    # liar, the same pin law as the --kernels mutants.
    for name, (role, claim, gate) in sorted(MUTANT_CLAIMS.items()):
        srcdir = os.path.join(MDIR, 'mutants')
        digest, refuse, mclaim, hot, cnt = marg_expect(
            os.path.join(srcdir, name + '.expect'))
        builds, err = marg_build_five(name, srcdir)
        if err:
            fails.append(name)
            print('FAIL %s build/run: %s' % (name, err))
            continue
        why = gate_parity(name, builds, 'refuse')
        if gate == 'digest':
            if why:
                refused += 1
                print('PASS %s refused by the digest gate: %s' % (name, why))
            else:
                fails.append(name)
                print('FAIL %s ACCEPTED, the digest gate must refuse it' % name)
            continue
        if why:
            fails.append(name)
            print('FAIL %s: the digest gate must PASS this pair (parity is '
                  'its point): %s' % (name, why))
            continue
        m, swhy = marg_static(name, os.path.join(srcdir, name + '.expect'))
        pat = MARG_PROOF[claim]
        got = m['ko'][pat] if m else None
        if swhy:
            fails.append(name)
            print('FAIL %s: static proof unreadable: %s' % (name, swhy))
        elif got and got > 0:
            fails.append(name)
            print('FAIL %s ACCEPTED, the shape gate must refuse it (S_ko '
                  'carries %d %s patterns)' % (name, got, pat))
        else:
            refused += 1
            print('PASS %s refused by the shape gate: claims %s, S_ko %s %d'
                  % (name, claim, pat, got or 0))
    # the shared session furniture: the SAME baseline re-times and Kcal
    # faces as LEG A, copied entry-for-entry (identical bins and hashes).
    base_cal = [e for e in km['entries']
                if e.get('tag') in ('baseline', 'cal')
                and e.get('status') == 'ok' and e.get('timed')]
    if len(base_cal) != 12:
        print('FAIL marginals: kernel manifest carries %d baseline/cal '
              'entries, want 12' % len(base_cal))
        return 1
    entries.extend(base_cal)
    manifest = {'tool': REGEN_MARGINAL,
                'compilers': {'cc': cc_sha, 'kiln': kiln_sha},
                'fixture_sha': km.get('fixture_sha'),
                'kcal': km['kcal'],
                'iters': MARG_ITERS,
                'classes': MARG_CLASSES,
                'entries': entries}
    os.makedirs(MOUT, exist_ok=True)
    with open(os.path.join(MOUT, 'manifest.json'), 'w') as f:
        json.dump(manifest, f, indent=1, sort_keys=True)
    ok = [e for e in entries if e['status'] == 'ok']
    print('manifest: %d consumable entries (%d marginal + 10 baseline + 2 '
          'cal), %d mutant pins refused (%s)'
          % (len(ok), 8 * 4, refused, os.path.relpath(
              os.path.join(MOUT, 'manifest.json'), ROOT)))
    if fails:
        print('marginal kernels: %d FAIL: %s' % (len(fails), ', '.join(fails)))
        return 1
    print('marginal kernels: 8 pairs parity-clean and static-proved, 2 '
          'mutant pins refused')
    return 0


# ------------------------------------------------------------ --marginals
# The marginal analysis (LAW 4 + LAW 7): per class the marginal price
# INSIDE a scan-shaped loop within one compiler (kiln), the cc side as
# the honesty control (a trigger that moves cc past a quarter of the
# kiln marginal did something to cc too: NOT-ISOLATING, the instrument is
# the lie, reported never hidden); then per twin the hot band delta of
# LEG A against the sum of the carried classes' SIGNED EXCESS,
# kiln_marginal - cc_marginal (the SHARE table). EXCESS LAW: a band delta
# is a kiln-MINUS-cc quantity, and the co-side band time already pays
# cc's cost of the same source trigger, so a shape can own only its excess
# over cc - summing raw kiln marginals books cost cc pays as if the gap
# owed it (the card proof: raw sums put checksum roll at -98% and
# linecount scan at -196% of their bands). A negative excess rides signed.
# Gross is reported as-is with a signed residual, never averaged, never
# clamped; a negative residual prints CAUTION. Cycles
# keep the CARD LAW: every figure converts through the session's own Kcal
# calibration and echoes its constants.
HOT_BAND = {'argwalk': 'argv', 'checksum': 'roll', 'hexfmt': 'fmt',
            'linecount': 'scan', 'wordfreq': 'scan'}
MARG_NAME = {'DISCOVERED_1': 'guard', 'DISCOVERED_2': 'remat'}
LEG_A_ARCHIVED = os.path.join(FIXDIR, 'legA26', 'legA26-results.json')
LEG_B_RESULTS = '/tmp/opencode/legB26-results.json'
LEG_B_JOURNAL = '/tmp/opencode/legB26.jsonl'


def marg_carried(loop):
    """The marginal classes a twin loop provably carries: the static row's
    POSITIVE diffs only (a NEGATIVE diff is kiln-lighter, the same law the
    attrib fix rounds made binding), DISCOVERED_1 -> guard and
    DISCOVERED_2 -> remat per the curated signatures, classes without a
    marginal pair (mul, tab) never appear."""
    out = []
    for cause, v in sorted(loop['classes'].items()):
        name = MARG_NAME.get(cause, cause)
        if v['diff'] > 0 and name in MARG_CLASSES:
            out.append(name)
    return out


def marg_band_deltas(path):
    """Per twin the hot band's card delta (ko - co) from the ARCHIVED LEG
    A results file - the band deltas' only source (the split harness's
    per-phase times, same session as the baselines)."""
    import json
    ent = {}
    for e in json.load(open(path))['entries']:
        # the journal entry schema: tag 'split', twin and face live in the
        # id (argwalk_co), bands is the best run's captured split
        if e.get('bands') and e.get('tag') == 'split':
            twin, face = e['id'].rsplit('_', 1)
            ent[(twin, face)] = e['bands']
    out = {}
    for twin, band in sorted(HOT_BAND.items()):
        co, ko = ent.get((twin, 'co')), ent.get((twin, 'ko'))
        if not co or not ko or band not in co or band not in ko:
            return None, 'no %s band times for twin %s in %s' % (band, twin, path)
        out[twin] = ko[band] - co[band]
    return out, None


def marg_tables(entries, mm, deltas, session, plans=None):
    """The marginal + share arithmetic, pure over its inputs (so the
    hand-computed --marginalcases fixtures pin every line). Returns
    (lines, rc): rc 1 on any NOT-ISOLATING pair, NO-SIGNAL pair or
    CAUTION share row, 0 clean."""
    by = {e['id']: e for e in entries}
    iters = {e['id']: e.get('iters', MARG_ITERS) for e in mm['entries']}
    L = ['regenerate: %s' % REGEN_MARGINALS,
         'session %s' % session,
         'compilers: cc %s kiln %s' % (
             mm.get('compilers', {}).get('cc', '')[:12],
             mm.get('compilers', {}).get('kiln', '')[:12])]
    kf = mm.get('kcal', {}).get('faces', {})
    cal = {}
    for face in ('co', 'ko'):
        k = kf.get('Kcal_' + face)
        e = by.get('Kcal_' + face)
        if not k or not e or not e.get('best_ms'):
            return L + ['marginals: no Kcal_%s entry (no calibration, no '
                        'cycles, no table)' % face], 2
        cal[face] = {'cpm': k['cycles_model'] / e['best_ms'],
                     'sha': e['bin_sha'][:12], 'model': k['cycles_model'],
                     'ms': e['best_ms'], 'instrs': k['instrs_per_iter'],
                     'loop': k['loop']}
    for face in ('co', 'ko'):
        c = cal[face]
        L.append('calib %s %d model cycles / %d ms = %.3f MHz (instrs %d/iter'
                 ' loop %s @%s)' % (face, c['model'], c['ms'], c['cpm'] / 1000.0,
                                    c['instrs'], c['loop'], c['sha']))
    rc = 0
    marg = {}      # raw kiln marginals, ms/iter (display only)
    excess = {}    # kiln - cc per iter: what a shape can OWN of a
                   # kiln-minus-cc band delta (EXCESS LAW)
    for cls in mm.get('classes') or MARG_CLASSES:
        stem = MARG_STEM[cls]
        need = ['B%s_co' % stem, 'S%s_co' % stem, 'B%s_ko' % stem,
                'S%s_ko' % stem]
        if not all(by.get(i) for i in need):
            return L + ['marginals: session carries no %s faces (re-time '
                        'the leg)' % cls], 2
        n = iters.get(need[0], MARG_ITERS)
        kiln = (by[need[3]]['best_ms'] - by[need[2]]['best_ms']) / float(n)
        cc = (by[need[1]]['best_ms'] - by[need[0]]['best_ms']) / float(n)
        marg[cls] = kiln
        excess[cls] = kiln - cc
        cyc_k = kiln * cal['ko']['cpm']
        if kiln <= 0:
            flag, pctstr = 'NO-SIGNAL', 'n/a'
            rc = 1
        else:
            pct = 100.0 * cc / kiln if kiln else float('inf')
            flag = 'ISOLATING' if cc <= 0.25 * kiln else 'NOT-ISOLATING'
            pctstr = '%.1f%%' % pct
            if flag != 'ISOLATING':
                rc = 1
        L.append('marginal %s kiln %.6f cc %.6f ms/iter | %.3f cyc/iter'
                 ' co-cal %s ko-cal %s | %s (cc %s)'
                 % (cls, kiln, cc, cyc_k, cal['co']['sha'], cal['ko']['sha'],
                    flag, pctstr))
    for twin in sorted(deltas):
        plan = next(p for p in (plans or ATTRIB_PLANS) if p['twin'] == twin)
        band = HOT_BAND.get(twin, plan['loops'][0]['band'])
        loop = next(l for l in plan['loops'] if l['band'] == band)
        carried = marg_carried(loop)
        n = loop['iters']
        delta = deltas[twin]
        total = sum(excess[c] for c in carried) * n
        resid = delta - total
        uniform = resid * cal['ko']['cpm'] / n
        L.append('share %s %s band %.3f ms iters %d carried %s sum %.3f'
                 ' residual %+.3f uniform %.3f cyc/iter'
                 % (twin, loop['loop'], delta, n, ','.join(carried),
                    total, resid, uniform))
        if resid < 0:
            rc = 1
            L.append('CAUTION %s %s: the carried excess overshoots the'
                     ' band by %.3f ms - a band carries no negative excess:'
                     ' either the pairs bundle shared trigger work (Sguard'
                     ' carries the addr recompute, Swidth carries guard+addr,'
                     ' so co-carried classes double-count it) or a presence'
                     ' flag the loop does not actually carry; report never'
                     ' average' % (twin, loop['loop'], -resid))
    return L, rc


def run_marginalcases():
    """--marginalcases: the hand-computed synthetic pins for --marginals
    (LAW 7: written RED first, before the analysis existed): a pair whose
    cc side fires NOT-ISOLATING, a share table that overshoots the band
    (negative residual + CAUTION, rc 1) and one that undershoots (positive
    residual = the uniform floor estimate, rc 0). Each case carries its
    synthetic leg results, a synthetic marginal manifest and the WHOLE
    expected table."""
    import json
    cdir = os.path.join(FIXDIR, 'marginalcases')
    cases = sorted(os.path.basename(os.path.dirname(p)) for p in
                   glob.glob(os.path.join(cdir, '*', 'case.json')))
    passed = 0
    for name in cases:
        root = os.path.join(cdir, name)
        case = json.load(open(os.path.join(root, 'case.json')))
        res = json.load(open(os.path.join(root, case['results'])))
        mm = json.load(open(os.path.join(root, case['manifest'])))
        deltas = {t: b for t, b in case['deltas'].items()}
        lines, rc = marg_tables(res['entries'], mm, deltas, res['session'],
                                case.get('plans'))
        want = open(os.path.join(root, 'expect.txt')).read().splitlines()
        ok = lines == want and rc == case['rc']
        print('%s %s %s' % ('PASS' if ok else 'FAIL', name, case['desc']))
        if not ok:
            import difflib
            for d in difflib.unified_diff(want, lines, 'expect', 'got',
                                          lineterm=''):
                print(d)
        else:
            passed += 1
    print('marginalcases: %d/%d' % (passed, len(cases)))
    return 0 if passed == len(cases) else 1


def run_marginals(argv):
    """--marginals: the real share analysis over a leg-B session plus the
    ARCHIVED LEG A band deltas."""
    import json

    def opt(name, default):
        return argv[argv.index(name) + 1] if name in argv else default
    results = opt('--results', LEG_B_RESULTS)
    journal = opt('--journal', LEG_B_JOURNAL)
    mmpath = opt('--marginal-manifest', os.path.join(MOUT, 'manifest.json'))
    path = results if os.path.exists(results) else journal
    if not os.path.exists(path):
        print('FAIL marginals: no leg-B results at %s or journal at %s'
              % (results, journal))
        return 2
    got = attrib_entries(path)
    if got is None:
        return 2
    entries, session, _comp = got
    if not os.path.exists(mmpath):
        print('FAIL marginals: missing %s - regenerate with: %s'
              % (mmpath, REGEN_MARGINAL))
        return 2
    mm = json.load(open(mmpath))
    deltas, why = marg_band_deltas(LEG_A_ARCHIVED)
    if deltas is None:
        print('FAIL marginals: %s' % why)
        return 2
    lines, rc = marg_tables(entries, mm, deltas, session)
    for l in lines:
        print(l)
    return rc

def main(argv):
    mode = None
    twin = None
    opts = ('--results', '--journal', '--split-manifest', '--kernel-manifest',
            '--marginal-manifest')
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ('--static', '--fixtures', '--splitcases', '--splits',
                 '--kernels', '--leg-a', '--attrib', '--attribcases',
                 '--marginal-kernels', '--marginalcases', '--marginals',
                 '--leg-b'):
            mode = a
        elif a == '--twin' and i + 1 < len(argv):
            i += 1
            twin = argv[i]
        elif a in opts and i + 1 < len(argv):
            i += 1
        elif a == '--dry' and mode in ('--leg-a', '--leg-b'):
            pass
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
        return run_splits([twin] if twin else None)
    if mode == '--kernels':
        return run_kernels()
    if mode == '--attrib':
        return run_attrib(argv)
    if mode == '--attribcases':
        return run_attribcases()
    if mode == '--marginal-kernels':
        return run_marginal_kernels()
    if mode == '--marginalcases':
        return run_marginalcases()
    if mode == '--marginals':
        return run_marginals(argv)
    if mode == '--leg-a':
        import probe_speed26_lega
        return probe_speed26_lega.main([a for a in argv if a != '--leg-a'])
    if mode == '--leg-b':
        import probe_speed26_lega
        return probe_speed26_lega.main([a for a in argv if a != '--leg-b'],
                                       leg='B')
    print(__doc__)
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
