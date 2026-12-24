# blibc: design

A C library for Linux x86-64, written in Blood, for programs that were built for glibc. This file says how it is built and why. `STATUS.md` says what works today.

## The contract

- **glibc's ABI is the interface.** Programs are compiled with glibc's own headers, or were compiled long ago. Structure layouts, constants and symbol names come from the public headers and the x86-64 psABI. The checks compile a program once and link the same object with both libraries.
- **glibc's source is never read.** What the headers and standards leave open is settled by observing glibc. musl may be read. The mathematics is translated from it, and the row of nine-digit words that prints floating-point numbers is its idea. `THIRD-PARTY.md` names every source.
- **Where glibc is wrong, the standard wins.** Known cases are in `STATUS.md`.

## How Blood becomes a C library

Blood 0.0.22 has no mode for code without its runtime, so the build makes one. `build/build.sh` takes about 35 seconds, and with `QUICK=1`, for tests in between, about 20:

1. `build/roots.py` writes a `main` that calls every `@export`, so that all of them are compiled.
2. `blood build --emit ir` writes LLVM IR.
3. `build/bare.py` leaves out the file with Blood's runtime, and turns each `@export("blc_x")` into a bare C function. Blood's own wrapper saves an arena and a stack of trap frames. It also publishes `x`, and the other names in `symbols.txt`.
4. `llvm-link` adds `prim/`, everything that isn't public becomes private, and what nobody uses falls away.
5. The build stops if a symbol is missing. So code that needs Blood's runtime by accident doesn't link. It also stops if a primitive has other types than Blood calls it with, or if AVX appears in a function meant for every processor.

What the compiler can't do, and what stands in for it:

| Missing in Blood 0.0.22 | Here |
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
| The first instructions of `strlen`, `memcpy` and nine others, which decide what a call costs | `crt/text.s`, three forms of each |

`Vec`, `Map`, a growing `str` and text with `$name` need Blood's heap, so the library doesn't use them. `Option`, tuples, `match` and generics work.

Blood's checks stay on, except where C needs wrapping arithmetic. A failed check ends the program with SIGABRT.

## Start-up

`_start` calls `__libc_start_main`, as in glibc, so glibc's own `crt1.o` works too. The start does as little as it can:

- the first thread's block is part of the program. The heap isn't: the kernel chooses its place at the first `malloc`;
- a program that calls none of the text functions by name doesn't ask the processor what it can do before a few hundred bytes of work or a logarithm repay it, because the question takes microseconds under a hypervisor;
- `%fs` is set with one instruction where the kernel allows it, not with a system call;
- standard streams, time zone and the kernel's clock are looked up at first use.

The small C program of `print` in `bench/build.sh` makes 6 system calls in its life: `execve`, one that makes constants read-only, one for the heap, a question whether standard output is a terminal, `write` and `exit_group`.

## Choosing code by processor

Each hot function has a form for any x86-64 and one for AVX2, and most string functions one for AVX-512. Mathematics chooses with one branch on a word that is filled in once.

The eleven functions for texts and memory that programs call most have three whole forms, in machine code (`crt/text.s`), and their public names are IFUNCs: the program's start or the loader binds each name to one form, once. The branch this library used before costs one or two of the five to eight cycles that such a call takes. Binding costs a program that uses them a few microseconds at its start, and others nothing. The table is read-only afterwards. The library's own calls go to the forms in `src/string.blood`, which still ask each time: they run before anything is bound, and the smallest programs never ask the processor at all. `check/strings.sh` compares every form with the system's functions.

Why assembly in a library written in Blood: LLVM's code for the first look has an instruction or two more than it needs ([docs/first-look.md](docs/first-look.md)), and most calls take only that look. A build with `TEXT=blood` leaves `crt/text.s` out and takes the same functions, in the same three forms, from `src/bound.blood`. Nothing else changes, and the same checks pass. The text rows of commit e343a5a both ways, in turns on one machine, against the best of glibc, musl and LLVM:

| 241 rows each | with assembly: won, level, lost | without: won, level, lost | time with, as a part of time without |
|---|--:|--:|--:|
| AVX-512 | 107, 73, 61 | 85, 65, 91 | 0.97 |
| AVX2 | 74, 70, 97 | 46, 43, 152 | 0.92 |
| neither | 88, 58, 95 | 60, 48, 133 | 0.90 |

The last column is the middle over all rows. `strcpy` and `strcmp` gain the most, 0.69 to 0.90 in all three forms. The same measurement of the same functions at commit 29491a9 gave 0.94, 1.01 and 0.82, so a few percent in one row of this table mean nothing. In particular, whether the AVX2 forms gain as a whole is not settled.

Programs that bring IFUNCs of their own are served.

## Memory

- Each thread has a short stack of free blocks for each size, up to 63 of them, and most calls touch nothing else. It starts small, grows while it is used, and gives its older half back to the slabs when it is full. A block freed by another thread stays with that thread for its next `malloc`.
- Behind the stacks: slabs of 64 KiB, each for one of 36 block sizes, each owned by one thread. The owner needs no lock. Another thread that frees a block pushes it on the slab's second list with one atomic step.
- A slab's own words start at one of 16 places, so that slabs don't compete for the same few cache lines.
- Slabs, and blocks from 16 KiB to 1 MiB in 24 sizes, are cut from regions of 1 to 64 MiB that all threads share, in steps of 64 KiB. Taking a run of steps needs a lock and a look at a few words of bits. A thread keeps up to 8 MiB of such blocks for itself.
- Blocks over 1 MiB get their own mapping, and grow by moving pages instead of copying bytes. Up to 64 MiB of freed ones are kept.
- The heap is at a new address in each run.
- What is free in a region goes back to the kernel after a second of rest. A later `malloc` or `free` that needs the regions does it, or a call that waits. Such a call waits for half a second first if much is free, gives it back, and goes on waiting. `malloc_trim` gives everything back at once.
- A thread that ends leaves its slabs to the next one that needs them.
- No size is stored beside a block. Its slab is its address with the low 16 bits cleared, so an overflow can't reach a size. Only an address that was handed out from the middle of a block, for its alignment, has a mark in front of it: without one, `free` takes no such address.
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
- **A stream isn't lost with its thread.** Each thread has a list of the streams that the library holds for it. When it is cancelled, or a function of the program ends it in the middle of a call, they are released, and a buffer that was lent from its stack is taken back.
- **The order of locks:** the list of streams, then a stream; the loader, then the list of threads; the heap is always last. Whoever waits for the list of threads answers signal 33, because the thread that has the list may be in `setuid` and wait for all others.
- **Cancellation has no gap.** A blocking system call and the check before it form one stretch of assembly. The signal that cancels moves a thread out of that stretch, so a call is either not made or its result counts.
- A condition counts its signals. A waiter reads the count while it holds the mutex, and sleeps only if the count hasn't moved, so no signal is lost in between.
- Robust and priority-inheriting mutexes use the kernel's own protocols.
- `setuid` and its relatives change every thread, and a thread that can't follow ends the program.
- `fork` takes the library's locks first, so that the child never inherits one that nobody holds.

## Regular expressions

A pattern becomes a small program. Its threads all run at once, and a table says for each set of threads and each next byte which set follows. The table is built as texts ask for it, up to 256 KiB, and finds whether there is a match, and mostly where. If two threads use one pattern at the same time, or the table is full, the same pass runs without it, in time that grows with text times pattern. Another pass finds the groups, and remembers where it failed, so it can't run away either. What it still has to try lies on the heap, not on the thread's stack. Only back-references are searched by trying, with a limit.

## The shared library and the loader

Steps 1 to 4 below are built: `src/loader.blood` and `src/dl.blood`. The rest is the plan. What it says about glibc was learned from its manual (`ld.so(8)`, `dlopen(3)`), the ELF gABI, the x86-64 psABI, U. Drepper's "ELF Handling For Thread-Local Storage", the symbol tables of Debian 13, and from watching glibc 2.41 run. Its source stays closed. musl's loader may be read, with credit.

### What Debian's programs ask for

Counted from the symbol tables of the programs and libraries of 4,162 packages of Debian 13 that use glibc and don't belong to it: the most installed ones, and the usual servers. `check/names.list` has the names, and `check/names.sh` compares them with the library:

- **They import 1,787 names of glibc, and with their versions 1,796.** blibc has 1,783 of these. Of the 13 others, nine are in `libmvec`, a file of its own that blibc doesn't replace. The other four are `getdate_r`, `rcmd`, `strfmon_l` and `__x86_get_cpuid_feature_leaf`, each for one or two packages: `check/known/names` says which. What glibc has beyond that, such as Sun's RPC and most of its old names, nobody of them asks for.
- **None of them uses a private name.** What is marked `GLIBC_PRIVATE` is imported by glibc's own files only: `libm`, `libresolv`, `libnss_*`, `libnsl`, the modules of `iconv`, `getent` and the like. They all come with glibc and are replaced with it, so its inner structures (`_rtld_global` and its relatives) need no imitation.
- **They look at versions.** A program names the file and the version of what it wants, up to `GLIBC_2.41`, the newest of Debian 13.
- **They ask for eight files:** `libc.so.6`, `libm.so.6`, `libpthread.so.0`, `libdl.so.2`, `librt.so.1`, `libutil.so.1`, `libresolv.so.2` and `libanl.so.1`, and for `/lib64/ld-linux-x86-64.so.2`.

### One file

The loader, `libc`, `libm` and the small libraries are one file, `libc.so.6`. The other eight names are links to it. When the loader starts, the C library is already there: a program that needs nothing else is ready after its own relocations, without a search, a second file or a second set of tables. glibc opens a cache and a library and makes 12 memory calls for `/bin/true`. It also means that loader and library can't be of different versions, and that no private interface between them exists. The price is that a program without mathematics maps it too, untouched.

- **Versions.** Every name gets the version it has in glibc, from a list made from the symbol tables of Debian's `libc6`. Where a name has an old version as well, both lead to the same function, if that does what the old one did. The old forms of `timer_*`, `pthread_cond_*` and the calls for sets of processors took other arguments or another structure. A program that needs one of those is refused, with the name.
- **A name the library lacks** stops a program before `main`, as with glibc. So does a version it doesn't know.
- **Its own names are bound inside.** A program's `malloc` replaces ours for everybody, through `Raw.pub_malloc`, and nothing else of the library can be taken over by accident.

### Memory of a thread

The psABI puts a program's thread-local variables below `%fs`, and the first libraries' below those. The loader knows how much that is only when all of them are found, but it needs `%fs` before, for the canary and `errno`. So the first thread's block lies at the top of a reserved range that costs nothing until it is touched, and the variables grow down into it. Nothing moves.

Libraries that come later through `dlopen` get their variables through `__tls_get_addr`, allocated for each thread at first use. Those that insist on a fixed place (`DF_STATIC_TLS`) get it from what is left in a reserve, as in glibc.

### Safety

Every protection below exists in glibc's loader, or goes further than it. `check/defend.sh` checks each one twice: on the library, where it must hold, and on a second one, built from the same sources with the protections cut out (`check/defend/cut.py`), where it must fail.

| Protection | Rule |
|---|---|
| Read-only relocations | `PT_GNU_RELRO` of every file becomes read-only after its relocations, the loader's own first |
| Immediate binding | the first version always binds at once, also where a file doesn't ask for it. A function that nobody has stops a file that asks for immediate binding (`DF_BIND_NOW`, `DF_1_NOW`) at the start, and any other when it is called, as with glibc |
| Writable or executable | segments get their own rights and no more. A library that wants an executable stack is refused, and so is one with relocations in its code |
| Random addresses | every library goes where the kernel puts it |
| Programs with borrowed rights (`AT_SECURE`) | `LD_LIBRARY_PATH`, `LD_AUDIT`, `LD_DEBUG` and the others are ignored and removed, with the list glibc removes. `LD_PRELOAD` counts only for names without a slash, found in the system's folders, whose file is set-user-ID itself. `$ORIGIN` counts only when it leads to one of the system's folders |
| Damaged files | every offset, size and count in a file and in `/etc/ld.so.cache` is checked before it is used, all tables at one place, `check_tables` in `src/loader.blood`, whichever way a library is found: tables must lie in a segment that can be read, what is written in one that can be written, and what is called at the start and the end in code. Relocations may not write over headers, names and hashes that were checked before. 40,000 damaged libraries, every byte of three small ones changed to every other value, and 200 damaged caches don't crash the loader. A damaged address that still leads into the library's own code can't be told from a good one, here or in glibc |
| Canary and mixed pointers | set from the kernel's random bytes before the first library is touched. Functions to run at the end are stored mixed |
| The table in memory | nine kinds of places in each file's dynamic section become addresses there, as glibc's loader does it. systemd reads its own table and counts on it |
| Questions to the kernel | what glibc asks at a program's start is asked then, and afterwards no system call is made that glibc doesn't make: servers such as chrony allow themselves a list of them (`check/kernel.sh`, which also calls 302 functions one after another; the few differences left are in `check/known/kernel`). A static program that can start threads asks its two questions for them at the start too. When a program sets up such a filter through this library, a call that waits is that call alone from then on, without the look at free memory |
| One address for a function | in a program at a fixed place its own entry stands for a function everywhere, also for `dlsym` and other libraries |
| Order | constructors run after those of the libraries they need, destructors the other way round, each once, also when two threads call `dlopen` |

### In what order

1. The library as a shared file, with versions, that relocates itself. The loader maps one program that needs only `libc.so.6`, and starts it: `true`, `echo`, `cat`.
2. Libraries: the search path, `/etc/ld.so.cache`, `RPATH`, `RUNPATH`, `$ORIGIN`, preloading, symbol lookup by GNU's hash and versions, copies, constructors, RELRO, the rules for set-uid programs. Then coreutils and bash, with the names they lack.
3. `dlopen`, `dlsym`, `dlclose`, `dladdr`, `dl_iterate_phdr`, `_dl_find_object`, variables of libraries that come later: python3 with its modules, perl.
4. What `libstdc++` and `libgcc_s` need, exceptions through several libraries: node. git beside it, with `iconv` and `gettext`.
5. Lazy binding, for programs that ask for it, with every register saved that can carry an argument. `ld.so --list`, `LD_DEBUG`, `dlinfo`, `dlmopen`, what debuggers read.

Each step ends with Debian's own programs, unchanged, in a throwaway container where only glibc's files were replaced, and their own test suites where they have one.
