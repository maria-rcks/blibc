#!/usr/bin/env python3
"""damage.py GOOD OUT N: N damaged copies of a small library, ten to a folder. Its headers and tables are hit: single bytes,
words that are huge or negative, missing ends. Always the same ones."""
import os, random, struct, sys

good, out, n = open(sys.argv[1], 'rb').read(), sys.argv[2], int(sys.argv[3])
r = random.Random(20261223)
ph, phn = struct.unpack_from('<Q', good, 32)[0], struct.unpack_from('<H', good, 56)[0]
heads = [struct.unpack_from('<IIQQQQQQ', good, ph + i * 56) for i in range(phn)]
dyn = next(h for h in heads if h[0] == 2)
first = next(h for h in heads if h[0] == 1)
zones = [(0, 64), (ph, ph + phn * 56), (dyn[2], dyn[2] + dyn[5]), (ph + phn * 56, first[2] + first[5])]
words = [0, 1, 7, 8, 0xff, 0x7fffffff, 0x80000000, 0xffffffff, 1 << 40, (1 << 63) - 1, 1 << 63, (1 << 64) - 1, (1 << 64) - 8, 4096, 0x400000000000]
for i in range(n):
    b = bytearray(good)
    for _ in range(r.choice((1, 1, 1, 2, 4, 12))):
        lo, hi = r.choice(zones)
        at = r.randrange(lo, hi)
        k = r.randrange(5)
        if k == 0:
            b[at] = r.randrange(256)
        elif k == 1:
            b[at] ^= 1 << r.randrange(8)
        elif k == 2 and hi - 8 > lo:
            at = lo + (at - lo) // 8 * 8
            b[at:at + 8] = struct.pack('<Q', r.choice(words))
        elif k == 3 and hi - 4 > lo:
            at = lo + (at - lo) // 4 * 4
            b[at:at + 4] = struct.pack('<I', r.choice(words) & 0xffffffff)
        elif k == 4 and r.random() < .1:
            del b[r.randrange(1, len(b)):]
            break
    d = f'{out}/{i // 10:04}'
    os.makedirs(d, exist_ok=True)
    open(f'{d}/{i % 10}.so', 'wb').write(b)
# and one that is whole, but whose data can be executed
b = bytearray(good)
for i, h in enumerate(heads):
    if h[0] == 1 and h[1] & 2:
        struct.pack_into('<I', b, ph + i * 56 + 4, 7)
open(os.path.dirname(out) + '/wx.so', 'wb').write(b)
