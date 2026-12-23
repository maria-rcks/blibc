/* A long random life of blocks, each filled with its own pattern that must still be there later. */
#define _GNU_SOURCE
#include <malloc.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long long s;
static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull >> 33) % n; }
static size_t size(void) { switch (rnd(12)) { case 0: return rnd(200000); case 1: return rnd(20000); case 2: return 16000 + rnd(800); case 3: return 0; default: return rnd(600); } }
#define N 3000
static unsigned char *p[N]; static size_t z[N]; static unsigned char k[N];
static void put(int i, size_t from) { for (size_t j = from; j < z[i]; j += j + 64 < z[i] ? 1 + j % 61 : 1) p[i][j] = k[i] + j; }
static void look(int i, size_t to, const char *w) { for (size_t j = 0; j < to; j += j + 64 < z[i] ? 1 + j % 61 : 1) if (p[i][j] != (unsigned char)(k[i] + j)) { printf("%s: block %d of %zu bytes damaged at %zu\n", w, i, z[i], j); exit(1); } }
int main(int c, char **v) {
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]) * 1000;
  for (long t = 0; t < n; t++) {
    int i = rnd(N); if (p[i]) look(i, z[i], "look");
    switch (rnd(5)) {
      case 0: { size_t old = z[i], m = size() + 1; unsigned char *q = realloc(p[i], m); if (!q) return 2; p[i] = q; if (!old) k[i] = rnd(256); size_t keep = old < m ? old : m; z[i] = old; for (size_t j = 0; j < keep; j += j + 64 < old ? 1 + j % 61 : 1) if (q[j] != (unsigned char)(k[i] + j)) { printf("realloc lost %zu of %zu to %zu\n", j, old, m); return 1; } z[i] = m; put(i, 0); break; }
      case 1: { free(p[i]); size_t a = 1 + rnd(9), m = size(); p[i] = calloc(a, m); z[i] = a * m; k[i] = rnd(256); for (size_t j = 0; j < z[i]; j++) if (p[i][j]) { printf("calloc not zero\n"); return 1; } put(i, 0); break; }
      case 2: { free(p[i]); size_t a = 16u << rnd(14); z[i] = size(); k[i] = rnd(256); if (posix_memalign((void **)&p[i], a, z[i])) return 3; if ((uintptr_t)p[i] % a) { printf("alignment %zu\n", a); return 1; } put(i, 0); break; }
      default: free(p[i]); z[i] = size(); k[i] = rnd(256); p[i] = malloc(z[i]); if (!p[i] || (uintptr_t)p[i] % 16 || malloc_usable_size(p[i]) < z[i]) { printf("malloc\n"); return 1; } put(i, 0);
    }
  }
  for (int i = 0; i < N; i++) { if (p[i]) look(i, z[i], "end"); free(p[i]); } printf("%d %d %d\n", malloc(-1ul) == 0, calloc(1ul << 40, 1ul << 40) == 0, realloc(0, 0) != 0); malloc_trim(0); puts("fine"); return 0;
}
