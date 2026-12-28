/* Prints and reads random numbers in random formats. The same object runs on two libraries. */
#define _GNU_SOURCE
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long long s;
static unsigned long long r64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static unsigned rnd(unsigned n) { return (r64() >> 33) % n; }
static double rd(void) {
  union { unsigned long long u; double d; } v;
  switch (rnd(8)) {
    case 0: v.u = r64(); return v.d;
    case 1: return (double)(long long)r64() / (1 << rnd(30));
    case 2: return rnd(100000) / 1000.0;
    case 3: return rnd(1000) + 0.5;
    case 4: v.u = r64() >> (12 + rnd(52)); return v.d;
    case 5: return (int)rnd(2000) - 1000;
    case 6: { static const double t[] = {0, -0.0, 1.0 / 0.0, -1.0 / 0.0, 1e22, 1e23, 5e-324, 1.7976931348623157e308, 0.1, 9.5, 99.5, 999999.5, 0.0001, 0.00001, 123456, 1234567}; return t[rnd(16)]; }
    default: return (rnd(20001) - 10000.0) / 100 * (rnd(3) ? 1 : 1e10);
  }
}
static void fmt(char *f, const char *len, const char *convs) {
  *f++ = '%'; for (const char *x = "-+ #0"; *x; x++) if (!rnd(4)) *f++ = *x;
  if (rnd(2)) f += sprintf(f, "%d", rnd(30)); if (rnd(2)) f += sprintf(f, ".%d", rnd(rnd(10) ? 20 : 400));
  f = stpcpy(f, len); *f++ = convs[rnd(strlen(convs))]; *f = 0;
}
/* glibc 2.39 prints %#g of 999999.5 as "1.e+06": when rounding reaches the next power of ten it loses
   the zeros that # asks for. The standard's answer is 1.00000e+06, and ours. */
static int quirk(const char *f, long double d) {
  if (!strchr(f, '#') || (f[strlen(f) - 1] | 32) != 'g' || d == 0 || d - d != 0) return 0;
  const char *q = strchr(f, '.'); int p = q ? atoi(q + 1) : 6; if (p < 1) p = 1; char t[1000]; snprintf(t, sizeof t, "%.*Le", p - 1, d < 0 ? -d : d);
  char *x = t + 1; if (*t != '1') return 0; while (*x == '.' || *x == '0') x++; return *x == 'e' && strtold(t, 0) > (d < 0 ? -d : d);
}
static int cmp(const void *a, const void *b) { int x = *(const int *)a, y = *(const int *)b; return x / 8 < y / 8 ? -1 : x / 8 > y / 8; }
/* the generator's numbers are what programs keep, with tables of every size */
static void seeds(unsigned q) {
  static const unsigned z[] = {0, 1, 2, 12345, 0x7fffffff, 0x80000000u, 0xffffffffu}; static const int size[] = {8, 31, 32, 64, 100, 128, 256, 300}; static int t[8][80];
  for (int i = 0; i < 9; i++) { unsigned v = i < 7 ? z[i] : q * 2654435761u + i; srandom(v); for (int k = 0; k < 100; k++) printf("%ld ", random()); srand(v); for (int k = 0; k < 40; k++) printf("%d ", rand()); puts(""); }
  char *old = initstate(q, (char *)t[0], 8); for (int k = 1; k < 8; k++) { char *p = initstate(q + k, (char *)t[k], size[k]); printf("%d ", p == (char *)t[k - 1]); for (int j = 0; j < 80; j++) printf("%ld ", random()); }
  for (int k = 0; k < 24; k++) { setstate((char *)t[k * 5 % 8]); printf("%ld %ld ", random(), random()); if (k == 9) srandom(7); } setstate(old); printf("%ld\n", random());
}
int main(int c, char **v) { seeds(atoi(v[1]));
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]); static char f[64], b[12000]; char *e;
  /* After the first 19 digits, a single nonzero digit can still break a tie. */
  static const char *ties[] = {
    "9007199254740992.9999999999999999999999", "9007199254740993.0000000000000000000",
    "9007199254740993.0000000000100000000!", "-9007199254740993.00000000000000000001",
    "900719925474099300000000000.000e-11", "900719925474099300000000000.001e-11",
    "9007199254740993.00000000000.1", "9007199254740993.00000000000e+", 0};
  for (int i = 0; ties[i]; i++) {
    errno = 0; double x = strtod(ties[i], &e); int err = errno;
    printf("tie %a %d %d\n", x, (int)(e - ties[i]), err);
  }
  static const char *il[] = {"hh", "h", "", "l", "ll", "z", "j", "t"};
  for (long i = 0; i < n; i++) {
    double d = rd(); fmt(f, "", "eEfFgGaA"); int k = quirk(f, d) ? strcpy(b, "skip"), 0 : snprintf(b, sizeof b, f, d); printf("%s|%d|%s\n", f, k, b);
    if (!rnd(4)) { long double l = rnd(2) ? d : (long double)d / 3; if (!rnd(6)) l = l * l * l * l; fmt(f, "L", "eEfFgGaA"); k = rnd(3) ? sizeof b : rnd(40); k = quirk(f, l) ? strcpy(b, "skip"), 0 : snprintf(b, k, f, l); printf("%s|%d|%s\n", f, k, b); }
    int q = rnd(8); unsigned long long u = r64() >> rnd(64); fmt(f, il[q], "diuxXob");
    if (f[strlen(f) - 1] != 'b' || q >= 0) { if (q >= 3) k = snprintf(b, 60, f, u); else k = snprintf(b, 60, f, (int)u); printf("%s|%d|%s\n", f, k, b); }
    char w[20]; int wl = rnd(12); for (int j = 0; j < wl; j++) w[j] = 'a' + rnd(26); w[wl] = 0; fmt(f, "", "s"); k = snprintf(b, sizeof b, f, w); printf("%s|%d|%s\n", f, k, b);
    if (!rnd(16)) { k = snprintf(b, sizeof b, "%3$*1$.*2$f %4$s %3$g %5$d %%", rnd(20), rnd(9), d, w, k); printf("%d %s\n", k, b); printf("[%p][%p][%c][%5c][%-5c]\n", (void *)0, (void *)(u | 1), 'x', 'y', 'z'); }
    /* reading back, and reading digits nobody would print */
    snprintf(b, sizeof b, rnd(2) ? "%.17g" : "%a", d); double x = strtod(b, &e); printf("%a %d ", x, (int)(e - b));
    int dn = 1 + rnd(rnd(5) ? 25 : 900), p = 0; if (rnd(4) == 0) b[p++] = '-'; int dot = rnd(dn + 2); for (int j = 0; j < dn; j++) { if (j == dot) b[p++] = '.'; b[p++] = '0' + (rnd(3) ? rnd(10) : 0); }
    if (rnd(3)) p += sprintf(b + p, "%c%d", rnd(2) ? 'e' : 'E', (int)rnd(rnd(4) ? 60 : 800) - (rnd(4) ? 30 : 400)); if (!rnd(9)) p += sprintf(b + p, "zz"); b[p] = 0;
    errno = 0; x = strtod(b, &e); printf("%a %d %d ", x, (int)(e - b), errno); errno = 0; float g = strtof(b, &e); printf("%a %d ", g, errno); errno = 0; long double l = strtold(b, &e); printf("%La %d\n", l, errno);
    /* halfway cases: a double and the next, and the middle between them, in full */
    if (!rnd(4)) { union { unsigned long long u; double d; } z; z.u = r64() >> 2 & 0x7fefffffffffffffull; if (rnd(2)) z.u = 0x3ff0000000000000ull + (r64() >> 9 >> rnd(40)) + ((long)rnd(100) - 50 << 52); long double m = z.d; z.u++; m = m / 2 + (long double)z.d / 2; snprintf(b, sizeof b, "%.1100Lg", m); x = strtod(b, 0); printf("half %a", x); strcat(b, strchr(b, 'e') || !strchr(b, '.') ? "" : "0000001"); printf(" %a\n", strtod(b, 0)); }
    int base = rnd(4) ? (int[]){10, 16, 0, 8}[rnd(4)] : 2 + rnd(35); p = 0; while (!rnd(4)) b[p++] = " \t\n"[rnd(3)]; if (!rnd(3)) b[p++] = "+-"[rnd(2)]; if (!rnd(3)) p += sprintf(b + p, "0%s", rnd(2) ? "x" : ""); int nd = rnd(24); for (int j = 0; j < nd; j++) b[p++] = "0123456789abcdefXyZ"[rnd(rnd(6) ? 10 : 19)]; b[p] = 0;
    errno = 0; long sl = strtol(b, &e, base); printf("%ld %d %d ", sl, (int)(e - b), errno); errno = 0; unsigned long ul = strtoul(b, &e, base); printf("%lu %d %d %d\n", ul, (int)(e - b), errno, atoi(b));
    if (!rnd(20)) { int a[300], m = rnd(300); for (int j = 0; j < m; j++) a[j] = rnd(400); qsort(a, m, sizeof *a, cmp); struct { int k; char pad[60]; } big[60]; int bm = rnd(60); for (int j = 0; j < bm; j++) big[j].k = rnd(200), big[j].pad[5] = j; qsort(big, bm, sizeof *big, cmp); for (int j = 0; j < m; j++) printf("%d ", a[j]); for (int j = 0; j < bm; j++) printf("%d:%d ", big[j].k, big[j].pad[5]); puts(""); int key = rnd(400); int *h = bsearch(&key, a, m, sizeof *a, cmp); printf("%d\n", h ? *h / 8 == key / 8 : -1); }
  }
  for (int i = -2; i < 140; i++) printf("%s\n%s\n", strerror(i), strsignal(i)); errno = ENOENT; printf("%m\n"); return ferror(stdout);
}
