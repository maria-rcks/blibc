# blibc: where it stands

A static C library for Linux x86-64: 1,018 functions and 192 more names for them, in 378 KB of code and tables. Programs compiled with glibc's headers link with it unchanged, busybox among them. **Early work, not ready for real use: there is no shared library yet, so programs that load glibc at start can't use it.**

## What works

| Part | State |
|---|---|
| Start and end of a program | constructors, thread-local variables, IFUNCs a program brings, `atexit`, `abort` |
| Strings and memory | all common functions, AVX2 or plain by processor; no AVX-512 forms |
| Allocator | a store for each thread, blocks freed by other threads, memory given back |
| Threads | start, join, cancellation, keys, all kinds of mutex except priority ceilings, conditions, semaphores, read-write locks, barriers, C11 threads |
| Streams | every kind of buffer, `popen`, `open_memstream`, `fmemopen`, `fopencookie`, wide characters |
| `printf`, `scanf`, `strtod` and their families | exact for every precision and for `long double`; wide `printf` and `scanf` are missing |
| Regular expressions, `fnmatch`, `glob` | with GNU's additions |
| Locales | C, C.UTF-8 and en_US.UTF-8 for characters. Sorting, dates and numbers are always C's |
| Names on the network | `/etc/hosts` and DNS, without plugins |
| Time | clocks without a system call, zone files, rules in `TZ`, `strftime`, `strptime`, timers |
| Programs, signals, terminals, users, mounts, message queues, asynchronous I/O | the usual functions |
| Mathematics | only `exp`, `log`, `pow`, `sin`, `cos`, `atan`, `atan2`, `sqrt`, `fabs` |
| **Missing** | the shared library and the loader, most of mathematics, `iconv`, message catalogs, `wordexp`, `crypt`, sorting rules of en_US, forced unwinding of C++ frames on cancellation |

## How it was checked

On a virtual machine: Ubuntu 24.04 with glibc 2.39 and musl 1.2.4, kernel 7.0, AMD EPYC, 16 cores. The reference is that glibc, not the newest one. `check/` has a script for each row.

| Check | Result |
|---|---|
| One object file, linked with both libraries, same random seeds: numbers, streams, heap, dates, processes, texts and patterns by format, letters, threads | equal, except for the differences listed below |
| String functions against glibc, blocks at the edge of a page | 6.4 million rounds in each of three modes (plain, AVX2, AVX2 with `rep movsb`), equal |
| Regular expressions against glibc, 24,000 patterns | verdict and match differ in 8 lines |
| Names and addresses, with a name server that also sends forged, looping and cut answers | 3 of 6,089 lines differ |
| Mathematics against glibc, 1.6 million values each | never more than one unit in the last place apart |
| Defences: smashed stack, double free, stray pointers, overwritten links, `__*_chk`, setuid | 14 of 14 as they should be |
| musl's libc-test, functional and regression, static | 139 programs: 115 pass, 13 fail that fail on glibc too, 1 doesn't compile with glibc's headers, 10 need something that is missing here |
| Open POSIX tests from LTP | 1,570 programs: 1,424 pass, 135 end with the same verdict as on glibc, 9 differ, 2 don't link. The 39 for shared memory were run again after a fix |
| busybox 1.36.1, its own suite | 907 pass, 18 fail, the same as on glibc |
| Its shells `ash` and `hush`, 692 scripts | the same as on glibc, except for one or two that depend on timing on both |
| Thread stress | hundreds of parallel runs without a hang in the current version. One run of an earlier version was still alive at its time limit, and the cause wasn't found |
| Without AVX2, with `PLAIN=1` | every comparison above that runs one object on both libraries: the same result as with AVX2 |
| Debian's own programs, Python, Node | not possible without the shared library |

Where we differ from glibc on purpose:

- `%#g` keeps its zeros when rounding reaches the next power of ten.
- Rules in `TZ` hold before 1970, and summer time holds in very far years.
- In UTF-8, `?` in a shell pattern is one character. glibc 2.39 also lets it match one byte of several.
- `^`, `$` and `\b` in regular expressions hold only where they should. glibc sometimes takes them wrongly after a line's end or when they are repeated.
- Ranges such as `[à-ï]` go by character number in every locale. In en_US.UTF-8, glibc goes by its sorting table.

Known limits: priority ceilings for mutexes (`PTHREAD_PRIO_PROTECT`) are refused. 32 `pthread_atfork` sets. `/etc/localtime` is read once. Rounding modes other than the default are ignored when printing and reading. `%n` works in a format that can be written to. Cancelling a thread doesn't run the destructors of C++ objects.

## Speed

Same virtual machine. These are from an earlier set of measurements; `bench/run.sh` repeats all of them, with more opponents. Ratios above 1 mean that blibc is faster than glibc.

### Start-up

Microseconds from `vfork` to `waitpid` above an assembly program that only exits. The program calls `malloc`, `snprintf` and `puts`. Median of 3,000 starts that alternate between the libraries on one core.

| | Quiet machine, an earlier version | Busy machine, this version | System calls |
|---|---|---|---|
| **blibc, static** | **10** | **42** | 4 |
| musl, static | 12 to 15 | 49 | 11 |
| musl, dynamic | 80 to 91 | 204 | |
| glibc, static | 122 to 142 | 297 | 18 |
| glibc, dynamic | 202 to 215 | 522 | 36 |

The virtual machine shares its hardware, and the second column was taken in a busy hour. Only numbers of the same column can be compared.

### Allocator and functions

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

**Hot functions**, blibc against glibc, median of 3: faster in `snprintf` of short and exact floating point (1.4 to 1.7), `fputs`, `fgets`, `getenv`, `exp`, `sin` (1.4 to 1.7), `log`, `qsort`, short `strlen` and `strcmp` (1.1 to 1.3). About level in `memcpy`, `memset` and `memcmp` of 4 KB and more, `memchr`, `strtol`, `snprintf` of integers. **Slower** in `strcmp` of 1,000 bytes (0.39), `strstr` (0.39), `memset` of 64 bytes (0.48), `pow` (0.60), `snprintf` of very large numbers (0.66), `sscanf` (0.69), `snprintf` with text (0.72), `localtime_r` (0.74), `strtod` (0.79 to 0.92), `memcpy` of 256 bytes (0.80).

Not measured yet: other allocators, LLVM's libc, AVX-512, current versions of glibc and musl, locks, thread start, `regexec`, real programs.

## The hardest parts ahead

1. **The dynamic loader with glibc's versions.** Debian's `libstdc++`, `libgcc_s` and NSS modules use names marked `GLIBC_PRIVATE` and the loader's inner structures. No public document describes them. They can only be learned from the symbol tables of the programs and from behavior.
2. **All or nothing.** One missing name stops a program before `main`, and glibc has thousands.
3. **Mathematics.** Programs compare digits, and most functions are still to be written.
4. **Sorting rules and `iconv`.** Tables of tens of thousands of entries, and `sort` must give the same order as before.
5. **Blood itself** is pre-alpha. The build depends on the shape of its output, and says so when that changes.

## For the next one here

- `src/` is Blood, `prim/` is LLVM IR for what Blood can't say, `crt/` is assembly, `build/` turns them into `out/lib`, `check/` compares with glibc.
- To add a function: `@export("blc_NAME") pub fn c_NAME(...) needs { Raw }` in `src/`. Other names for it go in `symbols.txt`. Pointers are `u64`. Put `@overflow(wrap)` on anything that does arithmetic on addresses.
- Blood refuses a function with more than about 180 statements, and an `@export` without `needs` can't be called from Blood. A text literal inside a loop or before an early return can pull in Blood's runtime: the build then stops, and moving the literal out helps.
- A struct of 16 bytes comes back in two registers, a larger one through memory. `bare.py` compares the types of each primitive, because the linker doesn't.
- Memory the library uses for itself comes from `c_malloc` and goes to `c_free`. What a program gets to free comes from `Raw.pub_malloc`, so that a program's own allocator serves both.
- Build and test on a virtual machine, never on one that people use.
