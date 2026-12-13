#!/usr/bin/env python3
"""Phase 23 Task 0: the GATE 1 population probe for kiln register promotion.

Two columns over the emitted `kiln -O -S` text (pre-split this IS the -Os
face, the ruling on record):

  ELIGIBLE  scalar slots whose only address materialization on the emitted
            text is one of the emitter's own park idioms, reattributed to
            the slot (the future 3a law):
              (i)   subw rA,r7,#N ; ldr/str rV,[rA]
              (ii)  subw rA,r7,#N ; mov rB,rA ; ... ; ldr/str rV,[rB]
                    (no intervening write to A or B)
              (iii) subw rA,r7,#N ; push {rA} ; X ; pop {rB} ;
                    ldr/str rV,[rB]  with X locally safe: every push inside
                    X matched by a pop inside X, no bare [sp or [sp,#N]
                    reference inside X, and no barrier line between the
                    push and the pop.
            A slot with no subw line at all (only plain [r7,#off] accesses)
            is eligible too. Any other address use (a real escape shape)
            marks the slot strict-only. Source-side vetoes (both columns):
            the declaration must be scalar (not `[byte; N]`/`[int; N]`, not
            `buf`, not a ` in region` sret/array binding, not `clone`), and
            the name must never appear as `&name` / `&mut name` (the source
            escape, spelled by parse.c/check.c as the borrow operation and
            the B/S-marked argument).

  STRICT    the phase-22 law as fingerprint_promote.py mirrors it: a slot
            dies on ANY subw/addw rX,r7,#N naming it (law 1); candidates
            are the plain-only slots (weights()'s slotw > 0), the same
            vetoes applied for the on-record strict column.

The law mirror authority is tools/fingerprint_promote.py (the build_lines /
r7ref / weights / bracket / calllive model, imported here, not re-invented).
Weights are law 5 (1 per access x 8 per while-nest level, cap as cc's) with
the parameter penalty -1; selection is cc order, top 5, pool variant B,
law 6b and the calllive mirror refusing as cc's would.

Corpus: the convention fingerprint_promote.py's emit_corpus() uses for the
app population - src/kiln/apps/*.kiln (the 17 port apps) plus the kbench
twins tests/kbench/*.kiln, each emitted `kiln -O -S` into build/probe23/.
(tests/ports/ holds only the C ports' asm/golden trees, no .kiln sources.)

GATE 1: mean eligible slots per app-corpus function >= 1.0 AND eligible
accesses >= 30% of plain-slot accesses corpus-wide, both on the ELIGIBLE
column. The strict column is reported alongside (the ruling's sensitivity
on record), plus a labeled sensitivity variant that reads the park law's
"no barrier line" as "no bl" (letting the syscall leg, which preserves
r4-r11 and is not a call for calllive, stand inside X).

Usage (one command, deterministic):
  python3 tools/probe_promote23.py > /tmp/p23.txt && sort -k1 /tmp/p23.txt | md5sum
"""
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import fingerprint_promote as fp  # noqa: E402  (the law mirror authority)

KILN = fp.KILN
OUT = os.path.join(ROOT, 'build', 'probe23')
APPS = os.path.join(ROOT, 'src', 'kiln', 'apps')
KBENCH = os.path.join(ROOT, 'tests', 'kbench')
PRELUDE = os.path.join(ROOT, 'src', 'kiln', 'prelude.kiln')
FAR_LAW_MAX = fp.FAR_LAW_MAX
MEAN_MIN = 1.0
SHARE_MIN = 30.0

# ------------------------------------------------------------------ emit
def corpus_sources():
    srcs = []
    for path in sorted(glob.glob(os.path.join(APPS, '*.kiln'))):
        srcs.append(('apps', path))
    for path in sorted(glob.glob(os.path.join(KBENCH, '*.kiln'))):
        srcs.append(('kbench', path))
    return srcs


def emit_corpus():
    if not os.path.exists(KILN):
        sys.exit('probe_promote23: %s is not built (make)' % KILN)
    os.makedirs(OUT, exist_ok=True)
    for group, src in corpus_sources():
        out = os.path.join(OUT, group + '.' + os.path.basename(src))
        out = re.sub(r'\.kiln$', '.s', out)
        r = subprocess.run([KILN, '-O', '-S', '-o', out, src],
                           capture_output=True, text=True, cwd=ROOT, timeout=120)
        if r.returncode != 0:
            sys.exit('probe_promote23: kiln -O -S %s failed: %s'
                     % (src, r.stderr.strip() or r.stdout.strip()))


# ------------------------------------------------------------------ source model
def code_text(text):
    """the .kiln source with string literals (and their braces) and #-comments
    removed, so brace/paren matching and name scans see only code"""
    out = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c == '"':
            i += 1
            while i < n and text[i] != '"':
                if text[i] == '\\':
                    i += 1
                i += 1
            i += 1
            out.append(' ')
        elif c == '#':
            while i < n and text[i] != '\n':
                i += 1
        else:
            out.append(c)
            i += 1
    return ''.join(out)


def match_to(text, open_ix, closer):
    """index of the closer matching the opener at open_ix ( () [] {} counted)"""
    pairs = {'(': ')', '[': ']', '{': '}'}
    opens = pairs.keys()
    close_of = {v: k for k, v in pairs.items()}
    stack = []
    i = open_ix
    while i < len(text):
        c = text[i]
        if c in opens:
            stack.append(c)
        elif c in close_of:
            if not stack or close_of[c] != stack[-1]:
                return -1
            stack.pop()
            if not stack:
                return i if c == closer else -1
        i += 1
    return -1


def top_semi(text, start):
    i = start
    depth = 0
    while i < len(text):
        c = text[i]
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif c == ';' and depth == 0:
            return i
        i += 1
    return len(text)


def split_top(text, sep):
    parts = []
    depth = 0
    last = 0
    for i, c in enumerate(text):
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif c == sep and depth == 0:
            parts.append(text[last:i])
            last = i + 1
    parts.append(text[last:])
    return [p for p in parts if p.strip()]


def parse_params(ptext):
    out = []
    for part in split_top(ptext, ','):
        part = part.strip()
        toks = part.split()
        if not toks:
            continue
        name = toks[-1] if toks[-1] != 'int' else (toks[0] if len(toks) > 1 else toks[0])
        if '&' in part:
            out.append((toks[-1], False))          # &name / &mut name / &Type name
        elif toks == ['int', name] or toks == [name] or (len(toks) == 2 and toks[1] == 'int'):
            out.append((name, True))               # n / int n / n int (decorative)
        else:
            out.append((name, False))              # buf / owning / struct-typed
    return out


NONSALAR_INIT = re.compile(r'^(\[|buf\b|clone\b)')


def is_scalar_init(init):
    it = init.strip()
    if NONSALAR_INIT.match(it):
        return False
    if re.search(r'\bin\b', it):                   # ` in region`: the sret/array binding
        return False
    return True


DECL_RE = re.compile(r'\b(let\s+([A-Za-z_]\w*)\s*=|region\s+([A-Za-z_]\w*)\s*\{)')


def parse_locals(body):
    """frame cells in parse order: every let links a cell and so does every
    region (its KMark cell, parse.c:884) - the slot counter counts both"""
    out = []
    for m in DECL_RE.finditer(body):
        if m.group(3):
            out.append((m.group(3), False))         # region name: a KMark cell
            continue
        end = top_semi(body, m.end())
        out.append((m.group(2), is_scalar_init(body[m.end():end])))
    return out


def parse_kiln(path):
    """name -> {'params': [(name, scalar)], 'locals': [(name, scalar)],
    'extra': hidden sret word 0/4, 'esc': set of &-borrowed names}"""
    code = code_text(open(path).read())
    fns = {}
    for m in re.finditer(r'\bfn\s+([A-Za-z_]\w*)\s*\(', code):
        pre = code[max(0, m.start() - 12):m.start()]
        if re.search(r'\bextern\s+$', pre):
            continue
        p_open = m.end() - 1
        p_close = match_to(code, p_open, ')')
        if p_close < 0:
            continue
        rest = code[p_close + 1:]
        rm = re.match(r'\s*(->\s*(&)?\s*([A-Za-z_]\w*))?\s*\{', rest)
        if not rm:
            continue                                # extern/prototypes have no body
        b_open = p_close + 1 + rm.end() - 1
        b_end = match_to(code, b_open, '}')
        if b_end < 0:
            continue
        body = code[b_open + 1:b_end]
        ret = rm.group(3) or 'int'
        extra = 0
        if rm.group(2):                             # -> &buf / -> &Point: RETBorrow
            extra = 0
        elif ret not in ('int', 'byte'):            # -> buf (RETBuf) or -> Point
            extra = 4
        esc = set(x for x in re.findall(r'(?<!&)&(?!&)\s*(?:mut\s+)?([A-Za-z_]\w*)', body)
                  if x != 'mut')                          # && is not a borrow
        fns[m.group(1)] = {'params': parse_params(code[p_open + 1:p_close]),
                           'locals': parse_locals(body),
                           'extra': extra, 'esc': esc}
    return fns


def slot_layout(fn):
    """offset -> (name, scalar) exactly as emit.c var_addr places them: local k
    at r7 - 4*(k+1); param p at r7 + 8 + extra + 4*(nparams-1-p)"""
    lay = {}
    for k, (name, scalar) in enumerate(fn['locals']):
        lay[-4 * (k + 1)] = (name, scalar and name not in fn['esc'])
    n = len(fn['params'])
    for p, (name, scalar) in enumerate(fn['params']):
        lay[8 + fn['extra'] + 4 * (n - 1 - p)] = (name, scalar and name not in fn['esc'])
    return lay


# ------------------------------------------------------------------ text-side classifier
REGTOK = re.compile(r'\b(r(?:[0-9]|1[0-5]))\b')
CALLSAVED = {0, 1, 2, 3, 12}
# (ii) handoff: `mov` only, the Task 4 controller ruling (c). The ruling asks
# for `movs` ONLY if the emitter can hand an address off that way; it cannot:
# emit.c spells movs with immediates only (movs rX, #N: the syscall number and
# the bool materialization, emit.c:254/1433/1835), and the emitted corpus
# (build/probe23, 22 files) carries zero `movs rX, rY` lines. optk's reattr
# handoff matcher (movreg) recognizes `mov` too, so probe and fold law agree.
# mov-only on purpose (phase 23 Task 4 ruling (c)): the emitter spells every
# movs with an immediate (syscall legs and true/false at emit.c:254, 1433 and
# 1835) and never `movs rD, rS`, so a flag-setting reg-reg move cannot reach
# this law; widening to movs would only invite false plain-matches.
P_RE = re.compile(r'^mov\t(r(?:[0-9]|1[0-5])), (r(?:[0-9]|1[0-5]))$')
# mnemonics that read EVERY register operand (nothing is a pure first-operand
# write): the dst-vs-read split of controller ruling (a) is by operand
# position, and these have no destination operand at all
ALLREAD_MN = {'str', 'strb', 'strh', 'cmp', 'cmn', 'tst', 'push'}


def reads_set(body):
    """The registers this line READS, split by operand position (ruling (a)):
    every register token but the first is a read; the first operand counts as
    read too when the mnemonic writes no destination (ALLREAD_MN). A pop list
    writes; an ite names none. `ldr rA, [rA, #4]` and `mvn rA, rA` read A even
    though they also write it, which the old mnemonic-set dst test missed."""
    m = re.match(r'([^\t ]*)[\t ]*([^\n]*)', body)
    mn = m.group(1)
    if mn.startswith('it') or mn == 'pop' or mn in ('bl', 'bx'):
        return set()
    toks = [fp.regword(t) for t in REGTOK.findall(body)]
    if not toks:
        return set()
    rd = set(t for t in toks[1:])
    if mn in ALLREAD_MN:
        rd |= set(toks)          # every operand, the first included
    return rd
LS_RE = re.compile(r'^(ldr|str)\t(r(?:[0-9]|1[0-5])), \[(r(?:[0-9]|1[0-5]))\]$')
PUSH1_RE = re.compile(r'^push\t\{(r(?:[0-9]|1[0-5]))\}$')
POP_RE = re.compile(r'^(push|pop)\t\{([^}]*)\}$')
ADDSP_RE = re.compile(r'^(add|sub)\tsp, #(\d+)$')


def regs_in(body):
    return set(fp.regword(t) for t in REGTOK.findall(body))


def dest_reg(body):
    m = re.match(r'[a-z0-9.]+\t(r(?:[0-9]|1[0-5]))', body)
    return fp.regword(m.group(1)) if m else -1


def mnem(body):
    return re.match(r'([^\t ]*)', body).group(1)


class Slot:
    __slots__ = ('plain', 'idiom', 'mis', 'name', 'scalar', 'mapped', 'far')

    def __init__(self):
        self.plain = []          # (line, 'l'/'s')
        self.idiom = []          # (line, 'l'/'s')
        self.mis = False
        self.name = '?'
        self.scalar = False
        self.mapped = False
        self.far = False


class Info:
    """one materialized address (one subw), shared by its handoffs and its
    pop-restored alias; its accesses fold into the slot at the end of the
    scan, an empty acc means the address was materialized and abandoned"""
    __slots__ = ('ix', 'acc')

    def __init__(self, ix):
        self.ix, self.acc = ix, []


SUBW_RE = re.compile(r'^(subw|addw)\t(r(?:[0-9]|1[0-5])), r7, #(-?\d+)$')
POP1_RE = re.compile(r'^pop\t\{(r(?:[0-9]|1[0-5]))\}$')


def classify(tfn, layout, barrier_loose=False):
    """one emitted window under the 3a eligibility law; returns the slot map
    plus counts. barrier_loose reads the park law's "no barrier" as "no bl"
    (the syscall-leg sensitivity variant; there a caller-pop add sp,#N also
    counts as a pop). Every subw whose address dies unused, every base
    register that leaves the idioms, and every unsafe or unclosed park marks
    its slot misuse (the slot stays counted, but strict-only)."""
    lines = tfn.lines
    slots = {}
    bases = {}                   # reg -> Info
    infos = []                   # every materialized address
    parked = {}                  # pop-line index -> (Info, popped reg)
    stats = {'plain_all': 0, 'inv': 0, 'far': 0, 'park_fail': 0,
             'unknown_fn': layout is None}

    def slot(ix):
        s = slots.get(ix)
        if s is None:
            s = slots[ix] = Slot()
            off = fp.slotoff(ix)
            if layout is not None and off in layout:
                s.name, s.scalar = layout[off]
                s.mapped = True
            if abs(off) > FAR_LAW_MAX:
                s.far = True
                stats['far'] += 1
        return s

    def drop(reg):
        bases.pop(reg, None)

    def close_park(j):
        """the push {rA} at line j: find its matching pop and check X; the
        popped single register inherits the parked address. Returns the pop
        index or -1 (unsafe: X unbalanced, a [sp reference, or a barrier)."""
        depth = 1
        k = j + 1
        while k < len(lines) and depth > 0:
            body = lines[k].body
            m = POP_RE.match(body)
            if m:
                depth += 1 if m.group(1) == 'push' else -1
                if depth < 0 or (depth == 0 and m.group(1) != 'pop'):
                    return -1
            elif barrier_loose:
                m = ADDSP_RE.match(body)
                if m and m.group(1) == 'add':
                    if int(m.group(2)) % 4:
                        return -1
                    depth -= int(m.group(2)) // 4
                    if depth < 0:
                        return -1
            if depth > 0:
                l = lines[k]
                if l.kind == fp.K_BAR:
                    if not barrier_loose or not l.body.startswith('blx\tr8'):
                        return -1
                if '[sp' in l.body:
                    return -1
            k += 1
        if depth != 0 or k > len(lines):
            return -1
        m = POP1_RE.match(lines[k - 1].body)
        if not m or fp.regword(m.group(1)) == 7:
            return -1                               # the frame pointer is never a base
        return k - 1

    for i, l in enumerate(lines):
        k, off, plain = fp.r7ref(l)
        if k == 2:
            return slots, stats, True               # the function bails, as cc's
        if k == 1:
            ix = fp.slotix(off)
            if ix < 0:
                stats['inv'] += 1
                continue
            s = slot(ix)
            if plain:
                stats['plain_all'] += 1
                if off == 0 or off == 4 or (off & 3):
                    stats['inv'] += 1
                else:
                    s.plain.append((i, l.body[0]))
                continue
            if off == 0 or off == 4 or (off & 3):
                stats['inv'] += 1
                continue
            m = SUBW_RE.match(l.body)
            if m:
                drop(fp.regword(m.group(2)))        # the destination reg is reborn
                info = Info(ix)
                infos.append(info)
                bases[fp.regword(m.group(2))] = info
                continue
            s.mis = True                            # an r7 use the law cannot place
            continue

        if l.kind in (fp.K_DIR, fp.K_DAT, fp.K_LAB):
            continue
        body = l.body
        was_parked = i in parked

        m = P_RE.match(body)                        # (ii) mov handoff
        if m and fp.regword(m.group(2)) in bases:
            info = bases[fp.regword(m.group(2))]
            drop(fp.regword(m.group(1)))
            bases[fp.regword(m.group(1))] = info
            continue

        m = LS_RE.match(body)                       # (i)/(ii)/(iii) parked access
        if m and fp.regword(m.group(3)) in bases:
            info = bases[fp.regword(m.group(3))]
            info.acc.append((i, 'l' if m.group(1) == 'ldr' else 's'))
            drop(fp.regword(m.group(2)))            # the value register is reborn
            continue

        m = PUSH1_RE.match(body)                    # (iii) park the address reg
        if m and fp.regword(m.group(1)) in bases:
            info = bases.pop(fp.regword(m.group(1)))
            p = close_park(i)
            if p < 0:
                stats['park_fail'] += 1
                info.acc = []                       # the address escaped the idiom
            else:
                parked[p] = (info, fp.regword(POP1_RE.match(lines[p].body).group(1)))
            continue

        if fp.iscallk(l):                           # calls drop the AAPCS scratch
            for r in [r for r in bases if r in CALLSAVED]:
                drop(r)
            continue

        # Controller ruling (a) (phase 23 Task 4): a base the line only
        # OVERWRITES dies silently (drop, no mark - an abandoned address is
        # counted by the empty-acc sweep below); a base the line READS (any
        # non-first operand position, or a read-all mnemonic, or a dst that
        # also reads itself: `ldr rA, [rA, #4]`, `mvn rA, rA`) drove a chain
        # the fold law must refuse - reattr answers POISON there, so promote
        # sees a residual anchor and refuses the slot. Mark the slot strict-
        # only (mis), do not merely drop it.
        W = fp.writes(body)
        Rd = reads_set(body)
        for r in list(bases):
            if r in Rd:
                slot(bases[r].ix).mis = True        # the address was read
                drop(r)                             # outside the foldable ones
            elif r in W:
                drop(r)                             # overwritten, never read
        if was_parked:
            info, reg = parked.pop(i)
            bases[reg] = info
    for info in infos:
        s = slot(info.ix)
        s.idiom += info.acc
        if not info.acc:
            s.mis = True                            # materialized, never accessed
    return slots, stats, False


# ------------------------------------------------------------------ law 5 / selection
def access_weights(fn, refs):
    """law 5 over an explicit access list: weight 1 per access, x8 per while
    nest level (cc's cap), summed per slot"""
    _, _, pdep = fn.weights()
    w = [0] * 512
    for ix, (i, d) in refs:
        wt = 1
        d2 = pdep[i]
        while d2 > 0 and wt < 100000:
            wt *= 8
            d2 -= 1
        w[ix] += wt
    return w


def first_dir(refs):
    return refs[0][1] if refs else None


def calllive_slots(fn, refs):
    if not fn.has_calls():
        return True
    if fn.has_unknown():
        return True
    j = 0
    for i, d in refs:
        if d == 's':
            j = i
        elif fn.cl_between_call(j, i):
            return True
    return False


def select_slots(fn, pool, cands, refs_by_slot):
    """cc order, top 5, weight order with the -1 parameter penalty, law 6b
    and the calllive mirror refusing; refs_by_slot: ix -> ordered [(i,'l'/'s')]"""
    w = access_weights(fn, [(ix, a) for ix in cands for a in refs_by_slot[ix]])
    live = {}
    for ix in cands:
        first = first_dir(refs_by_slot[ix])
        if first == 'l' and fp.slotoff(ix) < 0:
            live[ix] = False                        # law 6b
        else:
            live[ix] = calllive_slots(fn, refs_by_slot[ix])
    sel = []
    npro = 0
    cand = sorted(cands)
    while npro < 5 and npro < len(pool):
        best, bw = -1, 0
        for ix in cand:
            wt = w[ix]
            if ix >= 258:
                wt -= 1
            if wt > 0 and not live[ix]:
                wt = 0
            if wt > bw:
                bw, best = wt, ix
        if best < 0:
            break
        cand.remove(best)
        sel.append(best)
        npro += 1
    return sel


# ------------------------------------------------------------------ per-function analysis
def analyze(tfn, layout, barrier_loose):
    slots, stats, bail = classify(tfn, layout, barrier_loose)
    if bail:
        return {'slots': {}, 'valid': {}, 'strict': [], 'eligible': [], 'sel': [],
                'bail': True, 'stats': stats, 'refs': {}}
    valid = {}
    for ix, s in slots.items():
        if s.far:
            continue
        if not s.plain and not s.idiom:
            if not s.mis:
                continue                            # named without any access yet
        valid[ix] = s
    strict = [ix for ix, s in valid.items()
              if s.scalar and not s.idiom and not s.mis]
    eligible = [ix for ix, s in valid.items()
                if s.scalar and not s.mis]
    refs_by_slot = {ix: sorted(s.plain + s.idiom) for ix, s in valid.items()}
    pool = tfn.avail('B') if not bail else []
    sel = select_slots(tfn, pool, [ix for ix in eligible if refs_by_slot[ix]],
                       refs_by_slot) if not bail else []
    return {'slots': slots, 'valid': valid, 'strict': strict, 'eligible': eligible,
            'sel': sel, 'bail': bail, 'stats': stats,
            'refs': refs_by_slot}


# ------------------------------------------------------------------ report
def fmt_row(group, fname, fnname, a, a2):
    slots = a['valid']
    scalars = sum(1 for s in slots.values() if s.scalar)
    s_slots = len(a['strict'])
    e_slots = len(a['eligible'])
    e2_slots = len(a2['eligible'])
    pacc = sum(len(s.plain) for s in slots.values())
    eacc = sum(len(a['refs'][ix]) for ix in a['eligible'])
    e2acc = sum(len(a2['refs'][ix]) for ix in a2['eligible'])
    iacc = sum(len(slots[ix].idiom) for ix in a['eligible'])
    sacc = sum(len(slots[ix].plain) for ix in a['strict'])
    flags = ''
    if a['bail']:
        flags += 'b'
    if a['stats']['unknown_fn']:
        flags += 'u'
    if any(not s.mapped for s in slots.values()):
        flags += 'm'
    if a['stats']['far']:
        flags += 'F'
    if a['stats']['park_fail']:
        flags += 'p%d' % a['stats']['park_fail']
    return '%-6s %-14s %-16s sc=%-3d sl=%-3d el=%-3d el*=%-3d pacc=%-4d eacc=%-4d ' \
           'eacc*=%-4d iacc=%-4d sacc=%-4d sel=%-2d unm=%-2d %s' % (
               group, fname, fnname, scalars, s_slots, e_slots, e2_slots,
               pacc, eacc, e2acc, iacc, sacc, len(a['sel']),
               sum(1 for s in slots.values() if not s.mapped), flags)


def main():
    emit_corpus()
    prelude = parse_kiln(PRELUDE)
    rows = []
    slotlist = []
    tot = dict(nfn=0, sc=0, sl=0, el=0, el2=0, pacc=0, eacc=0, eacc2=0, iacc=0,
               sacc=0, sel=0, bail=0, far=0, unm=0, park_fail=0, pall=0, inv=0)
    group_tot = {}
    for group, src in corpus_sources():
        sfile = os.path.join(OUT, '%s.%s.s' % (group, os.path.basename(src)[:-5]))
        _, _, fns = fp.parse_file(sfile)
        fmap = dict(parse_kiln(src))
        for k in prelude:
            fmap.setdefault(k, prelude[k])
        fname = os.path.basename(src)[:-5]
        for name, tfn in fns:
            lay_fn = fmap.get(name)
            layout = slot_layout(lay_fn) if lay_fn else None
            a = analyze(tfn, layout, False)
            a2 = analyze(tfn, layout, True)
            rows.append(fmt_row(group, fname, name, a, a2))
            for ix, s in sorted(a['valid'].items(), key=lambda kv: fp.slotoff(kv[0])):
                if s.far:
                    cls = 'far'
                elif not s.mapped:
                    cls = 'unmapped'
                elif not s.scalar:
                    cls = 'nonscalar'
                elif ix in a['strict']:
                    cls = 'strict'                  # plain-only: eligible too
                elif ix in a['eligible']:
                    cls = 'elig'
                else:
                    cls = 'esc'
                slotlist.append('%s/%s.kiln %-16s off=%-5d %-12s %s'
                                % (group, fname, name, fp.slotoff(ix), s.name, cls))
            tot['nfn'] += 1
            tot['sc'] += sum(1 for s in a['valid'].values() if s.scalar)
            tot['sl'] += len(a['strict'])
            tot['el'] += len(a['eligible'])
            tot['el2'] += len(a2['eligible'])
            tot['pacc'] += sum(len(s.plain) for s in a['valid'].values())
            tot['eacc'] += sum(len(a['refs'][ix]) for ix in a['eligible'])
            tot['eacc2'] += sum(len(a2['refs'][ix]) for ix in a2['eligible'])
            tot['iacc'] += sum(len(a['valid'][ix].idiom) for ix in a['eligible'])
            tot['sacc'] += sum(len(a['valid'][ix].plain) for ix in a['strict'])
            tot['sel'] += len(a['sel'])
            tot['bail'] += 1 if a['bail'] else 0
            tot['far'] += a['stats']['far']
            tot['unm'] += sum(1 for s in a['valid'].values() if not s.mapped)
            tot['park_fail'] += a['stats']['park_fail']
            tot['pall'] += a['stats']['plain_all']
            tot['inv'] += a['stats']['inv']
            g = group_tot.setdefault(group, dict(n=0, sc=0, sl=0, el=0, pacc=0, eacc=0))
            g['n'] += 1
            g['sc'] += sum(1 for s in a['valid'].values() if s.scalar)
            g['sl'] += len(a['strict'])
            g['el'] += len(a['eligible'])
            g['pacc'] += sum(len(s.plain) for s in a['valid'].values())
            g['eacc'] += sum(len(a['refs'][ix]) for ix in a['eligible'])

    n = tot['nfn']
    mean_s = tot['sl'] / n
    mean_e = tot['el'] / n
    mean_e2 = tot['el2'] / n
    share_s = 100.0 * tot['sacc'] / tot['pacc'] if tot['pacc'] else 0.0
    share_e = 100.0 * tot['eacc'] / tot['pacc'] if tot['pacc'] else 0.0
    share_e2 = 100.0 * tot['eacc2'] / tot['pacc'] if tot['pacc'] else 0.0
    gate = mean_e >= MEAN_MIN and share_e >= SHARE_MIN

    print('kiln phase 23 task 0 - GATE 1 population probe')
    print('regenerate: python3 tools/probe_promote23.py')
    print('corpus: kiln -O -S over src/kiln/apps/*.kiln (17) + tests/kbench/*.kiln (5)'
          ' (fingerprint_promote.py\'s apps+kbench convention; tests/ports has no .kiln)')
    print('columns: sc scalar slots (frame cells whose source declaration is scalar')
    print('  and unescaped) sl phase-22-strict slots')
    print('  el ELIGIBLE slots (3a park reattribution, literal no-barrier park law)')
    print('  el* sensitivity: park may cross the blx r8 syscall leg')
    print('  pacc plain [r7,#off] accesses  eacc accesses on eligible slots')
    print('  iacc of them via park idioms  sacc accesses on strict slots')
    print('  sel top-5 loop-weighted selection (laws 5,6b,4, cc order, pool B)')
    print('  flags: b bail, u unknown fn, m unmapped slot, F far-slot, pN refused parks')
    print('')
    for r in rows:
        print(r)
    print('')
    for g in sorted(group_tot):
        t = group_tot[g]
        print('group %-6s fns=%-4d sc=%-4d sl=%-4d el=%-4d pacc=%-5d eacc=%-5d '
              'mean %.3f slots/fn, %.1f%% of plain accesses'
              % (g, t['n'], t['sc'], t['sl'], t['el'], t['pacc'], t['eacc'],
                 t['el'] / t['n'], 100.0 * t['eacc'] / t['pacc'] if t['pacc'] else 0))
    print('fns=%d bail=%d scalar_slots=%d strict=%d eligible=%d eligible*=%d '
          'pacc=%d eacc=%d eacc*=%d iacc=%d sacc=%d sel=%d unmapped=%d far=%d '
          'parks_refused=%d plain_all=%d inv=%d'
          % (n, tot['bail'], tot['sc'], tot['sl'], tot['el'], tot['el2'], tot['pacc'],
             tot['eacc'], tot['eacc2'], tot['iacc'], tot['sacc'], tot['sel'],
             tot['unm'], tot['far'], tot['park_fail'], tot['pall'], tot['inv']))
    print('STRICT   column: mean %.3f slots/fn, %.1f%% of plain accesses' % (mean_s, share_s))
    print('ELIGIBLE column: mean %.3f slots/fn, %.1f%% of plain accesses' % (mean_e, share_e))
    print('SENSITIVITY (park across syscall leg): mean %.3f slots/fn, %.1f%%' % (mean_e2, share_e2))
    print('GATE 1: mean %.3f >= %.1f AND share %.1f%% >= %.0f%% -> %s'
          % (mean_e, MEAN_MIN, share_e, SHARE_MIN, 'PASS' if gate else 'FAIL'))
    print('')
    print('SLOTLIST per-function slot list (later cross-check input)')
    for line in slotlist:
        print(line)


if __name__ == '__main__':
    main()
