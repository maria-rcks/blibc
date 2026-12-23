#!/usr/bin/env python3
"""The constants of src/big.blood and src/quads.blood, 192 bits each, and of src/fixed.blood, 128 bits. usage: quaddata.py > prim/quaddata.ll
Needs mpmath. A fraction is three words, the highest first. A number has a word before them: its exponent times 2, plus 1 when it is
below 0. The first of the three words has its highest bit set, and stands for 1 to 2."""
from mpmath import mp, mpf, log, atan, pi, sqrt, factorial, euler, floor, frexp
mp.prec = 17400
M = (1 << 64) - 1
def words(n, k): return [(n >> (64 * (k - 1 - i))) & M for i in range(k)]
def part(x): return words(int(floor(x * mpf(2) ** 192 + 0.5)), 3)
def number(x):
    if x == 0: return [0, 0, 0, 0]
    m, e = frexp(abs(x)); n = int(floor(m * mpf(2) ** 192 + 0.5)); e = int(e) - 1
    if n >> 192: n >>= 1; e += 1
    return [((e * 2) | (x < 0)) & M] + words(n, 3)
two_pi = 2 / pi; T = 266
with mp.workprec(400):
    tables = {
        'odd': [w for k in range(1, 19) for w in part(mpf(1) / (2 * k + 1))],
        'exp': [w for k in range(2, 23) for w in part(1 / factorial(k))],
        'sin': [w for k in range(1, 24) for w in part(1 / factorial(2 * k + 1))],
        'cos': [w for k in range(1, 24) for w in part(1 / factorial(2 * k))],
        'pow': [w for j in range(64) for w in number(mpf(2) ** (mpf(j) / 64))[1:]],
        'ln': [w for i in range(45, 92) for w in number(log(mpf(i) / 64))],
        'atan': [w for j in range(33) for w in number(atan(mpf(j) / 32))],
        'const': [w for x in (log(2), pi / 2, 2 / sqrt(pi), 1 / log(10), euler, 1 / pi) for w in number(x)]}
    # for src/fixed.blood: 2^(j/128) in 128 bits, the first of which stands for 1
    tables['two'] = [w for j in range(128) for w in words(int(floor(mpf(2) ** (mpf(j) / 128) * mpf(2) ** 127 + 0.5)), 2)]
    # and for its logarithm, by the first 7 bits after the point of x: a near number C of 1/256 to 1/x, or to 2/x and then plus 65536, and
    # -ln(C / 256) as three words, the first of which is whole
    rows = []
    for j in range(128):
        up = j >= 53
        c = 256 if j in (0, 127) else int(floor((512 if up else 256) / (1 + (mpf(j) + 0.5) / 128) + 0.5))
        rows += [c + (65536 if up else 0)] + words(int(floor(-log(mpf(c) / 256) * mpf(2) ** 128 + 0.5)) & ((1 << 192) - 1), 3)
    tables['lines'] = rows
tables['turn'] = [0, 0, 0] + words(int(floor(two_pi * mpf(2) ** (64 * T))), T)
print('; Written by build/quaddata.py: constants of 192 bits for _Float128 and the Bessel functions of long double. Don\'t edit.')
print('target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"\ntarget triple = "x86_64-unknown-linux-gnu"')
for n, t in tables.items():
    print(f'@blq_{n} = internal constant [{len(t)} x i64] [{", ".join("i64 " + str(w if w >> 63 == 0 else w - (1 << 64)) for w in t)}], align 64')
    print(f'define i64 @blp_q_{n}() alwaysinline nounwind {{ ret i64 ptrtoint (ptr @blq_{n} to i64) }}')
