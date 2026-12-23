/* Time to start a program, run it and collect it. usage: start RUNS PROGRAM... : interleaved, and each
   line shows the median and the slowest in microseconds, and the median above the first program. */
#define _GNU_SOURCE
#include <fcntl.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sched.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
static int by(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return (x > y) - (x < y); }
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e6 + t.tv_nsec / 1e3; }
int main(int c, char **v) {
  int runs = atoi(v[1]), n = c - 2; double *t = malloc(sizeof(double) * runs * n); cpu_set_t one; CPU_ZERO(&one); CPU_SET(3, &one); sched_setaffinity(0, sizeof one, &one);
  int nul = open("/dev/null", O_RDWR); dup2(nul, 0); int out = dup(1); dup2(nul, 1); char *env[] = {"PATH=/usr/bin", 0};
  for (int r = -20; r < runs; r++) for (int i = 0; i < n; i++) {
    char *a[9] = {0}, b[400]; strcpy(b, v[i + 2]); int k = 0; for (char *w = strtok(b, " "); w; w = strtok(0, " ")) a[k++] = w;
    double s = now(); pid_t p = vfork(); if (!p) { execve(a[0], a, env); _exit(99); } int st; waitpid(p, &st, 0); double e = now() - s; if (r >= 0) t[i * runs + r] = e; if (WEXITSTATUS(st) == 99) { dprintf(2, "cannot run %s\n", a[0]); return 1; }
  }
  double base = 0; for (int i = 0; i < n; i++) { qsort(t + i * runs, runs, sizeof *t, by); double m = t[i * runs + runs / 2]; if (!i) base = m; dprintf(out, "%-44s %7.1f %8.1f %+7.1f\n", v[i + 2], m, t[i * runs + runs - 1], m - base); }
}
