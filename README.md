<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="blibc" height="56">
</picture>

A C library that Linux programs can use in place of glibc, written in [Blood](https://blood-lang.org). busybox, Lua, SQLite, zstd and redis link with it unchanged.

**Do not rely on it yet:** faults that could crash a program were fixed on December 24, 2026, and the independent check of the fixes is still running. [Known faults](STATUS.md#known-faults). Never put it in place of a system's own C library.

## How much faster

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start a small program: blibc 97 µs, musl 105 µs, glibc 199 µs. Read a 17 digit number: blibc 14.5 ns, LLVM 62 ns, glibc 80 ns, musl 156 ns. Search with a regex: blibc 23 µs, glibc 38 µs, musl 376 µs. SQLite, 60,000 rows: glibc 127 ms, blibc 134 ms, musl 181 ms. Heap, 16 busy threads: mimalloc 279 ms, blibc 339 ms, tcmalloc 420 ms, jemalloc 464 ms, glibc 603 ms, musl 6.3 s. Lua, 400,000 tables: glibc 215 ms, blibc 225 ms, musl 273 ms." width="760">
</picture>

Fastest in 383 of 1,195 tests, tied in 389, behind in 423. Behind mostly in handling text on processors without AVX-512. The mathematics was measured before its last changes. [All numbers](docs/table.md)

## Build

```sh
build/build.sh        # needs Blood 0.0.22, clang, lld and LLVM 18 or newer, Python 3 and binutils
```

[Linking a program with it](docs/guide.md#build)

[In detail](docs/guide.md) · [How it works](DESIGN.md) · [What works](STATUS.md)

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
