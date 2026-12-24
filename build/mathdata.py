#!/usr/bin/env python3
"""Writes prim/mathdata.ll from the tables of musl's mathematics. usage: mathdata.py MUSL/src/math > prim/mathdata.ll"""
import re, struct, sys
from fractions import Fraction

d = sys.argv[1]
text = lambda f: re.sub(r'//.*|/\*.*?\*/', '', re.sub(r'/\*.*?\*/', '', open(f'{d}/{f}').read(), flags=re.S))
def num(s):
    v = 1.0
    for part in s.replace(' ', '').split('*'):
        v *= float.fromhex(part) if '0x' in part else float(part)
    return struct.unpack('<Q', struct.pack('<d', v))[0]
def block(t, name):
    i = t.index(name); i = t.index('{', i); depth = 0
    for j in range(i, len(t)):
        depth += (t[j] == '{') - (t[j] == '}')
        if not depth: return t[i + 1:j]
floats = lambda s: [num(x) for x in re.findall(r'-?0x[0-9a-fA-F.]+p[-+]?\d+(?:\s*\*\s*-?\d+)?|-?0x[0-9a-f.]+(?![\w.])|(?<![\w.])-?\d+\.?\d*(?:e[-+]\d+)?(?![\w.])', s)]
e, l, l2, p, r = text('exp_data.c'), text('log_data.c'), text('log2_data.c'), text('pow_data.c'), text('__rem_pio2_large.c')
out = {}
order5 = re.search(r'#elif EXP_POLY_ORDER == 5|#if EXP_POLY_ORDER == 5', e)
out['exp_poly'] = floats(block(e, '.poly ='))[:4]
out['exp_tab'] = [int(x, 16) for x in re.findall(r'0x[0-9a-f]+', re.sub(r'#.*', '', block(e, '.tab')))]
out['log_poly1'], out['log_poly'] = floats(block(l, '.poly1')), floats(block(l, '.poly ='))
out['log_tab'] = floats(block(l, '.tab ='))
out['log_tab2'] = floats(block(l, '.tab2'))
out['log2_poly1'], out['log2_poly'] = floats(block(l2, '.poly1')), floats(block(l2, '.poly ='))
out['log2_tab'], out['log2_tab2'] = floats(block(l2, '.tab =')), floats(block(l2, '.tab2'))
out['pow_poly'] = floats(block(p, '.poly'))
rows = re.findall(r'A\(([^,]+),([^,]+),([^)]+)\)', p[p.index('.tab'):])
out['pow_tab'] = [num(x) for row in rows if 'a' not in row[0].split('x')[0] for x in row]
want = dict(exp_poly=4, exp_tab=256, log_poly1=11, log_poly=5, log_tab=256, log_tab2=256, log2_poly1=10, log2_poly=6, log2_tab=128, log2_tab2=128, pow_poly=7, pow_tab=384)
for k, n in want.items():
    assert len(out[k]) == n, (k, len(out[k]), n)
def nearest(v):
    """The bits of the double next to a fraction."""
    return struct.unpack('<Q', struct.pack('<d', v.numerator / v.denominator))[0]
def value(b):
    return Fraction(struct.unpack('<d', struct.pack('<Q', b))[0])
def arc(c):
    """atan of a fraction from 0 to 1, far more exact than two doubles."""
    if c > Fraction(1, 4):    # atan(c) = atan(1/4) + atan((c - 1/4) / (1 + c/4))
        return arc(Fraction(1, 4)) + arc((c - Fraction(1, 4)) / (1 + c / 4))
    return sum((-1) ** n * c ** (2 * n + 1) / (2 * n + 1) for n in range(34))
# For each c = k/64: atan(c + d) = c + d + t + (a1 - 1) d + a2 d^2 + ... + a8 d^8, with t in two parts; and c. blibc's own
tab = []
for k in range(65):
    c = Fraction(k, 64)
    u = 1 / (1 + c * c)
    b = [u, -2 * c * u * u]    # 1/(1 + (c + d)^2) as a series, of which atan is the integral
    while len(b) < 8:
        b.append(-u * (2 * c * b[-1] + b[-2]))
    t = arc(c) - c
    tab += [nearest(t), nearest(t - value(nearest(t))), nearest(b[0] - 1)] + [nearest(b[n] / (n + 1)) for n in range(1, 8)] + [nearest(c), 0]
out['atan_tab'] = tab
half = 2 * (4 * arc(Fraction(1, 5)) - arc(Fraction(1, 239)))    # pi/2, by Machin
# the nearest axis in two parts, and the sign of the angle from there: to the right, steep, to the left, both
out['atan_axes'] = [x for v, sign in ((Fraction(0), 0), (half, 1), (2 * half, 1), (half, 0)) for x in (nearest(v), nearest(v - value(nearest(v))), sign << 63, 0)]
print('''; Written by build/mathdata.py from musl's tables. Don't edit. The tables of exp, log, log2 and pow are
; Copyright (c) 2018, Arm Limited, MIT license. See THIRD-PARTY.md. atan_tab is calculated there.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"''')
for k, v in out.items():
    print(f'@blm_{k} = internal constant [{len(v)} x i64] [{", ".join(f"i64 {x - (1 << 64) if x >> 63 else x}" for x in v)}], align 32')
    print(f'define i64 @blp_m_{k}() alwaysinline nounwind {{ ret i64 ptrtoint (ptr @blm_{k} to i64) }}')
