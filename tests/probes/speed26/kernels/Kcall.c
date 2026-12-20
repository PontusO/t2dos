// Kcall.c - two calls to a tiny helper (add3) per iteration: prices the
// `call` class (call vs inline for small helpers - arg setup, bl, return
// traffic) against Kcall.kiln (same algorithm, same trip count, one
// digest). The helper is deliberately 3 adds: all the per-iteration cost
// but the call boundary is fold logic both sides inline.
//
// SIZING: iters = 1200000, 2 calls each; slots/iter estimated cc ~12,
// kiln ~20. At 125 MHz, 1 cyc/slot: cc 1.2M x 12 = 14.4M cyc = 115 ms;
// kiln 1.2M x 20 = 24M cyc = 192 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2; rep=2 hand
// chain 69 -> 214 -> 649 -> 1954 -> 5869 over the four add3 calls asserted
// there). add3(acc) <= 3 * 1000002 + 7 = 3000013 < 4 * M: three guarded
// subtracts fold it exactly, and no intermediate reaches 2^31.
// digest = 336443
#include <stdio.h>

#define M 1000003
#define N 1200000

int add3(int v) { return v + v + v + 7; }

int main(int argc, char **argv) {
  int i; int acc; int t0;
  acc = 31 * argc + 7;
  t0 = millis();
  i = 0;
  while (i < N) {
    acc = add3(acc);
    if (acc >= M) acc = acc - M;
    if (acc >= M) acc = acc - M;
    if (acc >= M) acc = acc - M;
    acc = add3(acc);
    if (acc >= M) acc = acc - M;
    if (acc >= M) acc = acc - M;
    if (acc >= M) acc = acc - M;
    i = i + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
