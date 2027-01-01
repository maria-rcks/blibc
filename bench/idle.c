/* Memory after a rest. usage: idle THREADS SECONDS. Each thread fills 64 MB with blocks of many sizes, and
   frees them all. Then everybody sleeps. Prints the KB in memory when full, right after, and after the rest. */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static long rss(void) { long a, b; FILE *f = fopen("/proc/self/statm", "r"); if (!f || fscanf(f, "%ld %ld", &a, &b) != 2) return 0; fclose(f); return b * 4; }
static pthread_barrier_t b;
static void *run(void *a) {
  unsigned long s = (long)a * 7919 + 1; long room = 64l << 20, n = 0; void **p = malloc(400000 * sizeof *p);
  while (room > 0) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; size_t z = s % 100 < 90 ? 16 + (s >> 8) % 1000 : s % 100 < 99 ? 2000 + (s >> 8) % 30000 : 100000 + (s >> 8) % 3000000; p[n++] = memset(malloc(z), 1, z); room -= z; }
  pthread_barrier_wait(&b); pthread_barrier_wait(&b);
  while (n--) free(p[n]);
  free(p); pthread_barrier_wait(&b); pthread_barrier_wait(&b); return 0;
}
int main(int c, char **v) {
  if (c < 3) return 2;
  int n = atoi(v[1]); pthread_t t[64];
  if (n < 1 || n > 64 || pthread_barrier_init(&b, 0, n + 1)) return 1;
  for (long i = 0; i < n; i++) if (pthread_create(&t[i], 0, run, (void *)i)) return 1;
  pthread_barrier_wait(&b); long full = rss(); pthread_barrier_wait(&b); pthread_barrier_wait(&b); long after = rss(); sleep(atoi(v[2])); long rest = rss(); pthread_barrier_wait(&b);
  for (int i = 0; i < n; i++) if (pthread_join(t[i], 0)) return 1;
  if (!full || !after || !rest) return 1;
  printf("%ld\t%ld\t%ld\n", full, after, rest); return 0;
}
