/* Mathematics: special values with their error numbers, then raw results for check/ulp.sh to compare. */
#include <errno.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long long s; static unsigned long long r64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static double rd(int k) { union { unsigned long long u; double d; } v; v.u = r64(); switch (k % 4) { case 0: return v.d; case 1: return (double)(long long)v.u / 9.3e17; case 2: return (double)(long long)v.u / 1.3e16; default: v.u = (v.u & 0x800fffffffffffffull) | (1023 - 30 + v.u % 61 << 52); return v.d; } }
typedef double one(double), two(double, double); static one *volatile const f1[] = {exp, log, sin, cos, atan, sqrt, log2, log10, tan, asin, acos, ceil, floor, trunc, round, rint, nearbyint}; static two *volatile const f2[] = {pow, atan2, fmod};
static const char *names[] = {"exp", "log", "sin", "cos", "atan", "sqrt", "log2", "log10", "tan", "asin", "acos", "ceil", "floor", "trunc", "round", "rint", "nearbyint", "pow", "atan2", "fmod"};
#define N1 (int)(sizeof f1 / sizeof *f1)
#define N2 (int)(sizeof f2 / sizeof *f2)
static void show(double r) { if (r != r) printf("nan %d ", errno); else printf("%.13g %d ", r, errno); }
int main(int c, char **v) {
  if (c < 2) { for (int i = 0; i < N1 + N2; i++) puts(names[i]); return 0; }
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]) * 1000; static const double sp[] = {0, -0.0, 1, -1, 2, -2, 0.5, -0.5, 3, -3, 2.5, -1.5, 0.49999999999999994, 4503599627370495.5, INFINITY, -INFINITY, NAN, 5e-324, -5e-324, 1.7976931348623157e308, 745.2, -745.2, 709.79, 1e300, 1e-300, 1e22, 6381956970095103.0 * 0x1p797};
  int m = sizeof sp / sizeof *sp; for (int i = 0; i < m; i++) { double x = sp[i]; for (int f = 0; f < N1; f++) { errno = 0; show(f1[f](x)); } for (int j = 0; j < m; j++) for (int f = 0; f < N2; f++) { errno = 0; show(f2[f](x, sp[j])); } puts(""); }
  /* powers of two, taking apart, and whole numbers, are exact */
  for (int i = 0; i < 20000; i++) { double x = i < m ? sp[i] : rd(i), w = 0; int e = 0, p = (int)(r64() % 2300) - 1150; double q = frexp(x, &e); if (x - x != 0) e = 0; errno = 0; double l = ldexp(x, p); int er = errno; double z = modf(x, &w); printf("%a %d %a %d %a %a %a", q, e, l, er, z, w, scalbn(x, i % 40 - 20)); if (fabs(x) < 9e18) printf(" %ld %ld %lld", lrint(x), lround(x), llround(x)); if (i % 16 == 0) puts(""); }
  puts("\nEND"); if (c > 4) for (long i = 0; i < n; i++) { double x = rd(i), y = rd(i >> 2), g = fabs(x) > 1e30 || fabs(x) < 1e-30 ? y / 100 : y, r; for (int f = 0; f < N1; f++) r = f1[f](x), fwrite(&r, 8, 1, stdout); for (int f = 0; f < N2; f++) r = f ? f2[f](x, y) : pow(fabs(x), g), fwrite(&r, 8, 1, stdout); }
  return 0;
}
