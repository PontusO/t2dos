// Kguard.c - the probe's headline: ONE indexed byte load per iteration,
// with the index walked by data the compilers cannot pin. On the kiln side
// that load carries the bounds-trap guard pair (cmp + b.cc into the raise
// stub) run every pass - NOTES-phase26 DISCOVERED_1, the class not on the
// seed checklist. cc emits no guard, so the pair is exactly what this
// kernel vs Kguard.kiln prices. The index starts opaque (seed-derived) and
// wraps by compare/subtract, so no static bounds proof can delete the
// guard.
//
// SIZING: inner iters = PASSES x 90 = 2160000; slots/iter estimated cc
// ~6 (load, add, fold, index add+cmp/sub, loop), kiln ~64 STAMPED from
// the kiln -O disassembly (the bounds-trap guard branch wraps the
// indexed byte load on EVERY pass; the early ~14 estimate undercounted
// the emitted guard block, DISCOVERED_1). At
// 125 MHz, 1 cyc/slot: cc 2.16M x 6 = 13M cyc = 104 ms; kiln 2.16M x 64
// = 138M cyc = 1106 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2, index
// start wrap(69, 90) = 69; rep=2 hand value 9037 asserted). Values 0..100
// (ASCII rule: byte and signed char agree); addend < M, single-subtract
// fold exact.
// digest = 615748
#include <stdio.h>

#define M 1000003
#define PASSES 24000

char G[96];

int main(int argc, char **argv) {
  int x; int i; int p; int j; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 96) { x = (x * 12291 + 1) % 65521; G[i] = x % 101; i = i + 1; }
  acc = 31 * argc + 7;
  j = acc;
  while (j >= 90) j = j - 90;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 90) {
      acc = acc + G[j];
      if (acc >= M) acc = acc - M;
      j = j + 7;
      if (j >= 90) j = j - 90;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
