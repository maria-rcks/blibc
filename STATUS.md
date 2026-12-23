# blibc: where it stands

A static library: 491 functions and 116 more names for them, in 120 KB of code. A C program that was compiled with glibc's headers links with it unchanged, and so does the Blood coreutils binary. **Not ready for use. Threads can't be started yet.**

## What works

| Part | State |
|---|---|
| Start and end of a program | constructors, thread-local variables, IFUNCs a program brings, `atexit`, `abort` |
| Strings and memory | all of the common functions, AVX2 or plain by processor |
| Allocator | complete for one thread; the paths between threads are written and have never run |
| Streams | all kinds of buffers, `popen`, `open_memstream`, `fopencookie`; not `fmemopen`, `tmpfile` or wide streams |
| `printf` | everything but wide-character details and `LC_NUMERIC` grouping (`'` does nothing) |
| Reading numbers | `strtol` and `strtod` families, exact |
| Time | clocks without a system call, zone files, rules in `TZ`, `strftime` |
| Programs, signals, folders, jumps | `fork`, `posix_spawn`, `system`, `sigaction`, `readdir`, `setjmp` |
| Missing | starting threads, mutexes and semaphores, `scanf`, `getopt`, `regcomp`, `glob`, locales, wide characters, users and groups, sockets' name lookup, mathematics, `syslog`, shared libraries |

## How it was checked

All on a VM: Ubuntu 24.04 with glibc 2.39 and musl 1.2.4, kernel 7.0, AMD EPYC, 16 cores. `check/all.sh` repeats everything but the last four rows.

| Check | Result |
|---|---|
| String functions against glibc, blocks at the edge of a page | 19 million rounds in each of three modes, equal |
| One object, linked with both libraries, same random seeds: numbers, streams, dates, processes, letters | equal on 16 seeds, more than 700,000 lines |
| Heap: long random runs with patterns in each block | 16 seeds, nothing damaged. One thread |
| Defences: smashed stack, double free, stray pointers, overwritten links, `__*_chk`, setuid | 14 of 14 as they should be |
| musl's libc-test, functional and regression, static | 139 programs. 39 pass, 4 fail that fail on glibc too, 1 doesn't compile with glibc's headers, **95 don't link because a function is missing** |
| Blood coreutils against GNU, its own fuzzer, 57,720 command lines | the same kinds of difference as with musl. All are the tool's own |
| Processor without AVX2, emulated by QEMU | numbers, streams, dates, heap and strings equal |
| LTP's Open POSIX tests, busybox, Debian's programs | not tried yet |

Where we differ from glibc on purpose: `%#g` keeps its zeros when rounding reaches the next power of ten; rules in `TZ` hold before 1970; summer time holds in very far years; `rand` gives other numbers for the same seed.

Known limits: 128 thread keys instead of 1024, 32 `pthread_atfork` sets, `/etc/localtime` is read once, rounding modes other than the default are ignored when printing and reading, `strcoll` compares bytes.

## Start-up

Microseconds from `vfork` to `waitpid`, median of 3,000 interleaved starts on one core, two rounds. The program calls `malloc`, `snprintf` and `puts`. The second number takes away an assembly program that only exits, so it is what the library and the program cost.

| | Median | Above an empty program | System calls |
|---|---|---|---|
| **blibc, static** | 91, 97 | **10, 10** | 4 |
| musl, static | 93, 103 | 12, 15 | 11 |
| musl, dynamic | 160, 179 | 80, 91 | |
| glibc, static | 203, 230 | 122, 142 | 18 |
| glibc, dynamic | 283, 303 | 202, 215 | 36 |
| Blood `head -n 1` on **blibc** | 139, 157 | **58, 69** | 9 |
| Blood `head -n 1` on musl | 148, 165 | 67, 77 | 19 |
| GNU `head -n 1`, dynamic | 307, 334 | 227, 246 | |

The slowest starts were 0.6 to 5.7 ms for all of them, without a pattern. No other speed has been measured: not the allocator, not `memcpy`, not `printf`.

## The hardest parts, honestly

1. **The dynamic loader with glibc's versions.** Debian's `libstdc++`, `libgcc_s` and NSS modules use names marked `GLIBC_PRIVATE` and the loader's inner structures (`_rtld_global`, `__tls_get_addr`, `_dl_find_object`). Those aren't in any public document, and reading glibc's source is not allowed here. They can only be learned from the outside.
2. **All or nothing.** A program that loads one library made for glibc needs every symbol that library names, about 2,900 versioned names in `libc.so.6` alone. One missing name stops `node` or `python3` before `main`.
3. **Threads.** Cancellation that unwinds C++ frames, robust and priority mutexes, condition variables without lost wakeups, `fork` in a program with threads. The mistakes show up once in a million runs.
4. **Mathematics.** glibc's `libm` is accurate to less than one unit in the last place, and programs compare its digits. Matching that is a project of its own.
5. **Locales and `iconv`.** en_US.UTF-8 sorts by ISO 14651, a table of tens of thousands of entries, and `sort` must give the same order as before.
6. **Blood itself.** It is pre-alpha. The build depends on the shape of its IR, so each new version can break `bare.py`. It says so when that happens.

## Next

1. Threads: start and join, mutex, condition, semaphore, once, cancellation. Then run the allocator on 16 threads against glibc's.
2. `getopt`, `scanf`, `regcomp`, `glob`, users and groups, the C.UTF-8 locale: what busybox needs. Then its own test suite.
3. The 95 libc-test programs that don't link, and LTP's Open POSIX tests.
4. Speed of `memcpy`, `malloc`, `printf` and `strtod` against glibc. The last two need a fast path for common numbers.
5. The shared library with version names, then the loader, in a Debian container.

## For the next one here

- `src/` is Blood, `prim/` is LLVM IR for what Blood can't say, `crt/` is assembly, `build/` turns them into `out/lib`, `check/` compares with glibc.
- To add a function: `@export("blc_NAME") pub fn c_NAME(...) needs { Raw }` in `src/`. Other names for it go in `symbols.txt`. Pointers are `u64`. Put `@overflow(wrap)` on anything that does arithmetic on addresses.
- Blood refuses a function with more than about 180 statements, and an `@export` without `needs` can't be called from Blood.
- A struct of 16 bytes comes back in two registers, a larger one through memory. `bare.py` compares the types of each primitive, because the linker doesn't.
- Build and test on a VM, never on a machine people use.
