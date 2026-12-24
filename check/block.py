#!/usr/bin/env python3
"""check/block.py: no two parts of the library's one block of variables may overlap, nor of a thread's block. Their places are numbers in many
files of src/, so a new one can land on an old one without a word from the compiler. Each line below is a part:
the constant with its start, and where it ends."""
import pathlib, re, sys

text = '\n'.join(p.read_text() for p in sorted(pathlib.Path(__file__).parent.parent.glob('src/*.blood')))
def at(name):
    m = re.findall(rf'const {name}: u64 = (\d+)(?: ([+-]) (\d+))?', text)
    assert len(m) == 1, f'{name} is there {len(m)} times'
    n, sign, k = m[0]
    return int(n) + (int(sign + k) if k else 0)
parts = [('G_CPU', 256), ('Z_LOCK', 1024), ('G_ATEXIT', 1024 + 32 * 24), ('G_STACKS', 1792 + 8 * 16), ('M_REST', 1960),
         ('G_SCRATCH', 3072), ('HOOKS', 3072 + 8 + 32 * 24), ('G_MALLOC', at('Q_LOCK')), ('Q_LOCK', 5120), ('G_MODULES', at('G_PLACE_IMAGES') + 8),
         ('SEMS', 5376 + 56 * 32), ('G_NAMES', 7680), ('G_LOCALES', 7680 + 13 * 8), ('G_UTF8', 7788), ('G_MBSTATE', 8152), ('G_VDSO_RES', 8168), ('G_LEFT', 8176), ('G_STACK_SIZE', 8184), ('G_GAI', 8192)]
bad = 0
spans = sorted((at(n), end, n) for n, end in parts)
for (a, e, n), (b, _, m) in zip(spans, spans[1:]):
    if e > b: print(f'{n} ({a} to {e}) runs into {m} ({b})'); bad = 1
# the loader's words and what follows them have names in several files: none may have two
words = re.findall(r'const (\w+): u64 = (?!5120)(5[12]\d\d|53[0-7]\d)\b', text)
for n, v in words:
    others = [m for m, w in words if w == v and m != n]
    if others: print(f'{n} and {", ".join(others)} are both at {v}'); bad = 1
# the area for answers that functions keep, Raw.records(): where each part begins and ends
records = {0: (40, 'getmntent'), 64: (152, 'getpwnam'), 152: (160, 'getpwent'), 192: (280, 'getgrnam'), 280: (288, 'getgrent'), 320: (344, 'getusershell'), 352: (384, 'utmp'), 384: (416, 'syslog'),
           448: (464, 'inet_ntoa'), 472: (478, 'ether_aton'), 496: (512, 'hsearch'), 512: (552, 'drand48'), 576: (716, 'random'), 4608: (4992, 'the utmp record read last'), 5120: (9216, "getmntent's text"), 9216: (9234, 'ether_ntoa'), 9280: (9664, 'getutxent'), 9664: (10048, 'getutxid'), 10048: (10432, 'getutxline')}
last = 0
for a, (e, n) in sorted(records.items()):
    if a < last: print(f'{n} at {a} runs into the part before it, which ends at {last}'); bad = 1
    last = e
for n in re.findall(r'Raw\.records\(\) \+ (\d+)', text) + re.findall(r'\(if users \{ (\d+) \} else \{ (?:\d+) \}\)', text) + [str(at(c)) for c in ('LOG', 'R48', 'RT')]:
    if int(n) not in records and int(n) not in (360, 368): print(f'Raw.records() + {n} is no part that check/block.py knows'); bad = 1
# the other rooms, by what each function may write at most: (start, end, who). check/keep.c calls them all and looks
rooms = {
    'G_SCRATCH, 256 bytes': (256, [(0, 26, 'strerror'), (32, 61, 'strsignal'), (64, 120, 'gmtime and localtime'), (128, 208, 'asctime')]),
    'G_NAMES, 512 bytes': (512, [(0, 64, 'ttyname and ptsname'), (64, 80, 'tmpnam'), (128, 384, 'getlogin')]),
    'G_MBSTATE': (at('G_MBSTATE') and 8152 - at('G_MBSTATE'), [(0, 8, 'mbrtowc'), (8, 16, 'mbrlen'), (16, 24, 'mbsrtowcs'), (24, 32, 'mbrtoc32')]),
    'Raw.locale_text()': (1024, [(0, 12 * (17 + 1 + 11 + 1), 'setlocale'), (768, 844, 'short names'), (904, 1000, 'localeconv')]),
    'Raw.net_room()': (4096, [(0, 32 + 1000, 'getservbyname'), (1056, 1088, 'getprotobyname'), (1104, 1104 + 48 + 2800, 'gethostbyname')]),
    'kept()': (32768, [(at('K_OLD'), at('K_OLD') + 700, 'ecvt'), (at('K_PATTERN'), at('K_PATTERN') + 64, 're_comp'), (at('K_TABLE'), at('K_TABLE') + 64 + 1900, 'getfsent'),
                       (at('K_SHADOW'), at('K_SHADOW') + 80 + 1100, 'fgetspent'), (at('K_GROUPS'), at('K_GROUPS') + 40 + 2700, 'fgetsgent'), (at('K_PASSWORD'), at('K_PASSWORD') + 4096, 'getpass'),
                       (at('K_USER'), at('K_USER') + 9, 'cuserid'), (at('K_RESOLVER'), at('K_RESOLVER') + 568, '__res_state'), (at('K_RPC'), at('K_RPC') + at('L_ROOM'), 'getrpcent'),
                       (at('K_NET'), at('K_NET') + 32 + 1500, 'getnetbyname'), (at('K_NET') + 1600, at('K_NET') + 1600 + 32 + 1500, 'getrpcbyname'), (at('K_NETGROUP'), at('K_NETGROUP') + 32, 'getnetgrent')]),
}
for room, (size, parts_) in rooms.items():
    last = 0
    for a, e, n in sorted(parts_):
        if a < last or e > size: print(f'{room}: {n} ({a} to {e}) runs into its neighbour or past the end'); bad = 1
        last = e
heap = (pathlib.Path(__file__).parent.parent / 'src/malloc.blood').read_text()
# the thread's block: each part's size
thread = dict(T_BINS=52 * 8, T_BIG=24 * 8, T_BIG_BYTES=8, T_BIG_SEEN=96, T_LOCALE=8, T_H_ERRNO=8, T_DLERROR=16, T_TOP=104, T_LIMIT=104, T_STACKS=16 * 512 + 12 * 256 + 24 * 64, T_KEYS=512, T_MORE_KEYS=8, T_ROBUST=24)
place = {n: int(v, 0) for n, v in re.findall(r'const (T_[A-Z_]+): u64 = (0x[0-9a-f]+)', text)}
order = sorted((v, n) for n, v in place.items())
for (a, n), (b, m) in zip(order, order[1:]):
    if a + thread.get(n, 1) > b: print(f"{n} ({a:#x}, {thread.get(n, 1)} bytes) runs into {m} ({b:#x}) in the thread's block"); bad = 1
# every word of malloc lies in the part its name says
for n, v in re.findall(r'const (M_[A-Z_]+): u64 = (\d+)', heap):
    if not (4096 <= int(v) < at('Q_LOCK') or 1920 <= int(v) < 1960): print(f'{n} ({v}) is outside its part'); bad = 1
last = max(int(v) for n, v in re.findall(r'const (M_[A-Z_]+): u64 = (\d+)', heap))
print(f"the library's block: {len(parts)} parts, malloc's end at {last + 8} of {at('Q_LOCK')}")
sys.exit(bad)
