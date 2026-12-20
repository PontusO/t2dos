// Kbyte.c - per-iteration byte-array read, bump and write-back: prices the
// width_b/width_w class (byte vs word access width: ldrb/strb and the
// sign/zero-extend traffic vs word ldr/str) against Kbyte.kiln (same
// algorithm, same trip counts, one digest). Byte values stay 0..99, so a
// signed char in C and a byte in kiln read the same number (the twins'
// ASCII rule).
//
// SIZING: inner iters = PASSES x 128 = 1408000; slots/iter estimated cc
// ~9, kiln ~16. At 125 MHz, 1 cyc/slot: cc 1.408M x 9 = 12.7M cyc =
// 101 ms; kiln 1.408M x 16 = 22.5M cyc = 180 ms. Both >= 100 ms.
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2; rep=2 hand
// value 14101 asserted). c stays 0..99 by the 100/97 wrap; the addend into
// acc is <= 99 < M, so one conditional subtract folds exactly.
// digest = 810228
#include <stdio.h>

#define M 1000003
#define PASSES 11000

char B[128];

int main(int argc, char **argv) {
  int x; int i; int p; int c; int acc; int t0;
  x = 12345;
  i = 0;
  while (i < 128) { x = (x * 12291 + 1) % 65521; B[i] = x % 97; i = i + 1; }
  acc = 31 * argc + 7;
  t0 = millis();
  p = 0;
  while (p < PASSES) {
    i = 0;
    while (i < 128) {
      c = B[i] + 3;
      if (c >= 100) c = c - 97;
      B[i] = c;
      acc = acc + c;
      if (acc >= M) acc = acc - M;
      i = i + 1;
    }
    p = p + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
