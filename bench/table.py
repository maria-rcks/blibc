#!/usr/bin/env python3
"""The table from bench/run.sh's results. usage:
  table.py RESULTS                 every row, with the best opponent, as Markdown
  table.py --page RESULTS AGAIN    docs/table.md: the same from both runs together, with the count of all rows and the noise between them
  table.py --readme RESULTS AGAIN  writes the README's picture (docs/numbers-light.svg and docs/numbers-dark.svg), its
                                   description and the count of all tests
  table.py --lost RESULTS CALLS... the rows we lose, and how often the programs that bench/calls.sh counted call each: what
                                   costs them most comes first, and what nobody calls comes last
  table.py --noise RESULTS AGAIN   how much each row moves between two runs of the same code
  table.py --against OLD NEW       rows that moved between two versions of ours, measured against glibc in the same run
  table.py --felt RESULTS CALLS... what programs feel: calls that bench/calls.sh counted, times what each one loses
All values are costs: nanoseconds a call (strings, numbers, threads, heap), microseconds a run (start and
programs), or as the row says. "x" is the best opponent's cost divided by ours: over 1.05 is won, under 0.95 lost, and between them level."""
import collections, statistics, sys

def read(*paths):
    """One or more runs of the same code, taken together."""
    head, rows = [], collections.OrderedDict()
    for path, line in ((p, line) for p in paths for line in open(p)):
        if line[0] == '#':
            if path == paths[0]: head.append(line[2:].strip() + (f', and that {len(paths)} times over' if line.startswith('# rounds') and len(paths) > 1 else ''))
            elif line.startswith('# commit') and line[2:].strip() != head[0]: sys.exit(f'{path} is of another commit')
            continue
        part, kind, lib, row, value = line.rstrip('\n').split('\t')
        rows.setdefault((part, kind, row), {}).setdefault(lib, []).append(float(value))
    # a call's best time is the one without disturbance; rows with several threads or processes have no such floor. A program's value
    # is the middle of many runs already: of two passes the quieter one counts, for each library
    for (part, _, _), libs in rows.items():
        for lib, v in libs.items():
            libs[lib] = min(v) if part in ('strings', 'recorded', 'numbers', 'size', 'start', 'programs', 'heapprograms') else statistics.median(v)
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
head, rows = read(*sys.argv[2:]) if mode in ('--page', '--readme') else read(sys.argv[2] if mode in ('--felt', '--lost') else sys.argv[-1])
same = {'memrchr': 'memchr', 'strnlen': 'strlen', 'strncmp': 'strcmp', 'stpcpy': 'strcpy', 'strchrnul': 'strchr', '__memcpy_chk': 'memcpy'}
flat = {'malloc': ('heap', 'thousand-live/1'), 'pthread_mutex_lock': ('threads', 'mutex/alone'), 'getenv': ('numbers', 'getenv/missing'), 'clock_gettime': ('numbers', 'clock_gettime'), 'localtime_r': ('numbers', 'localtime_r'), 'strftime': ('numbers', 'strftime'), 'strtol': ('numbers', 'strtol/10'), 'strtoul': ('numbers', 'strtoul/16'), 'strtod': ('numbers', 'strtod/short'), 'snprintf': ('numbers', 'snprintf/%s:%d: %s'), 'getc': ('numbers', 'getc'), 'fputs': ('numbers', 'fputs/line'), 'fwrite': ('numbers', 'fwrite/100')}
flat |= {k: flat['snprintf'] for k in ('vsnprintf', '__vsnprintf_chk', '__snprintf_chk')} | {'calloc': flat['malloc'], 'realloc': flat['malloc']}
def rows_of(f, size):
    """The rows that stand for a call of `f` with that size."""
    k = [(flat[f][0], 'best', flat[f][1])] if f in flat else [('strings', 'best', f'{same.get(f, f)}/{max(size, 1)}/{a}') for a in ('aligned', 'unaligned')]
    return [x for x in k if 'blibc' in rows.get(x, {})]
if mode == '--lost':
    calls = collections.Counter()
    for path in sys.argv[3:]:
        for line in open(path):
            f, size, n = line.split('\t'); k = rows_of(f, int(size))
            for x in k: calls[x] += int(n) / len(k)
    # what it costs: calls times nanoseconds lost. Rows that nobody was seen to call follow, the worst first
    lost = sorted((-calls[k] * (l['blibc'] - best(l)[1]), ratio(l), k, l) for k, l in rows.items() if verdict(ratio(l)) == 'lost'); n = sum(ratio(l) is not None for l in rows.values())
    print(f'{len(lost)} of {n} rows lost' + (f', {sum(calls[k] > 0 for _, _, k, _ in lost)} of them seen in calls\n   x  row{"":57}    ours best             calls   ms lost' if calls else ''))
    for c, r, k, l in lost: o, v = best(l); print(f'{r:.2f}  {"/".join(k):60} {show(l["blibc"]):>9} {o} {show(v)}' + (f'{"":{max(1, 14 - len(o) - len(show(v)))}}{calls[k]:>12,.0f} {-c / 1e6:9.2f}' if calls else ''))
    sys.exit()
if mode == '--felt':
    def cost(f, size):
        v = [rows[k] for k in rows_of(f, size)]
        return (sum(x['blibc'] for x in v) / len(v), sum(best(x)[1] for x in v) / len(v)) if v else None
    felt, seen, unknown = collections.Counter(), {}, collections.Counter()
    for path in sys.argv[3:]:
        prog = path.split('/')[-1].split('.')[0]; mine = collections.Counter(); all_ = 0
        for line in open(path):
            f, size, n = line.split('\t'); c = cost(f, int(size)); n = int(n)
            if c is None: unknown[f] += n; continue
            mine[f, int(size)] += n * (c[0] - c[1]) / 1e6; all_ += n * c[0] / 1e6
        lost = sum(mine.values()); seen[prog] = (all_, lost)
        for k, v in mine.items(): felt[k] += v / all_        # each program counts the same, however long it ran
    print('program        ms in these functions   of them lost to the best'); [print(f'{p:14} {a:8.1f} {l:20.1f}  {l / a:6.1%}') for p, (a, l) in seen.items()]
    print('\nfunction, size: share of the time in the C library that is lost, all programs together'); [print(f'{v / len(seen):7.2%}  {f} {z or ""}') for (f, z), v in felt.most_common(22)]
    print('\nnot in the table:', ', '.join(f'{k} {v}' for k, v in unknown.most_common(8))); sys.exit()
if mode == '--readme':
    import pathlib, re, races
    names = {'mimalloc': 'mimalloc', 'jemalloc': 'jemalloc', 'tcmalloc': 'tcmalloc', 'llvm': 'LLVM', 'glibc': 'glibc', 'musl': 'musl', 'blibc': 'blibc'}
    # what people know from daily use, and at least one that we lose. title, unit, row, divisor
    pick = [('Start a small program', 'µs', ('start', 'best', 'print'), 1), ('Read a 17 digit number', 'ns', ('numbers', 'best', 'strtod/17'), 1),
            ('Search with a regex', 'µs', ('numbers', 'best', 'regexec/20K/1'), 1000), ('SQLite, 60,000 rows', 'ms', ('programs', 'best', 'sqlite'), 1000),
            ('Heap, 16 busy threads', 'ms', ('heapprograms', 'best', 'mstress/16'), 1000), ('Lua, 400,000 tables', 'ms', ('programs', 'best', 'lua/tables'), 1000)]
    tests = [(title, unit, {names[l]: v / div for l, v in rows[k].items() if l in names}) for title, unit, k, div in pick]
    root = pathlib.Path(__file__).parent.parent
    # the mathematics have a table of their own, with x in the last column but one
    both = [verdict(ratio(v)) for v in rows.values()] + [verdict(float(m[1])) for m in re.finditer(r'^\| `[^|]*(?: \|[^|]*){4,} \| ([\d.]+) \| (?:won|level|lost) \|$', (root / 'docs/table-maths.md').read_text(), re.M)]
    n = lambda w: f'{both.count(w):,}'
    line = f"Fastest in {n('won')} of {sum(x is not None for x in both):,} tests, tied in {n('level')}, behind in {n('lost')}."
    for theme, svg in races.races('blibc', tests).items(): (root / f'docs/numbers-{theme}.svg').write_text(svg)
    p = root / 'README.md'; t = p.read_text()
    for old, now in ((r'(?<=<img src="docs/numbers-light.svg" alt=")[^"]*', races.words(tests)), (r'Fastest in [\d,]+ of [\d,]+ tests, tied in [\d,]+, behind in [\d,]+\.', line)):
        t, found = re.subn(old, lambda m: now, t)
        if found != 1: sys.exit(f'README.md: {found} places for: {now}')
    p.write_text(t); print(line); sys.exit()
if mode == '--page':
    print("""# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. In `strings, avx2` the processor seems to have no AVX-512, and in `strings, plain` no AVX2 either: `bench/hide.c` answers for it, the same to every library. What each of them used then is below, by the instructions that ran. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.
""")
    print(f'**All rows against the best opponent in each: {count([ratio(v) for v in rows.values()])}.**\n')
print('\n'.join('- ' + h for h in head) + '\n')
if mode == '--page':
    print('How far `x` moved between two runs of the same code, on a host that others use too:\n\n| rows | half of them under | nine in ten under | the most |\n|---|--:|--:|--:|')
    for part, n, half, nine, most in noise(read(sys.argv[2])[1], read(sys.argv[3])[1]): print(f'| {part} ({n}) | {half:.1%} | {nine:.0%} | {most:.0%} |')
    print()
order = ['blibc', 'glibc', 'glibc-dynamic', 'musl', 'musl-dynamic', 'llvm', 'mimalloc', 'jemalloc', 'tcmalloc']
for part, kind in dict.fromkeys(k[:2] for k in rows):
    mine = {k: v for k, v in rows.items() if k[:2] == (part, kind)}; libs = [l for l in order if any(l in v for v in mine.values())]
    print(f'## {part}{"" if kind == "best" else ", " + kind}: {count([ratio(v) for v in mine.values()])}' + '\n\n| row | ' + ' | '.join(libs) + ' | x | |\n|---|' + '--:|' * (len(libs) + 1) + '---|')
    for k, v in mine.items(): r = ratio(v); print(f'| `{k[2]}` | ' + ' | '.join(show(v.get(l)) for l in libs) + f' | {"" if r is None else f"{r:.2f}"} | {verdict(r) or "missing"} |')
    print()
