#!/usr/bin/env python3
"""Builds every function that asks `Raw.fused()` in two forms: one for processors with AVX2 and fused multiply-add,
where the question is answered yes, and one for all others.

usage: twice.py IR >IR, on the linked IR of the whole library

`@blc_x` becomes a branch between `@blc_x_v3` and `@blc_x_v1`. What it calls is doubled too, as far as it leads to
the question, so the processor is looked at once a call, at the entry. The question itself is gone afterwards."""
import re, sys

QUESTION = 'call i32 @blp_fused()'
ENTRY = re.compile(r'^define hidden (\S+|\{[^}]*\}|<[^>]*>) @blc_(\w+)\((.*?)\) (.*)\{$')
V3 = ' "target-features"="+avx,+avx2,+fma,+bmi,+bmi2,+lzcnt,+popcnt" '
lines = open(sys.argv[1]).read().split('\n')
parts, i = [], 0        # (name or None, lines)
while i < len(lines):
    m = re.match(r'^define .*?@("[^"]+"|[\w.$]+)\(', lines[i])
    j = lines.index('}', i) + 1 if m else i + 1
    parts.append((m[1] if m else None, lines[i:j]))
    i = j
body = {n: '\n'.join(l) for n, l in parts if n}
calls = {n: {c for c in re.findall(r'@("[^"]+"|[\w.$]+)', b.split('\n', 1)[1]) if c in body and c != n} for n, b in body.items()}
asks = {n for n, b in body.items() if QUESTION in b and n != 'blp_fused'}
grown = True
while grown:
    # a function of prim/ with a public name stays as it is: the `blc_` one it calls looks for itself
    more = {n for n, c in calls.items() if c & asks and not body[n].startswith('define weak ')} - asks
    grown = bool(more)
    asks |= more
if not asks:
    sys.exit('twice.py: nothing asks for fused arithmetic any more')
if 'blc_fused_now' not in body:
    sys.exit('twice.py: no function blc_fused_now')


users = {}
for n, c in calls.items():
    for x in c:
        users[x] = users.get(x, 0) + 1


def form(name, v3):
    """One of the two copies, private to the library."""
    text = body[name].replace(QUESTION, f'add i32 0, {int(v3)}')
    tail = '_v3' if v3 else '_v1'

    def rename(m):
        n = m[1]
        return '@' + (n[:-1] + tail + '"' if n[0] == '"' else n + tail) if n in asks else m[0]
    text = re.sub(r'@("[^"]+"|[\w.$]+)', rename, text)
    head, rest = text.split('\n', 1)
    # a C function takes the one in Blood into itself if nobody else calls that: a jump less
    if v3 and ENTRY.match(head) and all(users[x] == 1 for x in calls[name]):
        rest = re.sub(r'^(  %r = call fastcc .*\))$', r'\1 alwaysinline', rest, flags=re.M)
    if v3:
        head = head[:-1] + V3 + '{'
    return head + '\n' + rest


count = 0
for name, l in parts:
    if name not in asks:
        print('\n'.join(l))
        continue
    print(form(name, False))
    print(form(name, True))
    m = ENTRY.match(l[0])
    if not m:
        continue
    count += 1
    ret, args = m[1], [a.strip() for a in re.split(r', (?![^{(<]*[})>])', m[3])] if m[3] else []
    give = ', '.join(args)
    print(f'define hidden {ret} @blc_{m[2]}({give}) {m[4]}{{')
    print(f'  %n = call i32 @blc_fused_now()\n  %t = icmp ne i32 %n, 0\n  br i1 %t, label %new, label %old')
    for label, tail in (('new', '_v3'), ('old', '_v1')):
        call = f'tail call {ret} @blc_{m[2]}{tail}({give})' + (' noinline' if tail == '_v1' else '')    # its stack frame would come along
        print(f'{label}:\n  ' + (f'{call}\n  ret void' if ret == 'void' else f'%r{label} = {call}\n  ret {ret} %r{label}'))
    print('}')
print(f'{count} functions in two forms', file=sys.stderr)
