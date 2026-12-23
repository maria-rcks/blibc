# blibc: design

A C library for Linux x86-64, written in Blood, for programs that were built for glibc. This file says how it is built and why. `STATUS.md` says what works today.

## The contract

- **glibc's ABI is the interface.** Programs are compiled with glibc's own headers, or were compiled long ago. Structure layouts, constants and symbol names come from the public headers and the x86-64 psABI. The checks compile a program once and link the same object with both libraries.
- **glibc's source is never read.** What the headers and standards leave open is settled by observing glibc. musl may be read; so far one idea comes from it, the row of nine-digit words that prints floating-point numbers, and no code.
- **Where glibc is wrong, the standard wins.** Known cases are in `STATUS.md`.

## How Blood becomes a C library

Blood 0.0.19 has no mode for code without its runtime, so the build makes one. `build/build.sh` takes about two seconds:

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
| `long double` | its 80 bits as two integers; one function in `prim/varargs.ll` loads a result |
| Vectors passed to an extern function | a struct of bytes, which the optimizer turns back into a register |
| Code for one kind of processor | functions named `*_v3` get AVX2 from `bare.py` |
| Jumps out of a call, new threads, signal return | `crt/arch.s`, 146 lines of assembly |

`Vec`, `Map`, a growing `str` and text with `$name` need Blood's heap, so the library doesn't use them. `Option`, tuples, `match` and generics work.

Blood's checks stay on, except where C needs wrapping arithmetic. A failed check ends the program with SIGABRT.

## Start-up

`_start` calls `__libc_start_main`, as in glibc, so glibc's own `crt1.o` works too. The start does as little as it can:

- the first thread's block and the first 448 KiB of the heap are part of the program, and cost nothing until touched;
- `%fs` is set with one instruction where the kernel allows it, not with a system call;
- standard streams, time zone and the kernel's clock are looked up at first use.

The small C program of `check/start.sh` makes 4 system calls in its life: `execve`, a question whether standard output is a terminal, `write` and `exit_group`.

## Choosing code by processor

Each hot function has a form for any x86-64 and one for AVX2. It chooses with one branch on a word that start-up fills in. glibc uses IFUNC, where the loader patches a table at each start. A branch the processor predicts costs less than that table, and needs no relocation. Programs that bring IFUNCs of their own are served.

## Memory

- Slabs of 64 KiB, each for one of 36 block sizes, each owned by one thread. The owner needs no lock. Another thread that frees a block pushes it on the slab's second list with one atomic step.
- Blocks over 16 KiB get their own mapping, and grow by moving pages instead of copying bytes.
- An empty slab goes to a pool, and above 64 of them back to the kernel. So do freed mappings beyond 64 MiB.
- Nothing is stored beside a block. Its slab is its address with the low 16 bits cleared, so an overflow can't reach a size.
- Links between free blocks are mixed with a random word and their own address. A link that leads out of its slab, a double free, a pointer into a block or one from elsewhere stops the program.

## Numbers

Printing and reading floating point is exact for every precision and for `long double`: the number becomes a row of nine-digit words, and doubling or halving such a row loses nothing. There is no fast path yet.

## Security

The canary (with a zero byte) and the word that mixes saved jump addresses come from the kernel's random bytes, new at each start. Functions registered with `atexit` are mixed with another. Every `__*_chk` function checks. A setuid program gets `/dev/null` for a missing standard descriptor, nothing from `secure_getenv`, and no time zone from a path. `%n` still works in a format that can be written to, which glibc refuses under `_FORTIFY_SOURCE=2`: to do.

## Threads and the dynamic loader

Not built. What is decided:

- The thread block starts with glibc's public part (self pointer, canary at `%fs:0x28`, pointer guard at `%fs:0x30`), and thread-local variables lie below it as the psABI's variant II says.
- Every lock in the library already works between threads, and is skipped while there is only one.
- For the shared library, `symbols.txt` gains a version for each name, and the linker gets a version script made from it. The loader will be part of the same file, as in musl, reached under glibc's path only inside a container.
