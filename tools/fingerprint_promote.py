#!/usr/bin/env python3
"""Fingerprint what cc's promote() (src/compiler/regs.c:1041) would hand out on
kiln's `kiln -O` assembly dialect: the phase-22 Task-0 probe for locals in
registers, the go/no-go measurement before any optk stage-B code exists.

Every law below is transcribed from src/compiler/regs.c (r7ref :43, calllive
:971-1030, promote :1041-1137, iscall :990) over a line classifier that
mirrors src/kiln/optk.c's build_lines() exactly (line kinds, the kL decode,
and the .global NAME + NAME: function windows Task 1 cross-checks against),
so a counted "candidate" is promote's own eligibility verdict on this text,
not a similar-looking pattern. Kiln-specific law deviations, per the spec
(docs/superpowers/specs/2026-12-12-kiln-phase22-locals-in-registers-design.md):

  law 1   eligibility mirror plus the text-side escape law: a slot dies on any
          subw/addw rX, r7, #N naming it; an r7 use the scan cannot classify
          bails the whole function (counted per function).
  law 2   the pool r4,r5,r6,r10,r11 filtered per function by naming: variant
          A refuses a register named anywhere in the body, variant B applies
          the bracket law for r4 (occurrences inside a balanced push {r4} ..
          pop {r4} unit preserve it). Both variants are measured; the
          hand-authored fixtures in build/fp22/ pin both against the
          unbalanced-bracket shape no .kiln source can express.
  law 3   the clobber table: per emitted blx r8 syscall-leg shape the register
          set written outside its push {r4} bracket (derived from the corpus,
          printed as a checked-in table); bl = the corpus's actual callee
          writes (transitive closure), which exposes the r5/r6 slice-scanner
          hazard AAPCS would not; the syscall leg preserves r4-r11 (kernel
          CTX_FRAME kernel.ino:1076, cc iscall regs.c:990, the selfhost fixed
          point) and is NOT a call for calllive.
  law 4   calllive mirror over kiln's branch shapes, with cc's quirks kept
          verbatim (cl_reach falls through an unconditional b, unknown forms
          keep the slot, call-free functions are exempt wholesale).
  law 5   weight 1 per access times 8 per loop depth, parameter penalty -1.
  law 6b  a LOCAL slot whose first in-order plain reference is a LOAD is not
          promoted (the conservative plan deviation); the count is reported,
          never suppressed. Parameters are exempt: their entry load is the
          initialization (probe reading, recorded in NOTES).
  rewrite predicted line/byte delta: slot reads/writes to movs (1 line for 1
          line), one entry load per promoted parameter after mov r7, sp at the
          shifted offset, the grown push line and every grown pop line, and
          every un-promoted rfoff > 4 literal shifted by sh = 4 * npro.

Usage (every table prints the command that regenerates it):
  python3 tools/fingerprint_promote.py --emit     emit the corpus into build/fp22
  python3 tools/fingerprint_promote.py [dir ...]  analyze (default build/fp22)

Groups in build/fp22: apps/ (17 port apps, kiln -O -S), cases/ (optcases),
kbench/ (twins), lib/ (members, kiln -c -O through the build/fp22/shim/as
wrapper that keeps the temporary .s -c would delete) and libplain/ (the same
members plain -c, the bytes the archive ships today). Gate 1 is the suite-wide
projected TEXT reduction over apps/ (3% threshold); gate 2 is per member.
"""
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FP = os.path.join(ROOT, 'build', 'fp22')
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')
OPTCASES = os.path.join(ROOT, 'tests', 'kiln', 'optcases')
KBENCH = os.path.join(ROOT, 'tests', 'kbench')
LIBSRC = os.path.join(ROOT, 'src', 'kiln', 'lib')

REGEN = 'python3 tools/fingerprint_promote.py --emit && python3 tools/fingerprint_promote.py'

# ------------------------------------------------------------------ build_lines mirror
# optk.c's kinds; L_DEL never appears in fresh emitted text but nx() skips it
# so the walk matches optk's arrays line for line.
K_INS, K_LAB, K_DIR, K_DAT, K_BAR, K_BR, K_UNK = 1, 2, 3, 4, 5, 6, 7

COND = {'b.w': -1, 'beq.w': 0, 'bne.w': 1, 'bhs.w': 2, 'blo.w': 3, 'bhi.w': 4,
        'bls.w': 5, 'bge.w': 6, 'blt.w': 7, 'bgt.w': 8, 'ble.w': 9}

# optk.c mnemok(), verbatim set
MNEMOK = set('''add add.w adds addw ands asr.w bic.w cmn cmp eors ite ldr ldrb lsl lsl.w
mls mov moveq movge movgt movle movlt movne movs movt movw muls mvns negs orrs pop push
sdiv str strb sub sub.w subs subw'''.split())


def kldig(t):
    """optk.c kldig: kL + digits only -> the id, else -1"""
    if len(t) < 3 or not t.startswith('kL'):
        return -1
    d = t[2:]
    if not d.isdigit() or int(d) > 65535:
        return -1
    return int(d)


def islabname(t):
    return re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*', t) is not None


class Line:
    __slots__ = ('kind', 'body', 'raw', 'win', 'lab', 'cond')

    def __init__(self, kind, body, raw, win, lab=-1, cond=-1):
        self.kind, self.body, self.raw, self.win, self.lab, self.cond = \
            kind, body, raw, win, lab, cond


def build_lines(text):
    """the capture into lines: the same decisions optk.c build_lines makes, in
    the same order (datamode, the .global pend name, the window id). Returns
    (lines, nwin). body = text after the leading tab, newline stripped."""
    lines = []
    datamode = 0
    pend = None
    wid = 0
    for raw in text.splitlines(keepends=True):
        s = raw[1:] if raw.startswith('\t') else raw
        body = s.rstrip('\n')
        lab = -1
        cond = -1
        if datamode:
            kind = K_DAT
        elif s.startswith('.'):
            kind = K_DIR
            m = re.match(r'\.global[\t ]+([^\t\n ]+)', s)
            if s.startswith('.data') and (len(s) <= 5 or s[5] in '\t \n'):
                datamode = 1
            if m:
                pend = m.group(1)
        elif body.endswith(':') and islabname(body[:-1]):
            kind = K_LAB
            lab = kldig(body[:-1])
            if pend is not None:
                if body[:-1] == pend:
                    wid += 1
                pend = None
        else:
            m = re.match(r'([^\t ]*)[\t ]*([^\n]*)', body)
            mn, rest = m.group(1), m.group(2)
            if mn in ('bl', 'blx'):
                kind, cond = K_BAR, 1          # every call is a barrier
            elif mn == 'bx':
                kind, cond = K_BAR, 3
            elif mn == 'pop' and rest.startswith('{r7, pc}') and len(rest) == 8:
                kind, cond = K_BAR, 2          # the epilogue pop returns
            elif mn in COND:
                kind, cond = K_BR, COND[mn]
                lab = kldig(rest)
            elif mn in MNEMOK:
                kind = K_INS
            else:
                kind = K_UNK                   # default safe: inert, a barrier
        lines.append(Line(kind, body, raw, wid, lab, cond))
    return lines, wid


# ------------------------------------------------------------------ opinfo
# port of tools/fingerprint_opt.py's opinfo (itself cc opt.c:52), kept to what
# the clobber derivation needs: the written register set per line.
PUREW_MN = {'mov', 'movs', 'movw', 'movt', 'mvns', 'ldr', 'ldrb', 'mvn'}
FLAGSET_MN = {'cmp', 'cmn', 'adds', 'subs', 'movs', 'muls', 'ands', 'orrs',
              'eors', 'bic.w', 'asr.w', 'lsl', 'lsl.w'}


def regword(w):
    if re.fullmatch(r'r[0-9]', w):
        return int(w[1])
    if re.fullmatch(r'r1[0-5]', w):
        return 10 + int(w[2])
    return {'sp': 13, 'lr': 14, 'pc': 15}.get(w, -1)


def writes(body):
    """registers this line writes (oprd + pop lists), -1-filtered; the clobber
    derivation's authority is the write set, so str/cmp reads stay out"""
    m = re.match(r'([^\t ]*)[\t ]*([^\n]*)', body)
    mn, rest = m.group(1), m.group(2)
    w = set()
    if mn in ('bl', 'blx'):
        if mn == 'blx':                        # the syscall writes r0 (return)
            w.add(0)
        return w
    if mn == 'pop':
        for tok in re.findall(r'r[0-9]|r1[0-5]|lr|pc', rest):
            r = regword(tok)
            if 0 <= r < 15:
                w.add(r)
        return w
    if mn in ('push', 'cmp', 'cmn', 'str', 'strb', 'b.w') or mn in COND:
        return w
    if mn.startswith('it'):
        return w
    m2 = re.match(r'(r[0-9]|r1[0-5])[\t ,]', rest + '\t')
    if m2:
        r = regword(m2.group(1))
        if r == 13 and mn.startswith('add') and '#4' in rest:
            return {13}
        if r >= 0:
            w.add(r)
    return w


# ------------------------------------------------------------------ r7ref mirror
IDCH = re.compile(r'[A-Za-z0-9_]')


def r7ref(line):
    """regs.c r7ref() over a kiln line body: (0 none/exempt | 1 known, | 2 the
    unknown use that bails the function), plus (off, plain) for kind 1."""
    if line.kind in (K_LAB, K_DIR, K_DAT, K_BR):
        return 0, 0, 0
    t = line.body
    u = None
    for m in re.finditer(r'r7', t):
        i = m.start()
        if (i == 0 or not IDCH.match(t[i - 1])) and (i + 2 >= len(t) or not IDCH.match(t[i + 2])):
            u = i
            break
    if u is None:
        return 0, 0, 0
    if t in ('push\t{r7, lr}', 'mov\tr7, sp', 'mov\tsp, r7', 'pop\t{r7, pc}'):
        return 0, 0, 0
    if t.startswith('push\t{') and re.search(r'\br7\b', t[6:]):
        return 0, 0, 0        # promote's grown entry
    if t.startswith('pop\t{') and re.search(r'\bpc\b', t[5:]):
        return 0, 0, 0        # the grown return (cc's fl_pc_end)
    if not t[u:].startswith('r7, #'):
        return 2, 0, 0
    v = t[u + 5:]
    neg = v.startswith('-')
    if neg:
        v = v[1:]
    k = 0
    while k < len(v) and v[k].isdigit():
        k += 1
    if k == 0 or k > 6:
        return 2, 0, 0
    off = int(v[:k])
    if neg:
        off = -off
    if t.startswith('subw\t'):
        off = -off
    plain = 0
    if (k < len(v) and v[k] == ']' and k + 1 == len(v) and t[5:6] in '0123'
            and (t.startswith('ldr\tr') or t.startswith('str\tr'))
            and t[6:14] == ', [r7, #'):
        plain = 1
    return 1, off, plain


def slotix(off):
    i = (off & -4) // 4 + 256
    return i if 0 <= i < 512 else -1


def slotoff(ix):
    return (ix - 256) * 4


# ------------------------------------------------------------------ bracket law
def _brk_ops(lines, reg):
    """(push_or_pop, names_reg) per line for the register's bracket scan"""
    rx = re.compile(r'\br%d\b' % reg)
    out = []
    for l in lines:
        m = re.fullmatch(r'(push|pop)\t\{([^}]*)\}', l.body)
        lst = m.group(2) if m and rx.search(m.group(2)) else None
        out.append((m.group(1) if lst else None, bool(rx.search(l.body))))
    return out


def bracket_ok(lines, reg):
    """True when every reg occurrence sits inside a balanced push {..reg..} ..
    pop {..reg..} unit (the law-2 r4 bracket law): naming the reg outside a
    unit, an open push at the window's end or a pop without its push all
    refuse it. This is what variant B asks; variant A asks "named nowhere"."""
    depth = 0
    ok = True
    for op, named in _brk_ops(lines, reg):
        if op == 'push':
            depth += 1
        elif op == 'pop':
            depth -= 1
            if depth < 0:
                ok = False
        elif named and depth == 0:
            ok = False
    return ok and depth == 0


def stray_bracket(lines, reg):
    """True when the function contains a push/pop unit naming reg that fails
    to balance (the shape the hand-authored fixtures pin; the plain corpus's
    syscall brackets all balance)."""
    depth = 0
    for op, _ in _brk_ops(lines, reg):
        if op == 'push':
            depth += 1
        elif op == 'pop':
            depth -= 1
            if depth < 0:
                return True
    return depth != 0


def names_reg(lines, reg):
    rx = re.compile(r'\br%d\b' % reg)
    return any(rx.search(l.body) for l in lines
               if l.kind not in (K_DIR, K_DAT, K_LAB))


# ------------------------------------------------------------------ functions
POOL = [4, 5, 6, 10, 11]
REGNAME = {4: 'r4', 5: 'r5', 6: 'r6', 7: 'r7', 8: 'r8', 9: 'r9',
           10: 'r10', 11: 'r11', 12: 'r12', 13: 'r13', 14: 'r14', 15: 'r15'}


def iscallk(line):
    """cc's iscall (regs.c:990) over the kiln dialect: bl is a call, blx rX is
    a call except blx r8 (the syscall leg, law 3's authority b); bx is barred
    but never emitted - count it as a call if it ever appears."""
    if line.kind != K_BAR:
        return False
    if line.cond == 3:
        return True
    return line.cond == 1 and not line.body.startswith('blx\tr8')


class Fn:
    """one optk window (a function) analyzed under promote's laws"""

    def __init__(self, name, path, lines):
        self.name, self.path, self.lines = name, path, lines
        self.n = len(lines)
        self.labat = {}
        for i, l in enumerate(lines):
            if l.kind == K_LAB and l.lab >= 0:
                self.labat[l.lab] = i
        self.bail = False
        self._cl = {}
        self.r7census = {'plain': 0, 'escape': 0, 'other': 0, 'bail': 0}
        self._classify()

    def _classify(self):
        for i, l in enumerate(self.lines):
            k, off, plain = r7ref(l)
            if k == 2:
                self.bail = True
                self.r7census['bail'] += 1
            elif k == 1:
                if plain:
                    self.r7census['plain'] += 1
                elif off < 0 or off > 4:
                    self.r7census['escape'] += 1
                else:
                    self.r7census['other'] += 1

    # weights: promote()'s pdep + slotw loop, mirrored
    def weights(self):
        pdep = [0] * (self.n + 1)
        for i, l in enumerate(self.lines):
            if l.kind == K_BR and l.lab >= 0:
                k = self.labat.get(l.lab, -1)
                if 0 <= k < i:
                    pdep[k] += 1
                    if i + 1 <= self.n:
                        pdep[i + 1] -= 1
        for i in range(1, self.n):
            pdep[i] += pdep[i - 1]
        slotw = [0] * 512
        firstref = {}                      # slotix -> 'l' or 's' of its first plain ref
        for i, l in enumerate(self.lines):
            k, off, plain = r7ref(l)
            if k == 2:
                return None, None, pdep    # bail: all-or-nothing, as cc's
            if k != 1:
                continue
            n = slotix(off)
            if n < 0 or slotw[n] < 0:
                continue
            if not plain or (off & 3) or off == 0 or off == 4:
                slotw[n] = -1
                continue
            w = 1                      # cc's cap: w *= 8 while d > 0 && w < 100000
            d = pdep[i]
            while d > 0 and w < 100000:
                w *= 8
                d -= 1
            slotw[n] += w
            if n not in firstref:
                firstref[n] = l.body[0]    # 'l' or 's'
        return slotw, firstref, pdep

    def has_calls(self):
        return any(iscallk(l) for l in self.lines)

    def has_unknown(self):
        """cc's calllive pre-check: an opkind==4 form might be a call"""
        return any(l.kind == K_UNK or (l.kind == K_BAR and l.cond == 3)
                   for l in self.lines)

    def nx(self, i):
        i += 1
        return i

    def cl_reach(self, s, e):
        """cl_reach mirrored verbatim (regs.c:996), over the kiln kinds: L_BR
        is a branch, the epilogue pop ends a path like cc's opkind==2; bl/blx
        fall through."""
        if e <= s:
            return True
        i = self.nx(s)
        while i < self.n and i <= e:
            l = self.lines[i]
            if l.kind == K_BR:
                k = self.labat.get(l.lab, -1) if l.lab >= 0 else -1
                if k < 0:
                    return True            # unresolvable target: reaches
                if k <= e and k > i:
                    return True
                if k < i and k <= s:
                    return True
                if l.cond < 0:             # cc falls through an unconditional b
                    i = self.nx(i)
                    continue
            elif l.kind == K_BAR and l.cond == 2:
                return False               # the epilogue pop stops fallthrough
            i = self.nx(i)
        return i > e

    def cl_between_call(self, s, e):
        if not self.cl_reach(s, e):
            return False
        i = s + 1
        while i < self.n and i <= e:
            if iscallk(self.lines[i]):
                return True
            i += 1
        return False

    def calllive(self, slot, slotw, firstref):
        if slot in self._cl:
            return self._cl[slot]
        r = self._calllive(slot, slotw, firstref)
        self._cl[slot] = r
        return r

    def _calllive(self, slot, slotw, firstref):
        if not self.has_calls():
            return True                    # call-free functions exempt wholesale
        if self.has_unknown():
            return True                    # unknown form: all or nothing
        j = 0
        for i, l in enumerate(self.lines):
            k, off, plain = r7ref(l)
            if k == 2:
                return True                # promote bails anyway
            if k != 1 or slotix(off) != slot:
                continue
            if l.body[0] == 's':
                j = i
            elif self.cl_between_call(j, i):
                return True
        return False

    # law 2 pools and the top-5 selection (cc's weight loop, pool-filtered)
    def avail(self, variant):
        a = []
        for r in POOL:
            if names_reg(self.lines, r):
                if variant == 'B' and r == 4 and not stray_bracket(self.lines, 4) \
                        and bracket_ok(self.lines, 4):
                    a.append(r)
            else:
                a.append(r)
        return a

    def select(self, variant, slotw, firstref, pool=None, far=False):
        if self.bail:
            return [], 0, []
        pool = pool if pool is not None else self.avail(variant)
        w = list(slotw)
        l6b = []
        for n in range(512):
            if w[n] > 0 and slotoff(n) < 0 and firstref.get(n) == 'l' \
                    and not far:
                w[n] = 0                   # law 6b: locals, params are initialized
                l6b.append(n)
        sel = []
        npro = 0
        while npro < 5 and npro < len(pool):
            best, bw = -1, 0
            for i in range(512):
                wt = w[i]
                if i >= 258 and wt > 0:
                    wt -= 1                # a parameter costs the prologue load
                if wt > 0 and not self.calllive(i, slotw, firstref):
                    wt = 0                 # dead at every call: no register
                if far and wt > 0 and 0 <= slotoff(i) <= FAR_LAW_MAX \
                        and slotoff(i) % 4 == 0:
                    wt = 0                 # far legs: only slots beyond the
                    # law's reach compete (the plain ones are gate 1's own)
                if wt > bw:
                    bw, best = wt, i
            if best < 0:
                break
            w[best] = -2 - npro
            sel.append((best, pool[npro], bw))
            npro += 1
        return sel, npro, l6b

    # law 6 rewrite prediction on the current text: returns component bytes
    def delta(self, sel, npro):
        sh = 4 * npro
        regs = [REGNAME[r] for _, r, _ in sel]
        selslots = set(n for n, _, _ in sel)
        dels = adds = 0
        n_refs = n_shift = 0
        n_push = n_pop = 0
        entry = 0
        n_entry = 0
        anchor = any(l.kind == K_INS and l.body == 'mov\tr7, sp' for l in self.lines)
        for l in self.lines:
            k, off, plain = r7ref(l)
            old = len(l.raw)
            if k == 1 and slotix(off) in selslots and plain:
                dels += old
                d = l.body[4:6]            # "rX" after "ldr\t"/"str\t"
                if l.body[0] == 'l':
                    new = '\tmov\t%s, %s\n' % (d, REGNAME[dict((n, r) for n, r, _ in sel)[slotix(off)]])
                else:
                    new = '\tmov\t%s, %s\n' % (REGNAME[dict((n, r) for n, r, _ in sel)[slotix(off)]], d)
                adds += len(new)
                n_refs += 1
            elif k == 1 and off > 4:
                n_shift += 1
                # shift the r7, #N literal by sh: rebuild the line around it
                m = re.match(r'(.*r7, #)(-?\d+)(.*)', l.body)
                nb = m.group(1) + str(int(m.group(2)) + sh) + m.group(3)
                adds += len(('\t' if l.raw.startswith('\t') else '') + nb) + 1
                dels += old
            elif l.body == 'push\t{r7, lr}':
                n_push += 1
                nb = 'push\t{%s}\n' % ', '.join(regs + ['r7', 'lr'])
                adds += len('\t' + nb)
                dels += old
            elif l.body == 'pop\t{r7, pc}':
                n_pop += 1
                nb = 'pop\t{%s}\n' % ', '.join(regs + ['r7', 'pc'])
                adds += len('\t' + nb)
                dels += old
        for n, r, _ in sel:
            if n >= 258 and anchor:
                entry += len('\tldr\t%s, [r7, #%d]\n' % (REGNAME[r], slotoff(n) + sh))
                n_entry += 1
        return {'dels': dels, 'adds': adds, 'entry': entry, 'n_entry': n_entry,
                'n_refs': n_refs, 'n_shift': n_shift, 'n_push': n_push,
                'n_pop': n_pop, 'net': adds + entry - dels}


# ------------------------------------------------------------------ corpus
def parse_file(path):
    text = open(path).read()
    lines, nwin = build_lines(text)
    fns = []
    win = {}
    for l in lines:
        if l.win > 0:
            win.setdefault(l.win, []).append(l)
    for w in sorted(win):
        ls = win[w]
        name = ls[0].body[:-1] if ls[0].kind == K_LAB else '?%d' % w
        fns.append((name, Fn(name, path, ls)))
    return path, text, fns


def collect(paths):
    out = []
    for p in paths:
        out.append(parse_file(p))
    return out


# ------------------------------------------------------------------ law 3: clobber table
def syscall_sites(corpus):
    """per emitted blx r8 site: the register set the shape writes outside its
    push {r4} ... pop {r4} bracket (the bracket restores everything it names)."""
    sites = {}
    shapes = {}
    for path, text, fns in corpus:
        for name, fn in fns:
            ls = fn.lines
            for i, l in enumerate(ls):
                if l.body != 'blx\tr8':
                    continue
                a = i
                while a > i - 12 and not ls[a].body == 'mov\tr2, sp':
                    a -= 1
                if not (a > i - 12 and ls[a].body == 'mov\tr2, sp'):
                    a = max(i - 2, 0)
                b = i
                while b < i + 8 and not ls[b].body == 'pop\t{r4}':
                    b += 1
                if not (b < i + 8 and ls[b].body == 'pop\t{r4}'):
                    b = i
                win = ls[a:b + 1]
                w = set()
                for wl in win:
                    if wl.kind in (K_DIR, K_DAT, K_LAB):
                        continue
                    w |= writes(wl.body)
                prot = set()
                for wl in win:
                    m = re.fullmatch(r'(push|pop)\t\{([^}]*)\}', wl.body)
                    if m:
                        prot |= set(regword(t) for t in re.findall(r'r[0-9]|r1[0-5]|lr|pc', m.group(2)))
                # a bracket protects a register only if it both pushes and pops it
                pushed = set()
                popped = set()
                for wl in win:
                    m = re.fullmatch(r'(push|pop)\t\{([^}]*)\}', wl.body)
                    if m:
                        rs = set(regword(t) for t in re.findall(r'r[0-9]|r1[0-5]|lr|pc', m.group(2)))
                        (pushed if m.group(1) == 'push' else popped).update(rs)
                prot = pushed & popped
                clob = frozenset(r for r in w - prot if r < 13)
                sites[clob] = sites.get(clob, 0) + 1
                shapes.setdefault(clob, '%s:%s' % (os.path.basename(path), name))
    return sites, shapes


def own_writes(fn):
    """pool registers fn's body writes outside a balanced bracket of that
    register (r4's syscall brackets are protected; r5/r6 scanner writes are not)"""
    w = set()
    for l in fn.lines:
        if l.kind in (K_DIR, K_DAT, K_LAB):
            continue
        w |= writes(l.body)
    return set(r for r in w if 4 <= r < 12 and not bracket_ok(fn.lines, r))


def callee_closures(corpus):
    """name -> transitive bl closure of written registers over the corpus; an
    app calling a name not defined anywhere in the corpus is flagged (the
    link resolves it - the closure marks it unknown, never assumed clean)."""
    defs = {}
    calls = {}
    for path, text, fns in corpus:
        for name, fn in fns:
            if name == 'main':
                continue
            defs.setdefault(name, []).append(fn)
            calls[name] = [l.body.split('\t', 1)[1].strip()
                           for l in fn.lines if l.body.startswith('bl\t')]
    clos = {}
    unknown = {}
    for name, fns in defs.items():
        s = set()
        for fn in fns:
            s |= own_writes(fn)
        clos[name] = s
        unknown[name] = set(c for c in calls.get(name, []) if c not in defs)
    for _ in range(32):                     # fixpoint over the bl graph
        changed = False
        for name in clos:
            add = set()
            for c in calls.get(name, []):
                if c in clos:
                    add |= clos[c]
            if not add <= clos[name]:
                clos[name] |= add
                changed = True
        if not changed:
            break
    for name in unknown:                    # an unresolved callee: stay flagged
        if unknown[name]:
            clos[name] |= set()
    return clos, calls, unknown, defs


# ------------------------------------------------------------------ fixtures
FIXTURES = {
    'fix_bracket_ok.s': '''\t.syntax unified
\t.thumb
\t.text
\t.global\tbrk
brk:
\tpush\t{r7, lr}
\tmov\tr7, sp
\tsubw\tr0, r7, #4
\tpush\t{r0}
\tmov\tr2, sp
\tpush\t{r4}
\tmov\tr4, sp
\tmov\tr3, sp
\tbic.w\tr3, r3, #7
\tmov\tsp, r3
\tmovs\tr1, #1
\tmovs\tr0, #64
\tblx\tr8
\tmov\tsp, r4
\tpop\t{r4}
\tpop\t{r1}
\tstr\tr0, [r1]
\tmovw\tr0, #1
\tstr\tr0, [r7, #-8]
\tldr\tr0, [r7, #-8]
\tmov\tr1, r0
\tmovw\tr0, #1
\tadds\tr0, r1, r0
\tstr\tr0, [r7, #-8]
\tmov\tsp, r7
\tpop\t{r7, pc}
''',
    'fix_stray_push.s': '''\t.syntax unified
\t.thumb
\t.text
\t.global\tstray
stray:
\tpush\t{r7, lr}
\tmov\tr7, sp
\tpush\t{r4}
\tmovs\tr0, #64
\tblx\tr8
\tmovw\tr0, #1
\tstr\tr0, [r7, #-4]
\tldr\tr0, [r7, #-4]
\tmov\tsp, r7
\tpop\t{r7, pc}
''',
    'fix_stray_pop.s': '''\t.syntax unified
\t.thumb
\t.text
\t.global\tstrayp
strayp:
\tpush\t{r7, lr}
\tmov\tr7, sp
\tpop\t{r4}
\tmovw\tr0, #1
\tstr\tr0, [r7, #-4]
\tldr\tr0, [r7, #-4]
\tmov\tsp, r7
\tpop\t{r7, pc}
''',
}


def fixture_checks():
    """the unbalanced-bracket pins: no .kiln source can emit them, hand-written
    text is the authority that both variants refuse an unbalanced r4 bracket"""
    rows = []
    ok = True
    for fname, text in sorted(FIXTURES.items()):
        _, _, fns = parse_file(_fixture_path(fname))
        name, fn = fns[0]
        a = fn.avail('A')
        b = fn.avail('B')
        slotw, firstref, _ = fn.weights()
        selB = fn.select('B', slotw, firstref)[0] if not fn.bail else []
        selA = fn.select('A', slotw, firstref)[0] if not fn.bail else []
        if fname == 'fix_bracket_ok.s':
            exp = (True, True, bool(selB) and selB[0][1] == 4)   # A refuses, B fires r4
        else:
            exp = (True, False)                                  # both variants refuse
        got = (4 not in a, 4 in b)
        rows.append((fname, ','.join(REGNAME[r] for r in a) or '-',
                     ','.join(REGNAME[r] for r in b) or '-',
                     ','.join('%s->%s' % (slotoff(n), REGNAME[r]) for n, r, _ in selA) or '-',
                     ','.join('%s->%s' % (slotoff(n), REGNAME[r]) for n, r, _ in selB) or '-'))
        if fname == 'fix_bracket_ok.s':
            ok = ok and got == exp[:2] and exp[2]
        else:
            ok = ok and got == exp
    return rows, ok


def _fixture_path(fname):
    p = os.path.join(FP, 'fix', fname)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w').write(FIXTURES[fname])
    return p


# ------------------------------------------------------------------ emit
SHIM = '#!/bin/sh\nif [ -n "$FP22_SAVE" ]; then cp "$3" "$FP22_SAVE" 2>/dev/null || true; fi\nexec %s "$@"\n'


def kiln(args, out, src):
    r = subprocess.run([KILN] + args + ['-o', out, src], capture_output=True,
                       text=True, cwd=ROOT, timeout=120)
    if r.returncode != 0:
        sys.exit('fingerprint_promote: kiln %s failed: %s' % (args, r.stderr.strip() or r.stdout.strip()))


def emit_corpus():
    if not os.path.exists(KILN):
        sys.exit('fingerprint_promote: %s is not built (make)' % KILN)
    for g in ('apps', 'cases', 'kbench', 'lib', 'libplain', 'misc', 'fix'):
        os.makedirs(os.path.join(FP, g), exist_ok=True)
    for src in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
        app = os.path.basename(src)[:-5]
        kiln(['-O', '-S'], os.path.join(FP, 'apps', app + '.s'), os.path.relpath(src, ROOT))
    for src in sorted(glob.glob(os.path.join(OPTCASES, '*.kiln'))):
        c = os.path.basename(src)[:-5]
        kiln(['-O', '-S'], os.path.join(FP, 'cases', c + '.s'), os.path.relpath(src, ROOT))
    for src in sorted(glob.glob(os.path.join(KBENCH, '*.kiln'))):
        c = os.path.basename(src)[:-5]
        kiln(['-O', '-S'], os.path.join(FP, 'kbench', c + '.s'), os.path.relpath(src, ROOT))
    kiln(['-O', '-S'], os.path.join(FP, 'misc', 'sum.s'), 'tests/kiln/sum.kiln')
    # the -c face keeps none of its temporaries: run kiln with T2_TOOLS pointed
    # at a shim `as` that copies the .s on its way past (kiln still builds the
    # .o and cleans up exactly as make does)
    shim = os.path.join(FP, 'shim')
    os.makedirs(shim, exist_ok=True)
    s = os.path.join(shim, 'as')
    open(s, 'w').write(SHIM % os.path.join(ROOT, 'build', 'host', 'as'))
    os.chmod(s, 0o755)
    os.makedirs(os.path.join(FP, 'far'), exist_ok=True)
    for s2 in sorted(glob.glob(os.path.join(FP, 'apps', '*.s'))):
        t = open(s2).read()
        open(os.path.join(FP, 'far', os.path.basename(s2)),
             'w').write(syn_far_frames(t, s2))
    for src in sorted(glob.glob(os.path.join(LIBSRC, '*.kiln'))):
        m = os.path.basename(src)[:-5]
        for flags, group in ((['-c', '-O'], 'lib'), (['-c'], 'libplain')):
            env = dict(os.environ, T2_TOOLS=shim,
                       FP22_SAVE=os.path.join(FP, group, m + '.s'))
            r = subprocess.run([KILN] + flags +
                               ['-o', os.path.join(FP, group, m + '.o'),
                                os.path.relpath(src, ROOT)],
                               capture_output=True, text=True, cwd=ROOT,
                               timeout=120, env=env)
            if r.returncode != 0:
                sys.exit('fingerprint_promote: kiln %s %s failed: %s'
                         % (flags, m, r.stderr.strip() or r.stdout.strip()))
            if not os.path.exists(os.path.join(FP, group, m + '.s')):
                sys.exit('fingerprint_promote: shim did not capture %s (%s): is build/host/as built?'
                         % (m, group))


# ------------------------------------------------------------------ harvest prediction
def harvest_pred(fn, sel):
    """post-promote peep_hsrc/peep_tohi shape hits over the rewritten text
    (fingerprint_opt.py's shape rules): read-movs r0-r3,rP with a next
    instruction, write-movs rP,rD where the previous line wrote rD."""
    hsrc = tohi = 0
    slots = dict((n, r) for n, r, _ in sel)
    for i, l in enumerate(fn.lines):
        k, off, plain = r7ref(l)
        if k != 1 or not plain or slotix(off) not in slots:
            continue
        d = regword(l.body[4:6])
        if l.body[0] == 'l':
            j = i + 1
            while j < fn.n and fn.lines[j].kind == K_LAB:
                j += 1
            if j < fn.n and fn.lines[j].kind == K_INS:
                hsrc += 1
        else:
            j = i - 1
            while j >= 0 and fn.lines[j].kind == K_LAB:
                j -= 1
            if j >= 0 and fn.lines[j].kind == K_INS and d in writes(fn.lines[j].body):
                tohi += 1
    return hsrc, tohi


# ------------------------------------------------------------------ analysis
ZERO = {'dels': 0, 'adds': 0, 'entry': 0, 'n_entry': 0, 'n_refs': 0,
        'n_shift': 0, 'n_push': 0, 'n_pop': 0, 'net': 0}


def analyze_fn(fn, clos, calls, unknown):
    slotw, firstref, pdep = fn.weights()
    rec = {'fn': fn, 'bail': fn.bail}
    if fn.bail:
        rec.update(selA=[], selB=[], selC=[], dA=ZERO, dB=ZERO, dC=ZERO,
                   cand=[], l6b=[], clref=[], availA=[], availB=[], haz=set(),
                   hsrc=0, tohi=0)
        return rec
    rec['cand'] = [n for n in range(512) if slotw[n] > 0]
    rec['l6b'] = [n for n in rec['cand'] if slotoff(n) < 0 and firstref.get(n) == 'l']
    rec['clref'] = [n for n in rec['cand'] if n not in rec['l6b']
                    and not fn.calllive(n, slotw, firstref)]
    rec['availA'] = fn.avail('A')
    rec['availB'] = fn.avail('B')
    rec['selA'], nA, _ = fn.select('A', slotw, firstref)
    rec['selB'], nB, _ = fn.select('B', slotw, firstref)
    rec['dA'] = fn.delta(rec['selA'], nA) if rec['selA'] else dict(ZERO)
    rec['dB'] = fn.delta(rec['selB'], nB) if rec['selB'] else dict(ZERO)
    tg = calls_fn(fn)
    haz = set()
    for t in tg:
        if t in clos:
            haz |= set(r for r in clos[t] if r in POOL)
        else:
            haz |= {5, 6}              # unresolved callee: the scanner scratch, refused
    rec['haz'] = haz
    poolC = [r for r in rec['availB'] if r not in haz]
    rec['selC'], nC, _ = fn.select('B', slotw, firstref, pool=poolC)
    rec['dC'] = fn.delta(rec['selC'], nC) if rec['selC'] else dict(ZERO)
    rec['hsrc'], rec['tohi'] = harvest_pred(fn, rec['selB'])
    return rec


def calls_fn(fn):
    return [l.body.split('\t', 1)[1].strip() for l in fn.lines if l.body.startswith('bl\t')]


def group_of(path):
    rel = os.path.relpath(path, FP)
    return rel.split(os.sep)[0] if os.sep in rel else '.'


def pct(new, old):
    return 100.0 * (old - new) / old if old else 0.0


# ------------------------------------------------------------------ far-local legs
# The worker-initiated stress test asks the allocation question: kiln spills a slice
# beyond the first four parameters onto the stack, and its law has no bound
# on the frame, so any local CAN sit at an offset the C promote law refuses
# (L > 504). Leg (a): value such far slots exactly like cc's promote (law A,
# no r4) and report per-fn and 50%-offender totals. Leg (b): measure the
# allocator's spill pressure from the -O text: spills happen at slot 0 (the
# 5th+ parameter) and at the syscall alignment slot, and frame slots never
# alias across functions, so max over fns of (slot0 weight + syscall-slot
# weight) lower-bounds the number of distinct locals beyond r0-r3.
FAR_LAW_MAX = 504


def syn_far_frames(base_text, path):
    """Synthetic far-frame functions for gate 1 leg (a): every slot reference
    of a copy of the file rewritten to offsets the law refuses today (> 504,
    4-aligned; the generator never emits a misaligned far shape, and
    misaligned far slots die by law 1 anyway). Slot
    identity is preserved (first-come index -> a fixed far offset), so a far
    twin of sum's `digit` loop is exactly what that loop looks like parked
    beyond the law's reach; refs move away from r0 to keep the escape law
    honest (r4 is only touched inside its bracket). Deterministic: a pure
    function of the emitted corpus text."""
    lines, _ = build_lines(base_text)
    slot_far = {}
    out = []
    for l in lines:
        raw = l.raw
        if l.kind == K_INS or l.kind == K_UNK:
            m = re.match(r'^(ldr|str)\t(r[0-3]), \[r7, #(-?\d+)\]$', l.body)
            if m and l.kind != K_LAB:
                ix = slotix(int(m.group(3)))
                if ix >= 0:
                    if ix not in slot_far:
                        slot_far[ix] = 508 + 8 * len(slot_far) + (4 if len(slot_far) % 4 == 3 else 0)
                    d = m.group(2)
                    if d == 'r0':
                        d = 'r3'
                    raw = '\t%s\t%s, [r7, #%d]\n' % (m.group(1), d, slot_far[ix])
        out.append(raw)
    return ''.join(out)


def main():
    argv = sys.argv[1:]
    detail = None
    if '--detail' in argv:
        i = argv.index('--detail')
        detail = argv[i + 1] if i + 1 < len(argv) else 'sum'
        del argv[i:i + 2]
    if '--emit' in argv:
        argv.remove('--emit')
        emit_corpus()
        if not argv:
            argv = [FP]
    targets = argv or [FP]
    paths = []
    for t in targets:
        if os.path.isdir(t):
            paths += [p for p in sorted(glob.glob(os.path.join(t, '**', '*.s'), recursive=True))
                      if os.sep + 'fix' + os.sep not in p and os.sep + 'libplain' + os.sep not in p
                      and os.sep + 'misc' + os.sep not in p and os.sep + 'hand' + os.sep not in p]
            paths += sorted(glob.glob(os.path.join(t, 'libplain', '*.s')))
            paths += sorted(glob.glob(os.path.join(t, 'misc', '*.s')))
        else:
            paths.append(t)
    if not paths:
        sys.exit('fingerprint_promote: no .s files in %s (run with --emit)' % targets)
    corpus = collect(paths)

    rows, fixok = fixture_checks()
    print('kiln promote probe (phase 22 Task 0) - laws mirrored from src/compiler/regs.c')
    print('over optk build_lines windows; regenerate all tables with: %s' % REGEN)
    print()
    print('== fixture pins (law-2 r4 bracket law, hand-authored build/fp22/fix) ==')
    print('%-20s %-20s %-20s %-16s %-16s' % ('fixture', 'avail variant A', 'avail variant B', 'selA (off->reg)', 'selB (off->reg)'))
    for r in rows:
        print('%-20s %-20s %-20s %-16s %-16s' % r)
    print('bracket pins: %s' % ('PASS' if fixok else 'FAIL'))
    if not fixok:
        sys.exit('fingerprint_promote: bracket-law fixture pin FAILED')
    print()

    # law 3: the clobber table (plain corpus only: the far/ twins are synthetic
    # rewrites and never widen the derived callee picture)
    plain_corpus = [c for c in corpus if group_of(c[0]) not in ('far',)]
    sites, shape_src = syscall_sites(plain_corpus)
    print('== clobber table (law 3): emitted blx r8 syscall-leg shapes ==')
    print('%-22s %8s  %s' % ('writes outside bracket', 'sites', 'first seen (file:fn)'))
    for clob, cnt in sorted(sites.items(), key=lambda x: -x[1]):
        print('%-22s %8d  %s' % (','.join('r%d' % r for r in sorted(clob)) or '-', cnt, shape_src[clob]))
    print('authority b: the syscall leg preserves r4-r11 (kernel CTX_FRAME "16 s + 8 r + lr"')
    print('kernel.ino:1076; cc iscall treats blx r8 as NOT a call regs.c:990; cc -O selfhost')
    print('fixed point). Derived shape (tests/kiln/golden-opt/sum.s, all sites):')
    print('  mov r2, sp ; push {r4} ; mov r4, sp ; mov r3, sp ; bic.w r3, r3, #7 ; mov sp, r3 ;')
    print('  movs r1, #n ; movs r0, #num ; blx r8 ; mov sp, r4 ; pop {r4} [; add sp, #4n]')
    print()

    # law 3c: what bl actually clobbers (transitive, corpus-derived)
    clos, calls, unknown, defs = callee_closures(plain_corpus)
    hazfns = {}
    for name, s in sorted(clos.items()):
        p = set(r for r in s if r in POOL)
        if p:
            hazfns[name] = p
    unk = {n: u for n, u in unknown.items() if u}
    print('== bl callee clobbers beyond r0-r3 (law 3c, transitive over the corpus) ==')
    print('AAPCS says bl preserves r4-r11; the corpus says the slice/bounds scanners')
    print('write r5/r6 unpreserved (emit.c:1815+). Pool registers in callee closures:')
    for name, p in sorted(hazfns.items()):
        print('  %-14s %s' % (name, ','.join('r%d' % r for r in sorted(p))))
    if unk:
        print('unresolved bl targets (link-time names outside the corpus): %s'
              % '; '.join('%s -> %s' % (n, ','.join(sorted(u))) for n, u in sorted(unk.items())))
    print()

    # per-function analysis (analysis corpus: apps, cases, kbench, lib; the
    # libplain bytes are a gate-2 baseline, misc/sum.s serves --detail only,
    # far/ twins and hand/ fixtures have their own addendum passes below and
    # never enter the census or the selection tables)
    recs_all = []
    for path, text, fns in corpus:
        for name, fn in fns:
            recs_all.append((path, text, name, fn, analyze_fn(fn, clos, calls, unknown)))
    recs = [r for r in recs_all if group_of(r[0]) in ('apps', 'cases', 'kbench', 'lib')]

    # census
    cen = {'files': len(set(r[0] for r in recs)), 'fns': 0, 'bail': 0, 'plain': 0, 'escape': 0,
           'cand': 0, 'l6b': 0, 'clref': 0, 'no_calls': 0, 'has_bl': 0,
           'sites_r4_unbalanced': 0}
    for path, text, name, fn, rec in recs:
        cen['fns'] += 1
        cen['plain'] += fn.r7census['plain']
        cen['escape'] += fn.r7census['escape']
        if fn.bail:
            cen['bail'] += 1
        else:
            cen['cand'] += len(rec['cand'])
            cen['l6b'] += len(rec['l6b'])
            cen['clref'] += len(rec['clref'])
            cen['no_calls'] += not fn.has_calls()
            cen['has_bl'] += any(not l.body.startswith('blx\tr8') and iscallk(l) for l in fn.lines)
        for i, l in enumerate(fn.lines):
            if l.body == 'blx\tr8' and stray_bracket(fn.lines, 4):
                cen['sites_r4_unbalanced'] += 1
                break
    print('== law census ==')
    print('%-58s %8s' % ('corpus .s files', cen['files']))
    print('%-58s %8d' % ('functions (optk windows)', cen['fns']))
    print('%-58s %8d' % ('functions bailed by an unknown r7 use (law 1)', cen['bail']))
    print('%-58s %8d' % ('plain slot ldr/str r0-r3 lines (promotable form)', cen['plain']))
    print('%-58s %8d' % ('subw/addw r7 address-escape lines (kill their slot)', cen['escape']))
    print('%-58s %8d' % ('law-1 candidate slots (weight > 0, no escape)', cen['cand']))
    print('%-58s %8d' % ('law-6b refusals: local slot first ref is a LOAD', cen['l6b']))
    print('%-58s %8d' % ('calllive refusals (law 4, dead at every bl)', cen['clref']))
    print('%-58s %8d / %d' % ('functions call-free (wholesale exempt) / with a bl',
                              cen['no_calls'], cen['has_bl']))
    print('%-58s %8d' % ('functions with an UNBALANCED r4 bracket at a syscall', cen['sites_r4_unbalanced']))
    print()

    # per-function selection table (functions that select anything, any variant)
    print('== per-function selection (only functions with a selection in A/B/C) ==')
    print('%-16s %-12s %4s %4s %-14s %-14s %-9s %8s' %
          ('file', 'fn', 'cand', 'bl?', 'selA off->reg', 'selB off->reg', 'selC', 'netB'))
    selsum = {'A': 0, 'B': 0, 'C': 0}
    for path, text, name, fn, rec in recs:
        if not (rec['selA'] or rec['selB'] or rec['selC']):
            continue

        def ss(sel):
            return ','.join('%d>%s' % (slotoff(n), REGNAME[r]) for n, r, _ in sel) or '-'
        print('%-16s %-12s %4d %4s %-14s %-14s %-9s %8d' %
              (os.path.basename(path), name[:12], len(rec['cand']),
               'bl' if fn.has_calls() else '-', ss(rec['selA']), ss(rec['selB']),
               ss(rec['selC']), rec['dB']['net']))
        selsum['A'] += len(rec['selA'])
        selsum['B'] += len(rec['selB'])
        selsum['C'] += len(rec['selC'])
    print('registers handed out: A %d, B %d, C(hazard-safe) %d' % (selsum['A'], selsum['B'], selsum['C']))
    print()

    # per-file projection
    print('== per-file projection (bytes; promote on the current -O text) ==')
    print('%-10s %-16s %9s %5s %10s %7s %10s %7s' %
          ('group', 'file', '-O bytes', 'fns', 'netB bytes', 'proj %B', 'netA bytes', '%A'))
    gtot = {}
    for path, text, fns in corpus:
        g = group_of(path)
        if g in ('misc', 'libplain', 'far'):
            continue
        netB = netA = 0
        for name, fn in fns:
            for p2, t2, n2, fn2, rec in recs:
                if p2 == path and fn2 is fn:
                    netB += rec['dB']['net']
                    netA += rec['dA']['net']
        b = len(text)
        gtot.setdefault(g, [0, 0, 0])
        gtot[g][0] += b
        gtot[g][1] += netB
        gtot[g][2] += netA
        print('%-10s %-16s %9d %5d %10d %6.2f%% %10d %6.2f%%' %
              (g, os.path.basename(path)[:-2], b, len(fns), netB,
               pct(b + netB, b), netA, pct(b + netA, b)))
    print()
    app = gtot.get('apps', [0, 0, 0])
    print('== gate 1: app corpus (the 16 -lt2 ports + edit) suite-wide ==')
    print('current -O text %d bytes; projected: A %d (%.2f%% reduction), B %d (%.2f%% reduction)'
          % (app[0], app[0] + app[2], pct(app[0] + app[2], app[0]),
             app[0] + app[1], pct(app[0] + app[1], app[0])))
    g1 = max(pct(app[0] + app[2], app[0]), pct(app[0] + app[1], app[0]))
    print('GATE 1 (>= 3%% suite-wide text reduction): %s (best variant %.2f%%)'
          % ('GO' if g1 >= 3.0 else 'NO-GO', g1))
    print()
    # ---------------------------------------------------------- far-local addendum
    # (worker-initiated stress test of gate 1 - the allocation question; NOT
    # a controller re-spec, the controller issued none. Leg (a): the far
    # twins - every slot of every app/case
    # function parked beyond the law (offset > 504), valued by the same laws.
    # Leg (b): the eight-register pool - the regs stage B can never run out of
    # (the whole callee-saved set, r7 included, plus r14/r15; none is named
    # by kiln text or touched by a callee law;
    # the pool order 5,6,7,8,9,10,15,14 keeps the hand-checked r5 sum case in
    # the law's own output), restricted to far picks with loop-capped weight.)
    frecs = [r for r in recs_all if group_of(r[0]) == 'far']
    per = {}
    allnets = []
    POOL8 = [5, 6, 7, 8, 9, 10, 15, 14]   # the fiction: the whole callee-
    # saved set r5-r10 (r7 the frame pointer INCLUDED) plus r14/r15 (LR and
    # PC), registers no callee law of the dialect names; a deliberately
    # over-generous stage-B pool
    for path, text, name, fn, rec in frecs:
        if fn.bail:
            continue
        slotw, firstref, _ = fn.weights()    # for stage B's wider pool
        sel8, n8, _ = fn.select('A', slotw, firstref, pool=POOL8, far=True)
        d8 = fn.delta(sel8, n8) if sel8 else dict(ZERO)
        h8 = harvest_pred(fn, sel8)
        allnets.append((d8['net'], n8, os.path.basename(path), name))
        k = os.path.basename(path)
        e = per.setdefault(k, [0, 0, 0, 0, 0])
        e[0] += d8['net']
        e[1] += n8
        e[2] += h8[0] + h8[1]
        e[3] += len(rec['cand'])
        e[4] += 1
    eight = sum(n[0] for n in allnets)
    nass = sum(e[1] for e in per.values())
    harv = sum(e[2] for e in per.values())
    tw_slots = sum(e[3] for e in per.values())
    tw_fns = sum(e[4] for e in per.values())
    fnets = sorted(n8 for n8, _, _, _ in allnets)  # one entry per function
    half = len(fnets) // 2
    worst50 = sum(fnets[:half])
    best50 = sum(fnets[half:])
    print('== far-local addendum: far twins (every slot parked at 508+, the')
    print('   shape a deep frame gives a kiln local; pool 5,6,7,8,9,10,15,14) ==')
    print('%-26s %10s %6s %8s %6s' % ('far twin', 'net B', 'ass', 'harvest B', 'slots'))
    for k in sorted(per):
        e = per[k]
        print('%-26s %10d %6d %8d %6d' % (k, e[0], e[1], 12 * e[2], e[3]))
    print('%-26s %10d %6d %8d %6d' % ('SUM', eight, nass, 12 * harv, tw_slots))
    print('avg net per far assignment: %.1f B over %d assignments (%d twin fns)'
          % (float(eight) / nass if nass else 0.0, nass, tw_fns))
    print('the 50%% worst-offender twin functions: %d fns net %+d B; the other'
          % (half, worst50))
    print(' %d fns net %+d B (offenders lose on one axis or another:' % (len(fnets) - half, best50))
    print('   frame-hold shifts, entry loads, or calllive refusal in hot fns)')
    fg = 100.0 * (eight + 12 * harv) / app[0] if app[0] else 0.0
    print('projected suite reduction from far promotion (pool 8, harvest incl.):')
    print('  %.2f%% of the app suite (%d B)' % (fg, app[0]))
    print('FAR GATE (>= 3%% suite-wide): %s  [gate-1 addendum verdict]'
          % ('GO' if fg >= 3.0 else 'NO-GO'))
    print('rate leg: %d locals sit beyond the law in the twins; the real rate'
          % tw_slots)
    print('  in kiln frames is NOT derivable from .s text (the corpus has no')
    print('  frames deep enough: the only >504 offset is the alignment scratch')
    print('  604) - optk frame instrumentation is the open follow-up.')
    print()

    libbytes = {}
    for path, text, fns in corpus:
        if group_of(path) == 'lib':
            libbytes[os.path.basename(path)[:-2]] = text, fns
    plainbytes = {}
    for path, text, fns in corpus:
        if group_of(path) == 'libplain':
            plainbytes[os.path.basename(path)[:-2]] = len(text)
    membdef = {m: set(n for n, _ in fns) for m, (t, fns) in libbytes.items()}
    print('== gate 2: libt2.a members: kiln -c (shipped today) vs -c -O vs -c -O + promote ==')
    print('%-10s %9s %9s %10s %11s %11s' %
          ('member', 'plain -c', '-O bytes', 'proj bytes', '% -O/pl', '% prom/-O'))
    libg2 = [0, 0, 0]
    for m in sorted(libbytes):
        text, fns = libbytes[m]
        net = 0
        for p2, t2, n2, fn2, rec in recs:
            if p2 == os.path.join(FP, 'lib', m + '.s'):
                net += rec['dB']['net']
        o = len(text)
        proj = o + net
        pl = plainbytes.get(m, o)
        libg2[0] += pl
        libg2[1] += o
        libg2[2] += proj
        print('%-10s %9d %9d %10d %10.2f%% %10.2f%%'
              % (m, pl, o, proj, pct(o, pl), pct(proj, o)))
    print('%-10s %9d %9d %10d %10.2f%% %10.2f%%' %
          ('SUITE', libg2[0], libg2[1], libg2[2], pct(libg2[1], libg2[0]), pct(libg2[2], libg2[1])))
    # linked view: apps that bl a member symbol, members -O (no promote anywhere)
    print('linked view (app -O + members as shipped -> app -O + members -O):')
    lk = [0, 0]
    for path, text, fns in corpus:
        if group_of(path) != 'apps':
            continue
        refs = set()
        for name, fn in fns:
            for t in calls_fn(fn):
                for m, names in membdef.items():
                    if t in names:
                        refs.add(m)
        if not refs:
            continue
        now = len(text) + sum(plainbytes.get(m, 0) for m in refs)
        after = len(text) + sum(len(libbytes[m][0]) for m in refs)
        lk[0] += now
        lk[1] += after
        print('  %-14s %8d -> %8d  %6.2f%%  members: %s'
              % (os.path.basename(path)[:-2], now, after, pct(after, now), ','.join(sorted(refs))))
    print('  %-14s %8d -> %8d  %6.2f%% (16 -lt2 apps, linked face)'
          % ('SUITE', lk[0], lk[1], pct(lk[1], lk[0])))
    g2m = pct(libg2[1], libg2[0])
    print('GATE 2 (members suite-wide plain-to--O reduction >= 3%%): %s (%.2f%%);'
          % ('FIRE' if g2m >= 3.0 else 'NOT FIRE', g2m))
    print('        effect on the linked 16-app face: %.2f%%; promote on top of member'
          % pct(lk[1], lk[0]))
    print('        -O alone: %.2f%% (negative = the promote text would GROW)'
          % pct(libg2[2], libg2[1]))
    print()

    # hazards + harvest
    hz = [rec for _, _, _, _, rec in recs if rec['selB'] and rec['haz']
          and any(r in rec['haz'] for _, r, _ in rec['selB'])]
    hazB = sum(1 for rec in hz for _, r, _ in rec['selB'] if r in rec['haz'])
    netC = sum(rec['dC']['net'] for _, _, _, _, rec in recs)
    hsrc = sum(rec['hsrc'] for _, _, _, _, rec in recs)
    tohi = sum(rec['tohi'] for _, _, _, _, rec in recs)
    print('== law-3 hazards and the harvest sweep outlook ==')
    print('%-58s %8d' % ('selected slots landing on a callee-clobbered register', hazB))
    print('%-58s %8d' % ('net bytes if those registers were refused (variant C)', netC))
    print('%-58s %8d' % ('post-promote peep_hsrc shape hits (predicted)', hsrc))
    print('%-58s %8d' % ('post-promote peep_tohi shape hits (predicted)', tohi))
    print()

    if detail:
        print('== detail: functions in files matching "%s" ==' % detail)
        for path, text, name, fn, rec in recs_all:
            if detail not in path:
                continue
            slotw, firstref, pdep = fn.weights()
            print('%s : %s  lines=%d bail=%s' % (os.path.basename(path), name, fn.n, fn.bail))
            if fn.bail:
                continue
            for n in sorted(rec['cand']):
                if slotw[n] < 0:
                    continue
                print('  slot %4d off %5d w=%6d first=%s calllive=%s 6b=%s'
                      % (n, slotoff(n), slotw[n], firstref.get(n, '-'),
                         fn.calllive(n, slotw, firstref), n in rec['l6b']))
            for k, d in (('A', rec['dA']), ('B', rec['dB'])):
                print('  variant %s: refs->mov %d, entry %d, shift %d, push %d, pop %d, '
                      'delB %d addB %d net %d' % (k, d['n_refs'], d['n_entry'],
                      d['n_shift'], d['n_push'], d['n_pop'], d['dels'], d['adds'] + d['entry'], d['net']))
    print()
    print('regenerate every table above with: %s' % REGEN)


if __name__ == '__main__':
    main()
