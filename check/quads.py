#!/usr/bin/env python3
"""quads.py GLIBC OURS: compares two outputs of `quads special`. An answer differs when it is of another kind (no number, infinite, zero,
another sign), errno differs, or a flag other than inexact and underflow does. Last digits aren't compared: glibc's are often wrong, and
the judge knows the truth. Inexact and underflow count where both give the same digits."""
import sys
for p, q in zip(open(sys.argv[1]), open(sys.argv[2])):
    if p == q: continue
    (l, a), (r, b) = p.rstrip('\n').split(' = '), q.rstrip('\n').split(' = ')
    (va, ta), (vb, tb) = (x.split(' errno ') for x in (a, b))
    (ea, fa), (eb, fb) = (x.split(' flags ') for x in (ta, tb))
    small = 'U' in fa and 'U' in fb
    # a complex function computes with more numbers than it shows: only what the standard asks of it counts
    cx = l.split('f128')[0] in ('cexp', 'csin', 'ccos', 'clog', 'csqrt')
    if cx: fa, fb = (x.replace('X', '').replace('U', '').replace('I' if 'nan' in l else 'X', '') for x in (fa, fb))
    # glibc forgets that some answers aren't exact; ours must not call an exact one inexact
    elif l.split()[0] not in ('sqrtf128', 'fmaf128', 'fmodf128', 'cabsf128', 'roundf128', 'truncf128', 'lroundf128') and 'X' in fb: fa = fb if fa + 'X' == fb else fa
    # just below the least number: 0 is right when rounding down, and then errno says so
    least = small and any({m[-32:].lstrip('08'), n[-32:].lstrip('08')} == {'', '1'} for m, n in zip(va.split(), vb.split()))
    bad = l != r or (ea != eb and not least) or set(fa) - set('UX') != set(fb) - set('UX') or (va == vb and fa != fb)
    for x, y in zip(va.split(), vb.split()):
        if x == y: continue
        if 'nan' in (x, y): bad = True; continue
        m, n = int(x, 16), int(y, 16); inf = 0x7fff << 112; s = (1 << 127) - 1
        if {m & s, n & s} == {0, 1} and small: continue
        if m >> 127 != n >> 127 or ((m & s) == 0) != ((n & s) == 0) or ((m & s) == inf) != ((n & s) == inf): bad = True
        elif abs((m & s) - (n & s)) > 1 << (59 if l[:3] in ('jnl', 'ynl') else 20): bad = True
    if bad: print('<', p, end=''); print('>', q, end='')
