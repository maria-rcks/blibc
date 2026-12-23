# Mathematics, every row

What `bench/reals.sh` measured, and `bench/table.py` printed: nanoseconds a call, the best of nine batches in each of twelve passes, on 1,024 random arguments of a usual size. All four libraries ran at the same time and took turns on four processors. `x` is the best opponent's time divided by ours: over 1.05 is won, under 0.95 lost, and between them level. A gap means that the library lacks the function.

commit 728a446
date 2026-12-23T17:28:55Z
machine AMD EPYC, 8 processors, Linux 7.0.0-44-generic
glibc 2.44-6
musl 1.2.6-2
llvm 1:23.1.8-1

| | rows | won | level | lost | lost by more than 2x |
|---|--:|--:|--:|--:|--:|
| `float` | 77 | 6 | 40 | 31 | 0 |
| `double` | 77 | 8 | 36 | 33 | 3 |
| `long double` | 73 | 9 | 4 | 60 | 38 |

The `long double` functions work with twice the digits, and pay for it with time. Most are wrong by less than 0.9 units in the last place, where glibc reaches 1.4 to 5.1. `erfcl` reaches 2.0 (glibc 2.3), and `lgammal` 20 near its zeros (glibc 3.1).

## numbers, maths: 23 won, 81 level, 123 lost, 4 not measured with ours

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `expf` | 2.39 | 2.41 | 2.39 | 2.4 | 1.00 | level |
| `exp` | 2.38 | 2.37 | 2.39 | 2.83 | 0.99 | level |
| `expl` | 62 | 14.2 | 22.7 |  | 0.23 | lost |
| `exp2f` | 2.37 | 2.43 | 2.41 | 2.4 | 1.01 | level |
| `exp2` | 2.41 | 2.43 | 2.44 | 2.54 | 1.01 | level |
| `exp2l` | 99.4 | 10.7 | 8.79 |  | 0.09 | lost |
| `exp10f` | 2.61 | 2.62 | 4.45 | 2.62 | 1.00 | level |
| `exp10` | 2.43 | 2.4 | 8.47 | 2.71 | 0.99 | level |
| `exp10l` | 66.1 | 14.4 | 139 |  | 0.22 | lost |
| `expm1f` | 2.43 | 2.56 | 4.5 | 2.4 | 0.99 | level |
| `expm1` | 5.19 | 4.19 | 5.99 | 4.15 | 0.80 | lost |
| `expm1l` | 82.3 | 16.3 | 10.6 |  | 0.13 | lost |
| `exp2m1f` | 2.56 | 2.39 |  | 2.47 | 0.93 | lost |
| `exp2m1` | 6.18 | 2.5 |  |  | 0.40 | lost |
| `exp2m1l` | 87.2 | 13.3 |  |  | 0.15 | lost |
| `exp10m1f` | 2.43 | 2.4 |  | 3.1 | 0.99 | level |
| `exp10m1` | 4.8 | 3.03 |  |  | 0.63 | lost |
| `exp10m1l` | 86.9 | 16.2 |  |  | 0.19 | lost |
| `logf` | 2.4 | 2.38 | 2.39 | 2.44 | 0.99 | level |
| `log` | 2.42 | 2.39 | 2.41 | 2.46 | 0.99 | level |
| `logl` | 66.6 | 20.6 | 16.4 |  | 0.25 | lost |
| `log2f` | 2.4 | 2.39 | 2.39 | 2.39 | 0.99 | level |
| `log2` | 2.41 | 2.39 | 3.32 | 2.83 | 0.99 | level |
| `log2l` | 75.5 | 21.2 | 16.2 |  | 0.21 | lost |
| `log10f` | 2.4 | 2.44 | 3.8 | 2.39 | 1.00 | level |
| `log10` | 5.37 | 3.95 | 5.36 | 2.65 | 0.49 | lost |
| `log10l` | 75.3 | 21 | 16.3 |  | 0.22 | lost |
| `log1pf` | 2.52 | 2.44 | 3.16 | 2.4 | 0.95 | lost |
| `log1p` | 4.37 | 5.25 | 4.48 | 3.63 | 0.83 | lost |
| `log1pl` | 72.7 | 21.9 | 17.2 |  | 0.24 | lost |
| `log2p1f` | 2.6 | 2.4 |  |  | 0.92 | lost |
| `log2p1` | 5.78 | 6.19 |  |  | 1.07 | won |
| `log2p1l` | 81.6 | 23.5 |  |  | 0.29 | lost |
| `log10p1f` | 2.69 | 2.44 |  |  | 0.91 | lost |
| `log10p1` | 5.81 | 5.93 |  |  | 1.02 | level |
| `log10p1l` | 82.6 | 23.4 |  |  | 0.28 | lost |
| `sinf` | 2.52 | 2.38 | 3.24 | 2.4 | 0.95 | lost |
| `sin` | 4.1 | 6.65 | 4.41 | 5.6 | 1.08 | won |
| `sinl` | 94.7 | 118 | 27.6 |  | 0.29 | lost |
| `cosf` | 2.51 | 2.39 | 3.19 | 2.41 | 0.95 | level |
| `cos` | 4.11 | 6.62 | 4.51 | 5.64 | 1.10 | won |
| `cosl` | 92.6 | 118 | 29.6 |  | 0.32 | lost |
| `tanf` | 3.35 | 3.41 | 3.34 | 2.41 | 0.72 | lost |
| `tan` | 10.2 | 6.89 | 7.04 | 7.22 | 0.68 | lost |
| `tanl` | 138 | 97.8 | 55.7 |  | 0.40 | lost |
| `asinf` | 2.61 | 3.07 | 2.42 | 2.48 | 0.93 | lost |
| `asin` | 4.25 | 2.61 | 3.88 | 5.04 | 0.62 | lost |
| `asinl` | 194 | 21.8 | 47.7 |  | 0.11 | lost |
| `acosf` | 2.67 | 3.29 | 2.41 | 2.39 | 0.89 | lost |
| `acos` | 3.6 | 2.72 | 3.12 | 4.66 | 0.76 | lost |
| `acosl` | 214 | 43.6 | 41.8 |  | 0.20 | lost |
| `atanf` | 4.73 | 3.71 | 2.4 | 2.57 | 0.51 | lost |
| `atan` | 4.53 | 6.07 | 4.14 | 5.24 | 0.91 | lost |
| `atanl` | 45.3 | 36.6 | 36.7 |  | 0.81 | lost |
| `sinpif` | 2.42 | 2.39 |  | 2.39 | 0.99 | level |
| `sinpi` | 5.54 | 7.91 |  |  | 1.43 | won |
| `sinpil` | 73.6 | 63.8 |  |  | 0.87 | lost |
| `cospif` | 2.4 | 2.38 |  | 2.46 | 0.99 | level |
| `cospi` | 5.43 | 7.4 |  |  | 1.36 | won |
| `cospil` | 72 | 60.5 |  |  | 0.84 | lost |
| `tanpif` | 3.54 | 3.2 |  | 3 | 0.85 | lost |
| `tanpi` | 11.5 | 8.15 |  |  | 0.71 | lost |
| `tanpil` | 90.5 | 63.8 |  |  | 0.70 | lost |
| `asinpif` | 2.49 | 2.6 |  | 2.4 | 0.96 | level |
| `asinpi` | 6.46 | 3.95 |  | 5.62 | 0.61 | lost |
| `asinpil` | 207 | 27.2 |  |  | 0.13 | lost |
| `acospif` | 2.89 | 2.45 |  | 2.4 | 0.83 | lost |
| `acospi` | 5.65 | 3.81 |  |  | 0.67 | lost |
| `acospil` | 218 | 47.5 |  |  | 0.22 | lost |
| `atanpif` | 5.2 | 3.35 |  |  | 0.64 | lost |
| `atanpi` | 6.73 | 7.07 |  |  | 1.05 | won |
| `atanpil` | 145 | 42.9 |  |  | 0.29 | lost |
| `sinhf` | 3.31 | 2.64 | 6.41 | 2.39 | 0.72 | lost |
| `sinh` | 5.39 | 3.85 | 8.11 |  | 0.71 | lost |
| `sinhl` | 87.4 | 36.6 | 18.1 |  | 0.21 | lost |
| `coshf` | 3.25 | 2.62 | 3.17 | 2.43 | 0.75 | lost |
| `cosh` | 4.71 | 3.65 | 2.99 |  | 0.63 | lost |
| `coshl` | 83.8 | 39.7 | 28.3 |  | 0.34 | lost |
| `tanhf` | 2.54 | 2.44 | 6.37 | 2.4 | 0.94 | lost |
| `tanh` | 6.82 | 5.13 | 7.96 |  | 0.75 | lost |
| `tanhl` | 133 | 19 | 16.2 |  | 0.12 | lost |
| `asinhf` | 4.01 | 3.22 | 2.44 | 2.86 | 0.61 | lost |
| `asinh` | 5.47 | 8.22 | 3.49 |  | 0.64 | lost |
| `asinhl` | 76.9 | 44.3 | 21.1 |  | 0.27 | lost |
| `acoshf` | 3.65 | 2.83 | 3.52 | 2.67 | 0.73 | lost |
| `acosh` | 11 | 5.46 | 5.57 |  | 0.50 | lost |
| `acoshl` | 136 | 35 | 32.7 |  | 0.24 | lost |
| `atanhf` | 3.73 | 3.03 | 5.29 | 2.78 | 0.75 | lost |
| `atanh` | 10.2 | 5.79 | 7.23 |  | 0.57 | lost |
| `atanhl` | 133 | 49.4 | 25.8 |  | 0.19 | lost |
| `erff` | 2.41 | 2.41 | 7.61 | 2.41 | 1.00 | level |
| `erf` | 12.3 | 16.9 | 8.78 |  | 0.72 | lost |
| `erfl` | 91.2 | 58.6 | 66 |  | 0.64 | lost |
| `erfcf` | 4.24 | 5.47 | 10.3 |  | 1.29 | won |
| `erfc` | 14.5 | 46 | 10.1 |  | 0.70 | lost |
| `erfcl` | 101 | 65.1 | 73.5 |  | 0.64 | lost |
| `lgammaf` | 6.1 | 5.93 | 4.48 |  | 0.73 | lost |
| `lgamma` | 17.9 | 15.8 | 5.37 |  | 0.30 | lost |
| `lgammal` | 158 | 53.2 | 29.9 |  | 0.19 | lost |
| `tgammaf` | 11.1 | 12.5 | 37.6 |  | 1.13 | won |
| `tgamma` | 46.1 | 42.1 | 37 |  | 0.80 | lost |
| `tgammal` | 431 | 480 | 189 |  | 0.44 | lost |
| `sqrtf` | 2.38 | 2.38 | 2.38 | 2.37 | 1.00 | level |
| `sqrt` | 2.38 | 2.39 | 2.39 | 2.37 | 1.00 | level |
| `sqrtl` | 5.37 | 5.34 | 4.97 | 4.88 | 0.91 | lost |
| `cbrtf` | 4.82 | 2.67 | 2.43 | 2.9 | 0.50 | lost |
| `cbrt` | 4.16 | 6.69 | 4.06 | 4.76 | 0.97 | level |
| `cbrtl` | 50 | 51.6 | 14.8 |  | 0.30 | lost |
| `rsqrtf` | 3.34 | 2.4 |  | 2.4 | 0.72 | lost |
| `rsqrt` | 3.27 | 2.4 |  |  | 0.73 | lost |
| `rsqrtl` | 60.2 | 5.13 |  |  | 0.09 | lost |
| `j0f` | 26.2 | 15.1 | 23.4 |  | 0.58 | lost |
| `j0` | 25.2 | 20.7 | 29.5 |  | 0.82 | lost |
| `j1f` | 26.2 | 15.2 | 21.8 |  | 0.58 | lost |
| `j1` | 25.2 | 20.6 | 27 |  | 0.82 | lost |
| `y0f` | 27.4 | 15.9 | 21.7 |  | 0.58 | lost |
| `y0` | 26.2 | 20.6 | 26.4 |  | 0.79 | lost |
| `y1f` | 27.7 | 15.1 | 22.3 |  | 0.54 | lost |
| `y1` | 26.2 | 20.6 | 27 |  | 0.78 | lost |
| `powf` | 3.72 | 2.71 | 3.8 | 5.24 | 0.73 | lost |
| `pow` | 6.87 | 6.42 | 8.33 | 5.76 | 0.84 | lost |
| `powl` | 150 | 319 | 145 |  | 0.96 | level |
| `atan2f` | 4.55 | 5.67 | 4.56 | 4 | 0.88 | lost |
| `atan2` | 8.22 | 7.89 | 5.21 | 8.39 | 0.63 | lost |
| `atan2l` | 39.5 | 38.5 | 37.9 | 149 | 0.96 | level |
| `hypotf` | 2.39 | 2.39 | 2.42 | 2.39 | 1.00 | level |
| `hypot` | 4.55 | 2.75 | 2.93 | 2.75 | 0.60 | lost |
| `hypotl` | 43.6 | 12.5 | 11.8 |  | 0.27 | lost |
| `powrf` | 4.01 | 4.46 |  |  | 1.11 | won |
| `powr` | 7.68 | 7.12 |  |  | 0.93 | lost |
| `powrl` | 152 | 323 |  |  | 2.12 | won |
| `atan2pif` | 4.77 | 5.89 |  |  | 1.24 | won |
| `atan2pi` | 10.9 | 8.57 |  |  | 0.79 | lost |
| `atan2pil` | 143 | 40.9 |  |  | 0.29 | lost |
| `floorf` | 2.39 | 2.37 | 2.4 | 2.39 | 0.99 | level |
| `floor` | 2.4 | 2.37 | 2.41 | 2.39 | 0.99 | level |
| `floorl` | 5.55 | 98.3 | 10.6 | 6.72 | 1.21 | won |
| `ceilf` | 2.37 | 2.36 | 2.4 | 2.39 | 1.00 | level |
| `ceil` | 2.38 | 2.37 | 2.38 | 2.38 | 0.99 | level |
| `ceill` | 5.57 | 100 | 10.5 | 6.49 | 1.16 | won |
| `truncf` | 2.4 | 2.39 | 2.38 | 2.4 | 0.99 | level |
| `trunc` | 2.38 | 2.38 | 2.39 | 2.4 | 1.00 | level |
| `truncl` | 6.44 | 100 | 10.5 | 11.6 | 1.64 | won |
| `roundf` | 2.43 | 2.39 | 2.38 | 2.4 | 0.98 | level |
| `round` | 2.42 | 2.39 | 2.39 | 2.39 | 0.99 | level |
| `roundl` | 5.71 | 8.5 | 5.26 | 6.68 | 0.92 | lost |
| `rintf` | 2.38 | 2.38 | 2.4 | 2.43 | 1.00 | level |
| `rint` | 2.38 | 2.38 | 2.4 | 2.42 | 1.00 | level |
| `rintl` | 5.19 | 4.76 | 4.85 | 7.9 | 0.92 | lost |
| `nearbyintf` | 2.37 | 2.38 | 10.3 | 2.43 | 1.00 | level |
| `nearbyint` | 2.37 | 2.38 | 10.4 | 2.41 | 1.00 | level |
| `nearbyintl` | 9.18 | 58.7 | 11.9 | 7.85 | 0.85 | lost |
| `roundevenf` | 2.38 | 2.38 |  | 2.39 | 1.00 | level |
| `roundeven` | 2.4 | 2.38 |  | 2.39 | 0.99 | level |
| `roundevenl` | 5.75 | 7.96 |  | 7.24 | 1.26 | won |
| `fabsf` | 2.38 | 2.38 | 2.39 | 2.39 | 1.00 | level |
| `fabs` | 2.38 | 2.38 | 2.38 | 2.38 | 1.00 | level |
| `fabsl` | 5.06 | 4.96 | 4.78 | 5.17 | 0.95 | lost |
| `logbf` | 2.38 | 2.38 | 2.4 | 2.4 | 1.00 | level |
| `logb` | 2.4 | 2.41 | 2.4 | 2.39 | 0.99 | level |
| `logbl` | 5.2 | 5.19 | 9.87 | 5.21 | 1.00 | level |
| `significandf` | 3.05 | 2.44 | 2.37 |  | 0.78 | lost |
| `significand` | 2.4 | 2.41 | 2.4 |  | 1.00 | level |
| `significandl` | 5.55 | 5.18 |  |  | 0.93 | lost |
| `nextupf` | 2.38 | 2.38 |  | 4.55 | 1.00 | level |
| `nextup` | 2.38 | 2.38 |  | 2.39 | 1.00 | level |
| `nextupl` | 5.86 | 8.11 |  | 6.61 | 1.13 | won |
| `nextdownf` | 2.38 | 2.39 |  | 2.4 | 1.01 | level |
| `nextdown` | 2.38 | 2.47 |  | 2.39 | 1.00 | level |
| `nextdownl` | 5.05 | 12.6 |  | 6.57 | 1.30 | won |
| `fmodf` | 3.73 | 2.42 | 3.17 | 3.32 | 0.65 | lost |
| `fmod` | 3.55 | 2.42 | 3.22 | 3.49 | 0.68 | lost |
| `fmodl` | 11.3 | 10.1 | 6.55 | 22.3 | 0.58 | lost |
| `remainderf` | 2.42 | 2.98 | 4.35 | 9.75 | 1.23 | won |
| `remainder` | 2.49 | 2.88 | 4.01 | 9.33 | 1.16 | won |
| `remainderl` | 12.3 | 10.1 | 6.59 | 29.4 | 0.53 | lost |
| `dremf` | 2.43 | 2.8 | 4.38 |  | 1.15 | won |
| `drem` | 2.47 | 2.85 | 4.21 |  | 1.15 | won |
| `dreml` | 12.3 | 10.1 |  |  | 0.82 | lost |
| `copysignf` | 2.38 | 2.39 | 2.39 | 2.39 | 1.01 | level |
| `copysign` | 2.38 | 2.37 | 2.4 | 2.39 | 1.00 | level |
| `copysignl` | 4.9 | 9.59 | 4.79 | 10.3 | 0.98 | level |
| `nextafterf` | 2.38 | 2.4 | 2.38 | 2.41 | 1.00 | level |
| `nextafter` | 2.38 | 2.4 | 2.4 | 2.38 | 1.00 | level |
| `nextafterl` | 7.88 | 9.39 | 9.67 | 11.2 | 1.19 | won |
| `fdimf` | 2.38 | 2.39 | 2.37 | 2.4 | 1.00 | level |
| `fdim` | 2.38 | 2.39 | 2.38 | 2.39 | 1.00 | level |
| `fdiml` | 6.53 | 5.17 | 6.46 | 6.74 | 0.79 | lost |
| `fmaxf` | 2.38 | 2.39 | 2.37 | 2.4 | 1.00 | level |
| `fmax` | 2.38 | 2.39 | 2.39 | 2.39 | 1.00 | level |
| `fmaxl` | 12.8 | 5.95 | 11.9 | 6.8 | 0.47 | lost |
| `fminf` | 2.38 | 2.39 | 2.38 | 2.39 | 1.00 | level |
| `fmin` | 2.38 | 2.39 | 2.39 | 2.39 | 1.00 | level |
| `fminl` | 12.7 | 5.93 | 12.1 | 7.01 | 0.47 | lost |
| `fmaxmagf` | 2.39 | 2.39 |  |  | 1.00 | level |
| `fmaxmag` | 2.37 | 2.39 |  |  | 1.01 | level |
| `fmaxmagl` | 7.73 | 5.14 |  |  | 0.67 | lost |
| `fminmagf` | 2.46 | 2.39 |  |  | 0.97 | level |
| `fminmag` | 2.38 | 2.39 |  |  | 1.00 | level |
| `fminmagl` | 7.73 | 6.14 |  |  | 0.79 | lost |
| `fmaximumf` | 2.38 | 2.38 |  | 2.4 | 1.00 | level |
| `fmaximum` | 2.38 | 2.37 |  | 2.4 | 1.00 | level |
| `fmaximuml` | 12.7 | 5.1 |  | 6.82 | 0.40 | lost |
| `fminimumf` | 2.38 | 2.38 |  | 2.38 | 1.00 | level |
| `fminimum` | 2.38 | 2.37 |  | 2.37 | 1.00 | level |
| `fminimuml` | 12.7 | 5.27 |  | 7.2 | 0.41 | lost |
| `fmaximum_numf` | 2.38 | 2.38 |  | 2.4 | 1.00 | level |
| `fmaximum_num` | 2.38 | 2.37 |  | 2.39 | 0.99 | level |
| `fmaximum_numl` | 13 | 5.05 |  | 11.6 | 0.39 | lost |
| `fminimum_numf` | 2.38 | 2.38 |  | 2.38 | 1.00 | level |
| `fminimum_num` | 2.38 | 2.38 |  | 2.38 | 1.00 | level |
| `fminimum_numl` | 12.9 | 4.77 |  | 9.66 | 0.37 | lost |
| `fmaximum_magf` | 2.37 | 2.37 |  | 2.37 | 1.00 | level |
| `fmaximum_mag` | 2.38 | 2.36 |  | 2.36 | 0.99 | level |
| `fmaximum_magl` | 7.52 | 5.17 |  | 5.37 | 0.69 | lost |
| `fminimum_magf` | 2.38 | 2.36 |  | 2.38 | 0.99 | level |
| `fminimum_mag` | 2.38 | 2.37 |  | 2.36 | 0.99 | level |
| `fminimum_magl` | 7.51 | 5.22 |  | 5.15 | 0.69 | lost |
| `fmaximum_mag_numf` | 2.37 | 2.37 |  | 2.37 | 1.00 | level |
| `fmaximum_mag_num` | 2.37 | 2.38 |  | 2.36 | 1.00 | level |
| `fmaximum_mag_numl` | 7.71 | 5.15 |  | 5.05 | 0.66 | lost |
| `fminimum_mag_numf` | 2.37 | 2.38 |  | 2.38 | 1.01 | level |
| `fminimum_mag_num` | 2.38 | 2.38 |  | 2.38 | 1.00 | level |
| `fminimum_mag_numl` | 7.68 | 5.25 |  | 5.18 | 0.67 | lost |
| `scalbf` | 3.17 | 2.39 | 2.4 |  | 0.75 | lost |
| `scalb` | 2.39 | 2.4 | 2.41 |  | 1.00 | level |
| `scalbl` | 12.5 | 13.3 |  |  | 1.06 | won |
| `j0l` |  | 408 |  |  |  | missing |
| `j1l` |  | 416 |  |  |  | missing |
| `y0l` |  | 402 |  |  |  | missing |
| `y1l` |  | 396 |  |  |  | missing |

