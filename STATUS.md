# blibc: where it stands

A static C library for Linux x86-64: 1,335 functions and 624 more names for them, in 605 KB of code and tables. **Early work, not ready for real use.** There is also a shared library, `out/lib/libc.so.6`, which is its own loader. **It is new and only for containers.** What runs on it is listed under "Debian programs that start".

## What works

| Part | State |
|---|---|
| Start and end of a program | constructors, thread-local variables, IFUNCs a program brings, `atexit`, `abort`, programs that can move (`-static-pie`) |
| Strings and memory | all common functions, plain, AVX2 or AVX-512 by processor |
| Allocator | a store for each thread, blocks freed by other threads, memory given back. It has no settings: `mallopt` returns 0 |
| Threads | start, join, cancellation, keys, all kinds of mutex except priority ceilings, conditions, semaphores, read-write locks, barriers, C11 threads |
| Streams | every kind of buffer, `popen`, `open_memstream`, `fmemopen`, `fopencookie`, wide characters |
| `printf`, `scanf`, `strtod` and their families | exact for every precision and for `long double`; wide `printf` and `scanf` are missing |
| Regular expressions, `fnmatch`, `glob` | with GNU's additions |
| Locales | C, C.UTF-8 and en_US.UTF-8 for characters. Sorting, dates and numbers are always C's |
| Names on the network | `/etc/hosts` and DNS, without plugins |
| Time | clocks without a system call, zone files, rules in `TZ`, `strftime`, `strptime`, timers |
| Programs, signals, terminals, users, mounts, message queues, asynchronous I/O | the usual functions |
| Mathematics | everything of `<math.h>` and `<fenv.h>` for `double`, `float` and `long double`, the functions of C23 too, but for the Bessel functions of `long double`. No complex numbers and no `_Float128` yet. `libm.a` exists so that `-lm` works, and is empty: the functions are in `libc.a` |
| Loader | needed libraries, versions, `RPATH`, `RUNPATH`, `$ORIGIN`, `ld.so.cache`, preloading, copies, thread-local variables, constructors; `dlopen`, `dlsym`, `dlvsym`, `dladdr`, `dlinfo`, `dl_iterate_phdr`, `_dl_find_object`, with `RTLD_NEXT` and local names. Binding is always immediate. A library stays loaded after `dlclose`. Destructors run in the exact reverse of the constructors, where glibc sorts libraries that don't need each other |
| **Missing** | lazy binding, running the loader as a program (`ldd`), other namespaces with `dlmopen`, message catalogs behind `gettext`, encodings with tables in `iconv`, complex and `_Float128` mathematics, wide `printf` and `scanf`, `wordexp`, `crypt`, sorting rules of en_US, forced unwinding of C++ frames on cancellation |

## How it was checked

On a virtual machine: Ubuntu 24.04 with glibc 2.39 and musl 1.2.4, kernel 7.0, AMD EPYC, 16 cores. The reference is that glibc, not the newest one. `check/` has a script for each row. `check/all.sh` runs the quick ones and fails when anything differs that `check/known` doesn't list with its cause.

| Check | Result |
|---|---|
| One object file, linked with both libraries, same random seeds: numbers, streams, heap, dates, processes, texts and patterns by format, letters, threads | equal, except for the differences listed below |
| String functions against glibc, blocks at the edge of a page | 3.2 million rounds in each of four modes (plain, AVX2, AVX2 with `rep movsb`, AVX-512), equal |
| Regular expressions against glibc, 24,000 patterns, with every group | 29 lines differ, listed with their causes in `check/known/patterns`: 7 in the verdict or the match, 22 only in a group |
| Names and addresses, with a name server that also sends forged, looping and cut answers | 3 of 6,089 lines differ |
| Mathematics against the true value, from MPFR, 20,000 arguments for each of 93 functions (`check/reals.sh`) | with and without AVX2: 69 functions within 0.6 units in the last place, the others within 1, except for the Bessel functions near their zeros |
| Mathematics against glibc 2.44 on special values, in all four rounding modes, with error numbers and flags | equal, but for what `check/known/reals` lists with its cause |
| musl's libc-test, mathematics | 162 programs pass, 3 fail that fail on glibc too, 3 don't compile with glibc's headers, 31 need `long double` functions that are missing |
| Defences: smashed stack, double free, stray pointers, overwritten links and constants, the mode that finds writes after free, `__*_chk`, a new heap address in each run, a set-uid program's variables, all of it again with `-static-pie` | as they should be |
| musl's libc-test, functional and regression, static | 139 programs: 117 pass, 12 fail that fail on glibc too, 1 doesn't compile with glibc's headers, 9 need something that is missing here. Its mathematics has a row of its own |
| Open POSIX tests from LTP | 1,570 programs: 1,428 pass, 132 end with the same verdict as on glibc, 8 differ, all of them for priority ceilings, 2 don't link. Two for `pthread_create` were run again after a fix |
| busybox 1.36.1, its own suite | 907 pass, 18 fail, the same as on glibc |
| Its shells `ash` and `hush`, 692 scripts | the same as on glibc, except for one or two that depend on timing on both |
| Thread stress | hundreds of parallel runs without a hang in the current version. One run of an earlier version was still alive at its time limit, and the cause wasn't found |
| Without AVX2, with `PLAIN=1` | every comparison above that runs one object on both libraries: the same result as with AVX2 |
| Debian 13's own programs on the shared library, in a container (`check/debian.sh`) | 32 of 32 lines give the same output and exit code as on glibc |
| The loader's protections (`check/defend.sh`): read-only after binding, no executable stacks or writable code, random places and canaries, constructors once, 3,000 damaged libraries, 200 damaged caches, set-uid programs beside glibc | all hold, and each check fails on a library without them |
| Libraries at run time (`check/dl.sh`): names, errors, variables in 300 threads, exceptions through libraries | the same as on glibc |

Where we differ from glibc on purpose:

- `%#g` keeps its zeros when rounding reaches the next power of ten.
- Rules in `TZ` hold before 1970, and summer time holds in very far years.
- In UTF-8, `?` in a shell pattern is one character. glibc 2.39 also lets it match one byte of several.
- `^`, `$` and `\b` in regular expressions hold only where they should. glibc sometimes takes them wrongly after a line's end or when they are repeated.
- `rand_r` gives other numbers for the same seed.
- Ranges such as `[à-ï]` go by character number in every locale. In en_US.UTF-8, glibc goes by its sorting table.

Known limits: priority ceilings for mutexes (`PTHREAD_PRIO_PROTECT`) are refused. 32 `pthread_atfork` sets. `/etc/localtime` is read once. Rounding modes other than the default are ignored when printing and reading. `%n` works in a format that can be written to. Cancelling a thread doesn't run the destructors of C++ objects.

### Mistakes with memory

- **Always on:** a double free, a pointer into a block and one that was never handed out stop the program. So does a link between free blocks that was written over, when it is used.
- **Not always noticed:** a write to a block after it was freed. The blocks a thread keeps for its next `malloc` hold no links, so such a write changes nothing the allocator relies on, and the program goes on. It can still damage the program's own data, once the block is handed out again.
- **`BLIBC_CHECK_HEAP=1` in the environment finds those writes.** Freed blocks are filled with a pattern and wait behind up to 8191 others or 64 MiB. A damaged one stops the program when its turn comes, or when the program ends. Blocks over 16 KiB can't be touched while they wait. The mode costs time and memory, and is off for set-uid programs.

### Memory that is given back

What a program frees goes back to the kernel after about a second of rest. There is no helper thread. A later `malloc` or `free` does it, or the first call that waits: `poll`, `epoll_wait`, `read`, `accept`, `nanosleep`, a mutex or condition and others wait for half a second, give the memory back if nothing came, and go on waiting. That only happens when more than about 4 MiB is free. A program that frees and then computes without waiting or allocating keeps what it freed. `select` with a time limit, `clock_nanosleep` and `waitpid` don't give anything back that was freed in the last half second.

## Debian programs that start

Unchanged, from Debian 13, in a container where only glibc's files were replaced. `check/debian.sh` runs what is listed here and in `check/debian.list` on glibc too and compares. That they pass says that these uses work, not that all do.

| Package | Version | What was tried |
|---|---|---|
| coreutils | 9.7-3 | `ls`, `sort`, `cp`, `chmod`, `stat`, `du`, `date`, `id`, `factor` and others |
| bash | 5.2.37-2+b10 | arithmetic, arrays, traps, jobs, process substitution, UTF-8 |
| grep | 3.11-4 | basic, extended and Perl patterns |
| sed | 4.9-2+deb13u1 | addresses, groups, `y` |
| mawk | 1.3.4.20250131-1 | fields, arrays, `printf` |
| findutils | 4.10.0-3 | `find`, `xargs` |
| tar | 1.35+dfsg-3.1 | packs and unpacks, with gzip |
| perl-base | 5.40.1-6+deb13u1 | hashes, patterns, users, services |
| perl | 5.40.1-6+deb13u1 | modules in C: `POSIX`, `List::Util`, `Data::Dumper` |
| git | 1:2.47.3-0+deb13u1 | init, commit, log, diff, clone, push, gc, blame, grep, fsck |
| python3 | 3.13.5-1 | threads, processes, `json`, `re`, `hashlib`, `ctypes`, `sqlite3`, `decimal` |
| sqlite3 | 3.46.1-7+deb13u2 | tables, sums, functions |
| bc | 1.07.1-4 | 30 digits of pi |
| file | 1:5.46-5 | text and ELF |
| procps | 2:4.0.4-9 | `ps`, `free`, `uptime` |
| util-linux | 2.41.5-0+deb13u1 | `column`, `lsblk`, `uuidgen`, `hexdump`, `mountpoint` |
| openssl | 3.5.10-1~deb13u1 | a digest |
| xz-utils | 5.8.1-1+deb13u2 | `xz` and `zstd`, there and back |
| binutils | 2.44-3 | `readelf`, `strings`, `objdump` |
| nodejs | 20.19.2+dfsg-1+deb13u3 | HTTP server and `fetch`, workers, child processes, files, `crypto`, `zlib`, `Intl`, WebAssembly |

## Speed

`bench/run.sh` measures every row against glibc, musl, LLVM's libc, mimalloc, jemalloc and tcmalloc in their newest releases, and `bench/table.py` prints the table, lost rows too.

### Start-up

Microseconds from `vfork` to `waitpid` above an assembly program that only exits. Middle of six passes of 5,000 starts each, in random order on one core; in brackets the lowest and highest pass. Every defence listed above is in.

| | Memory, `snprintf`, `puts` | Only `write` | System calls of the first |
|---|---|---|---|
| **blibc, static** | **22** (20 to 23) | 10 | 6 |
| musl 1.2.6, static | 28 (27 to 32) | **7** | 11 |
| musl, dynamic | 66 (63 to 72) | | |
| glibc 2.44, static | 114 (110 to 122) | | 18 |
| glibc, dynamic | 207 (202 to 222) | | 40 |

Earlier versions of this page said 10 µs, and a clear lead over musl. That measurement was wrong: the assembly program always ran right after the slowest one, which made it look slower and everything else faster.

### Allocator and functions

These numbers are from an earlier version, against glibc 2.39 and musl 1.2.4. Ratios above 1 mean that blibc is faster.

**Allocator**, millions of operations a second, median of 2:

| | Threads | blibc | glibc | musl |
|---|---|---|---|---|
| one block, taken and freed | 1 | 108 | 81 | 3 |
| | 16 | 1,165 | 865 | 1 |
| 1,000 live blocks up to 1 KB | 1 | 70 | 32 | 13 |
| | 16 | 845 | 472 | 1 |
| blocks freed by other threads | 1 | 63 | 31 | 10 |
| | 16 | 46 (17 MB) | 35 (3 MB) | 1 |
| big blocks, 20 to 220 KB | 1 | 55 | 1.2 | 0.1 |
| | 16 | 181 | 7 | 0 |
| a block that grows with `realloc` | 1 | 7.7 | 7.4 | 0.9 |
| | 16 | **90** | **103** | 0 |

**Mathematics**: `docs/table-maths.md` has every function against glibc 2.44, musl and LLVM's libc: 38 rows won, 148 lost. `exp`, `exp2`, `exp10`, `log`, `sin` and `cos` are ahead or level. The worst are `tan` and the functions of a `float` that go through the double's: two to six times glibc's time.

**Hot functions**, blibc against glibc, median of 3: faster in `snprintf` of short and exact floating point (1.4 to 1.7), `fputs`, `fgets`, `getenv`, `exp`, `sin` (1.4 to 1.7), `log`, `qsort`, short `strlen` and `strcmp` (1.1 to 1.3). About level in `memcpy`, `memset` and `memcmp` of 4 KB and more, `memchr`, `strtol`, `snprintf` of integers. **Slower** in `strcmp` of 1,000 bytes (0.39), `strstr` (0.39), `memset` of 64 bytes (0.48), `pow` (0.60), `snprintf` of very large numbers (0.66), `sscanf` (0.69), `snprintf` with text (0.72), `localtime_r` (0.74), `strtod` (0.79 to 0.92), `memcpy` of 256 bytes (0.80).

## The hardest parts ahead

1. **The dynamic loader with glibc's versions.** Debian's `libstdc++`, `libgcc_s` and NSS modules use names marked `GLIBC_PRIVATE` and the loader's inner structures. No public document describes them. They can only be learned from the symbol tables of the programs and from behavior.
2. **All or nothing.** One missing name stops a program before `main`, and glibc has thousands.
3. **Mathematics.** Programs compare digits, and glibc 2.44 rounds most functions of `double` correctly. Ours are within one unit, not equal.
4. **Sorting rules and `iconv`.** Tables of tens of thousands of entries, and `sort` must give the same order as before.
5. **Blood itself** is pre-alpha. The build depends on the shape of its output, and says so when that changes.

## For the next one here

- `src/` is Blood, `prim/` is LLVM IR for what Blood can't say, `crt/` is assembly, `build/` turns them into `out/lib`, `check/` compares with glibc.
- To add a function: `@export("blc_NAME") pub fn c_NAME(...) needs { Raw }` in `src/`. Other names for it go in `symbols.txt`. Pointers are `u64`. Put `@overflow(wrap)` on anything that does arithmetic on addresses.
- Blood refuses a function with more than about 180 statements, and an `@export` without `needs` can't be called from Blood. A text literal inside a loop or before an early return can pull in Blood's runtime: the build then stops, and moving the literal out helps.
- A struct of 16 bytes comes back in two registers, a larger one through memory. `bare.py` compares the types of each primitive, because the linker doesn't.
- Memory the library uses for itself comes from `c_malloc` and goes to `c_free`. What a program gets to free comes from `Raw.pub_malloc`, so that a program's own allocator serves both.
- Build and test on a virtual machine, never on one that people use.
