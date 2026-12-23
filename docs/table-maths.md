# Mathematics, every row

What `bench/reals.sh` measured, and `bench/table.py` printed: nanoseconds a call, the best of nine batches in each of four passes, on 1,024 random arguments of a usual size. All four libraries ran at the same time and took turns on four processors. `x` is the best opponent's time divided by ours, so under 1 is a loss. A gap means that the library lacks the function.

commit the one that adds this file
date 2026-12-23T13:36:16Z
machine AMD EPYC, 8 processors, Linux 7.0.0-44-generic
glibc 2.44-6
musl 1.2.6-2
llvm 1:23.1.8-1

## numbers, maths: 38 won, 148 lost, 45 not measured with ours

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `expf` | 2.63 | 2.68 | 2.47 | 2.43 | 0.92 | lost |
| `exp` | 2.42 | 2.65 | 2.5 | 2.95 | 1.03 |  |
| `exp2f` | 2.53 | 2.58 | 2.51 | 2.43 | 0.96 | lost |
| `exp2` | 2.39 | 2.61 | 2.62 | 4.25 | 1.09 |  |
| `exp10f` | 6.49 | 2.75 | 4.83 | 3.88 | 0.42 | lost |
| `exp10` | 2.45 | 2.58 | 9.04 | 2.92 | 1.06 |  |
| `expm1f` | 6.11 | 2.82 | 4.85 | 2.57 | 0.42 | lost |
| `expm1` | 5.67 | 4.71 | 6.45 | 4.49 | 0.79 | lost |
| `exp2m1f` | 9.4 | 2.61 |  | 2.53 | 0.27 | lost |
| `exp2m1` | 7.8 | 3.11 |  |  | 0.40 | lost |
| `exp10m1f` | 8.39 | 2.57 |  | 3.05 | 0.31 | lost |
| `exp10m1` | 7.62 | 3.04 |  |  | 0.40 | lost |
| `logf` | 2.59 | 2.54 | 2.58 | 2.46 | 0.95 | lost |
| `log` | 2.6 | 2.65 | 2.6 | 2.66 | 1.00 |  |
| `log2f` | 2.48 | 2.52 | 2.62 | 2.44 | 0.98 | lost |
| `log2` | 2.45 | 2.47 | 3.77 | 2.9 | 1.01 |  |
| `log10f` | 6.19 | 2.48 | 4.19 | 2.45 | 0.40 | lost |
| `log10` | 5.5 | 3.97 | 5.77 | 2.67 | 0.48 | lost |
| `log1pf` | 5.04 | 2.65 | 3.36 | 2.43 | 0.48 | lost |
| `log1p` | 4.56 | 5.34 | 4.74 | 3.69 | 0.81 | lost |
| `log2p1f` | 6.85 | 2.39 |  |  | 0.35 | lost |
| `log2p1` | 6.2 | 6.39 |  |  | 1.03 |  |
| `log10p1f` | 6.89 | 2.48 |  |  | 0.36 | lost |
| `log10p1` | 6.17 | 6.17 |  |  | 1.00 | lost |
| `sinf` | 2.65 | 2.43 | 3.7 | 2.43 | 0.91 | lost |
| `sin` | 4.35 | 6.72 | 4.6 | 5.65 | 1.06 |  |
| `cosf` | 2.62 | 2.8 | 3.29 | 2.42 | 0.92 | lost |
| `cos` | 4.35 | 6.66 | 4.98 | 5.68 | 1.15 |  |
| `tanf` | 3.41 | 3.43 | 3.74 | 2.43 | 0.71 | lost |
| `tan` | 21.6 | 6.93 | 7.97 | 7.27 | 0.32 | lost |
| `asinf` | 4.87 | 3.14 | 2.7 | 2.58 | 0.53 | lost |
| `asin` | 4.35 | 2.69 | 4.1 | 5.22 | 0.62 | lost |
| `acosf` | 4.14 | 3.39 | 2.52 | 2.46 | 0.59 | lost |
| `acos` | 3.95 | 2.76 | 3.27 | 4.8 | 0.70 | lost |
| `atanf` | 4.88 | 3.82 | 2.57 | 2.59 | 0.53 | lost |
| `atan` | 5.27 | 6.26 | 4.38 | 5.36 | 0.83 | lost |
| `sinpif` | 6.62 | 2.47 |  | 2.43 | 0.37 | lost |
| `sinpi` | 5.88 | 8.2 |  |  | 1.39 |  |
| `cospif` | 6.03 | 2.44 |  | 2.49 | 0.40 | lost |
| `cospi` | 5.84 | 7.52 |  |  | 1.29 |  |
| `tanpif` | 10.8 | 3.25 |  | 3.01 | 0.28 | lost |
| `tanpi` | 9.72 | 8.18 |  |  | 0.84 | lost |
| `asinpif` | 7.72 | 2.71 |  | 2.44 | 0.32 | lost |
| `asinpi` | 6.13 | 4.02 |  | 5.77 | 0.66 | lost |
| `acospif` | 6.27 | 2.45 |  | 2.44 | 0.39 | lost |
| `acospi` | 5.72 | 3.89 |  |  | 0.68 | lost |
| `atanpif` | 7.45 | 3.4 |  |  | 0.46 | lost |
| `atanpi` | 6.72 | 7.15 |  |  | 1.06 |  |
| `sinhf` | 6.92 | 2.65 | 6.91 | 2.45 | 0.35 | lost |
| `sinh` | 5.59 | 3.88 | 8.86 |  | 0.69 | lost |
| `coshf` | 5.55 | 2.78 | 3.46 | 2.47 | 0.45 | lost |
| `cosh` | 4.86 | 3.72 | 3.21 |  | 0.66 | lost |
| `tanhf` | 14 | 2.53 | 6.81 | 2.42 | 0.17 | lost |
| `tanh` | 13 | 5.33 | 8.75 |  | 0.41 | lost |
| `asinhf` | 6.58 | 3.37 | 2.63 | 2.86 | 0.40 | lost |
| `asinh` | 5.61 | 8.62 | 3.75 |  | 0.67 | lost |
| `acoshf` | 16.3 | 2.88 | 3.75 | 2.68 | 0.16 | lost |
| `acosh` | 15.8 | 5.56 | 6.06 |  | 0.35 | lost |
| `atanhf` | 11.6 | 3.07 | 5.77 | 2.77 | 0.24 | lost |
| `atanh` | 11 | 5.88 | 7.9 |  | 0.53 | lost |
| `erff` | 13.6 | 2.54 | 8.26 | 2.42 | 0.18 | lost |
| `erf` | 13 | 17.1 | 10.4 |  | 0.80 | lost |
| `erfcf` | 18 | 5.57 | 11 |  | 0.31 | lost |
| `erfc` | 15 | 46.8 | 10.5 |  | 0.70 | lost |
| `lgammaf` | 19.2 | 6.26 | 4.64 |  | 0.24 | lost |
| `lgamma` | 18.7 | 16.2 | 5.56 |  | 0.30 | lost |
| `tgammaf` | 51.2 | 13.4 | 40.1 |  | 0.26 | lost |
| `tgamma` | 48.1 | 44.8 | 39.6 |  | 0.82 | lost |
| `sqrtf` | 2.48 | 2.46 | 2.52 | 2.36 | 0.95 | lost |
| `sqrt` | 2.56 | 2.47 | 2.52 | 2.36 | 0.92 | lost |
| `sqrtl` | 5.63 | 5.56 | 5.31 | 5.08 | 0.90 | lost |
| `cbrtf` | 5 | 2.78 | 2.57 | 2.81 | 0.51 | lost |
| `cbrt` | 4.33 | 7.09 | 4.27 | 4.78 | 0.99 | lost |
| `rsqrtf` | 3.46 | 2.46 |  | 2.48 | 0.71 | lost |
| `rsqrt` | 3.45 | 2.51 |  |  | 0.73 | lost |
| `j0f` | 27.8 | 16.1 | 25.4 |  | 0.58 | lost |
| `j0` | 26.3 | 21.2 | 32 |  | 0.81 | lost |
| `j1f` | 28.5 | 15.8 | 23.2 |  | 0.55 | lost |
| `j1` | 26.9 | 21.4 | 28.7 |  | 0.79 | lost |
| `y0f` | 29.4 | 16.5 | 22.8 |  | 0.56 | lost |
| `y0` | 27.4 | 21.5 | 28.3 |  | 0.79 | lost |
| `y1f` | 27.8 | 16.1 | 23.5 |  | 0.58 | lost |
| `y1` | 26.9 | 22 | 28.9 |  | 0.82 | lost |
| `powf` | 3.92 | 2.85 | 4.01 | 5.22 | 0.73 | lost |
| `pow` | 7.28 | 6.8 | 8.81 | 5.8 | 0.80 | lost |
| `atan2f` | 9.41 | 5.79 | 4.55 | 3.98 | 0.42 | lost |
| `atan2` | 8.75 | 8 | 5.54 | 8.43 | 0.63 | lost |
| `hypotf` | 2.53 | 2.38 | 2.55 | 2.39 | 0.94 | lost |
| `hypot` | 4.83 | 2.75 | 3.1 | 2.78 | 0.57 | lost |
| `powrf` | 8.8 | 4.81 |  |  | 0.55 | lost |
| `powr` | 7.97 | 7.02 |  |  | 0.88 | lost |
| `atan2pif` | 11.9 | 5.8 |  |  | 0.49 | lost |
| `atan2pi` | 11 | 8.55 |  |  | 0.77 | lost |
| `floorf` | 2.39 | 2.36 | 2.54 | 2.29 | 0.96 | lost |
| `floor` | 2.4 | 2.36 | 2.52 | 2.28 | 0.95 | lost |
| `floorl` | 6.9 | 99.5 | 11 | 6.41 | 0.93 | lost |
| `ceilf` | 2.4 | 2.36 | 2.5 | 2.31 | 0.96 | lost |
| `ceil` | 2.42 | 2.37 | 2.51 | 2.33 | 0.96 | lost |
| `ceill` | 5.59 | 107 | 11 | 6.42 | 1.15 |  |
| `truncf` | 2.42 | 2.38 | 2.48 | 2.38 | 0.98 | lost |
| `trunc` | 2.43 | 2.42 | 2.48 | 2.38 | 0.98 | lost |
| `truncl` | 6.46 | 106 | 10.9 | 11.7 | 1.68 |  |
| `roundf` | 2.48 | 2.49 | 2.48 | 2.47 | 1.00 | lost |
| `round` | 2.49 | 2.52 | 2.47 | 2.44 | 0.98 | lost |
| `roundl` | 5.82 | 8.64 | 5.45 | 6.49 | 0.94 | lost |
| `rintf` | 2.42 | 2.47 | 2.5 | 2.45 | 1.01 |  |
| `rint` | 2.42 | 2.47 | 2.56 | 2.43 | 1.00 |  |
| `rintl` | 4.88 | 5.03 | 5.2 | 7.91 | 1.03 |  |
| `nearbyintf` | 9.23 | 2.45 | 11.1 | 2.45 | 0.27 | lost |
| `nearbyint` | 9.24 | 2.45 | 10.9 | 2.42 | 0.26 | lost |
| `nearbyintl` | 9.4 | 58.6 | 12.8 | 7.88 | 0.84 | lost |
| `roundevenf` | 2.43 | 2.42 |  | 2.44 | 1.00 | lost |
| `roundeven` | 2.43 | 2.44 |  | 2.42 | 1.00 | lost |
| `roundevenl` | 5.84 | 8.26 |  | 7.4 | 1.27 |  |
| `fabsf` | 2.42 | 2.45 | 2.52 | 2.44 | 1.01 |  |
| `fabs` | 2.42 | 2.45 | 2.53 | 2.44 | 1.01 |  |
| `fabsl` | 5.26 | 5.14 | 5.11 | 4.98 | 0.95 | lost |
| `logbf` | 2.49 | 2.46 | 2.52 | 2.42 | 0.97 | lost |
| `logb` | 2.47 | 2.48 | 2.51 | 2.41 | 0.97 | lost |
| `logbl` | 5.33 | 5.41 | 10.2 | 5.34 | 1.00 |  |
| `significandf` | 3.11 | 2.51 | 2.48 |  | 0.80 | lost |
| `significand` | 2.45 | 2.48 | 2.54 |  | 1.01 |  |
| `significandl` | 5.62 | 5.27 |  |  | 0.94 | lost |
| `nextupf` | 2.4 | 2.46 |  | 4.35 | 1.02 |  |
| `nextup` | 2.41 | 2.45 |  | 2.4 | 1.00 | lost |
| `nextupl` | 5.64 | 8.13 |  | 6.69 | 1.19 |  |
| `nextdownf` | 2.41 | 2.46 |  | 2.41 | 1.00 |  |
| `nextdown` | 2.43 | 2.62 |  | 2.39 | 0.98 | lost |
| `nextdownl` | 5.14 | 12.8 |  | 6.6 | 1.28 |  |
| `fmodf` | 3.94 | 2.53 | 3.32 | 3.32 | 0.64 | lost |
| `fmod` | 3.58 | 2.57 | 3.29 | 3.5 | 0.72 | lost |
| `fmodl` | 11.7 | 10.8 | 6.83 | 22.5 | 0.58 | lost |
| `remainderf` | 9.54 | 3.04 | 4.68 | 9.66 | 0.32 | lost |
| `remainder` | 6.65 | 3.09 | 4.33 | 9.39 | 0.46 | lost |
| `remainderl` | 12.9 | 10.8 | 6.51 | 29.9 | 0.51 | lost |
| `dremf` | 9.33 | 3.02 | 4.34 |  | 0.32 | lost |
| `drem` | 6.49 | 3.07 | 4.35 |  | 0.47 | lost |
| `dreml` | 12.7 | 10.7 |  |  | 0.84 | lost |
| `copysignf` | 2.43 | 2.44 | 2.35 | 2.43 | 0.97 | lost |
| `copysign` | 2.42 | 2.44 | 2.36 | 2.42 | 0.97 | lost |
| `copysignl` | 5.31 | 9.84 | 4.66 | 10.5 | 0.88 | lost |
| `nextafterf` | 2.44 | 2.51 | 2.59 | 2.42 | 0.99 | lost |
| `nextafter` | 2.5 | 2.56 | 2.38 | 2.4 | 0.95 | lost |
| `nextafterl` | 7.93 | 9.68 | 9.82 | 11.3 | 1.22 |  |
| `fdimf` | 2.43 | 2.43 | 2.38 | 2.37 | 0.97 | lost |
| `fdim` | 2.43 | 2.43 | 2.38 | 2.37 | 0.98 | lost |
| `fdiml` | 6.8 | 5.49 | 6.65 | 6.7 | 0.81 | lost |
| `fmaxf` | 2.45 | 2.44 | 2.4 | 2.37 | 0.97 | lost |
| `fmax` | 2.43 | 2.46 | 2.4 | 2.38 | 0.98 | lost |
| `fmaxl` | 13 | 6.14 | 12.4 | 6.85 | 0.47 | lost |
| `fminf` | 2.43 | 2.47 | 2.5 | 2.38 | 0.98 | lost |
| `fmin` | 2.41 | 2.47 | 2.5 | 2.37 | 0.98 | lost |
| `fminl` | 13 | 6.11 | 12.7 | 6.94 | 0.47 | lost |
| `fmaxmagf` | 2.43 | 2.46 |  |  | 1.02 |  |
| `fmaxmag` | 2.42 | 2.46 |  |  | 1.02 |  |
| `fmaxmagl` | 8 | 5.3 |  |  | 0.66 | lost |
| `fminmagf` | 2.42 | 2.46 |  |  | 1.02 |  |
| `fminmag` | 2.41 | 2.46 |  |  | 1.02 |  |
| `fminmagl` | 8.39 | 6.47 |  |  | 0.77 | lost |
| `fmaximumf` | 2.35 | 2.45 |  | 2.35 | 1.00 |  |
| `fmaximum` | 2.36 | 2.45 |  | 2.35 | 0.99 | lost |
| `fmaximuml` | 12.4 | 5.21 |  | 6.73 | 0.42 | lost |
| `fminimumf` | 2.29 | 2.44 |  | 2.34 | 1.02 |  |
| `fminimum` | 2.33 | 2.44 |  | 2.35 | 1.01 |  |
| `fminimuml` | 12.4 | 5.2 |  | 7.21 | 0.42 | lost |
| `fmaximum_numf` | 2.31 | 2.46 |  | 2.36 | 1.02 |  |
| `fmaximum_num` | 2.36 | 2.48 |  | 2.39 | 1.01 |  |
| `fmaximum_numl` | 12.7 | 5.19 |  | 11.6 | 0.41 | lost |
| `fminimum_numf` | 2.42 | 2.5 |  | 2.42 | 1.00 |  |
| `fminimum_num` | 2.42 | 2.5 |  | 2.43 | 1.00 |  |
| `fminimum_numl` | 13.3 | 5.1 |  | 9.73 | 0.38 | lost |
| `fmaximum_magf` | 2.43 | 2.5 |  | 2.38 | 0.98 | lost |
| `fmaximum_mag` | 2.42 | 2.48 |  | 2.38 | 0.98 | lost |
| `fmaximum_magl` | 7.67 | 5.25 |  | 5.28 | 0.68 | lost |
| `fminimum_magf` | 2.42 | 2.49 |  | 2.39 | 0.99 | lost |
| `fminimum_mag` | 2.41 | 2.48 |  | 2.39 | 0.99 | lost |
| `fminimum_magl` | 7.58 | 5.87 |  | 5.38 | 0.71 | lost |
| `fmaximum_mag_numf` | 2.46 | 2.49 |  | 2.38 | 0.97 | lost |
| `fmaximum_mag_num` | 2.45 | 2.48 |  | 2.37 | 0.97 | lost |
| `fmaximum_mag_numl` | 7.82 | 5.47 |  | 5.13 | 0.66 | lost |
| `fminimum_mag_numf` | 2.42 | 2.47 |  | 2.39 | 0.99 | lost |
| `fminimum_mag_num` | 2.47 | 2.46 |  | 2.35 | 0.95 | lost |
| `fminimum_mag_numl` | 7.8 | 5.74 |  | 5.27 | 0.68 | lost |
| `scalbf` | 3.26 | 2.63 | 2.59 |  | 0.79 | lost |
| `scalb` | 2.48 | 2.61 | 2.42 |  | 0.98 | lost |
| `scalbl` | 13 | 14.4 |  |  | 1.11 |  |
| `expl` |  | 15.3 | 24.5 |  |  | missing |
| `exp2l` |  | 11.5 | 9.51 |  |  | missing |
| `exp10l` |  | 17.1 | 151 |  |  | missing |
| `expm1l` |  | 18 | 11.5 |  |  | missing |
| `exp2m1l` |  | 14.3 |  |  |  | missing |
| `exp10m1l` |  | 17.5 |  |  |  | missing |
| `logl` |  | 23.8 | 18 |  |  | missing |
| `log2l` |  | 20.9 | 17.9 |  |  | missing |
| `log10l` |  | 20.6 | 17.8 |  |  | missing |
| `log1pl` |  | 21.2 | 18.3 |  |  | missing |
| `log2p1l` |  | 23.4 |  |  |  | missing |
| `log10p1l` |  | 23.1 |  |  |  | missing |
| `sinl` |  | 122 | 31.1 |  |  | missing |
| `cosl` |  | 119 | 31.3 |  |  | missing |
| `tanl` |  | 99.5 | 59.9 |  |  | missing |
| `asinl` |  | 22.5 | 49.7 |  |  | missing |
| `acosl` |  | 45.3 | 43.4 |  |  | missing |
| `atanl` |  | 37.8 | 38.4 |  |  | missing |
| `sinpil` |  | 65.5 |  |  |  | missing |
| `cospil` |  | 61.4 |  |  |  | missing |
| `tanpil` |  | 63.4 |  |  |  | missing |
| `asinpil` |  | 27.6 |  |  |  | missing |
| `acospil` |  | 48.1 |  |  |  | missing |
| `atanpil` |  | 43.2 |  |  |  | missing |
| `sinhl` |  | 36.7 | 19.5 |  |  | missing |
| `coshl` |  | 40.4 | 30.5 |  |  | missing |
| `tanhl` |  | 19.6 | 17.6 |  |  | missing |
| `asinhl` |  | 45.5 | 22.6 |  |  | missing |
| `acoshl` |  | 35.2 | 35.2 |  |  | missing |
| `atanhl` |  | 50.7 | 27.8 |  |  | missing |
| `erfl` |  | 59.8 | 69.7 |  |  | missing |
| `erfcl` |  | 67.2 | 77.2 |  |  | missing |
| `lgammal` |  | 54.4 | 31.2 |  |  | missing |
| `tgammal` |  | 514 | 204 |  |  | missing |
| `cbrtl` |  | 52.2 | 15.7 |  |  | missing |
| `rsqrtl` |  | 5.25 |  |  |  | missing |
| `j0l` |  | 421 |  |  |  | missing |
| `j1l` |  | 435 |  |  |  | missing |
| `y0l` |  | 417 |  |  |  | missing |
| `y1l` |  | 395 |  |  |  | missing |
| `powl` |  | 326 | 155 |  |  | missing |
| `atan2l` |  | 38.5 | 40 | 150 |  | missing |
| `hypotl` |  | 13.3 | 12.4 |  |  | missing |
| `powrl` |  | 320 |  |  |  | missing |
| `atan2pil` |  | 40.3 |  |  |  | missing |

