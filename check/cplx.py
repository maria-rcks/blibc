#!/usr/bin/env python3
"""cplx.py GLIBC OURS: compares two outputs of `cplx special`. A pair differs when a part is another kind of answer (no
number, infinite, zero, or another sign), or further off than 64 units in the last place: exactness is judged elsewhere. For cpow, whose answers are far off in glibc,
the unit is that of the larger part, and beside an infinite part nothing is known of the other."""
import sys
BITS = {'f': 24, '': 53, 'l': 64}
LEAST = {'f': -149, '': -1074, 'l': -16445}
def num(s):
    neg = s[0] == '-'
    m, e = s.lstrip('-')[2:].split('p')
    a, _, b = m.partition('.')
    v = int(a + b, 16)
    return neg, v, int(e) - 4 * len(b)
def same(a, b, t):
    if a == b: return True
    if 'nan' in (a, b) or 'inf' in a or 'inf' in b: return False
    (n, x, e), (m, y, f) = num(a), num(b)
    low = min(e, f, LEAST[t])
    x <<= e - low; y <<= f - low
    if n != m or (x == 0) != (y == 0): return False
    unit = max(max(x, y).bit_length() - BITS[t], LEAST[t] - low)
    return abs(x - y) <= 64 << unit
for p, q in zip(open(sys.argv[1]), open(sys.argv[2])):
    if p == q: continue
    name = p.split('(')[0]
    t = name[-1] if name[-1] in 'fl' else ''
    (l, a), (r, b) = p.rstrip('\n').split(') = '), q.rstrip('\n').split(') = ')
    if name.startswith('cpow') and 'inf' in a and 'inf' in b and 'nan' not in a + b: continue
    if name.startswith('cpow') and 'nan' not in a + b and 'inf' not in a + b:
        x, y = ([(-v if n else v, e) for n, v, e in map(num, z.split())] for z in (a, b))
        low = min([LEAST[t]] + [e for z in (x, y) for _, e in z])
        x, y = ([v << (e - low) for v, e in z] for z in (x, y))
        if max(abs(i - j) for i, j in zip(x, y)) <= max(max(map(abs, x + y)) >> (BITS[t] - (12 if t != 'l' else 20)), 2 << (LEAST[t] - low)): continue
    if not all(same(x, y, t) for x, y in zip(a.split(), b.split())): print(f'< {l}) = {a}    ours {b}')
