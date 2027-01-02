#include <stddef.h>
#include <errno.h>
#include <stdlib.h>
#include <unistd.h>
extern void *__libc_malloc(size_t);
static int armed;
static int failed;
static unsigned long skip;
static size_t arm_size;

void *malloc(size_t n) {
  const char *s;
  if (!armed) {
    s = getenv("T2_ARM_SIZE");
    if (s) arm_size = (size_t)strtoul(s, 0, 10);
    s = getenv("T2_FAIL_SKIP");
    if (s) skip = strtoul(s, 0, 10);
    if (arm_size && n == arm_size) armed = 2;
  }
  if (armed == 2) armed = 1;       // the arming allocation itself must succeed
  else if (armed && !failed) {
    if (!skip) {
      failed = 1;
      write(2, "T2FAIL\n", 6);
      errno = ENOMEM;
      return 0;
    }
    skip = skip - 1;
  }
  return __libc_malloc(n);
}
