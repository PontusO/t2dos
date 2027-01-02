// state.c - the globals the compiler's files share, the arena they allocate out of,
// and reading a source file.

#include "kiln.h"

char *arena; int apos; int asize;
char *srcname;
int line; char *srcp;
int tok; int tkline; int num; char name[NAMEMAX]; char str[STRMAX]; int slen;
int numbad; int strbad; int idbad;  // lex's honesty flags (phase 28 laws 1+4): the
                                    // current token is one it cannot hold
struct Fn *fnlist;

// stderr: kiln's own messages, so they never land in a compiled program's stdout
int kwrite2(char *s) { write(2, s, strlen(s)); return 0; }

// the arena: one malloc'd block that amalloc bumps and nothing ever frees (kiln is
// short lived: the exit, or the kernel's per-program cleanup, takes it back). Call it
// before lex. A static array of this size would be wrong here: it would become part
// of every .bin's data image when the committed cc builds kiln for the board.
int amalloc_init(void) {
  asize = 1 << 20;            // 1 MB: the whole AST of a phase-1 program, with room
  arena = malloc(asize);
  if (!arena) { kwrite2("kiln: out of memory\n"); exit(1); }
  apos = 0;
  return asize;
}

// n bytes out of the arena, zeroed so an AST node's unused fields are 0, not garbage
char *amalloc(int n) {
  char *p;
  if (n < 8) n = 8;
  n = (n + 7) & -8;
  if (apos + n > asize) { kwrite2("kiln: the arena is full\n"); exit(1); }
  p = arena + apos;
  memset(p, 0, n);
  apos = apos + n;
  return p;
}

// the whole file, NUL terminated. It grows the buffer as it reads rather than guessing
// a size, so a kiln source costs what it is (the board has no room to spare).
char *readfile(char *path) {
  char *buf; char *big; int fd; int n; int k; int cap;
  fd = open(path, 0, 0);
  if (fd < 0) { kwrite2("kiln: cannot read "); kwrite2(path); kwrite2("\n"); exit(1); }
  cap = 8192; n = 0;
  buf = malloc(cap);
  if (!buf) { kwrite2("kiln: out of memory\n"); exit(1); }
  while (1) {
    if (n + 1 >= cap) {                   // the file outgrew the buffer: double it
      big = malloc(cap * 2);
      if (!big) { kwrite2("kiln: out of memory\n"); exit(1); }
      memcpy(big, buf, n);
      cap = cap * 2;
      buf = big;
    }
    k = read(fd, buf + n, cap - n - 1);
    if (k < 0) {                         // a partial file is not a valid source
      kwrite2("kiln: read error on ");
      kwrite2(path);
      kwrite2("\n");
      close(fd);
      exit(1);
    }
    if (k == 0) break;
    n = n + k;
  }
  close(fd);
  buf[n] = 0;
  return buf;
}
