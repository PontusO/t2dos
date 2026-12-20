// Kcal.c - the clock-calibration kernel (CARD LAW: cycles are DERIVED,
// so the effective MHz must itself be a card measurement). The timed loop
// is the countdown c = 100000000; while (c != 0) c = c - 1; and the
// digest reads c after the loop, so no face may delete or fold it away.
//
// CYCLE MODEL (stamped from THIS source's own -O disassembly by
// probe_speed26 --kernels, curated heads in KCAL_HEADS; the counts below
// are that stamp, a rebuild that moves the code fails the tool):
//   Kcal_co  loop 0x36..0x42: 6 instructions/iter (cmp, beq, mov, subs,
//            mov, taken b)          model: cycles/iter = instr + 1
//   Kcal_ko  loop 0x528..0x54e: 14 instructions/iter - the kiln -O face
//            keeps the counter in a stack slot (ldr/movw/cmp/beq/subs
//            traffic per decrement); same model, its own stamp.
// SIZING (>= 500 ms single run on silicon), at the 125 MHz floor:
//   Kcal_co: 100000000 x 7 cyc = 700M cyc = 5600 ms/run (4670 at 150 MHz)
//   Kcal_ko: 100000000 x 15 cyc = 1500M cyc = 12000 ms/run (10000 at 150)
//   even the 1-cycle-per-instruction floor gives 5600/12000 ms >= 500 ms.
// Deriving: effective MHz = cycles_model / (measured ms x 1000), per face
// and per session; every cycle figure in the record states which Kcal
// face's calibration it came from.
//
// HAND/PARITY: digest = seed + ITER - c with c == 0 only if the loop ran:
// seed = 31*argc+7 = 69 at argc=2, so check = 100000069. Hand: c = 2 ->
// 69 + 2 - 0 = 71 (derive.py, asserted).
// digest = 100000069
#include <stdio.h>

#define ITER 100000000

int main(int argc, char **argv) {
  int c; int seed; int d; int t0;
  seed = 31 * argc + 7;
  t0 = millis();
  c = ITER;
  while (c != 0) { c = c - 1; }
  d = seed + ITER - c;
  printf("check %d\n", d);
  printf("time %d\n", millis() - t0);
  return 0;
}
