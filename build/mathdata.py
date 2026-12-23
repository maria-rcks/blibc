#!/usr/bin/env python3
"""Writes prim/mathdata.ll from the tables of musl's mathematics. usage: mathdata.py MUSL/src/math > prim/mathdata.ll"""
import re, struct, sys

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
two = re.search(r'ipio2\[\] = \{(.*?)#if', r, re.S)[1]
out['pi_digits'] = [int(x, 16) for x in re.findall(r'0x[0-9A-F]+', two)]
out['pi_parts'] = floats(block(r, 'PIo2[]'))
want = dict(exp_poly=4, exp_tab=256, log_poly1=11, log_poly=5, log_tab=256, log_tab2=256, log2_poly1=10, log2_poly=6, log2_tab=128, log2_tab2=128, pow_poly=7, pow_tab=384, pi_digits=66, pi_parts=8)
for k, n in want.items():
    assert len(out[k]) == n, (k, len(out[k]), n)
print('''; Written by build/mathdata.py from musl's tables. Don't edit. The tables of exp, log, log2 and pow are
; Copyright (c) 2018, Arm Limited, MIT license. The digits of 2/pi are from FreeBSD's msun: Copyright (C)
; 1993 by Sun Microsystems, Inc. All rights reserved. Permission to use, copy, modify, and distribute this
; software is freely granted, provided that this notice is preserved. See THIRD-PARTY.md.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"''')
for k, v in out.items():
    print(f'@blm_{k} = internal constant [{len(v)} x i64] [{", ".join(f"i64 {x - (1 << 64) if x >> 63 else x}" for x in v)}], align 32')
    print(f'define i64 @blp_m_{k}() alwaysinline nounwind {{ ret i64 ptrtoint (ptr @blm_{k} to i64) }}')
