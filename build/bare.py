#!/usr/bin/env python3
"""Turns the LLVM IR that `blood build --emit ir` writes into IR for a library without Blood's runtime.

usage: bare.py IR_FOLDER OUT_FOLDER ALIASES PRIMITIVES...

- `@export("blc_x")` becomes a bare C function: Blood's wrapper saves an arena and a stack of trap
  frames that this library doesn't have.
- `x` is published as a weak alias of `blc_x`, and so is each `new old` line of ALIASES. Weak, so a
  program's own `x` wins and the library's inside calls still reach ours.
- Functions with a buffer check the stack's canary before they return, as with -fstack-protector-strong.
- Functions named *_v3 may use AVX2, and *_v4 AVX-512 too. Everything else runs on any x86-64.
- No function may be turned into a call to the C library, since this is it.
- Every `blp_` function must have the types Blood calls it with: the linker would not say a word.
- The runtime's own file is left out. Whatever still needs it fails to link.
"""
import os, re, sys

src, out, aliases, prims = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
V3 = '"target-features"="+avx,+avx2,+fma,+bmi,+bmi2,+lzcnt,+popcnt"'
V4 = V3[:-1] + ',+avx512f,+avx512bw,+avx512dq,+avx512vl"'
define = re.compile(r'^define ccc (.+?) @blc_(\w+)\((.*?)\) .*\{$')
body = re.compile(r'call fastcc (.+?) @("?blood\$[^"(]+"?)\((.*?)\)')
names = {}
# called so often that the jump from the C function to Blood's own counts
HOT = set('malloc free calloc realloc memcpy memset memcmp memchr strlen strchr strchrnul strcmp strncmp strcpy stpcpy'.split())
# these run before the thread has its canary, or return after it changed; no check fits there
EARLY = {'c_start_main', 'cpu_look', 'first_thread', 'tls_place', 'tls_start', 'tls_room'}
renames = [l.split() for l in open(aliases) if l.strip() and not l.startswith('#')]
for f in sorted(os.listdir(src)):
    if not f.endswith('.ll') or f.endswith('-rt.ll'):
        continue
    lines, new, i = open(f'{src}/{f}').read().split('\n'), [], 0
    while i < len(lines):
        l = lines[i]
        if l.startswith('attributes #'):
            l = l.replace('{', '{ "no-builtins"', 1).replace('"target-cpu"="x86-64-v3"', '').replace('"frame-pointer"="all"', '').replace('"frame-pointer"="non-leaf"', '')
        elif l.startswith('@llvm.global_ctors'):
            l = ''
        elif re.match(r'^define .*_v3\$', l):
            l = l[:-1] + V3 + ' {' if l.endswith('{') else l
        elif re.match(r'^define .*_v4\$', l):
            l = l[:-1] + V4 + ' {' if l.endswith('{') else l
        d = re.match(r'^define .*@"?blood\$[^"(]*libc\.(\w+)\$', l)
        if d and l.endswith('{') and d[1] not in EARLY:
            l = l[:-1] + 'sspstrong {'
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
        new.append(f'define hidden {ret} @blc_{name}({params}) #0 {{')
        new.append(f'  %r = call fastcc {inner} @{target}({args})' + (' alwaysinline' if name in HOT else ''))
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
def plain(sig):
    """`i64 (ptr, i32)`, without names and attributes."""
    ret, args = re.match(r'(?:define|declare) (.*?) ?@blp_\w+\((.*)\)[^)]*$', sig).groups()
    ret = re.sub(r'\b(hidden|noundef|signext|zeroext|noalias) ?', '', ret).strip()
    kinds = [re.match(r'\{.*?\}|<.*?>|\S+', re.sub(r'\b(noundef|signext|zeroext) ', '', a.strip()))[0] + (' sret' if 'sret(' in a else '') for a in re.split(r', (?![^{(<]*[})>])', args) if a.strip()]
    return f"{ret} ({', '.join(kinds)})"
have = {}
for f in prims:
    for l in open(f):
        if l.startswith('define') and '@blp_' in l:
            have[re.search(r'@(blp_\w+)', l)[1]] = plain(l.split(' {')[0] if '{ i' not in l else l[:l.rindex(')') + 1])
for f in sorted(os.listdir(out)):
    if f.endswith('.ll'):
        for l in open(f'{out}/{f}'):
            if l.startswith('declare') and '@blp_' in l:
                n = re.search(r'@(blp_\w+)', l)[1]
                if n in have and have[n] != plain(l[:l.rindex(')') + 1]):
                    sys.exit(f'bare.py: Blood calls {n} as {plain(l[:l.rindex(")") + 1])}, and it is {have[n]}')
if missing:
    sys.exit('bare.py: aliases of functions that are not there: ' + ' '.join(missing))
open(f'{out}/public', 'w').write('\n'.join([*names, *(n for n, _ in renames)]) + '\n')
print(f'{len(names)} functions, {len(renames)} other names')
