#!/usr/bin/env python3
"""check/block.py: no two parts of the library's one block of variables may overlap. Their places are numbers in many
files of src/, so a new one can land on an old one without a word from the compiler. Each line below is a part:
the constant with its start, and where it ends."""
import pathlib, re, sys

text = '\n'.join(p.read_text() for p in sorted(pathlib.Path(__file__).parent.parent.glob('src/*.blood')))
def at(name):
    m = re.findall(rf'const {name}: u64 = (\d+)(?: ([+-]) (\d+))?', text)
    assert len(m) == 1, f'{name} is there {len(m)} times'
    n, sign, k = m[0]
    return int(n) + (int(sign + k) if k else 0)
parts = [('G_CPU', 256), ('Z_LOCK', 1024), ('G_ATEXIT', 1024 + 32 * 24), ('G_STACKS', 1792 + 8 * 16), ('M_REST', 1960),
         ('G_SCRATCH', 3072), ('HOOKS', 3072 + 8 + 32 * 24), ('G_MALLOC', at('Q_LOCK')), ('Q_LOCK', 5120), ('G_MODULES', at('G_PLACE_IMAGES') + 8),
         ('SEMS', 5376 + 56 * 32), ('G_NAMES', 7680), ('G_LOCALES', 7680 + 13 * 8), ('G_UTF8', 7788), ('G_MBSTATE', 8192)]
bad = 0
spans = sorted((at(n), end, n) for n, end in parts)
for (a, e, n), (b, _, m) in zip(spans, spans[1:]):
    if e > b: print(f'{n} ({a} to {e}) runs into {m} ({b})'); bad = 1
heap = (pathlib.Path(__file__).parent.parent / 'src/malloc.blood').read_text()
# every word of malloc lies in the part its name says
for n, v in re.findall(r'const (M_[A-Z_]+): u64 = (\d+)', heap):
    if not (4096 <= int(v) < at('Q_LOCK') or 1920 <= int(v) < 1960): print(f'{n} ({v}) is outside its part'); bad = 1
last = max(int(v) for n, v in re.findall(r'const (M_[A-Z_]+): u64 = (\d+)', heap))
print(f"the library's block: {len(parts)} parts, malloc's end at {last + 8} of {at('Q_LOCK')}")
sys.exit(bad)
