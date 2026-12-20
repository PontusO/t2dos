// Sbranch.c - LEG B branch VARIANT (class branch): the Bbranch body plus the never-taken data branch `if (v > 50) acc = acc - 1` (v = G[0] = 7, opaque): one extra compare + conditional branch per pass, the body never runs so the digest is B's. Same body, same trips, SAME digest 221057 (the data shape keeps the fold identical; see kernels/derive.py mscan). Single-run card time sized in the Bbranch header; SIZING slots stamped after the build (see the .expect proof lines).
// SIZING (hot-loop slots x 603000 iters / Kcal card calib co 149.000 ko 117.629 MHz): co B 101 S 121 ms, ko B 267 S 333 ms (floor 100; the ~400 soft cap holds except the width S_ko faces, ruled in the task-6 report)
#include <stdio.h>

#define M 1000003
#define PASSES 6700

char G[96];
int main(int argc, char **argv) {
  int i; int j; int p; int v; int q; int acc; int t0;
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
      if (v > 50) acc = acc - 1;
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
