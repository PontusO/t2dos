// Mshape.c - DELIBERATELY BROKEN static-shape mutant pin: the parity
// gate passes (Mshape.kiln is the SAME scalar body, digests agree), but
// the pair claims class guard and its S face carries NO cmp+b.cc guard
// pattern. The static proof gate MUST refuse this pair. Never consumable.
#include <stdio.h>

#define M 1000003
#define PASSES 300

char G[96];

int main(int argc, char **argv) {
  int v; int i; int j; int p; int acc; int t0;
  i = 0;
  while (i < 96) { G[i] = 7; i = i + 1; }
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
