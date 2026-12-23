/* _Float128, and the Bessel functions of long double, beside glibc's and against the truth from MPFR and MPC. usage:
     special            special values in four rounding modes, one line each: the answer, errno, the exception flags
     raw N SEED F       N random numbers of each kind for function F, from 0, in binary: what went in and what came out
     time               nanoseconds of each function
   and with -DJUDGE:  judge OURS GLIBC   the largest error of each function, in units in the last place, and how many aren't rounded as they should be: a fifth of the
                             answers each downwards, upwards and towards 0, the others to the nearest number */
#define _GNU_SOURCE
#define __STDC_WANT_IEC_60559_TYPES_EXT__ 1
#include <complex.h>
#include <errno.h>
#include <fenv.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
typedef _Float128 Q;
#define fabsf128(x) __builtin_fabsf128(x)
/* name, kind: 1 one number, 2 two, 3 three, n a whole number and one, c a complex one, a its length, l to a long, L long double with a whole number */
#define LIST(F) F(acosf128, 1) F(acoshf128, 1) F(asinf128, 1) F(asinhf128, 1) F(atanf128, 1) F(atanhf128, 1) F(cosf128, 1) F(coshf128, 1) F(erfcf128, 1) F(expf128, 1) F(logf128, 1) F(log10f128, 1) F(sinf128, 1) F(sinhf128, 1) F(sqrtf128, 1) \
  F(tanf128, 1) F(tanhf128, 1) F(roundf128, 1) F(truncf128, 1) F(atan2f128, 2) F(copysignf128, 2) F(fmodf128, 2) F(fmaf128, 3) F(jnf128, n) F(ynf128, n) F(cabsf128, a) F(ccosf128, c) F(cexpf128, c) F(clogf128, c) F(csinf128, c) F(csqrtf128, c) F(lroundf128, l) F(jnl, L) F(ynl, L)
#define NAME(n, k) #n,
#define KIND(n, k) #k[0],
static const char *const names[] = {LIST(NAME)}, kinds[] = {LIST(KIND)};
enum { N = sizeof names / sizeof *names };
typedef struct { Q x, y, z, r, i; int f, n, way; } Row;
#ifndef JUDGE
#define DO_1(n) r->r = n(r->x)
#define DO_2(n) r->r = n(r->x, r->y)
#define DO_3(n) r->r = n(r->x, r->y, r->z)
#define DO_n(f) r->r = f(r->n, r->x)
#define DO_L(f) r->r = f(r->n, (long double)r->x)
#define DO_l(n) r->r = n(r->x)
#define DO_a(n) r->r = n(__builtin_complex(r->x, r->y))
#define DO_c(n) { _Complex _Float128 c = n(__builtin_complex(r->x, r->y)); r->r = __real__ c; r->i = __imag__ c; }
#define CASE(n, k) case __COUNTER__ - BASE: DO_##k(n); break;
static void ask(Row *r) { r->i = 0; enum { BASE = __COUNTER__ + 1 }; switch (r->f) { LIST(CASE) } }
static uint64_t s; static uint64_t rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static Q unit(void) { return ((Q)(rnd() >> 1) + (Q)(rnd() >> 1) * 0x1p-63f128) * 0x1p-63f128; }
static Q sign(void) { return rnd() >> 63 ? -1 : 1; }
static Q power(int e) { Q r = 1, b = e < 0 ? 0.5f128 : 2; for (int n = abs(e); n; n >>= 1, b *= b) if (n & 1) r *= b; return r; }
static Q any(int e) { return sign() * (1 + unit()) * power((int)(rnd() % (2 * e)) - e); }
static void show(Q x) { uint64_t w[2]; memcpy(w, &x, 16); if (x != x) printf(" nan"); else printf(" %016lx%016lx", w[1], w[0]); }
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e9 + t.tv_nsec; }
static Q pick(int f, int kind) { char k = kinds[f]; int near1 = f == 0 || f == 2 || f == 5;
  if (near1) return kind == 0 ? sign() * unit() : kind == 1 ? sign() * (1 - unit() * power(-(int)(rnd() % 100))) : any(kind == 2 ? 20 : 16000) ;
  switch (kind) { case 0: return sign() * 4 * unit(); case 1: return 1 + sign() * unit() * power(-(int)(rnd() % 100)); case 2: return sign() * unit() * (f == 7 || f == 9 || f == 13 ? 11400 : f == 8 ? 107 : k == 'c' ? 60 : 200); case 3: return any(20); default: return any(16000); } }
int main(int c, char **v) {
  Row row, *r = &row; memset(r, 0, sizeof row);
  if (c > 1 && !strcmp(v[1], "special")) { Q m = 0x1p-16382f128, d = 0x1p-16494f128, h = 0x1.ffffffffffffffffffffffffffffp16383f128;
    Q l[] = {0.0f128, -0.0f128, INFINITY, -INFINITY, NAN, 1, -1, 0.5f128, -0.5f128, 1.5f128, 2, -2, 2.5f128, 3, -3, 10, 1000, h, -h, m, -m, d, -d, 3 * d, m - d, 1e-40f128, -1e-40f128, 1e40f128, 0x1.921fb54442d18469898cc51701b8p0f128, 11356.5f128, 11357, -11356, -11400, -11515, 106.5f128, 107.5f128, 0x1p63f128, -0x1p63f128, 0x1p63f128 - 1, 1 + 0x1p-112f128, 1 - 0x1p-113f128, 0x1p112f128 + 0.5f128, 4503599627370496.5f128};
    int n = sizeof l / sizeof *l, modes[] = {FE_TONEAREST, FE_DOWNWARD, FE_UPWARD, FE_TOWARDZERO}, orders[] = {0, 1, -1, 2, -3, 40, 1000};
    for (int f = 0; f < N; f++) for (int w = 0; w < 4; w++) for (int i = 0; i < n; i++) { char k = kinds[f]; int two = k == '2' || k == '3' || k == 'c' || k == 'a', three = k == '3', whole = k == 'n' || k == 'L';
      for (int j = 0; j < (two ? n : whole ? 7 : 1); j++) for (int o = 0; o < (three ? 9 : 1); o++) { r->f = f; r->x = l[i]; r->y = two ? l[j] : 0; r->z = three ? l[o * 5 % n] : 0; r->n = whole ? orders[j] : 0;
        if (k == 'L' && r->x == r->x) { long double q = r->x; r->x = q; }
        fesetround(modes[w]); feclearexcept(FE_ALL_EXCEPT); errno = 0; ask(r); int e = errno, x = fetestexcept(FE_ALL_EXCEPT & ~2); fesetround(FE_TONEAREST);
        printf("%s %c", names[f], "NDUZ"[w]); if (whole) printf(" %d", r->n); show(r->x); if (two) show(r->y); if (three) show(r->z); printf(" ="); show(r->r); if (k == 'c') show(r->i); printf(" errno %d flags %s%s%s%s%s\n", e, x & FE_INVALID ? "I" : "", x & FE_DIVBYZERO ? "Z" : "", x & FE_OVERFLOW ? "O" : "", x & FE_UNDERFLOW ? "U" : "", x & FE_INEXACT ? "X" : ""); } }
    return 0; }
  if (c > 1 && !strcmp(v[1], "time")) { for (int f = 0; f < N; f++) { static Row t[64]; s = 5; for (int i = 0; i < 64; i++) { t[i].f = f; t[i].n = rnd() % 10; t[i].x = pick(f, 0); t[i].y = pick(f, 0); t[i].z = pick(f, 0); if (strchr("nL", kinds[f]) || f == 1 || f == 10 || f == 11 || f == 14) t[i].x = 1 + 20 * unit(); }
      double best = 1e18; for (int k = 0; k < 15; k++) { double a = now(); for (int q = 0; q < 4; q++) for (int i = 0; i < 64; i++) ask(&t[i]); a = (now() - a) / 256; if (a < best) best = a; } printf("%s\t%.0f\n", names[f], best); } return 0; }
  int n = atoi(v[2]), only = atoi(v[4]); if (only >= N) return 1; s = atoi(v[3]) * 7919 + 17 + only * 101;
  for (int f = only; f == only; f++) for (int kind = 0; kind < 5; kind++) for (int i = 0; i < n; i++) { char k = kinds[f]; r->f = f; r->x = pick(f, kind); r->y = pick(f, rnd() % 4 ? kind : rnd() % 5); r->z = pick(f, rnd() % 5); r->n = rnd() % (kind == 2 ? 150 : 12) - 3;
    if (k == '3' && rnd() % 2) r->z = -(r->x * r->y) * (1 + sign() * unit() * power(-(int)(rnd() % 113))); if (k == 'c' && kind == 1) { Q a = unit() * 6.28f128; Q w = r->x; r->x = w * cosf128(a); r->y = w * sinf128(a); }
    if (k == 'n' || k == 'L') { r->x = f == N - 1 || !strcmp(names[f], "ynf128") ? fabsf128(r->x) : r->x; if (k == 'L') r->x = (long double)r->x; } if (f == 1) r->x = 1 + fabsf128(r->x); if (f == 10 || f == 11 || f == 14) r->x = fabsf128(r->x);
    r->way = rnd() % 5; fesetround((int[]){FE_TONEAREST, FE_DOWNWARD, FE_UPWARD, FE_TOWARDZERO, FE_TONEAREST}[r->way]); ask(r); fesetround(FE_TONEAREST); fwrite(r, sizeof *r, 1, stdout); }
}
#else
#define MPFR_WANT_FLOAT128 1
#include <mpc.h>
#include <mpfr.h>
static int full(mpfr_t t) { return mpfr_regular_p(t); }
/* the error of a in units of `bits`, and whether it is the nearest */
static double off(Q a, mpfr_t t, int bits, int way, int *not) { static mpfr_t x, d; static int k; if (!k++) { mpfr_init2(x, 113); mpfr_init2(d, 60); } long e = mpfr_regular_p(t) ? mpfr_get_exp(t) : 0, u = e - bits; if (u < -16381 - bits) u = -16381 - bits;
  mpfr_set_float128(x, a, MPFR_RNDN); if (mpfr_zero_p(t)) { *not = a != 0 && fabsf128(a) > 0x1p-16494f128; return *not ? 1e9 : 0; } if (mpfr_inf_p(t)) { *not = !mpfr_inf_p(x) && mpfr_get_exp(x) != 16384; return *not ? 1e9 : 0; } if (e > 16384) { int down = way == 3 || (way == 1 && mpfr_sgn(t) > 0) || (way == 2 && mpfr_sgn(t) < 0); *not = mpfr_inf_p(x) ? down : !down || mpfr_get_exp(x) != 16384; return *not ? 1e9 : 0; } if (!mpfr_number_p(x)) { if (e == 16384) { *not = 0; return 0.5; } *not = 1; return 1e9; } if (e > 16384) return 0;
  mpfr_sub(d, x, t, MPFR_RNDA); mpfr_mul_2si(d, d, -u, MPFR_RNDA); double g = mpfr_get_d(d, MPFR_RNDA), r = fabs(g); if (way == 3) way = mpfr_sgn(t) > 0 ? 1 : 2; *not = way == 1 ? g > 0 || g < -1.0000001 : way == 2 ? g < 0 || g > 1.0000001 : r > 0.5000001; return r; }
int main(int c, char **v) {
  FILE *a = fopen(v[1], "r"), *b = fopen(v[2], "r"); Row r, g; static double worst[N][2]; static long wrong[N][2], all[N]; static Row at[N]; mpfr_t x, y, z, t, i; mpc_t p, q; int P = 400; mpfr_inits2(P, x, y, z, t, i, (mpfr_ptr)0); mpc_init2(p, P); mpc_init2(q, P);
  mpfr_set_emin(mpfr_get_emin_min()); mpfr_set_emax(mpfr_get_emax_max());
  while (fread(&r, sizeof r, 1, a) == 1 && fread(&g, sizeof g, 1, b) == 1) { char k = kinds[r.f]; const char *n = names[r.f]; 
    if (k == 'l' && fabsl((long double)r.x) > 0x1p62L) continue;
    if (memcmp(&r, &g, 48) || r.n != g.n) continue; /* what went in was rounded otherwise */
    mpfr_set_float128(x, r.x, MPFR_RNDN); mpfr_set_float128(y, r.y, MPFR_RNDN); mpfr_set_float128(z, r.z, MPFR_RNDN); mpc_set_fr_fr(p, x, y, MPC_RNDNN);
    #define IS(w, e) else if (!strcmp(n, #w)) e;
    #define ONE(w, m) IS(w##f128, mpfr_##m(t, x, MPFR_RNDN))
    #define CX(w, m) IS(w##f128, mpc_##m(q, p, MPC_RNDNN))
    if (0); ONE(acos, acos) ONE(acosh, acosh) ONE(asin, asin) ONE(asinh, asinh) ONE(atan, atan) ONE(atanh, atanh) ONE(cos, cos) ONE(cosh, cosh) ONE(erfc, erfc) ONE(exp, exp) ONE(log, log) ONE(log10, log10) ONE(sin, sin) ONE(sinh, sinh) ONE(sqrt, sqrt) ONE(tan, tan) ONE(tanh, tanh)
    IS(roundf128, mpfr_round(t, x)) IS(truncf128, mpfr_trunc(t, x)) IS(lroundf128, mpfr_round(t, x)) IS(atan2f128, mpfr_atan2(t, x, y, MPFR_RNDN)) IS(copysignf128, mpfr_copysign(t, x, y, MPFR_RNDN)) IS(fmodf128, mpfr_fmod(t, x, y, MPFR_RNDN)) IS(fmaf128, mpfr_fma(t, x, y, z, MPFR_RNDN))
    IS(cabsf128, mpc_abs(t, p, MPFR_RNDN)) CX(ccos, cos) CX(cexp, exp) CX(clog, log) CX(csin, sin) CX(csqrt, sqrt) else { if (fabsl((long double)r.x) > (n[0] == 'j' ? 2e4L : 300)) continue; if (n[0] == 'j') mpfr_jn(t, r.n, x, MPFR_RNDN); else mpfr_yn(t, r.n, x, MPFR_RNDN); }
    if (k == 'c') { mpfr_set(t, mpc_realref(q), MPFR_RNDN); mpfr_set(i, mpc_imagref(q), MPFR_RNDN); }
    if (r.r != r.r && g.r != g.r) continue;
    all[r.f]++; for (int w = 0; w < 2; w++) { Row *o = w ? &g : &r; int m = 0, m2 = 0; double d = off(o->r, t, k == 'L' ? 64 : 113, r.way, &m); if (k == 'c') { double d2 = off(o->i, i, 113, r.way, &m2); if (d2 > d) d = d2; } wrong[r.f][w] += m | m2; if (d > worst[r.f][w]) worst[r.f][w] = d; if (!w && (m | m2)) at[r.f] = r; } }
  for (int f = 0; f < N; f++) if (all[f]) { printf("%s\t%.4g\t%.2f\t%.4g\t%.2f\t", names[f], worst[f][0], all[f] ? 100.0 * wrong[f][0] / all[f] : 0, worst[f][1], all[f] ? 100.0 * wrong[f][1] / all[f] : 0); mpfr_set_float128(x, at[f].x, MPFR_RNDN); mpfr_set_float128(y, at[f].y, MPFR_RNDN); mpfr_printf("%ld\t%c %d %Ra %Ra\n", all[f], "NDUZN"[at[f].way], at[f].n, x, y); }
}
#endif
