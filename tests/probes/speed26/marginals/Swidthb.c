// Swidthb.c - LEG B width_b VARIANT (class width_b): the Bwidthb body plus the idempotent byte RMW `c = G[j]; if (c >= 100) c = c - 97; G[j] = c` on uniform G (7 stays 7): the byte read-modify-write (ldrb + strb) that a load-only loop never pays. Same body, same trips, SAME digest 221057 (the data shape keeps the fold identical; see kernels/derive.py mscan). Single-run card time sized in the Bwidthb header; SIZING slots stamped after the build (see the .expect proof lines).
// SIZING (hot-loop slots x 603000 iters / Kcal card calib co 149.000 ko 117.629 MHz): co B 101 S 146 ms, ko B 267 S 456 ms (floor 100; the ~400 soft cap holds except the width S_ko faces, ruled in the task-6 report)
#include <stdio.h>

#define M 1000003
#define PASSES 6700

char G[96];
int main(int argc, char **argv) {
  int i; int j; int p; int v; int c; int acc; int t0;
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
      c = G[j];
      if (c >= 100) c = c - 97;
      G[j] = c;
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
