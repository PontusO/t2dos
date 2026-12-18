#!/usr/bin/env python3
"""Phase-25 dead-trap pricing probe (spec
2026-12-17-kiln-phase25-dead-trap-removal-design.md): what optk rule 18 could
legally delete, priced BEFORE any compiler change, on BOTH optimized faces.

One command, reproducible (the fingerprint_promote law): every table in
docs/NOTES-phase25.md must equal this probe's printed output byte-for-byte.
The probe is READ-ONLY over the corpora and changes no compiler byte: no
golden, no src/, no root/. --emit regenerates both faces' corpora.

Corpora (the phase-24 corpus law, both faces):
  -Os  all 17 src/kiln/apps/*.kiln + 5 tests/kbench/*.kiln via
       `build/host/kiln -Os -S` into build/fp24 (fp24.emit_corpus, committed
       digest). AUTHORITATIVE for the gate (owner-set axis).
  -O   the same source set through the same emit path with `-O` into
       build/fp25o. Printed beside it so both faces' expected moved-pin
       counts exist before any code moves a golden (FACE LAW).

What it prices (the shipping law, ceiling not promise):
  site   - a const_idx trap site (phase-24 column-2 recognizer, imported):
         a cmp/subs whose operands each reduce to a literal by the straight-
         line back-def walk + its conditional b<cc>.w into a trap label (a
         label defined after the window's epilogue drain). A FRESH polarity
         table (taken(): the 10 condition codes over the two literal values,
         unsigned for beq..bls, signed for bge..ble; bhs is >=, NOT the bhi
         >) says dead (never taken: the site dies), live (taken: the check
         fires, keep), or unknown (the table or walk cannot say: keep).
  loader - a literal loader (single movw, movw+movt pair, or mov/movs #imm)
         for a compared register frees ONLY when the site's own cmp is the
         register's single reader across the whole window (opinfo read masks,
         fail-closed: blx r8's syscall leg reads r0-r2; any read of the
         register anywhere in the window keeps the loader).
  tail   - a raise tail block (a trap label to the next label/data line) is
         counted ONCE per block, never per site (tails are shared per bound,
         trap_fit emit.c:2439). It orphans when BOTH guards hold: guard 1 -
         every branch in the file into the label is a dead site this rule
         deletes; guard 2 - the nearest surviving line above the run is the
         epilogue drain pop, an unconditional b/b.w, or a bx (a tail body
         has no textual terminator and a live earlier tail falls through:
         kL19's body runs into kL10's in hexdumpk.s, and the exit syscall
         that makes that harmless today is a kernel fact, not text).
         Consecutive all-dead blocks merge into ONE run judged by the run's
         surviving head, never tail by tail.
  bytes  - every deleted line at its instruction ENCODING size: the phase-22
         / phase-24 per-line encoding law (wide-only addw/subw/movw/movt and
         any .w spelling 4 B; base+imm accesses 2 B when the 16-bit T1 form
         encodes, else 4 B; cmp/subs T1 lo8 rules; branches are always the
         .w spellings, 4 B) extended for the tail bodies with the shapes
         every spelling here verified against the GNU assembler oracle
         (arm-none-eabi-as, the check_asm oracle path): blx/bx register 2 B,
         bl 4 B, push {r0-r7,lr} 2 B (16-bit PUSH covers lo8+LR; anything
         else unpriced), pop {r0-r7,pc} 2 B, add/sub sp, #N (N a positive
         multiple of 4 <= 508; oracle: 512 is add.w) 2 B, add Rd,
         sp, #imm (Rd lo8, positive multiple of 4 <= 1020 - sp is
         the ONLY narrow 3-operand base, add rX, r0..r2, #imm
         encodes wide) 2 B, movs/mov imm lo8/0..255 2 B, mov
         reg,reg 2 B, adds/subs reg forms 2 B all-lo8 else 4 B,
         ldr/str narrow only for a lo8 target on a lo8 or sp base
         in range (lo8 base out of range and r8-r12 bases are the
         oracle-tested wide 4 B; an lr base or a negative offset
         is refused, never guessed). A block with a line this law
         does NOT cover is REFUSED to price and reported unpriced
         with its line count; the probe never guesses a size.

Refusal law: fail closed like fp17's. Any unexpected shape, label or branch
inside a proof path keeps the bytes; the printed reasons are concrete per
site/block. The shipped rule (Task 3) may name extra refusals (wmain,
relocations): the printed numbers are what the shipping law can legally
delete, they are not promises.

Usage (every table prints the command that regenerates it):
  python3 tools/fingerprint_traps25.py --emit         both faces' corpora
  python3 tools/fingerprint_traps25.py --fixtures     tests/probes/traps25 pins
  python3 tools/fingerprint_traps25.py --column N     one column (1, 2 or 3)
  python3 tools/fingerprint_traps25.py                full run (all columns)

Column 1: per-file + TOTAL deadness re-check and pricing, both faces.
Column 2: tail blocks with dead branchers: ownership, guards, bytes, the
          concrete per-site/per-block refusals, both faces.
Column 3: apps/kbench splits, % of the apps -Os ledger, the gate arithmetic,
          the loader single-reader tally with its sensitivity line, and the
          reconciliation against the phase-24 banked numbers.
"""
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fingerprint_size24 as fp24

ROOT = fp24.ROOT
FP24 = os.path.join(ROOT, 'build', 'fp24')      # the -Os face (phase-24 home)
FPO = os.path.join(ROOT, 'build', 'fp25o')      # the -O face
FIXDIR = os.path.join(ROOT, 'tests', 'probes', 'traps25')
REGEN = ('python3 tools/fingerprint_traps25.py --emit && '
         'python3 tools/fingerprint_traps25.py')
REGEN1 = ('python3 tools/fingerprint_traps25.py --emit && '
          'python3 tools/fingerprint_traps25.py --column 1')
REGEN2 = ('python3 tools/fingerprint_traps25.py --emit && '
          'python3 tools/fingerprint_traps25.py --column 2')
REGEN3 = ('python3 tools/fingerprint_traps25.py --emit && '
          'python3 tools/fingerprint_traps25.py --column 3')
FACES = ('-Os', '-O')
LEDGER_PIN = 555043        # the spec's pinned apps -Os .s ledger at this head
GATE_PCT = 0.03            # pre-registered size gate: 0.03% of the apps ledger

INS, LAB, DIR, DAT, BAR, BR, UNK = (fp24.INS, fp24.LAB, fp24.DIR, fp24.DAT,
                                    fp24.BAR, fp24.BR, fp24.UNK)
EPI_POP = fp24.EPI_POP


def use_face(face):
    """point the phase-24 module (its corpus_paths/corpus_digest law) at a
    face; the -Os digest is bit-for-bit fp24's own digest over build/fp24."""
    fp24.FP = FP24 if face == '-Os' else FPO


def emit_all():
    """--emit regenerates BOTH faces' corpora through the phase-24 kiln()
    seam: -Os into build/fp24 exactly as fp24.emit_corpus does it, -O into
    build/fp25o from the same sources and the same -S path."""
    use_face('-Os')
    fp24.emit_corpus()
    for g in ('apps', 'kbench'):
        os.makedirs(os.path.join(FPO, g), exist_ok=True)
    for group, srcdir in (('apps', fp24.APPS), ('kbench', fp24.KBENCH)):
        for src in _srcs(srcdir):
            name = os.path.basename(src)[:-5]
            fp24.kiln(['-O', '-S'], os.path.join(FPO, group, name + '.s'),
                      os.path.relpath(src, ROOT))


def _srcs(srcdir):
    import glob as g
    return sorted(g.glob(os.path.join(srcdir, '*.kiln')))


# ---------------------------------------------------------------- the law
def taken(cond, a, b):
    """polarity table: condition index (BRCOND order) over the two literal
    values; unsigned for beq..bls, signed int32 for bge..ble, 32-bit masked.
    bhs is >=, NOT the bhi >: emit_bounds' peep_br folds invert blo into bhs."""
    ua, ub = a & 0xFFFFFFFF, b & 0xFFFFFFFF
    sa = ua - (1 << 32) if ua >= (1 << 31) else ua
    sb = ub - (1 << 32) if ub >= (1 << 31) else ub
    return [ua == ub, ua != ub, ua >= ub, ua < ub, ua > ub, ua <= ub,
            sa >= sb, sa < sb, sa > sb, sa <= sb][cond]


_LO = re.compile(r'^r[0-7]$')


def line_bytes(text, kind):
    """extended per-line encoding law (every spelling cross-checked against
    the GNU arm-none-eabi-as oracle); None = refuse to price, never guess."""
    t = text[1:].rstrip('\n')
    if kind == BR:
        mn = t.split('\t')[0].split(' ')[0]
        return 4 if mn in fp24.BRCOND else None
    mn, _, ops = t.partition('\t')
    parts = [p.strip() for p in ops.split(',')] if ops else []
    if mn in ('addw', 'subw', 'movw', 'movt') or mn.endswith('.w'):
        return 4
    if mn == 'bl':
        return 4
    if mn in ('blx', 'bx'):
        return 2 if len(parts) == 1 and fp24._regword(parts[0]) is not None \
            else None
    if mn in ('mov', 'movs'):
        if len(parts) == 2:
            d, s = parts
            if s.startswith('#'):
                v = s[1:]
                return 2 if _LO.match(d) and v.isdigit() and int(v) <= 255 \
                    else None
            rd, rs = fp24._regword(d), fp24._regword(s)
            if rd is not None and rs is not None and rs != 15:
                return 2
        return None
    if mn == 'push':
        if len(parts) == 1 and ops.startswith('{') and ops.endswith('}'):
            lst = [x.strip() for x in ops[1:-1].split(',')]
            if all(x == 'lr' or _LO.match(x) for x in lst):
                return 2
        return None
    if mn == 'pop':
        if len(parts) == 1 and ops.startswith('{') and ops.endswith('}'):
            lst = [x.strip() for x in ops[1:-1].split(',')]
            if all(x == 'pc' or _LO.match(x) for x in lst):
                return 2
        return None
    if mn in ('add', 'sub') and len(parts) == 2 and parts[1].startswith('#'):
        if parts[0] == 'sp':
            # ADD/SUB (T1) SP, #imm7*4: oracle caps the narrow form at 508
            # (add sp, #512 encodes add.w, 4 B)
            v = parts[1][1:]
            if v.isdigit() and int(v) and int(v) % 4 == 0 and int(v) <= 508:
                return 2
        return None
    if mn == 'add' and len(parts) == 3 and parts[2].startswith('#'):
        # ADD (T1) <Rd lo8>, SP, #imm8*4: sp is the ONLY base the oracle
        # encodes narrow (to 1020); add rX, r0..r2, #imm is 32-bit (tested:
        # add r0, r0, #4 and add r3, r3, #7 are wide). Everything else here
        # is refuse, not a guess.
        rd = fp24._regword(parts[0])
        v = parts[2][1:]
        if rd is not None and rd <= 7 and parts[1] == 'sp' \
                and v.isdigit() and int(v) and int(v) % 4 == 0 \
                and int(v) <= 1020:
            return 2
        return None
    if mn in ('adds', 'subs'):
        if len(parts) == 3:
            regs = [fp24._regword(p) for p in parts]
            if all(r is not None for r in regs):
                return 2 if all(r <= 7 for r in regs) else 4
            return None
        if len(parts) == 2 and parts[1].startswith('#'):
            rd = fp24._regword(parts[0])
            v = parts[1][1:]
            if rd is not None and rd <= 7 and v.isdigit() and int(v) <= 255:
                return 2
            return None
        if len(parts) == 2:
            rd, rs = fp24._regword(parts[0]), fp24._regword(parts[1])
            if rd is None or rs is None:
                return None
            return 2 if rd <= 7 and rs <= 7 else 4
        return None
    if mn in ('cmp', 'cmn'):
        if len(parts) == 2 and _LO.match(parts[0]):
            s = parts[1]
            if _LO.match(s):
                return 2
            if s.startswith('#') and s[1:].isdigit() and int(s[1:]) <= 255:
                return 2
            return 4
        return 4 if len(parts) == 2 else None
    if mn in ('ldr', 'ldrb', 'str', 'strb'):
        # narrow LDR/STR (oracle): lo8 target, lo8 or sp base, non-negative
        # offset in range (word: multiple of 4 to 124; byte: to 31), else
        # the oracle encodes wide for those shapes (tested ldr.w/str.w for
        # an out-of-range lo8 offset and for r8-r12 bases). lr base and
        # negative offsets were never oracle-tested: REFUSE them.
        m = re.match(r'^(r\d{1,2}), \[(r\d{1,2}|sp|lr)(?:, #(-?\d+))?\]$', ops)
        if not m or not _LO.match(m.group(1)):
            return None
        base, off = m.group(2), int(m.group(3) or 0)
        if base == 'lr' or off < 0:
            return None
        if base == 'sp' or _LO.match(base):
            if mn in ('ldr', 'str'):
                return 2 if off <= 124 and off % 4 == 0 else 4
            return 2 if off <= 31 else 4
        return 4 if mn in ('ldr', 'str') else None
    return None


def _lit(lines, i, reg):
    j = fp24._c2_back_def(lines, i, reg)
    if j is None:
        return None
    return fp24._c2_imm_val(lines, j)


def _reads(lines, j, reg):
    l = lines[j]
    if l['kind'] in (LAB, DIR, DAT):
        return False
    if l['kind'] == INS:
        _, kind, _, mask = fp24.opinfo(l['text'])
        if mask & (1 << reg):
            return True
        if kind != 0:
            return ('r%d' % reg) in fp24._toks(l['text'])
        return False
    return ('r%d' % reg) in fp24._toks(l['text'])


def _loaders_and_blocker(lines, ci, reg, lifetime_only):
    """(loader line list, blocking reader line) for one compared register.
    The controller's law: the site's cmp must be the register's ONLY reader
    across the whole window (opinfo masks, fail closed). lifetime_only=True
    is the SENSITIVITY variant: readers only between loader and site count."""
    dj = fp24._c2_back_def(lines, ci, reg)
    if dj is None or fp24._c2_imm_val(lines, dj) is None:
        return None, None                    # immediate operand: no loader
    loaders = [dj]
    if fp24._C2_MOVT_RE.match(lines[dj]['text']):
        loaders.append(dj - 1)
    lo = min(loaders) + 1 if lifetime_only else 0
    hi = ci if lifetime_only else len(lines)
    for j in range(lo, hi):
        if lines[j]['win'] != lines[ci]['win'] or j == ci or j in loaders:
            continue
        if _reads(lines, j, reg):
            return None, j
    return loaders, None


def analyze(lines):
    """one file's fresh deadness + pricing view; see the docstring's law."""
    regions = fp24.licm_regions(lines)
    all_sites = fp24._c2_sites(lines)
    const = [(ci, bi) for ci, bi in all_sites
             if fp24._c2_class(lines, ci, bi, regions) == 'const_idx']
    v = dict(total_sites=len(all_sites), sites=len(const), dead=0, live=0,
             unk=0, site=0, loader=0, loader_pairs=0, sens_loader=0,
             sens_pairs=0,
             fns=len({lines[ci]['win'] for ci, _ in const}),
             tail_blocks=0, orphan_blocks=0, tail_bytes=0,
             unpriced_blocks=0, unpriced_lines=0,
             loader_refusals=[], block_rows=[])
    verdicts = {}
    for ci, bi in const:
        t = lines[ci]['text']
        m1 = fp24._C2_CMP_RE.match(t)
        m2 = fp24._C2_CMPIM_RE.match(t)
        cond = lines[bi]['cond']
        if not (m1 or m2) or cond is None or cond < 0:
            verdicts[bi] = 'unknown'
            v['unk'] += 1
            continue
        if m1:
            ra, rb = int(m1.group(1)), int(m1.group(2))
            va, vb = _lit(lines, ci, ra), _lit(lines, ci, rb)
            regs = [ra, rb]
        else:
            ra = int(m2.group(1))
            va, vb = _lit(lines, ci, ra), int(m2.group(2))
            regs = [ra]
        if va is None or vb is None:
            verdicts[bi] = 'unknown'
            v['unk'] += 1
            continue
        if taken(cond, va, vb):
            verdicts[bi] = 'live'
            v['live'] += 1
            continue
        verdicts[bi] = 'dead'
        v['dead'] += 1
        v['site'] += fp24._c2_idiom_bytes(lines, ci)
        for r in regs:
            loaders, blocker = _loaders_and_blocker(lines, ci, r, False)
            if loaders is None and blocker is None:
                continue                     # immediate operand: no loader
            if blocker is not None:
                v['loader_refusals'].append(
                    (bi + 1, lines[bi]['text'].strip(), lines[bi]['target'],
                     r, blocker + 1, lines[blocker]['text'].strip()))
            else:
                b, ok = 0, True
                for lj in loaders:
                    bb = line_bytes(lines[lj]['text'], INS)
                    if bb is None:
                        ok = False
                    else:
                        b += bb
                if ok:
                    v['loader'] += b
                    v['loader_pairs'] += 1
            sl, _ = _loaders_and_blocker(lines, ci, r, True)
            if sl is not None:
                sb, sok = 0, True
                for lj in sl:
                    bb = line_bytes(lines[lj]['text'], INS)
                    if bb is None:
                        sok = False
                    else:
                        sb += bb
                if sok:
                    v['sens_loader'] += sb
                    v['sens_pairs'] += 1
    # tail blocks: every trap label, body to next LAB/DIR/DAT/window end
    labs = fp24._c2_trap_labs(lines)
    blocks = {}
    for i, l in enumerate(lines):
        w = l['win']
        if w and l['kind'] == LAB and l['target'] is not None \
                and l['target'] in labs.get(w, ()):
            body = []
            j = i + 1
            while j < len(lines) and lines[j]['win'] == w \
                    and lines[j]['kind'] not in (LAB, DIR, DAT):
                body.append(j)
                j += 1
            blocks[l['target']] = (i, body)
    branchers = {}
    for i, l in enumerate(lines):
        if l['kind'] == BR and l['target'] is not None:
            branchers.setdefault(l['target'], []).append(i)
    # candidate blocks: every brancher is a dead site this rule deletes
    cand = []
    for tid, (li, body) in blocks.items():
        brs = branchers.get(tid, [])
        n_dead = sum(1 for b in brs if verdicts.get(b) == 'dead')
        if brs and n_dead == len(brs):
            v['tail_blocks'] += 1
            cand.append((li, tid, body))
        elif n_dead:
            v['block_rows'].append(
                dict(tid=tid, line=li + 1, brs=len(brs), dead=n_dead,
                     run='-', above='-', status='kept', bytes=0,
                     why='a live or non-site brancher still reaches it'))
    # consecutive all-dead blocks merge into ONE run (the next label line
    # directly after the previous body's last line: only each other between)
    cand.sort()
    runs = []
    for li, tid, body in cand:
        end = body[-1] if body else li
        if runs and runs[-1][1] + 1 == li:
            runs[-1][1] = end
            runs[-1][2].append((li, tid, body))
        else:
            runs.append([li, end, [(li, tid, body)]])
    for head, end, members in runs:
        deleted = set()
        for l2, _t2, body in members:
            deleted.add(l2)
            deleted.update(body)
        # guard 2: nearest SURVIVING line above the run head; deleted lines
        # and LAB lines are skipped and the walk stops at anything else (a
        # DIR/DAT line included: they are never in `deleted`, so the loop
        # condition alone ends the walk on them)
        j = head - 1
        while j >= 0 and (j in deleted or lines[j]['kind'] == LAB):
            j -= 1
        above = lines[j] if j >= 0 else None
        ok = above is not None and (
            (above['kind'] == BAR and above['cond'] == 2
             and above['text'] == EPI_POP) or
            (above['kind'] == BAR and above['cond'] == 3) or
            (above['kind'] == BR and above['cond'] == -1))
        b, unpr = 0, None
        for _l2, _t2, body in members:
            for j2 in body:
                bb = line_bytes(lines[j2]['text'], lines[j2]['kind'])
                if bb is None:
                    unpr = lines[j2]['text'].strip()
                else:
                    b += bb
        run_head = 'kL%d' % members[0][1]
        for l2, tid, body in members:
            if unpr is not None:
                status = 'unpriced'
                why = 'line %r is not covered by the encoding law' % unpr
                nbytes = 0
            elif not ok:
                status = 'fallthrough'
                why = 'surviving line above is %r' % (
                    above['text'].strip() if above else 'start of file')
                nbytes = 0
            else:
                status, why, nbytes = 'orphan', 'run head %s' % run_head, b
            v['block_rows'].append(
                dict(tid=tid, line=l2 + 1, brs=len(branchers.get(tid, [])),
                     dead=len(branchers.get(tid, [])), run=run_head,
                     above=above['text'].strip() if above else '(start)',
                     status=status, why=why, bytes=nbytes))
        if unpr is not None:
            v['unpriced_blocks'] += len(members)
            v['unpriced_lines'] += sum(len(m[2]) for m in members)
        elif ok:
            v['orphan_blocks'] += len(members)
            v['tail_bytes'] += b
    return v, verdicts


def fixture_view(name, lines):
    if name not in ('dead', 'live', 'polarity', 'shared', 'fall', 'loader',
                    'unpriced'):
        sys.exit('fingerprint_traps25: fixture %s.s is not a traps25 pin' % name)
    v, _ = analyze(lines)
    return ('traps25: fns=%d sites=%d dead=%d live=%d unknown=%d '
            'site_bytes=%d loader_bytes=%d tail_blocks=%d tail_orphanable=%d '
            'tail_bytes=%d unpriced_blocks=%d unpriced_lines=%d\n'
            % (v['fns'], v['sites'], v['dead'], v['live'], v['unk'],
               v['site'], v['loader'], v['tail_blocks'], v['orphan_blocks'],
               v['tail_bytes'], v['unpriced_blocks'], v['unpriced_lines']))


def run_fixtures():
    import glob as g
    files = sorted(g.glob(os.path.join(FIXDIR, '*.s')))
    if not files:
        sys.exit('fingerprint_traps25: no fixtures in %s' % FIXDIR)
    ok = True
    npass = 0
    for path in files:
        name = os.path.basename(path)[:-2]
        exp_path = os.path.join(FIXDIR, name + '.expect')
        if not os.path.exists(exp_path):
            sys.exit('fingerprint_traps25: fixture %s.s has no .expect' % name)
        lines = fp24.load_lines(path)      # the path form: the fp24 contract
        if len(lines) < 2 or all(l['kind'] == UNK for l in lines):
            ok = False
            print('%-12s FAIL  load_lines(path) read no real lines from %s'
                  % (name, path))
            continue
        try:
            got = fixture_view(name, lines)
        except NotImplementedError as e:
            ok = False
            print('%-12s FAIL  %s' % (name, e))
            continue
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
    """the load_lines(path) contract on real files (the fp24 pattern): the
    path form must read the file, never degrade to one UNK line."""
    import glob as g
    probes = sorted(g.glob(os.path.join(FIXDIR, '*.s')))[:1] \
        + sorted(g.glob(os.path.join(FP24, 'apps', '*.s')))[:1] \
        + sorted(g.glob(os.path.join(FPO, 'apps', '*.s')))[:1]
    for path in probes:
        lines = fp24.load_lines(path)
        if len(lines) < 2 or all(l['kind'] == UNK for l in lines):
            sys.exit('fingerprint_traps25: load_lines(%s) read no real lines'
                     % path)


def _run_face(face):
    """(digest, [(rel, view)], apps .s ledger bytes) for one face; the probe
    only READS the corpora, and the digest is fp24's own digest law."""
    use_face(face)
    out = []
    for p in sorted(fp24.corpus_paths()):
        rel = os.path.relpath(p, fp24.FP).replace(os.sep, '/')
        out.append((rel, analyze(fp24.load_lines(p))[0]))
    ledger = sum(os.path.getsize(p) for p in fp24.corpus_paths()
                 if '/apps/' in p.replace(os.sep, '/'))
    return fp24.corpus_digest(), out, ledger


def _group(views):
    g = dict(total_sites=0, sites=0, dead=0, live=0, unk=0, site=0, loader=0,
             loader_pairs=0, sens_loader=0, sens_pairs=0, tail_blocks=0,
             orphan_blocks=0, tail_bytes=0, unpriced_blocks=0,
             unpriced_lines=0)
    for v in views:
        for k in g:
            g[k] += v[k]
    return g


def col1_report():
    for face in FACES:
        digest, out, _ledger = _run_face(face)
        print('traps25 column 1: fresh deadness re-check and pricing per file')
        print('regenerate: %s' % REGEN1)
        print('face %s  %s' % (face, 'AUTHORITATIVE for the gate (owner-set '
                               'axis)' if face == '-Os' else
                               'printed beside it (FACE LAW, expected moved-'
                               'pin counts before goldens move)'))
        print('corpus %s' % digest)
        hdr = ('%-18s %5s %5s %4s %3s %7s %7s %6s %6s %7s %4s %5s'
               % ('FILE', 'SITES', 'DEAD', 'LIVE', 'UNK', 'SITE_B', 'LOAD_B',
                  'TAILS', 'ORPHAN', 'TAIL_B', 'UNP', 'UNP_L'))
        print(hdr)
        apps = [t for t in out if t[0].startswith('apps/')]
        kb = [t for t in out if not t[0].startswith('apps/')]

        def row(label, group):
            g = _group([t[1] if isinstance(t, tuple) else t for t in group])
            return '%-18s %5d %5d %4d %3d %7d %7d %6d %6d %7d %4d %5d' % (
                label, g['sites'], g['dead'], g['live'], g['unk'], g['site'],
                g['loader'], g['tail_blocks'], g['orphan_blocks'],
                g['tail_bytes'], g['unpriced_blocks'], g['unpriced_lines'])
        for rel, v in apps:
            print(row(rel, [v]))
        print(row('apps TOTAL', apps))
        print(row('kbench (5 files)', kb))
        print(row('TOTAL', out))
        n_live = sum(v['live'] for _, v in out)
        n_unk = sum(v['unk'] for _, v in out)
        n_up = sum(v['unpriced_blocks'] for _, v in out)
        print('live const_idx sites: %s' % ('none (%d)' % n_live if not n_live
                                            else '%d, see column 2' % n_live))
        print('unknown const_idx sites: %s' % ('none (%d)' % n_unk
                                               if not n_unk else '%d' % n_unk))
        print('unpriced blocks: %s' % ('none (%d) - every line of every '
                                       'candidate block is covered by the '
                                       'encoding law' % n_up if not n_up
                                       else '%d, listed in column 2' % n_up))
        print('')


def col2_report():
    for face in FACES:
        digest, out, _ledger = _run_face(face)
        print('traps25 column 2: tail blocks with dead branchers, guards, '
              'bytes and the concrete refusals')
        print('regenerate: %s' % REGEN2)
        print('face %s  %s' % (face, 'AUTHORITATIVE for the gate (owner-set '
                               'axis)' if face == '-Os' else
                               'printed beside it (FACE LAW)'))
        print('corpus %s' % digest)
        print('A block orphans when every brancher is a dead site (guard 1) '
              'and the nearest')
        print('surviving line above the run is the drain pop, an '
              'unconditional b or a bx (guard 2).')
        print('Consecutive all-dead blocks share one run, judged by the run '
              'head, never tail by tail.')
        # every member row of a merged orphan run prints the FULL run bytes
        # (summing the column would double-count), hence RUN-BYTES
        hdr = ('%-18s %-6s %5s %3s %4s %-9s %-14s %-11s %9s'
               % ('FILE', 'TAIL', 'LINE', 'BR', 'DEAD', 'RUN-HEAD', 'ABOVE',
                  'STATUS', 'RUN-BYTES'))
        print(hdr)
        refusals, loader_lines = [], []
        for rel, v in out:
            for r in sorted(v['block_rows'], key=lambda r: r['line']):
                print('%-18s kL%-5d %5d %3d %4d %-9s %-14s %-11s %9d'
                      % (rel, r['tid'], r['line'], r['brs'], r['dead'],
                         r['run'], r['above'][:14], r['status'], r['bytes']))
                if r['status'] != 'orphan':
                    refusals.append('%s kL%d: %s' % (rel, r['tid'], r['why']))
            for bi, btext, tid, reg, bj, bjt in v['loader_refusals']:
                loader_lines.append(
                    '%s line %d %s: loader for r%d kept, line %d `%s` reads '
                    'r%d too' % (rel, bi, btext, reg, bj, bjt, reg))
        print('block refusals (concrete, per block):')
        if refusals:
            for s in refusals:
                print('  %s' % s)
        else:
            print('  none: every candidate block passed both guards and the '
                  'encoding law')
        print('per-site loader refusals (single-reader law across the whole '
              'window):')
        if loader_lines:
            for s in loader_lines:
                print('  %s' % s)
        else:
            print('  none: every dead site loader freed')
        print('')


def col3_report():
    res = {}
    for face in FACES:
        digest, out, ledger = _run_face(face)
        g = _group([v for _r, v in out])
        ga = _group([v for r, v in out if r.startswith('apps/')])
        gk = _group([v for r, v in out if not r.startswith('apps/')])
        res[face] = (digest, g, ga, gk, ledger)
    d_os, g_os, ga_os, gk_os, led_os = res['-Os']
    d_o, g_o, ga_o, gk_o, led_o = res['-O']
    if led_os != LEDGER_PIN:
        sys.exit('fingerprint_traps25: apps -Os ledger is %d B, not the '
                 'pinned %d B (head moved? re-pin deliberately)'
                 % (led_os, LEDGER_PIN))
    print('traps25 column 3: gate arithmetic, the loader law tally and the '
          'phase-24 reconciliation')
    print('regenerate: %s' % REGEN3)
    print('corpus %s    (face -Os, the fp24 digest law)' % d_os)
    print('corpus %s    (face -O)' % d_o)
    print('')
    print('-Os (AUTHORITATIVE): %d const_idx trap sites, %d dead, %d live, '
          '%d unknown' % (g_os['sites'], g_os['dead'], g_os['live'],
                          g_os['unk']))
    print('  sites %d B + loaders %d B + orphan tails %d B (%d blocks) = '
          '%d B ceiling' % (g_os['site'], g_os['loader'], g_os['tail_bytes'],
                            g_os['orphan_blocks'],
                            g_os['site'] + g_os['loader'] + g_os['tail_bytes']))
    apps_ceiling = ga_os['site'] + ga_os['loader'] + ga_os['tail_bytes']
    floor = math.ceil(GATE_PCT / 100.0 * led_os)
    print('  apps split: sites %d B + loaders %d B + tails %d B = %d B; '
          'kbench split: %d B'
          % (ga_os['site'], ga_os['loader'], ga_os['tail_bytes'],
             apps_ceiling,
             gk_os['site'] + gk_os['loader'] + gk_os['tail_bytes']))
    print('  apps -Os .s ledger %d B (pinned); ceiling %.4f%% of the ledger; '
          'pre-registered gate floor %.2f%% = %d B'
          % (led_os, 100.0 * apps_ceiling / led_os, GATE_PCT, floor))
    print('  these are ceilings, not promises: the shipping rule (Task 3) '
          'may name extra refusals (wmain, relocations) and delete less.')
    print('')
    print('-O (printed beside it, FACE LAW): %d const_idx trap sites, %d '
          'dead, %d live, %d unknown'
          % (g_o['sites'], g_o['dead'], g_o['live'], g_o['unk']))
    print('  sites %d B + loaders %d B + orphan tails %d B (%d blocks) = '
          '%d B ceiling; apps %d B on a %d B ledger (%.4f%%)'
          % (g_o['site'], g_o['loader'], g_o['tail_bytes'],
             g_o['orphan_blocks'],
             g_o['site'] + g_o['loader'] + g_o['tail_bytes'],
             ga_o['site'] + ga_o['loader'] + ga_o['tail_bytes'], led_o,
             100.0 * (ga_o['site'] + ga_o['loader'] + ga_o['tail_bytes'])
             / led_o))
    print('')
    out_os = _run_face('-Os')[1]
    out_o = _run_face('-O')[1]
    print('loader law tally (single reader across the WHOLE window, the '
          'literal controller ruling):')
    print('  -Os frees %d loaders (%d B); %d concrete loader refusals are '
          'listed in column 2'
          % (g_os['loader_pairs'], g_os['loader'],
             sum(len(v['loader_refusals']) for _r, v in out_os)))
    print('  -O frees %d loaders (%d B); %d concrete loader refusals'
          % (g_o['loader_pairs'], g_o['loader'],
             sum(len(v['loader_refusals']) for _r, v in out_o)))
    print('  SENSITIVITY (NOT counted above; phase-24 fiction-column '
          'precedent): if readers outside')
    print('  a loader\'s own lifetime (its line up to its cmp) did not block '
          'deletion, the law')
    print('  would free %d register loaders / %d B on -Os and %d / %d B on -O.'
          % (g_os['sens_pairs'], g_os['sens_loader'],
             g_o['sens_pairs'], g_o['sens_loader']))
    print('')
    print('reconciliation against the phase-24 banked numbers (NOTES-phase24 '
          'column 2,')
    print('banked digest e390d186):')
    print('  banked: 497 trap sites, of which 97 const_idx dead, avg 6.10 B, '
          'about 592 B')
    print('  fresh -Os at this head: %d trap sites of all classes, %d '
          'const_idx, %d dead'
          % (g_os['total_sites'], g_os['sites'], g_os['dead']))
    print('  site bytes: %d B measured vs 592 B forecast (the forecast '
          'rounded the 6.10 B/site average up)' % g_os['site'])
    print('  apps bytes: %d B sites, %d B with the orphan tails vs the '
          'banked about 268 B' % (ga_os['site'], apps_ceiling))
    print('  the banked 97-dead claim: fresh counts say %s'
          % ('CONFIRMED, all 97 sites dead, zero live, zero unknown'
             if g_os['dead'] == 97 and not g_os['live'] and not g_os['unk']
             else 'CHANGED: %d dead, %d live, %d unknown - the bank was '
                  'taken at an older head'
                  % (g_os['dead'], g_os['live'], g_os['unk'])))
    print('  -O face: banked 455 sites / 93 const dead at the pre-rule-17 '
          'head; fresh %d /'
          % g_o['sites'])
    print('  %d at this head - rule 17 rewrote the -O face, so its moved-pin '
          'count moves too.' % g_o['dead'])
    print('')
    print('footnote (GNU oracle): phase-24 idiom pricing treats a 3-register '
          '`subs rX, rY, rZ`')
    print('as 4 B; arm-none-eabi-as encodes the all-lo8 form as 2 B. No '
          'const_idx site has')
    print('that shape (every corpus site is `cmp rN, rM` or `cmp rN, #imm`), '
          'so no number here')
    print('moves; only `other`-class site counts would differ from the '
          'phase-24 bank.')
    print('')
    print('This probe only prices: it does not conclude the phase. The gate '
          'call is the')
    print('owner\'s, and Task 2/3 decide whether any byte actually moves.')
    print('')


def main():
    argv = sys.argv[1:]
    _path_form_check()
    columns = []
    if '--fixtures' in argv:
        argv.remove('--fixtures')
        run_fixtures()
        if not argv:
            return
    if '--emit' in argv:
        argv.remove('--emit')
        emit_all()
    while '--column' in argv:
        i = argv.index('--column')
        if i + 1 >= len(argv):
            sys.exit('fingerprint_traps25: --column needs a number')
        columns.append(argv[i + 1])
        del argv[i:i + 2]
    if argv:
        sys.exit('fingerprint_traps25: unknown argument %s' % argv[0])
    if not columns:
        columns = ['1', '2', '3']
    for c in sorted(columns):
        if c == '1':
            col1_report()
        elif c == '2':
            col2_report()
        elif c == '3':
            col3_report()
        else:
            sys.exit('fingerprint_traps25: no column %s' % c)


if __name__ == '__main__':
    main()
