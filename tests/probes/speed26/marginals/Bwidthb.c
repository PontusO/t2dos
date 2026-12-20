// Bwidthb.c - LEG B marginal BASE (class width_b): the twins' hot-loop shape, byte scan but NO array store (every store is a frame slot, strb count zero in the loop). Shared body: index walk j + fold + accumulate, PASSES=6700 x 90 = 603000 iterations. G uniform 7, v = G[0] read once before the window. Digest (69 + 7*603000) mod 1000003 = 221057 for all four builds of the class.
// SIZING (hot-loop slots x 603000 iters / Kcal card calib co 149.000 ko 117.629 MHz): co B 101 S 146 ms, ko B 267 S 456 ms (floor 100; the ~400 soft cap holds except the width S_ko faces, ruled in the task-6 report)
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
