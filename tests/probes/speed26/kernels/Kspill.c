// Kspill.c - fourteen live accumulators chained every iteration: local
// pressure past the register file, pricing the `spill` class (push/pop/
// mov/frame-slot traffic) against Kspill.kiln (same algorithm, same trip
// counts, one digest). The chain order is fixed and identical in both
// dialects: t0..t12 each fold in the next slot plus the sample, t13 folds
// in the saved t0.
//
// SIZING: inner iters = PASSES x 64 = 320000; slots/iter estimated cc
// ~40, kiln ~60 (argwalk's argv loop: 38 spill slots/iter at the static
// diff). At 125 MHz, 1 cyc/slot: cc 320k x 40 = 12.8M cyc = 102 ms; kiln
// 320k x 60 = 19.2M cyc = 154 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2, t[k]
// starting at seed + k; rep=2 hand value 167326 asserted). Each chain
// step sums two values < M plus a sample <= 100: < 2M + 100, so two
// guarded subtracts fold exactly; nothing approaches 2^31.
// digest = 80687
#include <stdio.h>

#define M 1000003
#define PASSES 5000

int A[64];

int main(int argc, char **argv) {
  int x; int i; int p; int v; int u0; int total; int t0; int t1; int t2;
  int t3; int t4; int t5; int t6; int t7; int t8; int t9; int t10; int t11;
  int t12; int t13; int tm;
  x = 12345;
  i = 0;
  while (i < 64) { x = (x * 12291 + 1) % 65521; A[i] = x % 101; i = i + 1; }
  tm = 31 * argc + 7;
  t0 = tm; t1 = tm + 1; t2 = tm + 2; t3 = tm + 3; t4 = tm + 4; t5 = tm + 5;
  t6 = tm + 6; t7 = tm + 7; t8 = tm + 8; t9 = tm + 9; t10 = tm + 10;
  t11 = tm + 11; t12 = tm + 12; t13 = tm + 13;
  tm = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 64) {
      v = A[i];
      u0 = t0;
      t0 = t0 + t1 + v; if (t0 >= M) t0 = t0 - M; if (t0 >= M) t0 = t0 - M;
      t1 = t1 + t2 + v; if (t1 >= M) t1 = t1 - M; if (t1 >= M) t1 = t1 - M;
      t2 = t2 + t3 + v; if (t2 >= M) t2 = t2 - M; if (t2 >= M) t2 = t2 - M;
      t3 = t3 + t4 + v; if (t3 >= M) t3 = t3 - M; if (t3 >= M) t3 = t3 - M;
      t4 = t4 + t5 + v; if (t4 >= M) t4 = t4 - M; if (t4 >= M) t4 = t4 - M;
      t5 = t5 + t6 + v; if (t5 >= M) t5 = t5 - M; if (t5 >= M) t5 = t5 - M;
      t6 = t6 + t7 + v; if (t6 >= M) t6 = t6 - M; if (t6 >= M) t6 = t6 - M;
      t7 = t7 + t8 + v; if (t7 >= M) t7 = t7 - M; if (t7 >= M) t7 = t7 - M;
      t8 = t8 + t9 + v; if (t8 >= M) t8 = t8 - M; if (t8 >= M) t8 = t8 - M;
      t9 = t9 + t10 + v; if (t9 >= M) t9 = t9 - M; if (t9 >= M) t9 = t9 - M;
      t10 = t10 + t11 + v; if (t10 >= M) t10 = t10 - M; if (t10 >= M) t10 = t10 - M;
      t11 = t11 + t12 + v; if (t11 >= M) t11 = t11 - M; if (t11 >= M) t11 = t11 - M;
      t12 = t12 + t13 + v; if (t12 >= M) t12 = t12 - M; if (t12 >= M) t12 = t12 - M;
      t13 = t13 + u0 + v; if (t13 >= M) t13 = t13 - M; if (t13 >= M) t13 = t13 - M;
      i = i + 1;
    }
    p = p + 1;
  }
  total = 0;
  total = total + t0; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t1; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t2; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t3; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t4; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t5; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t6; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t7; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t8; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t9; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t10; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t11; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t12; if (total >= M) total = total - M; if (total >= M) total = total - M;
  total = total + t13; if (total >= M) total = total - M; if (total >= M) total = total - M;
  printf("check %d\n", total);
  printf("time %d\n", millis() - tm);
  return 0;
}
