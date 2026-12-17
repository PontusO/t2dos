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
         else unpriced), pop {r0-r7,pc} 2 B, add sp, #N (N a positive
         multiple of 4 <= 1020) 2 B, add Rd, Rn, #imm3 T1 2 B, movs/mov imm
         lo8/0..255 2 B, mov reg,reg 2 B, adds/subs reg forms 2 B all-lo8
         else 4 B. A block with a line this law does NOT cover is REFUSED to
         price and reported unpriced with its line count; the probe never
         guesses a size.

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
import os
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
        for src in fp24.glob_src(srcdir) if False else _srcs(srcdir):
            name = os.path.basename(src)[:-5]
            fp24.kiln(['-O', '-S'], os.path.join(FPO, group, name + '.s'),
                      os.path.relpath(src, ROOT))


def _srcs(srcdir):
    import glob as g
    return sorted(g.glob(os.path.join(srcdir, '*.kiln')))


# RED (Task 1 step 1, TDD law): the six fixtures at tests/probes/traps25/
# and their hand-computed .expect files land BEFORE the law is implemented,
# so --fixtures shows the FAILs first. The recognizers below are the next
# commit; this stub only proves the pins and the harness are wired.
def analyze(lines):
    raise NotImplementedError('traps25 law not implemented yet (fixtures-RED)')


def fixture_view(name, lines):
    if name not in ('dead', 'live', 'polarity', 'shared', 'fall', 'loader'):
        sys.exit('fingerprint_traps25: fixture %s.s is not a traps25 pin' % name)
    raise NotImplementedError('traps25 view not implemented yet (fixtures-RED)')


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


def col1_report():
    raise NotImplementedError('traps25 column 1 not implemented yet')


def col2_report():
    raise NotImplementedError('traps25 column 2 not implemented yet')


def col3_report():
    raise NotImplementedError('traps25 column 3 not implemented yet')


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
