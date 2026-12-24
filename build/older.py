#!/usr/bin/env python3
"""Gives an object file the older versions of its names, as second names for the same code: a library that was linked long ago asks for
acosf@GLIBC_2.2.5, and the linker looks for exactly that. usage: older.py READELF OBJCOPY VERSIONS OBJECT OUT"""
import re, subprocess, sys

# their oldest version was called otherwise, so nobody gets today's function for it: the same list as old_form in src/loader.blood
def other(name, version):
    return version == 'GLIBC_2.2.5' and name.startswith(('timer_', 'pthread_cond_')) or version == 'GLIBC_2.3.3' and 'affinity' in name

readelf, objcopy, versions, obj, out = sys.argv[1:]
older = {l.split()[1]: [v for v in l.split()[2:] if v.startswith('GLIBC_') and not other(l.split()[1], v)] for l in open(versions) if l.startswith('older ')}
run = lambda *a: subprocess.run([readelf, *a, obj], capture_output=True, text=True, check=True).stdout
sections = {m[1]: m[2] for m in re.finditer(r'^ +\[ *(\d+)\] (\S+)', run('-SW'), re.M)}
names = list(sections.values())
args = []
for l in run('-sW').split('\n'):
    p = l.split()
    if len(p) == 8 and p[7] in older and p[4] in ('WEAK', 'GLOBAL') and p[6] in sections:
        s = sections[p[6]]
        if names.count(s) != 1:
            sys.exit(f'older.py: {obj} has more than one section {s}, so {p[7]} has no place')
        kind = {'FUNC': 'function', 'OBJECT': 'object', 'IFUNC': 'indirect-function'}.get(p[3], 'function')
        args += [a for v in older[p[7]] for a in ('--add-symbol', f'{p[7]}@{v}={s}:0x{p[1]},{kind},global')]
subprocess.run([objcopy, *args, obj, out], check=True)
print(f'{len(args) // 2} names of {obj.split("/")[-1]} have an older version too', file=sys.stderr)
