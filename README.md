<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="blibc" height="56">
</picture>

A C library that Linux programs can use in place of glibc.

Written in [Blood](https://blood-lang.org), an experiment in building a Linux system from the bottom up. Early work: do not rely on it.

Today it is a static library for x86-64. Programs compiled with glibc's headers link with it unchanged. It has threads, streams, regular expressions, name lookup and most of what small programs need. The shared library, most of mathematics and `iconv` are missing.

```sh
build/build.sh
clang -c hello.c
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections out/lib/crt1.o hello.o out/lib/libc.a -o hello
```

It needs Blood 0.0.19, and clang, lld and LLVM 18 or newer. `DESIGN.md` explains how it works, `STATUS.md` what works.

Never put it in place of a system's own C library. Try it in a container or a virtual machine.

## What starting a program costs

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="blibc static: 10 µs. musl static: 12. musl dynamic: 80. glibc static: 122. glibc dynamic: 202." width="760">
</picture>

The time a small C program needs on top of one that only exits, middle of 3,000 starts. It makes 4 system calls on blibc, 11 on musl and 18 on glibc, each static. [How it was measured](STATUS.md#start-up).

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
