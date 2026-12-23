/* Nanoseconds a call for each function of check/reals.h, best of nine batches, on 1,024 arguments a program would use.
   usage: reals [NAMES...]. Prints name and time; a function the library lacks is left out. */
#define _GNU_SOURCE
#include <float.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include "../check/reals.h"
typedef float F; typedef double D; typedef long double L;
#define MAY(n, r, ...) extern r n(__VA_ARGS__) __attribute__((weak));
#define O(n, m, ...) MAY(n##f, F, F) MAY(n, D, D) MAY(n##l, L, L)
#define W(n, m, ...) MAY(n##f, F, F, F) MAY(n, D, D, D) MAY(n##l, L, L, L)
#define X1(n) O(n, 0)
#define X2(n) W(n, 0)
TRUE1 TRUEB TRUE2 EXACT1 EXACT2
#undef O
#undef W
#undef X1
#undef X2
struct one { const char *name; void *f[3]; L lo, hi, ylo, yhi; int two; };
#define P(n) {(void *)n##f, (void *)n, (void *)n##l}
#define O(n, m, ...) O2(n, m, __VA_ARGS__)
#define O2(n, m, a, b, c, d, e, f) {#n, P(n), a, b, 0, 0, 0},
#define W(n, m, ...) W2(n, m, __VA_ARGS__)
#define W2(n, m, a, b, c, d, e, f, g, h, i, j, k, l) {#n, P(n), a, b, g, h, 1},
#define X1(n) {#n, P(n), -30, 30, 0, 0, 0},
#define X2(n) {#n, P(n), -30, 30, -3, 3, 1},
static const struct one all[] = {TRUE1 TRUEB TRUE2 EXACT1 EXACT2};
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e9 + t.tv_nsec; }
static unsigned long long s = 88172645463325252ull; static double unit(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s >> 11) * 0x1p-53; }
#define TIME(T, X, Y) do { static T x[1024], y[1024]; T r = 0; for (int i = 0; i < 1024; i++) { x[i] = o->lo + (hi - o->lo) * unit(); y[i] = o->ylo + (o->yhi - o->ylo) * unit(); } \
  T (*volatile f1)(T) = o->f[t]; T (*volatile f2)(T, T) = o->f[t]; for (int k = 0; k < 9; k++) { double b = now(); int n = 0; do { if (o->two) for (int i = 0; i < 1024; i++) r += f2(x[i], y[i]); else for (int i = 0; i < 1024; i++) r += f1(x[i]); n++; } while (now() - b < 60000); b = (now() - b) / n / 1024; if (b < best) best = b; } sink = r; } while (0)
static volatile double sink;
int main(int c, char **v) { for (int k = 0; k < (int)(sizeof all / sizeof *all); k++) { const struct one *o = &all[k]; if (c > 1) { int in = 0; for (int i = 1; i < c; i++) in |= !strcmp(v[i], o->name); if (!in) continue; }
    double hi = o->hi > 1e6 ? 1000 : o->hi; for (int t = 0; t < 3; t++) { if (!o->f[t]) continue; double best = 1e30; if (t == 0) TIME(F, x, y); else if (t == 1) TIME(D, x, y); else TIME(L, x, y); printf("%s%s\t%.3f\n", o->name, t == 0 ? "f" : t == 2 ? "l" : "", best); } }
  return 0; }
