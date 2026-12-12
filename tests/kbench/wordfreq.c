// wordfreq.c - the grep/wc string-wall twin of wordfreq.kiln: count each
// target word (argv[2..argc-1], same list for every build) as a whole word
// over the fixture (argv[1]), PASSES times. The digest folds the counts
// mod 1000003 in target order; it must equal the kiln twin's exactly.
// 300 is PASSES - it must match wordfreq.kiln.
#include <stdio.h>

#define N 32768
#define MOD 1000003
#define PASSES 300
#define NT 16

char txt[N];
int tl[NT];
int cnt[NT];

int main(int argc, char **argv) {
  int fd; int n; int i; int j; int k; int m; int L; int p; int nt; int d; int t0;
  if (argc < 3) return 1;
  nt = argc - 2;
  if (nt > NT) return 1;
  for (k = 0; k < nt; k++) {              // target lengths, strlen-style
    m = 0;
    while (argv[2 + k][m]) m = m + 1;
    tl[k] = m;
  }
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
    for (k = 0; k < nt; k++) cnt[k] = 0;
    i = 0;
    while (i < n) {
      k = txt[i];
      if (k == 32 || k == 9 || k == 10 || k == 13) { i = i + 1; }
      else {
        j = i;
        while (j < n) {
          k = txt[j];
          if (k == 32 || k == 9 || k == 10 || k == 13) break;
          j = j + 1;
        }
        L = j - i;
        for (k = 0; k < nt; k++) {
          if (tl[k] == L) {               // strcmp the token against target k
            m = 0;
            while (m < L && txt[i + m] == argv[2 + k][m]) m = m + 1;
            if (m == L) cnt[k] = cnt[k] + 1;
          }
        }
        i = j;
      }
    }
    p = p + 1;
  }
  d = 0;
  for (k = 0; k < nt; k++) d = (d * 31 + cnt[k]) % MOD;
  printf("check %d\n", d);
  printf("time %d\n", millis() - t0);
  return 0;
}
