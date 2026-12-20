// Kmul.c - the multiply/modulo roll acc = (acc * 31 + i) % 1000003 every
// iteration: prices the `mul` class (mul vs shift/add strength reduction,
// and the % divide shape) against Kmul.kiln (same algorithm, same trip
// count, one digest). Same per-iteration roll as the checksum twin's roll
// loop, flattened to one loop with a counter addend.
//
// SIZING: iters = 1000000; slots/iter estimated cc ~13, kiln ~18. At
// 125 MHz, 1 cyc/slot: cc 1M x 13 = 13M cyc = 104 ms; kiln 1M x 18 =
// 18M cyc = 144 ms. Both >= 100 ms. (checksum's roll runs the same roll
// at ~0.9 us/iter on the card kiln face - same order, consistent.)
//
// HAND/DERIVATION: derive.py (seed = 31*argc+7 = 69 at argc=2; rep=2 hand
// values 69 -> 69*31+0 = 2139 -> 2139*31+1 = 66310 asserted). 31 * acc +
// i <= 31 * 1000002 + 999999 < 2^31, operands positive, so C and kiln
// divide identically.
// digest = 365003
#include <stdio.h>

#define M 1000003
#define N 1000000

int main(int argc, char **argv) {
  int i; int acc; int t0;
  acc = 31 * argc + 7;
  t0 = millis();
  i = 0;
  while (i < N) {
    acc = (acc * 31 + i) % M;
    i = i + 1;
  }
  printf("check %d\n", acc);
  printf("time %d\n", millis() - t0);
  return 0;
}
