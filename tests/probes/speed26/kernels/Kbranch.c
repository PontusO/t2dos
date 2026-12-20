// Kbranch.c - four data-dependent conditional branches per iteration in a
// two-level if/else ladder: prices the `branch` class (compare and
// conditional-branch granularity) against Kbranch.kiln (same algorithm,
// same trip counts, one digest). The data is fixed, so every build takes
// exactly the same branches - the trip through the ladder is the workload.
//
// SIZING: inner iters = PASSES x 256 = 1152000; slots/iter estimated cc
// ~11, kiln ~20. At 125 MHz, 1 cyc/slot: cc 1.152M x 11 = 12.7M cyc =
// 101 ms; kiln 1.152M x 20 = 23M cyc = 184 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2; rep=2 hand
// value 34453 asserted). The largest addend is A[55] or 100 + 2 <= 102
// < M: one conditional subtract folds each branch exactly.
// digest = 363838
#include <stdio.h>

#define M 1000003
#define PASSES 4500

int A[256];

int main(int argc, char **argv) {
  int x; int i; int p; int a; int b; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 256) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  acc = 31 * argc + 7;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 256) {
      a = A[i];
      b = A[255 - i];
      if (a > b) {
        if (a - b > 20) { acc = acc + a + 1; }
        else { acc = acc + b + 1; }
      } else {
        if (a == b) { acc = acc + 7; }
        else { acc = acc + b + 2; }
      }
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
