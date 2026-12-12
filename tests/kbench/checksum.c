// checksum.c - the byte-loop twin of checksum.kiln: a bounded multiply-add
// roll h = (h * 31 + byte) % 1000003 over the fixture, PASSES passes deep.
// No shift or bitwise operator anywhere: the same arithmetic, the same
// wrap-free 32-bit values in C and kiln (h stays in [0, 1000002], so
// h * 31 + b never reaches 2^31 and both languages divide the same way).
// The digest IS the final h - it pins the golden. PASSES must match
// checksum.kiln.
#include <stdio.h>

#define N 32768
#define MOD 1000003
#define PASSES 2000

char txt[N];

int main(int argc, char **argv) {
  int fd; int n; int k; int p; int h; int t0;
  if (argc < 2) return 1;
  fd = open(argv[1], 0);
  if (fd < 0) return 1;
  n = 0;
  while (n < N) {
    k = read(fd, txt + n, N - n);
    if (k <= 0) break;
    n = n + k;
  }
  close(fd);
  t0 = millis();
  h = 5381;
  p = 0;
  while (p < PASSES) {
    for (k = 0; k < n; k++) h = (h * 31 + txt[k]) % MOD;
    p = p + 1;
  }
  printf("check %d\n", h);
  printf("time %d\n", millis() - t0);
  return 0;
}
