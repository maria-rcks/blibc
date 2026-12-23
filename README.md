<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="blibc" height="56">
</picture>

A C library that Linux programs can use in place of glibc.

Written in [Blood](https://blood-lang.org), an experiment in building a Linux system from the bottom up. Early work: do not rely on it.

Today it is above all a static library for x86-64, for programs compiled with glibc's headers. busybox, Lua, SQLite, zstd and redis link with it unchanged. A program that needs a function blibc doesn't have stops at the link: it has 1,266 of the 1,777 public names of glibc 2.44's `libc.a`, and 779 of the 1,104 of its `libm.a`. Mathematics for complex numbers, `iconv`, and wide `printf` and `scanf` are missing. So is what C++ needs in a static program.

## How much faster

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start a small program: blibc 45 µs, glibc 305, musl 53. Read a 17 digit number: 23 ns, 87, LLVM 49. Print text and a number: 43 ns, 72, LLVM 71. Search with a regular expression: 34 µs, 65, musl 318. SQLite with 60,000 rows: 156 ms, 203, musl 261. Lua with 400,000 tables: 240 ms, 215, musl 243. Heap with 16 busy threads: 374 ms, 625, mimalloc 313." width="760">
</picture>

<!-- numbers: bench/table.py --readme -->
| | blibc | glibc | musl | best other | against the best other |
|---|--:|--:|--:|--:|--:|
| Start a small static program, µs | 44.8 | 305 | 52.8 | musl 52.8 | **1.2x faster** |
| Read a number with 17 digits, ns | 23 | 86.8 | 208 | LLVM's libc 48.8 | **2.1x faster** |
| Print text and a number, ns | 42.9 | 71.6 | 190 | LLVM's libc 71.3 | **1.7x faster** |
| Search 20 KB with a regular expression, µs | 33.5 | 65.2 | 318 | glibc 65.2 | **1.9x faster** |
| Take and free memory, 1,000 blocks in use, 16 threads, ns | 0.824 | 1.12 | 1,751 | tcmalloc 1.06 | **1.3x faster** |
| Memory held a second after 512 MB were freed, MB | 10.5 | 66.7 | 0.2 | musl 0.2 | 52.5x more |
| SQLite: insert, index, join, 60,000 rows, ms | 156 | 203 | 261 | glibc 203 | **1.3x faster** |
| Lua: 400,000 small tables, ms | 240 | 215 | 243 | glibc 215 | 1.1x slower |
| Heap under heavy use, 16 threads (mstress), ms | 374 | 625 | 6,246 | mimalloc 313 | 1.2x slower |
| Peak memory of that, MB | 307 | 474 | 253 | musl 253 | 1.2x more |
| Compare two texts of 1,000 bytes, ns | 21.3 | 13 | 352 | glibc 13 | 1.6x slower |
| Size of a static program that prints, KB | 69.6 | 694 | 33.9 | musl 33.9 | 2.1x larger |

Fastest of all in 198 of 1071 rows, level in 312, behind in 561. 186 of the rows are mathematics: 14, 59 and 113. Each row counts against the best of all others, a difference under 5% is level, and rows for memory, page faults and size count too.
<!-- end of numbers -->

blibc aims to win every row. Furthest behind today: comparing and copying short texts, `strftime`, `sin` of huge numbers and the newer functions of `float`, waking a thread through a condition, and the size of small programs. Short texts are next, because every program feels them. musl holds less memory after a free, and under load takes many times as long.

Debian's own `node`, `python3`, `perl` and `git` run on blibc's shared library without being rebuilt. In a first measurement most of their rows were level with glibc or ahead, and `node` started 1.2x slower.

[docs/table.md](docs/table.md) has every row, the machine, the versions, the noise, and the command that repeats them. [docs/table-maths.md](docs/table-maths.md) has the mathematics. relibc, Cosmopolitan, snmalloc and rpmalloc aren't measured yet.

## Build

```sh
build/build.sh
clang -c hello.c
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections out/lib/crt1.o hello.o out/lib/libc.a -o hello
```

It needs Blood 0.0.19, clang, lld and LLVM 18 or newer, Python 3 and binutils. A program that needs the compiler's own helpers, such as 128-bit division, also needs `$(clang -print-libgcc-file-name)` at the end. For `-static-pie`, use `rcrt1.o` in place of `crt1.o`. `DESIGN.md` explains how it works, `STATUS.md` what works.

There is also a shared library, `out/lib/libc.so.6`, which is its own loader. It is new, and it is **only for containers**. In one, Debian 13's own coreutils, bash, git, perl, python3 and node run on it unchanged: `STATUS.md` lists what was tried.

Never put it in place of a system's own C library. Try it in a container or a virtual machine.

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
