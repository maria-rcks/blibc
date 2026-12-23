#!/usr/bin/env python3
"""The table from bench/run.sh's results. usage:
  table.py RESULTS                 every row, with the best opponent, as Markdown
  table.py --page RESULTS AGAIN    docs/table.md: the same, with the count of all rows and the noise between two runs
  table.py --readme RESULTS        fills the section "How much faster" of README.md from the results
  table.py --lost RESULTS          the rows we lose, the worst first
  table.py --noise RESULTS AGAIN   how much each row moves between two runs of the same code
  table.py --against OLD NEW       rows that moved between two versions of ours, measured against glibc in the same run
All values are costs: nanoseconds a call (strings, numbers, threads, heap), microseconds a run (start and
programs), or as the row says. "x" is the best opponent's cost divided by ours: over 1.05 is won, under 0.95 lost, and between them level."""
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

def verdict(r): return None if r is None else 'won' if r >= 1.05 else 'lost' if r <= 0.95 else 'level'
def count(rs):
    v = [verdict(r) for r in rs]; rest = v.count(None)
    return f"{v.count('won')} won, {v.count('level')} level, {v.count('lost')} lost" + (f', {rest} not measured with ours' if rest else '')
def noise(a, b):
    out = [(rb / ra - 1, k, ra, rb) for k in a if k in b for ra, rb in [(ratio(a[k]), ratio(b[k]))] if ra and rb]
    for part in dict.fromkeys(k[0] for _, k, _, _ in out):
        m = sorted(abs(d) for d, k, _, _ in out if k[0] == part); yield part, len(m), m[len(m) // 2], m[len(m) * 9 // 10], m[-1]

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
head, rows = read(sys.argv[2] if mode == '--page' else sys.argv[-1])
if mode == '--lost':
    lost = sorted((ratio(l), k, l) for k, l in rows.items() if verdict(ratio(l)) == 'lost'); n = sum(ratio(l) is not None for l in rows.values())
    print(f'{len(lost)} of {n} rows lost')
    for r, k, l in lost: o, v = best(l); print(f'{r:.2f}  {"/".join(k):60} {show(l["blibc"]):>9} {o} {show(v)}')
    sys.exit()
if mode == '--readme':
    import pathlib, re
    empty = rows[('start', 'best', 'an empty program')]['glibc']
    pick = [('Start a small static program', ('start', 'best', 'print'), 'µs', empty, 1), ('Read a number with 17 digits', ('numbers', 'best', 'strtod/17'), 'ns', 0, 1),
            ('Print text and a number', ('numbers', 'best', 'snprintf/%s:%d: %s'), 'ns', 0, 1), ('Search 20 KB with a regular expression', ('numbers', 'best', 'regexec/20K/1'), 'µs', 0, 1000),
            ('Take and free memory, 1,000 blocks in use, 16 threads', ('heap', 'best', 'thousand-live/16'), 'ns', 0, 1), ('Memory held a second after 512 MB were freed', ('heap', 'best', 'a-second-after-freeing-all/8/memory-KB'), 'MB', 0, 1000),
            ('SQLite: insert, index, join, 60,000 rows', ('programs', 'best', 'sqlite'), 'ms', 0, 1000), ('Lua: 400,000 small tables', ('programs', 'best', 'lua/tables'), 'ms', 0, 1000),
            ('Heap under heavy use, 16 threads (mstress)', ('heapprograms', 'best', 'mstress/16'), 'ms', 0, 1000), ('Peak memory of that', ('heapprograms', 'best', 'mstress/16/memory-KB'), 'MB', 0, 1000),
            ('Compare two texts of 1,000 bytes', ('strings', 'best', 'strcmp/1000/aligned'), 'ns', 0, 1), ('Size of a static program that prints', ('size', 'best', 'print/bytes'), 'KB', 0, 1000)]
    full = {'mimalloc': 'mimalloc', 'jemalloc': 'jemalloc', 'tcmalloc': 'tcmalloc', 'llvm': "LLVM's libc", 'glibc': 'glibc', 'musl': 'musl'}
    def cell(v, base, unit): v = (v - base) / unit; return f'{v:,.0f}' if v >= 100 else f'{v:.3g}'
    out = ['| | blibc | glibc | musl | best other | against the best other |', '|---|--:|--:|--:|--:|--:|']
    for name, k, unit, base, div in pick:
        v = rows[k]; others = {l: x for l, x in v.items() if l != 'blibc' and '-dynamic' not in l}; l, x = min(others.items(), key=lambda y: y[1]); q = (x - base) / (v['blibc'] - base)
        word = {'MB': ('less', 'more'), 'KB': ('smaller', 'larger')}.get(unit, ('faster', 'slower'))
        say = 'level' if 0.95 < q < 1.05 else f'**{q:.1f}x {word[0]}**' if q > 1 else f'{1 / q:.1f}x {word[1]}'
        out.append(f"| {name}, {unit} | {cell(v['blibc'], base, div)} | {cell(v['glibc'], base, div)} | {cell(v['musl'], base, div)} | {full[l]} {cell(x, base, div)} | {say} |")
    rs = [verdict(ratio(v)) for v in rows.values()]; root = pathlib.Path(__file__).parent.parent
    # the mathematics have a table of their own, with x in the last column but one
    maths = [verdict(float(m[1])) for m in re.finditer(r'^\| `.*\| ([\d.]+) \| \w* \|$', (root / 'docs/table-maths.md').read_text(), re.M)]
    n = lambda v, w: f"{v.count(w)}"
    both = rs + maths; total = sum(x is not None for x in both)
    line = f"Fastest of all in {n(both, 'won')} of {total} rows, level in {n(both, 'level')}, behind in {n(both, 'lost')}. {len(maths)} of the rows are mathematics: {n(maths, 'won')}, {n(maths, 'level')} and {n(maths, 'lost')}. Each row counts against the best of all others, a difference under 5% is level, and rows for memory, page faults and size count too."
    p = root / 'README.md'; t = p.read_text(); a, b = '<!-- numbers: bench/table.py --readme -->\n', '<!-- end of numbers -->'
    i, j = t.index(a) + len(a), t.index(b); p.write_text(t[:i] + '\n'.join(out) + '\n\n' + line + '\n' + t[j:]); print('\n'.join(out) + '\n\n' + line); sys.exit()
if mode == '--page':
    print("""# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. `strings, avx2` hides AVX-512 from every library, `strings, plain` hides AVX2 as well. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.
""")
    print(f'**All rows against the best opponent in each: {count([ratio(v) for v in rows.values()])}.**\n')
print('\n'.join('- ' + h for h in head) + '\n')
if mode == '--page':
    print('How far `x` moved between two runs of the same code, on a host that others use too:\n\n| rows | half of them under | nine in ten under | the most |\n|---|--:|--:|--:|')
    for part, n, half, nine, most in noise(rows, read(sys.argv[3])[1]): print(f'| {part} ({n}) | {half:.1%} | {nine:.0%} | {most:.0%} |')
    print()
order = ['blibc', 'glibc', 'glibc-dynamic', 'musl', 'musl-dynamic', 'llvm', 'mimalloc', 'jemalloc', 'tcmalloc']
for part, kind in dict.fromkeys(k[:2] for k in rows):
    mine = {k: v for k, v in rows.items() if k[:2] == (part, kind)}; libs = [l for l in order if any(l in v for v in mine.values())]
    print(f'## {part}{"" if kind == "best" else ", " + kind}: {count([ratio(v) for v in mine.values()])}' + '\n\n| row | ' + ' | '.join(libs) + ' | x | |\n|---|' + '--:|' * (len(libs) + 1) + '---|')
    for k, v in mine.items(): r = ratio(v); print(f'| `{k[2]}` | ' + ' | '.join(show(v.get(l)) for l in libs) + f' | {"" if r is None else f"{r:.2f}"} | {verdict(r) or "missing"} |')
    print()
