#!/usr/bin/env python3
"""Phase 27 Task 2: the law 10 pre-probe - does a rule-19 cursor win a
promote channel in the twins' hot loops, before any card time is spent?

Law 10 (docs/superpowers/specs/2026-12-20-kiln-phase27-speed-rule-design.md):
the speed rule's win in the byte-array loops exists ONLY IF the synthesized
cursor slot ends up in a register. This tool builds the five kbench twins
`kiln -O -S` (the repo build, PC). For every twin whose hot loop carries a
`# KOPTFIRE 19` stamp it checks the emitted face for register-direct cursor
accesses: a promoted cursor's slot offset (census name `@19c<n>`, printed by
KOPT_TRACE=1) has NO `[r7, #off]` or `subw rX, r7, #off` reference left in
the firing window, its loop-entry init spells `mov rP, r0` with rP a channel
register (cc's promote pool r4/r5/r6/r10/r11), the in-loop accesses ride
`mov rD, rP` + a data access through [rD] (or the folded shape where the
peeper ate the shim and the access reads [rP] outright), and the latch writes
the bump back with `mov rP, rD`. The promote decisions themselves come from a
-DKOPT_TRACE kiln rebuilt every run (the xcheck_promote23 recipe: a receipt
tool never trusts a stale binary): its KOPTPROM/KOPTSEL/KOPTSLOT lines and
the cursor census lines are stamped into the report verbatim, loop body too.

A twin's hot loop that carries no cursor (rule 19 refused it: wordfreq's
scan nests loops, hexfmt's scan latches more than once) has no channel to
win: it is reported and excluded, exactly as law 10 words it ("the twins'
hot loops" means the loops the rule fires in). argwalk never fires at all.

exit 0 GO:   every stamped twin hot loop reads and bumps its cursor through
             a channel register (or vacuously: no twin has a stamped hot loop).
exit 1 NO-GO: a stamped hot loop still reads or bumps its cursor through
             [r7, #off]. Per law 10 the phase then KILLS on the PC with this
             emission evidence recorded; no card session runs.

Usage (one command, deterministic; run `make` first for the repo kiln):
  python3 tools/preprobe27.py
"""
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
KB = os.path.join(ROOT, 'tests', 'kbench')
OUT = os.path.join(ROOT, 'build', 'preprobe27')
TRACE_KILN = os.path.join(OUT, 'kiln_trace')
TWINS = ['checksum', 'hexfmt', 'linecount', 'wordfreq', 'argwalk']
POOL = ('r4', 'r5', 'r6', 'r10', 'r11')

# twin -> (face line, k-th occurrence) locating its hot loop: the smallest
# backward loop containing that line (phase 26's trip-count table: checksum
# roll 55.1M, linecount scan 24.8M, hexfmt scan 8.3M, wordfreq token walk
# 8.3M). checksum: the `* 31` of the digest fold; linecount: the `== 9` tab
# test; hexfmt: the `out[j] = 32` space store; wordfreq: the first `== 13`
# whitespace test, which sits in the a-walk (the twins' word-walk loops nest
# loops, refuse rule 19, and carry no cursor: the tool reports that). Finger-
# prints are constant-materialization lines, immune to the promote rewrites
# the probe is about to cause.
HOT_LINE = {
    'checksum': ('\tmovw\tr0, #31', 1),
    'linecount': ('\tmovw\tr0, #9', 1),
    'hexfmt': ('\tmovw\tr0, #32', 1),
    'wordfreq': ('\tmovw\tr0, #13', 1),
}

LBL_RE = re.compile(r'^kL\d+:$')
BR_RE = re.compile(r'^\tb\w*(?:\.w)?\t(kL\d+)$')
MOV_POOL_R0 = re.compile(r'^\tmov\t(r(?:[0-9]|1[0-5])), r0$')
MOV_POOL_R = re.compile(r'^\tmov\t(r(?:[0-9]|1[0-5])), r(?:[0-9]|1[0-5])$')
ACCESS = re.compile(r'^\t(ldr|ldrb|ldrh|str|strb|strh)\tr(?:[0-9]|1[0-5]), \[(r(?:[0-9]|1[0-5]))\]$')


def fail(msg):
    print('FAIL: ' + msg)
    sys.exit(1)


def build_trace():
    """gcc -DKOPT_TRACE host kiln (rebuilt every run); STDERR only, the
    emitted text is unchanged by the define (the phase 23 xcheck recipe)"""
    os.makedirs(OUT, exist_ok=True)
    srcs = [os.path.join(ROOT, 'src', 'kiln', f)
            for f in sorted(os.listdir(os.path.join(ROOT, 'src', 'kiln')))
            if f.endswith('.c')]
    cmd = (['gcc', '-O2', '-w', '-DKOPT_TRACE', '-I', ROOT,
            '-I', os.path.join(ROOT, 'src', 'kiln'), '-o', TRACE_KILN] + srcs)
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        fail('trace build failed: %s' % (r.stderr or r.stdout))


def kiln(twin, exe, env=None):
    """one `kiln -O -S` over a twin: returns (face lines, stderr lines)"""
    src = os.path.join(KB, twin + '.kiln')
    out = os.path.join(OUT, twin + '.s')
    e = dict(os.environ)
    if env:
        e.update(env)
    r = subprocess.run([exe, '-O', '-S', '-o', out, src],
                       capture_output=True, text=True, cwd=ROOT,
                       env=e, timeout=300)
    if r.returncode != 0:
        fail('%s: %s -O -S failed: %s' % (twin, exe, r.stderr.strip() or r.stdout.strip()))
    return open(out, encoding='utf-8').read().split('\n'), r.stderr.split('\n')


def cursors_of(census):
    """the KOPT_TRACE=1 slot census: @19c<n> -> (r7 frame offset, raw line)"""
    out = {}
    for l in census:
        m = re.match(r'^prom (@19c\d+) off=(-?\d+) [plc] esc=\d$', l)
        if m:
            out[m.group(1)] = (int(m.group(2)), l)
    return out


def stamps_of(face):
    return [l for l in face if l.startswith('# KOPTFIRE 19 ')]


def windows_of(face):
    """fn name -> (start, end) face-line ranges: the NAME: head (whose prior
    line is .global NAME) through the next head or file tail"""
    heads = [i for i in range(1, len(face))
             if face[i - 1].startswith('\t.global\t')
             and face[i].endswith(':') and face[i][:-1] == face[i - 1][9:]]
    heads.append(len(face))
    return {face[h][:-1]: (h, heads[k + 1]) for k, h in enumerate(heads[:-1])}


def loops_of(face, lo, hi):
    """backward-branch loops in [lo, hi): (label line, widest back edge)"""
    defs = {face[i]: i for i in range(lo, hi) if LBL_RE.match(face[i])}
    ends = {}
    for i in range(lo, hi):
        m = BR_RE.match(face[i])
        if m and m.group(1) + ':' in defs and defs[m.group(1) + ':'] <= i:
            ends[m.group(1) + ':'] = max(ends.get(m.group(1) + ':', -1), i)
    return [(defs[k], ends[k]) for k in sorted(ends)]


def frame_ref(line, off):
    """line reads/writes r7 slot `off` through the frame: [r7, #off] under
    any load/store, or the `subw rX, r7, #|off|` anchor spelling"""
    if off >= 0:
        return False
    return (re.search(r'\[r7, #%d\]' % off, line) is not None
            or re.search(r'r7, #%d$' % -off, line) is not None)


def hot_loop(face, twin, lo, hi):
    """the twin's hot loop as (start, end) face lines: the smallest backward
    loop containing the fingerprint's k-th occurrence, or None"""
    spec = HOT_LINE.get(twin)
    if spec is None:
        return None
    fp, kth = spec
    hits = [i for i, l in enumerate(face) if l == fp]
    if len(hits) < kth:
        fail('%s: hot-loop fingerprint %r occurs %d time(s), wanted %d '
             '(the tool spec needs a refresh)' % (twin, fp, len(hits), kth))
    hit = hits[kth - 1]
    best = None
    for a, b in loops_of(face, lo, hi):
        if a <= hit <= b and (best is None or b - a < best[1] - best[0]):
            best = (a, b)
    return best


def entry_block(face, lo, a):
    """the lines run once per entry just above header line a: back to the
    last label/branch (a cursor init never crosses one), capped at 28"""
    i = a - 1
    n = 0
    while i > lo and n < 28 and not LBL_RE.match(face[i]) and not BR_RE.match(face[i]):
        i = i - 1
        n = n + 1
    return i + 1


def main():
    if not os.path.exists(KILN):
        fail('no %s binary, run `make`' % KILN)
    build_trace()
    print('kiln phase 27 task 2 - law 10 pre-probe (PC, no card time)')
    print('regenerate: python3 tools/preprobe27.py   (make first)')
    print('corpus: kiln -O -S over tests/kbench/{%s}.kiln' % ','.join(TWINS))
    print('channel pool: %s (cc regnm order, promote rule 14)' % ' '.join(POOL))
    print('')
    go = True
    for twin in TWINS:
        face, _ = kiln(twin, KILN)
        _, census = kiln(twin, KILN, env={'KOPT_TRACE': '1'})
        _, trace = kiln(twin, TRACE_KILN)
        cursors = cursors_of(census)
        stamps = stamps_of(face)
        wins = windows_of(face)
        print('=' * 72)
        print('twin %s: %d KOPTFIRE 19 stamp(s), %d cursor slot(s)'
              % (twin, len(stamps), len(cursors)))
        for s in stamps:
            print('  %s' % s)
        for name in sorted(cursors):
            print('  census: %s' % cursors[name][1])
        if not stamps and not cursors:
            print('  no rule-19 firings: no cursor, no channel to win; the twin '
                  'is outside the verdict (its face is pinned by the '
                  'zero-firing collateral check)')
            print('  VERDICT: not applicable (no stamp)')
            continue
        promote_lines = [l for l in trace
                         if l.startswith(('KOPTPROM ', 'KOPTSEL ', 'KOPTSLOT '))]
        flagged = {}
        for l in promote_lines:
            m = re.match(r'^KOPTPROM (\d+) (-?\d+)$', l)
            if m:
                flagged.setdefault(int(m.group(1)), set()).add(int(m.group(2)))
        coffs = set(o for o, _ in cursors.values())
        wids = [w for w, offs in flagged.items() if coffs <= offs]
        if not wids:
            fail('%s: no promote window carries the cursor flags %s'
                 % (twin, sorted(coffs)))
        wid = max(wids, key=lambda w: len(flagged[w] & coffs))
        for l in promote_lines:
            if l.startswith(('KOPTSEL %d ' % wid, 'KOPTSLOT %d ' % wid)):
                print('  trace: %s' % l)
        sel = {}
        for l in promote_lines:
            m = re.match(r'^KOPTSLOT %d (\d+) (-?\d+) (-?\d+)$' % wid, l)
            if m:
                sel[int(m.group(2))] = int(m.group(3))
        fname = stamps[0].split()[3]
        if fname not in wins:
            fail('%s: stamp names %s, no such window on the face' % (twin, fname))
        lo, hi = wins[fname]
        push = [l for l in face[lo:hi] if l.startswith('\tpush\t{')]
        print('  window %s prologue: %s' % (fname, push[0] if push else '?'))
        status = {}
        for name, (off, _) in sorted(cursors.items()):
            refs = [i for i in range(lo, hi) if frame_ref(face[i], off)]
            status[name] = ('frame' if refs else 'channel',
                            sel.get(off, -1), refs)
        for name in sorted(status, key=lambda n: cursors[n][0]):
            kind, reg, refs = status[name]
            print('  cursor %-7s off=%-5d %s%s'
                  % (name, cursors[name][0],
                     ('r%d' % reg) if kind == 'channel' and reg >= 0 else 'NOT promoted',
                     '' if kind == 'channel' else
                     ' (%d frame ref(s), first at face line %d)' % (len(refs), refs[0] + 1)))
        hot = hot_loop(face, twin, lo, hi)
        if hot is None:
            print('  hot loop: not found on the face (tool needs a refresh)')
            go = False
            continue
        a, b = hot
        e = entry_block(face, lo, a)
        print('  hot loop: lines %d-%d (%d lines); entry block lines %d-%d'
              % (a + 1, b + 1, b - a + 1, e + 1, a))
        for i in range(e, b + 1):
            print('    %s' % face[i])
        # which cursors drive this loop: any frame ref inside, or (promoted)
        # the cursor's channel register moving through the body
        hot_names = []
        for name, (off, _) in sorted(cursors.items(), key=lambda kv: kv[1][0]):
            kind, reg, _ = status[name]
            if kind == 'frame':
                if any(frame_ref(face[i], off) for i in range(a, b + 1)):
                    hot_names.append(name)
            elif reg >= 0:
                rp = 'r%d' % reg
                if any(re.match(r'^\tmov\tr(?:[0-9]|1[0-5]), %s$' % rp, face[i])
                       or re.match(r'^\tmov\t%s, r(?:[0-9]|1[0-5])$' % rp, face[i])
                       for i in range(a, b + 1)):
                    hot_names.append(name)
        print('  hot loop carries: %s'
              % (' '.join('%s(off=%d,%s)' % (n, cursors[n][0], status[n][0])
                          for n in hot_names) or 'no rule-19 cursor'))
        if not hot_names:
            print('  hot loop unfired (rule 19 refused it): outside the law 10 '
                  'verdict, its emission stays today\'s code')
            print('  VERDICT: not applicable (hot loop unfired)')
            continue
        ok = True
        for name in hot_names:
            kind, reg, refs = status[name]
            rp = 'r%d' % reg
            if kind != 'channel' or reg < 0:
                ok = False
                print('  HOT CURSOR %s still frame-resident: law 10 declines' % name)
                continue
            init = any(MOV_POOL_R0.match(face[i]) and MOV_POOL_R0.match(face[i]).group(1) == rp
                       for i in range(e, a))
            feed = False
            for i in range(a, b):
                # promote's move feeding an [rD] access, or the folded shape
                # where the peeper ate the shim and the access reads through
                # the channel register itself (ldrb r0, [r11]): the stronger
                # answer, and the one the shipped pass produces
                m = re.match(r'^\tmov\t(r(?:[0-9]|1[0-5])), %s$' % rp, face[i])
                n2 = ACCESS.match(face[i + 1])
                n1 = ACCESS.match(face[i])
                if (m and n2 and n2.group(2) == m.group(1)) or \
                        (n1 and n1.group(2) == rp):
                    feed = True
            back = any(MOV_POOL_R.match(face[i]) and MOV_POOL_R.match(face[i]).group(1) == rp
                       for i in range(a, b + 1))
            if not (init and feed and back):
                ok = False
                print('  HOT CURSOR %s promoted to %s but the entry init / '
                      'access feed / latch writeback was not all found '
                      '(init=%d feed=%d back=%d)' % (name, rp, init, feed, back))
        print('  VERDICT: %s' % ('stamped hot loop cursors register-direct (%s)'
                                 % ' '.join('%s=%s' % (n, 'r%d' % status[n][1])
                                            for n in hot_names) if ok
                                 else 'NO-GO'))
        if not ok:
            go = False
    print('=' * 72)
    print('PRE-PROBE 27: %s'
          % ('GO - every stamped hot loop reads and bumps its cursor through '
             'a promote channel'
             if go else 'NO-GO - a stamped hot loop still pays [r7, #off]; '
             'kill the phase on the PC'))
    sys.exit(0 if go else 1)


if __name__ == '__main__':
    main()
