// Kremat.c - the kiln-side DISCOVERED_2 residual shape as a kernel: a
// boolean comparison re-materialized to 0/1 every pass (kiln emits the
// `ite eq / moveq / movne` trio) and then added back into both a scalar
// sum and a table address (`adds` recompute). cc keeps neither shape.
// The boolean drives a guarded byte load, so this kernel also prices the
// guard-remat mix seen in the linecount/wordfreq/argwalk blocks.
//
// SIZING: inner iters = PASSES x 64 = 1088000; slots/iter estimated cc
// ~12, kiln ~20 (boolean remat trio + adds recompute + guarded load, per
// the quoted DISCOVERED_2 signatures). At 125 MHz, 1 cyc/slot: cc 1.088M
// x 12 = 13.1M cyc = 104 ms; kiln 1.088M x 20 = 21.8M cyc = 174 ms. Both
// >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2, ring start
// wrap(69, 32) = 5; rep=2 hand value 12440 asserted). A holds 0..100, C
// holds 0..100; q is 0/1; each addend <= 101 < M: single-subtract folds
// exact, ring index r + q <= 32 < the 33-slot table.
// digest = 957789
#include <stdio.h>

#define M 1000003
#define PASSES 17000

int A[64];
char C[33];

int main(int argc, char **argv) {
  int x; int i; int p; int lo; int q; int r; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 64) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  i = 0;
  while (i < 33) { x = (x * 12291 + 1) % 65521; C[i] = x % 101; i = i + 1; }
  acc = 31 * argc + 7;
  r = acc;
  while (r >= 32) r = r - 32;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 64) {
      lo = A[i];
      if (lo > 50) { q = 1; } else { q = 0; }
      acc = acc + q + lo;
      if (acc >= M) acc = acc - M;
      r = r + q;
      if (r >= 32) r = r - 32;
      acc = acc + C[r + q];
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
