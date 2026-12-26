<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="blibc" height="56">
</picture>

A C library that Linux programs can use in place of glibc, written in [Blood](https://blood-lang.org). busybox, Lua, SQLite, zstd and redis link with it unchanged.

**Young, and checked:** on December 24, 2026, commit e343a5a passed an independent check that attacked it below real logins, on a Debian started by systemd. Processors without AVX-512 were only emulated, and no program has run on it for days. [What was checked, and what is known to differ](STATUS.md#checked-by-somebody-else). Try it in a container or a virtual machine first.

## How much faster

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start a small program: blibc 63 µs, glibc 119 µs, glibc dyn 198 µs. Read a 17 digit number: blibc 11.7 ns, glibc 43 ns. Search with a regex: blibc 17.3 µs, glibc 30 µs. Heap, 16 threads: blibc 11.0 ns, glibc 25 ns. Contended mutex: glibc 27 ns, blibc 30 ns. Heap RSS, 16 threads: glibc 3.8 MB, blibc 11.1 MB. Copy 4 KB (AVX-512): glibc 18.6 ns, blibc 20 ns. Compare 64 B (AVX2): glibc 1.2 ns, blibc 1.7 ns." width="760">
</picture>

The [current build](docs/table-248aaac.md) (`248aaac`) beat system glibc `2.39-0ubuntu8.8` in 292 of 822 core libc tests, tied in 242 and fell behind in 288 (±5% tie band, less is better). Ahead on startup, binary size, number formatting/parsing, regex, and multi-threaded heap throughput. Behind on AVX2 and plain strings, some AVX-512 `memcpy` and small-string cases, contended mutexes under many threads, multi-threaded heap peak RSS, and `strtod/halfway`. Measured with `bench/build.sh`, `bench/run.sh`, and `bench/hide` (2 passes × 5 rounds, single-core pinned via `taskset` where applicable) on an 8-vCPU AMD EPYC running Linux 7.0.0-44-generic.

Previous full multi-opponent run (`e343a5a` on a 16-core AMD EPYC 9555P against glibc 2.44, musl, LLVM libc, mimalloc, jemalloc, and tcmalloc, plus `59f5fac` for mathematics): fastest in 385 of 1,195 tests, tied in 447, behind in 363. [All numbers](docs/table.md) · [Mathematics](docs/table-maths.md)

## Build

```sh
build/build.sh        # needs Blood 0.0.22, clang, lld and LLVM 18 or newer, Python 3 and binutils
```

[Linking a program with it](docs/guide.md#build)

[In detail](docs/guide.md) · [How it works](DESIGN.md) · [What works](STATUS.md)

## License

[MIT](LICENSE). [THIRD-PARTY.md](THIRD-PARTY.md) names what comes from others.
