#!/usr/bin/env python3
"""Writes the `main` that makes Blood compile every `@export`: it calls each one, behind a test that is
never true. The build drops this function again. usage: roots.py FILE..."""
import re, sys

zero = {'i32': '0', 'i64': '0', 'u64': '0', 'u32': '0', 'u8': '0', 'f64': '0.0', 'f32': '0.0', 'u16': '0', 'bool': 'false',
        'Wide': 'Wide { m: 0, e: 0 }', 'Quad': 'Quad { lo: 0, hi: 0 }', 'Pairf': 'Pairf { re: 0.0, im: 0.0 }'}
calls = []
for f in sys.argv[1:]:
    for m in re.finditer(r'@export\("blc_\w+"\)[^{]*?pub fn (\w+)\(([^)]*)\)( -> \w+)?', open(f).read()):
        args = ', '.join(zero[a.split(':')[1].strip()] for a in m[2].split(',') if a.strip())
        calls.append(f'    {"let _ = " if m[3] else ""}{m[1]}({args})')
# Blood refuses a function of more than about 180 statements
groups = [calls[i:i + 100] for i in range(0, len(calls), 100)]
print('namespace libc;')
for i, g in enumerate(groups):
    print(f'fn roots_{i}() needs {{ Raw }} {{', *g, '}', sep='\n')
# since 0.0.22 an entry can't ask for a service of our own: it has to hand it out
print('pub fn main() -> u8 {\n    provide { libc.Raw } {\n        if Raw.never() != 0 {')
print(*(f'            roots_{i}()' for i in range(len(groups))), '        }\n    }\n    0\n}', sep='\n')
