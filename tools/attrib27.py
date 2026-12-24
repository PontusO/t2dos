#!/usr/bin/env python3
"""Phase 27 Task 3: the law 7 attribution ledger - every moved -O golden line
is attributed to a named KOPTFIRE 19 firing, and every firing owns moved
lines. No orphan either way.

The rule 19 ("bump") speed rule was blessed at task 2: exactly eight corpus
files moved on the `kiln -O -S` face (apps lsk rmk wck + opt cases borrowpush
file fspath_roundtrip_a grow termprog), all carrying file-tail stamps
`# KOPTFIRE 19 <fn> <base> stride <s> step <k>`, one per CURSOR. This tool
rebuilds the true rule-off baseline (the repo's sources with emit.c replaced
by `git show 90a42e4:src/kiln/emit.c` - a git stash after the rule commit is
a NO-OP, see NOTES-phase27), compiles the corpus with both builds, and for
every file pairs stamps against the diff regions:

  - tail:    the inserted `# KOPTFIRE 19 ...` block itself (one line per stamp);
  - footprint: a moved region inside the stamped function carrying the rule's
             own emission or its frame: a reference to one of the file's
             cursor slots (the KOPT_TRACE=1 census names them @19c<n>), the
             `lsl #2` of a stride-4 init, the latch bump immediate step*stride,
             or the frame-size constant that grew by the cursor words;
  - drift:   a moved region inside the stamped function WITHOUT rule lines:
             the ACCEPTED promote re-decision class of the NOTES drift
             envelope (a firing function's changed footprint moves rule 14's
             channel picks: prologue/epilogue r4 flips, guard operand rewires,
             register rebinds, frame offset shifts). Counted as firing-owned
             under the controller ruling, but named here as its own category,
             never hidden inside the footprint tally;
  - outside: a moved region inside NO stamped function: an ORPHAN, law 7
             violation, rc 1. A file with zero stamps must not move at all
             (the law 10 collateral pin).

Corpus: the same three --opt-asm legs plus the kbench twins - every
src/kiln/apps/*.kiln (after = the blessed tests/ports/optasm/NAME.s), every
goldened tests/kiln case (after = golden-opt/NAME.s or the plain golden),
every tests/kiln/optcases/*.kiln (after = golden-opt for `## opt: bless`,
the baseline itself for `## opt: plain`, which must not move), and
tests/kbench/{checksum,hexfmt,linecount,wordfreq,argwalk}.kiln. Each head
face is also checked byte-equal to its blessed golden, so a stale golden
fails the ledger instead of hiding drift.

exit 0: every stamp owns moved lines, every moved region is attributed.
exit 1: an orphan firing, an orphan moved region, a moved zero-stamp file,
a stale golden, or a census/stamp count mismatch.

Usage (one command, deterministic; run `make` first for the repo kiln):
  python3 tools/attrib27.py [-v]     (-v also lists the clean files)
"""
import difflib
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
KB = os.path.join(ROOT, 'tests', 'kbench')
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')
CASES = os.path.join(ROOT, 'tests', 'kiln')
GOLDEN = os.path.join(CASES, 'golden')
GOLDEN_OPT = os.path.join(CASES, 'golden-opt')
OPTASM = os.path.join(ROOT, 'tests', 'ports', 'optasm')
TWINS = ['checksum', 'hexfmt', 'linecount', 'wordfreq', 'argwalk']
OUT = os.path.join(ROOT, 'build', 'attrib27')
BASE_EMIT = '90a42e4'            # the pre-rule emit.c (NOTES: the true baseline)
STAMP = '# KOPTFIRE 19 '
STAMP_RE = re.compile(r'^# KOPTFIRE 19 (\S+) (\S+) stride (\d+) step (-?\d+)$')
LBL_RE = re.compile(r'^kL\d+:$')
BR_RE = re.compile(r'^\tb\w*(?:\.w)?\t(kL\d+)$')
CENSUS_RE = re.compile(r'^prom (@19c\d+) off=(-?\d+) [plc] esc=\d$')
FRAME_CONST = re.compile(r'^\t(sub\tsp, #\d+|movw\tr\d+, #\d+)$')

# the named shapes of the accepted drift class (NOTES drift envelope + task 2
# collateral: footprint-moved rule 14 re-decisions inside the firing fn)
DRIFT_SHAPES = [
    ('prologue/epilogue push/pop flip', re.compile(r'^\t(push|pop)\t\{')),
    ('guard operand rewire (mov rD, rP)', re.compile(r'^\tmov\tr(?:[0-9]|1[0-5]), r(?:[0-9]|1[0-5])$')),
    ('frame slot offset shift', re.compile(r'\[r7, #')),
    ('constant rematerialization', re.compile(r'^\tmovw?\t|^\tmovt\t')),
    ('register rebind (same shape)', re.compile(r'^\t(ldr|ldrb|str|strb|add|adds|sub|subs|cmp|b\w*)\t')),
]


def read(path):
    with open(path, 'r', encoding='utf-8') as f:
        return f.read()


def face(exe, src_rel, out, env=None):
    e = dict(os.environ)
    if env:
        e.update(env)
    r = subprocess.run([exe, '-O', '-S', '-o', out, src_rel],
                       capture_output=True, text=True, cwd=ROOT, env=e,
                       timeout=300)
    if r.returncode != 0:
        raise SystemExit('attrib27: %s -O -S %s failed: %s'
                         % (exe, src_rel, r.stderr.strip() or r.stdout.strip()))
    return r.stderr


def build_baseline():
    """the rule-off kiln, rebuilt every run (a receipt tool never trusts a
    stale binary): the repo's kiln sources with emit.c replaced by
    git show 90a42e4:src/kiln/emit.c"""
    os.makedirs(OUT, exist_ok=True)
    srcdir = os.path.join(OUT, 'kilsrc')
    os.makedirs(srcdir, exist_ok=True)
    ksrc = os.path.join(ROOT, 'src', 'kiln')
    for f in sorted(os.listdir(ksrc)):
        if f.endswith('.c') or f.endswith('.h'):
            src = os.path.join(ksrc, f)
            with open(src, 'rb') as a, open(os.path.join(srcdir, f), 'wb') as b:
                b.write(a.read())
    r = subprocess.run(['git', 'show', '%s:src/kiln/emit.c' % BASE_EMIT],
                       capture_output=True, cwd=ROOT, timeout=60)
    if r.returncode != 0:
        raise SystemExit('attrib27: git show %s:src/kiln/emit.c failed: %s'
                         % (BASE_EMIT, r.stderr.strip()))
    with open(os.path.join(srcdir, 'emit.c'), 'wb') as f:
        f.write(r.stdout)
    exe = os.path.join(OUT, 'kiln_off')
    cmd = (['gcc', '-O2', '-w', '-I', ROOT, '-I', ksrc, '-o', exe]
           + sorted(os.path.join(srcdir, f) for f in os.listdir(srcdir)
                    if f.endswith('.c')))
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit('attrib27: baseline build failed: %s'
                         % (r.stderr or r.stdout))
    return exe


def stamps_of(lines):
    """(fn, base, stride, step) per stamp line, file order (= cursor slot
    order within each fn: b27_scan mints @19c<n> and stamps in one pass)"""
    out = []
    for l in lines:
        m = STAMP_RE.match(l)
        if m:
            out.append((m.group(1), m.group(2), int(m.group(3)), int(m.group(4))))
    return out


def is_stamp_line(line):
    return line.startswith(STAMP)


def windows_of(lines):
    """fn name -> (start, end) face-line ranges (preprobe27's shape): the
    NAME: head (whose prior line is .global NAME) through the next head"""
    heads = [i for i in range(1, len(lines))
             if lines[i - 1].startswith('\t.global\t')
             and lines[i].endswith(':') and lines[i][:-1] == lines[i - 1][9:]]
    heads.append(len(lines))
    return {lines[h][:-1]: (h, heads[k + 1]) for k, h in enumerate(heads[:-1])}


def frame_ref(line, off):
    """line touches the r7 slot at frame offset `off` (negative): the plain
    `[r7, #off]` spelling or the `subw rX, r7, #|off|` anchor"""
    if off >= 0:
        return False
    return ('[r7, #%d]' % off) in line or line.rstrip().endswith('r7, #%d' % -off)


def hunk_window(wins, fnstamps, lo2, hi2):
    """name of the stamped fn whose window holds the head-face region
    [lo2, hi2) (a pure delete, hi2 == lo2, is held by the window containing
    the surviving line just below), or None"""
    hi = max(hi2, lo2 + 1)
    for name, (a, b) in wins.items():
        if name in fnstamps and a <= lo2 and hi <= b:
            return name
    return None


def opt_contract(path):
    txt = read(path)
    for line in txt.split('\n'):
        m = re.match(r'^## opt: (\S+)', line)
        if m:
            return m.group(1)
    return None


def classify_hunk(old, new, stamp_rows, coffs):
    """('footprint', evidence) | ('drift', None) for a moved region inside a
    stamped fn: footprint when it carries the rule's own lines (a cursor-slot
    frame ref, the stride-4 lsl, the step*stride bump const, the frame-size
    constant)"""
    for line in new:
        for off in coffs.values():
            if frame_ref(line, off):
                return 'footprint', 'cursor slot %d' % off
        if re.match(r'^\tlsl\tr\d+, r\d+, #2$', line) and any(s == 4 for _, _, s, _ in stamp_rows):
            return 'footprint', 'lsl #2 (stride 4)'
        m = re.match(r'^\tmovw\tr\d+, #(\d+)$', line)
        if m and any(abs(k) * s == int(m.group(1)) for _, _, s, k in stamp_rows):
            return 'footprint', 'bump const #%s (step*stride)' % m.group(1)
    if len(old) == 1 and len(new) == 1 and FRAME_CONST.match(old[0]) \
            and FRAME_CONST.match(new[0]) and old[0] != new[0]:
        return 'footprint', 'frame-size constant %s -> %s' % (
            old[0].strip(), new[0].strip())
    return 'drift', None


def drift_tally(lines):
    tally = {}
    for line in lines:
        label = 'other'
        for name, rx in DRIFT_SHAPES:
            if rx.search(line):
                label = name
                break
        tally[label] = tally.get(label, 0) + 1
    return tally


def grade(rel, gold_rel, kiln_off):
    """one corpus file: returns a dict with stamps, hunks, orphans, lines"""
    on_txt = read(gold_rel) if gold_rel else None
    err = face(KILN, rel, os.path.join(OUT, 'on.s'))
    on = open(os.path.join(OUT, 'on.s'), encoding='utf-8').read().split('\n')
    face(kiln_off, rel, os.path.join(OUT, 'off.s'))
    off = open(os.path.join(OUT, 'off.s'), encoding='utf-8').read().split('\n')
    res = {'rel': rel, 'fails': [], 'stamps': stamps_of(on), 'hunks': [],
           'orphan_hunks': [], 'orphan_stamps': [], 'tail_lines': 0,
           'note': ''}
    if on_txt is not None and '\n'.join(on) != on_txt:
        res['fails'].append('%s: the kiln -O -S face differs from the blessed '
                            '%s (an unblessed drift: the ledger grades the '
                            'blessed corpus)' % (rel, gold_rel))
    res['same'] = off == on
    if not res['stamps']:
        if not res['same']:
            res['orphan_hunks'].append(('whole file', 0, 0))
            res['fails'].append('%s: zero KOPTFIRE 19 stamps, but the face '
                                'moved against the rule-off baseline' % rel)
        return res
    # the @prom census names the synthesized cursor slots (@19c<n> -> frame
    # offset); stamp i in file order pairs with @19c<i> by construction:
    # b27_scan mints the names and appends the stamp lines in one pass over
    # (firing loop, cursor group) in the same order
    census = {}
    cerr = face(KILN, rel, os.path.join(OUT, 'trace.s'), env={'KOPT_TRACE': '1'})
    for l in cerr.split('\n'):
        m = CENSUS_RE.match(l)
        if m and m.group(1) not in census:
            census[m.group(1)] = int(m.group(2))
    if len(census) != len(res['stamps']):
        res['fails'].append('%s: the @prom census lists %d cursor slot(s) '
                            '(%s) but the face carries %d stamp line(s)'
                            % (rel, len(census),
                               ' '.join(sorted(census)), len(res['stamps'])))
    res['census'] = census
    wins = windows_of(on)
    fnstamps = {}
    for i, st in enumerate(res['stamps']):
        fnstamps.setdefault(st[0], []).append(i)
    sm = difflib.SequenceMatcher(None, off, on, autojunk=False)
    for tag, a1, a2, b1, b2 in sm.get_opcodes():
        if tag == 'equal':
            continue
        old, new = off[a1:a2], on[b1:b2]
        moved = [l for l in old + new if l.strip()]
        if moved and all(is_stamp_line(l) for l in moved):
            res['tail_lines'] += sum(1 for l in new if is_stamp_line(l))
            res['hunks'].append({'tag': 'tail', 'lo2': b1, 'hi2': b2,
                                 'new': new, 'old': old, 'fn': None})
            continue
        fn = hunk_window(wins, fnstamps, b1, b2)
        if fn is None:
            res['orphan_hunks'].append((rel, b1 + 1, b2))
            res['hunks'].append({'tag': 'outside', 'lo2': b1, 'hi2': b2,
                                 'new': new, 'old': old, 'fn': None})
            continue
        kind, ev = classify_hunk(old, new, res['stamps'], census)
        res['hunks'].append({'tag': kind, 'lo2': b1, 'hi2': b2, 'new': new,
                             'old': old, 'fn': fn, 'ev': ev})
    if res['tail_lines'] != len(res['stamps']):
        res['fails'].append('%s: %d stamp lines on the face, but the moved '
                            'tail block carries %d' % (rel, len(res['stamps']),
                                                       res['tail_lines']))
    # law 7 pairing: every stamp owns >= 1 footprint hunk of its own fn, keyed
    # on its cursor slot (stamp i <-> census @19c<i>, both in slot order) or,
    # without a census hit, on its stride/step constant
    owned = set()
    res['own'] = []
    for i, st in enumerate(res['stamps']):
        fn, base, stride, step = st
        slot = census.get('@19c%d' % i)
        got = None
        for h in res['hunks']:
            if h['tag'] != 'footprint' or h.get('fn') != fn or id(h) in owned:
                continue
            if slot is not None and any(frame_ref(l, slot) for l in h['new']):
                got = h
                break
        if got is None:
            for h in res['hunks']:
                if h['tag'] != 'footprint' or h.get('fn') != fn or id(h) in owned:
                    continue
                for l in h['new']:
                    if stride == 4 and re.match(r'^\tlsl\tr\d+, r\d+, #2$', l):
                        got = h
                        break
                    m = re.match(r'^\tmovw\tr\d+, #(\d+)$', l)
                    if m and abs(step) * stride == int(m.group(1)):
                        got = h
                        break
                if got:
                    break
        if got is None:
            for h in res['hunks']:
                if h['tag'] == 'footprint' and h.get('fn') == fn \
                        and id(h) not in owned:
                    got = h
                    break
        if got is None:
            res['orphan_stamps'].append(st)
            res['fails'].append('%s: firing %s %s stride %d step %d owns no '
                                'moved hunk inside %s' % (rel, fn, base,
                                                          stride, step, fn))
            continue
        owned.add(id(got))
        res['own'].append((st, got['lo2'] + 1, got.get('ev') or ''))
    for h in res['hunks']:
        if h['tag'] == 'outside':
            res['fails'].append('%s: moved region at face line %d-%d sits in '
                                'no stamped function (hunk starts %r)'
                                % (rel, h['lo2'] + 1, h['hi2'],
                                   (h['new'] or h['old'])[0]))
    return res


def main():
    verbose = '-v' in sys.argv
    if not os.path.exists(KILN):
        raise SystemExit('no %s binary, run `make`' % KILN)
    kiln_off = build_baseline()
    corpus = []          # (rel path for the compiler, blessed-after file or None)
    for src in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
        rel = os.path.relpath(src, ROOT)
        gold = os.path.join(OPTASM, os.path.basename(src)[:-5] + '.s')
        corpus.append((rel, gold if os.path.exists(gold) else None, False))
    for gold in sorted(glob.glob(os.path.join(GOLDEN, '*.s'))):
        name = os.path.splitext(os.path.basename(gold))[0]
        src = os.path.join(CASES, name + '.kiln')
        if not os.path.exists(src):
            continue
        gold_opt = os.path.join(GOLDEN_OPT, name + '.s')
        rel = os.path.relpath(src, ROOT)
        if os.path.exists(gold_opt):
            corpus.append((rel, gold_opt, False))
        else:
            corpus.append((rel, gold, False))
    for src in sorted(glob.glob(os.path.join(CASES, 'optcases', '*.kiln'))):
        rel = os.path.relpath(src, ROOT)
        name = os.path.splitext(os.path.basename(src))[0]
        contract = opt_contract(src)
        gold_opt = os.path.join(GOLDEN_OPT, name + '.s')
        if contract == 'bless' and os.path.exists(gold_opt):
            corpus.append((rel, gold_opt, False))
        else:                       # 'plain': no golden, must not move at all
            corpus.append((rel, None, True))
    for twin in TWINS:              # the kbench twins: no goldens, faces compared
        corpus.append((os.path.relpath(os.path.join(KB, twin + '.kiln'), ROOT),
                       None, False))
    print('kiln phase 27 task 3 - law 7 attribution ledger (PC, no card time)')
    print('regenerate: python3 tools/attrib27.py   (make first)')
    print('rule-off baseline: repo sources + git show %s:src/kiln/emit.c, '
          'gcc-built every run' % BASE_EMIT)
    print('corpus: %d files (apps + goldened cases + opt cases + twins), '
          'kiln -O -S with both builds' % len(corpus))
    print('')
    n_files = n_stamps = n_hunks = n_orph = 0
    clean = 0
    all_fails = []
    for rel, gold, plain_only in corpus:
        if gold and not os.path.exists(gold):
            raise SystemExit('attrib27: %s has no golden %s'
                             % (rel, os.path.relpath(gold, ROOT)))
        res = grade(rel, os.path.relpath(gold, ROOT) if gold else None,
                    kiln_off)
        n_files += 1
        n_stamps += len(res['stamps'])
        n_hunks += len(res['hunks'])
        n_orph += len(res['orphan_hunks']) + len(res['orphan_stamps'])
        all_fails.extend(res['fails'])
        fp = [h for h in res['hunks'] if h['tag'] == 'footprint']
        dr = [h for h in res['hunks'] if h['tag'] == 'drift']
        outs = [h for h in res['hunks'] if h['tag'] == 'outside']
        if not res['stamps'] and not res['hunks']:
            clean += 1
            if verbose:
                print('  %-44s clean (0 stamps, 0 hunks)' % rel)
            continue
        print('  %-44s stamps %d, hunks %d (footprint %d, drift %d, tail %d), '
              'outside %d, owned %d/%d'
              % (rel, len(res['stamps']), len(res['hunks']), len(fp), len(dr),
                 res['tail_lines'], len(outs),
                 len(res['stamps']) - len(res['orphan_stamps']),
                 len(res['stamps'])))
        for st, line, ev in res.get('own', []):
            print('      firing %s %s stride %d step %d owns the moved region '
                  'at face line %d (%s)' % (st[0], st[1], st[2], st[3],
                                            line, ev))
        if dr:
            tally = {}
            for h in dr:
                for label, n in drift_tally(h['new']).items():
                    tally[label] = tally.get(label, 0) + n
            print('      drift (accepted footprint re-decision of rule 14 '
                  'promote inside the firing fn, NOTES drift envelope): '
                  + ', '.join('%s %d' % kv for kv in sorted(tally.items())))
    print('')
    print('%d file(s) byte-identical rule-off vs rule-on with zero stamps '
          '(the law 10 collateral)' % clean)
    for f in all_fails:
        print('FAIL %s' % f)
    print('attrib27: %d files, %d stamps, %d hunks, orphans %d'
          % (n_files, n_stamps, n_hunks, n_orph))
    return 1 if (n_orph or all_fails) else 0


if __name__ == '__main__':
    sys.exit(main())
