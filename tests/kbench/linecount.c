// linecount.c - the wc-shape twin of linecount.kiln: count lines, words and
// bytes of the fixture (argv[1]) over PASSES whole-buffer passes. The digest
// folds the three counts mod 1000003; it must equal the kiln twin's exactly.
// tools/bench_kiln.py builds this plain and with -O and passes the fixture
// path as argv[1]. PASSES must match linecount.kiln.
#include <stdio.h>

#define N 32768
#define MOD 1000003
#define PASSES 900

char txt[N];

int main(int argc, char **argv) {
  int fd; int n; int k; int c; int inword; int p;
  int lines; int words; int chars; int d; int t0;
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
  p = 0;
  while (p < PASSES) {
    lines = 0; words = 0; chars = n; inword = 0;
    for (k = 0; k < n; k++) {
      c = txt[k];
      if (c == 10) lines = lines + 1;
      if (c == 32 || c == 9 || c == 10 || c == 13) inword = 0;
      else if (!inword) { inword = 1; words = words + 1; }
    }
    p = p + 1;
  }
  d = lines % MOD;
  d = (d * 31 + words) % MOD;
  d = (d * 31 + chars) % MOD;
  printf("check %d\n", d);
  printf("time %d\n", millis() - t0);
  return 0;
}
