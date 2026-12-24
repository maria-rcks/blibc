# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. In `strings, avx2` the processor seems to have no AVX-512, and in `strings, plain` no AVX2 either: `bench/hide.c` answers for it, the same to every library. What each of them used then is below, by the instructions that ran. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.

**All rows against the best opponent in each: 360 won, 309 level, 299 lost, 1 not measured with ours.**

- commit 9763ac6
- date 2026-12-24T12:38:45Z
- machine AMD EPYC 9555P 64-Core Processor, 16 processors, Linux 7.0.0-44-generic
- rounds 5, inputs 1, and that 2 times over
- busybox busybox-1.38.0
- glibc 2.44-6
- jemalloc 5.4.0
- llvm 1:23.1.8-1
- lua v5.5.1
- mimalloc v3.7.3
- musl 1.2.6-2
- redis 8.12.2
- sqlite sqlite-autoconf-3550000
- tcmalloc gperftools-2.19.3
- zstd v1.6.0
- strings, best: used blibc AVX-512, glibc AVX-512, musl neither, llvm AVX-512
- strings, avx2: used blibc AVX2, glibc AVX2, musl neither, llvm AVX2
- strings, plain: used blibc neither, glibc neither, musl neither, llvm neither

How far `x` moved between two runs of the same code, on a host that others use too:

| rows | half of them under | nine in ten under | the most |
|---|--:|--:|--:|
| strings (723) | 12.5% | 45% | 139% |
| recorded (35) | 19.4% | 56% | 73% |
| numbers (48) | 27.9% | 58% | 84% |
| threads (8) | 12.5% | 99% | 99% |
| heap (32) | 3.1% | 24% | 62% |
| start (8) | 1.1% | 14% | 14% |
| heapprograms (15) | 2.4% | 15% | 20% |
| programs (43) | 1.1% | 11% | 53% |
| debian (32) | 2.5% | 15% | 41% |
| shared (16) | 1.8% | 7% | 15% |
| size (8) | 0.0% | 0% | 0% |

## strings: 90 won, 83 level, 68 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 1.89 | 1.28 | 11.8 | 1.27 | 0.67 | lost |
| `memmove/1/aligned` | 1.37 | 1.82 | 11.4 | 1.27 | 0.93 | lost |
| `memset/1/aligned` | 1.42 | 1.53 | 1.55 | 1.38 | 0.97 | level |
| `memcmp/1/aligned` | 1.46 | 1.5 | 1.34 | 1.57 | 0.92 | lost |
| `memchr/1/aligned` | 1.58 | 1.53 | 2.43 | 1.3 | 0.82 | lost |
| `strlen/1/aligned` | 1.44 | 1.4 | 1.59 | 1.24 | 0.86 | lost |
| `strchr/1/aligned` | 1.51 | 1.55 | 3.31 | 1.53 | 1.02 | level |
| `strcmp/1/aligned` | 1.29 | 1.85 | 2.06 | 1.52 | 1.18 | won |
| `strcpy/1/aligned` | 1.48 | 2.21 | 2.59 | 1.38 | 0.93 | lost |
| `memcpy/8/aligned` | 1.26 | 1.43 | 4.87 | 1.28 | 1.02 | level |
| `memmove/8/aligned` | 3.52 | 3.65 | 55.6 | 3.59 | 1.02 | level |
| `memset/8/aligned` | 1.48 | 1.54 | 1.94 | 1.02 | 0.69 | lost |
| `memcmp/8/aligned` | 1.47 | 1.47 | 2.81 | 1.28 | 0.88 | lost |
| `memchr/8/aligned` | 1.56 | 1.53 | 2.42 | 2.3 | 0.98 | level |
| `strlen/8/aligned` | 1.43 | 1.46 | 2.15 | 1.42 | 0.99 | level |
| `strchr/8/aligned` | 1.56 | 1.38 | 4.23 | 3.3 | 0.88 | lost |
| `strcmp/8/aligned` | 1.55 | 1.28 | 2.33 | 2.33 | 0.82 | lost |
| `strcpy/8/aligned` | 1.5 | 1.53 | 2.58 | 1.74 | 1.03 | level |
| `memcpy/16/aligned` | 1.28 | 1.4 | 4.89 | 1.54 | 1.09 | won |
| `memmove/16/aligned` | 3.63 | 3.8 | 59.2 | 3.98 | 1.05 | level |
| `memset/16/aligned` | 1.41 | 1.53 | 1.64 | 1.27 | 0.90 | lost |
| `memcmp/16/aligned` | 1.47 | 1.47 | 5.62 | 2.42 | 1.00 | level |
| `memchr/16/aligned` | 1.56 | 1.86 | 2.08 | 2.64 | 1.19 | won |
| `strlen/16/aligned` | 1.43 | 1.43 | 2.39 | 1.84 | 1.00 | level |
| `strchr/16/aligned` | 1.4 | 1.65 | 4.47 | 6.38 | 1.18 | won |
| `strcmp/16/aligned` | 1.51 | 1.92 | 7.5 | 3.94 | 1.27 | won |
| `strcpy/16/aligned` | 1.27 | 1.66 | 5.24 | 2.3 | 1.31 | won |
| `memcpy/31/aligned` | 1.33 | 1.79 | 11.2 | 1.53 | 1.15 | won |
| `memmove/31/aligned` | 3.83 | 3.81 | 64.4 | 3.85 | 0.99 | level |
| `memset/31/aligned` | 1.11 | 1.57 | 2.22 | 1.53 | 1.38 | won |
| `memcmp/31/aligned` | 1.04 | 1.44 | 9.02 | 2.38 | 1.38 | won |
| `memchr/31/aligned` | 1.52 | 1.55 | 4.12 | 4.58 | 1.02 | level |
| `strlen/31/aligned` | 1.52 | 1.42 | 3.78 | 1.28 | 0.84 | lost |
| `strchr/31/aligned` | 1.46 | 1.42 | 5.22 | 9.47 | 0.97 | level |
| `strcmp/31/aligned` | 1.54 | 1.27 | 6.53 | 8.03 | 0.83 | lost |
| `strcpy/31/aligned` | 1.5 | 1.18 | 4.28 | 2.35 | 0.78 | lost |
| `memcpy/64/aligned` | 1.84 | 1.46 | 4.96 | 1.84 | 0.79 | lost |
| `memmove/64/aligned` | 1.83 | 1.47 | 4.95 | 1.54 | 0.80 | lost |
| `memset/64/aligned` | 1.11 | 1.44 | 2.82 | 1.82 | 1.29 | won |
| `memcmp/64/aligned` | 1.55 | 2 | 27 | 3.21 | 1.29 | won |
| `memchr/64/aligned` | 1.52 | 1.87 | 4.65 | 8.53 | 1.23 | won |
| `strlen/64/aligned` | 1.3 | 1.28 | 3.06 | 2.41 | 0.98 | level |
| `strchr/64/aligned` | 1.31 | 1.88 | 5.99 | 18.9 | 1.43 | won |
| `strcmp/64/aligned` | 1.77 | 2.65 | 14.6 | 16.9 | 1.49 | won |
| `strcpy/64/aligned` | 1.28 | 2.17 | 4.34 | 3.66 | 1.69 | won |
| `memcpy/100/aligned` | 1.33 | 1.43 | 7.67 | 4.06 | 1.07 | won |
| `memmove/100/aligned` | 3.83 | 3.99 | 80.1 | 4.13 | 1.04 | level |
| `memset/100/aligned` | 1.8 | 1.33 | 2.94 | 2.14 | 0.74 | lost |
| `memcmp/100/aligned` | 2.18 | 2.62 | 27.3 | 5.34 | 1.20 | won |
| `memchr/100/aligned` | 1.44 | 2.03 | 7.28 | 16.3 | 1.40 | won |
| `strlen/100/aligned` | 1.4 | 2.02 | 4.86 | 2.92 | 1.44 | won |
| `strchr/100/aligned` | 1.78 | 1.79 | 9.11 | 27.5 | 1.00 | level |
| `strcmp/100/aligned` | 2.12 | 3.13 | 23.9 | 27.2 | 1.48 | won |
| `strcpy/100/aligned` | 2.32 | 3.02 | 8.23 | 7.6 | 1.30 | won |
| `memcpy/256/aligned` | 2.12 | 2.31 | 12.5 | 6.27 | 1.09 | won |
| `memmove/256/aligned` | 1.63 | 2.25 | 129 | 5.39 | 1.38 | won |
| `memset/256/aligned` | 1.28 | 1.94 | 13.4 | 4.69 | 1.52 | won |
| `memcmp/256/aligned` | 1.73 | 2.32 | 96.4 | 13.5 | 1.34 | won |
| `memchr/256/aligned` | 1.6 | 2.34 | 16.7 | 33.2 | 1.46 | won |
| `strlen/256/aligned` | 1.31 | 1.31 | 10.9 | 4.92 | 1.00 | level |
| `strchr/256/aligned` | 1.99 | 2.56 | 20.6 | 158 | 1.29 | won |
| `strcmp/256/aligned` | 3.89 | 5.48 | 82.7 | 74.6 | 1.41 | won |
| `strcpy/256/aligned` | 3.11 | 5.89 | 15.2 | 10.6 | 1.89 | won |
| `memcpy/1000/aligned` | 6.82 | 6.72 | 15.1 | 14.1 | 0.99 | level |
| `memmove/1000/aligned` | 7.71 | 7.35 | 364 | 12.9 | 0.95 | level |
| `memset/1000/aligned` | 4.6 | 5.21 | 13.8 | 8.5 | 1.13 | won |
| `memcmp/1000/aligned` | 6.36 | 9.05 | 281 | 30.6 | 1.42 | won |
| `memchr/1000/aligned` | 3.81 | 6.49 | 60.5 | 143 | 1.70 | won |
| `strlen/1000/aligned` | 4.12 | 5.11 | 40.5 | 18.2 | 1.24 | won |
| `strchr/1000/aligned` | 5.55 | 7.12 | 77.8 | 304 | 1.28 | won |
| `strcmp/1000/aligned` | 9.28 | 9.53 | 269 | 277 | 1.03 | level |
| `strcpy/1000/aligned` | 5.76 | 8.26 | 53.3 | 27.6 | 1.43 | won |
| `memcpy/4096/aligned` | 16.9 | 16.7 | 32.1 | 48.1 | 0.99 | level |
| `memmove/4096/aligned` | 17.1 | 18.6 | 1,152 | 48.9 | 1.09 | won |
| `memset/4096/aligned` | 16.9 | 16.9 | 39.1 | 33.2 | 1.00 | level |
| `memcmp/4096/aligned` | 17.1 | 32.9 | 1,100 | 141 | 1.93 | won |
| `memchr/4096/aligned` | 11.7 | 14.9 | 256 | 502 | 1.28 | won |
| `strlen/4096/aligned` | 11.8 | 13.7 | 177 | 77.3 | 1.16 | won |
| `strchr/4096/aligned` | 17 | 25.7 | 358 | 1,102 | 1.51 | won |
| `strcmp/4096/aligned` | 23.5 | 42.4 | 1,081 | 1,049 | 1.80 | won |
| `strcpy/4096/aligned` | 19.1 | 36.8 | 228 | 131 | 1.93 | won |
| `memcpy/65536/aligned` | 576 | 993 | 555 | 772 | 0.96 | level |
| `memmove/65536/aligned` | 513 | 531 | 17,611 | 771 | 1.03 | level |
| `memset/65536/aligned` | 377 | 373 | 429 | 546 | 0.99 | level |
| `memcmp/65536/aligned` | 747 | 714 | 17,358 | 2,114 | 0.96 | level |
| `memchr/65536/aligned` | 380 | 398 | 4,003 | 8,973 | 1.05 | level |
| `strlen/65536/aligned` | 396 | 415 | 2,780 | 1,218 | 1.05 | level |
| `strchr/65536/aligned` | 387 | 383 | 5,063 | 37,681 | 0.99 | level |
| `strcmp/65536/aligned` | 751 | 716 | 16,722 | 20,844 | 0.95 | level |
| `strcpy/65536/aligned` | 736 | 703 | 3,526 | 2,269 | 0.96 | level |
| `memcpy/1048576/aligned` | 15,717 | 18,799 | 16,496 | 20,427 | 1.05 | level |
| `memmove/1048576/aligned` | 8,688 | 8,082 | 281,948 | 12,806 | 0.93 | lost |
| `memset/1048576/aligned` | 7,025 | 8,418 | 6,748 | 10,246 | 0.96 | level |
| `memcmp/1048576/aligned` | 18,915 | 19,732 | 402,589 | 35,569 | 1.04 | level |
| `memchr/1048576/aligned` | 7,349 | 7,927 | 71,950 | 154,939 | 1.08 | won |
| `strlen/1048576/aligned` | 7,212 | 7,832 | 46,655 | 17,405 | 1.09 | won |
| `strchr/1048576/aligned` | 7,523 | 8,750 | 89,046 | 392,444 | 1.16 | won |
| `strcmp/1048576/aligned` | 19,486 | 19,492 | 277,210 | 341,322 | 1.00 | level |
| `strcpy/1048576/aligned` | 19,254 | 19,470 | 56,848 | 37,825 | 1.01 | level |
| `memcpy/16777216/aligned` | 422,604 | 464,948 | 378,559 | 723,084 | 0.90 | lost |
| `memmove/16777216/aligned` | 225,609 | 249,254 | 4,554,772 | 291,898 | 1.10 | won |
| `memset/16777216/aligned` | 139,767 | 198,794 | 142,699 | 263,790 | 1.02 | level |
| `memcmp/16777216/aligned` | 441,413 | 469,935 | 4,549,234 | 813,130 | 1.06 | won |
| `memchr/16777216/aligned` | 215,338 | 236,324 | 1,040,431 | 2,556,277 | 1.10 | won |
| `strlen/16777216/aligned` | 208,418 | 190,826 | 693,481 | 436,546 | 0.92 | lost |
| `strchr/16777216/aligned` | 202,374 | 198,638 | 1,420,139 | 4,548,112 | 0.98 | level |
| `strcmp/16777216/aligned` | 561,302 | 544,778 | 4,636,505 | 4,713,304 | 0.97 | level |
| `strcpy/16777216/aligned` | 595,553 | 538,658 | 1,079,319 | 1,141,542 | 0.90 | lost |
| `memcpy/67108864/aligned` | 2,189,093 | 3,018,648 | 2,254,162 | 3,577,577 | 1.03 | level |
| `memmove/67108864/aligned` | 1,955,523 | 2,097,517 | 19,769,535 | 2,194,471 | 1.07 | won |
| `memset/67108864/aligned` | 819,009 | 801,863 | 820,131 | 1,953,760 | 0.98 | level |
| `memcmp/67108864/aligned` | 3,040,651 | 3,236,388 | 21,086,801 | 3,485,157 | 1.06 | won |
| `memchr/67108864/aligned` | 1,605,227 | 1,595,104 | 4,268,773 | 8,108,694 | 0.99 | level |
| `strlen/67108864/aligned` | 1,465,708 | 1,599,181 | 2,865,088 | 2,099,198 | 1.09 | won |
| `strchr/67108864/aligned` | 1,508,743 | 1,639,071 | 5,762,364 | 20,491,867 | 1.09 | won |
| `strcmp/67108864/aligned` | 3,108,687 | 3,054,555 | 20,923,055 | 18,751,659 | 0.98 | level |
| `strcpy/67108864/aligned` | 3,528,854 | 3,361,277 | 3,971,978 | 6,013,047 | 0.95 | level |
| `memcpy/1/unaligned` | 1.78 | 1.77 | 11.9 | 1.39 | 0.78 | lost |
| `memmove/1/unaligned` | 1.29 | 2.02 | 11.2 | 1.27 | 0.98 | level |
| `memset/1/unaligned` | 1.5 | 1.04 | 1.52 | 1.4 | 0.69 | lost |
| `memcmp/1/unaligned` | 1.5 | 1.46 | 1.76 | 2.09 | 0.98 | level |
| `memchr/1/unaligned` | 1.63 | 1.54 | 1.39 | 1.58 | 0.86 | lost |
| `strlen/1/unaligned` | 1.45 | 1.45 | 1.76 | 1.44 | 1.00 | level |
| `strchr/1/unaligned` | 1.55 | 1.58 | 2.51 | 1.87 | 1.02 | level |
| `strcmp/1/unaligned` | 1.55 | 1.29 | 1.93 | 1.82 | 0.83 | lost |
| `strcpy/1/unaligned` | 1.64 | 1.9 | 2.09 | 1.28 | 0.78 | lost |
| `memcpy/8/unaligned` | 1.86 | 1.3 | 16.9 | 1.29 | 0.69 | lost |
| `memmove/8/unaligned` | 3.67 | 3.71 | 54.8 | 3.66 | 1.00 | level |
| `memset/8/unaligned` | 1.46 | 1.55 | 1.31 | 1.38 | 0.90 | lost |
| `memcmp/8/unaligned` | 1.49 | 1.45 | 3.26 | 1.74 | 0.98 | level |
| `memchr/8/unaligned` | 1.56 | 1.58 | 4.05 | 2.27 | 1.01 | level |
| `strlen/8/unaligned` | 1.42 | 1.42 | 3.13 | 1.77 | 0.99 | level |
| `strchr/8/unaligned` | 1.54 | 1.56 | 6.13 | 3.16 | 1.01 | level |
| `strcmp/8/unaligned` | 1.28 | 1.29 | 2.41 | 2.3 | 1.01 | level |
| `strcpy/8/unaligned` | 1.65 | 1.59 | 3.35 | 1.72 | 0.97 | level |
| `memcpy/16/unaligned` | 1.28 | 1.96 | 11.2 | 1.5 | 1.17 | won |
| `memmove/16/unaligned` | 3.65 | 3.87 | 58.4 | 3.89 | 1.06 | won |
| `memset/16/unaligned` | 1.42 | 1.52 | 1.87 | 1.3 | 0.91 | lost |
| `memcmp/16/unaligned` | 1.12 | 1.46 | 4.94 | 1.55 | 1.30 | won |
| `memchr/16/unaligned` | 1.63 | 1.81 | 3.88 | 3.34 | 1.11 | won |
| `strlen/16/unaligned` | 1.45 | 1.43 | 2.98 | 1.3 | 0.90 | lost |
| `strchr/16/unaligned` | 1.78 | 1.65 | 4.39 | 5.69 | 0.93 | lost |
| `strcmp/16/unaligned` | 1.56 | 1.46 | 3.62 | 4.97 | 0.94 | lost |
| `strcpy/16/unaligned` | 1.15 | 1.53 | 4.33 | 3.79 | 1.33 | won |
| `memcpy/31/unaligned` | 1.4 | 1.28 | 10.1 | 1.55 | 0.91 | lost |
| `memmove/31/unaligned` | 3.88 | 3.81 | 64.5 | 3.85 | 0.98 | level |
| `memset/31/unaligned` | 1.42 | 1.02 | 1.69 | 1.52 | 0.71 | lost |
| `memcmp/31/unaligned` | 1.44 | 1.03 | 8.93 | 2.36 | 0.72 | lost |
| `memchr/31/unaligned` | 1.56 | 1.51 | 3.7 | 4.84 | 0.97 | level |
| `strlen/31/unaligned` | 1.45 | 1.56 | 3.26 | 1.97 | 1.08 | won |
| `strchr/31/unaligned` | 1.6 | 1.58 | 4.86 | 9.49 | 0.99 | level |
| `strcmp/31/unaligned` | 1.54 | 1.29 | 11.2 | 8.7 | 0.84 | lost |
| `strcpy/31/unaligned` | 1.55 | 1.59 | 8.18 | 3.13 | 1.02 | level |
| `memcpy/64/unaligned` | 1.8 | 1.57 | 11.1 | 2.08 | 0.87 | lost |
| `memmove/64/unaligned` | 1.29 | 1.11 | 11.1 | 1.62 | 0.86 | lost |
| `memset/64/unaligned` | 1.54 | 1.04 | 3.06 | 2.09 | 0.68 | lost |
| `memcmp/64/unaligned` | 1.53 | 1.28 | 24 | 3.13 | 0.83 | lost |
| `memchr/64/unaligned` | 1.62 | 1.53 | 6.01 | 9.05 | 0.95 | lost |
| `strlen/64/unaligned` | 1.74 | 1.28 | 4.83 | 1.83 | 0.73 | lost |
| `strchr/64/unaligned` | 1.27 | 1.53 | 7.46 | 38.6 | 1.20 | won |
| `strcmp/64/unaligned` | 1.33 | 2.76 | 15.2 | 22.8 | 2.08 | won |
| `strcpy/64/unaligned` | 1.8 | 1.53 | 23 | 4.97 | 0.85 | lost |
| `memcpy/100/unaligned` | 1.81 | 1.3 | 8.06 | 3.86 | 0.72 | lost |
| `memmove/100/unaligned` | 3.97 | 3.86 | 82.5 | 3.81 | 0.96 | level |
| `memset/100/unaligned` | 1.95 | 1.51 | 3 | 2.09 | 0.77 | lost |
| `memcmp/100/unaligned` | 2.14 | 1.56 | 26.9 | 3.9 | 0.73 | lost |
| `memchr/100/unaligned` | 1.65 | 1.83 | 11.6 | 14.3 | 1.11 | won |
| `strlen/100/unaligned` | 2 | 1.79 | 5.12 | 2.44 | 0.90 | lost |
| `strchr/100/unaligned` | 2.33 | 1.43 | 12.9 | 26.9 | 0.62 | lost |
| `strcmp/100/unaligned` | 2.98 | 2.24 | 24.5 | 25.8 | 0.75 | lost |
| `strcpy/100/unaligned` | 1.79 | 2.1 | 26.5 | 3.95 | 1.17 | won |
| `memcpy/256/unaligned` | 2.87 | 2.55 | 11 | 5.46 | 0.89 | lost |
| `memmove/256/unaligned` | 2.75 | 2.44 | 122 | 6.02 | 0.89 | lost |
| `memset/256/unaligned` | 2.24 | 1.65 | 13.6 | 2.78 | 0.74 | lost |
| `memcmp/256/unaligned` | 2.92 | 3.17 | 99.9 | 7.33 | 1.09 | won |
| `memchr/256/unaligned` | 2.97 | 2.17 | 19.2 | 31.8 | 0.73 | lost |
| `strlen/256/unaligned` | 2.4 | 2.4 | 15.9 | 4.45 | 1.00 | level |
| `strchr/256/unaligned` | 3.08 | 2.62 | 28.8 | 88.8 | 0.85 | lost |
| `strcmp/256/unaligned` | 5.23 | 5.32 | 94.1 | 76 | 1.02 | level |
| `strcpy/256/unaligned` | 3.21 | 3.9 | 85.7 | 8.24 | 1.21 | won |
| `memcpy/1000/unaligned` | 9.01 | 7.99 | 24.1 | 12.8 | 0.89 | lost |
| `memmove/1000/unaligned` | 8.42 | 7.04 | 322 | 11.8 | 0.84 | lost |
| `memset/1000/unaligned` | 5.38 | 4.35 | 15.3 | 8.33 | 0.81 | lost |
| `memcmp/1000/unaligned` | 8.1 | 11 | 325 | 31.2 | 1.35 | won |
| `memchr/1000/unaligned` | 5.31 | 4.54 | 63.1 | 125 | 0.85 | lost |
| `strlen/1000/unaligned` | 5.87 | 4.2 | 41.3 | 16.3 | 0.72 | lost |
| `strchr/1000/unaligned` | 5.66 | 7.21 | 83.7 | 290 | 1.27 | won |
| `strcmp/1000/unaligned` | 10.5 | 12 | 268 | 261 | 1.14 | won |
| `strcpy/1000/unaligned` | 6.4 | 9.67 | 285 | 26.9 | 1.51 | won |
| `memcpy/4096/unaligned` | 30.2 | 26.3 | 34.8 | 48.8 | 0.87 | lost |
| `memmove/4096/unaligned` | 17.1 | 17.3 | 1,133 | 46.8 | 1.01 | level |
| `memset/4096/unaligned` | 22.5 | 23.2 | 31 | 40.7 | 1.03 | level |
| `memcmp/4096/unaligned` | 27.6 | 42.4 | 1,090 | 159 | 1.54 | won |
| `memchr/4096/unaligned` | 16.5 | 15.9 | 255 | 491 | 0.96 | level |
| `strlen/4096/unaligned` | 15.2 | 13.3 | 184 | 78.8 | 0.88 | lost |
| `strchr/4096/unaligned` | 21.7 | 31.4 | 371 | 1,118 | 1.45 | won |
| `strcmp/4096/unaligned` | 34.2 | 43.9 | 1,064 | 1,193 | 1.28 | won |
| `strcpy/4096/unaligned` | 32.8 | 37.2 | 1,064 | 124 | 1.13 | won |
| `memcpy/65536/unaligned` | 573 | 775 | 548 | 994 | 0.96 | level |
| `memmove/65536/unaligned` | 479 | 496 | 17,344 | 857 | 1.04 | level |
| `memset/65536/unaligned` | 363 | 376 | 415 | 605 | 1.03 | level |
| `memcmp/65536/unaligned` | 737 | 739 | 17,703 | 2,272 | 1.00 | level |
| `memchr/65536/unaligned` | 410 | 373 | 4,201 | 9,282 | 0.91 | lost |
| `strlen/65536/unaligned` | 416 | 402 | 2,712 | 1,380 | 0.97 | level |
| `strchr/65536/unaligned` | 379 | 495 | 5,058 | 18,873 | 1.31 | won |
| `strcmp/65536/unaligned` | 848 | 790 | 17,708 | 18,854 | 0.93 | lost |
| `strcpy/65536/unaligned` | 759 | 760 | 18,395 | 1,994 | 1.00 | level |
| `memcpy/1048576/unaligned` | 15,919 | 19,162 | 16,138 | 19,994 | 1.01 | level |
| `memmove/1048576/unaligned` | 8,772 | 8,269 | 276,686 | 12,925 | 0.94 | lost |
| `memset/1048576/unaligned` | 6,677 | 8,024 | 6,828 | 9,080 | 1.02 | level |
| `memcmp/1048576/unaligned` | 19,721 | 20,133 | 278,038 | 45,457 | 1.02 | level |
| `memchr/1048576/unaligned` | 6,843 | 7,897 | 73,398 | 131,381 | 1.15 | won |
| `strlen/1048576/unaligned` | 6,733 | 7,970 | 43,319 | 18,020 | 1.18 | won |
| `strchr/1048576/unaligned` | 6,952 | 8,439 | 85,603 | 484,698 | 1.21 | won |
| `strcmp/1048576/unaligned` | 20,358 | 20,567 | 286,860 | 292,674 | 1.01 | level |
| `strcpy/1048576/unaligned` | 19,396 | 19,639 | 305,028 | 41,926 | 1.01 | level |
| `memcpy/16777216/unaligned` | 395,113 | 586,361 | 409,405 | 655,033 | 1.04 | level |
| `memmove/16777216/unaligned` | 233,631 | 238,528 | 4,831,784 | 342,394 | 1.02 | level |
| `memset/16777216/unaligned` | 139,192 | 197,552 | 151,687 | 247,758 | 1.09 | won |
| `memcmp/16777216/unaligned` | 499,009 | 581,211 | 4,506,931 | 844,616 | 1.16 | won |
| `memchr/16777216/unaligned` | 161,974 | 222,514 | 1,040,000 | 2,485,300 | 1.37 | won |
| `strlen/16777216/unaligned` | 159,710 | 187,441 | 698,838 | 414,171 | 1.17 | won |
| `strchr/16777216/unaligned` | 166,967 | 189,339 | 1,431,367 | 6,826,078 | 1.13 | won |
| `strcmp/16777216/unaligned` | 698,248 | 597,436 | 4,579,860 | 5,384,817 | 0.86 | lost |
| `strcpy/16777216/unaligned` | 649,194 | 670,706 | 4,529,194 | 1,197,166 | 1.03 | level |
| `memcpy/67108864/unaligned` | 2,375,865 | 2,985,713 | 1,934,461 | 3,728,283 | 0.81 | lost |
| `memmove/67108864/unaligned` | 1,988,072 | 2,033,861 | 18,339,289 | 2,389,976 | 1.02 | level |
| `memset/67108864/unaligned` | 822,924 | 797,627 | 794,894 | 2,124,697 | 0.97 | level |
| `memcmp/67108864/unaligned` | 3,126,490 | 3,113,163 | 21,541,935 | 3,474,212 | 1.00 | level |
| `memchr/67108864/unaligned` | 1,577,927 | 1,828,622 | 4,968,938 | 9,251,458 | 1.16 | won |
| `strlen/67108864/unaligned` | 1,576,695 | 1,744,449 | 3,221,495 | 2,177,989 | 1.11 | won |
| `strchr/67108864/unaligned` | 1,514,623 | 1,953,652 | 6,071,964 | 22,245,169 | 1.29 | won |
| `strcmp/67108864/unaligned` | 3,087,461 | 3,321,663 | 21,481,283 | 18,325,954 | 1.08 | won |
| `strcpy/67108864/unaligned` | 3,466,740 | 3,295,813 | 21,447,663 | 5,365,999 | 0.95 | level |
| `memcpy/mixed` | 1.49 | 2.69 | 19.5 | 2.03 | 1.37 | won |
| `memset/mixed` | 1.95 | 1.15 | 2.93 | 2.1 | 0.59 | lost |
| `strlen/mixed` | 1.52 | 1.52 | 2.53 | 1.14 | 0.75 | lost |
| `strcmp/mixed` | 1.74 | 1.85 | 4.33 | 3.91 | 1.06 | won |
| `strstr/70/found` | 4.37 | 8.84 | 5.82 | 15.6 | 1.33 | won |
| `strstr/64K/missing` | 3,220 | 7,315 | 12,993 | 26,218 | 2.27 | won |
| `strstr/20K/hostile` | 682 | 79,267 | 20,159 | 1,022,895 | 29.56 | won |

## strings, avx2: 79 won, 82 level, 80 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 1.31 | 2.26 | 10.8 | 1.56 | 1.19 | won |
| `memmove/1/aligned` | 1.29 | 2.26 | 11.1 | 1.29 | 1.00 | level |
| `memset/1/aligned` | 1.26 | 1.56 | 1.53 | 1.43 | 1.13 | won |
| `memcmp/1/aligned` | 1.51 | 2.01 | 1.36 | 1.68 | 0.90 | lost |
| `memchr/1/aligned` | 1.81 | 1.96 | 1.81 | 1.07 | 0.59 | lost |
| `strlen/1/aligned` | 1.46 | 1.04 | 1.35 | 1.47 | 0.72 | lost |
| `strchr/1/aligned` | 1.55 | 1.97 | 2.84 | 1.86 | 1.20 | won |
| `strcmp/1/aligned` | 1.53 | 1.26 | 1.6 | 1.55 | 0.82 | lost |
| `strcpy/1/aligned` | 1.5 | 2.31 | 2.61 | 1.4 | 0.93 | lost |
| `memcpy/8/aligned` | 2.08 | 1.95 | 4.92 | 2.15 | 0.94 | lost |
| `memmove/8/aligned` | 3.68 | 3.75 | 55.9 | 3.74 | 1.02 | level |
| `memset/8/aligned` | 1.66 | 1.94 | 1.54 | 1.59 | 0.93 | lost |
| `memcmp/8/aligned` | 1.47 | 1.29 | 2.84 | 2.32 | 0.88 | lost |
| `memchr/8/aligned` | 1.8 | 1.72 | 1.81 | 2.67 | 0.95 | level |
| `strlen/8/aligned` | 1.45 | 1.43 | 1.29 | 1.46 | 0.89 | lost |
| `strchr/8/aligned` | 1.55 | 1.58 | 2.97 | 6.92 | 1.02 | level |
| `strcmp/8/aligned` | 1.55 | 1.27 | 2.42 | 2.45 | 0.81 | lost |
| `strcpy/8/aligned` | 1.19 | 1.6 | 2.56 | 3.48 | 1.34 | won |
| `memcpy/16/aligned` | 1.27 | 1.29 | 4.96 | 2.97 | 1.02 | level |
| `memmove/16/aligned` | 3.58 | 3.96 | 58.5 | 3.81 | 1.06 | won |
| `memset/16/aligned` | 1.36 | 1.83 | 1.55 | 2.23 | 1.14 | won |
| `memcmp/16/aligned` | 1.45 | 1.56 | 5.16 | 1.56 | 1.07 | won |
| `memchr/16/aligned` | 1.65 | 1.43 | 1.88 | 3.52 | 0.87 | lost |
| `strlen/16/aligned` | 1.22 | 1.44 | 1.56 | 1.29 | 1.06 | won |
| `strchr/16/aligned` | 1.56 | 1.62 | 2.92 | 11.4 | 1.04 | level |
| `strcmp/16/aligned` | 1.44 | 1.34 | 3.46 | 5.67 | 0.93 | lost |
| `strcpy/16/aligned` | 1.27 | 1.56 | 2.77 | 2.73 | 1.23 | won |
| `memcpy/31/aligned` | 1.47 | 1.96 | 10 | 2.37 | 1.34 | won |
| `memmove/31/aligned` | 3.85 | 3.86 | 60.2 | 3.85 | 1.00 | level |
| `memset/31/aligned` | 1.42 | 1.95 | 1.66 | 2.42 | 1.17 | won |
| `memcmp/31/aligned` | 1.33 | 1.54 | 9.04 | 2.25 | 1.16 | won |
| `memchr/31/aligned` | 1.3 | 1.98 | 3.63 | 4.84 | 1.51 | won |
| `strlen/31/aligned` | 1.46 | 1.36 | 3.37 | 1.43 | 0.93 | lost |
| `strchr/31/aligned` | 1.5 | 2.04 | 5.68 | 12.3 | 1.36 | won |
| `strcmp/31/aligned` | 1.53 | 1.96 | 6.61 | 7.78 | 1.28 | won |
| `strcpy/31/aligned` | 1.27 | 1.57 | 7.95 | 2.73 | 1.24 | won |
| `memcpy/64/aligned` | 1.39 | 1.58 | 4.91 | 2.05 | 1.13 | won |
| `memmove/64/aligned` | 1.26 | 1.37 | 4.94 | 2 | 1.08 | won |
| `memset/64/aligned` | 1.27 | 1.45 | 2.74 | 2.24 | 1.14 | won |
| `memcmp/64/aligned` | 1.28 | 1.66 | 25.8 | 4.89 | 1.29 | won |
| `memchr/64/aligned` | 1.51 | 2.38 | 4.69 | 8.88 | 1.58 | won |
| `strlen/64/aligned` | 1.27 | 1.31 | 3.09 | 1.75 | 1.03 | level |
| `strchr/64/aligned` | 1.52 | 2.09 | 8.32 | 17.6 | 1.37 | won |
| `strcmp/64/aligned` | 1.79 | 2.92 | 14.9 | 16.5 | 1.63 | won |
| `strcpy/64/aligned` | 1.61 | 1.83 | 8.13 | 3.86 | 1.13 | won |
| `memcpy/100/aligned` | 1.29 | 1.81 | 8.52 | 1.96 | 1.41 | won |
| `memmove/100/aligned` | 4.29 | 3.94 | 78.8 | 3.92 | 0.91 | lost |
| `memset/100/aligned` | 1.77 | 1.99 | 2.96 | 2.09 | 1.12 | won |
| `memcmp/100/aligned` | 1.61 | 2.06 | 34.1 | 5.35 | 1.28 | won |
| `memchr/100/aligned` | 2.03 | 2.89 | 7.33 | 12.6 | 1.42 | won |
| `strlen/100/aligned` | 1.26 | 2.15 | 4.79 | 2.26 | 1.70 | won |
| `strchr/100/aligned` | 1.88 | 1.6 | 8.89 | 45.4 | 0.85 | lost |
| `strcmp/100/aligned` | 1.69 | 1.74 | 25.1 | 25.8 | 1.03 | level |
| `strcpy/100/aligned` | 1.74 | 2.05 | 6.86 | 4.33 | 1.17 | won |
| `memcpy/256/aligned` | 1.69 | 1.8 | 12.1 | 4.8 | 1.06 | won |
| `memmove/256/aligned` | 1.77 | 1.8 | 121 | 4.57 | 1.02 | level |
| `memset/256/aligned` | 1.67 | 1.29 | 12.4 | 2.52 | 0.78 | lost |
| `memcmp/256/aligned` | 2.28 | 2.32 | 92.3 | 6.96 | 1.02 | level |
| `memchr/256/aligned` | 2.28 | 2.19 | 15.6 | 31.3 | 0.96 | level |
| `strlen/256/aligned` | 2.35 | 2.3 | 10.6 | 4.95 | 0.98 | level |
| `strchr/256/aligned` | 4.33 | 3.31 | 20 | 106 | 0.76 | lost |
| `strcmp/256/aligned` | 3.59 | 3.55 | 73.3 | 74.4 | 0.99 | level |
| `strcpy/256/aligned` | 3.46 | 3.22 | 14 | 14.4 | 0.93 | lost |
| `memcpy/1000/aligned` | 6.6 | 6.17 | 14.5 | 16.6 | 0.94 | lost |
| `memmove/1000/aligned` | 7.3 | 6.85 | 311 | 15.7 | 0.94 | lost |
| `memset/1000/aligned` | 5.04 | 4.62 | 13.3 | 10.8 | 0.92 | lost |
| `memcmp/1000/aligned` | 9.06 | 9.48 | 282 | 44.3 | 1.05 | level |
| `memchr/1000/aligned` | 5.32 | 4.97 | 59 | 129 | 0.93 | lost |
| `strlen/1000/aligned` | 5.22 | 4.59 | 39.7 | 16.4 | 0.88 | lost |
| `strchr/1000/aligned` | 8.13 | 8.63 | 75.2 | 293 | 1.06 | won |
| `strcmp/1000/aligned` | 9.62 | 9.91 | 260 | 260 | 1.03 | level |
| `strcpy/1000/aligned` | 7.53 | 7.53 | 51.5 | 28 | 1.00 | level |
| `memcpy/4096/aligned` | 23.7 | 25.2 | 30.4 | 51.8 | 1.06 | won |
| `memmove/4096/aligned` | 23.6 | 25.1 | 1,109 | 47.8 | 1.06 | won |
| `memset/4096/aligned` | 16.8 | 16.6 | 37.7 | 32.7 | 0.99 | level |
| `memcmp/4096/aligned` | 33.5 | 32.8 | 1,060 | 139 | 0.98 | level |
| `memchr/4096/aligned` | 17.9 | 17.5 | 246 | 490 | 0.97 | level |
| `strlen/4096/aligned` | 18.7 | 17.3 | 171 | 77 | 0.92 | lost |
| `strchr/4096/aligned` | 27.8 | 29 | 318 | 1,099 | 1.04 | level |
| `strcmp/4096/aligned` | 40.5 | 34.2 | 1,041 | 1,062 | 0.84 | lost |
| `strcpy/4096/aligned` | 27.4 | 26 | 219 | 124 | 0.95 | lost |
| `memcpy/65536/aligned` | 563 | 783 | 570 | 894 | 1.01 | level |
| `memmove/65536/aligned` | 510 | 437 | 18,917 | 760 | 0.86 | lost |
| `memset/65536/aligned` | 360 | 358 | 425 | 527 | 1.00 | level |
| `memcmp/65536/aligned` | 587 | 590 | 16,990 | 2,143 | 1.00 | level |
| `memchr/65536/aligned` | 365 | 365 | 4,454 | 7,847 | 1.00 | level |
| `strlen/65536/aligned` | 372 | 370 | 2,866 | 1,124 | 1.00 | level |
| `strchr/65536/aligned` | 564 | 454 | 5,450 | 17,561 | 0.80 | lost |
| `strcmp/65536/aligned` | 707 | 620 | 19,722 | 16,891 | 0.88 | lost |
| `strcpy/65536/aligned` | 727 | 751 | 4,576 | 1,922 | 1.03 | level |
| `memcpy/1048576/aligned` | 16,364 | 19,312 | 16,104 | 19,469 | 0.98 | level |
| `memmove/1048576/aligned` | 8,366 | 7,787 | 313,831 | 12,471 | 0.93 | lost |
| `memset/1048576/aligned` | 6,650 | 7,682 | 8,676 | 11,042 | 1.16 | won |
| `memcmp/1048576/aligned` | 19,713 | 19,272 | 403,104 | 41,233 | 0.98 | level |
| `memchr/1048576/aligned` | 8,436 | 8,179 | 75,471 | 138,653 | 0.97 | level |
| `strlen/1048576/aligned` | 8,233 | 7,984 | 42,514 | 21,214 | 0.97 | level |
| `strchr/1048576/aligned` | 8,541 | 11,319 | 88,607 | 602,454 | 1.33 | won |
| `strcmp/1048576/aligned` | 19,609 | 20,277 | 297,076 | 324,887 | 1.03 | level |
| `strcpy/1048576/aligned` | 19,559 | 19,148 | 54,624 | 43,603 | 0.98 | level |
| `memcpy/16777216/aligned` | 374,471 | 548,162 | 394,623 | 670,536 | 1.05 | won |
| `memmove/16777216/aligned` | 220,722 | 248,612 | 4,985,428 | 258,879 | 1.13 | won |
| `memset/16777216/aligned` | 139,663 | 200,962 | 143,600 | 219,269 | 1.03 | level |
| `memcmp/16777216/aligned` | 592,439 | 595,424 | 4,447,111 | 808,152 | 1.01 | level |
| `memchr/16777216/aligned` | 209,810 | 244,137 | 1,011,957 | 2,293,051 | 1.16 | won |
| `strlen/16777216/aligned` | 214,072 | 237,917 | 671,547 | 399,840 | 1.11 | won |
| `strchr/16777216/aligned` | 244,196 | 265,724 | 1,440,230 | 5,422,022 | 1.09 | won |
| `strcmp/16777216/aligned` | 596,466 | 713,721 | 4,843,035 | 5,215,093 | 1.20 | won |
| `strcpy/16777216/aligned` | 554,953 | 677,937 | 1,278,958 | 1,185,758 | 1.22 | won |
| `memcpy/67108864/aligned` | 2,322,947 | 3,585,603 | 2,062,994 | 3,454,035 | 0.89 | lost |
| `memmove/67108864/aligned` | 2,177,537 | 2,489,767 | 17,538,379 | 2,165,889 | 0.99 | level |
| `memset/67108864/aligned` | 826,680 | 855,302 | 839,952 | 2,220,924 | 1.02 | level |
| `memcmp/67108864/aligned` | 3,297,916 | 3,393,954 | 21,030,617 | 3,707,342 | 1.03 | level |
| `memchr/67108864/aligned` | 1,695,153 | 1,815,706 | 4,183,806 | 9,575,774 | 1.07 | won |
| `strlen/67108864/aligned` | 1,632,371 | 1,655,733 | 3,166,590 | 2,036,356 | 1.01 | level |
| `strchr/67108864/aligned` | 1,580,904 | 1,829,985 | 6,039,489 | 26,402,024 | 1.16 | won |
| `strcmp/67108864/aligned` | 3,355,544 | 3,361,522 | 17,855,685 | 18,107,441 | 1.00 | level |
| `strcpy/67108864/aligned` | 3,585,292 | 3,479,609 | 4,440,391 | 5,609,866 | 0.97 | level |
| `memcpy/1/unaligned` | 1.94 | 2.23 | 10.5 | 1.61 | 0.83 | lost |
| `memmove/1/unaligned` | 1.35 | 2.25 | 11.2 | 1.29 | 0.96 | level |
| `memset/1/unaligned` | 1.29 | 1.4 | 1.56 | 1.43 | 1.08 | won |
| `memcmp/1/unaligned` | 1.46 | 1.58 | 1.39 | 1.26 | 0.86 | lost |
| `memchr/1/unaligned` | 1.61 | 1.56 | 1.84 | 1.5 | 0.93 | lost |
| `strlen/1/unaligned` | 1.39 | 1.45 | 1.73 | 1.44 | 1.04 | level |
| `strchr/1/unaligned` | 1.62 | 1.09 | 2.51 | 1.34 | 0.67 | lost |
| `strcmp/1/unaligned` | 1.58 | 1.25 | 1.79 | 1 | 0.63 | lost |
| `strcpy/1/unaligned` | 1.54 | 1.82 | 2.55 | 1.29 | 0.84 | lost |
| `memcpy/8/unaligned` | 2 | 1.98 | 17.5 | 1.88 | 0.94 | lost |
| `memmove/8/unaligned` | 3.5 | 3.63 | 54.3 | 3.66 | 1.04 | level |
| `memset/8/unaligned` | 1.7 | 1.95 | 1.51 | 1.22 | 0.72 | lost |
| `memcmp/8/unaligned` | 1.38 | 1.48 | 2.8 | 1.4 | 1.01 | level |
| `memchr/8/unaligned` | 1.31 | 1.3 | 3.52 | 2.84 | 1.00 | level |
| `strlen/8/unaligned` | 1.47 | 1.42 | 2.8 | 1.38 | 0.94 | lost |
| `strchr/8/unaligned` | 1.58 | 1.64 | 4.09 | 3.34 | 1.04 | level |
| `strcmp/8/unaligned` | 1.49 | 1.3 | 2.3 | 2.77 | 0.87 | lost |
| `strcpy/8/unaligned` | 1.5 | 1.6 | 3.29 | 2.07 | 1.07 | won |
| `memcpy/16/unaligned` | 1.52 | 1.3 | 10.6 | 1.96 | 0.86 | lost |
| `memmove/16/unaligned` | 3.5 | 4.05 | 56.7 | 3.72 | 1.06 | won |
| `memset/16/unaligned` | 1.43 | 1.3 | 1.51 | 1.24 | 0.87 | lost |
| `memcmp/16/unaligned` | 1.48 | 1.55 | 6.3 | 1.49 | 1.00 | level |
| `memchr/16/unaligned` | 1.47 | 1.82 | 7.45 | 3.2 | 1.24 | won |
| `strlen/16/unaligned` | 1.41 | 1.44 | 3.01 | 1.25 | 0.89 | lost |
| `strchr/16/unaligned` | 1.78 | 1.11 | 4.39 | 5.49 | 0.62 | lost |
| `strcmp/16/unaligned` | 1.6 | 1.31 | 3.53 | 3.93 | 0.82 | lost |
| `strcpy/16/unaligned` | 1.89 | 2.02 | 4.3 | 1.9 | 1.00 | level |
| `memcpy/31/unaligned` | 1.46 | 1.27 | 10 | 1.55 | 0.87 | lost |
| `memmove/31/unaligned` | 3.92 | 3.87 | 63.4 | 3.73 | 0.95 | level |
| `memset/31/unaligned` | 1.41 | 1.34 | 1.74 | 2 | 0.95 | lost |
| `memcmp/31/unaligned` | 1.5 | 1.57 | 8.99 | 2.25 | 1.05 | level |
| `memchr/31/unaligned` | 1.31 | 1.83 | 3.91 | 4.78 | 1.39 | won |
| `strlen/31/unaligned` | 1.44 | 1.45 | 3.16 | 1.75 | 1.00 | level |
| `strchr/31/unaligned` | 1.56 | 1.03 | 4.76 | 9.64 | 0.66 | lost |
| `strcmp/31/unaligned` | 1.6 | 1.3 | 6.47 | 7.52 | 0.81 | lost |
| `strcpy/31/unaligned` | 1.36 | 1.46 | 8.06 | 1.93 | 1.07 | won |
| `memcpy/64/unaligned` | 1.96 | 1.37 | 11 | 1.5 | 0.70 | lost |
| `memmove/64/unaligned` | 1.87 | 1.48 | 11 | 1.5 | 0.79 | lost |
| `memset/64/unaligned` | 1.25 | 1.08 | 2.88 | 1.84 | 0.87 | lost |
| `memcmp/64/unaligned` | 1.25 | 1.41 | 17.1 | 3.09 | 1.13 | won |
| `memchr/64/unaligned` | 1.74 | 1.36 | 5.93 | 8.95 | 0.78 | lost |
| `strlen/64/unaligned` | 1.26 | 1.31 | 4.24 | 1.75 | 1.05 | level |
| `strchr/64/unaligned` | 1.82 | 1.66 | 7.22 | 17.6 | 0.91 | lost |
| `strcmp/64/unaligned` | 1.54 | 1.78 | 14.2 | 16.6 | 1.16 | won |
| `strcpy/64/unaligned` | 1.96 | 1.76 | 16.4 | 4.67 | 0.90 | lost |
| `memcpy/100/unaligned` | 1.36 | 1.48 | 7.49 | 2.24 | 1.09 | won |
| `memmove/100/unaligned` | 4.37 | 4.01 | 77.5 | 3.83 | 0.88 | lost |
| `memset/100/unaligned` | 1.28 | 1.25 | 2.89 | 1.98 | 0.97 | level |
| `memcmp/100/unaligned` | 1.75 | 1.76 | 27.5 | 6.43 | 1.01 | level |
| `memchr/100/unaligned` | 1.9 | 1.51 | 7.44 | 16.4 | 0.80 | lost |
| `strlen/100/unaligned` | 1.3 | 1.78 | 5.06 | 2.3 | 1.37 | won |
| `strchr/100/unaligned` | 2.06 | 2.08 | 9.6 | 35.2 | 1.01 | level |
| `strcmp/100/unaligned` | 2.82 | 1.73 | 23.7 | 26.5 | 0.61 | lost |
| `strcpy/100/unaligned` | 2.1 | 1.97 | 25.4 | 4.81 | 0.94 | lost |
| `memcpy/256/unaligned` | 2.84 | 2.65 | 10.5 | 8.5 | 0.93 | lost |
| `memmove/256/unaligned` | 2.73 | 2.47 | 122 | 6.02 | 0.90 | lost |
| `memset/256/unaligned` | 1.8 | 2.03 | 13.3 | 2.83 | 1.13 | won |
| `memcmp/256/unaligned` | 4.45 | 3.22 | 92 | 7.02 | 0.72 | lost |
| `memchr/256/unaligned` | 5.16 | 2.5 | 17.1 | 31.4 | 0.48 | lost |
| `strlen/256/unaligned` | 3.57 | 2.67 | 11.3 | 4.8 | 0.75 | lost |
| `strchr/256/unaligned` | 3.56 | 3.4 | 23.3 | 84.7 | 0.95 | level |
| `strcmp/256/unaligned` | 4.31 | 4.43 | 73 | 91.6 | 1.03 | level |
| `strcpy/256/unaligned` | 3.41 | 3.34 | 75.4 | 7.99 | 0.98 | level |
| `memcpy/1000/unaligned` | 8.32 | 7.88 | 22.2 | 15.2 | 0.95 | lost |
| `memmove/1000/unaligned` | 7.5 | 6.92 | 308 | 15.6 | 0.92 | lost |
| `memset/1000/unaligned` | 4.79 | 5.19 | 15.5 | 9.21 | 1.08 | won |
| `memcmp/1000/unaligned` | 10.9 | 11 | 276 | 34.1 | 1.01 | level |
| `memchr/1000/unaligned` | 5.23 | 4.75 | 60.3 | 130 | 0.91 | lost |
| `strlen/1000/unaligned` | 5.08 | 4.81 | 40.5 | 17.2 | 0.95 | lost |
| `strchr/1000/unaligned` | 8.06 | 8.14 | 76.7 | 288 | 1.01 | level |
| `strcmp/1000/unaligned` | 11.9 | 11 | 265 | 266 | 0.92 | lost |
| `strcpy/1000/unaligned` | 8.92 | 8.46 | 265 | 28.3 | 0.95 | lost |
| `memcpy/4096/unaligned` | 30.1 | 27 | 39.1 | 47.9 | 0.90 | lost |
| `memmove/4096/unaligned` | 23.9 | 24.3 | 1,108 | 47 | 1.02 | level |
| `memset/4096/unaligned` | 23.7 | 22.9 | 32.4 | 38.7 | 0.97 | level |
| `memcmp/4096/unaligned` | 41.9 | 43.7 | 1,059 | 137 | 1.04 | level |
| `memchr/4096/unaligned` | 17.5 | 21.1 | 251 | 486 | 1.21 | won |
| `strlen/4096/unaligned` | 19.2 | 17 | 181 | 79.4 | 0.89 | lost |
| `strchr/4096/unaligned` | 31.1 | 28.1 | 324 | 2,398 | 0.91 | lost |
| `strcmp/4096/unaligned` | 48.1 | 43.7 | 1,096 | 1,206 | 0.91 | lost |
| `strcpy/4096/unaligned` | 37.5 | 41.5 | 1,199 | 146 | 1.11 | won |
| `memcpy/65536/unaligned` | 530 | 721 | 584 | 992 | 1.10 | won |
| `memmove/65536/unaligned` | 509 | 490 | 18,468 | 873 | 0.96 | level |
| `memset/65536/unaligned` | 351 | 349 | 554 | 604 | 0.99 | level |
| `memcmp/65536/unaligned` | 724 | 667 | 23,652 | 2,269 | 0.92 | lost |
| `memchr/65536/unaligned` | 394 | 355 | 4,427 | 9,508 | 0.90 | lost |
| `strlen/65536/unaligned` | 374 | 385 | 2,626 | 1,376 | 1.03 | level |
| `strchr/65536/unaligned` | 484 | 543 | 5,006 | 38,603 | 1.12 | won |
| `strcmp/65536/unaligned` | 811 | 768 | 16,442 | 20,400 | 0.95 | lost |
| `strcpy/65536/unaligned` | 714 | 738 | 16,664 | 2,312 | 1.03 | level |
| `memcpy/1048576/unaligned` | 16,120 | 19,529 | 16,430 | 21,083 | 1.02 | level |
| `memmove/1048576/unaligned` | 8,259 | 8,778 | 282,274 | 15,834 | 1.06 | won |
| `memset/1048576/unaligned` | 6,991 | 8,244 | 8,569 | 10,495 | 1.18 | won |
| `memcmp/1048576/unaligned` | 19,671 | 19,889 | 275,444 | 41,126 | 1.01 | level |
| `memchr/1048576/unaligned` | 7,910 | 8,738 | 73,009 | 147,839 | 1.10 | won |
| `strlen/1048576/unaligned` | 9,026 | 8,882 | 42,593 | 17,609 | 0.98 | level |
| `strchr/1048576/unaligned` | 9,591 | 10,928 | 87,003 | 339,310 | 1.14 | won |
| `strcmp/1048576/unaligned` | 21,067 | 20,213 | 280,006 | 270,977 | 0.96 | level |
| `strcpy/1048576/unaligned` | 20,046 | 19,506 | 290,226 | 37,932 | 0.97 | level |
| `memcpy/16777216/unaligned` | 439,660 | 584,918 | 431,457 | 618,879 | 0.98 | level |
| `memmove/16777216/unaligned` | 270,315 | 258,499 | 4,804,176 | 270,627 | 0.96 | level |
| `memset/16777216/unaligned` | 150,902 | 204,868 | 133,910 | 224,176 | 0.89 | lost |
| `memcmp/16777216/unaligned` | 510,346 | 659,410 | 4,515,413 | 720,782 | 1.29 | won |
| `memchr/16777216/unaligned` | 217,566 | 235,944 | 1,190,826 | 2,106,039 | 1.08 | won |
| `strlen/16777216/unaligned` | 221,092 | 215,594 | 728,243 | 387,010 | 0.98 | level |
| `strchr/16777216/unaligned` | 226,204 | 249,359 | 1,512,110 | 5,664,737 | 1.10 | won |
| `strcmp/16777216/unaligned` | 624,568 | 615,885 | 5,268,313 | 4,593,636 | 0.99 | level |
| `strcpy/16777216/unaligned` | 533,291 | 553,081 | 4,442,533 | 1,202,253 | 1.04 | level |
| `memcpy/67108864/unaligned` | 2,352,543 | 2,918,107 | 2,461,776 | 3,458,507 | 1.05 | level |
| `memmove/67108864/unaligned` | 2,134,611 | 2,129,825 | 17,814,603 | 2,265,090 | 1.00 | level |
| `memset/67108864/unaligned` | 846,160 | 825,849 | 827,482 | 2,092,428 | 0.98 | level |
| `memcmp/67108864/unaligned` | 3,344,998 | 3,379,149 | 17,919,550 | 3,490,230 | 1.01 | level |
| `memchr/67108864/unaligned` | 1,679,550 | 1,800,042 | 4,099,991 | 8,464,627 | 1.07 | won |
| `strlen/67108864/unaligned` | 1,572,028 | 1,656,604 | 2,903,575 | 2,059,370 | 1.05 | won |
| `strchr/67108864/unaligned` | 1,661,041 | 1,817,199 | 5,642,714 | 18,631,908 | 1.09 | won |
| `strcmp/67108864/unaligned` | 3,149,970 | 3,311,377 | 19,347,211 | 17,903,243 | 1.05 | won |
| `strcpy/67108864/unaligned` | 3,764,156 | 3,460,741 | 19,736,145 | 5,639,430 | 0.92 | lost |
| `memcpy/mixed` | 1.44 | 2.35 | 17.1 | 3.54 | 1.63 | won |
| `memset/mixed` | 1.45 | 2.06 | 2.55 | 2.17 | 1.42 | won |
| `strlen/mixed` | 1.06 | 1.44 | 2.37 | 1.12 | 1.06 | won |
| `strcmp/mixed` | 1.49 | 1.82 | 3.72 | 4.21 | 1.22 | won |
| `strstr/70/found` | 4.41 | 6.86 | 5.84 | 17.4 | 1.33 | won |
| `strstr/64K/missing` | 3,224 | 6,228 | 13,059 | 26,963 | 1.93 | won |
| `strstr/20K/hostile` | 758 | 77,420 | 23,351 | 701,222 | 30.81 | won |

## strings, plain: 100 won, 68 level, 73 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 1.51 | 2.1 | 11.3 | 1.32 | 0.88 | lost |
| `memmove/1/aligned` | 1.61 | 1.67 | 12 | 1.87 | 1.03 | level |
| `memset/1/aligned` | 1.6 | 1.63 | 1.53 | 1.43 | 0.89 | lost |
| `memcmp/1/aligned` | 1.51 | 1.81 | 2.19 | 1.92 | 1.20 | won |
| `memchr/1/aligned` | 1.25 | 1.99 | 2.29 | 1.55 | 1.24 | won |
| `strlen/1/aligned` | 1.49 | 1.55 | 1.43 | 1.41 | 0.95 | level |
| `strchr/1/aligned` | 1.53 | 1.83 | 3.78 | 1.9 | 1.20 | won |
| `strcmp/1/aligned` | 1.61 | 1.62 | 2.01 | 1.87 | 1.01 | level |
| `strcpy/1/aligned` | 1.56 | 1.5 | 3.98 | 2.45 | 0.96 | level |
| `memcpy/8/aligned` | 1.51 | 1.01 | 4.9 | 2.02 | 0.67 | lost |
| `memmove/8/aligned` | 3.6 | 3.52 | 54.8 | 3.74 | 0.98 | level |
| `memset/8/aligned` | 1.65 | 1.78 | 1.5 | 1.54 | 0.91 | lost |
| `memcmp/8/aligned` | 1.82 | 1.28 | 2.76 | 2.1 | 0.70 | lost |
| `memchr/8/aligned` | 2 | 1.54 | 1.87 | 2.34 | 0.77 | lost |
| `strlen/8/aligned` | 1.04 | 1.52 | 1.89 | 1.43 | 1.37 | won |
| `strchr/8/aligned` | 1.54 | 1.28 | 2.99 | 5.43 | 0.83 | lost |
| `strcmp/8/aligned` | 1.55 | 1.5 | 4.48 | 4.91 | 0.97 | level |
| `strcpy/8/aligned` | 1.55 | 1.7 | 2.67 | 3.51 | 1.10 | won |
| `memcpy/16/aligned` | 1.22 | 1.44 | 4.97 | 2.68 | 1.18 | won |
| `memmove/16/aligned` | 3.6 | 3.86 | 57.4 | 3.78 | 1.05 | level |
| `memset/16/aligned` | 1.54 | 1.43 | 1.55 | 2 | 0.93 | lost |
| `memcmp/16/aligned` | 1.31 | 1.49 | 4.54 | 1.76 | 1.13 | won |
| `memchr/16/aligned` | 1.4 | 1.31 | 1.9 | 2.59 | 0.93 | lost |
| `strlen/16/aligned` | 1.67 | 1.3 | 1.55 | 1.96 | 0.78 | lost |
| `strchr/16/aligned` | 2.1 | 1.79 | 2.89 | 5.64 | 0.85 | lost |
| `strcmp/16/aligned` | 1.31 | 1.93 | 5.78 | 5.35 | 1.47 | won |
| `strcpy/16/aligned` | 1.37 | 2.08 | 2.84 | 2.17 | 1.51 | won |
| `memcpy/31/aligned` | 1.56 | 1.43 | 10.4 | 2 | 0.92 | lost |
| `memmove/31/aligned` | 3.81 | 3.81 | 60.9 | 3.75 | 0.98 | level |
| `memset/31/aligned` | 1.54 | 1.43 | 1.98 | 2.01 | 0.92 | lost |
| `memcmp/31/aligned` | 1.8 | 1.26 | 8.93 | 2.25 | 0.70 | lost |
| `memchr/31/aligned` | 1.54 | 1.85 | 4.67 | 4.65 | 1.20 | won |
| `strlen/31/aligned` | 1.31 | 1.5 | 3.35 | 1.26 | 0.96 | level |
| `strchr/31/aligned` | 1.84 | 1.76 | 6.84 | 9.54 | 0.96 | level |
| `strcmp/31/aligned` | 1.31 | 1.94 | 11.9 | 12.3 | 1.49 | won |
| `strcpy/31/aligned` | 1.9 | 3.9 | 4.79 | 3.86 | 2.03 | won |
| `memcpy/64/aligned` | 1.3 | 1.3 | 5.49 | 2.16 | 0.99 | level |
| `memmove/64/aligned` | 1.82 | 1.25 | 5.56 | 2.99 | 0.68 | lost |
| `memset/64/aligned` | 1.33 | 1.5 | 3.05 | 2.27 | 1.12 | won |
| `memcmp/64/aligned` | 1.35 | 1.29 | 27.2 | 2.85 | 0.96 | level |
| `memchr/64/aligned` | 1.61 | 1.56 | 6.61 | 8.47 | 0.97 | level |
| `strlen/64/aligned` | 1.35 | 2.25 | 3.17 | 2.1 | 1.56 | won |
| `strchr/64/aligned` | 2.07 | 3.05 | 6.83 | 18.1 | 1.47 | won |
| `strcmp/64/aligned` | 3.31 | 4.08 | 17.9 | 22.8 | 1.23 | won |
| `strcpy/64/aligned` | 2.07 | 3.94 | 4.2 | 3.53 | 1.70 | won |
| `memcpy/100/aligned` | 2.07 | 2.69 | 8.35 | 2 | 0.97 | level |
| `memmove/100/aligned` | 4.32 | 5.08 | 81.8 | 4.12 | 0.95 | level |
| `memset/100/aligned` | 2.11 | 1.87 | 2.84 | 2.36 | 0.89 | lost |
| `memcmp/100/aligned` | 2.36 | 2.35 | 26.2 | 3.84 | 1.00 | level |
| `memchr/100/aligned` | 2.65 | 2.16 | 7.11 | 12.6 | 0.82 | lost |
| `strlen/100/aligned` | 1.91 | 2.23 | 6.08 | 2.33 | 1.17 | won |
| `strchr/100/aligned` | 5.46 | 3.13 | 9.31 | 27.3 | 0.57 | lost |
| `strcmp/100/aligned` | 4.19 | 5.74 | 23.6 | 26.8 | 1.37 | won |
| `strcpy/100/aligned` | 2.42 | 6.56 | 7.86 | 7.43 | 2.71 | won |
| `memcpy/256/aligned` | 3.77 | 3.27 | 12.6 | 8.51 | 0.87 | lost |
| `memmove/256/aligned` | 4.69 | 4.09 | 130 | 7.09 | 0.87 | lost |
| `memset/256/aligned` | 2.34 | 2.32 | 11.8 | 5.27 | 0.99 | level |
| `memcmp/256/aligned` | 4.88 | 4.24 | 124 | 9.47 | 0.87 | lost |
| `memchr/256/aligned` | 5.12 | 3.52 | 15.6 | 31.7 | 0.69 | lost |
| `strlen/256/aligned` | 4.05 | 3.5 | 11.1 | 4.46 | 0.87 | lost |
| `strchr/256/aligned` | 6.8 | 5.43 | 20.7 | 83.9 | 0.80 | lost |
| `strcmp/256/aligned` | 8.45 | 13.4 | 73.7 | 79.7 | 1.58 | won |
| `strcpy/256/aligned` | 4.99 | 14 | 14.6 | 12.7 | 2.54 | won |
| `memcpy/1000/aligned` | 12.3 | 12.3 | 16.3 | 12.9 | 1.00 | level |
| `memmove/1000/aligned` | 12.3 | 12 | 342 | 12.7 | 0.97 | level |
| `memset/1000/aligned` | 8.51 | 8.36 | 14.8 | 9.24 | 0.98 | level |
| `memcmp/1000/aligned` | 17.6 | 16.4 | 402 | 30.8 | 0.93 | lost |
| `memchr/1000/aligned` | 10.8 | 9.35 | 58.2 | 128 | 0.87 | lost |
| `strlen/1000/aligned` | 9.87 | 8.88 | 42 | 16.7 | 0.90 | lost |
| `strchr/1000/aligned` | 19.5 | 16.5 | 76.5 | 570 | 0.84 | lost |
| `strcmp/1000/aligned` | 26.1 | 49.8 | 264 | 306 | 1.91 | won |
| `strcpy/1000/aligned` | 18.7 | 53.9 | 51.7 | 34.8 | 1.86 | won |
| `memcpy/4096/aligned` | 39.1 | 50.2 | 30.2 | 52.9 | 0.77 | lost |
| `memmove/4096/aligned` | 52.4 | 48.3 | 1,139 | 52.1 | 0.92 | lost |
| `memset/4096/aligned` | 36.8 | 33.7 | 38.8 | 37.2 | 0.92 | lost |
| `memcmp/4096/aligned` | 69.8 | 73.5 | 1,576 | 170 | 1.05 | won |
| `memchr/4096/aligned` | 44.9 | 44.2 | 264 | 628 | 0.99 | level |
| `strlen/4096/aligned` | 39.3 | 37.3 | 190 | 95.8 | 0.95 | lost |
| `strchr/4096/aligned` | 62.4 | 66.2 | 345 | 1,312 | 1.06 | won |
| `strcmp/4096/aligned` | 101 | 197 | 1,063 | 1,066 | 1.94 | won |
| `strcpy/4096/aligned` | 65.5 | 217 | 226 | 127 | 1.94 | won |
| `memcpy/65536/aligned` | 563 | 885 | 555 | 922 | 0.99 | level |
| `memmove/65536/aligned` | 759 | 755 | 17,504 | 877 | 0.99 | level |
| `memset/65536/aligned` | 419 | 516 | 467 | 572 | 1.11 | won |
| `memcmp/65536/aligned` | 1,116 | 1,298 | 16,685 | 2,156 | 1.16 | won |
| `memchr/65536/aligned` | 585 | 569 | 3,826 | 7,824 | 0.97 | level |
| `strlen/65536/aligned` | 621 | 553 | 2,605 | 1,120 | 0.89 | lost |
| `strchr/65536/aligned` | 1,206 | 1,058 | 5,366 | 20,414 | 0.88 | lost |
| `strcmp/65536/aligned` | 1,812 | 3,220 | 16,617 | 17,229 | 1.78 | won |
| `strcpy/65536/aligned` | 1,103 | 4,070 | 4,102 | 2,004 | 1.82 | won |
| `memcpy/1048576/aligned` | 16,503 | 17,044 | 16,075 | 19,353 | 0.97 | level |
| `memmove/1048576/aligned` | 12,232 | 12,063 | 273,170 | 12,709 | 0.99 | level |
| `memset/1048576/aligned` | 8,743 | 8,677 | 6,657 | 10,290 | 0.76 | lost |
| `memcmp/1048576/aligned` | 21,719 | 23,707 | 273,144 | 36,852 | 1.09 | won |
| `memchr/1048576/aligned` | 10,585 | 13,733 | 65,170 | 130,616 | 1.30 | won |
| `strlen/1048576/aligned` | 9,561 | 10,021 | 42,844 | 17,875 | 1.05 | level |
| `strchr/1048576/aligned` | 15,030 | 17,283 | 81,957 | 277,190 | 1.15 | won |
| `strcmp/1048576/aligned` | 26,744 | 54,343 | 297,346 | 281,202 | 2.03 | won |
| `strcpy/1048576/aligned` | 20,810 | 77,783 | 62,606 | 38,567 | 1.85 | won |
| `memcpy/16777216/aligned` | 445,918 | 373,691 | 421,133 | 618,988 | 0.84 | lost |
| `memmove/16777216/aligned` | 312,518 | 243,256 | 4,547,742 | 301,321 | 0.78 | lost |
| `memset/16777216/aligned` | 150,652 | 201,016 | 145,242 | 228,633 | 0.96 | level |
| `memcmp/16777216/aligned` | 742,464 | 657,477 | 4,407,562 | 832,429 | 0.89 | lost |
| `memchr/16777216/aligned` | 307,101 | 267,221 | 992,959 | 2,130,547 | 0.87 | lost |
| `strlen/16777216/aligned` | 262,214 | 243,656 | 694,492 | 378,437 | 0.93 | lost |
| `strchr/16777216/aligned` | 350,191 | 336,169 | 1,415,153 | 6,439,779 | 0.96 | level |
| `strcmp/16777216/aligned` | 709,124 | 998,127 | 4,466,730 | 5,074,229 | 1.41 | won |
| `strcpy/16777216/aligned` | 635,834 | 1,170,946 | 1,041,354 | 1,192,409 | 1.64 | won |
| `memcpy/67108864/aligned` | 2,434,512 | 2,269,184 | 2,205,911 | 3,537,136 | 0.91 | lost |
| `memmove/67108864/aligned` | 2,123,468 | 2,324,240 | 19,734,914 | 2,050,286 | 0.97 | level |
| `memset/67108864/aligned` | 830,234 | 844,848 | 832,539 | 2,037,769 | 1.00 | level |
| `memcmp/67108864/aligned` | 3,232,429 | 3,290,610 | 19,865,408 | 3,463,575 | 1.02 | level |
| `memchr/67108864/aligned` | 1,902,194 | 1,966,032 | 4,499,654 | 8,221,894 | 1.03 | level |
| `strlen/67108864/aligned` | 1,693,930 | 1,700,764 | 2,995,263 | 1,939,619 | 1.00 | level |
| `strchr/67108864/aligned` | 1,835,423 | 1,915,256 | 5,768,102 | 29,730,917 | 1.04 | level |
| `strcmp/67108864/aligned` | 3,279,810 | 4,086,306 | 19,884,788 | 18,255,646 | 1.25 | won |
| `strcpy/67108864/aligned` | 3,404,527 | 4,893,059 | 4,534,808 | 5,544,377 | 1.33 | won |
| `memcpy/1/unaligned` | 1.56 | 1.77 | 10.5 | 1.28 | 0.82 | lost |
| `memmove/1/unaligned` | 1.58 | 1.9 | 10.7 | 1.38 | 0.88 | lost |
| `memset/1/unaligned` | 1.49 | 1.04 | 1.62 | 1.27 | 0.70 | lost |
| `memcmp/1/unaligned` | 1.05 | 1.74 | 1.8 | 1.46 | 1.39 | won |
| `memchr/1/unaligned` | 1.32 | 1.58 | 1.76 | 1.52 | 1.15 | won |
| `strlen/1/unaligned` | 1.44 | 1.58 | 1.8 | 1.45 | 1.01 | level |
| `strchr/1/unaligned` | 1.51 | 1.49 | 2.61 | 1.56 | 0.99 | level |
| `strcmp/1/unaligned` | 1.5 | 1.54 | 1.9 | 1.53 | 1.02 | level |
| `strcpy/1/unaligned` | 1.5 | 1.56 | 2.99 | 1.3 | 0.87 | lost |
| `memcpy/8/unaligned` | 1.5 | 1.5 | 18.4 | 1.28 | 0.86 | lost |
| `memmove/8/unaligned` | 3.6 | 3.47 | 55.9 | 3.61 | 0.96 | level |
| `memset/8/unaligned` | 1.5 | 1.99 | 1.27 | 1.1 | 0.74 | lost |
| `memcmp/8/unaligned` | 1.75 | 1.62 | 3.09 | 1.28 | 0.73 | lost |
| `memchr/8/unaligned` | 1.28 | 1.88 | 6.46 | 2.27 | 1.46 | won |
| `strlen/8/unaligned` | 1.44 | 1.52 | 2.76 | 1.26 | 0.88 | lost |
| `strchr/8/unaligned` | 1.5 | 1.54 | 4.03 | 3.29 | 1.03 | level |
| `strcmp/8/unaligned` | 1.84 | 1.5 | 2.26 | 2.39 | 0.81 | lost |
| `strcpy/8/unaligned` | 1.62 | 2.73 | 3.31 | 2.28 | 1.41 | won |
| `memcpy/16/unaligned` | 1.56 | 1.62 | 12.1 | 1.51 | 0.97 | level |
| `memmove/16/unaligned` | 3.67 | 3.92 | 58.2 | 3.77 | 1.03 | level |
| `memset/16/unaligned` | 1.63 | 1.44 | 1.62 | 1.26 | 0.77 | lost |
| `memcmp/16/unaligned` | 1.26 | 1.04 | 4.9 | 2.06 | 0.82 | lost |
| `memchr/16/unaligned` | 1.38 | 1.84 | 4.56 | 4.35 | 1.34 | won |
| `strlen/16/unaligned` | 1.31 | 1.81 | 3.01 | 1.87 | 1.39 | won |
| `strchr/16/unaligned` | 1.84 | 3.01 | 5.38 | 5.61 | 1.64 | won |
| `strcmp/16/unaligned` | 1.27 | 2.62 | 3.33 | 3.9 | 2.06 | won |
| `strcpy/16/unaligned` | 1.33 | 3.04 | 4.48 | 1.91 | 1.44 | won |
| `memcpy/31/unaligned` | 1.31 | 1.5 | 9.98 | 1.51 | 1.15 | won |
| `memmove/31/unaligned` | 3.78 | 3.93 | 60.4 | 3.79 | 1.00 | level |
| `memset/31/unaligned` | 1.5 | 1.44 | 1.66 | 1.55 | 0.96 | level |
| `memcmp/31/unaligned` | 1.25 | 1.91 | 9.47 | 2.41 | 1.53 | won |
| `memchr/31/unaligned` | 1.55 | 2.3 | 3.77 | 5.55 | 1.48 | won |
| `strlen/31/unaligned` | 1.28 | 1.34 | 3.35 | 2.31 | 1.04 | level |
| `strchr/31/unaligned` | 1.71 | 1.79 | 4.84 | 19.4 | 1.04 | level |
| `strcmp/31/unaligned` | 1.29 | 3.08 | 6.63 | 7.64 | 2.39 | won |
| `strcpy/31/unaligned` | 1.38 | 4.2 | 8.35 | 2.2 | 1.59 | won |
| `memcpy/64/unaligned` | 1.86 | 1.34 | 11.1 | 2.78 | 0.72 | lost |
| `memmove/64/unaligned` | 1.29 | 1.51 | 10.8 | 1.87 | 1.17 | won |
| `memset/64/unaligned` | 1.71 | 1.63 | 2.88 | 2.53 | 0.95 | level |
| `memcmp/64/unaligned` | 1.71 | 1.29 | 17.4 | 3.05 | 0.75 | lost |
| `memchr/64/unaligned` | 1.95 | 1.65 | 5.94 | 10.7 | 0.84 | lost |
| `strlen/64/unaligned` | 1.34 | 2.22 | 4.42 | 1.77 | 1.32 | won |
| `strchr/64/unaligned` | 2.08 | 4.95 | 10.3 | 17.9 | 2.38 | won |
| `strcmp/64/unaligned` | 3.58 | 4.65 | 22.5 | 16.1 | 1.30 | won |
| `strcpy/64/unaligned` | 1.78 | 7.08 | 18 | 3.34 | 1.87 | won |
| `memcpy/100/unaligned` | 2.02 | 3.05 | 7.67 | 4.02 | 1.51 | won |
| `memmove/100/unaligned` | 4.02 | 5.46 | 79 | 3.83 | 0.95 | level |
| `memset/100/unaligned` | 1.89 | 1.5 | 2.89 | 2.05 | 0.79 | lost |
| `memcmp/100/unaligned` | 2.69 | 2.51 | 41.4 | 3.62 | 0.93 | lost |
| `memchr/100/unaligned` | 2.52 | 2.23 | 7.56 | 13.6 | 0.89 | lost |
| `strlen/100/unaligned` | 1.56 | 2.52 | 5.02 | 2.4 | 1.54 | won |
| `strchr/100/unaligned` | 3.96 | 3.01 | 9.27 | 27.1 | 0.76 | lost |
| `strcmp/100/unaligned` | 4.78 | 7.32 | 23.6 | 25.1 | 1.53 | won |
| `strcpy/100/unaligned` | 2.89 | 7.59 | 28 | 4.06 | 1.40 | won |
| `memcpy/256/unaligned` | 4.83 | 6 | 10.8 | 5.37 | 1.11 | won |
| `memmove/256/unaligned` | 6.39 | 5.89 | 123 | 6.12 | 0.92 | lost |
| `memset/256/unaligned` | 2.99 | 2.88 | 13.8 | 2.77 | 0.93 | lost |
| `memcmp/256/unaligned` | 5.21 | 5.35 | 124 | 7.21 | 1.03 | level |
| `memchr/256/unaligned` | 4.71 | 4.03 | 24.5 | 33.1 | 0.85 | lost |
| `strlen/256/unaligned` | 3.58 | 3.63 | 17.2 | 4.77 | 1.01 | level |
| `strchr/256/unaligned` | 5.47 | 5.31 | 29.8 | 113 | 0.97 | level |
| `strcmp/256/unaligned` | 8.49 | 13.5 | 89.8 | 74.4 | 1.59 | won |
| `strcpy/256/unaligned` | 4.6 | 16.1 | 98.7 | 8.25 | 1.79 | won |
| `memcpy/1000/unaligned` | 12.5 | 16.8 | 25 | 15.1 | 1.21 | won |
| `memmove/1000/unaligned` | 12.1 | 12.4 | 371 | 12.3 | 1.02 | level |
| `memset/1000/unaligned` | 8.68 | 8.39 | 17.2 | 9.01 | 0.97 | level |
| `memcmp/1000/unaligned` | 20.1 | 18.3 | 422 | 32.5 | 0.91 | lost |
| `memchr/1000/unaligned` | 9.31 | 10.6 | 74.3 | 130 | 1.13 | won |
| `strlen/1000/unaligned` | 10.5 | 9.07 | 42.3 | 16.2 | 0.87 | lost |
| `strchr/1000/unaligned` | 19.9 | 16.1 | 95.3 | 290 | 0.81 | lost |
| `strcmp/1000/unaligned` | 27.9 | 51.7 | 311 | 263 | 1.86 | won |
| `strcpy/1000/unaligned` | 15.7 | 56.3 | 270 | 26.9 | 1.71 | won |
| `memcpy/4096/unaligned` | 31.6 | 67.7 | 42 | 49.5 | 1.33 | won |
| `memmove/4096/unaligned` | 48.2 | 47.4 | 1,132 | 47.2 | 0.98 | level |
| `memset/4096/unaligned` | 42.6 | 38.3 | 31.1 | 39.2 | 0.73 | lost |
| `memcmp/4096/unaligned` | 80.3 | 72.9 | 1,416 | 140 | 0.91 | lost |
| `memchr/4096/unaligned` | 33.8 | 34 | 263 | 494 | 1.01 | level |
| `strlen/4096/unaligned` | 33.5 | 38.3 | 185 | 79.3 | 1.14 | won |
| `strchr/4096/unaligned` | 59.9 | 79.5 | 383 | 1,112 | 1.33 | won |
| `strcmp/4096/unaligned` | 111 | 227 | 1,248 | 1,042 | 2.05 | won |
| `strcpy/4096/unaligned` | 71.5 | 225 | 1,369 | 121 | 1.70 | won |
| `memcpy/65536/unaligned` | 534 | 1,146 | 597 | 878 | 1.12 | won |
| `memmove/65536/unaligned` | 773 | 743 | 19,562 | 816 | 0.96 | level |
| `memset/65536/unaligned` | 419 | 521 | 414 | 550 | 0.99 | level |
| `memcmp/65536/unaligned` | 1,300 | 1,519 | 26,444 | 2,183 | 1.17 | won |
| `memchr/65536/unaligned` | 584 | 592 | 3,907 | 7,729 | 1.01 | level |
| `strlen/65536/unaligned` | 556 | 598 | 2,667 | 1,054 | 1.07 | won |
| `strchr/65536/unaligned` | 989 | 1,062 | 6,132 | 16,864 | 1.07 | won |
| `strcmp/65536/unaligned` | 1,835 | 3,290 | 20,300 | 17,877 | 1.79 | won |
| `strcpy/65536/unaligned` | 1,119 | 4,573 | 21,546 | 1,893 | 1.69 | won |
| `memcpy/1048576/unaligned` | 16,611 | 19,724 | 16,318 | 18,869 | 0.98 | level |
| `memmove/1048576/unaligned` | 12,612 | 12,472 | 305,113 | 12,757 | 0.99 | level |
| `memset/1048576/unaligned` | 6,850 | 9,103 | 8,864 | 9,453 | 1.29 | won |
| `memcmp/1048576/unaligned` | 23,785 | 27,129 | 351,702 | 37,688 | 1.14 | won |
| `memchr/1048576/unaligned` | 10,147 | 10,745 | 65,115 | 131,147 | 1.06 | won |
| `strlen/1048576/unaligned` | 9,946 | 10,277 | 43,148 | 20,069 | 1.03 | level |
| `strchr/1048576/unaligned` | 15,554 | 17,848 | 86,460 | 275,693 | 1.15 | won |
| `strcmp/1048576/unaligned` | 30,841 | 52,431 | 302,604 | 267,080 | 1.70 | won |
| `strcpy/1048576/unaligned` | 20,610 | 74,270 | 285,048 | 36,836 | 1.79 | won |
| `memcpy/16777216/unaligned` | 420,321 | 398,838 | 404,056 | 619,299 | 0.95 | lost |
| `memmove/16777216/unaligned` | 316,174 | 315,153 | 5,169,831 | 251,106 | 0.79 | lost |
| `memset/16777216/unaligned` | 152,332 | 201,298 | 149,129 | 237,496 | 0.98 | level |
| `memcmp/16777216/unaligned` | 606,309 | 673,610 | 5,668,719 | 704,117 | 1.11 | won |
| `memchr/16777216/unaligned` | 294,222 | 304,987 | 1,210,617 | 2,177,486 | 1.04 | level |
| `strlen/16777216/unaligned` | 230,235 | 244,272 | 789,294 | 386,701 | 1.06 | won |
| `strchr/16777216/unaligned` | 329,234 | 327,681 | 1,465,088 | 6,740,010 | 1.00 | level |
| `strcmp/16777216/unaligned` | 851,617 | 1,020,550 | 4,504,748 | 4,329,283 | 1.20 | won |
| `strcpy/16777216/unaligned` | 604,677 | 1,253,911 | 4,465,168 | 1,051,096 | 1.74 | won |
| `memcpy/67108864/unaligned` | 2,347,885 | 2,234,141 | 2,490,987 | 3,530,816 | 0.95 | level |
| `memmove/67108864/unaligned` | 2,315,627 | 2,151,648 | 18,414,712 | 2,174,863 | 0.93 | lost |
| `memset/67108864/unaligned` | 820,022 | 839,840 | 814,242 | 2,024,819 | 0.99 | level |
| `memcmp/67108864/unaligned` | 3,335,673 | 3,390,736 | 18,212,429 | 3,477,451 | 1.02 | level |
| `memchr/67108864/unaligned` | 1,936,927 | 1,709,484 | 4,035,464 | 7,948,804 | 0.88 | lost |
| `strlen/67108864/unaligned` | 1,635,864 | 1,703,675 | 2,747,982 | 1,857,306 | 1.04 | level |
| `strchr/67108864/unaligned` | 2,014,756 | 1,809,544 | 5,491,306 | 17,456,045 | 0.90 | lost |
| `strcmp/67108864/unaligned` | 3,982,693 | 4,507,802 | 18,837,587 | 20,271,228 | 1.13 | won |
| `strcpy/67108864/unaligned` | 3,616,975 | 4,832,209 | 19,786,489 | 5,694,138 | 1.34 | won |
| `memcpy/mixed` | 1.5 | 1.75 | 18.6 | 2.11 | 1.17 | won |
| `memset/mixed` | 1.7 | 2.25 | 2.82 | 2.06 | 1.21 | won |
| `strlen/mixed` | 1.51 | 2.02 | 4.13 | 1.19 | 0.79 | lost |
| `strcmp/mixed` | 1.82 | 3.3 | 4.38 | 4.34 | 1.82 | won |
| `strstr/70/found` | 6.4 | 12.7 | 10.6 | 16.6 | 1.66 | won |
| `strstr/64K/missing` | 6,336 | 8,090 | 12,981 | 45,691 | 1.28 | won |
| `strstr/20K/hostile` | 1,279 | 79,719 | 24,058 | 1,043,677 | 18.81 | won |

## recorded: 8 won, 12 level, 15 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `bash/memchr` | 1.55 | 1.54 | 2.73 | 2.21 | 1.00 | level |
| `bash/memcpy` | 2.44 | 1.67 | 12.3 | 1.85 | 0.68 | lost |
| `bash/memset` | 1.46 | 1.28 | 1.09 | 1.25 | 0.75 | lost |
| `bash/strchr` | 1.86 | 1.61 | 3.8 | 1.79 | 0.87 | lost |
| `bash/strcmp` | 1.77 | 1.76 | 2.93 | 2.13 | 1.00 | level |
| `bash/strcpy` | 1.63 | 1.63 | 3.09 | 2.05 | 1.00 | level |
| `bash/strlen` | 1.25 | 1.62 | 2.38 | 1.58 | 1.27 | won |
| `bash/strncmp` | 1.42 | 1.55 | 1.36 |  | 0.96 | level |
| `coreutils/memchr` | 2.29 | 2.11 | 14.3 | 25.9 | 0.92 | lost |
| `coreutils/memcmp` | 1.49 | 1.97 | 6.19 | 3.48 | 1.32 | won |
| `coreutils/memcpy` | 2.08 | 1.92 | 14.7 | 3.44 | 0.92 | lost |
| `coreutils/strlen` | 1.49 | 1.74 | 2.78 | 1.98 | 1.17 | won |
| `git/memchr` | 1.33 | 1.32 | 2.76 | 4.67 | 0.99 | level |
| `git/memcpy` | 1.84 | 1.99 | 17.1 | 2.56 | 1.08 | won |
| `git/strncmp` | 1.36 | 1.76 | 1.78 |  | 1.29 | won |
| `grep/memchr` | 2.13 | 1.59 | 14.5 | 20.4 | 0.75 | lost |
| `node/memcmp` | 1.83 | 1.86 | 8.17 | 6.32 | 1.02 | level |
| `node/memcpy` | 2.36 | 2.43 | 12.3 | 4.64 | 1.03 | level |
| `node/memmove` | 2.12 | 1.63 | 18.8 | 2.77 | 0.77 | lost |
| `node/memset` | 1.97 | 1.69 | 2.46 | 2.09 | 0.86 | lost |
| `perl/memchr` | 1.91 | 1.84 | 11.8 | 10.2 | 0.96 | level |
| `perl/memcmp` | 1.49 | 1.46 | 4.74 | 5.21 | 0.98 | level |
| `perl/memcpy` | 2.35 | 1.81 | 9.91 | 2.87 | 0.77 | lost |
| `perl/memmove` | 2.42 | 1.81 | 17.2 | 3.75 | 0.75 | lost |
| `python3/memcmp` | 1.96 | 1.96 | 2.35 | 4.11 | 1.00 | level |
| `python3/memcpy` | 2.48 | 2.93 | 19.8 | 3.78 | 1.18 | won |
| `python3/memmove` | 2.35 | 3.01 | 6.47 | 5.88 | 1.28 | won |
| `python3/memset` | 1.97 | 1.81 | 3.88 | 4.46 | 0.92 | lost |
| `python3/strchr` | 1.75 | 1.55 | 7.81 | 11.1 | 0.88 | lost |
| `python3/strlen` | 1.92 | 1.96 | 4.53 | 2.07 | 1.02 | level |
| `sed/memcpy` | 2.38 | 2.43 | 17.7 | 2.42 | 1.02 | level |
| `sqlite3/memcmp` | 1.84 | 1.72 | 7.92 | 3.35 | 0.93 | lost |
| `sqlite3/memcpy` | 2.33 | 1.85 | 13.5 | 2.23 | 0.80 | lost |
| `sqlite3/memmove` | 1.32 | 1.6 | 10.6 | 1.62 | 1.21 | won |
| `sqlite3/memset` | 1.5 | 1.14 | 1.41 | 1.58 | 0.76 | lost |

## numbers: 37 won, 4 level, 7 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `snprintf/%d` | 15.7 | 26.5 | 80.3 | 23.3 | 1.48 | won |
| `snprintf/%5u|%-8x` | 38.8 | 55.8 | 199 | 44.2 | 1.14 | won |
| `snprintf/%s:%d: %s` | 27.7 | 44.6 | 252 | 43.4 | 1.57 | won |
| `snprintf/%.2f` | 72.8 | 173 | 217 | 115 | 1.57 | won |
| `snprintf/%g` | 87.7 | 179 | 216 | 131 | 1.49 | won |
| `snprintf/%.17g` | 102 | 218 | 242 | 215 | 2.10 | won |
| `snprintf/%e/big` | 107 | 268 | 572 | 362 | 2.50 | won |
| `snprintf/%f/tiny` | 83 | 189 | 437 | 161 | 1.94 | won |
| `snprintf/%Lf` | 126 | 199 | 216 | 147 | 1.17 | won |
| `strtod/short` | 9.22 | 40.5 | 127 | 19.9 | 2.16 | won |
| `strtod/17` | 14.5 | 80 | 156 | 61.7 | 4.25 | won |
| `strtod/exponents` | 17.3 | 87.3 | 1,019 | 43 | 2.48 | won |
| `strtod/halfway` | 55.2 | 52.3 | 378 | 3,683 | 0.95 | lost |
| `strtol/10` | 7.9 | 9.75 | 9.27 | 8.27 | 1.05 | level |
| `strtoul/16` | 5.54 | 14.9 | 13.2 | 10.3 | 1.86 | won |
| `sscanf/%d %s %f` | 90.6 | 158 | 323 | 88.9 | 0.98 | level |
| `qsort/ints` | 2,689,034 | 8,714,442 | 53,120,501 | 3,489,048 | 1.30 | won |
| `qsort/100` | 1,059 | 1,869 | 23,063 | 1,509 | 1.42 | won |
| `qsort/sorted` | 117 | 746 | 968 | 1,253 | 6.35 | won |
| `qsort/strings` | 263,786 | 563,015 | 1,775,653 | 360,171 | 1.37 | won |
| `exp` | 2.09 | 2.81 | 2.91 |  | 1.35 | won |
| `log` | 2.8 | 3.02 | 4.55 |  | 1.08 | won |
| `pow` | 7.78 | 10.7 | 15.8 |  | 1.38 | won |
| `sin` | 5.78 | 9.47 | 8.93 |  | 1.54 | won |
| `sin/large` | 14.7 | 80.3 | 97.5 | 13.7 | 0.93 | lost |
| `atan2` | 6.69 | 10.6 | 7.17 |  | 1.07 | won |
| `fputs/line` | 7.89 | 9.62 | 38.7 |  | 1.22 | won |
| `putc_unlocked` | 0.433 | 0.52 | 2.47 |  | 1.20 | won |
| `fgets/line` | 10.1 | 12.4 | 30 |  | 1.22 | won |
| `getline` | 8.46 | 11.2 | 31 |  | 1.33 | won |
| `getc` | 1.61 | 1.42 | 2.23 |  | 0.88 | lost |
| `fread/4K` | 192 | 205 | 307 |  | 1.07 | won |
| `fprintf/%d %s` | 44.4 | 41.3 | 199 |  | 0.93 | lost |
| `fwrite/100` | 5.93 | 11.5 | 49.7 |  | 1.94 | won |
| `regexec/short/0` | 56.7 | 54.6 | 215 |  | 0.96 | level |
| `regexec/20K/0` | 72.3 | 97.3 | 346 |  | 1.35 | won |
| `regexec/short/1` | 286 | 625 | 1,521 |  | 2.19 | won |
| `regexec/20K/1` | 23,278 | 38,336 | 375,923 |  | 1.65 | won |
| `regexec/short/2` | 15.5 | 46.4 | 578 |  | 3.00 | won |
| `regexec/20K/2` | 82 | 125 | 102,963 |  | 1.52 | won |
| `regexec/short/3` | 63.3 | 72.1 | 746 |  | 1.14 | won |
| `regexec/20K/3` | 15,451 | 13,022 | 125,358 |  | 0.84 | lost |
| `regcomp` | 117 | 3,152 | 9,478 |  | 27.05 | won |
| `localtime_r` | 33.2 | 26.6 | 107 |  | 0.80 | lost |
| `mktime` | 64.5 | 582 | 223 |  | 3.46 | won |
| `strftime` | 39.7 | 40 | 872 |  | 1.01 | level |
| `clock_gettime` | 26.2 | 24.8 | 25.7 |  | 0.95 | lost |
| `getenv/missing` | 14.3 | 16.6 | 99.2 |  | 1.16 | won |

## threads: 3 won, 3 level, 2 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `pthread_create+join` | 45,812 | 56,980 | 59,164 | 1.24 | won |
| `mutex/alone` | 11.4 | 11.8 | 11.6 | 1.01 | level |
| `rwlock/read` | 12.5 | 12.1 | 12.7 | 0.96 | level |
| `sem/alone` | 11.8 | 11.9 | 12.5 | 1.01 | level |
| `mutex/contended/few` | 15.9 | 20.7 | 53.1 | 1.30 | won |
| `mutex/contended/many` | 18.5 | 32 | 86 | 1.73 | won |
| `cond/pingpong` | 16,156 | 12,961 | 16,269 | 0.80 | lost |
| `sem/pingpong` | 10,364 | 11,913 | 114 | 0.01 | lost |

## heap: 6 won, 10 level, 16 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `one-block/1` | 7.12 | 7.01 | 221 | 6.52 | 8.7 | 6.53 | 0.92 | lost |
| `one-block/1/memory-KB` | 1,680 | 1,680 | 1,680 | 3,282 | 1,680 | 4,708 | 1.00 | level |
| `thousand-live/1` | 7.41 | 9.93 | 64 | 7.63 | 10.7 | 7.67 | 1.03 | level |
| `thousand-live/1/memory-KB` | 1,680 | 1,680 | 1,680 | 5,344 | 2,496 | 5,604 | 1.00 | level |
| `freed-by-others/1` | 9.97 | 14.2 | 65.2 | 9.77 | 12.6 | 10.1 | 0.98 | level |
| `freed-by-others/1/memory-KB` | 1,680 | 1,996 | 1,680 | 5,372 | 3,008 | 6,116 | 1.00 | level |
| `big/1` | 26.7 | 508 | 7,433 | 461 | 624 | 10.4 | 0.39 | lost |
| `big/1/memory-KB` | 9,728 | 3,408 | 1,680 | 13,534 | 5,696 | 14,244 | 0.17 | lost |
| `growing/1` | 99.6 | 131 | 805 | 179 | 221 | 88.3 | 0.89 | lost |
| `growing/1/memory-KB` | 1,680 | 1,680 | 1,680 | 3,284 | 1,680 | 4,708 | 1.00 | level |
| `one-block/4` | 1.92 | 1.84 | 487 | 1.82 | 2.32 | 4.66 | 0.95 | lost |
| `one-block/4/memory-KB` | 1,680 | 1,680 | 1,680 | 5,342 | 1,984 | 4,708 | 1.00 | level |
| `thousand-live/4` | 2.09 | 2.81 | 190 | 2.45 | 2.85 | 2.34 | 1.12 | won |
| `thousand-live/4/memory-KB` | 4,096 | 4,300 | 2,432 | 11,512 | 5,568 | 8,420 | 0.59 | lost |
| `freed-by-others/4` | 14 | 22.6 | 193 | 32.1 | 13.7 | 9.88 | 0.70 | lost |
| `freed-by-others/4/memory-KB` | 4,096 | 4,428 | 1,680 | 11,512 | 5,760 | 11,940 | 0.41 | lost |
| `big/4` | 7.52 | 182 | 18,868 | 263 | 153 | 24.8 | 3.30 | won |
| `big/4/memory-KB` | 33,280 | 10,732 | 1,680 | 51,462 | 18,240 | 58,066 | 0.05 | lost |
| `growing/4` | 26.5 | 33.6 | 5,857 | 54.6 | 58.8 | 84.3 | 1.27 | won |
| `growing/4/memory-KB` | 1,680 | 1,680 | 1,680 | 5,342 | 1,984 | 4,708 | 1.00 | level |
| `one-block/16` | 0.612 | 0.508 | 1,337 | 0.524 | 0.597 | 1.95 | 0.83 | lost |
| `one-block/16/memory-KB` | 1,680 | 1,680 | 1,680 | 13,628 | 3,584 | 4,708 | 1.00 | level |
| `thousand-live/16` | 0.575 | 0.734 | 10,551 | 0.843 | 0.853 | 0.763 | 1.28 | won |
| `thousand-live/16/memory-KB` | 16,384 | 14,860 | 7,104 | 32,184 | 17,984 | 19,684 | 0.43 | lost |
| `freed-by-others/16` | 7.02 | 21.1 | 872 | 22.4 | 8 | 5.89 | 0.84 | lost |
| `freed-by-others/16/memory-KB` | 10,880 | 5,452 | 1,680 | 21,908 | 14,448 | 22,372 | 0.15 | lost |
| `big/16` | 3.33 | 438 | 25,748 | 134 | 48.9 | 616 | 14.68 | won |
| `big/16/memory-KB` | 102,306 | 38,612 | 6,234 | 132,582 | 68,224 | 76,142 | 0.06 | lost |
| `growing/16` | 9.2 | 10.4 | 5,230 | 20.9 | 18.9 | 31.1 | 1.13 | won |
| `growing/16/memory-KB` | 1,680 | 1,680 | 1,680 | 11,528 | 3,648 | 4,708 | 1.00 | level |
| `a-second-after-freeing-all/1/memory-KB` | 1,776 | 7,860 | 112 | 81,196 | 69,964 | 72,480 | 0.06 | lost |
| `a-second-after-freeing-all/8/memory-KB` | 13,298 | 66,736 | 200 | 626,086 | 547,326 | 543,402 | 0.02 | lost |

## start: 3 won, 4 level, 1 lost, 1 not measured with ours

| row | blibc | glibc | glibc-dynamic | musl | musl-dynamic | x | |
|---|--:|--:|--:|--:|--:|--:|---|
| `an empty program` |  | 70.4 |  |  |  |  | missing |
| `hello` | 78.1 | 188 | 302 | 76.8 | 152 | 0.98 | level |
| `hello/faults` | 6 | 27 | 57 | 6 | 25 | 1.00 | level |
| `hello/memory-KB` | 1,512 | 1,512 | 1,512 | 1,512 | 1,512 | 1.00 | level |
| `hello/system-calls` | 3 | 17 | 37 | 5 | 10 | 1.67 | won |
| `print` | 97 | 199 | 325 | 105 | 160 | 1.08 | won |
| `print/faults` | 14 | 30 | 65 | 10 | 27 | 0.71 | lost |
| `print/memory-KB` | 1,512 | 1,512 | 1,688 | 1,512 | 1,512 | 1.00 | level |
| `print/system-calls` | 5 | 18 | 40 | 11 | 11 | 2.20 | won |

## heapprograms: 0 won, 4 level, 11 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `cfrac` | 353,103 | 347,471 | 566,577 | 347,760 | 360,854 | 360,589 | 0.98 | level |
| `cfrac/faults` | 112 | 107 | 777 | 59 | 164 | 1,050 | 0.53 | lost |
| `cfrac/memory-KB` | 1,508 | 1,508 | 1,508 | 3,292 | 1,672 | 4,992 | 1.00 | level |
| `espresso` | 4,222,168 | 4,608,864 | 7,138,028 | 4,494,186 | 4,249,948 | 4,217,976 | 1.00 | level |
| `espresso/faults` | 549 | 714 | 427,637 | 117 | 475 | 1,348 | 0.21 | lost |
| `espresso/memory-KB` | 2,316 | 1,916 | 1,512 | 9,636 | 3,208 | 6,240 | 0.65 | lost |
| `mstress/1` | 9,710 | 13,336 | 21,807 | 10,141 | 11,758 | 11,982 | 1.04 | level |
| `mstress/1/faults` | 864 | 2,496 | 6,174 | 66 | 1,049 | 1,777 | 0.08 | lost |
| `mstress/1/memory-KB` | 3,328 | 3,764 | 3,072 | 11,484 | 5,180 | 7,784 | 0.92 | lost |
| `mstress/4` | 91,128 | 125,051 | 411,836 | 80,526 | 159,463 | 113,352 | 0.88 | lost |
| `mstress/4/faults` | 12,762 | 23,610 | 96,881 | 122 | 87,633 | 12,795 | 0.01 | lost |
| `mstress/4/memory-KB` | 50,304 | 72,132 | 39,320 | 66,808 | 48,176 | 51,304 | 0.78 | lost |
| `mstress/16` | 338,946 | 602,843 | 6,256,235 | 279,383 | 464,064 | 419,760 | 0.82 | lost |
| `mstress/16/faults` | 104,951 | 327,801 | 670,068 | 523 | 656,087 | 63,439 | 0.00 | lost |
| `mstress/16/memory-KB` | 266,332 | 456,960 | 239,340 | 312,524 | 323,936 | 251,868 | 0.90 | lost |

## programs: 8 won, 20 level, 15 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `lua/tables` | 225,111 | 215,007 | 272,949 | 0.96 | level |
| `lua/tables/faults` | 594 | 607 | 645 | 1.02 | level |
| `lua/tables/memory-KB` | 2,608 | 3,460 | 2,604 | 1.00 | level |
| `lua/strings` | 309,329 | 360,766 | 457,903 | 1.17 | won |
| `lua/strings/faults` | 5,353 | 5,127 | 5,244 | 0.96 | level |
| `lua/strings/memory-KB` | 21,424 | 20,460 | 19,416 | 0.91 | lost |
| `lua/sort` | 90,257 | 97,983 | 112,731 | 1.09 | won |
| `lua/sort/faults` | 989 | 965 | 1,059 | 0.98 | level |
| `lua/sort/memory-KB` | 4,144 | 3,924 | 3,152 | 0.76 | lost |
| `sqlite` | 133,763 | 127,375 | 180,577 | 0.95 | level |
| `sqlite/faults` | 3,410 | 2,597 | 4,731 | 0.76 | lost |
| `sqlite/memory-KB` | 14,904 | 10,628 | 10,184 | 0.68 | lost |
| `zstd/pack` | 26,301 | 25,657 | 24,003 | 0.91 | lost |
| `zstd/pack/faults` | 1,542 | 1,541 | 1,521 | 0.99 | level |
| `zstd/pack/memory-KB` | 6,520 | 7,368 | 6,596 | 1.01 | level |
| `zstd/pack-4-threads` | 22,258 | 21,894 | 23,119 | 0.98 | level |
| `zstd/pack-4-threads/faults` | 1,557 | 1,548 | 1,525 | 0.98 | level |
| `zstd/pack-4-threads/memory-KB` | 6,648 | 7,368 | 6,596 | 0.99 | level |
| `zstd/unpack` | 9,207 | 9,511 | 10,672 | 1.03 | level |
| `zstd/unpack/faults` | 965 | 898 | 1,007 | 0.93 | lost |
| `zstd/unpack/memory-KB` | 4,472 | 4,828 | 4,412 | 0.99 | level |
| `busybox/sort` | 27,831 | 32,582 | 89,738 | 1.17 | won |
| `busybox/sort/faults` | 1,078 | 836 | 1,755 | 0.78 | lost |
| `busybox/sort/memory-KB` | 5,084 | 4,724 | 3,276 | 0.64 | lost |
| `busybox/grep` | 9,079 | 10,746 | 31,769 | 1.18 | won |
| `busybox/grep/faults` | 54 | 65 | 27 | 0.50 | lost |
| `busybox/grep/memory-KB` | 1,512 | 1,780 | 1,512 | 1.00 | level |
| `busybox/awk` | 34,241 | 34,963 | 61,616 | 1.02 | level |
| `busybox/awk/faults` | 161 | 140 | 1,527 | 0.87 | lost |
| `busybox/awk/memory-KB` | 1,508 | 2,164 | 1,508 | 1.00 | level |
| `busybox/sed` | 17,645 | 23,155 | 51,600 | 1.31 | won |
| `busybox/sed/faults` | 55 | 62 | 26 | 0.47 | lost |
| `busybox/sed/memory-KB` | 1,512 | 1,780 | 1,512 | 1.00 | level |
| `busybox/sha256sum` | 4,374 | 4,488 | 4,385 | 1.00 | level |
| `busybox/sha256sum/faults` | 34 | 46 | 23 | 0.68 | lost |
| `busybox/sha256sum/memory-KB` | 1,512 | 1,524 | 1,512 | 1.00 | level |
| `busybox/sh` | 78,807 | 62,435 | 103,414 | 0.79 | lost |
| `busybox/sh/faults` | 40 | 49 | 25 | 0.62 | lost |
| `busybox/sh/memory-KB` | 1,512 | 1,652 | 1,512 | 1.00 | level |
| `redis/set` | 1,667 | 1,067 | 1,693 | 0.64 | lost |
| `redis/get` | 1,120 | 1,273 | 1,427 | 1.14 | won |
| `redis/lpush` | 1,583 | 1,723 | 3,397 | 1.09 | won |
| `redis/zadd` | 1,273 | 1,360 | 1,947 | 1.07 | won |

## debian: 17 won, 11 level, 4 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `python3/start` | 15,938 | 15,676 | 0.98 | level |
| `python3/start/memory-KB` | 7,722 | 8,230 | 1.07 | won |
| `python3/work` | 227,608 | 231,839 | 1.02 | level |
| `python3/work/memory-KB` | 41,738 | 39,522 | 0.95 | lost |
| `perl/start` | 2,184 | 2,357 | 1.08 | won |
| `perl/start/memory-KB` | 4,196 | 4,932 | 1.18 | won |
| `perl/work` | 332,785 | 357,560 | 1.07 | won |
| `perl/work/memory-KB` | 32,946 | 28,538 | 0.87 | lost |
| `node/start` | 102,092 | 120,279 | 1.18 | won |
| `node/start/memory-KB` | 50,038 | 51,396 | 1.03 | level |
| `node/work` | 319,376 | 351,883 | 1.10 | won |
| `node/work/memory-KB` | 134,452 | 125,284 | 0.93 | lost |
| `git/log` | 8,808 | 8,806 | 1.00 | level |
| `git/log/memory-KB` | 4,390 | 4,668 | 1.06 | won |
| `git/status` | 4,160 | 4,173 | 1.00 | level |
| `git/status/memory-KB` | 4,418 | 4,750 | 1.08 | won |
| `git/start` | 1,318 | 1,661 | 1.26 | won |
| `git/start/memory-KB` | 3,184 | 3,448 | 1.08 | won |
| `bash/start` | 1,485 | 1,846 | 1.24 | won |
| `bash/start/memory-KB` | 2,638 | 3,022 | 1.15 | won |
| `bash/work` | 184,978 | 207,041 | 1.12 | won |
| `bash/work/memory-KB` | 2,654 | 3,244 | 1.22 | won |
| `coreutils/sort` | 16,917 | 16,979 | 1.00 | level |
| `coreutils/sort/memory-KB` | 5,100 | 5,272 | 1.03 | level |
| `grep/pattern` | 1,311 | 1,980 | 1.51 | won |
| `grep/pattern/memory-KB` | 1,788 | 2,064 | 1.15 | won |
| `sed/replace` | 12,253 | 12,862 | 1.05 | level |
| `sed/replace/memory-KB` | 1,856 | 2,016 | 1.09 | won |
| `sqlite3/work` | 165,960 | 167,743 | 1.01 | level |
| `sqlite3/work/memory-KB` | 17,326 | 12,524 | 0.72 | lost |
| `xz/pack` | 197,709 | 198,681 | 1.00 | level |
| `xz/pack/memory-KB` | 15,086 | 15,466 | 1.03 | level |

## shared: 9 won, 6 level, 1 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `libraries-0` | 204 | 478 | 202 | 0.99 | level |
| `libraries-0/faults` | 20 | 55 | 23.5 | 1.18 | won |
| `libraries-1` | 255 | 502 | 246 | 0.96 | level |
| `libraries-1/faults` | 28 | 58 | 27 | 0.96 | level |
| `libraries-5` | 385 | 645 | 398 | 1.03 | level |
| `libraries-5/faults` | 40.5 | 76 | 44.5 | 1.10 | won |
| `libraries-50` | 2,417 | 3,165 | 2,937 | 1.22 | won |
| `libraries-50/faults` | 196 | 276 | 228 | 1.16 | won |
| `git` | 887 | 1,091 |  | 1.23 | won |
| `git/faults` | 116 | 129 |  | 1.11 | won |
| `bash` | 810 | 1,215 |  | 1.50 | won |
| `bash/faults` | 116 | 129 |  | 1.11 | won |
| `python3` | 11,650 | 12,160 |  | 1.04 | level |
| `python3/faults` | 868 | 804 |  | 0.93 | lost |
| `node` | 106,388 | 116,719 |  | 1.10 | won |
| `node/faults` | 4,123 | 4,084 |  | 0.99 | level |

## size: 0 won, 2 level, 6 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `hello/bytes` | 11,232 | 692,648 | 4,528 |  | 0.40 | lost |
| `print/bytes` | 70,736 | 693,800 | 33,896 | 641,608 | 0.48 | lost |
| `lua/bytes` | 442,760 | 1,378,920 | 369,488 |  | 0.83 | lost |
| `sqlite/bytes` | 1,623,488 | 2,526,904 | 1,566,864 |  | 0.97 | level |
| `zstd/bytes` | 1,173,968 | 1,880,264 | 1,108,032 |  | 0.94 | lost |
| `busybox/bytes` | 1,359,768 | 2,461,696 | 1,252,272 |  | 0.92 | lost |
| `redis/bytes` | 3,832,848 | 5,058,928 | 3,647,800 |  | 0.95 | level |
| `libc.a/code-and-data` | 1,167,183 | 1,969,538 | 688,387 |  | 0.59 | lost |

