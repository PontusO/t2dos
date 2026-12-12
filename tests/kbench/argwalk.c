// argwalk.c - the argz-shape twin of argwalk.kiln: walk argv[1..] over
// PASSES sweeps; each word is strlen'd, '-'-words are strcmp'd against the
// six-slot option table (every slot judged, no break), digit-leading words
// go through an atoi-style prefix parse. hits and total stay reduced mod
// 1000003, so the digest (hits * 31 + total) % 1000003 is identical in C
// and kiln for the argv list tools/bench_kiln.py passes to every build.
// PASSES must match argwalk.kiln.
#include <stdio.h>

#define MOD 1000003
#define PASSES 250000
#define NT 6

char tb[64];              // the packed option table: -l -warn -c -nohex -x -verbose
int toff[NT];
int tlen[NT];

int main(int argc, char **argv) {
  int i; int j; int k; int m; int L; int p; int c; int v;
  int hits; int total; int d; int t0;
  char *s;
  tb[0] = '-'; tb[1] = 'l';
  tb[2] = '-'; tb[3] = 'w'; tb[4] = 'a'; tb[5] = 'r'; tb[6] = 'n';
  tb[7] = '-'; tb[8] = 'c';
  tb[9] = '-'; tb[10] = 'n'; tb[11] = 'o'; tb[12] = 'h'; tb[13] = 'e'; tb[14] = 'x';
  tb[15] = '-'; tb[16] = 'x';
  tb[17] = '-'; tb[18] = 'v'; tb[19] = 'e'; tb[20] = 'r'; tb[21] = 'b'; tb[22] = 'o'; tb[23] = 's'; tb[24] = 'e';
  toff[0] = 0;  tlen[0] = 2;
  toff[1] = 2;  tlen[1] = 5;
  toff[2] = 7;  tlen[2] = 2;
  toff[3] = 9;  tlen[3] = 6;
  toff[4] = 15; tlen[4] = 2;
  toff[5] = 17; tlen[5] = 8;
  if (argc < 2) return 1;
  t0 = millis();
  hits = 0; total = 0;
  p = 0;
  while (p < PASSES) {
    for (i = 1; i < argc; i++) {
      s = argv[i];
      L = 0;
      while (s[L]) L = L + 1;
      if (L > 0 && s[0] == 45) {
        for (k = 0; k < NT; k++) {
          if (tlen[k] == L) {              // strcmp word against slot k
            m = 0;
            while (m < L && s[m] == tb[toff[k] + m]) m = m + 1;
            if (m == L) hits = (hits + k + 1) % MOD;
          }
        }
      }
      else if (L > 0 && s[0] >= 48 && s[0] <= 57) {
        v = 0; j = 0;                      // atoi-style leading-digit parse
        while (j < L) {
          c = s[j];
          if (c < 48 || c > 57) break;
          v = v * 10 + (c - 48);
          j = j + 1;
        }
        total = (total + v) % MOD;
      }
    }
    p = p + 1;
  }
  d = (hits * 31 + total) % MOD;
  printf("check %d\n", d);
  printf("time %d\n", millis() - t0);
  return 0;
}
