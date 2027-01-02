#!/usr/bin/env python3
"""Direct host-side checks for Kiln's assembly optimizer.

These fixtures call opt_pass itself, bypassing the source front end.  They are
for optimizer invariants that a normal .kiln case cannot easily spell: malformed
@prom records, a call closure deeper than 32 windows, a compare whose flags
are read by a later branch, optimizer allocation failure, post-index writeback
(including block comments), and the final call/branch matchers. Build output
stays in root/tmp. The harness also has fin-only and narrow-only modes so those
matchers can be tested without unrelated earlier passes.
"""
import glob
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIRECT = os.path.join(ROOT, 'tests', 'kiln', 'optdirect')


def build(tmp):
    out = os.path.join(tmp, 'kiln-opt-harness')
    srcs = sorted(glob.glob(os.path.join(ROOT, 'src', 'kiln', '*.c')))
    cmd = ['gcc', '-g', '-O0', '-w', '-I', '.', '-I', 'src/kiln',
           '-Dmain=kiln_driver_main', '-o', out,
           os.path.join(DIRECT, 'harness.c')] + srcs
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, timeout=120)
    if r.returncode:
        print('FAIL build direct optimizer harness: %s' % r.stderr.strip())
        return None
    return out


def run(harness, name, speed=1):
    env = dict(os.environ, KOPT_STATS='1')
    r = subprocess.run([harness, '1', str(speed), os.path.join(DIRECT, name + '.s')],
                       cwd=ROOT, env=env, capture_output=True, text=True, timeout=60)
    if r.returncode:
        return None, r
    return r.stdout, r


def run_fin(harness, name):
    """Run only build_lines + fin_pass, isolating the syscall-stub matcher."""
    env = dict(os.environ, KOPT_FIN_ONLY='1')
    r = subprocess.run([harness, '1', '1', os.path.join(DIRECT, name + '.s')],
                       cwd=ROOT, env=env, capture_output=True, text=True, timeout=60)
    if r.returncode:
        return None, r
    return r.stdout, r


def run_narrow(harness, name):
    """Run only fin_narrow on a direct assembly capture."""
    env = dict(os.environ, KOPT_NARROW_ONLY='1')
    r = subprocess.run([harness, '1', '1', os.path.join(DIRECT, name + '.s')],
                       cwd=ROOT, env=env, capture_output=True, text=True, timeout=60)
    if r.returncode:
        return None, r
    return r.stdout, r


def main():
    tmp = os.path.join(ROOT, 'root', 'tmp', 'kiln-optdirect-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)
    fails = []
    try:
        harness = build(tmp)
        if not harness:
            return 1
        out, r = run(harness, 'prom-malformed')
        if out is None:
            fails.append('prom-malformed: harness exit %d: %s'
                         % (r.returncode, r.stderr.strip()))
        else:
            malformed = [
                '@prom 1 p junk\n', '@prom 2 pX\n', '@prom 3 l extra\n',
                '@prom - 1 p\n', '@prom -p\n', '@prom  p\n', '@prom 1p\n',
            ]
            for line in malformed:
                if line not in out:
                    fails.append('prom-malformed: malformed line was dropped: %r' % line)
            if '@prom 4 p\n' in out:
                fails.append('prom-malformed: valid channel line reached the output')
            m = re.search(r'^KOPTSTATS (\d+) (\d+)$', r.stderr, re.M)
            if not m or int(m.group(1)) != 1:
                fails.append('prom-malformed: want one recorded flag, stderr %s'
                             % r.stderr.strip())

        out, r = run(harness, 'prom-chain')
        if out is None:
            fails.append('prom-chain: harness exit %d: %s'
                         % (r.returncode, r.stderr.strip()))
        else:
            closures = {int(w): int(mask) for w, mask in
                        re.findall(r'^KOPTPMCLOS (\d+) (\d+)$', r.stderr, re.M)}
            missing = [w for w in range(1, 41) if not closures.get(w, 0) & (1 << 4)]
            if missing:
                fails.append('prom-chain: r4 closure missing in windows %s' % missing)

        out, r = run(harness, 'deadtrap-flags')
        if out is None:
            fails.append('deadtrap-flags: harness exit %d: %s'
                         % (r.returncode, r.stderr.strip()))
        else:
            for pattern, label in ((r'^\tcmp\tr0, #1\n', 'compare'),
                                   (r'^\tbhs(?:\.w)?\tkL1\n', 'first branch'),
                                   (r'^\tbeq(?:\.w)?\tkL3\n', 'later branch')):
                if not re.search(pattern, out, re.M):
                    fails.append('deadtrap-flags: deleted the %s needed by a later branch' % label)

        # A post-index load updates its base even without '!'. None of these
        # passes may delete that update or hoist a load across it.
        for name in ('range-post', 'tidy-post', 'hoist-post'):
            out, r = run(harness, name)
            if out is None:
                fails.append('%s: harness exit %d: %s'
                             % (name, r.returncode, r.stderr.strip()))
                continue
            if name == 'range-post':
                if not re.search(r'ldr\s+r0, \[r4\], #4\n\s*cmp\s+r4, #2\n\s*bhs(?:\.w)?\s+kL3', out):
                    fails.append('range-post: deleted the live guard after post-index writeback')
            elif name == 'tidy-post':
                if 'ldr\tr0, [r9], #4\n' not in out:
                    fails.append('tidy-post: deleted the post-index base update')
            else:
                head = out.find('kL1:')
                load = re.search(r'ldr\s+r\d+, \[r9, #8\]\n', out)
                if head >= 0 and load and load.start() < head:
                    fails.append('hoist-post: hoisted a load across post-index writeback')

        # A block comment between ']' and the post-index comma is still
        # writeback. tidy_dw runs on both optimized faces; the loop probes
        # pin the guard as well as the update itself.
        for speed in (0, 1):
            out, r = run(harness, 'tidy-comment', speed)
            if out is None:
                fails.append('tidy-comment speed %d: harness exit %d: %s'
                             % (speed, r.returncode, r.stderr.strip()))
            elif 'ldr\tr3, [r9] /* c */, #4\n' not in out:
                fails.append('tidy-comment speed %d: deleted comment-form writeback' % speed)
        for name in ('range-comment', 'range-word-comment'):
            out, r = run(harness, name)
            if out is None:
                fails.append('%s: harness exit %d: %s'
                             % (name, r.returncode, r.stderr.strip()))
            elif '/* c */' not in out or not re.search(r'\bbhs(?:\.w)?\b', out):
                fails.append('%s: deleted the guard after comment-form writeback' % name)

        # fin_stub's only safe argument grammar is exactly movs r1, #n;
        # movs r0, #num immediately before blx r8. The helper itself also
        # contains blx r8, so inspect the caller before the kLsys label.
        for name in ('fin-stub-ok', 'fin-stub-extra', 'fin-stub-reversed',
                     'fin-stub-extra-movs', 'fin-stub-extra-sp', 'fin-stub-data'):
            out, r = run_fin(harness, name)
            if out is None:
                fails.append('%s: harness exit %d: %s'
                             % (name, r.returncode, r.stderr.strip()))
                continue
            caller = out.split('kLsys:', 1)[0]
            if name == 'fin-stub-ok':
                if 'bl\tkLsys\n' not in caller or 'blx\tr8\n' in caller:
                    fails.append('fin-stub-ok: rejected the raw emitter call shape')
            elif name == 'fin-stub-data':
                data = out.split('\t.data\n', 1)[-1]
                if 'blx\tr8\n' not in data or 'bl\tkLsys\n' in data:
                    fails.append('fin-stub-data: rewrote a data-section lookalike')
            elif 'blx\tr8\n' not in caller or 'bl\tkLsys\n' in caller:
                fails.append('%s: rewrote a non-emitter call shape' % name)

        out, r = run_narrow(harness, 'fin-narrow-bl')
        if out is None:
            fails.append('fin-narrow-bl: harness exit %d: %s'
                         % (r.returncode, r.stderr.strip()))
        elif 'bl.w\tkL1\n' not in out:
            fails.append('fin-narrow-bl: rewrote a call as a branch')

        preload = os.path.join(tmp, 'fail_next.so')
        r = subprocess.run(['gcc', '-shared', '-fPIC',
                            os.path.join(ROOT, 'tests', 'kiln', 'faults', 'fail_next.c'),
                            '-o', preload], cwd=ROOT, capture_output=True, text=True,
                           timeout=60)
        if r.returncode:
            fails.append('OOM: could not build fail_next preload: %s' % r.stderr.strip())
        else:
            source = os.path.join(DIRECT, 'deadtrap-flags.s')
            size = os.path.getsize(source) + 1
            env = dict(os.environ, LD_PRELOAD=preload, T2_ARM_SIZE=str(size),
                       T2_FAIL_SKIP='0')
            injected = False
            for skip in range(16):
                env['T2_FAIL_SKIP'] = str(skip)
                r = subprocess.run([harness, '1', '1', source], cwd=ROOT, env=env,
                                   capture_output=True, text=True, timeout=60)
                if 'T2FAIL' not in r.stderr:
                    continue                 # this skip is past the allocations
                injected = True
                if r.returncode != 1 or 'kiln: out of memory' not in r.stderr:
                    fails.append('OOM: allocation %d exited %d, output %r'
                                 % (skip, r.returncode, (r.stderr + r.stdout).strip()))
            if not injected:
                fails.append('OOM: the allocator injection did not fire')
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    for why in fails:
        print('FAIL ' + why)
    if fails:
        print('FAIL: %d direct optimizer check(s)' % len(fails))
        return 1
    print('ok: 7 direct optimizer checks')
    return 0


if __name__ == '__main__':
    sys.exit(main())
