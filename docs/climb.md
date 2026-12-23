# The climb

blibc against the best of glibc, musl, LLVM's libc, mimalloc, jemalloc and tcmalloc, one change at a time. A change stays only if its row wins by more than the noise, no other row loses by more, and every check passes. `docs/table.md` holds every row.

## The start

| | |
|---|---|
| Commit | ee80683, 2026-12-23 |
| Machine | virtual, AMD EPYC, 16 processors, Linux 6.8, always this size |
| Rows won | 184 of 878, against the best opponent in each row |
| Held-back inputs (`SET 2`) | 162 of 821 won |

Two runs of the same code, five rounds each. How far a row's ratio moved between them:

| Rows | Half of them under | Nine in ten under |
|---|---|---|
| strings | 7.7% | 33% |
| numbers | 16% | 50% |
| threads | 30% | 44% |
| heap | 2.4% | 17% |
| programs that allocate | 2.8% | 36% |
| real programs | 0.6% | 12% |
| sizes | 0 | 0 |

So a single run proves little for strings and numbers. A step there compares the old and the new library in turn, many times.

## Steps

Nanoseconds an operation, all threads together, old and new in turn, middle of 5.

1. **A short stack of free blocks for each thread and size, in front of the slabs.** Most of the time went into the slab's list: a chain of loads through the blocks, and one atomic step for each block another thread owns. With 1, 4 and 16 threads: 1,000 live blocks 15.9 → 10.5, 3.6 → 2.4, 1.2 → 0.8. Freed by others 20.1 → 16.5, 38 → 14, 20.2 → 6.3. One block 12.2 → 10.7, 3.6 → 2.7, 0.97 → 0.74. Growing 177 → 123, 34 → 26, 10.4 → 8.4. The held-back inputs gained too. Big blocks and real programs moved within the noise.
2. **Slabs and blocks up to 1 MiB come from shared regions, not from a mapping each.** `mstress` spent its time in `mmap`, `munmap` and 450,000 page faults. A region is up to 64 MiB with a bit for each 64 KiB. What was used before is handed out first, and goes back to the kernel after a second of rest. `mstress` with 4 and 16 threads: 94 → 70 ms, 643 → 353 ms (glibc 83 and 463, mimalloc 61 and 299). Big blocks with 16 threads: 3.1 → 1.5 ns.
   It costs memory: `mstress` with 16 threads 243 → 323 MB (glibc 475, mimalloc 378), big blocks with 16 threads 24 → 120 MB (jemalloc 67, mimalloc 129). That benchmark touches two pages of each block, and a block that comes back keeps the pages others touched before.
   - Not kept: a thread's own store of 2 or 4 MiB instead of 8. Memory fell to 78 and 99 MB, but big blocks with 16 threads went from 2 to 236 and 58 ns, all of it waiting for the regions' lock.
3. **Short copies, fills, compares and searches end in the function that was called.** A call of `memcpy` went through three functions and up to six size checks, and wide registers cost about 1 ns to clear afterwards. Now sizes to 64 (`memcpy`, `memset`) or 32 bytes (`memcmp`) are done before the choice by processor, and a search looks at the first 32 bytes at once if they are on one page. Processors without AVX2 get steps of 64 bytes. ns, old → new (glibc 2.44 with AVX-512):
   sizes as programs mix them: `memcpy` 3.3 → 2.5 (2.2), `memset` 3.3 → 2.5 (1.4), `strcmp` 3.0 → 1.9 (1.5). 8 bytes: `memcpy` 2.2 → 1.3 (1.5), `strcmp` 3.0 → 1.7 (1.5), `strcpy` 3.2 → 2.1 (1.3). 64 bytes: `strcmp` 5.0 → 2.7 (1.7), `memset` 2.1 → 1.3 (1.0). 4 KB: `strchr` 50 → 26 (25), `memchr` 23 → 17 (24).
   Still the same or slightly behind the old version: `strchr` of 64 to 256 bytes, `memcpy` of 256.
4. **Forms for AVX-512, and entries that end in a jump.** Two things cost more than the work: LLVM had pulled the plain forms into the entry functions, so each call saved registers for them, and an entry whose result is its first argument kept it across a call instead of jumping. Registers 16 to 31 need no clearing, and a mask does up to 64 bytes without a branch on the size. ns, old → new (glibc 2.44): mixed sizes `memcpy` 2.6 → 2.3 (2.2), `memset` 2.6 → 1.6 (1.4), `strlen` 1.3 → 1.1 (1.1), `strcmp` 2.0 → 1.6 to 1.9 (1.5). 100 bytes: `memcpy` 2.5 → 1.7 (1.3), `memcmp` 2.3 → 1.7 (1.7), `strchr` 2.9 → 1.7 (2.3). 256 bytes: `strcpy` 7.3 → 3.7 (3.6), `strlen` 3.3 → 2.3 (3.1). `strcpy` of 8 bytes (2.4 against 1.6) and `strcmp` of 256 (7 against 4) still lose.
   The instructions are machine code in `prim/`, because LLVM's IR can't ask for registers 16 to 31. Processors with AVX-512 but without VBMI2 use the AVX2 forms: they slow down for 64-byte registers.
5. **Reading and printing floating point by one multiplication.** Every number went through exact arithmetic on rows of nine digits. Now up to 19 digits are read, and up to 17 printed, by the first 128 bits of a power of ten (Lemire's method for reading), and the exact way decides only what those bits can't. ns, old → new (best opponent): `strtod` short 46 → 8 (16, LLVM), 17 digits 62 → 14 (41), with exponents 629 → 18 (40). `snprintf` `%e` of large numbers 398 → 110 (349), `%.20f` of tiny ones 1490 → 55 (143). An exact tie still takes the long way: `strtod/halfway` 136 → 166 (60), a loss. The table of powers is 10 KB. 80 million numbers read and 16 million printed were the same as with glibc.
6. **`%s`, `%d`, `%u`, `%ld`, `%zu` without flags skip the reading of flags, and digits come out in pairs.** `snprintf` `%d` 51 → 18 (23), `%s:%d: %s` 116 → 47 (67), `fprintf` 91 → 49 (37, still a loss). Taken on a busier machine than step 5.
7. **Regular expressions: a table of sets of threads.** Each character went through every thread of the pattern. A set of threads and the next byte now lead to the next set through a table that is built as the text asks for it, up to 256 KiB kept with the pattern. The table also finds where a match starts and ends. Groups are still found by the second pass, and back-references by trying. ns, old → new (glibc): short texts 480 → 62 (59), 2270 → 310 (680), 125 → 18 (48), 126 → 44 (72); 20 KB 572,000 → 23,800 (44,000), 20,000 → 9,500 (13,600). busybox `sed` 45 → 11 ms (15), `grep -E` 10.5 → 5.3 ms (6.9). On 96,000 more patterns than the usual check, not one answer changed.
8. **Memory goes back when a program falls quiet.** Not a speed step. `a-second-after-freeing-all` is a new row: threads fill 64 MB each, free it, and sleep. KB held after a second, with 1 and 8 threads: blibc 1,436 and 10,480, glibc 7,860 and 66,736, musl 112 and 200, mimalloc 81,196 and 621,996, jemalloc 69,972 and 547,244, tcmalloc 72,480 and 543,420. `mstress` and the allocator rows moved within the noise.
9. **`qsort` merges without a branch on the outcome.** The order of random elements can't be guessed, and each wrong guess cost more than the comparison. Now both sides are read and a mask picks one. 100,000 integers 9.0 → 5.0 ms (glibc 7.8, LLVM 2.6, which doesn't keep the order of equal elements), 100 integers 2.5 → 1.8 µs (2.3, LLVM 1.5), sorted ones 550 → 230 ns. Strings didn't move. `localtime_r` looks at `TZ` only once, as in glibc: 79 → 30 ns (25).
10. **A thread that waits for a mutex looks at it less often, and sleeps at once if others sleep already.** Each look takes the word away from the owner. ns a turn with 2 and 4 threads and next to no work: 34 → 13 (glibc 23) and 51 → 27 (27); with 16 threads 45 → 27 (25). With work inside and outside the lock, 4 threads 176 → 67 (154), 16 threads 223 → 123 (145).
    Most of the last two is not ours. The variables of the test shared cache lines in one program and not in the other, by the linker's choice, and that alone cost up to 100 ns. The old numbers were measured that way. The test and the table's rows now keep them apart. Waiting shorter, or not at all, was slower in most cases.
11. **What a start touches lies on two pages.** The library's small variables, the busy half of its block and the first thread's block were on six pages, and a table of three addresses that were always 0 cost a page, a mapping and a system call to protect it. µs above an empty program, old → new (musl 1.2.6): a program that only writes 18.5 → 10.5 (10.5), one that takes memory, formats and prints 35.9 → 33.4 (43 to 48). The write needs 3 system calls now.
12. **Half as wide steps between block sizes above 1 KiB, and a slab's pages in one call.** sqlite's pages of 4,360 bytes took 5,120. A size that has filled one slab gets the next one's 16 pages with one `madvise` instead of 16 faults (they still count as faults). sqlite 15.7 → 14.8 MB (glibc 10.6), its time in the kernel 12.4 → 11.2 ms (10.0). In its own time sqlite is level with glibc on this machine. Everything else moved within the noise.
13. **Without AVX2: `rep movsb` for long copies, and a quick `strstr`.** The plain forms ignored the processor's fast string instructions, which glibc uses there, and `strstr` had no quick look at all. ns without AVX2, old → new (glibc): `strstr` in 64 KB 76,300 → 5,000 (10,400), `memcpy` of 4 KB 88 → 40 (43). The benchmark's plain rows now stand for a processor that has these instructions but not AVX2, for both libraries. With AVX-512, `memcmp` of 256 bytes 6.0 → 3.7 (3.6).
    - Not kept: other orders of steps in `strcmp` from 64 to 1,000 bytes, and short `strcpy` by branches in place of a mask. Neither moved more than the noise.
14. **The loader binds with less work per name.** Measured with `bench/shared.sh`, in instructions and page faults first, because they don't move with the host.
    - A filter of every library lies in one row, so a name goes past the libraries that don't have it without touching them. With more than 12 libraries, names already found are kept.
    - The hash of a name the library itself defines is taken from its own GNU table. It has all bits but the lowest, and the bucket tells that one. Other names are hashed and compared eight bytes at a time. node's start: 400 → 320 million instructions (glibc 358), 67.2 → 55.0 ms (glibc 62.0 and 61.5 in the same two runs).
    - Relocations that only add an address go through a loop of their own, a file without gaps is mapped by one call, small segments that are written get their pages at once, and the loader's functions lie side by side (`build/order.py`). 5 libraries: 54 → 30 faults (glibc 76, musl 42).
15. **What programs feel decides, and short texts end in the function that was called.** `bench/calls.sh` counts what Debian's git, python3, node, bash, perl, coreutils, grep, sed and sqlite3 ask of their C library, and records 34 sequences of real calls, which `replay` does again. Over 99.9% of all comparisons end within 32 bytes, and over 99% of all `strlen` and `strcpy`.
    With AVX-512, the first look was behind a jump to another function. Now it is in the exported one, and the way without a jump is the one for AVX-512. Comparisons look at 32 bytes first, because of two texts one nearly always lies across two cache lines with 64. ns a call in the recorded order, old → new (glibc): `strcmp` in bash 3.0 → 2.1 (2.4), `strcpy` in bash 3.4 → 2.2 (2.9), `strncmp` in git 2.9 → 2.3 (2.8), `memcmp` in python3 2.7 → 2.1 (2.3) and in sqlite3 3.1 → 2.1 (2.1), `memchr` in git 2.4 → 2.0 (2.0), `memset` in python3 3.0 → 2.6 (2.7). Of the 34 sequences, glibc was ahead in 17 and is in 2: `memchr` and `strncmp` in bash.
    Of the 221 rows for strings, 90 got faster and 9 slower, and glibc is ahead in 68 instead of 104. The slower ones are comparisons of 100 and 256 bytes by 0.2 to 0.6 ns, `strcpy` of 256 to 4,096 bytes by 5 to 9%.
    The test program itself was unfair: the same code ran up to a quarter slower in the program with blibc than in the one with glibc, because it lay at other addresses. It is at the same addresses with every library now. Five attempts at `memcmp` had looked useless for that reason.
    - Not kept: a hint for the likely way that needs its own pass of the optimizer (it changed which floating point exceptions `pow` and `hypot` raise), loops aligned to 32 bytes (no difference), 64 bytes at once for comparisons.
16. **`strstr`'s slow way skips.** Text that nearly matches again and again goes to a search that is never worse than linear, and it went on by single bytes where not even the first byte fits. Now `memchr` finds the next place. 20,000 bytes that nearly match a needle of 199: 18 → 1 µs (glibc 63). 168,000 random hard cases, with periods and near misses, gave the answers of a naive search.
17. **`strftime` writes small numbers itself, and `tzset` remembers.** Two digits went through a cleared buffer of 48 bytes and a general copy, and the names of the zone were looked up in its whole history on each call. A date with a time 159 → 111 ns (glibc 85).
    - Not kept: comparing two letters at once in `getenv`. It is level with the old form, which is ahead of glibc when variables share their first letter (19 against 33 ns) and behind when none does (13.5 against 11.7).
18. **A thread returns big blocks that it doesn't use.** T3 Code's server had 13 to 18 MB more memory than on glibc. Each thread keeps up to 8 MB of freed blocks between 16 KB and 1 MB for itself: 21 MB in all when the first page came, 35 MB two seconds later, all of it cold. Now a thread looks every quarter second at what it hasn't touched since, and half of that goes back to where every thread and size finds it: 11 and 14 MB. Six seconds after the start the server has 271 MB of its own instead of about 280 (glibc 258). Its first page came as early as on glibc, in the middle of 36 starts each (638 ms with this change, 686 before, glibc 679), but single starts lie between 460 and 1,290 ms.
    - Not kept: a look after every 64 calls instead of by the clock. A program that uses many sizes at random lost its stock too early: `big/16` 4.5 → 63 ns. Fetching a slab's pages by quarters, or not ahead at all, saved 2 MB at most.
19. **A free mutex and a semaphore that isn't empty are taken in the first function.** ns alone: mutex 5.6 → 3.6 (glibc 3.3), semaphore 4.7 → 4.1 (4.3).
    - Not kept: `strncmp` without a branch on whether the difference lies before `n`. No difference.
20. **`free` needs no stack of its own.** Its two error paths were calls, so each `free` saved a register for them. Now they jump to the slow way, which finds the same fault again and names it. 1,000 blocks in use, one thread: 7.1 → 6.7 ns (mimalloc 6.7, glibc 8.5).
    - Not kept: long copies from the start of a cache line instead of a multiple of 32 bytes. `memcpy` of 4 KB to 1 MB didn't move more than the noise.

21. **A program with nothing but short texts asks the processor too.** Asking takes 5 to 9 µs under a hypervisor, so it waited for a block of a few hundred bytes or for mathematics. Programs that never had one ran the plain forms to their end, and nothing of steps 4 and 15 reached them. The tests of single functions hid that, because they handle long blocks first; the profile of busybox's `sh` showed it. Now the plain forms count, and the 4,096th call asks. `sh` 54.7 → 47.9 ms at best (glibc 46.4).

From here on `bench/table.py --lost` decides the order: it shows how often real programs call each lost row, and puts first what costs them most. A row that nobody was seen to call comes last.
22. **Functions of a `float` in short `double` arithmetic, and conversions that don't wait.** Thirty of them were a `double` function, rounded. They now have polynomials of their own (`build/floatdata.py`), and nearly every answer is still the nearest `float`. ns: `tanhf` 14 → 2.4 (glibc 2.5), `erff` 13.6 → 2.5 (2.4), `acoshf` 16.3 → 3.7 (2.9), `tgammaf` 51 → 16 (20 in the same run). `tan` 21.6 → 9.9 (6.7), wrong by 0.500 units at most, by a table in place of two branches on where in a turn the argument lies.
    - `cvtss2sd` keeps the upper half of its register, so a call waited for the one before it. LLVM breaks such chains inside a function, but not where one begins. With the register cleared first, in the same program: `atanf` 14.1 → 5.8, `acoshf` 10.4 → 4.6, `expf` 4.0 → 2.4. Only builds without AVX have this: `docs/float-conversions.md` has the smallest case.
    - A sign, or which of two sizes is larger, can't be guessed. Both are bits now and not branches.

## The table after step 11

Commit 8005985: 184 rows won, 253 level, 448 lost. Since then a difference under 5% counts as level: by that count, the start had 111 won, 152 level and 615 lost. Half of the string rows now move under 2.4% between two runs of the same code, and half of the others under 4%, except for threads (15%).

## The table after step 21

Commit 12c2acf, two passes taken together: 229 rows won, 319 level, 419 lost. 275 of the lost rows are text functions with AVX-512 or AVX2 hidden, 68 are text functions with everything, and 42 are memory, size or page faults. Of the 34 recorded sequences 16 are won and 3 lost: `memchr` and `strncmp` in bash, and `memmove` in sqlite3.
A row of one program differed by up to 43% between two passes on this shared host, so the two are pooled: sqlite and Lua's tables each had another winner in each pass, and are level.

**A correction.** From step 4 on, the 241 rows `strings, avx2` were unfair: the benchmark hid AVX-512 from glibc by a setting, but started blibc as it was, with AVX-512. This table first said 68 won, 103 level and 70 lost there, and 275, 336 and 356 in all. With AVX-512 hidden from both it is 22, 86 and 133. The counts of the tables before, 184 won, 253 level and 448 lost at commit 8005985, have the same fault and can't be compared with this one. blibc now has a program of its own for these rows, as it had for those without AVX2.
