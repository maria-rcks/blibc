#!/usr/bin/env python3
"""damage.py GOOD OUT N [SEED]: 2 * N damaged copies of a small library, ten to a folder. In the first N its headers and tables
are hit: single bytes, words that are huge or negative, missing ends. In the others the tables can be written as well, as patchelf
leaves them, entries of the dynamic section get another meaning, and relocations write over what was checked before. The same seed
gives the same files. The library's code is replaced by returns, so that whatever a damaged table leads to may run, and any crash is
the loader's. A file whose damage puts something else where the code should be is made whole again: no loader can tell."""
import os, random, struct, sys

good, out, n = open(sys.argv[1], 'rb').read(), sys.argv[2], int(sys.argv[3])
r = random.Random(int(sys.argv[4]) if len(sys.argv) > 4 else 20261223)
ph, phn = struct.unpack_from('<Q', good, 32)[0], struct.unpack_from('<H', good, 56)[0]
heads = [struct.unpack_from('<IIQQQQQQ', good, ph + i * 56) for i in range(phn)]
dyn = next(h for h in heads if h[0] == 2)
first = next(h for h in heads if h[0] == 1)
zones = [(0, 64), (ph, ph + phn * 56), (dyn[2], dyn[2] + dyn[5]), (ph + phn * 56, first[2] + first[5])]
words = [0, 1, 7, 8, 0xff, 0x7fffffff, 0x80000000, 0xffffffff, 1 << 40, (1 << 63) - 1, 1 << 63, (1 << 64) - 1, (1 << 64) - 8, 4096, 0x400000000000]
entries = {t: (k, v) for k in range(dyn[2], dyn[2] + dyn[5], 16) for t, v in [struct.unpack_from('<QQ', good, k)]}
rela, relas = entries[7][1], entries[8][1] // 24


def anything(b):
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


def harder(b):
    b[ph + heads.index(first) * 56 + 4] |= 2
    k = r.randrange(4)
    if k < 2:
        at = dyn[2] + r.randrange(dyn[5] // 16) * 16
        if k == 0:
            struct.pack_into('<Q', b, at, r.choice((21, 0x6ffffff9, 0x7fffffff, 7, 23, 17, 3, 36, 4, 0x6ffffffc)))
        else:
            struct.pack_into('<Q', b, at + 8, max(0, struct.unpack_from('<Q', b, at + 8)[0] + r.choice((-4096, -8, -1, 1, 8, 4096, 8192))))
    if k > 0:
        for _ in range(r.choice((1, 3, 8))):
            at = rela + r.randrange(relas) * 24
            struct.pack_into('<Q', b, at, r.randrange(0, first[2] + first[5]))
            if r.random() < .5:
                struct.pack_into('<Q', b, at + 8, r.choice((8, 1, 6, 7, 2, 10, 16, 17, 18, 36, 37)) | r.randrange(8) << 32)
            if r.random() < .5:
                struct.pack_into('<q', b, at + 16, r.choice((0, 1, -1, 0x1000, 0x3df0, 1 << 40, -(1 << 40))))
    if r.random() < .5:
        anything(b)


def segments(b):
    if len(b) < 64:
        return []
    at, count = struct.unpack_from('<Q', b, 32)[0], struct.unpack_from('<H', b, 56)[0]
    return [struct.unpack_from('<IIQQQQQQ', b, at + i * 56) for i in range(count) if at + i * 56 + 56 <= len(b)]


quiet = bytearray(good)
for h in heads:
    if h[0] == 1 and h[1] & 1:
        quiet[h[2]:h[2] + h[5]] = b'\xc3' * h[5]
whole = 0
for i in range(2 * n):
    b = bytearray(quiet)
    anything(b) if i < n else harder(b)
    if any(h[0] == 1 and h[1] & 1 and b[h[2]:h[2] + h[5]].strip(b'\xc3') for h in segments(b)):
        b, whole = quiet, whole + 1
    d = f'{out}/{i // 10:05}'
    os.makedirs(d, exist_ok=True)
    open(f'{d}/{i % 10}.so', 'wb').write(b)
print(f'{2 * n} damaged libraries, of which {whole} were made whole again')
# and one that is whole, but whose data can be executed
b = bytearray(good)
for i, h in enumerate(heads):
    if h[0] == 1 and h[1] & 2:
        struct.pack_into('<I', b, ph + i * 56 + 4, 7)
open(os.path.dirname(out) + '/wx.so', 'wb').write(b)
