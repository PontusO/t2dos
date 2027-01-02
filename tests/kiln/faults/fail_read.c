#define _GNU_SOURCE
#include <dlfcn.h>
#include <unistd.h>
#include <errno.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>

static int targeted_reads;

static int is_target(int fd) {
  char procpath[64], path[256];
  ssize_t n;
  snprintf(procpath, sizeof procpath, "/proc/self/fd/%d", fd);
  n = readlink(procpath, path, sizeof path - 1);
  if (n < 0) return 0;
  path[n] = 0;
  return strstr(path, "read_error.kiln") != NULL;
}

static ssize_t target_read(int fd, void *buf, size_t count) {
  static ssize_t (*real_read)(int, void *, size_t);
  if (!real_read) real_read = dlsym(RTLD_NEXT, "read");
  if (!is_target(fd)) return real_read(fd, buf, count);
  targeted_reads++;
  if (targeted_reads == 1) {
    if (count > 31) count = 31;
    return real_read(fd, buf, count);
  }
  if (targeted_reads == 2) { errno = EIO; return -1; }
  return real_read(fd, buf, count);
}

ssize_t read(int fd, void *buf, size_t count) {
  return target_read(fd, buf, count);
}

ssize_t __read_chk(int fd, void *buf, size_t count, size_t buflen) {
  static ssize_t (*real_read_chk)(int, void *, size_t, size_t);
  if (!real_read_chk) real_read_chk = dlsym(RTLD_NEXT, "__read_chk");
  if (!is_target(fd)) return real_read_chk(fd, buf, count, buflen);
  targeted_reads++;
  if (targeted_reads == 1) {
    if (count > 31) count = 31;
    return real_read_chk(fd, buf, count, buflen);
  }
  if (targeted_reads == 2) { errno = EIO; return -1; }
  return real_read_chk(fd, buf, count, buflen);
}
