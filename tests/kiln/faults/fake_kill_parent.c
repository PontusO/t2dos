#include <signal.h>
#include <unistd.h>
int main(void) { kill(getppid(), SIGTERM); return 0; }
