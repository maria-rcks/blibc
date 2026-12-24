#!/usr/bin/env python3
"""cut.py SRC: takes the loader's protections out of a copy of the sources, for check/defend.sh. A cut that no longer fits
is an error: then a protection has moved, and this list must follow."""
import sys

CUTS = {
    'loader.blood': [
        ('Raw.ld64(m + M_FIXED_SIZE) != 0 && to > from &&', 'false &&'),
        ('if kind == 0x6474e551 && (Raw.ld32(p + 4) & 1) != 0 {', 'if false {'),
        ('if (Raw.ld32(p + 4) & 3) == 3 {', 'if false {'),
        ('if (Raw.ld32(p + 4) & 1) != 0 && file != mem {', 'if false {'),
        ('if want(m, D_TEXTREL) != 0 || (want(m, D_FLAGS) & 4) != 0 {', 'if false {'),
        ('if Raw.ld32(g + G_SECURE) != 0 { library_path = 0; drop_variables(envp); hold_std_fds() }', ''),
        ('preload_list(program, list, length(list), Raw.ld32(Raw.g() + G_SECURE) != 0)', 'preload_list(program, list, length(list), false)'),
        ('(Raw.ld32(Raw.g() + G_SECURE) != 0 && !is_system_folder(t, length(t)))', 'false'),
        ('needs { Raw } { segment_holds(m, p, n, 4, 0) }', 'needs { Raw } { true }'),
        ('Raw.ld64(ph + 40) - (p - low) }\n    }\n    0\n', 'Raw.ld64(ph + 40) - (p - low) }\n    }\n    0x7fffffff0000\n'),
        ('(p >= low && p < high && high - p >= 8) || (if has(m, MS_OPEN) { segment_holds(m, p, 8, 2, 0) && !hits_table(m, p) } else { segment_holds(m, p, 8, 2, M_WRITE) }) }', 'true }'),
        ('&& ends_within(c, size, key) && ends_within(c, size, value)', ''),
        ('Raw.st64(tp + T_CANARY, Raw.ld64(random) & 0xffffffffffffff00)', 'Raw.st64(tp + T_CANARY, 0x1100)'),
        ('Raw.st64(tp + T_GUARD, Raw.ld64(random + 8))', 'Raw.st64(tp + T_GUARD, 0x1100)'),
        ('Raw.sys6(9, 0, high - low, first_rights,', 'Raw.sys6(9, 0x700000000000 + low + Raw.ld64(Raw.g() + G_LOADS) * 0x10000000, high - low, first_rights,'),
        ('Raw.sys6(9, 0, high - low + (align - 4096), 0, 0x4022,', 'Raw.sys6(9, 0x700000000000 + low + Raw.ld64(Raw.g() + G_LOADS) * 0x10000000, high - low + (align - 4096), 0, 0x4022,'),
        ('if has(m, MS_STARTED) || has(m, MS_PROGRAM) { return }', 'if has(m, MS_PROGRAM) { return }'),
    ],
}
for f, cuts in CUTS.items():
    s = open(f'{sys.argv[1]}/{f}').read()
    for old, new in cuts:
        if s.count(old) != 1:
            sys.exit(f'cut.py: {s.count(old)} places in {f} look like: {old}')
        s = s.replace(old, new)
    open(f'{sys.argv[1]}/{f}', 'w').write(s)
