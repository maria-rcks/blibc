/* Mathematics on real numbers, in three parts, for check/reals.sh:
     reals special          every function on every special value, in all four rounding modes, with errno and flags, as text
     reals raw N SEED PART  answers for N random arguments of each function, as raw long doubles
   and, compiled with -DJUDGE and MPFR: judge N SEED PART FILE... prints how far each file's answers are from the truth. */
#define _GNU_SOURCE
#include <errno.h>
#include <fenv.h>
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "reals.h"
typedef float F; typedef double D; typedef long double L;
/* functions a library may lack are weak, and left out if they are missing */
#ifdef WEAK
#define MAY(n, r, ...) extern r n(__VA_ARGS__) __attribute__((weak));
#else
#define MAY(n, r, ...) extern r n(__VA_ARGS__);
#endif
#define O(n, m, ...) MAY(n##f, F, F) MAY(n, D, D) MAY(n##l, L, L)
#define W(n, m, ...) MAY(n##f, F, F, F) MAY(n, D, D, D) MAY(n##l, L, L, L)
#define X1(n) O(n, 0)
#define X2(n) W(n, 0)
#undef fpclassify
#undef isnan
#undef isinf
#define ISINF(x) (__builtin_isinf_sign(x) != 0)
#ifndef JUDGE
TRUE1 TRUEB TRUE2 EXACT1 EXACT2
#endif
#undef O
#undef W
#undef X1
#undef X2
enum { Tf, Td, Tl };
struct one { const char *name; void *f[3]; L lo[3], hi[3], ylo[3], yhi[3]; int two; };
#ifdef JUDGE
#include <mpfr.h>
typedef int m1(mpfr_t, const mpfr_t, mpfr_rnd_t); typedef int m2(mpfr_t, const mpfr_t, const mpfr_t, mpfr_rnd_t);
static int true_lgamma(mpfr_t r, const mpfr_t x, mpfr_rnd_t d) { int s; return mpfr_lgamma(r, &s, x, d); }
#define P(n, m) {(void *)m, (void *)m, (void *)m}
#else
#define P(n, m) {(void *)n##f, (void *)n, (void *)n##l}
#endif
#define R(a, b, c, d, e, f) {a, c, e}, {b, d, f}
#define O(n, m, ...) {#n, P(n, m), R(__VA_ARGS__), {0}, {0}, 0},
#define W(n, m, a, b, c, d, e, f, ...) {#n, P(n, m), R(a, b, c, d, e, f), R(__VA_ARGS__), 1},
#define W_(...) W(__VA_ARGS__)
static const struct one known[] = {
#undef W
#define W(n, m, ...) W2(n, m, __VA_ARGS__)
#define W2(n, m, a, b, c, d, e, f, g, h, i, j, k, l) {#n, P(n, m), R(a, b, c, d, e, f), R(g, h, i, j, k, l), 1},
  TRUE1 TRUEB TRUE2 };
#define KNOWN (int)(sizeof known / sizeof *known)
static uint64_t s; static uint64_t r64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static L unit(void) { return (L)r64() / 0x1p64L; }
/* a number of the range: evenly, by exponent, or close to a whole number */
static L pick(L lo, L hi, int t) {
  L v, m = fabsl(lo) > fabsl(hi) ? fabsl(lo) : fabsl(hi);
  for (;;) { switch (r64() & 3) {
      case 0: case 1: v = hi > 1e30L ? unit() * 40 - (lo < 0 ? 20 : 0) + (lo > 0 ? lo : 0) : lo + (hi - lo) * unit(); break;
      case 2: v = scalbnl(1 + unit(), (int)((r64() >> 8) % (hi > 1e30L ? 2 * ilogbl(hi) : 40 + ilogbl(m))) - (hi > 1e30L ? ilogbl(hi) : 38)); if (v > m) continue; if (lo < 0 && (r64() & 256)) v = -v; break;
      default: v = nearbyintl(lo > -1e30L && hi < 1e30L ? lo + (hi - lo) * unit() : unit() * 20) + scalbnl(unit() - 0.5L, -(int)(r64() % 30)); }
    v = t == Tf ? (F)v : t == Td ? (D)v : v; if (v >= lo && v <= hi && v == v) return v; } }
#ifndef JUDGE
struct ex { const char *name; void *f[3]; int two; };
static const struct ex exact[] = {
#define X1(n) {#n, P(n, 0), 0},
#define X2(n) {#n, P(n, 0), 1},
  EXACT1 EXACT2 };
static L call(void *f, int t, int two, L x, L y) {
  if (two) return t == Tf ? ((F(*)(F, F))f)(x, y) : t == Td ? ((D(*)(D, D))f)(x, y) : ((L(*)(L, L))f)(x, y);
  return t == Tf ? ((F(*)(F))f)(x) : t == Td ? ((D(*)(D))f)(x) : ((L(*)(L))f)(x); }
static const char *tn[] = {"f", "", "l"}; static int mode; static const char *mn = "NZUD"; static const int mv[] = {FE_TONEAREST, FE_TOWARDZERO, FE_UPWARD, FE_DOWNWARD};
static void bits(L x) { if (x != x) printf("nan"); else printf("%La", x); }
static void after(void) { int e = fetestexcept(FE_ALL_EXCEPT), n = errno; fesetround(FE_TONEAREST); printf(" errno %d flags %s%s%s%s\n", n, e & FE_INVALID ? "I" : "", e & FE_DIVBYZERO ? "Z" : "", e & FE_OVERFLOW ? "O" : "", e & FE_UNDERFLOW ? "U" : ""); }
static void before(void) { errno = 0; fesetround(mv[mode]); feclearexcept(FE_ALL_EXCEPT); }
static L sp[] = {0, -0.0, 1, -1, 2, -2, 0.5, -0.5, 3, -3, 2.5, -1.5, 1.5, 4, -4, 10, 0.3, -7.25, INFINITY, -INFINITY, NAN, 0, 0, 0, 0, 0, 0, 0, 0, 1e6, -1e6, 1e10, 100, -100, 1000, -1000, 0x1p-30, -0x1p-30, 0x1p-70, 0x1p31, 0x1p53, 0x1p63, -0x1p63, 0x1p64, 0x1.fffffep-2, 0x1.8p-10};
#define NS (int)(sizeof sp / sizeof *sp)
static void values(int t) { static const L tiny[] = {FLT_TRUE_MIN, DBL_TRUE_MIN, LDBL_TRUE_MIN}, low[] = {FLT_MIN, DBL_MIN, LDBL_MIN}, top[] = {FLT_MAX, DBL_MAX, LDBL_MAX}, eps[] = {FLT_EPSILON, DBL_EPSILON, LDBL_EPSILON};
  sp[21] = tiny[t]; sp[22] = -tiny[t]; sp[23] = low[t]; sp[24] = low[t] - tiny[t]; sp[25] = top[t]; sp[26] = -top[t]; sp[27] = 1 + eps[t]; sp[28] = 1 - eps[t] / 2; }
static void run(const char *n, void *const *f, int two) { for (int t = 0; t < 3; t++) { if (!f[t]) { printf("missing %s%s\n", n, tn[t]); continue; } values(t);
    for (mode = 0; mode < 4; mode++) for (int i = 0; i < NS; i++) for (int j = 0; j < (two ? NS : 1); j++) { volatile L x = sp[i], y = sp[j]; before(); volatile L r = call(f[t], t, two, x, y); printf("%s%s %c ", n, tn[t], mn[mode]); bits(x); if (two) { putchar(' '); bits(y); } printf(" = "); fesetround(FE_TONEAREST); bits(r); after(); } } }
/* the shapes that are no list: with whole numbers, through pointers, and to another type */
#define EACH(...) do { for (mode = 0; mode < 4; mode++) for (int i = 0; i < NS; i++) { __VA_ARGS__ } } while (0)
#define INTO(name, T, t, R, fmt) MAY(name, R, T) static void do_##name(void) { if (!name) { puts("missing " #name); return; } values(t); EACH(T x = sp[i]; before(); R r = name(x); printf(#name " %c ", mn[mode]); bits(x); printf(" = " fmt, strncmp(#name, "isnan", 5) ? r : r != 0); after();); }
#define INTO3(n, R, fmt) INTO(n##f, F, Tf, R, fmt) INTO(n, D, Td, R, fmt) INTO(n##l, L, Tl, R, fmt)
#define WITH(name, T, t, I) MAY(name, T, T, I) static void do_##name(void) { static const long n[] = {0, 1, -1, 2, 3, -3, 10, -10, 100, 1000, -1000, -1074, -1100, 2000, 17000, -17000, 40000, -40000, 2147483647, -2147483647 - 1}; if (!name) { puts("missing " #name); return; } values(t); \
  EACH(for (int j = 0; j < 20; j++) { T x = sp[i]; before(); T r = name(x, n[j]); printf(#name " %c ", mn[mode]); bits(x); printf(" %ld = ", n[j]); fesetround(0); bits(r); after(); }); }
#define WITH3(n, I) WITH(n##f, F, Tf, I) WITH(n, D, Td, I) WITH(n##l, L, Tl, I)
#define SPLIT(name, T, t, I, show) MAY(name, T, T, I *) static void do_##name(void) { if (!name) { puts("missing " #name); return; } values(t); EACH(T x = sp[i]; I p = 77; before(); T r = name(x, &p); printf(#name " %c ", mn[mode]); bits(x); printf(" = "); fesetround(0); bits(r); printf(" , "); if (x - x == 0 || sizeof(I) > 4) bits(p); after();); }
#define NARROW(name, R, T, t) MAY(name, R, T, T) static void do_##name(void) { if (!name) { puts("missing " #name); return; } values(t); EACH(for (int j = 0; j < NS; j++) { T x = sp[i], y = sp[j]; before(); R r = name(x, y); printf(#name " %c ", mn[mode]); bits(x); putchar(' '); bits(y); printf(" = "); fesetround(0); bits(r); after(); }); }
#define QUOT(name, T, t) MAY(name, T, T, T, int *) static void do_##name(void) { if (!name) { puts("missing " #name); return; } values(t); EACH(for (int j = 0; j < NS; j++) { T x = sp[i], y = sp[j]; int q = 0; before(); T r = name(x, y, &q); printf(#name " %c ", mn[mode]); bits(x); putchar(' '); bits(y); printf(" = "); fesetround(0); bits(r); if (r == r) printf(" , %d", q & 7 ? (q < 0 ? -(-(unsigned)q & 7) : q & 7) : 0); after(); }); }
#define THREE(name, R, T, t) MAY(name, R, T, T, T) static void do_##name(void) { if (!name) { puts("missing " #name); return; } values(t); static const signed char k[] = {0, 1, 2, 5, 8, 11, 18, 19, 20, 21, 23, 25, 26, 27, 28}; EACH(if (i % 2) continue; for (int j = 0; j < 15; j++) for (int l = 0; l < 15; l++) { T x = sp[i], y = sp[k[j]], z = sp[k[l]]; before(); R r = name(x, y, z); printf(#name " %c ", mn[mode]); bits(x); putchar(' '); bits(y); putchar(' '); bits(z); printf(" = "); fesetround(0); bits(r); after(); }); }
#define FROM(name, T, t) MAY(name, T, T, int, unsigned) static void do_##name(void) { static const unsigned w[] = {0, 1, 2, 3, 8, 32, 53, 64, 65, 200, 4000000000u}; if (!name) { puts("missing " #name); return; } values(t); EACH(for (int h = 0; h < 5; h++) for (int j = 0; j < 11; j++) { T x = sp[i]; before(); T r = name(x, h, w[j]); int in = fetestexcept(FE_INEXACT) != 0; printf(#name " %c ", mn[mode]); bits(x); printf(" %d %u = ", h, w[j]); fesetround(0); bits(r); printf("%s", in ? " X" : ""); after(); }); }
#define FROM3(n) FROM(n##f, F, Tf) FROM(n, D, Td) FROM(n##l, L, Tl)
#define OTHER INTO3_(lrint) INTO3_(lround) INTO3_(llrint) INTO3_(llround) INTO3_(ilogb) INTO3_(llogb) INTO3_(__fpclassify) INTO3_(isnan) INTO3_(isinf) INTO3_(finite) INTO3_(__issignaling) WITH3_(scalbn) WITH3_(ldexp) WITH3_(scalbln) WITH3_(compoundn) WITH3_(pown) WITH3_(rootn) \
  S_(frexpf) S_(frexp) S_(frexpl) S_(modff) S_(modf) S_(modfl) S_(fadd) S_(faddl) S_(daddl) S_(fsub) S_(fsubl) S_(dsubl) S_(fmul) S_(fmull) S_(dmull) S_(fdiv) S_(fdivl) S_(ddivl) S_(remquof) S_(remquo) S_(remquol) S_(fmaf) S_(fma) S_(fmal) S_(ffma) S_(ffmal) S_(dfmal) \
  S_(fromfpf) S_(fromfp) S_(fromfpl) S_(fromfpxf) S_(fromfpx) S_(fromfpxl) S_(ufromfpf) S_(ufromfp) S_(ufromfpl) S_(ufromfpxf) S_(ufromfpx) S_(ufromfpxl) S_(nexttowardf) S_(nexttoward) S_(fsqrt) S_(fsqrtl) S_(dsqrtl) S_(lgammaf_r) S_(lgamma_r) S_(lgammal_r)
INTO3(lrint, long, "%ld") INTO3(lround, long, "%ld") INTO3(llrint, long long, "%lld") INTO3(llround, long long, "%lld") INTO3(ilogb, int, "%d") INTO3(llogb, long, "%ld") INTO3(__fpclassify, int, "%d") INTO3(isnan, int, "%d") INTO3(isinf, int, "%d") INTO3(finite, int, "%d") INTO3(__issignaling, int, "%d")
WITH3(scalbn, int) WITH3(ldexp, int) WITH3(scalbln, long) WITH3(compoundn, long long) WITH3(pown, long long) WITH3(rootn, long long)
SPLIT(frexpf, F, Tf, int, ) SPLIT(frexp, D, Td, int, ) SPLIT(frexpl, L, Tl, int, ) SPLIT(modff, F, Tf, F, ) SPLIT(modf, D, Td, D, ) SPLIT(modfl, L, Tl, L, ) SPLIT(lgammaf_r, F, Tf, int, ) SPLIT(lgamma_r, D, Td, int, ) SPLIT(lgammal_r, L, Tl, int, )
NARROW(fadd, F, D, Td) NARROW(faddl, F, L, Tl) NARROW(daddl, D, L, Tl) NARROW(fsub, F, D, Td) NARROW(fsubl, F, L, Tl) NARROW(dsubl, D, L, Tl) NARROW(fmul, F, D, Td) NARROW(fmull, F, L, Tl) NARROW(dmull, D, L, Tl) NARROW(fdiv, F, D, Td) NARROW(fdivl, F, L, Tl) NARROW(ddivl, D, L, Tl)
QUOT(remquof, F, Tf) QUOT(remquo, D, Td) QUOT(remquol, L, Tl) THREE(fmaf, F, F, Tf) THREE(fma, D, D, Td) THREE(fmal, L, L, Tl) THREE(ffma, F, D, Td) THREE(ffmal, F, L, Tl) THREE(dfmal, D, L, Tl)
FROM3(fromfp) FROM3(fromfpx) FROM3(ufromfp) FROM3(ufromfpx) INTO(fsqrt, D, Td, F, "%a") INTO(fsqrtl, L, Tl, F, "%a") INTO(dsqrtl, L, Tl, D, "%a")
#define TOWARD(name, T, t) MAY(name, T, T, L) static void do_##name(void) { if (!name) { puts("missing " #name); return; } values(t); EACH(for (int j = 0; j < NS; j++) { T x = sp[i]; L y = sp[j]; before(); T r = name(x, y); printf(#name " %c ", mn[mode]); bits(x); putchar(' '); bits(y); printf(" = "); fesetround(0); bits(r); after(); }); }
TOWARD(nexttowardf, F, Tf) TOWARD(nexttoward, D, Td)
static const struct { const char *name; void (*go)(void); } other[] = {
#define S_(n) {#n, do_##n},
#define INTO3_(n) S_(n##f) S_(n) S_(n##l)
#define WITH3_(n) INTO3_(n)
  OTHER };
/* exact functions on random numbers, where a sum of all answers is enough to see a difference */
static void many(long n) { for (int k = 0; k < (int)(sizeof exact / sizeof *exact); k++) for (int t = 0; t < 3; t++) { if (!exact[k].f[t]) continue; uint64_t sum[3] = {0}; s = 7 + k; for (long i = 0; i < n; i++) { L x = scalbnl(unit() - 0.5L, (int)(r64() % 150) - 40), y = i % 2 ? x * (0.5L + unit()) : scalbnl(unit() - 0.5L, (int)(r64() % 150) - 40); x = t == Tf ? (F)x : t == Td ? (D)x : x; y = t == Tf ? (F)y : t == Td ? (D)y : y; if (!strcmp(exact[k].name, "scalb")) y = (int)(r64() % 200) - 100;
        L r = call(exact[k].f[t], t, exact[k].two, x, y); uint64_t b[2] = {0}; if (r == r) memcpy(b, &r, 10); sum[i % 3] = (sum[i % 3] ^ b[0] ^ b[1] << 40) * 0x9e3779b97f4a7c15ull + (sum[i % 3] >> 29); }
      printf("many %s%s %llx %llx %llx\n", exact[k].name, tn[t], (long long)sum[0], (long long)sum[1], (long long)sum[2]); } }
int main(int c, char **v) {
  if (c < 2) { for (int k = 0; k < KNOWN; k++) puts(known[k].name); for (int k = 0; k < (int)(sizeof exact / sizeof *exact); k++) puts(exact[k].name); for (int k = 0; k < (int)(sizeof other / sizeof *other); k++) puts(other[k].name); return 0; }
  if (!strcmp(v[1], "special")) { const char *only = v[2]; for (int k = 0; k < KNOWN; k++) if (!only || !strcmp(only, known[k].name)) run(known[k].name, known[k].f, known[k].two); for (int k = 0; k < (int)(sizeof exact / sizeof *exact); k++) if (!only || !strcmp(only, exact[k].name)) run(exact[k].name, exact[k].f, exact[k].two); for (int k = 0; k < (int)(sizeof other / sizeof *other); k++) if (!only || !strcmp(only, other[k].name)) other[k].go(); return 0; }
  if (!strcmp(v[1], "many")) { many(atol(v[2])); return 0; }
  long n = atol(v[2]); int part = atoi(v[4]);
  for (int k = part / 3; k == part / 3; k++) { int t = part % 3; const struct one *o = &known[k]; if (!o->f[t]) return 3; s = strtoull(v[3], 0, 10) * 0x9e3779b97f4a7c15ull + part; for (long i = 0; i < n; i++) { L x = pick(o->lo[t], o->hi[t], t), y = o->two ? pick(o->ylo[t], o->yhi[t], t) : 0; L r = call(o->f[t], t, o->two, x, y); char b[16] = {0}; memcpy(b, &r, 10); fwrite(b, 16, 1, stdout); } }
  return 0; }
#else
int main(int c, char **v) { long n = atol(v[1]); int part = atoi(v[3]), t = part % 3, k = part / 3; if (k >= KNOWN) return 1; const struct one *o = &known[k];
  static const int prec[] = {24, 53, 64}, low[] = {-149, -1074, -16445}, topx[] = {128, 1024, 16384}; mpfr_set_emin(-50000); mpfr_set_emax(50000); mpfr_t a, b, r, d; mpfr_inits2(64, a, b, (mpfr_ptr)0); mpfr_init2(r, 160); mpfr_init2(d, 160);
  L *in[8]; double worst[8] = {0}; L at[8][2]; long off[8] = {0}; int files = c - 4; long have[8] = {0}; for (int f = 0; f < files; f++) { in[f] = calloc(n, 16); FILE *h = fopen(v[4 + f], "rb"); if (h) have[f] = fread(in[f], 16, n, h), fclose(h); }
  s = strtoull(v[2], 0, 10) * 0x9e3779b97f4a7c15ull + part;
  for (long i = 0; i < n; i++) { L x = pick(o->lo[t], o->hi[t], t), y = o->two ? pick(o->ylo[t], o->yhi[t], t) : 0; mpfr_set_ld(a, x, 0); mpfr_set_ld(b, y, 0); if (o->two) ((m2 *)o->f[t])(r, a, b, 0); else ((m1 *)o->f[t])(r, a, 0);
    for (int f = 0; f < files; f++) { if (have[f] < n) continue; L g = in[f][i]; double e; if (mpfr_nan_p(r)) e = g != g ? 0 : INFINITY; else if (g != g) e = INFINITY; else if (mpfr_inf_p(r) || mpfr_get_exp(r) > topx[t]) e = ISINF(g) ? 0 : INFINITY; else if (mpfr_zero_p(r)) e = g == 0 ? 0 : INFINITY; else {
        if (ISINF(g)) g = copysignl(scalbnl(1, topx[t] - 1), g), mpfr_div_2ui(d, r, 1, 0), mpfr_sub_d(d, d, 0, 0), mpfr_set_ld(d, g, 0), mpfr_mul_2ui(d, d, 1, 0), mpfr_sub(d, d, r, 0); else mpfr_set_ld(d, g, 0), mpfr_sub(d, d, r, 0);
        long u = mpfr_get_exp(r) - prec[t]; if (u < low[t]) u = low[t]; mpfr_mul_2si(d, d, -u, 0); e = fabs(mpfr_get_d(d, 0)); }
      if (e > 0.5) off[f]++; if (e > worst[f]) worst[f] = e, at[f][0] = x, at[f][1] = y; } }
  printf("%s%s", o->name, t == Tf ? "f" : t == Tl ? "l" : ""); for (int f = 0; f < files; f++) if (have[f] < n) printf("\t-\t-"); else printf("\t%.3f\t%.3f", worst[f], 100.0 * off[f] / n); if (have[0] >= n) { printf("\t%La", at[0][0]); if (o->two) printf(" %La", at[0][1]); } puts(""); return 0; }
#endif
