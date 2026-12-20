// Kaddrlicm.c - PAIRED interaction kernel: the plan's addr+licm pair.
// The hot loop's two load bases are (invariant base) + i + i + offset:
// kiln rebuilds the invariant base every pass AND pays the deep address
// adds on top (the static diff's addr-over-licm shape). Kaddr and Klicm
// price the causes alone; this pair prices the INTERACTION row.
//
// SIZING: inner iters = PASSES x 64 = 1536000; slots/iter estimated cc
// ~9, kiln ~16 (invariant base recompute feeding two deep bases). At
// 125 MHz, 1 cyc/slot: cc 1.536M x 9 = 13.8M cyc = 111 ms; kiln 1.536M
// x 16 = 24.6M cyc = 197 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2; base =
// wrap(A[7], 16); rep=2 hand value 12067 asserted). Indices stay <= 15 +
// 126 + 65 = 206 < 256; addend <= 200 < M: single-subtract fold.
// digest = 975640
#include <stdio.h>

#define M 1000003
#define PASSES 24000

int A[256];

int main(int argc, char **argv) {
  int x; int i; int p; int base; int v; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 256) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  base = A[7];
  while (base >= 16) base = base - 16;
  acc = 31 * argc + 7;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 64) {
      v = A[base + i + i] + A[base + i + i + 65];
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
