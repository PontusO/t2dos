#!/usr/bin/env python3
"""Random token-soup fuzz over the sanitizer build of the kiln compiler
(4a pattern rebuilt for the 4b1 surface).

What it checks: N random token programs - the 4a vocabulary plus the 4b1
surface (argc arg sysinfo stat exec buf push + the const/int heads) - each
run through `kiln_san -S -o /dev/null`. A hit is an ASAN/UBSAN report or a
crash signal (negative exit status); programs that merely fail to compile
and exit nonzero are not hits. Timeouts count separately.

Usage (from anywhere; the repo root is derived from the script location):
    python3 tools/soup_kiln.py [--cases N] [--seed S]
        --cases  number of random programs (default 3000, the phase gate)
        --seed   RNG seed (default 20261204); pass a fresh seed each run
    The sanitizer kiln lives at build/kiln-asan and is built on demand if
    missing or stale (gcc -O1 -g -fsanitize=address,undefined over the
    sorted src/kiln sources); set SAN=/path/to/kiln to point elsewhere.

Runtime class: the full 3000-case gate runs several minutes; a bounded
smoke run (--cases 300) is well under a minute. Green is "0 hits, 0
timeouts". Promoted from /tmp/opencode/soup4b.py (phase 4b2 review)."""
import argparse
import os
import random
import subprocess
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# WHY leaks stay off: the kiln compiler deliberately does not free its
# malloc'd pool/arena at exit (one-shot host tool), so LeakSanitizer would
# report that arena on every single run. A hits-with-leaks-off run is the
# real signal (the 4a protocol; a leaked ASAN_OPTIONS here once produced
# 3000/3000 false hits).
os.environ['ASAN_OPTIONS'] = 'detect_leaks=0'

ap = argparse.ArgumentParser(description='kiln token-soup fuzzer (leaks off)')
ap.add_argument('--cases', type=int, default=3000)
ap.add_argument('--seed', type=int, default=20261204)
ap.add_argument('--opt', action='store_true',
                help='the phase-21 leg: add -O to every run (each soup also '
                     'drives the peephole passes; refuse-paths included)')
args = ap.parse_args()
random.seed(args.seed)

SAN = os.environ.get('SAN') or os.path.join(ROOT, 'build', 'kiln-asan')
srcs = sorted(os.path.join('src', 'kiln', f)
              for f in os.listdir(os.path.join(ROOT, 'src', 'kiln'))
              if f.endswith('.c'))
if (not os.access(SAN, os.X_OK)
        or any(os.path.getmtime(os.path.join(ROOT, s)) > os.path.getmtime(SAN)
               for s in srcs)):
    print('building sanitizer kiln -> %s' % SAN)
    d = os.path.dirname(SAN)   # a bare checkout has no build/ for the default target
    if d:
        os.makedirs(d, exist_ok=True)
    subprocess.run(['gcc', '-O1', '-g', '-fsanitize=address,undefined',
                    '-fno-omit-frame-pointer', '-w', '-I', '.', '-I', 'src/kiln',
                    '-o', SAN] + srcs, cwd=ROOT, check=True)

VOCAB = ('fn main int return let region in buf const struct if while else '
         'len push print append_int put_int pnum log argc arg sysinfo stat exec '
         'write open read close seek exit putchar getchar kbhit conctl millis sleep '
         'mut byte & x y i n fb a b f s 0 1 2 7 255 42 1000000 ; , : ( ) [ ] { } '
         '= == + - * / % < > ! => . "hi" "x" #').split()
HEADS = ['const K = 7;\nint s;\n', 'const K = 7;\n', 'int s;\n', '']
runs = hits = to = 0
fd, prog_path = tempfile.mkstemp(suffix='.kiln')
os.close(fd)
for _ in range(args.cases):
    prog = random.choice(HEADS) + ' '.join(random.choice(VOCAB) for _ in range(120))
    open(prog_path, 'w').write(prog)
    runs += 1
    try:
        p = subprocess.run([SAN] + (['-O'] if args.opt else []) +
                           ['-S', '-o', '/dev/null', prog_path],
                           capture_output=True, text=True, timeout=10)
    except subprocess.TimeoutExpired:
        to += 1
        continue
    err = p.stdout + p.stderr
    if 'AddressSanitizer' in err or 'LeakSanitizer' in err or 'runtime error' in err or p.returncode < 0:
        hits += 1
        print('HIT rc=%d (%s)\n%s' % (p.returncode, prog_path, err[:600]))
print('soup: %d cases, seed %d, %d hits, %d timeouts' % (runs, args.seed, hits, to))
