// Mtrip.c - DELIBERATELY BROKEN mutant pin (review focus 3): identical to
// Klicm.c except the inner trip count is 256 where Mtrip.kiln walks 255.
// The parity gate MUST refuse this pair (digest mismatch, refusal line,
// nothing consumable). It is never built into the corpus and never timed.
#include <stdio.h>

#define M 1000003
#define PASSES 5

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
