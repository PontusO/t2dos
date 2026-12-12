// hexfmt.c - the hexdump-shape twin of hexfmt.kiln: render every fixture
// byte as two lowercase hex digits plus a space, and a newline after every
// 16th byte, into a small ring buffer, folding each produced byte into a
// bounded digest (mod 1000003). The digest must equal the kiln twin's
// exactly. 300 is PASSES - it must match hexfmt.c.
#include <stdio.h>

#define N 32768
#define MOD 1000003
#define PASSES 300
#define O 4096

char txt[N];
char out[O];
char dt[16];

int main(int argc, char **argv) {
  int fd; int n; int k; int b; int i; int j; int p; int h; int t0;
  if (argc < 2) return 1;
  dt[0] = 48; dt[1] = 49; dt[2] = 50; dt[3] = 51;      // the hex digit table,
  dt[4] = 52; dt[5] = 53; dt[6] = 54; dt[7] = 55;      // as in hexdump.c
  dt[8] = 56; dt[9] = 57; dt[10] = 97; dt[11] = 98;
  dt[12] = 99; dt[13] = 100; dt[14] = 101; dt[15] = 102;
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
    h = 0; j = 0;
    for (i = 0; i < n; i++) {
      b = txt[i];
      out[j] = dt[b / 16]; h = (h + out[j]) % MOD; j = j + 1;
      out[j] = dt[b % 16]; h = (h + out[j]) % MOD; j = j + 1;
      out[j] = 32;         h = (h + out[j]) % MOD; j = j + 1;
      if (i % 16 == 15) { out[j] = 10; h = (h + out[j]) % MOD; j = j + 1; }
      if (j > 4000) { j = 0; }             // ring the buffer: the fold is all
    }                                       // the digest reads, per pass
    p = p + 1;
  }
  printf("check %d\n", h);
  printf("time %d\n", millis() - t0);
  return 0;
}
