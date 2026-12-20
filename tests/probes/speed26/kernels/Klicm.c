// Klicm.c - hot loop that adds a value built from two array loads and a
// multiply OUTSIDE the loop: cc hoists the invariant, kiln has no licm
// pass and rebuilds it every pass. Prices the `licm` class against
// Klicm.kiln (same algorithm, same trip counts, one digest).
//
// SIZING (>= 100 ms single run on silicon): inner iters = PASSES x 256 =
// 2304000; slots/iter estimated cc ~7 (invariant hoisted), kiln ~15 (two
// reloads + remul + adds + fold + loop, NOTES-phase26 licm rows). At the
// 125 MHz floor with 1 cyc/slot: cc 2.304M x 7 = 16.1M cyc = 129 ms;
// kiln 2.304M x 15 = 34.6M cyc = 276 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2, every build
// runs with exactly one argv word; rep=2 hand value 110151 asserted).
// Fold stays exact: acc < M and the addend A[i] + m <= 100 + 300 < M, so
// one conditional subtract keeps acc in [0, M) and below 2^31.
// digest = 367584
#include <stdio.h>

#define M 1000003
#define PASSES 9000

int A[256];

int main(int argc, char **argv) {
  int x; int i; int p; int m; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 256) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  m = A[3] + A[9] * 2;
  acc = 31 * argc + 7;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 256) {
      acc = acc + A[i] + m;
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
