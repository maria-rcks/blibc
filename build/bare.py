#!/usr/bin/env python3
"""Turns the LLVM IR that `blood build --emit ir` writes into IR for a library without Blood's runtime.

usage: bare.py IR_FOLDER OUT_FOLDER ALIASES

- `@export("blc_x")` becomes a bare C function: Blood's wrapper saves an arena and a stack of trap
  frames that this library doesn't have.
- `x` is published as a weak alias of `blc_x`, and so is each `new old` line of ALIASES. Weak, so a
  program's own `x` wins and the library's inside calls still reach ours.
- Functions named *_v3 may use AVX2. Everything else runs on any x86-64.
- No function may be turned into a call to the C library, since this is it.
- The runtime's own file is left out. Whatever still needs it fails to link.
"""
import os, re, sys

src, out, aliases = sys.argv[1:4]
V3 = '"target-features"="+avx,+avx2,+bmi,+bmi2,+lzcnt,+popcnt"'
define = re.compile(r'^define ccc (.+?) @blc_(\w+)\((.*?)\) .*\{$')
body = re.compile(r'call fastcc (.+?) @("?blood\$[^"(]+"?)\((.*?)\)')
names = {}
renames = [l.split() for l in open(aliases) if l.strip() and not l.startswith('#')]
for f in sorted(os.listdir(src)):
    if not f.endswith('.ll') or f.endswith('-rt.ll'):
        continue
    lines, new, i = open(f'{src}/{f}').read().split('\n'), [], 0
    while i < len(lines):
        l = lines[i]
        if l.startswith('attributes #'):
            l = l.replace('{', '{ "no-builtins"', 1)
        elif l.startswith('@llvm.global_ctors'):
            l = ''
        elif re.match(r'^define .*_v3\$', l):
            l = l[:-1] + V3 + ' {' if l.endswith('{') else l
        m = define.match(l)
        if not m:
            new.append(l)
            i += 1
            continue
        end = lines.index('}', i)
        calls = [c for c in (body.search(x) for x in lines[i:end]) if c]
        if len(calls) != 1 or 'sret' in m[3]:
            sys.exit(f'bare.py: the wrapper of {m[2]} has a shape this script does not know')
        ret, name, params = m[1], m[2], m[3]
        inner, target, args = calls[0].groups()
        new.append(f'define internal {ret} @blc_{name}({params}) #0 {{')
        new.append(f'  %r = call fastcc {inner} @{target}({args})')
        new.append('  ret void' if ret == 'void' else f'  ret {ret} %r')
        new.append('}')
        types = ', '.join(re.sub(r' %\w+$', '', p.strip()) for p in params.split(', ')) if params else ''
        types = re.sub(r' (noundef|signext|zeroext|readonly|noalias|nonnull)\b', '', types)
        names[name] = (re.sub(r'\b(noundef|signext|zeroext) ', '', ret), types, new)
        i = end + 1
    pairs = [(n, n) for n, v in names.items() if v[2] is new]
    pairs += [(a[0], a[1]) for a in renames if a[1] in names and names[a[1]][2] is new]
    public = {p[0] for p in pairs}
    # the same file may declare a public name to call it
    new = [l for l in new if not ((d := re.match(r'declare .*?@([\w.]+)\(', l)) and d[1] in public)]
    new += [f'@{n} = weak alias {names[old][0]} ({names[old][1]}), ptr @blc_{old}' for n, old in pairs]
    open(f'{out}/{f}', 'w').write('\n'.join(new) + '\n')
missing = [old for _, old in renames if old not in names]
if missing:
    sys.exit('bare.py: aliases of functions that are not there: ' + ' '.join(missing))
open(f'{out}/public', 'w').write('\n'.join([*names, *(n for n, _ in renames)]) + '\n')
print(f'{len(names)} functions, {len(renames)} other names')
