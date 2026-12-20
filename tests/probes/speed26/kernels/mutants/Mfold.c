// Mfold.c - DELIBERATELY BROKEN mutant pin (review focus 3): same trip
// counts as Mfold.kiln, but this side folds against 1000003 where
// Mfold.kiln's fold subtracts 1000001 (different trip SEMANTICS of the
// fold: the loop shapes match, the arithmetic does not). One pass adds
// 12545 toward the fold, so the first wrap lands at pass 80 and 300
// passes guarantee the digests part company. The parity gate MUST refuse
// this pair.
#include <stdio.h>

#define M 1000003
#define PASSES 300

int A[256];

int main(int argc, char **argv) {
  int x; int i; int p; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 256) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  acc = 31 * argc + 7;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 256) {
      acc = acc + A[i];
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
