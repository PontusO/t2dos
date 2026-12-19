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
(later phase tasks add --splits / --kernels / --leg-a / --attrib to this
dispatch; --static stays self-contained.)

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
    pointer) within the first 3 instructions at the branch target."""
    if target not in at:
        return False
    for x in order[at[target]:at[target] + 3]:
        if re.match(r'^addw r\d+, r9, #', '%s %s' % (x['mn'], x['ops'])):
            return True
    return False


def tally(body, order, at, lo, hi):
    """Tag every body slot; return (class counts, guard count, residual lines)."""
    cnt = dict.fromkeys(CLASSES, 0)
    tag = [None] * len(body)
    guard = [0]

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
            guard[0] += 1
            for j in range(i - 1, -1, -1):
                if tag[j] is None and body[j]['mn'] in ('cmp', 'tst'):
                    tag[j] = 'guard'
                    guard[0] += 1
                    break
        else:
            tag[i] = 'branch'
            cnt['branch'] += 1

    # pass B: simple instruction shapes
    for i, x in enumerate(body):
        if tag[i]:
            continue
        src = re.sub(r'^\S+?, ', '', x['ops'])
        if x['mn'] in MOV_IMM:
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
    return cnt, guard[0], [x for i, x in enumerate(body) if tag[i] is None]


def classify_pair(kiln, cc, ke, ce):
    """RED step: matchers stubbed, loops and counts only."""
    return [], []


def classify_pair_full(kiln, cc, ke, ce):
    klo, khi = span_t(ke)
    clo, cchi = span_t(ce)
    kb, cb = body_of(kiln, klo, khi), body_of(cc, clo, cchi)
    ko = {x['addr']: i for i, x in enumerate(kiln)}
    co = {x['addr']: i for i, x in enumerate(cc)}
    kc, kg, kres = tally(kb, kiln, ko, klo, khi)
    cc_, cg, cres = tally(cb, cc, co, clo, cchi)
    rows = [(n, kc[n], cc_[n]) for n in CLASSES if kc[n] != cc_[n]]
    disc = []
    if kg != cg:
        disc.append(('guard', kg, cg, (kres if kg > cg else cres), kg + cg,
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


# -------------------------------------------------------------------- static
def run_static(twins):
    fail('--static curation lands in Task 0 step 3')


def main(argv):
    mode = None
    twin = None
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ('--static', '--fixtures'):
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
    print(__doc__)
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
