# blibc: design

A C library for Linux x86-64, written in Blood, for programs that were built for glibc. This file says how it is built and why. `STATUS.md` says what works today.

## The contract

- **glibc's ABI is the interface.** Programs are compiled with glibc's own headers, or were compiled long ago. Structure layouts, constants and symbol names come from the public headers and the x86-64 psABI. The checks compile a program once and link the same object with both libraries.
- **glibc's source is never read.** What the headers and standards leave open is settled by observing glibc. musl may be read. The mathematics is translated from it, and the row of nine-digit words that prints floating-point numbers is its idea. `THIRD-PARTY.md` names every source.
- **Where glibc is wrong, the standard wins.** Known cases are in `STATUS.md`.

## How Blood becomes a C library

Blood 0.0.19 has no mode for code without its runtime, so the build makes one. `build/build.sh` takes about ten seconds:

1. `build/roots.py` writes a `main` that calls every `@export`, so that all of them are compiled.
2. `blood build --emit ir` writes LLVM IR.
3. `build/bare.py` leaves out the file with Blood's runtime, and turns each `@export("blc_x")` into a bare C function. Blood's own wrapper saves an arena and a stack of trap frames. It also publishes `x`, and the other names in `symbols.txt`.
4. `llvm-link` adds `prim/`, everything that isn't public becomes private, and what nobody uses falls away.
5. The build stops if a symbol is missing. So code that needs Blood's runtime by accident doesn't link. It also stops if a primitive has other types than Blood calls it with, or if AVX appears in a function meant for every processor.

What the compiler can't do, and what stands in for it:

| Missing in Blood 0.0.19 | Here |
|---|---|
| Code without the runtime | the steps above |
| Raw memory, atomics on an address, system calls, `%fs` | one service, `Raw`: functions of LLVM IR in `prim/x86_64.ll` that always inline, so each costs its instruction |
| Variables that outlive a call | one zeroed block, laid out by `src/state.blood`, and the public variables in `prim/state.ll` |
| Functions with `...` | `prim/varargs.ll` takes the arguments and passes a `va_list`, which Blood reads by its ABI layout |
| `long double` | its 80 bits as two integers, `Wide`. The operations are in `prim/longdouble.ll`, and what remains of each is one x87 instruction. `bare.py` gives functions named `wide_*` their C side |
| One function in two forms | what asks `fused()` is built twice by `build/twice.py`: with fused multiply-add and AVX2, and for any x86-64. The processor is looked at once, at the entry |
| Vectors passed to an extern function | a struct of bytes, which the optimizer turns back into a register |
| Code for one kind of processor | functions named `*_v3` get AVX2 from `bare.py`, `*_v4` AVX-512 |
| Jumps out of a call, new threads, signal return, the first instructions of a program | `crt/`, 281 lines of assembly |

`Vec`, `Map`, a growing `str` and text with `$name` need Blood's heap, so the library doesn't use them. `Option`, tuples, `match` and generics work.

Blood's checks stay on, except where C needs wrapping arithmetic. A failed check ends the program with SIGABRT.

## Start-up

`_start` calls `__libc_start_main`, as in glibc, so glibc's own `crt1.o` works too. The start does as little as it can:

- the first thread's block is part of the program. The heap isn't: the kernel chooses its place at the first `malloc`;
- nobody asks the processor what it can do before a few hundred bytes of work or a logarithm repay it, because the question takes microseconds under a hypervisor;
- `%fs` is set with one instruction where the kernel allows it, not with a system call;
- standard streams, time zone and the kernel's clock are looked up at first use.

The small C program of `print` in `bench/build.sh` makes 6 system calls in its life: `execve`, one that makes constants read-only, one for the heap, a question whether standard output is a terminal, `write` and `exit_group`.

## Choosing code by processor

Each hot function has a form for any x86-64 and one for AVX2, and most string functions one for AVX-512. It chooses with one branch on a word that is filled in once. glibc uses IFUNC, where the loader patches a table at each start. A branch the processor predicts costs less than that table, and needs no relocation. Programs that bring IFUNCs of their own are served.

## Memory

- Each thread has a short stack of free blocks for each size, up to 63 of them, and most calls touch nothing else. It starts small, grows while it is used, and gives its older half back to the slabs when it is full. A block freed by another thread stays with that thread for its next `malloc`.
- Behind the stacks: slabs of 64 KiB, each for one of 36 block sizes, each owned by one thread. The owner needs no lock. Another thread that frees a block pushes it on the slab's second list with one atomic step.
- A slab's own words start at one of 16 places, so that slabs don't compete for the same few cache lines.
- Slabs, and blocks from 16 KiB to 1 MiB in 24 sizes, are cut from regions of 1 to 64 MiB that all threads share, in steps of 64 KiB. Taking a run of steps needs a lock and a look at a few words of bits. A thread keeps up to 8 MiB of such blocks for itself.
- Blocks over 1 MiB get their own mapping, and grow by moving pages instead of copying bytes. Up to 64 MiB of freed ones are kept.
- The heap is at a new address in each run.
- What is free in a region goes back to the kernel after a second of rest. A later `malloc` or `free` that needs the regions does it, or a call that waits. Such a call waits for half a second first if much is free, gives it back, and goes on waiting. `malloc_trim` gives everything back at once.
- A thread that ends leaves its slabs to the next one that needs them.
- Nothing is stored beside a block. Its slab is its address with the low 16 bits cleared, so an overflow can't reach a size.
- Links between free blocks are mixed with a random word and their own address. A link that leads out of its slab, a double free, a pointer into a block or one from elsewhere stops the program.

## Numbers

Printing and reading floating point is exact for every precision and for `long double`: the number becomes a row of nine-digit words, and doubling or halving such a row loses nothing. Most numbers don't need that: up to 19 digits are read, and up to 17 printed, with one multiplication by the first 128 bits of a power of ten, and only what those bits can't decide goes the exact way.

## Mathematics

- **Two cores, in two parts.** `exp` and `log` exist as pairs of doubles with about 65 bits. Powers, hyperbolic functions and their inverses, `exp10`, `expm1`, `log1p`, `erfc` and the gamma functions are put together from them, so the only error that counts is the last rounding.
- **A float is a rounded double.** Except for the busiest, a function of a float calls the double's function and rounds.
- **Marks and modes.** Errors are computed and not written down as constants, so they follow the rounding mode and raise the flags of `<fenv.h>`. LLVM moves multiplications in front of the test that guards them, and that raises flags too: `Raw.hide` stops it where it matters.
- **Bessel functions** are msun's, as they are. Near their zeros they are off by many units, as in every library here.

## Security

The canary (with a zero byte) and the word that mixes saved jump addresses come from the kernel's random bytes, new at each start. Functions registered with `atexit` are mixed with another. Every `__*_chk` function checks. A setuid program gets `/dev/null` for a missing standard descriptor, nothing from `secure_getenv`, and no time zone from a path. Variables that load code or choose files, such as `LD_PRELOAD`, are gone from its environment, so that they don't reach what it starts.

Constants with addresses in them are read-only after the start, if the linker marks them (`-z relro`). Functions of the library that hold a buffer check the canary before they return, as with `-fstack-protector-strong`. The few that run before the canary exists don't. `%n` still works in a format that can be written to, which glibc refuses under `_FORTIFY_SOURCE=2`: to do.

## Threads

- A thread is one mapping: a guard, its stack, the program's thread-local variables, its block. The block comes on top of the stack size the program asked for. If the program brings its own stack, the block and the variables get a mapping of their own. A `pthread_t` is the block's address, and `%fs` points there. The block starts with glibc's public part: self pointer, canary at `%fs:0x28`, pointer guard at `%fs:0x30`.
- The library's own locks are skipped while there is only one thread.
- **Cancellation has no gap.** A blocking system call and the check before it form one stretch of assembly. The signal that cancels moves a thread out of that stretch, so a call is either not made or its result counts.
- A condition counts its signals. A waiter reads the count while it holds the mutex, and sleeps only if the count hasn't moved, so no signal is lost in between.
- Robust and priority-inheriting mutexes use the kernel's own protocols.
- `setuid` and its relatives change every thread, and a thread that can't follow ends the program.
- `fork` takes the library's locks first, so that the child never inherits one that nobody holds.

## Regular expressions

A pattern becomes a small program. Its threads all run at once, and a table says for each set of threads and each next byte which set follows. The table is built as texts ask for it, up to 256 KiB, and finds whether there is a match, and mostly where. If two threads use one pattern at the same time, or the table is full, the same pass runs without it, in time that grows with text times pattern. Another pass finds the groups, and remembers where it failed, so it can't run away either. Only back-references are searched by trying, with a limit.

## The shared library

Not built. `symbols.txt` will gain a version for each name, and the linker a version script made from it. The loader will be part of the same file, reached under glibc's path only inside a container.
