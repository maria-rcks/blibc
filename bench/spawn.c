/* Time to start a program, run it and collect it. usage: spawn RUNS PROGRAM... : each once in every round, in
   a new random order, because what ran just before changes a program's time;
   for each, a line with the fastest and the median time in microseconds, the median minor faults and median peak memory in
   KB. A word "<file" in a program's text is its input. The programs' output goes to /dev/null.
   ONE_CPU optionally pins the timer and its children to one CPU in the inherited affinity mask.
   BENCH_SAMPLES optionally names a log for the unsorted measurements of successful programs. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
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
  if (c < 3 || atoi(v[1]) < 1) return 2;
  const char *cpu = getenv("ONE_CPU");
  if (cpu) {
    char *end;
    long id = strtol(cpu, &end, 10);
    if (*cpu < '0' || *cpu > '9' || *end || id < 0 || id >= INT_MAX) {
      fprintf(stderr, "spawn: invalid ONE_CPU: %s\n", cpu);
      return 1;
    }
    // Linux can widen a taskset restriction. Check membership before requesting a new mask.
    // The kernel's cpumask can exceed cpu_set_t even in a small container.
    size_t size = sizeof(cpu_set_t);
    cpu_set_t *mask;
    for (;;) {
      mask = calloc(1, size);
      if (!mask) { perror("calloc"); return 1; }
      if (sched_getaffinity(0, size, mask) == 0) break;
      if (errno != EINVAL || size > INT_MAX / 2) { perror("sched_getaffinity"); return 1; }
      free(mask);
      size *= 2;
    }
    if (!CPU_ISSET_S(id, size, mask)) {
      fprintf(stderr, "spawn: CPU %ld outside inherited affinity\n", id);
      return 1;
    }
    CPU_ZERO_S(size, mask);
    CPU_SET_S(id, size, mask);
    if (sched_setaffinity(0, size, mask) < 0) { perror("sched_setaffinity"); return 1; }
    if (sched_getaffinity(0, size, mask) < 0) { perror("sched_getaffinity"); return 1; }
    int pinned = CPU_ISSET_S(id, size, mask);
    CPU_CLR_S(id, size, mask);
    for (size_t j = 0; j < size; j++) {
      if (((unsigned char *)mask)[j]) pinned = 0;
    }
    if (!pinned) {
      fprintf(stderr, "spawn: could not pin to CPU %ld\n", id);
      return 1;
    }
    free(mask);
  }
  int runs = atoi(v[1]), n = c - 2;
  size_t count = (size_t)runs * n;
  double *t = calloc(count, sizeof *t), *mem = calloc(count, sizeof *mem), *faults = calloc(count, sizeof *faults);
  int *failed = calloc(n, sizeof *failed);
  int nul = open("/dev/null", O_RDWR | O_CLOEXEC), out = dup(1); fcntl(out, F_SETFD, FD_CLOEXEC);
  int *order = malloc(sizeof(int) * n);
  if (!t || !mem || !faults || !failed || !order || nul < 0 || out < 0) return 1;
  for (int i = 0; i < n; i++) order[i] = i;
  srand(1);
  for (int r = -1; r < runs; r++) { for (int i = n - 1; i > 0; i--) { int j = rand() % (i + 1), x = order[i]; order[i] = order[j]; order[j] = x; } for (int o = 0; o < n; o++) {
    int i = order[o];
    char *a[40] = {0}, b[2000], *in = 0; strcpy(b, v[i + 2]); int k = 0; for (char *w = strtok(b, " "); w; w = strtok(0, " ")) if (*w == '<') in = w + 1; else a[k++] = w;
    int fd = in ? open(in, O_RDONLY | O_CLOEXEC) : nul; if (fd < 0) { perror(in ? in : "/dev/null"); return 1; }
    double s = now(); pid_t p = vfork(); if (p < 0) { perror("vfork"); return 1; } if (!p) { if (dup2(fd, 0) < 0 || dup2(nul, 1) < 0) _exit(98); execve(a[0], a, environ); _exit(99); }
    int st; struct rusage u; if (wait4(p, &st, 0, &u) < 0) { perror("wait4"); return 1; } double e = now() - s; if (in) close(fd);
    if (r >= 0) {
      size_t j = (size_t)i * runs + r;
      t[j] = e; mem[j] = u.ru_maxrss; faults[j] = u.ru_minflt;
    }
    if (st) { dprintf(2, "%s: ended with %x\n", v[i + 2], st); failed[i] = 1; }
  } }
  const char *path = getenv("BENCH_SAMPLES");
  FILE *log = path ? fopen(path, "a") : NULL;
  if (path && !log) { perror(path); return 1; }
  for (int i = 0; i < n; i++) {
    if (failed[i]) { dprintf(out, "-1.00\t-1.00\t-1\t-1\n"); continue; }
    size_t start = (size_t)i * runs, lo = start + (runs - 1) / 2, hi = start + runs / 2;
    if (log) for (size_t j = start; j < start + runs; j++)
      fprintf(log, "%s\t%.2f\t%.0f\t%.0f\n", v[i + 2], t[j], faults[j], mem[j]);
    qsort(t + start, runs, sizeof *t, by);
    qsort(mem + start, runs, sizeof *mem, by);
    qsort(faults + start, runs, sizeof *faults, by);
    dprintf(out, "%.2f\t%.2f\t%.1f\t%.1f\n", t[start], (t[lo] + t[hi]) / 2,
            (faults[lo] + faults[hi]) / 2, (mem[lo] + mem[hi]) / 2);
  }
  return log && fclose(log) != 0;
}
