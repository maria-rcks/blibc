# blibc in detail

A C library that Linux programs can use in place of glibc.

Written in [Blood](https://blood-lang.org), an experiment in building a Linux system from the bottom up. It is young: [what was checked, and what wasn't](../STATUS.md#checked-by-somebody-else).

Today it is above all a static library for x86-64, for programs compiled with glibc's headers. busybox, Lua, SQLite, zstd and redis link with it unchanged. A program that needs a function blibc doesn't have stops at the link: it has 1,435 of the 1,777 public names of glibc 2.44's `libc.a`, and 983 of the 1,104 of its `libm.a`. Wide `scanf` and the tables of `iconv` are missing. Users and groups are read from `/etc/passwd` and `/etc/group` alone, and netgroups from `/etc/netgroup`, never from LDAP or SSSD: don't use blibc where those decide who gets in. [STATUS.md](../STATUS.md) lists every function that is there and doesn't do its work. So is what C++ needs in a static program.

## How much faster

Fastest in 385 of 1,195 tests, tied in 447, behind in 363. Behind mostly in mathematics, which was measured before its last changes, and in handling text on processors without AVX-512.

In the mathematics of `float` and `double` alone it is fastest in 14 of 154, tied in 76 and behind in 64. Those of `long double` are mostly slower than glibc's, and more exact.

[All tests](table.md), and [the mathematics](table-maths.md)

## Build

```sh
build/build.sh
clang -c hello.c
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections out/lib/crt1.o hello.o out/lib/libc.a -o hello
```

It needs Blood 0.0.22, clang, lld and LLVM 18 or newer, Python 3 and binutils. A program that needs the compiler's own helpers, such as 128-bit division, also needs `$(clang -print-libgcc-file-name)` at the end. For `-static-pie`, use `rcrt1.o` in place of `crt1.o`. `DESIGN.md` explains how it works, `STATUS.md` what works.

There is also a shared library, `out/lib/libc.so.6`, which is its own loader. It is young: try it in a container or a virtual machine first. In a container, Debian 13's own coreutils, bash, git, perl, python3, node, PostgreSQL, gcc and ffmpeg run on it unchanged, and so does [T3 Code](https://github.com/pingdotgg/t3code) with its server, its terminals and its agents' programs: `STATUS.md` lists what was tried.

A Debian started by systemd has run on it in the checks, with logins. That is no reason yet to put it in place of the C library of a system you need.
