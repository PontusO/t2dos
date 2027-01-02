#undef main
#include "kiln.h"

extern int nprom;
extern int nwin;
extern int nlines;
extern int *pm_clos;
extern int *lkind;
extern int *ltext;
extern char *lpool;
void build_lines(char *text, int len);
int fin_pass(void);
int fin_narrow(char *o, int n);

#define FIN_L_DEL 8

int main(int argc, char **argv) {
  FILE *f;
  long n;
  char *buf;
  char *out;
  int w;
  int i;
  int fin_only;
  int narrow_only;
  if (argc != 4) return 2;
  optO = atoi(argv[1]);
  optSpeed = atoi(argv[2]);
  f = fopen(argv[3], "rb");
  if (!f) return 3;
  fseek(f, 0, SEEK_END);
  n = ftell(f);
  fseek(f, 0, SEEK_SET);
  buf = malloc(n + 1);
  if (!buf) return 4;
  if (fread(buf, 1, n, f) != (size_t)n) return 5;
  buf[n] = 0;
  fclose(f);
  narrow_only = getenv("KOPT_NARROW_ONLY") != 0;
  if (narrow_only) {
    optolen = fin_narrow(buf, n);
    if (fwrite(buf, 1, optolen, stdout) != (size_t)optolen) return 6;
    return 0;
  }
  fin_only = getenv("KOPT_FIN_ONLY") != 0;
  if (fin_only) {
    build_lines(buf, n);
    fin_pass();
    i = 0;
    while (i < nlines) {
      if (lkind[i] != FIN_L_DEL)
        fwrite(lpool + ltext[i], 1, strlen(lpool + ltext[i]), stdout);
      i = i + 1;
    }
    return 0;
  }
  out = opt_pass(buf, n);
  if (fwrite(out, 1, optolen, stdout) != (size_t)optolen) return 6;
  if (getenv("KOPT_STATS")) {
    fprintf(stderr, "KOPTSTATS %d %d\n", nprom, nlines);
    if (pm_clos) {
      w = 1;
      while (w <= nwin) {
        fprintf(stderr, "KOPTPMCLOS %d %d\n", w, pm_clos[w]);
        w = w + 1;
      }
    }
  }
  return 0;
}
