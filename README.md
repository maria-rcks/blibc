# blibc

A C library that Linux programs can use in place of glibc.

Written in [Blood](https://blood-lang.org), an experiment in building a Linux system from the bottom up. Early work: do not rely on it.

Today it is a static library for x86-64. Programs compiled with glibc's headers link with it unchanged. Threads, name lookup and shared libraries are missing.

```sh
build/build.sh
clang -c hello.c
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections out/lib/crt1.o hello.o out/lib/libc.a -o hello
```

It needs Blood 0.0.19, and clang, lld and LLVM 18 or newer. `DESIGN.md` explains how it works, `STATUS.md` what works.

Never put it in place of a system's own C library. Try it in a container or a virtual machine.

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
