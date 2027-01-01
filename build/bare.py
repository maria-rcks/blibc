#!/usr/bin/env python3
"""Turns the LLVM IR that `blood build --emit ir` writes into IR for a library without Blood's runtime.

usage: bare.py IR_FOLDER OUT_FOLDER ALIASES PRIMITIVES...

- `@export("blc_x")` becomes a bare C function: Blood's wrapper saves an arena and a stack of trap
  frames that this library doesn't have.
- `x` is published as a weak alias of `blc_x`, and so is each `new old` line of ALIASES, a list of files with
  commas. A line `@types x ...` there adds xf32, xf64, xf32x and xf64x for those of xf, x and xl that exist. Weak, so a
  program's own `x` wins and the library's inside calls still reach ours.
- Functions named wide_* have long doubles where Blood has a `Wide`, and those named quad_* a _Float128 for a `Quad`.
- Functions with a buffer check the stack's canary before they return, as with -fstack-protector-strong.
- The names in CHOSEN lead to one of three forms, which src/bound.blood has: the program's start or its loader asks for the
  processor once, by a resolver (STT_GNU_IFUNC). In this object they are called chosen_x, and `x` is what the library itself and
  the code LLVM makes call: build/build.sh gives both their names when nothing refers to them any more.
- Functions named *_v3 may use AVX2, and *_v4 AVX-512 too. Everything else runs on any x86-64.
- No function may be turned into a call to the C library, since this is it.
- Every `blp_` function must have the types Blood calls it with: the linker would not say a word.
- The runtime's own file is left out. Whatever still needs it fails to link.
"""
import os, re, sys

src, out, aliases, prims = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
V3 = '"target-features"="+avx,+avx2,+fma,+bmi,+bmi2,+lzcnt,+popcnt"'
V4 = V3[:-1] + ',+avx512f,+avx512bw,+avx512dq,+avx512vl"'
define = re.compile(r'^define ccc (.+?) @blc_(\w+)\((.*)\) #\d+ \{$')
body = re.compile(r'call fastcc (.+?) @("?blood\$[^"(]+"?)\((.*?)\)')
sret = re.compile(r'call fastcc (void) @("?blood\$[^"(]+"?)\((ptr [^,]*sret\(.*)\)$')
names = {}
# for build/twice.py and the loader, not for programs
INSIDE = {'fused_now', 'start_loaded', 'place_images', 'open_job', 'thread_leaves', 'backtrace_step', 'verr_errno'}
# called so often that the jump from the C function to Blood's own counts
CHOSEN = 'strlen memchr strchr strchrnul memcpy memset memcmp strcmp strncmp strcpy stpcpy'.split()
FORMS = {f'{n}_v{k}' for n in CHOSEN for k in (1, 3, 4)}
# bound by IFUNC in chosen.ll
MACHINE = FORMS
INSIDE |= MACHINE | {'level'}
HOT = FORMS | set('malloc free calloc realloc memcpy memset memcmp memchr strlen strchr strchrnul strcmp strncmp strcpy stpcpy'.split())


def structs(name, ret, params, call, by_ref, names, file):
    """The C side of a function that takes or returns small structs. In functions named `wide_*`, a pair
    of integers is a long double, which C passes on the stack and returns in the x87's register."""
    inner = call[2].split('$')[1].split('.')[-1] if '$' in call[2] else ''
    wide = inner.startswith(('wide_', 'quad_'))
    pair, long, of = '{ i64, i64 }', *(('fp128', 'quad') if inner.startswith('quad_') else ('x86_fp80', 'wide'))
    body, outer, given = [], [], {}
    for p in re.split(r', (?![^{(<]*[})>])', params) if params else []:
        if 'sret(' in p:
            continue
        kind, arg = re.sub(r'\b(noundef|signext|zeroext) ', '', p).rsplit(' ', 1)
        n = arg[2:]
        if wide and ' byval(' in p:
            # Blood has no registers left for it and passes a pointer. A long double is on the stack anyway
            kind, given[arg] = pair, f'%m{n}'
        if kind == pair and wide:
            body += [f'  %v{n} = call {pair} @blp_{of}_from_c({long} {arg})', f'  %m{n} = alloca {pair}, align 8', f'  store {pair} %v{n}, ptr %m{n}, align 8']
            kind = long
        elif kind[0] in '{<':
            body += [f'  %m{n} = alloca {kind}, align 8', f'  store {kind} {arg}, ptr %m{n}, align 8']
        outer.append((kind, arg))
        given[f'%pa{n}'] = f'%m{n}'
    args = re.sub(r'%pa?\d+\b', lambda a: given.get(a[0], a[0]), call[3])
    out = ret
    if by_ref:
        two = 'sret' in params    # two long doubles: C returns a complex one in two registers of the x87
        if two and not wide:
            sys.exit(f'bare.py: {name} returns a struct through memory')
        shape = '{ i64, i64, i64, i64 }' if two else ret
        args = re.sub(r'^(ptr .*?sret\(.*?\) align \d+) %\w+', r'\1 %back', args)
        body += [f'  %back = alloca {shape}, align 16', f'  call fastcc void @{call[2]}({args})']
        if two:
            out = f'{{ {long}, {long} }}'
            body += [f'  %q = getelementptr {pair}, ptr %back, i64 1', f'  %l0 = load {pair}, ptr %back, align 8', f'  %l1 = load {pair}, ptr %q, align 8']
            body += [f'  %w{k} = call {long} @blp_{of}_to_c({pair} %l{k})' for k in (0, 1)]
            body += [f'  %o = insertvalue {out} undef, {long} %w0, 0', f'  %r = insertvalue {out} %o, {long} %w1, 1']
        elif ret == pair and wide:
            out = long
            body += [f'  %l = load {pair}, ptr %back, align 8', f'  %r = call {long} @blp_{of}_to_c({pair} %l)']
        else:
            body += [f'  %r = load {ret}, ptr %back, align 8']
    else:
        body += [f'  {"" if ret == "void" else "%r = "}call fastcc {call[1]} @{call[2]}({args})']
    plain_out = re.sub(r'\b(noundef|signext|zeroext) ', '', out)
    names[name] = (plain_out, ', '.join(k for k, _ in outer), file)
    head = [f'define hidden {out} @blc_{name}({", ".join(f"{k} {a}" for k, a in outer)}) #0 {{']
    if wide and not any(f'@blp_{of}_from_c' in l and l.startswith('declare') for l in file):
        file += [f'declare {pair} @blp_{of}_from_c({long})', f'declare {long} @blp_{of}_to_c({pair})']
    return head + body + ['  ret void' if out == 'void' else f'  ret {out} %r', '}']


# these run before the thread has its canary, or return after it changed; no check fits there
EARLY = {'c_start_main', 'cpu_look', 'first_thread', 'tls_place', 'tls_start', 'tls_room',
         # the loader, up to there
         'loader_start', 'bind_self', 'loader_thread', 'loader_words'}
renames = [l.split() for f in aliases.split(',') for l in open(f) if l.strip() and not l.startswith('#')]
families = [n for l in renames if l[0] == '@types' for n in l[1:]]
renames = [l for l in renames if l[0] != '@types']
real_name = {a[0]: a[1] for a in renames}


def loops(lines, i):
    """Whether the function that begins at line `i` jumps back to a label it has passed."""
    passed = set()
    for l in lines[i + 1:]:
        if l == '}':
            return False
        if m := re.match(r'(\w+):', l):
            passed.add(m[1])
        elif ' label %' in l and any(t in passed for t in re.findall(r'label %(\w+)', l)):
            return True


extra = []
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
        # A function with a loop starts a cache line. Blood did this up to 0.0.28, and the short searches with a pattern are slower without
        if l.startswith('define ') and l.endswith('{') and ' align 64 ' not in l and ' cold ' not in l and loops(lines, i):
            l = l[:-1] + 'align 64 {'
        m = define.match(l)
        if not m:
            new.append(l)
            i += 1
            continue
        end = lines.index('}', i)
        calls = [c for c in (body.search(x) for x in lines[i:end] if ' sret(' not in x) if c]
        ret, name, params = m[1], m[2], m[3]
        by_value = [c for c in (sret.search(x) for x in lines[i:end]) if c]
        if by_value or 'sret' in params or '{' in params or '<' in params:
            if len(by_value) + len(calls) != 1:
                sys.exit(f'bare.py: the wrapper of {name} has a shape this script does not know')
            new += structs(name, ret, params, (by_value or calls)[0], bool(by_value), names, new)
            i = end + 1
            continue
        if len(calls) != 1:
            sys.exit(f'bare.py: the wrapper of {name} has a shape this script does not know')
        inner, target, args = calls[0].groups()
        new.append(f'define hidden {ret} @blc_{name}({params}) #0 {V3 + " " if name.endswith("_v3") else V4 + " " if name.endswith("_v4") else ""}{"align 64 " if name in HOT else ""}{{')
        new.append(f'  %r = call fastcc {inner} @{target}({args})' + (' alwaysinline' if name in HOT else ''))
        new.append('  ret void' if ret == 'void' else f'  ret {ret} %r')
        new.append('}')
        types = ', '.join(re.sub(r' %\w+$', '', p.strip()) for p in params.split(', ')) if params else ''
        types = re.sub(r' (noundef|signext|zeroext|readonly|noalias|nonnull)\b', '', types)
        names[name] = (re.sub(r'\b(noundef|signext|zeroext) ', '', ret), types, new)
        i = end + 1
    pairs = [(n, n) for n, v in names.items() if v[2] is new and n not in INSIDE]
    pairs += [(a[0], a[1]) for a in renames if a[1] in names and names[a[1]][2] is new]
    # the names of <math.h> for _Float32, _Float64, _Float32x and _Float64x
    pairs += [(n + new_end, old) for n in families for new_end, end in (('f32', 'f'), ('f64', ''), ('f32x', ''), ('f64x', 'l')) for old in [real_name.get(n + end, n + end)] if old in names and names[old][2] is new]
    public = {p[0] for p in pairs}
    extra += public
    # the same file may declare a public name to call it
    new = [l for l in new if not ((d := re.match(r'declare .*?@([\w.]+)\(', l)) and d[1] in public)]
    # LLVM's stack protector takes this one for a function and writes into it, so an alias crashes it
    if '__stack_chk_fail' in public:
        pairs.remove(('__stack_chk_fail', '__stack_chk_fail'))
        new += ['define weak void @__stack_chk_fail() noreturn {', '  call void @blc___stack_chk_fail()', '  unreachable', '}']
    new += [f'@{n} = weak alias {names[old][0]} ({names[old][1]}), ptr @blc_{old}' for n, old in pairs]
    open(f'{out}/{f}', 'w').write('\n'.join(new) + '\n')
chosen = ['target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"', 'target triple = "x86_64-unknown-linux-gnu"', 'declare hidden i32 @blc_level()']
chosen_names = []
for old in CHOSEN:
    kind = f'{names[old][0]} ({names[old][1]})'
    chosen += [f'declare hidden {names[old][0]} @blc_{old}_v{k}({names[old][1]})' for k in (1, 3, 4)]
    chosen += [f'define internal ptr @blc_pick_{old}() {{', '  %l = call i32 @blc_level()', '  %w = icmp eq i32 %l, 2', '  %m = icmp eq i32 %l, 0', f'  %a = select i1 %m, ptr @blc_{old}_v1, ptr @blc_{old}_v3', f'  %r = select i1 %w, ptr @blc_{old}_v4, ptr %a', '  ret ptr %r', '}']
    for n in [old] + [a[0] for a in renames if a[1] == old]:
        chosen_names.append(n)
        chosen.append(f'@chosen_{n} = weak ifunc {kind}, ptr @blc_pick_{old}')
open(f'{out}/chosen.ll', 'w').write('\n'.join(chosen) + '\n')
open(f'{out}/chosen', 'w').write('\n'.join(chosen_names) + '\n')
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
open(f'{out}/public', 'w').write('\n'.join(sorted({*names, *extra, *(f'chosen_{n}' for n in chosen_names), *(f'blc_{n}' for n in MACHINE if n in names)} - INSIDE)) + '\n')
print(f'{len(names)} functions, {len({*extra} - {*names})} other names')
