#!/usr/bin/env python3
"""The polynomials and tables of src/quick.blood, functions of a float in double arithmetic. usage: floatdata.py > prim/floatdata.ll
Needs mpmath. Each polynomial is the best one for its interval and weight, by Remez's exchange, with coefficients rounded to
double; standard error gets the largest error of each, in bits."""
import struct, sys
from concurrent.futures import ProcessPoolExecutor
from mpmath import mp, mpf, matrix, lu_solve, log, exp, asin, atan, sqrt, erf, erfc, gamma, loggamma, sin, cos, tan, pi, cosh, sinh

mp.prec = 160
def remez(f, powers, a, b, weight=lambda x: 1, rounds=12):
    """Coefficients c with sum c_i x^powers_i near f on [a, b], and the largest of |error * weight|."""
    a, b, n = mpf(a), mpf(b), len(powers)
    xs = [(a + b) / 2 - (b - a) / 2 * cos(pi * mpf(2 * i + 1) / (2 * n + 2)) for i in range(n + 1)]
    grid = [(a + b) / 2 - (b - a) / 2 * cos(pi * mpf(i) / (24 * n)) for i in range(24 * n + 1)]
    fs, ws = [f(x) for x in grid], [weight(x) for x in grid]
    for _ in range(rounds):
        m, r = matrix(n + 1, n + 1), matrix(n + 1, 1)
        for i, x in enumerate(xs):
            for j, p in enumerate(powers): m[i, j] = x ** p
            m[i, n] = (-1) ** i / weight(x)
            r[i] = f(x)
        c = lu_solve(m, r)
        e = [(sum(c[j] * x ** p for j, p in enumerate(powers)) - y) * w for x, y, w in zip(grid, fs, ws)]
        # one extreme for each run of one sign, then the n + 1 neighbours with the largest least one
        peaks, k = [], 0
        for i in range(1, len(e) + 1):
            if i == len(e) or (e[i] > 0) != (e[k] > 0):
                peaks.append(max(range(k, i), key=lambda q: abs(e[q]))); k = i
        while len(peaks) > n + 1:
            peaks.pop(0 if abs(e[peaks[0]]) < abs(e[peaks[-1]]) else -1)
        if len(peaks) < n + 1: break
        new = [grid[p] for p in peaks]
        if new == xs: break
        xs = new
    c = [mpf(float(c[j])) for j in range(n)]
    worst = max(abs((sum(cj * x ** p for cj, p in zip(c, powers)) - y) * w) for x, y, w in zip(grid, fs, ws))
    return [float(x) for x in c], worst
def bits(w): return float(log(w, 2)) if w else -999.0
def word(x): return struct.unpack('<q', struct.pack('<d', float(x)))[0]
tables = {}
def table(name, values): tables[name] = [word(v) for v in values]
def poly(name, f, powers, a, b, weight=lambda x: 1):
    c, w = remez(f, powers, a, b, weight)
    tables[name] = [word(x) for x in c]
    print(f'{name}: {len(c)} terms, 2^{bits(w):.1f}', file=sys.stderr)
nz = lambda x, lim, g: lim if x == 0 else g(x)

# --- 2^(r / 32) - 1 = r (c0 + c1 r + c2 r^2 + ..) for |r| <= 1/2
L32 = log(mpf(2)) / 32
poly('powm1', lambda r: nz(r, L32, lambda r: mp.expm1(r * L32) / r), [0, 1, 2, 3], -0.5, 0.5, lambda r: 32 / log(mpf(2)))
# --- logarithm: 64 pieces of the bits between 0x3fe5e.. and one binade more, 1 in the middle of a piece whose factor is 1
OFF = 0x3fe6000000000000 - (1 << 45)
inv, lg = [], []
for i in range(64):
    lo, hi = (struct.unpack('<d', struct.pack('<Q', OFF + ((i + d) << 46)))[0] for d in (0, 1))
    c = 1.0 if lo <= 1.0 < hi else float(mpf(2) / (mpf(lo) + mpf(hi)))
    inv.append(c); lg.append(0.0 if c == 1.0 else float(-log(mpf(c))))
table('ln', [x for p in zip(inv, lg) for x in p])
# log(1 + r) = r + r^2 (c0 + c1 r + ..), relative to r
poly('ln_poly', lambda r: nz(r, mpf(-1) / 2, lambda r: (mp.log1p(r) - r) / r ** 2), [0, 1, 2, 3, 4], -1 / 127, 1 / 127, lambda r: abs(r) + mpf(2) ** -30)
# --- arcs: asin(s) = s + s z P(z), z = s^2 up to 1/4; atan(q) = q + q z P(z), z = q^2 up to 1
poly('asin', lambda z: nz(z, mpf(1) / 6, lambda z: (asin(sqrt(z)) / sqrt(z) - 1) / z), range(8), 0, 0.25, lambda z: z)
poly('atan', lambda z: nz(z, mpf(-1) / 3, lambda z: (atan(sqrt(z)) / sqrt(z) - 1) / z), range(12), 0, 1, lambda z: z)
# --- tan(y) = y + y z P(z), z = y^2 up to (pi / 4)^2 and a little; and tan(k / 32) in two parts for the double function
poly('tan', lambda z: nz(z, mpf(1) / 3, lambda z: (tan(sqrt(z)) / sqrt(z) - 1) / z), range(8), 0, mpf(0.62), lambda z: z)
rows = []
for k in range(-26, 27):
    t = tan(mpf(k) / 32); h = float(t)
    rows += [h, float(t - mpf(h))]
table('tans', rows)
# --- erf: x P(x^2) up to 1/2, then a polynomial for each 1/8 up to 4, around its middle
poly('erf_small', lambda z: nz(z, 2 / sqrt(pi), lambda z: erf(sqrt(z)) / sqrt(z)), range(6), 0, 0.25)
rows = []
for i in range(4, 32):
    m = mpf(2 * i + 1) / 16
    c, w = remez(lambda d: erf(m + d), range(7), mpf(-1) / 16, mpf(1) / 16)
    rows += c
table('erf', rows)
# --- erfc(x) = e^(-x^2) g(x): g by the exponent of x and its first three bits, from 1/2 to 16, around the middle of each piece
rows, worst = [], 0
for e in range(-1, 4):
    for i in range(8):
        w = mpf(2) ** (e - 3); m = mpf(2) ** e + (i + mpf(1) / 2) * w
        c, bad = remez(lambda d: erfc(m + d) * exp((m + d) ** 2), range(7), -w / 2, w / 2, lambda d: m)
        rows += c; worst = max(worst, bad)
table('erfc', rows)
print(f'erfc: 2^{bits(worst):.1f}', file=sys.stderr)
# --- log gamma(x) - ((x - 1/2) log x - x + log(2 pi) / 2), times x, in 1/x^2: from 7 on
poly('stirling', lambda z: nz(z, mpf(1) / 12, lambda z: (loggamma(1 / sqrt(z)) - ((1 / sqrt(z) - mpf(1) / 2) * log(1 / sqrt(z)) - 1 / sqrt(z) + log(2 * pi) / 2)) / sqrt(z)), range(4), 0, mpf(1) / 49)
# --- gamma(2 + d) for d from 0 to 1, around the middle of each eighth
rows, worst = [], 0
for i in range(8):
    m = 2 + mpf(2 * i + 1) / 16
    c, bad = remez(lambda d: gamma(m + d), range(6), mpf(-1) / 16, mpf(1) / 16)
    rows += c; worst = max(worst, bad)
table('gamma', rows)
print(f'gamma: 2^{bits(worst):.1f}', file=sys.stderr)
print('; Written by build/floatdata.py: polynomials and tables for functions of a float. Don\'t edit.\ntarget datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"\ntarget triple = "x86_64-unknown-linux-gnu"')
for n, v in tables.items():
    print(f'@blf_{n} = internal constant [{len(v)} x i64] [' + ', '.join(f'i64 {x}' for x in v) + '], align 64')
    print(f'define i64 @blp_f_{n}() alwaysinline nounwind {{ ret i64 ptrtoint (ptr @blf_{n} to i64) }}')
