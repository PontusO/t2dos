#!/usr/bin/env python3
"""Phase 23 Task 4's cross-check receipt, in one command (Task 6 revived
what was scratch as tools/tmp_xcheck.py, which was never committed).

The claim under check: every slot the C pass promote_pass (src/kiln
optk.c, rule id 14) SELECTS over the corpus is a slot the INDEPENDENT
GATE 1 population probe (tools/probe_promote23.py, the law-for-law mirror
of cc's promote laws) calls ELIGIBLE at the population promote meets
before its own rewrites. A pick outside that set with no attributed
divergence class would be promote promoting an escaping or mis-scanned
slot.

Receipt line (the Task 4 numbers, reproducible):

  c_selected=82 probe_eligible=348 out_of_eligible=0 windows=49 fns=112

BASIS, part 1 - why the population comes from the pinned pre-port face.
The probe analyzes EMITTED TEXT, and promote rewrites the very accesses
the classifier reads (plain reads become mov rD, rP; Task 5's harvest
folds and re-spells more). So the population must be read from text the
speed set's allocation pass never touched: the -O face of the pinned
population commit POP_COMMIT - the Task 3a REVIEW fix (eef6837), the
last compiler before the port (peep + reattr + trim), whose corrected
reattr law and removed wck fold are the state the Task-4 round measured
its 348 census against. The pre-review Task-3a head fb9eb9b emits the
same population (both faces total 348/148/439 - the removed fold
re-spells one wck window without moving any count), but eef6837 is the
true basis and is pinned. This tool rebuilds that compiler from git
history into build/probe23/pop-face/ (gcc host build only; the shipping
build/host/kiln is never touched). Analyzing post-port text instead is
self-consuming: the task-4 tree's own -O face reads 259 eligible with 78
of its 82 picks' evidence already rewritten, and the head's -O face 248
with 78 - which is why naive re-runs "lose" the 348/0.

BASIS, part 2 - the head self-check. A receipt must not depend on the
population commit alone, so the tool also joins the picks to the
HEAD -Os face (peep + trim, the population at the whole speed set's pass
entry, stricter because reattr's folds are absent): c_selected=82
probe_eligible=340 out_of_eligible=5 channel_authority=5
hard_violations=0. The five are Task 4's first divergence class, named:
the probe's text scan flags their accesses mis on -Os text (reattr's
fold, whose absence is exactly what -Os pins, is what makes the probe
see them plain at the 348 face) while the slot stays mapped+scalar and
the emitter's @prom channel flags that very variable at that offset with
esc=0 - the channel is authoritative at compile time (all five are
edit.kiln params; behavior graded by the 456/0 port matrix). The exit
code checks: the 348/0 identity, zero hard violations on the -Os join,
and that the probe's law mirror is unchanged between LAW_COMMIT and HEAD
(re-pin the basis if it ever drifts).

Windows join by name: the C pass's window ids and the probe's come from
the same builder mirror (fingerprint_promote.build_lines), and the face
pair never adds or removes a function, so the per-file fn name sequence
is asserted equal across the two faces. The KOPT_TRACE kiln is rebuilt
here every run under build/probe23/ (STDERR only - the emitted text is
asserted byte-identical to the plain build's -O text, so the receipt
always checks the shipping pass).

Corpus, emit, source model and analysis are IMPORTED from
probe_promote23, not re-invented. Usage (one command, deterministic;
exit 0 iff every identity holds):
  python3 tools/xcheck_promote23.py
"""
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import fingerprint_promote as fp   # noqa: E402  (build_lines + slotoff)
import probe_promote23 as p23      # noqa: E402  (corpus, parse, analyze)

POP_COMMIT = 'eef6837'              # Task 3a review: the pre-port -O face
LAW_COMMIT = '30a487b'              # Task 4: the probe law mirror of the record
POP_DIR = os.path.join(p23.OUT, 'task3-pop')
OUT_POP = os.path.join(p23.OUT, 'pop-face')
OUT_OS = os.path.join(p23.OUT, 'os-face')
TRACE_KILN = os.path.join(p23.OUT, 'kiln-trace')
SLOT_RE = re.compile(r'^KOPTSLOT (\d+) (\d+) (-?\d+) (-?\d+)$')
PROM_RE = re.compile(r'^prom (\S+) off=(-?\d+) [pl] esc=([01])$')
EXPECTED = 'c_selected=82 probe_eligible=348 out_of_eligible=0 windows=49 fns=112'


def git(*args):
    r = subprocess.run(['git', '-C', ROOT] + list(args),
                       capture_output=True, text=True)
    if r.returncode:
        sys.exit('xcheck_promote23: git %s: %s' % (' '.join(args), r.stderr.strip()))
    return r.stdout


def build_trace():
    """gcc -DKOPT_TRACE host kiln (rebuilt every run: a receipt tool must
    not trust a stale binary); STDERR only, the emitted text is unchanged."""
    os.makedirs(p23.OUT, exist_ok=True)
    srcs = [os.path.join(ROOT, 'src', 'kiln', f)
            for f in sorted(os.listdir(os.path.join(ROOT, 'src', 'kiln')))
            if f.endswith('.c')]
    cmd = (['gcc', '-O2', '-w', '-DKOPT_TRACE', '-I', ROOT,
            '-I', os.path.join(ROOT, 'src', 'kiln'), '-o', TRACE_KILN] + srcs)
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        sys.exit('xcheck_promote23: trace build failed: %s' % (r.stderr or r.stdout))


def build_pop_compiler():
    """the pinned population commit's host kiln, materialized from git
    history (git archive + the Makefile's gcc host rule, nothing else of
    that tree is built or touched)."""
    pop_kiln = os.path.join(POP_DIR, 'build', 'host', 'kiln')
    if os.path.exists(pop_kiln):
        return pop_kiln
    if os.path.exists(POP_DIR):
        shutil.rmtree(POP_DIR)
    os.makedirs(POP_DIR)
    tar = subprocess.run(['git', '-C', ROOT, 'archive', POP_COMMIT,
                          '--', 'Makefile', 'src', 'tools', 'root'],
                         capture_output=True)
    if tar.returncode:
        sys.exit('xcheck_promote23: git archive failed: %s' % tar.stderr.decode())
    untar = subprocess.run(['tar', '-x', '-C', POP_DIR], input=tar.stdout)
    if untar.returncode:
        sys.exit('xcheck_promote23: tar extract failed')
    r = subprocess.run(['make', '-C', POP_DIR, 'build/host/kiln'],
                       capture_output=True, text=True)
    if r.returncode or not os.path.exists(pop_kiln):
        sys.exit('xcheck_promote23: building the pinned population kiln failed: %s'
                 % (r.stderr or r.stdout))
    return pop_kiln


def emit_with(kiln, out_dir, flags):
    """the probe's corpus emitted by `kiln <flags> -S` into out_dir."""
    os.makedirs(out_dir, exist_ok=True)
    for group, src in p23.corpus_sources():
        out = os.path.join(out_dir, '%s.%s.s' % (group, os.path.basename(src)[:-5]))
        r = subprocess.run([kiln] + flags + ['-S', '-o', out, src],
                           capture_output=True, text=True, cwd=ROOT, timeout=120)
        if r.returncode:
            sys.exit('xcheck_promote23: %s %s -S %s failed: %s'
                     % (kiln, ' '.join(flags), src, r.stderr.strip()))


def face_join_sets(sfile, src, prelude):
    """(wid -> fn name, {fn: eligible offsets}, {fn: analysis}) for one
    emitted .s, exactly the probe's windowing and analysis."""
    _, _, fns = fp.parse_file(sfile)
    lines, _ = fp.build_lines(open(sfile).read())
    win = {}
    for l in lines:
        if l.win > 0:
            win.setdefault(l.win, []).append(l)
    w2n = {w: (ls[0].body[:-1] if ls[0].kind == fp.K_LAB else '?%d' % w)
           for w, ls in win.items()}
    fmap = dict(p23.parse_kiln(src))
    for k in prelude:
        fmap.setdefault(k, prelude[k])
    byname = {}
    for name, tfn in fns:
        lay = fmap.get(name)
        byname[name] = p23.analyze(tfn, p23.slot_layout(lay) if lay else None, False)
    elig = {n: {fp.slotoff(ix) for ix in a['eligible']} for n, a in byname.items()}
    return w2n, elig, byname


def main():
    if not os.path.exists(p23.KILN):
        sys.exit('xcheck_promote23: %s is not built (make)' % p23.KILN)
    # a non-zero git diff exit means the law mirror moved since the round
    # that recorded this receipt: the basis below would no longer be the
    # one Task 4 measured and must be re-derived before it can be trusted
    # (the population compiler is pinned one task earlier, at POP_COMMIT)
    if subprocess.run(['git', '-C', ROOT, 'diff', '--quiet', LAW_COMMIT, 'HEAD',
                       '--', 'tools/probe_promote23.py',
                       'tools/fingerprint_promote.py']).returncode:
        sys.exit('xcheck_promote23: the probe law mirror changed since %s - '
                 're-derive the population basis before trusting this receipt'
                 % LAW_COMMIT)
    build_trace()
    pop_kiln = build_pop_compiler()
    emit_with(pop_kiln, OUT_POP, ['-O'])       # the population face (task 3a)
    emit_with(p23.KILN, OUT_OS, ['-Os'])       # the head's pre-speed-set face
    p23.emit_corpus()                          # the ship face's -O text
    prelude = p23.parse_kiln(p23.PRELUDE)
    sel = nwin = 0
    el_pop = viol_pop = 0
    el_os = out_os = chan = hard = nfn = 0
    for group, src in p23.corpus_sources():
        stem = '%s.%s.s' % (group, os.path.basename(src)[:-5])
        w2n_pop, elig_pop, _ = face_join_sets(os.path.join(OUT_POP, stem),
                                              src, prelude)
        w2n_os, elig_os, byname_os = face_join_sets(os.path.join(OUT_OS, stem),
                                                    src, prelude)
        nfn += len(byname_os)
        el_pop += sum(len(s) for s in elig_pop.values())
        el_os += sum(len(s) for s in elig_os.values())
        env = dict(os.environ)
        env['KOPT_TRACE'] = '1'
        out_s = os.path.join(p23.OUT, 'xcheck.s')
        r = subprocess.run([TRACE_KILN, '-O', '-S', '-o', out_s, src],
                           capture_output=True, text=True, cwd=ROOT, env=env,
                           timeout=120)
        if r.returncode:
            sys.exit('xcheck_promote23: trace kiln failed on %s: %s'
                     % (src, r.stderr.strip() or r.stdout.strip()))
        picks, prom = [], set()
        for l in r.stderr.splitlines():
            m = SLOT_RE.match(l.strip())
            if m:
                picks.append((int(m.group(1)), int(m.group(3))))
            elif l.startswith('KOPTSEL'):
                nwin += 1
            else:
                m = PROM_RE.match(l.strip())
                if m:
                    prom.add((m.group(1), int(m.group(2)), m.group(3) == '0'))
        # the trace face is the ship face; the face pairs keep the function
        # sequence (the speed set rewrites lines, never bodies)
        if open(out_s, 'rb').read() != open(os.path.join(p23.OUT, stem), 'rb').read():
            sys.exit('xcheck_promote23: %s: the trace face emits different bytes '
                     'than the plain build - the receipt would check a different '
                     'compiler' % os.path.basename(src))
        _, _, o_fns = fp.parse_file(os.path.join(p23.OUT, stem))
        if [n for n, _ in o_fns] != list(byname_os):
            sys.exit('xcheck_promote23: %s: the -O and -Os faces disagree on the '
                     'function sequence - the name join is void' % stem)
        for w, off in picks:
            sel += 1
            if off not in elig_pop.get(w2n_pop.get(w, '?%d' % w), set()):
                viol_pop += 1
                print('POP-VIOLATION %s fn=%s off=%d (not eligible at the '
                      'pinned pre-port population)' % (stem[:-2], w2n_pop.get(w), off))
            name = w2n_os.get(w, '?%d' % w)
            if off in elig_os.get(name, set()):
                continue
            out_os += 1
            a = byname_os.get(name) or {}
            slot = next((s for ix, s in a.get('valid', {}).items()
                         if fp.slotoff(ix) == off), None)
            if (slot is not None and slot.mapped and slot.scalar and slot.mis
                    and (slot.name, off, True) in prom):
                chan += 1
                print('channel-authority %s fn=%s var=%s off=%d '
                      '(probe flags the -Os accesses mis; @prom says scalar '
                      'esc=0; reattr folds them plain at the population face)'
                      % (stem[:-2], name, slot.name, off))
            else:
                hard += 1
                print('HARD-VIOLATION %s fn=%s off=%d (probe: no eligible slot, '
                      'no channel authority)' % (stem[:-2], name, off))
    line = ('c_selected=%d probe_eligible=%d out_of_eligible=%d windows=%d fns=%d'
            % (sel, el_pop, viol_pop, nwin, nfn))
    print(line)
    print('head -Os basis: c_selected=%d probe_eligible=%d out_of_eligible=%d '
          'channel_authority=%d hard_violations=%d' % (sel, el_os, out_os, chan, hard))
    ok = (line == EXPECTED and viol_pop == 0 and hard == 0)
    if not ok:
        print('receipt FAILED (expected: %s, and hard_violations=0)' % EXPECTED)
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
