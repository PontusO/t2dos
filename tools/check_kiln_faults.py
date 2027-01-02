#!/usr/bin/env python3
"""PC-only fault injections for the Kiln driver and source reader.

Builds the small preload/tool fixtures under tests/kiln/faults and checks that
Kiln reports a failed read, an allocation failure, and a signaled tool instead
of accepting partial input, crashing, or returning a false success. This leg is
intentionally separate from --pc: it needs LD_PRELOAD and fake tools.
"""
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KILN = os.path.join(ROOT, 'build', 'host', 'kiln')
FAULTS = os.path.join(ROOT, 'tests', 'kiln', 'faults')


def build(src, out, shared=False):
    cmd = ['gcc']
    if shared:
        cmd += ['-shared', '-fPIC']
    cmd += [os.path.join(FAULTS, src), '-o', out]
    if src == 'fail_read.c':
        cmd += ['-ldl']
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, timeout=60)
    if r.returncode:
        print('FAIL build %s: %s' % (src, r.stderr.strip()))
        return False
    return True


def run_kiln(args, env):
    return subprocess.run([KILN] + args, cwd=ROOT, env=env,
                          capture_output=True, text=True, timeout=60)


def main():
    if not os.path.exists(KILN):
        print('no build/host/kiln, run `make build/host/kiln`')
        return 1
    tmp = os.path.join(ROOT, 'root', 'tmp', 'kiln-faults-%d' % os.getpid())
    os.makedirs(tmp, exist_ok=True)
    fails = []
    try:
        if not build('fail_read.c', os.path.join(tmp, 'fail_read.so'), True):
            return 1
        if not build('fail_malloc.c', os.path.join(tmp, 'fail_malloc.so'), True):
            return 1
        if not build('fake_signal.c', os.path.join(tmp, 'as')):
            return 1
        if not build('fake_kill_parent.c', os.path.join(tmp, 'as.killparent')):
            return 1
        if not build('fake_ok.c', os.path.join(tmp, 'ld')):
            return 1
        if not build('fake_exit7.c', os.path.join(tmp, 'as.exit7')):
            return 1

        valid = os.path.relpath(os.path.join(FAULTS, 'valid.kiln'), ROOT)
        bad = os.path.relpath(os.path.join(FAULTS, 'read_error.kiln'), ROOT)

        env = dict(os.environ, LD_PRELOAD=os.path.join(tmp, 'fail_read.so'))
        r = run_kiln(['-S', '-o', os.path.join(tmp, 'read.s'), bad], env)
        if r.returncode != 1 or 'read error' not in r.stderr + r.stdout:
            fails.append('read error: exit %d, output %r' %
                         (r.returncode, (r.stderr + r.stdout).strip()))

        env = dict(os.environ, LD_PRELOAD=os.path.join(tmp, 'fail_malloc.so'))
        r = run_kiln(['-S', '-o', os.path.join(tmp, 'oom.s'), valid], env)
        if r.returncode != 1 or 'out of memory' not in r.stderr + r.stdout:
            fails.append('driver OOM: exit %d, output %r' %
                         (r.returncode, (r.stderr + r.stdout).strip()))

        env = dict(os.environ, T2_TOOLS=tmp)
        r = run_kiln(['-o', os.path.join(tmp, 'signal.bin'), valid], env)
        if r.returncode != 143:
            fails.append('signaled as: exit %d, want 143' % r.returncode)

        shutil.copyfile(os.path.join(tmp, 'as.killparent'), os.path.join(tmp, 'as'))
        r = run_kiln(['-o', os.path.join(tmp, 'killparent.bin'), valid], env)
        if r.returncode != 143:
            fails.append('shell signaled by tool: exit %d, want 143' % r.returncode)

        shutil.copyfile(os.path.join(tmp, 'as.exit7'), os.path.join(tmp, 'as'))
        r = run_kiln(['-o', os.path.join(tmp, 'exit7.bin'), valid], env)
        if r.returncode != 7:
            fails.append('tool exit 7: exit %d, want 7' % r.returncode)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    for why in fails:
        print('FAIL ' + why)
    if fails:
        print('FAIL: %d Kiln fault check(s)' % len(fails))
        return 1
    print('ok: 5 Kiln fault checks')
    return 0


if __name__ == '__main__':
    sys.exit(main())
