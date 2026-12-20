// Saddr.c - LEG B addr VARIANT: Baddr.c with the one trigger `acc = acc + v` replaced by `acc = acc + G[j] + H[j]` (H filled with 0, G uniform 7, so the fold adds exactly 7 like B). Each indexed access forces kiln its own recomputed base (adds feeding ldrb, the static table's `addr` signature) and the guard that rides it; cc folds both into indexed ldrsb instructions (the honesty control). Same digest.
// SIZING (hot-loop slots x 603000 iters / Kcal card calib co 149.000 ko 117.629 MHz): co B 101 S 142 ms, ko B 267 S 390 ms (floor 100; the ~400 soft cap holds except the width S_ko faces, ruled in the task-6 report)
#include <stdio.h>

#define M 1000003
#define PASSES 6700

char G[96];
char H[96];
int main(int argc, char **argv) {
  int i; int j; int p; int v; int acc; int t0;
  i = 0;
  while (i < 96) { G[i] = 7; i = i + 1; }
  i = 0;
  while (i < 96) { H[i] = 0; i = i + 1; }
  i = 0;
  acc = 31 * argc + 7;
  j = 31 * argc + 7;
  while (j >= 90) j = j - 90;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 90) {
      acc = acc + G[j] + H[j];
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
