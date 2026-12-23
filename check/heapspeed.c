/* Allocator speed: usage heapspeed THREADS CASE. Prints millions of operations a second and the peak memory. */
#define _GNU_SOURCE
#include <malloc.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <time.h>
#include <unistd.h>
static int nt, kind; static volatile int stop; static long done[256][16]; static void *volatile box[4096]; static pthread_barrier_t b;
static void *run(void *a) {
  long id = (long)a, n = 0; unsigned long s = id * 0x9e3779b97f4a7c15ul + 1; void *p[1024] = {0}; pthread_barrier_wait(&b);
  while (!stop) for (int k = 0; k < 256; k++, n++) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; unsigned i = s >> 40 & 1023;
    switch (kind) {
      case 0: { void *volatile q = malloc(s & 127); free(q); break; }                                       /* one block, at once */
      case 1: free(p[i]); p[i] = malloc((s >> 8 & 1023) + 1); *(char *)p[i] = 1; break;                     /* a thousand live ones */
      case 2: { char *q = malloc((s >> 8 & 511) + 1); *q = 1; free(__atomic_exchange_n(&box[s >> 32 & 4095], q, __ATOMIC_ACQ_REL)); break; } /* freed by others */
      case 3: { size_t z = 20000 + (s >> 8) % 200000; char *q = malloc(z); q[0] = q[z / 2] = 1; free(p[i & 15]); p[i & 15] = q; break; }     /* big ones */
      case 4: { char *q = malloc(16); for (int j = 0; j < 7; j++) q = realloc(q, 24ul << j), q[0] = 1; free(q); break; }                      /* growing */
    } }
  for (int i = 0; i < 1024; i++) free(p[i]); done[id][0] = n; return 0;
}
int main(int c, char **v) { nt = atoi(v[1]); kind = atoi(v[2]); pthread_t t[256]; pthread_barrier_init(&b, 0, nt + 1); for (long i = 0; i < nt; i++) pthread_create(&t[i], 0, run, (void *)i); pthread_barrier_wait(&b); struct timespec x, y; clock_gettime(CLOCK_MONOTONIC, &x); usleep(300000); stop = 1; for (int i = 0; i < nt; i++) pthread_join(t[i], 0); clock_gettime(CLOCK_MONOTONIC, &y); long n = 0; for (int i = 0; i < nt; i++) n += done[i][0]; struct rusage r; getrusage(RUSAGE_SELF, &r); printf("%.1f %.1f\n", n / ((y.tv_sec - x.tv_sec) * 1e6 + (y.tv_nsec - x.tv_nsec) / 1e3), r.ru_maxrss / 1024.0); return 0; }
