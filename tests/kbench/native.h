// native.h - lets gcc build the kbench twins on the PC for the reference
// digests (tools/bench_kiln.py passes it with -include; T2DOS has open,
// read, close and millis() as builtins, so the twins declare nothing).
#include <time.h>
#include <fcntl.h>
#include <unistd.h>
static int millis(void) { return (int)(clock() / (CLOCKS_PER_SEC / 1000)); }
