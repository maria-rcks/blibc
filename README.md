<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="blibc" height="56">
</picture>

A C library that Linux programs can use in place of glibc.

Written in [Blood](https://blood-lang.org), an experiment in building a Linux system from the bottom up. Early work: do not rely on it.

Today it is above all a static library for x86-64, for programs compiled with glibc's headers. busybox, Lua, SQLite, zstd and redis link with it unchanged. A program that needs a function blibc doesn't have stops at the link: it has 1,054 of the 1,746 public names of glibc 2.44's `libc.a`, and 688 of the 1,104 of its `libm.a`. Mathematics for complex numbers, `iconv`, and wide `printf` and `scanf` are missing. So is what C++ needs.

```sh
build/build.sh
clang -c hello.c
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections out/lib/crt1.o hello.o out/lib/libc.a -o hello
```

It needs Blood 0.0.19, clang, lld and LLVM 18 or newer, Python 3 and binutils. A program that needs the compiler's own helpers, such as 128-bit division, also needs `$(clang -print-libgcc-file-name)` at the end. For `-static-pie`, use `rcrt1.o` in place of `crt1.o`. `DESIGN.md` explains how it works, `STATUS.md` what works.

There is also a shared library, `out/lib/libc.so.6`, which is its own loader. It is new, its protections aren't tested yet, and it is **only for containers**. In one, Debian 13's own coreutils, bash, git, perl and python3 run on it unchanged: `STATUS.md` lists what was tried.

Never put it in place of a system's own C library. Try it in a container or a virtual machine.

## What starting a program costs

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="blibc static: 22 µs. musl static: 28. musl dynamic: 66. glibc static: 114. glibc dynamic: 207." width="760">
</picture>

The time a small C program needs on top of one that only exits: it takes memory, formats a line and prints it. Middle of six passes of 5,000 starts each, in random order, on an AMD EPYC virtual machine, with glibc 2.44 and musl 1.2.6. `bench/run.sh` repeats it. A program that only calls `write` starts faster with musl: 7 µs against 10.

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
