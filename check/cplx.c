/* Complex numbers beside glibc's, and against the truth from MPFR. usage:
     special            every pair of 29 special values, one line for each answer
     raw N SEED         N random numbers of each kind for each function, in binary: what went in and what came out
   and with -DJUDGE:  judge OURS GLIBC   the largest error of each function's two parts, in units in the last place */
#include <complex.h>
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define LIST(F, T, s) F(cexp, T, s) F(csin, T, s) F(ccos, T, s) F(ctan, T, s) F(csinh, T, s) F(ccosh, T, s) F(ctanh, T, s) F(clog, T, s) F(csqrt, T, s) F(casin, T, s) F(cacos, T, s) F(catan, T, s) F(casinh, T, s) F(cacosh, T, s) F(catanh, T, s) F(clog10, T, s) F(cproj, T, s) F(conj, T, s) F(cpow, T, s)
double complex clog10(double complex); float complex clog10f(float complex); long double complex clog10l(long double complex);
static const char *const names[] = {"cexp", "csin", "ccos", "ctan", "csinh", "ccosh", "ctanh", "clog", "csqrt", "casin", "cacos", "catan", "casinh", "cacosh", "catanh", "clog10", "cproj", "conj", "cpow"};
enum { N = 19, POW = 18 };
typedef struct { long double x, y, a, b, u, v; int f, t; } Row;
#ifndef JUDGE
#define cpow(z) cpow(z, w)
#define cpowf(z) cpowf(z, w)
#define cpowl(z) cpowl(z, w)
#define ONE(n, T, s) case __COUNTER__ - BASE: r = n##s(z); break;
#define ASK(T, s, name) static void name(int f, long double x, long double y, long double a, long double b, long double *u, long double *v) { T complex z = CMPLX_##s((T)x, (T)y), w = CMPLX_##s((T)a, (T)b), r = 0; enum { BASE = __COUNTER__ + 1 }; switch (f) { LIST(ONE, T, s) } T p[2]; memcpy(p, &r, sizeof p); *u = p[0]; *v = p[1]; }
#define CMPLX_ __builtin_complex
#define CMPLX_f __builtin_complex
#define CMPLX_l __builtin_complex
ASK(float, f, ask_f) ASK(double, , ask_d) ASK(long double, l, ask_l)
static void (*const ask[])(int, long double, long double, long double, long double, long double *, long double *) = {ask_f, ask_d, ask_l};
static uint64_t s; static uint64_t rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static long double unit(void) { return (long double)(rnd() >> 1) / 0x1p63L; }
static long double sign(void) { return rnd() >> 63 ? -1 : 1; }
// MPC takes minutes for some arcs of the largest and smallest long doubles
static long double any(int t, int f) { int e[] = {126, 1022, f > 8 && f < 15 ? 1500 : 16382}; return sign() * ldexpl(1 + unit(), (int)(rnd() % (2 * e[t])) - e[t]); }
static void show(long double x) { if (isnan(x)) printf(" nan"); else printf(" %La", x); }
int main(int c, char **v) {
  if (c > 1 && !strcmp(v[1], "special")) for (int t = 0; t < 3; t++) { long double e = (long double[]){FLT_MAX, DBL_MAX, LDBL_MAX}[t], m = (long double[]){FLT_MIN, DBL_MIN, LDBL_MIN}[t], d = (long double[]){FLT_TRUE_MIN, DBL_TRUE_MIN, LDBL_TRUE_MIN}[t], h = (long double[]){89, 710, 11357}[t];
    long double l[] = {0.0L, -0.0L, INFINITY, -INFINITY, NAN, 1, -1, 0.5, -0.5, 2, -2, 1.5, -3, e, -e, m, -m, d, -d, h, -h, 1e-20L, -1e-20L, 1e20L, -1e20L, h * 2.02L, -h * 2.02L, 0.75, 40}; int n = sizeof l / sizeof *l;
    for (int f = 0; f < N; f++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) for (int k = 0; k < (f == POW ? 6 : 1); k++) { static const long double p[][2] = {{2, 0}, {0, 1}, {-1, 0}, {0, 0}, {0.5, 0.5}, {INFINITY, 0}}; long double u, w; ask[t](f, l[i], l[j], p[k][0], p[k][1], &u, &w); printf("%s%s(", names[f], (const char *[]){"f", "", "l"}[t]); show(l[i]); show(l[j]); if (f == POW) show(p[k][0]), show(p[k][1]); printf(" ) ="); show(u); show(w); puts(""); } }
  else { int n = atoi(v[2]); s = atoi(v[3]) * 7919 + 17; for (int f = 0; f < N; f++) for (int t = 0; t < 3; t++) for (int kind = 0; kind < 6; kind++) for (int i = 0; i < n; i++) { long double h = (long double[]){88, 709, 11356}[t]; Row r; memset(&r, 0, sizeof r); r.f = f; r.t = t;
    switch (kind) { case 0: r.x = sign() * 4 * unit(); r.y = sign() * 4 * unit(); break; case 1: { long double a = 6.3L * unit(), q = 1 + sign() * ldexpl(unit(), -(int)(rnd() % 60)); r.x = q * cosl(a); r.y = q * sinl(a); break; } // near the circle
      case 2: r.x = sign() * h * unit(); r.y = sign() * 30 * unit(); if (f == 1 || f == 2 || f == 3) { long double q = r.x; r.x = r.y; r.y = q; } break; case 3: r.x = sign() * ldexpl(1 + unit(), (int)(rnd() % 40) - 30); r.y = sign() * ldexpl(1 + unit(), (int)(rnd() % 40) - 30); break;
      case 4: r.x = sign() * (1 + sign() * ldexpl(unit(), -(int)(rnd() % 40))); r.y = sign() * ldexpl(1 + unit(), -(int)(rnd() % 60)); if (rnd() & 1) { long double q = r.x; r.x = r.y; r.y = q; } break; // near the points where branches begin
      default: r.x = any(t, f); r.y = any(t, f); if (f < 7 && fabsl(r.x) > h) r.x = sign() * h * unit(); if (f < 7 && fabsl(r.y) > h) r.y = sign() * h * unit(); } r.a = sign() * 5 * unit(); r.b = sign() * 5 * unit(); if (kind == 5 && f == POW) { r.a /= 50; r.b /= 50; }
    if (t == 0) r.x = (float)r.x, r.y = (float)r.y, r.a = (float)r.a, r.b = (float)r.b; if (t == 1) r.x = (double)r.x, r.y = (double)r.y, r.a = (double)r.a, r.b = (double)r.b; ask[t](f, r.x, r.y, r.a, r.b, &r.u, &r.v); fwrite(&r, sizeof r, 1, stdout); } }
}
#else
#include <mpc.h>
static double off(long double got, mpfr_t want, int t) { static const int p[] = {24, 53, 64}, low[] = {-149, -1074, -16445}, high[] = {128, 1024, 16384}; mpfr_t d; if (mpfr_nan_p(want)) return isnan(got) ? 0 : 1e9; if (isnan(got)) return 1e9; if (mpfr_zero_p(want)) return got == 0 ? 0 : 1e9;
  long e = mpfr_get_exp(want); if (e > high[t]) return isinf(got) ? 0 : 1; if (isinf(got)) return e == high[t] ? 1 : 1e9; long unit = e - p[t] < low[t] ? low[t] : e - p[t]; mpfr_init2(d, 400); mpfr_set_ld(d, got, MPFR_RNDN); mpfr_sub(d, d, want, MPFR_RNDN); mpfr_div_2si(d, d, unit, MPFR_RNDN); double r = fabs(mpfr_get_d(d, MPFR_RNDN)); mpfr_clear(d); return r; }
int main(int c, char **v) { FILE *f[2] = {fopen(v[1], "rb"), fopen(v[2], "rb")}; static double worst[N][3][2][2]; static Row at[N][3][2]; Row r[2]; mpc_t z, w, q; mpc_init2(z, 64); mpc_init2(w, 64); mpc_init2(q, 300);
  while (fread(r, sizeof *r, 1, f[0]) && fread(r + 1, sizeof *r, 1, f[1])) { mpc_set_ld_ld(z, r->x, r->y, MPC_RNDNN); mpc_set_ld_ld(w, r->a, r->b, MPC_RNDNN);
    switch (r->f) { case 0: mpc_exp(q, z, MPC_RNDNN); break; case 1: mpc_sin(q, z, MPC_RNDNN); break; case 2: mpc_cos(q, z, MPC_RNDNN); break; case 3: mpc_tan(q, z, MPC_RNDNN); break; case 4: mpc_sinh(q, z, MPC_RNDNN); break; case 5: mpc_cosh(q, z, MPC_RNDNN); break; case 6: mpc_tanh(q, z, MPC_RNDNN); break; case 7: mpc_log(q, z, MPC_RNDNN); break; case 8: mpc_sqrt(q, z, MPC_RNDNN); break; case 9: mpc_asin(q, z, MPC_RNDNN); break;
      case 10: mpc_acos(q, z, MPC_RNDNN); break; case 11: mpc_atan(q, z, MPC_RNDNN); break; case 12: mpc_asinh(q, z, MPC_RNDNN); break; case 13: mpc_acosh(q, z, MPC_RNDNN); break; case 14: mpc_atanh(q, z, MPC_RNDNN); break; case 15: mpc_log10(q, z, MPC_RNDNN); break; case 18: mpc_pow(q, z, w, MPC_RNDNN); break; default: continue; }
    for (int l = 0; l < 2; l++) for (int k = 0; k < 2; k++) { double e = off(k ? r[l].v : r[l].u, k ? mpc_imagref(q) : mpc_realref(q), r->t); if (e > worst[r->f][r->t][l][k]) { worst[r->f][r->t][l][k] = e; if (l == 0) at[r->f][r->t][k] = r[0]; } } }
  for (int i = 0; i < N; i++) if (i != 16 && i != 17) for (int t = 0; t < 3; t++) { double(*e)[2] = worst[i][t]; int k = e[0][1] > e[0][0]; printf("%s%s\t%.2f %.2f\t%.2f %.2f\t%.21Lg %.21Lg\n", names[i], (const char *[]){"f", "", "l"}[t], e[0][0], e[0][1], e[1][0], e[1][1], at[i][t][k].x, at[i][t][k].y); } }
#endif
