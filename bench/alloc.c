/* Allocator speed. usage: alloc THREADS CASE SET. Prints nanoseconds an operation (all threads together) and
   the peak memory in KB. SET 1 is what we tune with; SET 2 has other sizes and is only for checking wins. */
#define _GNU_SOURCE
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
/* A fixed number of iterations per case gives every allocator the same request stream per
   thread, even when rates differ by orders of magnitude. Only the handoff order can vary. */
static const long work[] = {1 << 22, 1 << 21, 1 << 20, 1 << 17, 1 << 18};
static int kind, set = 1;
static long iterations;
static void *box[4096];
static pthread_barrier_t b;
static void *run(void *a) {
  unsigned long s = (long)a * 0x9e3779b97f4a7c15ul + 1;
  void *p[1024] = {0};
  pthread_barrier_wait(&b);
  pthread_barrier_wait(&b);
  for (long n = 0; n < iterations; n++) {
    s ^= s << 13; s ^= s >> 7; s ^= s << 17; unsigned i = s >> 40 & 1023;
    switch (kind) {
      case 0: { void *volatile q = malloc(set == 1 ? s & 127 : (s & 31) * 13); free(q); break; }                                       /* one block, at once */
      case 1: free(p[i]); p[i] = malloc(set == 1 ? (s >> 8 & 1023) + 1 : (s >> 8) % 299 + 1); *(char *)p[i] = 1; break;                     /* a thousand live ones */
      case 2: { char *q = malloc(set == 1 ? (s >> 8 & 511) + 1 : (s >> 8) % 1999 + 1); *q = 1; free(__atomic_exchange_n(&box[s >> 32 & 4095], q, __ATOMIC_ACQ_REL)); break; } /* freed by others */
      case 3: { size_t z = set == 1 ? 20000 + (s >> 8) % 200000 : 5000 + (s >> 8) % 600000; char *q = malloc(z); q[0] = q[z / 2] = 1; free(p[i & 15]); p[i & 15] = q; break; }     /* big ones */
      case 4: { char *q = malloc(16); if (set == 1) for (int j = 0; j < 7; j++) q = realloc(q, 24ul << j), q[0] = 1; else for (size_t j = 40; j < 40000; j *= 3) q = realloc(q, j), q[0] = 1; free(q); break; }                      /* growing */
    }
  }
  for (int i = 0; i < 1024; i++) free(p[i]);
  return 0;
}
int main(int c, char **v) {
  if (c < 3) return 2;
  int nt = atoi(v[1]);
  kind = atoi(v[2]);
  if (c > 3) set = atoi(v[3]);
  if (nt < 1 || nt > 256 || kind < 0 || kind > 4) return 2;
  iterations = work[kind] / nt;
  pthread_t t[256];
  if (pthread_barrier_init(&b, 0, nt + 1)) return 1;
  for (long i = 0; i < nt; i++) if (pthread_create(&t[i], 0, run, (void *)i)) return 1;
  struct timespec x, y;
  pthread_barrier_wait(&b);  /* all workers ready */
  if (clock_gettime(CLOCK_MONOTONIC, &x)) return 1;
  pthread_barrier_wait(&b);  /* release workers after starting the clock */
  for (int i = 0; i < nt; i++) if (pthread_join(t[i], 0)) return 1;
  if (clock_gettime(CLOCK_MONOTONIC, &y)) return 1;
  /* ru_maxrss can include the shell's pre-exec peak. VmHWM describes just this image.
     Read it without allocating a stdio buffer in the allocator we are measuring. */
  char status[2048];
  int fd = open("/proc/self/status", O_RDONLY);
  if (fd < 0) return 1;
  ssize_t len = read(fd, status, sizeof status - 1);
  close(fd);
  if (len <= 0) return 1;
  status[len] = 0;
  long peak = 0;
  for (ssize_t i = 0; i + 7 < len; i++)
    if (status[i] == '\n' && !memcmp(status + i + 1, "VmHWM:", 6)) { peak = atol(status + i + 7); break; }
  if (peak <= 0) return 1;
  printf("%.3f\t%ld\n", ((y.tv_sec - x.tv_sec) * 1e9 + (y.tv_nsec - x.tv_nsec)) / (iterations * nt), peak);
  return 0;
}
