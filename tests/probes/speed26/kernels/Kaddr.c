// Kaddr.c - per-iteration computed addressing: two loads whose bases are
// built by two adds each (i + i + 1, i + i + 66). Prices the `addr` class
// (addressing depth: extra add/mov feeding an access base) against
// Kaddr.kiln (same algorithm, same trip counts, one digest).
//
// SIZING: inner iters = PASSES x 64 = 1536000; slots/iter estimated cc
// ~10, kiln ~16 (NOTES-phase26 addr rows: kiln carries the extra base
// adds). At 125 MHz, 1 cyc/slot: cc 1.536M x 10 = 15.4M cyc = 123 ms;
// kiln 1.536M x 16 = 24.6M cyc = 197 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2; rep=2 hand
// value 12235 asserted). Addend A[x] + A[y] <= 200 < M: one conditional
// subtract keeps acc in [0, M), no 2^31 risk anywhere.
// digest = 991634
#include <stdio.h>

#define M 1000003
#define PASSES 24000

int A[256];

int main(int argc, char **argv) {
  int x; int i; int p; int v; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 256) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  acc = 31 * argc + 7;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 64) {
      v = A[i + i + 1] + A[i + i + 66];
      acc = acc + v;
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
