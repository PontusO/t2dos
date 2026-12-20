// Kguardlicm.c - PAIRED interaction kernel (named INTERACTION row per the
// ATTRIBUTION LAW): the bounds-trap guard pair (DISCOVERED_1) over a
// licm-invariant value (the `licm` class) in one hot loop. Kguard and
// Klicm price the two causes alone; the kiln-minus-cc delta of THIS kernel
// against their sum prices the interaction - what the guard traffic costs
// while the invariant is still being rebuilt (and vice versa).
//
// SIZING: inner iters = PASSES x 90 = 1800000; slots/iter estimated cc
// ~7, kiln ~16 (guarded byte load + invariant reload pair + fold + loop).
// At 125 MHz, 1 cyc/slot: cc 1.8M x 7 = 12.6M cyc = 101 ms; kiln 1.8M x
// 16 = 28.8M cyc = 230 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2, index
// start wrap(69, 90) = 69; rep=2 hand value 48637 asserted). G and AB
// hold 0..100; addend G[j] + m <= 100 + 300 < M: single-subtract fold.
// digest = 678614
#include <stdio.h>

#define M 1000003
#define PASSES 20000

char G[96];
char AB[16];

int main(int argc, char **argv) {
  int x; int i; int p; int j; int m; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 96) { x = (x * 12291 + 1) % 65521; G[i] = x % 101; i = i + 1; }
  i = 0;
  while (i < 16) { x = (x * 12291 + 1) % 65521; AB[i] = x % 101; i = i + 1; }
  m = AB[3] + AB[9] * 2;
  acc = 31 * argc + 7;
  j = acc;
  while (j >= 90) j = j - 90;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 90) {
      acc = acc + G[j] + m;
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
