/* Does the calls of real programs again. usage: replay TRACE... : files that bench/calls.c wrote, named PROGRAM.FUNCTION.
   Prints PROGRAM.FUNCTION and nanoseconds a call, the best of 15 passes over the same 16384 calls in their order. The
   operands start at the same places in their cache lines and differ or end where they did. Sizes over 4096 are cut. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
struct call { unsigned n, at; unsigned char a, b; unsigned short pad; } t[16384]; struct op { char *a, *b; size_t n; } o[16384];
static double now(void) { struct timespec x; clock_gettime(CLOCK_MONOTONIC, &x); return x.tv_sec * 1e9 + x.tv_nsec; }
#define ROOM (256 * 1024)
static _Alignas(4096) char pool[ROOM + 16384]; static volatile long sink;
int main(int c, char **v) {
  void *(*volatile cpy)(void *, const void *, size_t) = memcpy, *(*volatile mov)(void *, const void *, size_t) = memmove, *(*volatile sett)(void *, int, size_t) = memset, *(*volatile chr)(const void *, int, size_t) = memchr; int (*volatile cmp)(const void *, const void *, size_t) = memcmp, (*volatile scmp)(const char *, const char *) = strcmp, (*volatile sncmp)(const char *, const char *, size_t) = strncmp; size_t (*volatile len)(const char *) = strlen; char *(*volatile scpy)(char *, const char *) = strcpy, *(*volatile schr)(const char *, int) = strchr;
  for (int f = 1; f < c; f++) {
    FILE *in = fopen(v[f], "r"); if (!in || fread(t, sizeof *t, 16384, in) != 16384) { fprintf(stderr, "cannot read %s\n", v[f]); return 1; } fclose(in);
    const char *name = strrchr(v[f], '/') ? strrchr(v[f], '/') + 1 : v[f], *fn = strrchr(name, '.') + 1; int text = !strncmp(fn, "str", 3), two = strcmp(fn, "strlen") && strcmp(fn, "memchr") && strcmp(fn, "strchr") && strcmp(fn, "memset"), differ = strstr(fn, "cmp") != 0, find = strstr(fn, "chr") != 0;
    /* calls that look the same share their operands, so that all of them stay in the second cache */
    size_t used = 0; int kinds = 0; static struct { unsigned at, ends; unsigned char a, b; char *p, *q; size_t room; } k[4096]; memset(pool, 'x', sizeof pool);
    for (int i = 0; i < 16384; i++) {
      size_t n = t[i].n > 4096 ? 4096 : t[i].n, at = t[i].at > 4096 ? 4096 : t[i].at, room = at + 1 > n || text ? at + 1 : n + 1; int j, near = -1; unsigned ends = (!strcmp(fn, "strcmp") && t[i].n) || (find && (text ? !t[i].n : at >= n));
      for (j = 0; j < kinds; j++) if (k[j].at == at && k[j].ends == ends && k[j].room >= room) { near = j; if (k[j].a == t[i].a && (!two || k[j].b == t[i].b)) break; }
      if (j == kinds) {
        size_t need = (room + 64 + 127) / 64 * 64; if (kinds == 4096 || used + need * 2 > ROOM) { if (near < 0) { i--; t[i + 1] = t[(i * 7919u + 13) % (i + 1)]; continue; } j = near; }
        else { char *p = pool + used + t[i].a, *q = pool + used + need + t[i].b; used += need * (two ? 2 : 1); kinds++; k[j].at = at; k[j].ends = ends; k[j].a = t[i].a; k[j].b = t[i].b; k[j].p = p; k[j].q = q; k[j].room = room;
          if (find) p[at] = ends ? 0 : 'y'; else if (text) { p[at] = 0; if (two) q[at] = differ && !ends ? 'z' : 0; } else if (differ && at < n) q[at] = 'z'; } }
      o[i] = (struct op){k[j].p, k[j].q, n}; if (!strcmp(fn, "strncmp") && at < n) o[i].n = n;
    }
    double best = 1e30;
#define DO(call) for (int r = 0; r < 15; r++) { double b = now(); for (int i = 0; i < 16384; i++) { struct op *x = &o[i]; call; } b = (now() - b) / 16384; if (b < best) best = b; }
    if (!strcmp(fn, "memcpy")) DO(cpy(x->a, x->b, x->n)) else if (!strcmp(fn, "memmove")) DO(mov(x->a, x->b, x->n)) else if (!strcmp(fn, "memset")) DO(sett(x->a, 'x', x->n)) else if (!strcmp(fn, "memcmp")) DO(sink = cmp(x->a, x->b, x->n)) else if (!strcmp(fn, "memchr")) DO(sink = (long)chr(x->a, 'y', x->n)) else if (!strcmp(fn, "strlen")) DO(sink = len(x->a)) else if (!strcmp(fn, "strcmp")) DO(sink = scmp(x->a, x->b)) else if (!strcmp(fn, "strncmp")) DO(sink = sncmp(x->a, x->b, x->n)) else if (!strcmp(fn, "strcpy")) DO(scpy(x->a, x->b)) else if (!strcmp(fn, "strchr")) DO(sink = (long)schr(x->a, 'y'))
    printf("%s\t%.3f\n", name, best);
  }
}
