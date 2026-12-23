#!/usr/bin/env python3
"""The version script for libc.so.6: each name of versions.txt that the library has, under its version.

usage: share.py VERSIONS NAMES >SCRIPT, where NAMES has one defined name a line

Every version of glibc is defined, also those without a name here: programs ask for the version of a file before
they ask for a name. What glibc doesn't have stays private."""
import sys

have = set(open(sys.argv[2]).read().split())
last, count = '', 0
nodes = [l.split() for l in open(sys.argv[1]) if l.startswith('GLIBC_')]
known = {n[0] for n in nodes}
for l in open(sys.argv[1]):
    if l.startswith('older'):
        known |= {v for v in l.split()[2:] if v.startswith('GLIBC_')}
names = {n[0]: [x for x in n[1:] if x in have] for n in nodes}
for v in sorted(known, key=lambda s: [int(x) for x in s.split('_')[1].split('.')]):
    count += len(names.get(v, []))
    print(v, '{', *(['  global: ' + '; '.join(names[v]) + ';'] if names.get(v) else []), '}' + (f' {last}' if last else '') + ';', sep='\n')
    last = v
# a mark for programs with packed relocations, which src/loader.blood reads: a version without names
# everything else is private. That stands here because the linker applies it to the older versions of the version it stands in
print('GLIBC_ABI_DT_RELR { local: *; };')
print(f'{count} names with a version', file=sys.stderr)
