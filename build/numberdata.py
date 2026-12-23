#!/usr/bin/env python3
"""Writes prim/numberdata.ll: powers of ten for reading and printing numbers. usage: numberdata.py > prim/numberdata.ll

powers: for each q from -342 to 308, the first 128 bits of 5^q: rounded down when q >= 0, up when q < 0,
as Lemire's paper "Number Parsing at a Gigabyte per Second" (2021) defines them. Computed here from integers.
tens: 10^0 to 10^22, which a double holds exactly."""
import struct

def power(q):
    if q >= 0:
        v = 5 ** q
        n = v.bit_length()
        return v << (128 - n) if n <= 128 else v >> (n - 128)
    d = 5 ** -q
    z = d.bit_length()                      # the least z with 2^z > d
    if q >= -27:
        return (1 << (z + 127)) // d + 1    # exact enough to see a tie
    c = (1 << (2 * z + 128)) // d + 1
    return c >> (c.bit_length() - 128)
words = []
for q in range(-342, 309):
    c = power(q)
    assert c.bit_length() == 128
    words += [c >> 64, c & (2 ** 64 - 1)]
tens = [struct.unpack('<Q', struct.pack('<d', float(10 ** k)))[0] for k in range(23)]
print('''; Written by build/numberdata.py. Don't edit.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"''')
for name, v in (('powers', words), ('tens', tens)):
    print(f'@bln_{name} = internal constant [{len(v)} x i64] [{", ".join(f"i64 {x - (1 << 64) if x >> 63 else x}" for x in v)}], align 64')
    print(f'define i64 @blp_n_{name}() alwaysinline nounwind {{ ret i64 ptrtoint (ptr @bln_{name} to i64) }}')
