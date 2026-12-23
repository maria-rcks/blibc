#!/usr/bin/env python3
"""Writes prim/unicode.ll: what this system's C library says about every character in C.UTF-8, asked
through its public functions, as sorted runs. Run it on a machine with glibc: unicode.py > prim/unicode.ll"""
import ctypes, sys

l = ctypes.CDLL(None)
assert l.setlocale(6, b'C.UTF-8'), 'no C.UTF-8 here'
l.towupper.argtypes = l.towlower.argtypes = [ctypes.c_uint32]
l.towupper.restype = l.towlower.restype = ctypes.c_uint32
l.wcwidth.argtypes = [ctypes.c_int32]
names = ['upper', 'lower', 'alpha', 'digit', 'xdigit', 'space', 'print', 'graph', 'blank', 'cntrl', 'punct', 'alnum']
fs = [getattr(l, 'isw' + n) for n in names]
kinds, up, low, seen = [], [], [], {}
last = lastu = lastl = None
for c in range(0x110000):
    w = l.wcwidth(c)
    v = sum(1 << i for i, f in enumerate(fs) if f(c)) | (w + 1) << 12
    if v != last:
        kinds.append((c, seen.setdefault(v, len(seen))))
        last = v
    du, dl = l.towupper(c) - c, l.towlower(c) - c
    # a run is a start, a length and what to add; every other character of a run when it alternates
    for run, d in ((up, du), (low, dl)):
        if d:
            r = run[-1] if run else None
            if r and r[2] == d and c - (r[0] + (r[1] - 1) * r[3]) in ((1, 2) if r[1] == 1 else (r[3],)):
                r[3] = c - r[0] if r[1] == 1 else r[3]
                r[1] += 1
            else:
                run.append([c, 1, d, 1])
assert len(seen) < 2048
arr = lambda n, t, v: f'@{n} = internal constant [{len(v)} x {t}] [{", ".join(f"{t} {x}" for x in v)}], align 8\n'
print('''; Written by build/unicode.py from the answers of glibc's C.UTF-8 locale. Don't edit.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
; first character << 11 | index of what holds from there on''')
sys.stdout.write(arr('blc_uk', 'i32', [(c << 11 | i) - (1 << 32 if (c << 11 | i) >> 31 else 0) for c, i in kinds]))
print('; 12 class bits in the order of build/unicode.py, and the width plus one above them')
sys.stdout.write(arr('blc_uv', 'i32', list(seen)))
print('; case: first character, how many, what to add, step')
sys.stdout.write(arr('blc_uu', 'i32', [x for r in up for x in r]))
sys.stdout.write(arr('blc_ul', 'i32', [x for r in low for x in r]))
for n, g, k in (('kinds', 'blc_uk', len(kinds)), ('values', 'blc_uv', len(seen)), ('up', 'blc_uu', len(up)), ('low', 'blc_ul', len(low))):
    print(f'define i64 @blp_u_{n}() alwaysinline nounwind {{ ret i64 ptrtoint (ptr @{g} to i64) }}')
    print(f'define i64 @blp_u_{n}_n() alwaysinline nounwind {{ ret i64 {k} }}')
