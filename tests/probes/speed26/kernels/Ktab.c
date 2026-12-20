// Ktab.c - two dependent indexed table loads per iteration walking a
// ring index: prices the `tab` class (indexed table access shapes)
// against Ktab.kiln (same algorithm, same trip counts, one digest).
//
// SIZING: inner iters = PASSES x 128 = 1152000; slots/iter estimated cc
// ~11, kiln ~18. At 125 MHz, 1 cyc/slot: cc 1.152M x 11 = 12.7M cyc =
// 101 ms; kiln 1.152M x 18 = 20.7M cyc = 166 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2, index
// start wrap(69, 64) = 5; rep=2 hand value 28677 asserted). Addends
// <= 100 < M: one conditional subtract folds each load exactly.
// digest = 735685
#include <stdio.h>

#define M 1000003
#define PASSES 9000

int T[64];

int main(int argc, char **argv) {
  int x; int i; int p; int j; int k; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 64) { x = (x * 12291 + 1) % 65521; T[i] = x % 101; i = i + 1; }
  acc = 31 * argc + 7;
  j = acc;
  while (j >= 64) j = j - 64;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 128) {
      acc = acc + T[j];
      if (acc >= M) acc = acc - M;
      j = j + 3;
      if (j >= 64) j = j - 64;
      k = j + 29;
      if (k >= 64) k = k - 64;
      acc = acc + T[k];
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
