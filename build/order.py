#!/usr/bin/env python3
"""Which functions of libc.so.6 lie side by side: those that every start runs, so that it touches few pages.

usage: order.py SOURCES... <NM_OUTPUT >ORDER, for lld's --symbol-ordering-file. All functions of the loader's sources come first,
and then the ones named here, which it calls."""
import re, sys

CALLED = """length_v1 length_v3 length_v4 length_slow c_strlen strncmp_v1 strncmp_v3 strncmp_v4 c_strncmp c_strcpy c_stpcpy c_strcmp find_last c_memcpy
copy_v1 copy_v3 copy_v4 copy_long_v3 fill_v1 fill_v3 fill_v4 c_memset last_byte cpu_ask run_array c_atexit at_exit_add c_exit run_exits flush_all
flush_every c__exit c_strlcpy drop_variables hold_std_fds c_cxa_finalize c_cxa_atexit""".split()
own = set()
for f in sys.argv[1:]:
    own |= set(re.findall(r'\bfn (\w+)\(', open(f).read()))
names = [l.split()[2] for l in sys.stdin if len(l.split()) == 3 and l.split()[1] in 'tTwW']
short = {}
for n in names:
    m = re.match(r'blood\$blibc_libc\.(\w+)\$', n)
    short.setdefault(m[1] if m else re.sub(r'^blc_', 'c_', n), []).append(n)
print('__blibc_loader')
for k in [*sorted(own & set(short)), *CALLED]:
    print(*short.get(k, []), sep='\n')
