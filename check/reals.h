/* Every function of libm with real arguments. What check/reals.c needs to know of each:
   O(name, mpfr, ranges for float, double and long double): one argument, with the true value from MPFR
   W(name, mpfr, ranges for x, ranges for y): two arguments, the same for each type
   X1, X2: answers that are exact, or defined by the format: compared with glibc's only. The rest have shapes of their own. */
#define ALL(lo, hi) lo, hi, lo, hi, lo, hi
#define TRUE1 \
  O(exp, mpfr_exp, -104, 89, -746, 710, -11400, 11357) O(exp2, mpfr_exp2, -150, 128, -1075, 1024, -16446, 16384) O(exp10, mpfr_exp10, -46, 38.6, -324, 308.3, -4951, 4932.1) \
  O(expm1, mpfr_expm1, -20, 89, -40, 710, -46, 11357) O(exp2m1, mpfr_exp2m1, -26, 128, -56, 1024, -66, 16384) O(exp10m1, mpfr_exp10m1, -9, 38.6, -18, 308.3, -21, 4932.1) \
  O(log, mpfr_log, 0, 1e38, 0, 1e308, 0, 1e4900L) O(log2, mpfr_log2, 0, 1e38, 0, 1e308, 0, 1e4900L) O(log10, mpfr_log10, 0, 1e38, 0, 1e308, 0, 1e4900L) \
  O(log1p, mpfr_log1p, -1, 1e38, -1, 1e300, -1, 1e4900L) O(log2p1, mpfr_log2p1, -1, 1e38, -1, 1e300, -1, 1e4900L) O(log10p1, mpfr_log10p1, -1, 1e38, -1, 1e300, -1, 1e4900L) \
  O(sin, mpfr_sin, ALL(-30, 30)) O(cos, mpfr_cos, ALL(-30, 30)) O(tan, mpfr_tan, ALL(-30, 30)) O(asin, mpfr_asin, ALL(-1, 1)) O(acos, mpfr_acos, ALL(-1, 1)) O(atan, mpfr_atan, ALL(-30, 30)) \
  O(sinpi, mpfr_sinpi, ALL(-9, 9)) O(cospi, mpfr_cospi, ALL(-9, 9)) O(tanpi, mpfr_tanpi, ALL(-9, 9)) O(asinpi, mpfr_asinpi, ALL(-1, 1)) O(acospi, mpfr_acospi, ALL(-1, 1)) O(atanpi, mpfr_atanpi, ALL(-30, 30)) \
  O(sinh, mpfr_sinh, -89, 89, -710, 710, -11357, 11357) O(cosh, mpfr_cosh, -89, 89, -710, 710, -11357, 11357) O(tanh, mpfr_tanh, -10, 10, -20, 20, -23, 23) \
  O(asinh, mpfr_asinh, -1e38, 1e38, -1e308, 1e308, -1e4900L, 1e4900L) O(acosh, mpfr_acosh, 1, 1e38, 1, 1e308, 1, 1e4900L) O(atanh, mpfr_atanh, ALL(-1, 1)) \
  O(erf, mpfr_erf, ALL(-7, 7)) O(erfc, mpfr_erfc, -5, 10.1, -6, 27.3, -7, 106.6) O(lgamma, true_lgamma, -30, 1e36, -30, 1e305, -30, 1e4900L) O(tgamma, mpfr_gamma, -42, 35.1, -170, 171.7, -1750, 1755.5) \
  O(sqrt, mpfr_sqrt, 0, 1e38, 0, 1e308, 0, 1e4900L) O(cbrt, mpfr_cbrt, -1e38, 1e38, -1e308, 1e308, -1e4900L, 1e4900L) O(rsqrt, mpfr_rec_sqrt, 0, 1e38, 0, 1e308, 0, 1e4900L)
#define TRUEB \
  O(j0, mpfr_j0, ALL(-60, 60)) O(j1, mpfr_j1, ALL(-60, 60)) O(y0, mpfr_y0, ALL(0, 60)) O(y1, mpfr_y1, ALL(0, 60))
#define TRUE2 \
  W(pow, mpfr_pow, ALL(0, 100), -20, 20, -150, 150, -2400, 2400) W(atan2, mpfr_atan2, ALL(-30, 30), ALL(-30, 30)) W(hypot, mpfr_hypot, ALL(-30, 30), ALL(-30, 30)) W(powr, mpfr_pow, ALL(0, 100), -20, 20, -150, 150, -2400, 2400) W(atan2pi, mpfr_atan2pi, ALL(-30, 30), ALL(-30, 30))
#define EXACT1 \
  X1(floor) X1(ceil) X1(trunc) X1(round) X1(rint) X1(nearbyint) X1(roundeven) X1(fabs) X1(logb) X1(significand) X1(nextup) X1(nextdown)
#define EXACT2 \
  X2(fmod) X2(remainder) X2(drem) X2(copysign) X2(nextafter) X2(fdim) X2(fmax) X2(fmin) X2(fmaxmag) X2(fminmag) X2(fmaximum) X2(fminimum) X2(fmaximum_num) X2(fminimum_num) \
  X2(fmaximum_mag) X2(fminimum_mag) X2(fmaximum_mag_num) X2(fminimum_mag_num) X2(scalb)
