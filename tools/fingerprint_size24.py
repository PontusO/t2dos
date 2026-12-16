#!/usr/bin/env python3
"""Phase-24 size probe over the kiln `-Os` corpus (columns shipped so far: the
licm mirror, column 1, the trap-branch census, column 2, and the chores
census, column 3).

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

Column 1 - licm mirror (spec 2026-12-15-kiln-phase24-size-probe-design.md):
  a law-for-law text mirror of cc's src/compiler/licm.c over the -Os text: the
  c..b region law (licm.c:158-170, c walks back over branches landing on the
  head), pass 1's skip-whole-loop refusals plus the outl[] entry-reachability
  fixpoint that fails closed on unresolvable labels (licm.c:171-255), pass 2's
  wmask/cstack walk with the licm_mnem set copied verbatim and the r9-token
  requirement of licm_rtext (licm.c:256-318), and the move: one line per round
  bottommost-first, copy inserted above the head, body rewritten in place with
  rB (same length), never moved twice (licm_loops + licm_to, licm.c:325-381).
  Deliberate exclusion: the livo guards at licm.c:319-324 and 342-344 are
  NOT mirrored (confirmed independently in review): as committed they reject
  the marks pass 2 itself placed, so committed cc licm hoists nothing, and
  column 1 prices that dormant law rather than cc's present behavior.
  static = the hoist law's bytes ONLY (+copy above the head, licm.c:376-378
  keeps the body line). reachable = static + the FOLDSET folds printed verbatim
  beside it. Sign law: every byte projection is delta = final - initial:
  POSITIVE is growth, NEGATIVE is shrink. The r4-r6 callee-saved and r7
  frame-base variants are FICTION columns, never in the non-fiction sums.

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

Column 2 - trap-branch census (spec 2026-12-15-kiln-phase24-size-probe-design.md):
  the bounds/fit/OOM trap idiom as -Os leaves it: a cmp/subs check line plus
  its conditional b<cc>.w to a TRAP label, where a trap label is one defined
  after the window's epilogue pop (emit.c:2712-2800; the trio emit.c writes
  is folded to this shape by peep_br, co-aligned so it fires on -Os). Sites
  are classified text-side only into const_idx / loop_bounded / fresh_len /
  other (the laws spelled out at the column-2 block), each printed with its
  needs-emitter-channel tag from the fixed NEEDS_CHANNEL table (all classes
  yes except const_idx). The census prints counts only - no byte projections;
  one avg check+branch encoding size, measured from the text, rides along as
  the constant the verdict (Task 4) cites.

Usage (every table prints the command that regenerates it):
  python3 tools/fingerprint_size24.py --emit         emit the corpus to build/fp24
  python3 tools/fingerprint_size24.py --fixtures     run tests/probes/sz24 pins
  python3 tools/fingerprint_size24.py --column N     one column over the corpus
  python3 tools/fingerprint_size24.py                full run (all shipped columns)
"""
import glob
import hashlib
import os
import re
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
REGEN1 = ('python3 tools/fingerprint_size24.py --emit && '
          'python3 tools/fingerprint_size24.py --column 1')
REGEN2 = ('python3 tools/fingerprint_size24.py --emit && '
          'python3 tools/fingerprint_size24.py --column 2')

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


# ------------------------------------------------------------------ column 1
# the licm mirror. cc's src/compiler/licm.c is the law; nothing is imported,
# this is a text re-implementation pinned by tests/probes/sz24/licmhoist and
# licmrefuse. licm_mnem copied verbatim from licm.c:14-20 (mnis() there matches
# the line's mnemonic against exactly this list; movw.16 is a dead spelling cc
# never emits - kiln neither - kept because the law lists it):
LICM_MNEM = frozenset('''mov movw movt movw.16 add adds add.w addw sub subs subw
    mul muls lsls lsrs'''.split())

# FOLDSET: the folds the `reachable` projection assumes licensed onto -Os,
# printed verbatim wherever reachable prints (the projection never blends them
# into static). Each entry is traceable to the optk rule it names.
FOLDSET = (
    'FOLDSET (folds reachable assumes licensed onto -Os, one entry per line):\n'
    '  hsrc(15) peep_hsrc, optk.c:1088: after a licm hoist the readers of the\n'
    '    hoisted pool base fold to the direct LD/ST r?, [r9, #N] form (the\n'
    '    harvest arm, speed-set today; the rewrite shape is tor9\'s rendering,\n'
    '    optk.c:956)\n'
    '  tohi(16) peep_tohi, optk.c:1114: the hoisted base write folds into its\n'
    '    consumers the same way (harvest arm, speed-set today)\n'
    '  dce(9) peep_dce grammar, optk.c:990-995: a materialization whose readers\n'
    '    have all folded is dead and dies, body line and hoisted copy; the\n'
    '    strict grammar is mov-only, the projection extends it to the hoisted\n'
    '    addw/mov line')

# byte widths (phase-22 encoding law), per the spellings the corpus text uses:
# ADDW/MOVW/MOVT take only the 32-bit encoding: `addw	r1, r9, #4` and
# `movw	r0, #1` stand in every app (build/fp24/apps/edit.s) -> ENC_WIDE = 4.
# A base+imm access is 2 B whenever the 16-bit T1 form encodes it and 4 B
# otherwise, same spelling either way: `ldr	r0, [r9, #0]` is 2 B while
# `ldr	r0, [r9, #1044]` (both build/fp24/apps/edit.s) needs the 32-bit form.
# The T1 windows: words 0..124 step 4, bytes 0..31. licm_mnem register/immediate
# spellings kiln emits are 16-bit: `adds	r0, r9, r1` is 2 B.
ENC_WIDE = 4
ENC_NARROW = 2

_MAT_RE = re.compile(r'^\t(addw|mov)\tr(\d), r(\d), #(\d+)\n$')
_MAT_RE2 = re.compile(r'^\tmov\tr(\d), r(\d)\n$')
_RD_RE = re.compile(r'^\t(ldr|ldrb|str|strb)\t(r\d+), \[r(\d+)(, #(-?\d+))?\]\n$')


def _toks(text):
    """identifier tokens of a line, idstart/idchar law (optk licm_rtext's scan:
    a token starts at a letter or _, continues over letters, digits and _)."""
    out = []
    i = 0
    while i < len(text):
        c = text[i]
        if c.isalpha() and c.isascii() or c == '_':
            j = i
            while j < len(text) and (text[j].isalnum() and text[j].isascii()
                                     or text[j] == '_'):
                j += 1
            out.append(text[i:j])
            i = j
        else:
            i += 1
    return out


def _reads_tok(text, tok):
    """does the line read a register token spelled exactly tok (licm pass 2's
    token walk, licm.c:297-307: t2 - w == 2 && w[0] == 'r' && w[1] == '9')."""
    return tok in _toks(text)


def _mat_shape(text, base):
    """(rd, off) when the candidate is a pool-base materialization the fold set
    can act on: `addw rD, rBase, #N`, or `mov rD, rBase` (offset 0); None for
    any other licm candidate (those get no fold: reachable keeps their static
    bytes)."""
    m = _MAT_RE.match(text)
    if m:
        if int(m.group(3)) != base:
            return None
        return int(m.group(2)), int(m.group(4))
    m = _MAT_RE2.match(text)
    if m and int(m.group(2)) == base:
        return int(m.group(1)), 0
    return None


def _access_bytes(mn, off):
    """bytes of `mn rX, [rB, #off]`: the 16-bit T1 LDR/STR immediate form when
    it encodes (words 0..124 step 4, bytes 0..31), else the 32-bit form."""
    if mn in ('ldr', 'str'):
        return ENC_NARROW if 0 <= off <= 124 and off % 4 == 0 else ENC_WIDE
    return ENC_NARROW if 0 <= off <= 31 else ENC_WIDE      # ldrb/strb


def _fold_ok(mn, off):
    """can the reader fold to [base, #off] at all: tor9's own range law
    (optk.c:974-975): words 0..4092 step 4, bytes 0..255."""
    if off < 0:
        return False
    if mn in ('ldr', 'str'):
        return off <= 4092 and off % 4 == 0
    return off <= 255


def _licm_line_bytes(text):
    """bytes of a licm candidate line as spelled: the wide-only mnemonics
    (addw/movw/movt) and any .w spelling are 4 B, the 16-bit spellings
    (adds/mov/add/...) kiln emits for the licm_mnem classes are 2 B."""
    t = text[1:]
    mn = re.split(r'[\t ]', t, 1)[0]
    if mn in ('addw', 'subw', 'movw', 'movt', 'movw.16') or mn.endswith('.w'):
        return ENC_WIDE
    return ENC_NARROW


def _labat(L, tid):
    """the index of the label line carrying tid in this window's line list,
    or None (cc labat(): a label no line carries points nowhere)."""
    for j, l in enumerate(L):
        if l['kind'] == LAB and l['target'] == tid:
            return j
    return None


def _win_slices(lines):
    """per function window: (win, its line list, first index in `lines`).
    cc runs licm per function (stmt.c:390 flushes per function); the trailing
    .data lines share the last window's id but not its line array, so the
    slice stops at the first directive line."""
    out = []
    for w in range(1, n_fns(lines) + 1):
        start = None
        end = len(lines)
        for i, l in enumerate(lines):
            if l['win'] == w:
                if start is None:
                    start = i
            elif start is not None:
                end = i
                break
        if start is None:
            continue
        L = lines[start:end]
        for i, l in enumerate(L):
            if l['kind'] == DIR:
                L = L[:i]
                break
        out.append((w, L, start))
    return out


def licm_regions(lines):
    """the c..b regions cc's licm law recognizes (licm.c:158-170): a back
    branch to a label at or before it makes a loop; c walks back over the
    branches landing on the head's label, b is the last branch that reaches
    the head again. Returned as (c, b) indices into `lines`, head order."""
    regions = []
    for w, L, off in _win_slices(lines):
        heads = set()
        for i, l in enumerate(L):
            if l['kind'] == BR and l['target'] is not None:
                k = _labat(L, l['target'])
                if k is not None and k < i:
                    heads.add(k)
        for hl in sorted(heads):
            c = hl
            while c > 0:
                p = L[c - 1]
                if p['kind'] != BR or p['target'] is None \
                        or _labat(L, p['target']) != hl:
                    break
                c -= 1
            b = -1
            for i, l in enumerate(L):
                if i > hl and l['kind'] == BR and l['target'] is not None \
                        and _labat(L, l['target']) == hl:
                    b = i
            if b > hl:
                regions.append((off + c, off + b))
    return regions


def _licm_round(L, hl, base, dest_max, calls_refuse):
    """one licm() call (licm.c:155-382) over the window's working line list L;
    moves at most the bottommost marked candidate, licm_loops style (the next
    round resces and skips it by its rB mark). base: the data-base token's
    register (9 for the law, 7 for the fiction); dest_max: 3 for the safe r0-r3
    contract, 12 for the licm gate alone; calls_refuse: cc's move rule that a
    body call kills an r0-r3 destination (licm.c:337) - waived for the r4-r6
    fiction, which hoists into callee-saved space. Answers the moved line's
    dict when something moved, else None."""
    if L[hl]['kind'] != LAB:
        return None
    btok = 'r%d' % base
    c = hl                                     # region law, licm.c:158-163
    while c > 0:
        p = L[c - 1]
        if p['kind'] != BR or p['target'] is None \
                or _labat(L, p['target']) != hl:
            break
        c -= 1
    b = -1                                     # the last branch back, :164-169
    for i, l in enumerate(L):
        if i > hl and l['kind'] == BR and l['target'] is not None \
                and _labat(L, l['target']) == hl:
            b = i
    if b < 0 or b <= hl:
        return None
    dmask = 0                                  # pass 1, licm.c:171-207
    calls = False
    outl = []
    m = L[hl]['target']                        # the head's own label: a body
    if m is not None:                          # branch to it enters below the
        outl.append(m)                         # hoisted line
    i = c
    while i < b:
        l = L[i]
        k = l['kind']
        if k == INS:
            mn, kind, rd, mask = opinfo(l['text'])
            if kind == 1:
                calls = True
            elif kind != 0:
                return None                    # an it block: skip the loop
            if mn == 'pop':                    # a pop writes its list (dmask
                for t in _toks(l['text']):     # feeds nothing else here, like
                    r = _regword(t)            # cc's unread dmask: kept for
                    if r is not None:          # fidelity
                        dmask |= 1 << r
            if l['text'][1:2] == 'v':
                return None                    # float code stays put
            if rd >= 0:
                dmask |= 1 << rd
        elif k != LAB and k != BR:
            # a call is a line with opkind 1 there, not a skip; every other
            # non-line kind (an epilogue pop, a bx, an unknown line, a
            # directive) is cc's opkind != 0: the loop is skipped whole
            if k == BAR and l['cond'] == 1:
                calls = True                   # bl/blx: r0-r3, r12 die
            else:
                return None
        i += 1
    i = hl                                     # outl seeds, licm.c:216-226
    while i <= b:
        l = L[i]
        if l['kind'] == BR and l['target'] is not None:
            t = _labat(L, l['target'])
            if t is None or t < c or t > b:    # a target outside the loop:
                if len(outl) < 64:             # where an entry would be
                    outl.append(l['target'])
        i += 1
    while True:                                # the entry fixpoint, :227-255
        changed = False
        r = 0
        while r < len(outl):
            m = outl[r]
            r += 1
            t = _labat(L, m)
            if t is None:
                return None                    # no line carries the label:
                                               # fail closed
            i = c
            while i < b:                       # fall-through into m from an
                k = i + 1                      # INS line in c..b is an entry
                if L[i]['kind'] == INS and t == k:
                    return None
                i = k
            n = -1
            i = c
            while i < len(L):                  # what branches to m: at or
                l = L[i]                       # after the head it enters
                if l['kind'] == BR and l['target'] is not None \
                        and _labat(L, l['target']) == m:   # below the head
                    if i > hl:
                        return None
                    if n < 0:
                        n = i
                i += 1
            if n >= 0:
                if len(outl) < 64:
                    outl.append(L[n]['target'])
                changed = True
        if not changed:
            break
    wmask = 1 << base                          # pass 2, licm.c:256-318
    moved = 0
    cstack = 0
    marks = []
    i = c
    while i < b:
        l = L[i]
        if l['kind'] == BAR and l['cond'] == 1:
            calls = True                       # licm.c:268 again in pass 2
            i += 1
            continue
        if l['kind'] == INS:
            mn, kind, rd, mask = opinfo(l['text'])
            if kind == 1:
                calls = True
            if mn == 'push':                   # a push reads its source here
                cstack |= mask                 # and hands it to the pop
            if mn == 'pop':
                for t in _toks(l['text']):
                    r = _regword(t)
                    if r is not None and (cstack >> r) & 1:
                        cstack &= ~(1 << r)
            if l['moved']:                     # licm.c:291-296: a line whose
                i += 1                         # text carries the mark stands
                continue                       # for the base: never move twice
            if not _reads_tok(l['text'], btok):
                i += 1                         # no base read: leave it
                continue
            if mn in LICM_MNEM and 0 <= rd <= 12 \
                    and not (cstack & ((1 << rd) | mask)):
                mm = mask
                n = 0
                while n < 16:                  # every source fixed at the head
                    if (mm & (1 << n)) and not (wmask & (1 << n)):
                        break
                    n += 1
                if n == 16 and rd <= dest_max:
                    marks.append(i)
                    moved += 1
                wmask |= 1 << rd               # both arms mark the dest fixed
        i += 1
    if not moved:
        return None
    j = marks[-1]                              # the bottommost candidate,
                                               # licm.c:325-329
    if calls_refuse and calls and L[j]['rd'] <= 3:
        return None                            # bl clobbers r0-r3 and r12,
                                               # licm.c:337
    jtext = L[j]['text']
    h = {'win': L[j]['win'], 'line': L[j], 'rd': L[j]['rd'], 'text': jtext,
         'shape': _mat_shape(jtext, base)}
    body = L[j]
    body['text'] = re.sub(r'\br%d\b' % base, 'rB', jtext)
    body['moved'] = True                       # the licm_to body copy, same
    copy = {'kind': INS, 'text': jtext, 'target': None, 'cond': None,
            'win': L[j]['win'], 'moved': False, 'rd': L[j]['rd']}
    L.insert(hl, copy)                         # licm_to at the head: the mark
    return h                                   # reads the base again


def _fold_delta(h, L, base):
    """the FOLDSET's byte delta for one hoist h whose line sits in the final
    working list L; base is the data base (9 or 7)."""
    if h['shape'] is None:
        return None                            # no fold model for this line
    rd, off = h['shape']
    pos = None
    for i, l in enumerate(L):
        if l is h['line']:
            pos = i
            break
    if pos is None:
        return None
    readers = []
    for l in L[pos + 1:]:                      # reads live until the next
        if l is h['line']:                     # write of rd
            continue
        mn, kind, rd2, mask = opinfo(l['text'])
        if kind != 0:
            return None                        # a call/barrier past the base:
        if mask & (1 << rd):                   # every reader must be foldable
            m = _RD_RE.match(l['text'])
            if not m or int(m.group(3)) != rd:
                return None
            rmn, x, M = m.group(1), int(m.group(2)[1:]), \
                int(m.group(5)) if m.group(5) else 0
            if x == rd and rmn in ('str', 'strb'):
                return None                    # str r0, [r0] stores the
                                               # address itself (tor9 law,
            if not _fold_ok(rmn, off + M):     # optk.c:973; ldr r1, [r1] is
                return None                    # a fold and tor9 allows it)
            readers.append((rmn, M))
        if rd2 == rd:
            break                              # the value dies at the redef
    if not readers:
        return None                            # licm alone gained nothing
    delta = 0
    for rmn, M in readers:
        delta += _access_bytes(rmn, off + M) - _access_bytes(rmn, M)
    # dce(9): the materialization dies - the rB body line and the hoisted copy
    # are both deleted: -2 line widths on top of the reader rewrites (static
    # already carries the copy's +width, so reachable lands at
    # +copy +readers -body -copy = readers - one width).
    return delta - 2 * _licm_line_bytes(h['text'])


def col1(text_or_lines):
    """column 1: licm's law over the -Os text. static = the hoist law only,
    reachable = static + FOLDSET, both as deltas (POSITIVE = growth). The
    FICTION columns run the same scan widened: fic_r4r6 hoists into callee-
    saved space (licm's dest gate r0-r12, the call-clobber refusal waived) and
    fic_r7 reads the frame base r7 instead of r9; each pays 4 B per function
    that newly needs a pushed register (one that pushes no r4-r6 / no r7)."""
    lines = text_or_lines if isinstance(text_or_lines, list) \
        else load_lines(text_or_lines)
    res = {'static': 0, 'reachable': 0, 'fic_r4r6': 0, 'fic_r7': 0,
           'hoists': 0, 'hoists_fic_r4r6': 0, 'hoists_fic_r7': 0,
           'foldset': FOLDSET}
    for name, kw in (('safe', dict(base=9, dest_max=3, calls_refuse=True)),
                     ('fic_r4r6', dict(base=9, dest_max=12,
                                       calls_refuse=False)),
                     ('fic_r7', dict(base=7, dest_max=3, calls_refuse=True))):
        static, hs = _col1_run(lines, **kw)
        if name == 'safe':
            res['static'] = static
            res['reachable'] = static + _col1_folds(lines, hs, 9)
            res['hoists'] = len(hs)
        else:
            folds = _col1_folds(lines, hs, kw['base'])
            pro = _prologue_term(lines, hs, kw['base'])
            res[name] = static + folds + pro
            res['hoists_' + name] = len(hs)
    return res


def _prologue_term(lines, hs, base):
    """the fiction's prologue-growth term: 4 B per function that hoists and
    pushes no register of the callee-saved set it would need (r4-r6 for a
    r9-base column, r7 for the frame-base one). A fiction term, always
    positive in the number: a function that must newly push a register is
    4 B of GROWTH (delta = final - initial, the sign law)."""
    if not hs:
        return 0
    need = (4, 5, 6) if base == 9 else (7,)
    pushed = {}
    for l in lines:
        if l['kind'] == INS and l['text'].startswith('\tpush\t{'):
            for t in _toks(l['text']):
                r = _regword(t)
                if r is not None:
                    pushed.setdefault(l['win'], set()).add(r)
    grows = set()
    for h in hs:
        have = pushed.get(h['win'], set())
        if not any(n in have for n in need):
            grows.add(h['win'])
    return ENC_WIDE * len(grows)


def _col1_run(lines, base, dest_max, calls_refuse):
    """licm_loops over every window: rounds until nothing moves; answers
    (static bytes, hoists). The simulation keeps its own line list per window
    so insertions shift region/label lines exactly as licm.c's array does."""
    static = 0
    hs = []
    for w, L0, off in _win_slices(lines):
        L = [dict(l) for l in L0]              # fresh per scan: the rewrites
        for l in L:                            # below must not leak into the
            l['moved'] = False                 # fiction columns' runs
            mn, kind, rd, mask = opinfo(l['text']) if l['kind'] == INS \
                else (None, None, -1, None)
            l['rd'] = rd
        rounds = 0
        moved = True
        while moved and rounds < 512:          # licm_loops' round cap
            moved = False
            rounds += 1
            i = 0
            while i < len(L):
                l = L[i]
                if l['kind'] == BR and l['target'] is not None:
                    k = _labat(L, l['target'])
                    if k is not None and k < i:
                        h = _licm_round(L, k, base, dest_max, calls_refuse)
                        if h is not None:
                            h['final'] = L
                            hs.append(h)
                            static += _licm_line_bytes(h['text'])
                            moved = True
                            break
                i += 1
    return static, hs


def _col1_folds(lines, hs, base):
    """the fold deltas of every hoist on its window's final working list."""
    tot = 0
    for h in hs:
        d = _fold_delta(h, h['final'], base)
        if d:
            tot += d
    return tot


# ------------------------------------------------------------------ column 2
# the trap-branch census (spec 2026-12-15-kiln-phase24-size-probe-design.md
# Goal 1): count the bounds/fit/OOM trap idiom in the -Os text and classify
# its provability text-side ONLY. Ground truth is emit.c's trap emission:
# emit_bounds (:2455) `cmp r0, r1` + `blo.w ok` + `b.w kL<trap>`; the Buf-len
# arms (:1032, :1576, :1592) `ldr r2, [r1]` + `cmp r0, r2` + the same trio;
# the syscall-fit arms (:2390-2409) read the count from the just-pushed stack
# slot (`ldr r0, [sp, #N]`) against a literal (`imm2(1, lim)`) or the live
# Buf len; the pool bump/fit tests (:303-316, :560-573) ride `subs`/`cmp`.
# emit_bounds' trio lands as `cmp r0, r1` + `blo.w kLok` + `b.w kLtrap` +
# `kLok:`; peep_br (rule id 1, co-aligned so it fires on -Os, optk.c:872)
# folds that trio to `cmp r0, r1` + `b<inverted>.w kLtrap` + the orphan ok
# label (kiln keeps every label, optk.c:852). So the -Os text idiom is: the
# check line (cmp/subs) + a CONDITIONAL b<cc>.w to the trap label, the old
# ok label on the line below. The trap label's text fingerprint: kiln emits
# the bounds/fit/dyn/OOM tails after the window epilogue (emit.c:2712-2800),
# so a label DEFINED AFTER the window's last `pop {r7, pc}` is exactly a trap
# tail label (a label no line defines cannot be branched to; user code never
# gets a tail). A site is thus a conditional BR whose target is a trap-tail
# label, with a cmp/subs INS line directly before it - at this head all 497
# corpus tail-branches carry that cmp/subs. An UNCONDITIONAL b.w into a tail
# (11 corpus sites, all the argv-copy fit throw after `mov r2, r5`,
# emit.c:1928) is a raise with no check to prove: not a site.
#
# The four classes (spec text-side list + other), each printed with its
# needs-emitter-channel tag from the fixed NEEDS_CHANNEL table below:
#   const_idx    A `cmp` whose every operand is a literal materialization
#                reachable straight-line from the check (mov/movs/movw, or a
#                movw+movt pair; a cmp-immediate counts as a literal): both
#                numbers stand in the text, so the future rule can decide
#                there - the only class NOT needing the channel.
#   loop_bounded A `cmp` whose site stands inside a licm_regions region
#                (the Task 2 law - the spec's one authoritative region law;
#                measured at this head the simple head..last-back-edge law
#                adds ZERO extra trap sites over it, 218 = 218, so the
#                census rides licm_regions as-is). The index side is a
#                COUNTER: a register the region writes only by constant-step
#                bumps (and no call inside clobbers it), or a frame-slot
#                counter - the operand's reaching def is `ldr rX, [r7, #-N]`
#                and every region write of [r7, #-N] is kiln's canonical
#                constant-step bump lowering (kiln has no register
#                allocation: its loop counters live in local slots, and the
#                pure-register form reads ZERO sites on this corpus - the
#                slot form is the brief's allowed text-side recognition,
#                documented here). The bound side: a cmp-immediate, or a
#                literal the straight-line walk from the check reaches (over
#                INS lines only, crossing only the region head's label).
#                Entry value, trip count and pointer aliasing are the proof
#                the future rule owes the emitter: needs the channel.
#   fresh_len    A `cmp` with an operand defined by `ldr rX, [sp, #N]` whose
#                stack slot the walk proves was written by a just-prior
#                `push {list}` (depth model: [sp, #4j] is list[j] counted
#                back over the pushes since any depth-changing line), or by
#                `ldr rX, [rB, #off]` whose latest same-(rB,off) write is a
#                `str rV, [rB, #off]`. The walks are straight-line (a LAB/BR/
#                BAR stops them; so does a write of the base reg or any
#                pop/push on the [rB, #off] leg) - slot ALIASING through
#                another base is exactly the proof the emitter owns: needs
#                the channel.
#   other        every remaining site (pool-cursor `subs` checks, Buf-len
#                checks whose len-read found no fresh write, ...).
CHECK_MN = ('cmp', 'subs')
EPI_POP = '\tpop\t{r7, pc}\n'

# fixed table (the plan's interface): the classes whose future rule needs
# the @prom-style emitter channel before it can act (spec Goal 1b: column 2
# PRICES a future emitter phase, it is not implementable as an optk rule on
# this phase). Only const_idx is decidable from the text alone.
NEEDS_CHANNEL = {'const_idx': 'no', 'loop_bounded': 'yes',
                 'fresh_len': 'yes', 'other': 'yes'}

_C2_CMP_RE = re.compile(r'^\tcmp\tr(\d{1,2}), r(\d{1,2})\n$')
_C2_CMPIM_RE = re.compile(r'^\tcmp\tr(\d{1,2}), #(\d+)\n$')
_C2_MOV_RE = re.compile(r'^\tmov[s]?\tr(\d{1,2}), #(-?\d+)\n$')
_C2_MOVW_RE = re.compile(r'^\tmovw\tr(\d{1,2}), #(-?\d+)\n$')
_C2_MOVT_RE = re.compile(r'^\tmovt\tr(\d{1,2}), #(-?\d+)\n$')
_C2_BUMP_RE = re.compile(r'^\t(?:add|adds|add\.w|sub|subs|subw)\t'
                         r'r(\d{1,2})(?:, r(\d{1,2}))?, #(-?\d+)\n$')
_C2_LDRSP_RE = re.compile(r'^\tldr\tr(\d{1,2}), \[sp(?:, #(\d+))?\]\n$')
_C2_LDREB_RE = re.compile(r'^\tldr\tr(\d{1,2}), \[r(\d{1,2})(?:, #(-?\d+))?\]\n$')
_C2_STREB_RE = re.compile(r'^\tstr\tr(\d{1,2}), \[r(\d{1,2})(?:, #(-?\d+))?\]\n$')
_C2_PUSH_RE = re.compile(r'^\tpush\t\{([^}]*)\}\n$')
_C2_ADD3_RE = re.compile(r'^\t(?:adds|add|add\.w|subs|sub|sub\.w|subw)\t'
                         r'r(\d{1,2}), r(\d{1,2}), r(\d{1,2})\n$')


def _c2_trap_labs(lines):
    """per window: the label ids defined after the window's last epilogue
    pop - the bounds/fit/dyn/OOM tails (emit.c:2712-2800), the text
    fingerprint of a trap label."""
    epi = {}
    for i, l in enumerate(lines):
        if l['win'] and l['text'] == EPI_POP:
            epi[l['win']] = i
    labs = {}
    for i, l in enumerate(lines):
        if l['win'] and l['kind'] == LAB and l['win'] in epi \
                and i > epi[l['win']]:
            labs.setdefault(l['win'], set()).add(l['target'])
    return labs


def _c2_sites(lines):
    """the trap sites: (check-line, branch-line) index pairs - a conditional
    BR into a tail label with a cmp/subs INS directly before it, same window
    (a branch cannot cross windows, and neither does its check)."""
    labs = _c2_trap_labs(lines)
    out = []
    for i, l in enumerate(lines):
        if l['kind'] != BR or l['cond'] is None or l['cond'] < 0 \
                or l['target'] is None:
            continue
        if l['target'] not in labs.get(l['win'], ()):
            continue
        p = lines[i - 1] if i else None
        if p is not None and p['kind'] == INS and p['win'] == l['win'] \
                and opinfo(p['text'])[0] in CHECK_MN:
            out.append((i - 1, i))
    return out


def _c2_writes(text, reg):
    """does this INS line write rX? opinfo's dest plus the pop list (opinfo
    zeroes pop's mask, so the list is parsed here)."""
    mn, kind, rd, _ = opinfo(text)
    if rd == reg:
        return True
    if mn == 'pop':
        return ('r%d' % reg) in _toks(text)
    return False


def _c2_imm_val(lines, j):
    """the literal value defined at line j (mov/movs/movw immediate, or a
    movw+movt pair - pair start reported as the movw's value), None for any
    other write shape."""
    if not (0 <= j < len(lines)) or lines[j]['kind'] != INS:
        return None
    t = lines[j]['text']
    m = _C2_MOVT_RE.match(t)
    if m and j > 0:
        p = _C2_MOVW_RE.match(lines[j - 1]['text'])
        if p and p.group(1) == m.group(1) and lines[j - 1]['win'] == lines[j]['win']:
            return (int(m.group(2)) << 16) + int(p.group(2))
        return None
    m = _C2_MOV_RE.match(t) or _C2_MOVW_RE.match(t)
    return int(m.group(2)) if m else None


def _c2_back_def(lines, i, reg, cross=None):
    """the line index of rX's latest write before line i, walking straight
    back in the window: any LAB/BR/BAR/UNK line stops the walk (fail closed),
    except the single LAB line index `cross` (the licm region head a loop
    counter's init stands above). None if no def is reached."""
    w = lines[i]['win']
    j = i - 1
    while j >= 0 and lines[j]['win'] == w:
        k = lines[j]['kind']
        if k == LAB:
            if j == cross:
                j -= 1
                continue
            return None
        if k != INS:
            return None
        if _c2_writes(lines[j]['text'], reg):
            return j
        j -= 1
    return None


def _c2_bump(text, reg):
    """a constant-step counter bump of rX: add(s)/add.w/sub(s)/subw rX[, rX],
    #N (the 3-operand form must keep its destination)."""
    m = _C2_BUMP_RE.match(text)
    return bool(m) and int(m.group(1)) == reg \
        and (m.group(2) is None or int(m.group(2)) == reg)


def _c2_slot_write(lines, j):
    """the reg whose value the `ldr` at line j reads, if the walk proves the
    slot's latest write: a `push {list}` for a [sp, #N] slot (depth model:
    [sp, #4d] is list[d] of the d-th-from-last push, any pop/push-depth or
    sp write, str to [sp], LAB/BR/BAR stopping it), or a `str rV, [rB, #off]`
    matching a [rB, #off] slot (any pop/push, a base-reg write or a LAB/BR/
    BAR stopping it; a str to ANOTHER slot spells no aliasing proof - the
    channel owns that). The pushed/stored reg itself, or None."""
    t = lines[j]['text']
    w = lines[j]['win']
    m = _C2_LDRSP_RE.match(t)
    if m:
        depth = int(m.group(2) or 0) // 4
        if int(m.group(2) or 0) % 4:
            return None
        p = j - 1
        while p >= 0 and lines[p]['win'] == w:
            l = lines[p]
            if l['kind'] != INS:
                return None
            pt = l['text']
            pm = _C2_PUSH_RE.match(pt)
            if pm:
                lst = [x.strip() for x in pm.group(1).split(',')]
                if depth < len(lst):
                    return _regword(lst[depth])
                depth -= len(lst)
                p -= 1
                continue
            if pt.startswith('\tpop') or pt.startswith('\tstr'):
                return None
            if opinfo(pt)[2] == 13:            # any write of sp shifts slots
                return None
            p -= 1
        return None
    m = _C2_LDREB_RE.match(t)
    if m:
        base, off = int(m.group(2)), int(m.group(3) or 0)
        p = j - 1
        while p >= 0 and lines[p]['win'] == w:
            l = lines[p]
            if l['kind'] != INS:
                return None
            pt = l['text']
            sm = _C2_STREB_RE.match(pt)
            if sm and int(sm.group(2)) == base \
                    and int(sm.group(3) or 0) == off:
                return int(sm.group(1))
            if pt.startswith('\tpush') or pt.startswith('\tpop'):
                return None
            if _c2_writes(pt, base):           # the base moved: stale slot id
                return None
            p -= 1
        return None
    return None


def _c2_slot_bump(lines, p):
    """lines[p] stores kiln's canonical constant-step bump into its frame
    slot [r7, #off]: `ldr rX, [r7, #off] / [mov rY, rX /] mov[w] rZ, #k /
    adds rD, rY|rX, rZ / str rD, [r7, #off]` (kiln has no register
    allocation, so its loop counters live in local slots; this is the
    emit_expr lowering as it stands in the -Os text). The four lines above
    the store must be INS lines of the same window."""
    sm = _C2_STREB_RE.match(lines[p]['text'])
    if not sm or int(sm.group(2)) != 7 or p < 3:
        return False
    off, d = int(sm.group(3) or 0), int(sm.group(1))
    w = lines[max(0, p - 4):p]
    if any(l['kind'] != INS or l['win'] != lines[p]['win'] for l in w):
        return False
    m = _C2_ADD3_RE.match(lines[p - 1]['text'])
    if not m or int(m.group(1)) != d or int(m.group(2)) == int(m.group(3)):
        return False
    x, y = int(m.group(2)), int(m.group(3))
    imm_hit = slot_hit = False
    for l in w:
        lm = _C2_MOV_RE.match(l['text']) or _C2_MOVW_RE.match(l['text'])
        if lm and int(lm.group(1)) in (x, y):
            imm_hit = True
        lm = _C2_LDREB_RE.match(l['text'])
        if lm and int(lm.group(2)) == 7 and int(lm.group(3) or 0) == off:
            src = int(lm.group(1))
            if src in (x, y):
                slot_hit = True
            else:                        # the canonical `mov rY, rX` copy
                for l2 in w:
                    mm = re.match(r'^\tmov\tr(\d{1,2}), r(\d{1,2})\n$',
                                  l2['text'])
                    if mm and int(mm.group(2)) == src \
                            and int(mm.group(1)) in (x, y):
                        slot_hit = True
    return imm_hit and slot_hit


def _c2_loop_ok(lines, ci, cnt, bnd, region):
    """the loop_bounded law for one operand pair (bnd None = cmp-immediate):
    the site is inside `region` and the index side is a counter - a register
    the region writes only by constant-step bumps and no call clobbers, or a
    frame-slot counter the region writes only by canonical bumps (index
    operand's reaching def the matching [r7, #off] load, at least one bump
    per region). The bound side: a cmp-immediate, or a literal the
    straight-line walk from the check reaches across the region head (a LAB
    stops it, so no branch can jump into the def..check span). The counter's
    entry value, the trip count and aliasing writes through pointers are
    exactly the proof the future rule owes the emitter channel - the class
    tag is yes - so the census does not chase the init above the head."""
    c, b = region
    dj = _c2_back_def(lines, ci, cnt)
    slot = None
    if dj is not None:
        m = _C2_LDREB_RE.match(lines[dj]['text'])
        if m and int(m.group(2)) == 7:
            slot = int(m.group(3) or 0)
    p = c
    bumps = 0
    while p <= b:
        l = lines[p]
        if l['kind'] == BAR and slot is None:
            return False                 # a call clobbers a register counter
        if l['kind'] == INS:
            if slot is None:
                if _c2_writes(l['text'], cnt):
                    if _c2_bump(l['text'], cnt):
                        bumps += 1
                    elif _c2_imm_val(lines, p) is None:
                        return False     # not a counter write
            else:
                sm = _C2_STREB_RE.match(l['text'])
                if sm and int(sm.group(2)) == 7 \
                        and int(sm.group(3) or 0) == slot:
                    if not _c2_slot_bump(lines, p):
                        return False     # a non-bump write of the counter
                    bumps += 1
        p += 1
    if bumps == 0:
        return False                     # nothing counts: no counter here
    if bnd is not None:
        db = _c2_back_def(lines, ci, bnd, cross=c)
        if db is None or _c2_imm_val(lines, db) is None:
            return False                 # the bound is not a literal
    return True


def _c2_class(lines, ci, bi, regions):
    t = lines[ci]['text']
    m = _C2_CMP_RE.match(t)
    m2 = _C2_CMPIM_RE.match(t)
    if not (m or m2):
        return 'other'                         # subs checks (pool cursor) and
                                               # any other shape: census-only
    if m:
        a, b = int(m.group(1)), int(m.group(2))
        ops = [a, b]
    else:
        a = int(m2.group(1))
        ops = [a]
    # const_idx: every operand a straight-line literal
    full = True
    for op in ops:
        dj = _c2_back_def(lines, ci, op)
        if dj is None or _c2_imm_val(lines, dj) is None:
            full = False
            break
    if full:
        return 'const_idx'
    # loop_bounded: one operand the counter, the other (or the immediate) the
    # literal bound, inside a licm region
    regs = [r for r in regions if r[0] <= ci and bi <= r[1]]
    pairs = [(a, int(m.group(2))) for _ in [0]] if m else [(a, None)]
    if m:
        pairs.append((int(m.group(2)), a))
    for cnt, bnd in pairs:
        if cnt == bnd:
            continue
        if any(_c2_loop_ok(lines, ci, cnt, bnd, rg) for rg in regs):
            return 'loop_bounded'
    # fresh_len: an operand read from a slot whose latest write the walk sees
    for op in ops:
        dj = _c2_back_def(lines, ci, op)
        if dj is None:
            continue
        v = _c2_slot_write(lines, dj)
        if v is not None:
            return 'fresh_len'
    return 'other'


def _c2_idiom_bytes(lines, ci):
    """the measured encoding size of one trap idiom: the check line plus its
    conditional branch. kiln emits branches only in .w spellings (BRCOND's
    keys, the 32-bit B/B<cc>) -> 4 B. The cmp/subs land in the 16-bit T1 form
    only as 2-operand lo8 register compares (or a cmp-immediate with imm
    0..255 and an lo8 base); every 3-operand subs and every high-register
    form is the 4 B T2 encoding."""
    t = lines[ci]['text'][1:].rstrip('\n')
    mn, ops = (t.split('\t', 1) + [''])[:2]
    parts = [p.strip() for p in ops.split(',')] if ops else []
    def lo8(s):
        return s[0] == 'r' and s[1:2].isdigit() and len(s) == 2
    n = 4                                      # the branch
    if len(parts) == 2 and mn == 'cmp' and lo8(parts[0]) \
            and (lo8(parts[1]) or (parts[1].startswith('#')
                                   and parts[1][1:].isdigit()
                                   and int(parts[1][1:]) <= 255)):
        n += 2
    elif len(parts) == 2 and mn == 'subs' and lo8(parts[0]) and lo8(parts[1]):
        n += 2
    else:
        n += 4
    return n


def _col2_sites_classified(lines):
    """every site with its class: [(check_i, branch_i, cls)]."""
    regions = licm_regions(lines)
    return [(ci, bi, _c2_class(lines, ci, bi, regions))
            for ci, bi in _c2_sites(lines)]


def col2(lines):
    """column 2: the trap-branch census over loaded lines - the five counts
    the plan's interface names (total, the three provability classes, other).
    Text-side ceilings only: see the column-2 block above and the
    needs-emitter-channel tags the census prints."""
    rec = {'total': 0, 'const_idx': 0, 'loop_bounded': 0,
           'fresh_len': 0, 'other': 0}
    for _, _, cls in _col2_sites_classified(lines):
        rec['total'] += 1
        rec[cls] += 1
    return rec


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
    if name in ('licmhoist', 'licmrefuse'):
        rec = col1(lines)
        return ('licm: regions=%d hoists=%d static=%+d reachable=%+d\n%s\n'
                % (len(licm_regions(lines)), rec['hoists'], rec['static'],
                   rec['reachable'], rec['foldset']))
    if name == 'traps':
        rec = col2(lines)
        return ('trap: fns=%d total=%d const_idx=%d loop_bounded=%d '
                'fresh_len=%d other=%d\n'
                % (n_fns(lines), rec['total'], rec['const_idx'],
                   rec['loop_bounded'], rec['fresh_len'], rec['other']))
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


def col1_census():
    paths = corpus_paths()
    if not paths:
        sys.exit('fingerprint_size24: no .s files in %s (run with --emit)' % FP)
    print('== column 1: licm mirror over the kiln -Os corpus (cc licm.c law; '
          'sign: + is growth, - shrink) ==')
    print('caveat: the mirror omits licm.c:319-324/342-344 (livo guards that '
          'reject pass 2\'s own marks, so committed cc licm hoists nothing): '
          'column 1 prices the dormant law, not cc behavior.')
    print('regenerate: %s' % REGEN1)
    print('%-22s %8s %8s %11s' % ('name', 'hoists', 'static', 'reachable'))
    tot = {'hoists': 0, 'static': 0, 'reachable': 0, 'fic_r4r6': 0, 'fic_r7': 0,
           'hoists_fic_r4r6': 0, 'hoists_fic_r7': 0}
    for p in paths:
        with open(p) as f:
            rec = col1(f.read())
        for k in tot:
            tot[k] += rec[k]
        print('%-22s %8d %+8d %+11d'
              % (os.path.relpath(p, FP), rec['hoists'], rec['static'],
                 rec['reachable']))
    print('%-22s %8d %+8d %+11d' % ('TOTAL', tot['hoists'], tot['static'],
                                    tot['reachable']))
    print('FICTION fic_r4r6 (hoists into callee-saved r4-r6, call-clobber law '
          'waived, 4 B/function prologue included; never in the TOTAL above):')
    print('  fic_r4r6: hoists=%d bytes=%+d'
          % (tot['hoists_fic_r4r6'], tot['fic_r4r6']))
    print('FICTION fic_r7 (frame base r7 instead of r9, 4 B/function prologue '
          'included; never in the TOTAL above):')
    print('  fic_r7: hoists=%d bytes=%+d'
          % (tot['hoists_fic_r7'], tot['fic_r7']))
    print(FOLDSET)
    print('corpus %s' % corpus_digest())


def col2_census():
    paths = corpus_paths()
    if not paths:
        sys.exit('fingerprint_size24: no .s files in %s (run with --emit)' % FP)
    print('== column 2: trap-branch census over the kiln -Os corpus (the '
          'bounds/fit/OOM check + b<cc>.w-to-tail idiom) ==')
    print('honest limit: TEXT-SIDE CEILINGS ONLY. The classifier reads the '
          'emitted text; a site counted here is an idiom a proof MIGHT reach, '
          'not one a rule can fire. The real proof for loop_bounded, '
          'fresh_len and other needs the @prom-style emitter channel (spec '
          'Goal 1b), so column 2 PRICES a future emitter phase: it is not '
          'implementable as an -Os optk rule this phase.')
    print('regenerate: %s' % REGEN2)
    print('%-22s %6s %10s %13s %10s %6s'
          % ('name', 'total', 'const_idx', 'loop_bounded', 'fresh_len',
             'other'))
    tot = {'total': 0, 'const_idx': 0, 'loop_bounded': 0, 'fresh_len': 0,
           'other': 0}
    idiom_bytes = 0
    for p in paths:
        with open(p) as f:
            lines = load_lines(f.read())
        sites = _col2_sites_classified(lines)
        rec = {'total': len(sites), 'const_idx': 0, 'loop_bounded': 0,
               'fresh_len': 0, 'other': 0}
        for ci, bi, cls in sites:
            rec[cls] += 1
            idiom_bytes += _c2_idiom_bytes(lines, ci)
        for k in tot:
            tot[k] += rec[k]
        print('%-22s %6d %10d %13d %10d %6d'
              % (os.path.relpath(p, FP), rec['total'], rec['const_idx'],
                 rec['loop_bounded'], rec['fresh_len'], rec['other']))
    print('%-22s %6d %10d %13d %10d %6d'
          % ('TOTAL', tot['total'], tot['const_idx'], tot['loop_bounded'],
             tot['fresh_len'], tot['other']))
    if tot['total'] == 0:
        sys.exit('fingerprint_size24: column 2 read ZERO trap sites - the '
                 'recognizer is wrong, the idiom is known-present')
    print('ceiling = TOTAL (every trap check the -Os text keeps); the '
          'text-provable slice is const_idx alone: %d of %d sites.'
          % (tot['const_idx'], tot['total']))
    print('needs-emitter-channel (fixed table): %s'
          % ' | '.join('%s %s' % (c, NEEDS_CHANNEL[c])
                       for c in ('const_idx', 'loop_bounded', 'fresh_len',
                                 'other')))
    print('trap idiom measured from the corpus text (a constant for the '
          'verdict): avg check+branch = %.2f B/site over %d sites (cmp/subs '
          'T1/T2 2-4 B + the .w branch 4 B).'
          % (idiom_bytes / tot['total'], tot['total']))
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
        columns = ['1', '2', '3']           # every column shipped so far
    for c in sorted(columns):
        if c == '1':
            col1_census()
        elif c == '3':
            col3_census()
        elif c == '2':
            col2_census()
        else:
            sys.exit('fingerprint_size24: no column %s' % c)


if __name__ == '__main__':
    main()
