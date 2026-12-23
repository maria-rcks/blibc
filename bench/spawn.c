/* Time to start a program, run it and collect it. usage: spawn RUNS PROGRAM... : one after the other in turn;
   for each, a line with the fastest and the median time in microseconds, the page faults and the peak memory in
   KB. A word "<file" in a program's text is its input. The programs' output goes to /dev/null. */
#define _GNU_SOURCE
#include <fcntl.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
extern char **environ;
static int by(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return (x > y) - (x < y); }
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e6 + t.tv_nsec / 1e3; }
int main(int c, char **v) {
  int runs = atoi(v[1]), n = c - 2; double *t = malloc(sizeof(double) * runs * n); long *mem = calloc(n, sizeof *mem), *faults = calloc(n, sizeof *faults);
  if (getenv("ONE_CPU")) { cpu_set_t one; CPU_ZERO(&one); CPU_SET(atoi(getenv("ONE_CPU")), &one); sched_setaffinity(0, sizeof one, &one); }
  int nul = open("/dev/null", O_RDWR | O_CLOEXEC), out = dup(1); fcntl(out, F_SETFD, FD_CLOEXEC);
  for (int r = -1; r < runs; r++) for (int i = 0; i < n; i++) {
    char *a[40] = {0}, b[2000], *in = 0; strcpy(b, v[i + 2]); int k = 0; for (char *w = strtok(b, " "); w; w = strtok(0, " ")) if (*w == '<') in = w + 1; else a[k++] = w;
    int fd = in ? open(in, O_RDONLY | O_CLOEXEC) : nul; double s = now(); pid_t p = vfork(); if (!p) { dup2(fd, 0); dup2(nul, 1); execve(a[0], a, environ); _exit(99); }
    int st; struct rusage u; wait4(p, &st, 0, &u); double e = now() - s; if (in) close(fd); if (r >= 0) t[i * runs + r] = e; mem[i] = u.ru_maxrss; faults[i] = u.ru_minflt;
    if (st) { dprintf(2, "%s: ended with %x\n", v[i + 2], st); if (r < 0) for (int j = 0; j < runs; j++) t[i * runs + j] = -1; }
  }
  for (int i = 0; i < n; i++) { qsort(t + i * runs, runs, sizeof *t, by); dprintf(out, "%.2f\t%.2f\t%ld\t%ld\n", t[i * runs], t[i * runs + runs / 2], faults[i], mem[i]); }
}
