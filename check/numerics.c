/* exp, log, pow, sin, cos, atan, atan2, sqrt: how far from the correctly rounded value, by long double. */
#include <errno.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long long s; static unsigned long long r64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static double rd(int k) { union { unsigned long long u; double d; } v; v.u = r64(); switch (k % 4) { case 0: return v.d; case 1: return (double)(long long)v.u / 9.3e17; case 2: return (double)(long long)v.u / 1.3e16; default: v.u = (v.u & 0x800fffffffffffffull) | (1023 - 30 + v.u % 61 << 52); return v.d; } }
int main(int c, char **v) {
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]) * 1000; static const double sp[] = {0, -0.0, 1, -1, 2, -2, 0.5, -0.5, 3, -3, INFINITY, -INFINITY, NAN, 5e-324, -5e-324, 1.7976931348623157e308, 745.2, -745.2, 709.79, 1e300, 1e-300, 1e22, 6381956970095103.0 * 0x1p797};
  int m = sizeof sp / sizeof *sp; for (int i = 0; i < m; i++) { double x = sp[i]; for (int f = 0; f < 6; f++) { errno = 0; double r = f == 0 ? exp(x) : f == 1 ? log(x) : f == 2 ? sin(x) : f == 3 ? cos(x) : f == 4 ? atan(x) : sqrt(x); if (r != r) printf("nan %d ", errno); else printf("%.13g %d ", r, errno); } for (int j = 0; j < m; j++) { errno = 0; double p = pow(x, sp[j]); int e = errno; double a = atan2(x, sp[j]); if (p != p) printf("nan %d", e); else printf("%.12g %d", p, e); if (a != a) printf(" nan,"); else printf(" %.13g,", a); } puts(""); }
  if (c > 4) { double w[8] = {0}; long off[8] = {0}; char *names[] = {"exp", "log", "sin", "cos", "atan", "pow", "atan2", "sqrt"}; for (long i = 0; i < n; i++) for (int f = 0; f < 8; f++) { double x = rd(i), y = rd(i >> 2); if (f == 5) x = fabs(x), y = fabs(x) > 1e30 || fabs(x) < 1e-30 ? y / 100 : y; double r = f == 0 ? exp(x) : f == 1 ? log(x) : f == 2 ? sin(x) : f == 3 ? cos(x) : f == 4 ? atan(x) : f == 5 ? pow(x, y) : f == 6 ? atan2(x, y) : sqrt(x); fwrite(&r, 8, 1, stdout); } }
  return 0;
}
