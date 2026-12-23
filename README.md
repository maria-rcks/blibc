<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="blibc" height="56">
</picture>

A C library that Linux programs can use in place of glibc.

Written in [Blood](https://blood-lang.org), an experiment in building a Linux system from the bottom up. Early work: do not rely on it.

Today it is above all a static library for x86-64, for programs compiled with glibc's headers. busybox, Lua, SQLite, zstd and redis link with it unchanged. A program that needs a function blibc doesn't have stops at the link: it has 1,435 of the 1,777 public names of glibc 2.44's `libc.a`, and 983 of the 1,104 of its `libm.a`. Wide `scanf` and the tables of `iconv` are missing. Users and groups are read from `/etc/passwd` and `/etc/group` alone, and netgroups from `/etc/netgroup`, never from LDAP or SSSD: don't use blibc where those decide who gets in. [STATUS.md](STATUS.md) lists every function that is there and doesn't do its work. So is what C++ needs in a static program.

## How much faster

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start a small program: blibc 174 µs, musl 183 µs, glibc 341 µs. Read a 17 digit number: blibc 22 ns, LLVM 49 ns, glibc 75 ns, musl 204 ns. Search with a regex: blibc 34 µs, glibc 65 µs, musl 311 µs. SQLite, 60,000 rows: glibc 131 ms, blibc 131 ms, musl 187 ms. Heap, 16 busy threads: mimalloc 292 ms, blibc 340 ms, tcmalloc 383 ms, glibc 573 ms, jemalloc 596 ms, musl 5.5 s. Lua, 400,000 tables: glibc 201 ms, blibc 202 ms, musl 225 ms." width="760">
</picture>

Fastest in 252 of 1,194 tests, tied in 399, behind in 543. Behind mostly in handling text on processors without AVX-512, which is next.

In the mathematics of `float` and `double` alone it is fastest in 14 of 154, tied in 76 and behind in 64. Those of `long double` are mostly slower than glibc's, and more exact.

[All tests](docs/table.md), and [the mathematics](docs/table-maths.md)

## Build

```sh
build/build.sh
clang -c hello.c
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections out/lib/crt1.o hello.o out/lib/libc.a -o hello
```

It needs Blood 0.0.20, clang, lld and LLVM 18 or newer, Python 3 and binutils. A program that needs the compiler's own helpers, such as 128-bit division, also needs `$(clang -print-libgcc-file-name)` at the end. For `-static-pie`, use `rcrt1.o` in place of `crt1.o`. `DESIGN.md` explains how it works, `STATUS.md` what works.

There is also a shared library, `out/lib/libc.so.6`, which is its own loader. It is new, and it is **only for containers**. In one, Debian 13's own coreutils, bash, git, perl, python3, node, PostgreSQL, gcc and ffmpeg run on it unchanged, and so does [T3 Code](https://github.com/pingdotgg/t3code) with its server, its terminals and its agents' programs: `STATUS.md` lists what was tried.

Never put it in place of a system's own C library. Try it in a container or a virtual machine.

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
