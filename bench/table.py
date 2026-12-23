#!/usr/bin/env python3
"""The table from bench/run.sh's results. usage:
  table.py RESULTS                 every row, with the best opponent, as Markdown
  table.py --lost RESULTS          the rows we lose, the worst first
  table.py --noise RESULTS AGAIN   how much each row moves between two runs of the same code
  table.py --against OLD NEW       rows that moved between two versions of ours, measured against glibc in the same run
All values are costs: nanoseconds a call (strings, numbers, threads, heap), microseconds a run (start and
programs), or as the row says. "x" is the best opponent's cost divided by ours: under 1 is a loss."""
import collections, statistics, sys

def read(path):
    head, rows = [], collections.OrderedDict()
    for line in open(path):
        if line[0] == '#':
            head.append(line[2:].strip()); continue
        part, kind, lib, row, value = line.rstrip('\n').split('\t')
        rows.setdefault((part, kind, row), {}).setdefault(lib, []).append(float(value))
    # a call's best time is the one without disturbance; rows with several threads or processes have no such floor
    for (part, _, _), libs in rows.items():
        for lib, v in libs.items():
            libs[lib] = min(v) if part in ('strings', 'numbers', 'size') else statistics.median(v)
    return head, rows
def best(libs):
    others = {l: v for l, v in libs.items() if l != 'blibc'}
    return min(others.items(), key=lambda x: x[1]) if others else (None, None)
def ratio(libs):
    ours, (_, theirs) = libs.get('blibc'), best(libs)
    return None if ours is None or theirs is None else 1.0 if ours == theirs else theirs / ours if ours else float('inf')
def show(v): return '' if v is None else f'{v:,.0f}' if v >= 1000 else f'{v:.3g}'

mode = sys.argv[1]
if mode in ('--noise', '--against'):
    (_, a), (_, b) = read(sys.argv[2]), read(sys.argv[3]); out = []
    for k in a:
        if k in b and 'blibc' in a[k] and 'blibc' in b[k]:
            ra, rb = (ratio(a[k]), ratio(b[k])) if mode == '--noise' else tuple((x[k].get('glibc') or 0) / x[k]['blibc'] if x[k]['blibc'] else 0 for x in (a, b))
            if ra and rb: out.append((rb / ra - 1, k, ra, rb))
    if mode == '--noise':
        for part in dict.fromkeys(k[0] for _, k, _, _ in out):
            m = sorted(abs(d) for d, k, _, _ in out if k[0] == part); print(f'{part:14} {len(m):4} rows: half move under {m[len(m) // 2]:.1%}, nine in ten under {m[len(m) * 9 // 10]:.1%}, the most {m[-1]:.1%}')
    for d, k, ra, rb in sorted(out, key=lambda x: -abs(x[0]))[:40]: print(f'{d:+8.1%}  {"/".join(k):60} {ra:.2f} -> {rb:.2f}')
    sys.exit()
head, rows = read(sys.argv[-1])
if mode == '--lost':
    lost = sorted((ratio(l), k, l) for k, l in rows.items() if ratio(l) is not None and ratio(l) < 1); n = sum(ratio(l) is not None for l in rows.values())
    print(f'{len(lost)} of {n} rows lost')
    for r, k, l in lost: o, v = best(l); print(f'{r:.2f}  {"/".join(k):60} {show(l["blibc"]):>9} {o} {show(v)}')
    sys.exit()
print('\n'.join(head) + '\n')
order = ['blibc', 'glibc', 'glibc-dynamic', 'musl', 'musl-dynamic', 'llvm', 'mimalloc', 'jemalloc', 'tcmalloc']
for part, kind in dict.fromkeys(k[:2] for k in rows):
    mine = {k: v for k, v in rows.items() if k[:2] == (part, kind)}; libs = [l for l in order if any(l in v for v in mine.values())]
    rs = [ratio(v) for v in mine.values()]; won = sum(r is not None and r >= 1 for r in rs); lost = sum(r is not None and r < 1 for r in rs); rest = sum(r is None for r in rs)
    print(f'## {part}{"" if kind == "best" else ", " + kind}: {won} won, {lost} lost' + (f', {rest} not measured with ours' if rest else '') + '\n\n| row | ' + ' | '.join(libs) + ' | x | |\n|---|' + '--:|' * (len(libs) + 1) + '---|')
    for k, v in mine.items(): r = ratio(v); print(f'| `{k[2]}` | ' + ' | '.join(show(v.get(l)) for l in libs) + f' | {"" if r is None else f"{r:.2f}"} | {"missing" if r is None else "lost" if r < 1 else ""} |')
    print()
