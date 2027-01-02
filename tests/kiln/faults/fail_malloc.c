#include <stddef.h>
#include <errno.h>
extern void *__libc_malloc(size_t);
static int armed;

void *malloc(size_t n) {
  void *p = __libc_malloc(n);
  if (n == (1 << 20)) armed = 1;
  if (armed && n == 512) { armed = 0; errno = ENOMEM; return 0; }
  return p;
}
