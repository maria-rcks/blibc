#!/usr/bin/env python3
"""reals.py GLIBC OURS: compares two outputs of `reals special`, line by line, and prints the pairs that differ in a
way that counts, with what differs first:
  value    another kind of answer, or more than one unit in the last place (three when rounding isn't to nearest)
  exact    any difference, for functions whose answer is exact
  errno    another error number          flags    invalid, division by zero or overflow raised by only one
Underflow alone isn't counted: C leaves open when a result is `tiny`."""
import sys

EXACT = set("""floor ceil trunc round rint nearbyint roundeven fabs logb significand nextup nextdown fmod remainder drem copysign
nextafter fdim fmax fmin fmaxmag fminmag fmaximum fminimum fmaximum_num fminimum_num fmaximum_mag fminimum_mag fmaximum_mag_num
fminimum_mag_num scalb lrint lround llrint llround ilogb llogb __fpclassify isnan isinf finite __issignaling scalbn ldexp scalbln
frexp modf fadd daddl fsub dsubl fmul dmull fdiv ddivl remquo fma ffma dfmal fromfp fromfpx ufromfp ufromfpx nexttoward fsqrt dsqrtl sqrt""".split())
DIGITS = {'f': 24, '': 53, 'l': 64}
LEAST = {'f': -149, '': -1074, 'l': -16445}


def exact(name):
    return name in EXACT or name[:-1] in EXACT


def number(s):
    """A hexadecimal number as a fraction and an exponent, both whole."""
    neg = s[0] == '-'
    m, e = s.lstrip('-')[2:].split('p')
    whole, _, part = m.partition('.')
    v = int(whole + part, 16)
    return (-v if neg else v), int(e) - 4 * len(part)


def far(a, b, digits, least):
    (x, e), (y, f) = number(a), number(b)
    low = min(e, f)
    x, y = x << (e - low), y << (f - low)
    if x == 0 or y == 0 or (x < 0) != (y < 0):
        return 0 if x == y else 1 if abs(x - y).bit_length() - 1 + low <= least else 99
    unit = max(max(abs(x), abs(y)).bit_length() - digits + low, least)
    return abs(x - y) * 2.0 ** (low - unit) if low - unit > -900 else 0


a, b = open(sys.argv[1]).read().split('\n'), open(sys.argv[2]).read().split('\n')
if b[0].startswith('missing'):
    have = {l.split()[0] for l in b if l and not l.startswith('missing')}
    a = [l for l in a if l and l.split()[0] in have]
    for l in b:
        if l.startswith('missing'):
            print(l)
    b = [l for l in b if l and not l.startswith('missing')]
elif any(l.startswith('missing') for l in b):
    gone = {l.split()[1] for l in b if l.startswith('missing')}
    for n in sorted(gone):
        print('missing', n)
    a, b = [l for l in a if l and l.split()[0] not in gone], [l for l in b if l and not l.startswith('missing')]
if len(a) != len(b):
    print(f'< lines {a[0].split()[0]} {len(a)}\n> lines {len(b)}: {b[-2:]}')
for x, y in zip(a, b):
    if x == y:
        continue
    p, q = x.split(' = '), y.split(' = ')
    name, mode = p[0].split()[:2]
    suffix = name[-1] if name[-1] in 'fl' and name not in ('ceil', 'erf') else ''
    u, v = p[1].replace(',', ' ').split(), q[1].replace(',', ' ').split()
    why = []
    if u[0] != v[0]:
        odd = [w for w in (u[0], v[0]) if 'nan' in w or 'inf' in w]
        if exact(name) or odd or far(u[0], v[0], DIGITS[suffix], LEAST[suffix]) > (1 if mode == 'N' else 3):
            why.append('exact' if exact(name) else 'value')
    if 'errno' in u:
        i, j = u.index('errno'), v.index('errno')
        if u[1:i] != v[1:j]:
            why.append('exact')
        if u[i + 1] != v[j + 1]:
            why.append('errno')
        s, t = (''.join(w[k + 3:]).replace('U', '') for w, k in ((u, i), (v, j)))
        if s != t:
            why.append('flags')
    elif u[1:] != v[1:]:
        why.append('flags')
    if why:
        print('<', why[0], x)
        print('>', why[0], y)
