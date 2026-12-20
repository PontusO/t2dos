// Sguard.c - LEG B guard VARIANT: Bguard.c with the one trigger `acc = acc + v` replaced by `acc = acc + G[j]` (j walked by B too, so the walk itself cancels). kiln pays the bounds-trap guard (cmp + b.cc into the raise stub) plus the adds-recomputed base per pass; cc pays one indexed ldrsb (the cc-side honesty control). Same digest as Bguard.c: G uniform 7.
// SIZING (hot-loop slots x 603000 iters / Kcal card calib co 149.000 ko 117.629 MHz): co B 101 S 121 ms, ko B 267 S 328 ms (floor 100; the ~400 soft cap holds except the width S_ko faces, ruled in the task-6 report)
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
  j = 31 * argc + 7;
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
