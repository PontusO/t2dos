#!/usr/bin/env python3
"""derive.py - the hand-check derivation for the phase-26 microkernel corpus.

Every K*.expect file in this directory was computed HERE, from the algorithm
spec, BEFORE any kernel was built or run (TDD law: the expects are derived,
never blessed from first-build output). Each function below is an exact
Python mirror of the algorithm written in K*.c and K*.kiln; the parity gate
(tools/probe_speed26.py --kernels) then demands that the gcc native referee,
both cc faces and both kiln faces agree with the expect - three independent
implementations plus this derivation have to say the same number.

Hand-check law: every kernel prints its rep=2 hand values here (asserted,
computable on paper) and its full-rep digest. Self-checks pin the mirror's
arithmetic; the full digest is the mirror's only other output.

Semantics all kernels share (the twins' rules, docs/NOTES-phase26 Static):
  - seed = 31 * argc + 7; every build runs with exactly ONE argv word after
    the program name, so argc = 2 and seed = 69 in every expect below. The
    seed keeps loop bounds and table indices opaque to compile-time folding:
    nothing in the timed region is a compile-time constant chain.
  - no shift, no bitwise operator anywhere (both dialects, as in checksum);
  - every / and % has strictly positive operands (C and kiln then divide
    the same way);
  - byte values stay in [0, 100] so a signed char in C and a byte in kiln
    read the same number;
  - accumulator folds stay below 2^31 by construction (each kernel's header
    states its bound).

Usage: python3 tests/probes/speed26/kernels/derive.py            # the table
"""
M = 1000003
SEED = 69  # 31 * argc + 7 at argc = 2

def lcg_stream(start=12345):
    x = start
    while True:
        x = (x * 12291 + 1) % 65521   # 65520 * 12291 + 1 = 805306321 < 2^31
        yield x

def ints(n, g):
    return [next(g) % 101 for _ in range(n)]   # 0..100, byte-safe values

def fold1(v):
    return v - M if v >= M else v              # valid when the addend < M

def fold2(v):
    if v >= M: v -= M
    return v - M if v >= M else v

def fold3(v):
    if v >= M: v -= M
    if v >= M: v -= M
    return v - M if v >= M else v

def add3(v):
    return v + v + v + 7                       # v < M gives 3v+7 <= 3000013

def wrap(v, lim):
    while v >= lim:
        v -= lim
    return v

def klicm(passes=9000):
    A = ints(256, lcg_stream())
    m = A[3] + 2 * A[9]                        # loop-invariant (licm bait)
    s = SEED
    for _ in range(passes):
        for i in range(256):
            s = fold1(s + A[i] + m)            # addend <= 100 + 300 < M
    return s

def kaddr(passes=24000):
    A = ints(256, lcg_stream())
    s = SEED
    for _ in range(passes):
        for i in range(64):
            v = A[i + i + 1] + A[i + i + 66]   # computed bases, 0..206
            s = fold1(s + v)                   # addend <= 200 < M
    return s

def kmul(n=1000000):
    v = SEED
    for i in range(n):
        v = (v * 31 + i) % M                   # 31 * (M-1) + n < 2^31
    return v

def kcall(n=1200000):
    s = SEED
    for _ in range(n):
        s = fold3(add3(s))
        s = fold3(add3(s))
    return s

def kbyte(passes=11000):
    g = lcg_stream()
    B = [next(g) % 97 for _ in range(128)]     # 0..96, one LCG step each
    s = SEED
    for _ in range(passes):
        for i in range(128):
            c = B[i] + 3
            if c >= 100:
                c -= 97                        # stays 0..99, positive
            B[i] = c
            s = fold1(s + c)
    return s

def kspill(passes=5000):
    A = ints(64, lcg_stream())
    t = [SEED + k for k in range(14)]
    for _ in range(passes):
        for v in A:
            u0 = t[0]
            for k in range(13):
                t[k] = fold2(t[k] + t[k + 1] + v)   # < 2M + 100, folds twice
            t[13] = fold2(t[13] + u0 + v)
    total = 0
    for k in range(14):
        total = fold2(total + t[k])
    return total

def ktab(passes=9000):
    T = ints(64, lcg_stream())
    s = SEED
    j = wrap(SEED, 64)
    for _ in range(passes):
        for _ in range(128):
            s = fold1(s + T[j])
            j += 3
            if j >= 64:
                j -= 64
            k = j + 29
            if k >= 64:
                k -= 64
            s = fold1(s + T[k])
    return s

def kbranch(passes=4500):
    A = ints(256, lcg_stream())
    s = SEED
    for _ in range(passes):
        for i in range(256):
            a = A[i]
            b = A[255 - i]
            if a > b:
                s = s + a + 1 if a - b > 20 else s + b + 1
            else:
                s = s + 7 if a == b else s + b + 2
            s = fold1(s)                       # addend <= 102 < M
    return s

def kguard(passes=24000):
    G = ints(96, lcg_stream())                 # byte array in both dialects
    s = SEED
    j = wrap(SEED, 90)
    for _ in range(passes):
        for _ in range(90):                    # kiln guards every G[j]
            s = fold1(s + G[j])
            j += 7
            if j >= 90:
                j -= 90
    return s

def kremat(passes=17000):
    g = lcg_stream()
    A = ints(64, g)
    C = [next(g) % 101 for _ in range(33)]
    s = SEED
    r = wrap(SEED, 32)
    for _ in range(passes):
        for i in range(64):
            lo = A[i]
            q = 1 if lo > 50 else 0            # the boolean remat shape
            s = fold1(s + q + lo)
            r += q
            if r >= 32:
                r -= 32
            s = fold1(s + C[r + q])            # adds feeding the address
    return s

def kguardlicm(passes=20000):
    g = lcg_stream()
    G = ints(96, g)
    AB = ints(16, g)
    m = AB[3] + 2 * AB[9]                      # invariant, but reloaded
    s = SEED
    j = wrap(SEED, 90)
    for _ in range(passes):
        for _ in range(90):
            s = fold1(s + G[j] + m)            # guard pair over licm shape
            j += 7
            if j >= 90:
                j -= 90
    return s

def kaddrlicm(passes=24000):
    A = ints(256, lcg_stream())
    base = wrap(A[7], 16)
    s = SEED
    for _ in range(passes):
        for i in range(64):
            v = A[base + i + i] + A[base + i + i + 65]   # max 15+126+65=206
            s = fold1(s + v)
    return s

def kcal(iters=100000000):
    # The loop is c = iters; while (c != 0) c = c - 1; and nothing else:
    # digest = seed + iters - c with c == 0 only when the loop really ran.
    return SEED + iters                        # = 100000069

# ---------------------------------------------------------------- LEG B
# The marginal corpus (tests/probes/speed26/marginals/): per class, a base
# B and a variant S whose HOT LOOP is B's loop plus exactly one shape's
# source trigger. The data makes B's and S's folds the same arithmetic:
# G is filled with the single value 7, H (the addr pair's second array)
# with 0, A (the width_w pair's int array) with 7, so every shape that
# reads an array slot adds exactly 7 (or 0) per iteration, whichever
# index it walks. The shared body:
#
#     acc = acc + v;                           # v = G[0] = 7 (opaque read)
#     if (acc >= M) acc = acc - M;             # fold, addend < M
#     j = j + 7; if (j >= 90) j = j - 90;      # walk, present in B AND S
#     i = i + 1
#
# Every variant's inner add toward acc stays exactly 7:
#   guard   S adds G[j] instead of v                      -> 7
#   addr    S adds G[j] + H[j] instead of v               -> 7 + 0
#   licm    S folds on (acc + 1000 >= 1001003)            -> same fold
#   spill   S keeps a second accumulator u (never printed) -> acc untouched
#   remat   S adds if (v == 32 || v == 9) { w = 1; } (v=7) -> +0
#   branch  S carries if (v > 50) acc = acc - 1 (never taken)
#   width_b S carries the idempotent byte RMW on G[j] (7 stays 7)
#   width_w S carries the idempotent word RMW on A[j] (7 stays 7)
# So the digest of ALL SIXTEEN faces is one function of the trip count:
# fold1 is exact mod M for addend 7 (addend < M, acc < M before each add):
#
#     acc = (SEED + 7 * PASSES * 90) mod 1000003

MPASSES = 6700

def mscan(passes=MPASSES, addend=7):
    s = SEED
    for _ in range(passes * 90):               # one addend-7 step per iter
        s = fold1(s + addend)
    return s                                   # == (SEED + addend*iters) % M

KERNELS = [
    ('Klicm', klicm), ('Kaddr', kaddr), ('Kmul', kmul), ('Kcall', kcall),
    ('Kbyte', kbyte), ('Kspill', kspill), ('Ktab', ktab), ('Kbranch', kbranch),
    ('Kguard', kguard), ('Kremat', kremat), ('Kguardlicm', kguardlicm),
    ('Kaddrlicm', kaddrlicm), ('Kcal', kcal),
]

# the LEG B marginal pairs (same directory tests/probes/speed26/marginals):
# all eight classes share the digest; B and S of a class are equal by the
# data-shape law above, so one entry per class names the shared digest.
MARGINALS = [('marginal-8-pair', mscan)]

HAND = [
    # (name, rep-2 hand value, a paper trace of how it is checkable)
    ('Klicm',  lambda: klicm(2)),    # 2 x 256 adds of A[i]+m from 69, folds
    ('Kaddr',  lambda: kaddr(2)),    # 2 x 64 pairs from 69
    ('Kmul',   lambda: kmul(2)),     # 69 -> 69*31+0=2139 -> 2139*31+1=66310
    ('Kcall',  lambda: kcall(2)),    # 69 -> 214 -> 649 (two add3 folds)
    ('Kbyte',  lambda: kbyte(2)),
    ('Kspill', lambda: kspill(2)),
    ('Ktab',   lambda: ktab(2)),
    ('Kbranch', lambda: kbranch(2)),
    ('Kguard', lambda: kguard(2)),
    ('Kremat', lambda: kremat(2)),
    ('Kguardlicm', lambda: kguardlicm(2)),
    ('Kaddrlicm', lambda: kaddrlicm(2)),
    ('Kcal',   lambda: kcal(2)),     # 69 + 2 - 0 = 71
]

def main():
    # self-checks: the arithmetic rules the kernels rely on
    assert (69 * 31 + 0) == 2139 and (2139 * 31 + 1) == 66310
    assert add3(69) == 214 and add3(214) == 649
    assert 65520 * 12291 + 1 == 805306321 and 805306321 < 2**31
    assert 31 * (M - 1) + 1000000 < 2**31       # the Kmul term bound
    assert wrap(69, 64) == 5 and wrap(69, 90) == 69 and wrap(69, 32) == 5
    assert fold3(3 * (M - 1) + 7) == 4          # fold3 covers the add3 range
    assert fold2(2 * (M - 1) + 100) == 98
    # LEG B marginal law: the mod-M closed form and the hand values
    assert mscan(2) == 1329 and (69 + 7 * 2 * 90) == 1329
    assert mscan() == (69 + 7 * MPASSES * 90) % M and mscan() == 221057
    for name, fn in HAND:                        # the rep=2 hand table
        print('hand %-11s rep2 = %d' % (name, fn()))
    print()
    for name, fn in KERNELS:
        print('check %s %d' % (name, fn()))
    for name, fn in MARGINALS:                 # the LEG B shared digest
        print('check %s %d' % (name, fn()))
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
