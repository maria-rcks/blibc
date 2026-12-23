#!/usr/bin/env python3
"""Writes the `main` that makes Blood compile every `@export`: it calls each one, behind a test that is
never true. The build drops this function again. usage: roots.py FILE..."""
import re, sys

zero = {'i32': '0', 'i64': '0', 'u64': '0', 'u32': '0', 'u8': '0', 'f64': '0.0', 'f32': '0.0', 'u16': '0', 'bool': 'false'}
print('namespace libc;\npub fn main() -> u8 needs { Raw } {\n    if Raw.never() == 0 { return 0 }')
for f in sys.argv[1:]:
    for m in re.finditer(r'@export\("blc_\w+"\)[^{]*?pub fn (\w+)\(([^)]*)\)( -> \w+)?', open(f).read()):
        args = ', '.join(zero[a.split(':')[1].strip()] for a in m[2].split(',') if a.strip())
        print(f'    {"let _ = " if m[3] else ""}{m[1]}({args})')
print('    0\n}')
