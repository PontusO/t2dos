// Baddr.c - LEG B marginal BASE (class addr): the twins' hot-loop shape (index walk j + fold + accumulate) with no indexed access in the loop: the array read is the opaque scalar v = G[0], so the loop provably carries NO adds-recomputed access base (and no guard, no RMW). Saddr.c is this body with the ONE trigger `acc + G[j] + H[j]` (a second indexed byte access per pass; H uniform 0). Digest (69 + 7*603000) mod 1000003.
// SIZING (hot-loop slots x 603000 iters / Kcal card calib co 149.000 ko 117.629 MHz): co B 101 S 142 ms, ko B 267 S 390 ms (floor 100; the ~400 soft cap holds except the width S_ko faces, ruled in the task-6 report)
#include <stdio.h>

#define M 1000003
#define PASSES 6700

char G[96];
int main(int argc, char **argv) {
  int i; int j; int p; int v; int acc; int t0;
  i = 0;
  while (i < 96) { G[i] = 7; i = i + 1; }
  i = 0;
  acc = 31 * argc + 7;
  j = acc;
  while (j >= 90) j = j - 90;
  v = G[0];
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 90) {
      acc = acc + v;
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
