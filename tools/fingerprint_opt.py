#!/usr/bin/env python3
"""Fingerprint which of cc's -O peep rules fire on kiln's emitted .s dialect.

Phase 21 Task 0: before mirroring cc's peephole rules into `kiln -O`, measure
which rule match patterns actually occur in the assembly kiln emits today.
Every rule below is transcribed from src/compiler/opt.c and src/compiler/
licm.c (the peep() driver at licm.c:510 lists them in dispatch order); the
dead()/fdead() liveness guards are ported to Python faithfully (same label
graph walking, same call/return/it-block semantics as opt.c), so a "hit" means
the rule's pattern and liveness guards match in this dialect, not that the
pattern merely looks similar. Where cc's driver dispatches mutually exclusive
rules from one trigger line (froff -> astore/store/ld/tor1), each rule is
counted standalone, so a shared window shows up under both names; only
peep_push2 is counted as cc's fallback exactly (where peep_push fails).

  fingerprint_opt.py [dir|file ...]   default dir: build/fp
  fingerprint_opt.py --emit           re-emit build/fp from src/kiln/apps first

Emits .s with the same invocation as check_ports.py --bless-asm:
`build/host/kiln -S -o out in.kiln` run from the repo root (no -l/-L flags,
-S links nothing).

Output: per-rule hit counts over the corpus, the extra shape counts Task 0
asks for (push/pop adjacency, dead str-then-overwrite pairs, movw+cmp shapes,
epilogue tails, unreferenced kL labels, directive line share), the top
instruction-mnemonic histogram, and a beyond-mirror candidate shape or two
for the NOTES Stage A adjudication.
"""
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FP = os.path.join(ROOT, 'build', 'fp')
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')

LAB_RE = re.compile(r'^([A-Za-z_.$][\w.$]*):$', re.MULTILINE)   # column-0 label
BR_RE = re.compile(r'^b(?:\.w|(?P<c>eq|ne|cs|cc|mi|pl|vs|vc|hi|ls|ge|lt|gt|al)(?:\.w)?)$')
CC_PAIR = {'eq': 'ne', 'ne': 'eq', 'cs': 'cc', 'cc': 'cs', 'mi': 'pl',
           'pl': 'mi', 'vs': 'vc', 'vc': 'vs', 'hi': 'ls', 'ls': 'hi',
           'ge': 'lt', 'lt': 'ge', 'gt': 'le', 'le': 'gt'}


class Line:
    __slots__ = ('kind', 'text', 'cond', 'target', 'op')

    def __init__(self, kind, text, cond=None, target=None):
        self.kind = kind          # 'lab' | 'br' | 'ins'
        self.text = text          # ins/br: body after the leading tab
        self.cond = cond          # br: condition code or None (unconditional)
        self.target = target      # br: label name
        self.op = None            # memoized opinfo()


def parse(text):
    """.s file body -> list of Line, cc's line-array kinds lab/br/ins;
    directives and blanks are dropped (they never carry a peep operand)"""
    lines = []
    for raw in text.split('\n'):
        if not raw.strip():
            continue
        if not raw.startswith('\t'):
            m = LAB_RE.match(raw)
            if m:
                lines.append(Line('lab', m.group(1)))
            continue
        body = raw[1:]
        if body.startswith('.'):
            continue
        mn = body.split('\t', 1)[0]
        m = BR_RE.match(mn)
        if m and '\t' in body:
            lines.append(Line('br', body, cond=m.group('c'),
                              target=body.split('\t', 1)[1].strip()))
        else:
            lines.append(Line('ins', body))
    return lines


def regword(w):
    if re.fullmatch(r'r[0-9]', w):
        return int(w[1])
    if re.fullmatch(r'r1[0-5]', w):
        return 10 + int(w[2])
    return {'sp': 13, 'lr': 14, 'pc': 15}.get(w, -1)


# ------------------------------------------------------------------ opinfo
# port of opt.c:52. oprd = first bare register (the write), opmask = reads,
# opkind 1 call / 2 return / 3 it-block / 4 unknown, oppw = pure write.
PUREW_MN = {'mov', 'movs', 'movw', 'movw.16', 'mvn', 'mvns', 'ldr', 'ldrb',
            'ldrh', 'ldrsb.w', 'ldrsh.w', 'vmov', 'sxtb', 'uxtb', 'sxth',
            'uxth'}
FLAGSET_MN = {'cmp', 'cmn', 'tst', 'adds', 'subs', 'movs', 'lsls', 'lsrs',
              'asrs', 'muls', 'ands', 'orrs', 'eors', 'bics', 'mvns', 'rsbs'}


def opinfo(line):
    if line.op is not None:
        return line.op
    t = line.text
    i = t.find('\t')
    mn = t if i < 0 else t[:i]
    rest = '' if i < 0 else t[i + 1:]
    o = {'mn': mn, 'oprd': -1, 'opmask': set(), 'opkind': 0, 'opn': 0,
         'oppw': 0}
    if mn[:2] == 'it':
        o['opkind'] = 3
        o['opn'] = len(mn) - 1
        line.op = o
        return o
    if mn == 'bl':
        o['opkind'] = 1
        line.op = o
        return o
    if mn == 'fnaddr':
        o['oprd'] = regword(rest[:2]) if rest[2:3] == ',' else -1
        if o['oprd'] < 0:
            o['opkind'] = 4
        line.op = o
        return o
    first = True
    nops = 1
    b = False
    k = 0
    while k < len(rest):
        c = rest[k]
        if c == '#':
            while k < len(rest) and rest[k] not in ',]':
                k += 1
        elif c == ',':
            if not b:
                nops += 1
            k += 1
        elif c in '[{':
            b = True
            k += 1
        elif c in ']}':
            b = False
            k += 1
        elif c.isalpha():
            j = k
            while j < len(rest) and (rest[j].isalnum() or rest[j] == '_'):
                j += 1
            r = regword(rest[k:j])
            if r >= 0:
                if first and not b and o['oprd'] < 0:
                    o['oprd'] = r
                else:
                    o['opmask'].add(r)
                if b and mn == 'pop':
                    if r == 15:
                        o['opkind'] = 2
                    elif o['oprd'] < 0:
                        o['oprd'] = r
                    else:
                        o['opmask'].add(r)
                elif b:
                    o['opmask'].add(r)
            first = False
            k = j
        else:
            k += 1
    if mn == 'pop':
        o['opmask'] = set()
    if mn == 'push':
        o['oprd'] = -1
    if mn == 'blx':                          # blx r8: a syscall, reads r0-r2
        if o['oprd'] >= 0:
            o['opmask'].add(o['oprd'])
        o['oprd'] = -1
        o['opkind'] = 1
        if 8 in o['opmask']:
            o['opmask'] |= {0, 1, 2}
    if mn in ('str', 'strb', 'strh', 'cmp', 'cmn', 'tst'):
        if o['oprd'] >= 0:
            o['opmask'].add(o['oprd'])
        o['oprd'] = -1
    purew = nops >= 3 or mn in PUREW_MN or (len(mn) == 5 and mn[:3] == 'mov')
    if o['oprd'] >= 0 and not purew:
        o['opmask'].add(o['oprd'])
    o['oppw'] = purew
    if mn in ('vpush', 'vpop'):
        o['oprd'] = 13
    line.op = o
    return o


# ------------------------------------------------------------------ dead
class File:
    """one parsed .s file with cc's opt.c helpers closed over it"""

    def __init__(self, name, lines):
        self.name = name
        self.lines = lines
        self.n = len(lines)
        self.labat = {}
        for i, l in enumerate(lines):
            if l.kind == 'lab':
                self.labat[l.text] = i

    def isins(self, i, s):
        return i < self.n and self.lines[i].kind == 'ins' and self.lines[i].text == s

    def preins(self, i, s):
        return i < self.n and self.lines[i].kind == 'ins' and self.lines[i].text.startswith(s)

    def pnum(self, i, s):
        if not self.preins(i, s):
            return -1
        t = self.lines[i].text[len(s):]
        if not t or not t.isdigit():
            return -1
        v = int(t)
        return -1 if v > 100000 else v

    def dead(self, reg, i, depth=0, vis=None):
        """opt.c:102 - reg's value is never read again on any followed path"""
        if vis is None:
            vis = set()                      # cc's dvis: one set per top query
        if depth > 40:
            return False
        lines, n, labat = self.lines, self.n, self.labat
        while i < n:
            k = lines[i].kind
            if k == 'lab':
                if i in vis:
                    return True
                vis.add(i)
                i += 1
            elif k == 'br':
                t = labat.get(lines[i].target, -1)
                if t < 0:
                    return False
                if depth == 1:
                    return False
                if lines[i].cond is None:
                    i = t
                else:
                    if not self.dead(reg, t, depth + 1, vis):
                        return False
                    i += 1
            elif k == 'ins':
                o = opinfo(lines[i])
                if o['opkind'] == 4:
                    return False
                if o['opkind'] == 3:         # it block: conditional writes
                    j = i
                    a = 0
                    c = o['opn']
                    while c > 0:
                        j += 1
                        if j >= n or lines[j].kind != 'ins':
                            return False
                        oj = opinfo(lines[j])
                        if oj['opkind'] != 0 or reg in oj['opmask']:
                            return False
                        if oj['oprd'] == reg:
                            a += 1
                        c -= 1
                    if a == 2 and o['opn'] == 2:
                        return True
                    i = j + 1
                else:
                    if reg in o['opmask']:
                        return False
                    if o['opkind'] == 2:
                        return reg != 0
                    if o['opkind'] == 1:
                        return reg <= 3 or reg == 12
                    if o['oprd'] == reg:
                        return True
                    i += 1
            else:
                i += 1
        return False

    def fdead(self, i, depth=0):
        """opt.c:142 - the flags are never read again"""
        lines, n, labat = self.lines, self.n, self.labat
        while i < n:
            k = lines[i].kind
            if k == 'br':
                if lines[i].cond is not None:
                    return False
                t = labat.get(lines[i].target, -1)
                if t < 0 or depth > 6:
                    return False
                i = t
                depth += 1
            elif k == 'ins':
                o = opinfo(lines[i])
                if o['opkind'] in (3, 4):
                    return False
                if o['opkind'] in (1, 2) or o['mn'] == 'vmrs':
                    return True
                if o['mn'] in FLAGSET_MN:
                    return True
                if o['mn'] in ('adc', 'sbc', 'adcs', 'sbcs'):
                    return False
                i += 1
            else:
                i += 1
        return False

    # small opt.c helpers
    def froff(self, i):
        v = self.pnum(i, 'subw\tr0, r7, #')
        if v >= 0:
            return -v
        v = self.pnum(i, 'addw\tr0, r7, #')
        if v >= 0:
            return v
        return 1

    def ldform(self, i):
        for mn, sz in (('ldr', 4), ('ldrb', 1), ('ldrsb.w', 1), ('ldrh', 2),
                       ('ldrsh.w', 2)):
            if self.isins(i, '%s\tr0, [r0]' % mn):
                return mn, sz
        return None, 0

    def stform(self, i):
        for mn, sz in (('str', 4), ('strb', 1), ('strh', 2)):
            if self.isins(i, '%s\tr0, [r1]' % mn):
                return mn, sz
        return None, 0


def offok(off, sz):
    if off % sz:
        return False
    return -off <= 256 - sz if off < 0 else off <= 4096 - sz


PXLINE = re.compile(
    r'^(?:movw|movt|movw\.16)\tr[012], #|(?:subw|addw)\tr0, r[79], #'
    r'|^fnaddr\tr0, |^(?:ldr|ldrb|ldrsb\.w|ldrh|ldrsh\.w)\tr0, \[(?:r0|r7, #)'
    r'|^add\.w\tr0, r9, r[12]$')
PX_R1 = re.compile(r'^(?:movw|movt|movw\.16)\tr1, #|^add\.w\tr0, r9, r1$')
PX_R2 = re.compile(r'^(?:movw|movt|movw\.16)\tr2, #|^add\.w\tr0, r9, r2$')
VIAR1 = [(re.compile(r'^(?:ldr|str)\tr\d+, \[r1\]$'), 4),
         (re.compile(r'^(?:ldrh|ldrsh\.w|strh)\tr\d+, \[r1\]$'), 2),
         (re.compile(r'^(?:ldrb|ldrsb\.w|strb)\tr\d+, \[r1\]$'), 1)]


def viar1(text):
    if not text.endswith(', [r1]'):
        return 0
    for rx, sz in VIAR1:
        if rx.match(text):
            return sz
    return 0


# ------------------------------------------------------------------ rules
def push_hit(f, a):
    """opt.c:221 peep_push: does push {r0} at line a open a pxline window
    closed by pop {r1} (the r1/r2 scratch renaming bookkeeping of the C)"""
    if not f.isins(a, 'push\t{r0}'):
        return False
    j = a + 1
    r1 = r2 = w1 = w2 = False
    while j < f.n and not f.isins(j, 'pop\t{r1}'):
        if f.lines[j].kind != 'ins' or not PXLINE.match(f.lines[j].text):
            return False
        t = f.lines[j].text
        if PX_R1.match(t):
            k = 2
        elif PX_R2.match(t):
            k = 3
        else:
            k = 1
        if k == 2:
            r1 = True
            if f.isins(j, 'add.w\tr0, r9, r1'):
                if not w1:
                    return False
            else:
                w1 = True
        if k == 3:
            r2 = True
            if f.isins(j, 'add.w\tr0, r9, r2'):
                if not w2:
                    return False
            else:
                w2 = True
        j += 1
    return j < f.n and not (r1 and r2)


def r_peep_push(f):
    return sum(1 for a in range(f.n) if push_hit(f, a))


def r_peep_push2(f):
    """opt.c:257 - peep_push's fallback for the same window where X uses r1
    itself (counted only where peep_push fails, as in cc)"""
    hits = 0
    for a in range(f.n):
        if not f.isins(a, 'push\t{r0}') or push_hit(f, a):
            continue
        j = a + 1
        w1 = False
        cnt = 0
        ok = False
        while j < f.n and not f.isins(j, 'pop\t{r1}'):
            if f.lines[j].kind != 'ins':
                break
            o = opinfo(f.lines[j])
            if o['opkind'] != 0 or o['mn'] in ('push', 'pop'):
                break
            if o['oprd'] == 13 or 13 in o['opmask'] or o['oprd'] == 2 or 2 in o['opmask']:
                break
            if 1 in o['opmask'] and not w1:
                break
            if o['oprd'] == 1:
                w1 = True
            cnt += 1
            if cnt > 40:
                break
            j += 1
        if j < f.n and f.isins(j, 'pop\t{r1}') and f.dead(2, j + 1):
            hits += 1
    return hits


def r_peep_tor1(f):
    """opt.c:279 - X r0,... ; mov r1|r2, r0 -> X r1|r2,... when r0 dies"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins':
            continue
        b = a + 1
        if not f.isins(b, 'mov\tr1, r0') and not f.isins(b, 'mov\tr2, r0'):
            continue
        rd = f.lines[b].text[5]
        v = f.pnum(b + 1, 'movw\tr0, #')
        if 0 <= v <= 255 and rd == '1' and (
                f.isins(b + 2, 'cmp\tr1, r0') or f.isins(b + 2, 'adds\tr0, r1, r0')
                or f.isins(b + 2, 'subs\tr0, r1, r0')):
            continue                         # peep_mov's shape, cc defers
        if not (f.ldform(a)[0] or re.match(
                r'^(?:ldr|ldrb|ldrh|ldrsb\.w|ldrsh\.w)\tr0, \[|^movw\tr0, #|^subw\tr0, '
                r'|^addw\tr0, |^add\.w\tr0, r|^adds\tr0, r|^subs\tr0, r',
                f.lines[a].text)):
            continue
        if f.dead(0, b + 1):
            hits += 1
    return hits


def r_peep_mov(f):
    """opt.c:356 - mov r1, rS ; movw r0, #N<=255 ; cmp r1,r0 | adds/subs r0,r1,r0"""
    hits = 0
    for a in range(f.n):
        if not f.preins(a, 'mov\tr1, r'):
            continue
        t = f.lines[a].text
        sr = regword(t[8:]) if len(t) > 8 else -1
        if sr < 0 or sr > 12:
            continue
        b, c, e = a + 1, a + 2, a + 3
        v = f.pnum(b, 'movw\tr0, #')
        if v < 0 or v > 255:
            continue
        if f.isins(c, 'cmp\tr1, r0') and f.dead(0, e) and f.dead(1, e):
            hits += 1
        elif sr == 0 and (f.isins(c, 'adds\tr0, r1, r0')
                          or f.isins(c, 'subs\tr0, r1, r0')) and f.dead(1, e):
            hits += 1
    return hits


def r_peep_r1fr(f):
    """opt.c:304 - subw/addw r1, r7, #N ; accesses through [r1] -> [r7, #off]"""
    hits = 0
    for a in range(f.n):
        v = f.pnum(a, 'subw\tr1, r7, #')
        if v >= 0:
            off = -v
        else:
            off = f.pnum(a, 'addw\tr1, r7, #')
            if off < 0:
                continue
        j = a + 1
        cnt = 0
        nn = 0
        bad = False
        while j < f.n and f.lines[j].kind == 'ins' and nn < 8:
            o = opinfo(f.lines[j])
            if o['opkind'] != 0:
                break
            sz = viar1(f.lines[j].text)
            if sz:
                if not offok(off, sz) or re.match(r'^str(?:b|h)?\tr1[, ]', f.lines[j].text):
                    bad = True
                    break
                cnt += 1
                if o['oprd'] == 1:
                    j += 1
                    break
            else:
                if 1 in o['opmask']:
                    bad = True
                    break
                if o['oprd'] == 1:
                    break
            j += 1
            nn += 1
        if not bad and cnt and f.dead(1, j):
            hits += 1
    return hits


def r_peep_idx(f):
    """opt.c:336 - adds r0, r1|r2, r0 ; LD r0, [r0] -> LD r0, [rA, r0]"""
    hits = 0
    for a in range(f.n):
        if not f.isins(a, 'adds\tr0, r1, r0') and not f.isins(a, 'adds\tr0, r2, r0'):
            continue
        if f.ldform(a + 1)[0] and f.fdead(a + 2):
            hits += 1
    return hits


def r_peep_reload(f):
    """opt.c:344 - str r0, [r7, #off] ; ldr rX, [r7, #off] -> str ; mov rX, r0"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins' or not f.lines[a].text.startswith('str\tr0, [r7, #'):
            continue
        b = a + 1
        if b >= f.n or f.lines[b].kind != 'ins':
            continue
        t = f.lines[a].text
        u = f.lines[b].text
        if u.startswith('ldr\tr') and u[6:7] == ',' and u[5] in '012' and u[7:] == t[7:]:
            hits += 1
    return hits


def r_peep_store(f):
    """opt.c:373 - subw/addw r0,r7,#N ; mov r1,r0 ; X<=12 ; str r0,[r1] -> direct"""
    hits = 0
    for a in range(f.n):
        off = f.froff(a)
        if off == 1:
            continue
        m = a + 1
        if not f.isins(m, 'mov\tr1, r0'):
            continue
        j = m + 1
        if not f.dead(0, j):
            continue
        nn = 0
        while j < f.n and f.lines[j].kind == 'ins' and not f.stform(j)[0]:
            o = opinfo(f.lines[j])
            if o['opkind'] != 0 or o['oprd'] == 1 or 1 in o['opmask'] or o['oprd'] == 13:
                break
            nn += 1
            if nn > 12:
                break
            j += 1
        mn, sz = f.stform(j) if j < f.n else (None, 0)
        if mn and offok(off, sz) and f.dead(1, j + 1):
            hits += 1
    return hits


def r_peep_ite(f):
    """opt.c:389 - ite C ; movC r0,#1 ; mov!C r0,#0 ; cmp r0,#0 ; beq|bne -> b!C|bC"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins':
            continue
        m = re.fullmatch(r'ite\t(eq|ne|cs|cc|mi|pl|vs|vc|hi|ls|ge|lt|gt|le)',
                         f.lines[a].text)
        if not m:
            continue
        cc = m.group(1)
        b, c, d, e = a + 1, a + 2, a + 3, a + 4
        if e >= f.n:
            continue
        tb = f.lines[b].text if b < f.n and f.lines[b].kind == 'ins' else ''
        tc = f.lines[c].text if c < f.n and f.lines[c].kind == 'ins' else ''
        if not (tb.startswith('mov') and tc.startswith('mov')
                and f.isins(d, 'cmp\tr0, #0')):
            continue
        if tb[5:] != '\tr0, #1' or tb[3:5] != cc:
            continue
        if tc[5:] != '\tr0, #0' or tc[3:5] != CC_PAIR[cc]:
            continue
        if f.lines[e].kind != 'br' or f.lines[e].cond not in ('eq', 'ne'):
            continue
        k = f.labat.get(f.lines[e].target, -1)
        if k < 0:
            continue
        if f.dead(0, e + 1) and f.dead(0, k) and f.fdead(e + 1) and f.fdead(k):
            hits += 1
    return hits


def r_peep_br(f):
    """opt.c:407 - branch shapes: b L;L: / dead code after b / bC L1;b L2;L1: /
    branch to a branch (target rewrite) / branch to a same-condition branch"""
    shapes = {'br_next_label': 0, 'br_unreachable': 0, 'br_fold': 0,
              'br_thunk': 0, 'br_samecond': 0}
    for a in range(f.n):
        l = f.lines[a]
        if l.kind != 'br':
            continue
        hit_a = False
        if l.cond is None:
            j = a + 1
            while j < f.n and f.lines[j].kind == 'lab':
                if f.lines[j].text == l.target:
                    shapes['br_next_label'] += 1
                    hit_a = True
                    break
                j += 1
            if not hit_a and a + 1 < f.n and f.lines[a + 1].kind != 'lab':
                shapes['br_unreachable'] += 1
        elif a + 1 < f.n and f.lines[a + 1].kind == 'br' and f.lines[a + 1].cond is None:
            if a + 2 < f.n and f.lines[a + 2].kind == 'lab' and f.lines[a + 2].text == l.target:
                shapes['br_fold'] += 1
        t = f.labat.get(l.target, -1)
        if t < 0:
            continue
        u = t
        while u < f.n and f.lines[u].kind == 'lab':
            u += 1
        if u < f.n and f.lines[u].kind == 'br':
            lu = f.lines[u]
            if lu.cond is None and lu.target != l.target and lu.target in f.labat:
                shapes['br_thunk'] += 1
            if l.cond is not None and lu.cond == l.cond and lu.target != l.target \
                    and lu.target in f.labat:
                shapes['br_samecond'] += 1
    return shapes


def r_peep_ld(f):
    """opt.c:428 - (subw|addw r0,r7,#N | add.w r0,r9,rA) ; LD r0,[r0] -> one load"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins':
            continue
        mn, sz = f.ldform(a + 1) if a + 1 < f.n else (None, 0)
        if not mn:
            continue
        off = f.froff(a)
        if off != 1 and offok(off, sz):
            hits += 1
        elif f.isins(a, 'add.w\tr0, r9, r1') or f.isins(a, 'add.w\tr0, r9, r2'):
            hits += 1
    return hits


def r_peep_hsrc(f):
    """licm.c:405 - mov rA, rP ; X (cc needs register-promotion info; kiln has
    none: counts the syntactic shape mov r0-r3, r4|r5|r6|r10|r11 + next ins)"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins':
            continue
        if re.match(r'^mov\tr[0-3], (?:r[456]|r1[01])$', f.lines[a].text) \
                and a + 1 < f.n and f.lines[a + 1].kind == 'ins':
            hits += 1
    return hits


def r_peep_tohi(f):
    """licm.c:420 - X rA ; mov rP, rA (same promotion caveat: shape only)"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins':
            continue
        b = a + 1
        if b >= f.n or f.lines[b].kind != 'ins':
            continue
        m = re.match(r'^mov\tr(?:4|5|6|1[01]), (r[0-3])$', f.lines[b].text)
        if not m:
            continue
        if opinfo(f.lines[a])['oprd'] == regword(m.group(1)):
            hits += 1
    return hits


def r_peep_astore(f):
    """licm.c:438 - subw/addw r0,r7,#N ; push{r0} ; X ; pop{r1} ; ST r0,[r1]
    -> ST r0,[r7,#off], with cc's stack-depth guard (push/pop dep, add sp,
    the mov r2, sp syscall window, the ldr r1,[sp,#N] call slot)"""
    hits = 0
    for a in range(f.n):
        off = f.froff(a)
        b = a + 1
        if off == 1 or not f.isins(b, 'push\t{r0}'):
            continue
        if not f.dead(0, b + 1):
            continue
        j = b + 1
        dep = 0
        nn = 0
        ok = True
        while j < f.n and not (dep == 0 and f.isins(j, 'pop\t{r1}')):
            if f.lines[j].kind != 'ins':
                ok = False
                break
            nn += 1
            if nn > 200:
                ok = False
                break
            t = f.lines[j].text
            if t == 'push\t{r0}':
                dep += 1
            elif t == 'pop\t{r1}':
                dep -= 1
            elif t.startswith('add\tsp, #'):
                dep -= f.pnum(j, 'add\tsp, #') // 4
                if dep < 0:
                    ok = False
                    break
            elif t.startswith('ldr\tr1, [sp, #'):
                if int(t[14:].rstrip(']')) >= 4 * dep:
                    ok = False
                    break
            elif t == 'mov\tr2, sp':
                k = 0
                while j < f.n and k < 8 and not f.preins(j, 'movs\tr1, #'):
                    j += 1
                    k += 1
                if k >= 8 or not f.preins(j, 'movs\tr1, #') or f.pnum(j, 'movs\tr1, #') > dep:
                    ok = False
                    break
                while j < f.n and not f.isins(j, 'pop\t{r4}'):
                    if f.lines[j].kind != 'ins':
                        ok = False
                        break
                    j += 1
                if j >= f.n:
                    ok = False
                    break
            else:
                o = opinfo(f.lines[j])
                if o['opkind'] in (2, 4) or o['oprd'] == 13 or 13 in o['opmask'] \
                        or o['mn'] in ('push', 'pop'):
                    ok = False
                    break
            j += 1
        if not ok or j >= f.n:
            continue
        k = j + 1
        mn, sz = f.stform(k) if k < f.n else (None, 0)
        if mn and offok(off, sz) and f.dead(1, k + 1):
            hits += 1
    return hits


def r_peep_gidx(f):
    """licm.c:475 - add.w rA, r9, rA ; <=3 lines ; LD/ST rX, [rA] -> [r9, rA]"""
    hits = 0
    for a in range(f.n):
        if f.isins(a, 'add.w\tr1, r9, r1'):
            ra = 1
        elif f.isins(a, 'add.w\tr2, r9, r2'):
            ra = 2
        else:
            continue
        j = a + 1
        nn = 0
        while j < f.n and f.lines[j].kind == 'ins' and nn < 4:
            t = f.lines[j].text
            if len(t) > 6 and t.endswith('[r%d]' % ra) and re.match(
                    r'^(?:ldr|ldrb|ldrh|ldrsb\.w|ldrsh\.w|str|strb|strh)\t', t):
                o = opinfo(f.lines[j])
                if o['oprd'] == ra:
                    if not o['oppw']:
                        break
                elif not f.dead(ra, j + 1):
                    break
                if t.startswith('st'):
                    m = re.match(r'^st\w*\t(r\d+),', t)
                    if m and m.group(1) == 'r%d' % ra:
                        break
                hits += 1
                break
            o = opinfo(f.lines[j])
            if o['opkind'] != 0 or o['oprd'] == ra or ra in o['opmask']:
                break
            j += 1
            nn += 1
    return hits


def r_peep_dce(f):
    """opt.c/licm.c:531, fp.c:242 - a dead `mov r0-r3, ...` (peep_dce)"""
    hits = 0
    for a in range(f.n):
        if f.lines[a].kind != 'ins':
            continue
        o = opinfo(f.lines[a])
        if o['opkind'] != 0:
            continue
        if 0 <= o['oprd'] <= 3 and o['mn'] in ('mov', 'vmov') and f.dead(o['oprd'], a + 1):
            hits += 1
    return hits


def r_peep_icall(f):
    """licm.c:502 - push{r0} ; ldr r1,[sp,#0] ; blx r1 ; add sp,#4 -> blx r0"""
    return sum(1 for a in range(f.n)
               if f.isins(a, 'push\t{r0}') and f.isins(a + 1, 'ldr\tr1, [sp, #0]')
               and f.isins(a + 2, 'blx\tr1') and f.isins(a + 3, 'add\tsp, #4'))


def r_peep_fp(f):
    """fp.c:279 (fmov/vstr/fpush/fp-dce) - any VFP line: kiln emits none, so
    this stands or falls with the whole fp rule family"""
    return sum(1 for a in range(f.n)
               if f.lines[a].kind == 'ins' and f.lines[a].text.startswith('v'))


RULES = [
    ('peep_push', 'opt.c:221', 'push {r0} pxline+ pop {r1}', r_peep_push),
    ('peep_push2', 'opt.c:257', 'same window, X uses r1 (fallback: push failed)', r_peep_push2),
    ('peep_tor1', 'opt.c:279', 'X r0,.. ; mov r1|r2,r0 -> X r1|r2 (r0 dies)', r_peep_tor1),
    ('peep_mov', 'opt.c:356', 'mov r1,rS ; movw r0,#N<=255 ; cmp|adds|subs r1,r0', r_peep_mov),
    ('peep_r1fr', 'opt.c:304', 'subw/addw r1,r7,#N ; [r1] access -> [r7,#off]', r_peep_r1fr),
    ('peep_idx', 'opt.c:336', 'adds r0,rA,r0 ; LD r0,[r0] -> LD r0,[rA,r0]', r_peep_idx),
    ('peep_reload', 'opt.c:344', 'str r0,[r7,#off] ; ldr rX,[r7,#off] -> mov', r_peep_reload),
    ('peep_store', 'opt.c:373', 'subw r0,r7,#N ; mov r1,r0 ; X ; str r0,[r1]', r_peep_store),
    ('peep_ite', 'opt.c:389', 'ite C ; movC/mov!C r0,#1/#0 ; cmp r0,#0 ; beq|bne', r_peep_ite),
    ('peep_br', 'opt.c:407', 'branch fold / dead code / thunk shapes', r_peep_br),
    ('peep_ld', 'opt.c:428', 'subw/addw r0,r7 ; LD r0,[r0] -> LD r0,[r7,#off]', r_peep_ld),
    ('peep_hsrc', 'licm.c:405', 'mov rA,rP ; X (promotion guard N/A: shape only)', r_peep_hsrc),
    ('peep_tohi', 'licm.c:420', 'X rA ; mov rP,rA (promotion guard N/A: shape only)', r_peep_tohi),
    ('peep_astore', 'licm.c:438', 'subw r0,r7 ; push{r0} ; X ; pop{r1} ; str r0,[r1]', r_peep_astore),
    ('peep_gidx', 'licm.c:475', 'add.w rA,r9,rA ; LD/ST [rA] -> [r9,rA]', r_peep_gidx),
    ('peep_dce', 'fp.c:242', 'dead mov r0-r3 (peep_dce)', r_peep_dce),
    ('peep_icall', 'licm.c:502', 'push{r0} ; ldr r1,[sp,#0] ; blx r1 ; add sp,#4', r_peep_icall),
    ('peep_fp*', 'fp.c:279', 'any VFP line (fmov/vstr/fpush/fp-dce family)', r_peep_fp),
]


# ------------------------------------------------------------------ extras
def extras(files):
    ex = []
    push_n = pop_n = adj = pairs = 0
    dead_str = dead_str_r1 = dead_str_r7 = 0
    movw_cmp = movw_cmp_imm = 0
    mov_sp_r7 = pop_r7_pc = epilogue = 0
    beyond_r9 = beyond_grow = 0
    for f in files:
        lines, n = f.lines, f.n
        for i, l in enumerate(lines):
            if l.kind != 'ins':
                continue
            t = l.text
            mn = opinfo(l)['mn']
            if mn in ('push', 'pop'):
                push_n += mn == 'push'
                pop_n += mn == 'pop'
                if mn == 'push':
                    dep = 1
                    j = i + 1
                    adjacent = True
                    while j < n and dep:
                        if lines[j].kind == 'ins':
                            oj = opinfo(lines[j])
                            if oj['mn'] == 'push':
                                dep += 1
                            elif oj['mn'] == 'pop':
                                dep -= 1
                            elif oj['opkind'] in (1, 2) or oj['oprd'] == 13 \
                                    or lines[j].text.startswith('add\tsp, #'):
                                break        # unbalanced: no clean pair here
                            elif adjacent:
                                adjacent = False
                        elif lines[j].kind == 'lab':
                            break            # a loop back-edge: give up
                        j += 1
                    if dep == 0:
                        pairs += 1
                        if adjacent:
                            adj += 1
            if mn in ('str', 'strb', 'strh'):
                # dead store: this location written again before any load of
                # the same textual location, no control-flow in between, and
                # the base register untouched in the window (approximation)
                lb = t.find('[')
                if lb >= 0:
                    loc = t[lb:]
                    base = re.match(r'\[?(r\d+|sp)', loc)
                    baser = regword(base.group(1)) if base else -1
                    j = i + 1
                    while j < n and lines[j].kind == 'ins':
                        oj = opinfo(lines[j])
                        if oj['opkind'] != 0:
                            break
                        u = lines[j].text
                        if baser >= 0 and oj['oprd'] == baser:
                            break            # base recomputed: unknown alias
                        if loc in u:
                            if oj['mn'] in ('str', 'strb', 'strh'):
                                dead_str += 1
                                if '[r1]' in loc:
                                    dead_str_r1 += 1
                                if loc.startswith('[r7, #'):
                                    dead_str_r7 += 1
                                break
                            break            # a load of the same location
                        j += 1
            if t.startswith('movw\tr0, #') and t[9:].isdigit() and int(t[9:]) <= 255:
                for k in (i + 1, i + 2):
                    if k < n and lines[k].kind == 'ins':
                        u = lines[k].text
                        if re.match(r'^cmp\tr[12], r0$', u):
                            movw_cmp += 1
                            break
                        if re.match(r'^cmp\tr0, #', u):
                            movw_cmp_imm += 1
                            break
            if t == 'mov\tsp, r7':
                mov_sp_r7 += 1
                j = i + 1
                while j < n and lines[j].kind == 'lab':
                    j += 1
                if j < n and lines[j].kind == 'ins' and lines[j].text == 'pop\t{r7, pc}':
                    epilogue += 1
            if t == 'pop\t{r7, pc}':
                pop_r7_pc += 1
            if t.startswith('addw\tr0, r9, #') and i + 1 < n \
                    and lines[i + 1].kind == 'ins' \
                    and re.match(r'^(?:ldr|ldrb|ldrsb\.w|ldrh|ldrsh\.w|str|strb|strh)\tr0, \[r0\]$',
                                 lines[i + 1].text):
                beyond_r9 += 1
            if t.startswith('subw\tr0, r7, #') and i + 1 < n \
                    and lines[i + 1].kind == 'ins' and lines[i + 1].text == 'push\t{r0}':
                beyond_grow += 1
    ex.append(('push {rN} lines / pop {rM} lines', '%d / %d' % (push_n, pop_n)))
    ex.append(('push/pop pairs (matched by depth, calls and sp moves end a pair)', pairs))
    ex.append(('  ... adjacent: no instruction between a push and its pop', adj))
    ex.append(('dead str: same location stored twice before any load of it', dead_str))
    ex.append(('  ... through [r1] (kiln local-slot stores)', dead_str_r1))
    ex.append(('  ... through [r7, #off]', dead_str_r7))
    ex.append(('movw r0,#N<=255 ; (<=2 lines) cmp r1|r2, r0', movw_cmp))
    ex.append(('movw r0,#N<=255 ; (<=2 lines) cmp r0, #imm', movw_cmp_imm))
    ex.append(('mov sp, r7', mov_sp_r7))
    ex.append(('pop {r7, pc}', pop_r7_pc))
    ex.append(('epilogue tail: mov sp, r7 ; pop {r7, pc}', epilogue))
    return ex, {'addw r0, r9, #N ; LD/ST r0, [r0] (global slot -> [r9, #N])': beyond_r9,
                'subw r0, r7, #N ; push {r0} (address spill; peep_astore entry)': beyond_grow}


def pipeline(files):
    """chain-rule composition: kiln's `push {r0} X pop {r1} ; cmp r1, r0` is
    cc's peep_push followed by peep_mov - the peep_mov fingerprint is 0 in the
    raw dialect but fires once peep_push has folded the window to mov r1, r0.
    Count how many cmp-after-pop windows peep_push would fold, and how many
    are the single `movw r0, #N<=255` window peep_mov then consumes."""
    out = []
    cmp_after_pop = folded = chain_mov = 0
    for f in files:
        for j, l in enumerate(f.lines):
            if l.kind != 'ins' or not re.match(r'^cmp\tr[12], r0$', l.text):
                continue
            if j < 2 or f.lines[j - 1].kind != 'ins' or f.lines[j - 1].text != 'pop\t{r1}':
                continue
            q = j - 2
            while q >= 0 and f.lines[q].kind == 'ins' and f.lines[q].text != 'push\t{r0}':
                if f.lines[q].text == 'pop\t{r1}':
                    break
                q -= 1
            if q < 0 or f.lines[q].text != 'push\t{r0}':
                continue
            cmp_after_pop += 1
            if push_hit(f, q):
                folded += 1
                win = f.lines[q + 1:j - 1]
                if len(win) == 1 and win[0].text.startswith('movw\tr0, #') \
                        and win[0].text[9:].isdigit() and int(win[0].text[9:]) <= 255:
                    chain_mov += 1
    out.append(('cmp r1|r2, r0 right after pop {r1} (push/pop compare shape)', cmp_after_pop))
    out.append(('  ... inside a push {r0} .. pop {r1} window peep_push folds', folded))
    out.append(('  ... window exactly movw r0,#N<=255 (then peep_mov fires)', chain_mov))
    return out


def label_census(raws):
    defined = kl = unref = kl_unref = 0
    for raw in raws:
        names = set(m.group(1) for m in re.finditer(LAB_RE, raw) if m.group(0)[0] != '\t')
        refs = set()
        for raw_line in raw.split('\n'):
            if not raw_line.startswith('\t') or raw_line.startswith('\t.'):
                continue                     # directives and label defs are not refs
            for w in re.findall(r'[A-Za-z_.$][\w.$]*', raw_line):
                if w in names:
                    refs.add(w)
        for name in names:
            defined += 1
            iskl = re.fullmatch(r'kL\d+', name) is not None
            if iskl:
                kl += 1
            if name not in refs:
                unref += 1
                if iskl:
                    kl_unref += 1
    return defined, kl, unref, kl_unref


# ------------------------------------------------------------------ main
def emit_corpus():
    if not os.path.exists(KILN):
        sys.exit('fingerprint_opt: %s is not built (make)' % KILN)
    os.makedirs(FP, exist_ok=True)
    for src in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
        app = os.path.basename(src)[:-5]
        out = os.path.join(FP, app + '.s')
        r = subprocess.run([KILN, '-S', '-o', out, os.path.relpath(src, ROOT)],
                           capture_output=True, text=True, cwd=ROOT, timeout=60)
        if r.returncode != 0:
            sys.exit('fingerprint_opt: kiln -S %s failed: %s' % (app, r.stderr.strip()))


def main():
    argv = sys.argv[1:]
    if '--emit' in argv:
        argv.remove('--emit')
        emit_corpus()
    targets = argv or [FP]
    paths = []
    for t in targets:
        paths += sorted(glob.glob(os.path.join(t, '*.s'))) if os.path.isdir(t) else [t]
    if not paths:
        sys.exit('fingerprint_opt: no .s files in %s (run with --emit)' % targets)
    raws = [open(p).read() for p in paths]
    files = [File(os.path.basename(p), parse(raw)) for p, raw in zip(paths, raws)]

    total_lines = sum(raw.count('\n') for raw in raws)
    ins_lines = sum(1 for f in files for l in f.lines if l.kind == 'ins')
    print('kiln .s fingerprint: %d files, %d lines, %d instruction lines'
          % (len(files), total_lines, ins_lines))
    print()
    print('%-13s %-9s %6s  %s' % ('rule', 'src', 'hits', 'pattern (liveness guards ported from cc)'))
    br_shapes = None
    for name, src, desc, fn in RULES:
        total = 0
        for f in files:
            res = fn(f)
            if isinstance(res, dict):
                br_shapes = {k: br_shapes.get(k, 0) + v for k, v in res.items()} \
                    if br_shapes else dict(res)
                total += sum(res.values())
            else:
                total += res
        print('%-13s %-9s %6d  %s' % (name, src, total, desc))
    if br_shapes:
        print()
        print('peep_br breakdown:')
        for k in sorted(br_shapes):
            print('  %-15s %6d' % (k, br_shapes[k]))

    ex, beyond = extras(files)
    print()
    print('extra shape counts:')
    for k, v in ex:
        print('  %-62s %6s' % (k, v))
    for k, v in pipeline(files):
        print('  %-62s %6s' % (k, v))
    defined, kl, unref, kl_unref = label_census(raws)
    print('  %-62s %6d' % ('unreferenced kL labels (of %d kL labels defined)' % kl, kl_unref))
    print('  %-62s %6s' % ('labels defined / never referenced (all names)',
                           '%d / %d' % (defined, unref)))

    dirs = {}
    mns = {}
    content = 0
    for raw in raws:
        for raw_line in raw.split('\n'):
            s = raw_line.rstrip()
            if not s.strip():
                continue
            content += 1
            if s.startswith('\t.'):
                d = s.strip().split(None, 1)[0]
                dirs[d] = dirs.get(d, 0) + 1
                continue
            if not s.startswith('\t') or s.endswith(':'):
                continue
            mn = s[1:].split('\t', 1)[0]
            mns[mn] = mns.get(mn, 0) + 1
    dcount = sum(dirs.values())
    print()
    print('directive lines: %d of %d content lines (%.1f%%): %s'
          % (dcount, content, 100.0 * dcount / content,
             ', '.join('%s %d' % (d, c) for d, c in
                       sorted(dirs.items(), key=lambda x: -x[1])) or 'none'))
    print()
    print("beyond-mirror candidate shapes (not rules in cc's set):")
    for k, v in beyond.items():
        print('  %-62s %6d' % (k, v))
    print()
    print('top instruction mnemonics:')
    for mn, c in sorted(mns.items(), key=lambda x: -x[1])[:20]:
        print('  %-12s %6d' % (mn, c))


if __name__ == '__main__':
    main()
