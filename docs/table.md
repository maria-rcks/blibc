# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. In `strings, avx2` the processor seems to have no AVX-512, and in `strings, plain` no AVX2 either: `bench/hide.c` answers for it, the same to every library. What each of them used then is below, by the instructions that ran. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.

**All rows against the best opponent in each: 208 won, 320 level, 439 lost, 1 not measured with ours.**

- commit f085d6a
- date 2026-12-23T20:18:23Z
- machine AMD EPYC, 16 processors, Linux 6.8.0-117-generic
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
| strings (723) | 0.1% | 6% | 34% |
| recorded (34) | 0.4% | 4% | 17% |
| numbers (48) | 0.9% | 3% | 5% |
| threads (8) | 14.3% | 54% | 54% |
| heap (32) | 2.2% | 11% | 15% |
| start (8) | 0.0% | 4% | 4% |
| heapprograms (15) | 1.5% | 9% | 50% |
| programs (43) | 1.3% | 18% | 57% |
| debian (32) | 3.0% | 32% | 50% |
| shared (16) | 0.9% | 4% | 10% |
| size (8) | 0.0% | 0% | 0% |

## strings: 51 won, 114 level, 76 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/aligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/aligned` | 1.67 | 1.67 | 1.67 | 1.67 | 1.00 | level |
| `memcmp/1/aligned` | 1.67 | 1.67 | 2.67 | 2 | 1.00 | level |
| `memchr/1/aligned` | 2 | 1.67 | 3 | 1.67 | 0.83 | lost |
| `strlen/1/aligned` | 1.67 | 1.67 | 2.33 | 1.67 | 1.00 | level |
| `strchr/1/aligned` | 2 | 2 | 4 | 2 | 1.00 | level |
| `strcmp/1/aligned` | 2 | 2 | 2 | 2 | 1.00 | level |
| `strcpy/1/aligned` | 2 | 2.33 | 4 | 2.33 | 1.17 | won |
| `memcpy/8/aligned` | 1.67 | 2.33 | 6 | 2.33 | 1.40 | won |
| `memmove/8/aligned` | 6.35 | 6.33 | 74.3 | 6.38 | 1.00 | level |
| `memset/8/aligned` | 1.67 | 1.67 | 2 | 1.67 | 1.00 | level |
| `memcmp/8/aligned` | 1.67 | 1.67 | 5 | 2.33 | 1.00 | level |
| `memchr/8/aligned` | 2 | 1.67 | 3 | 4.33 | 0.83 | lost |
| `strlen/8/aligned` | 1.67 | 1.67 | 2 | 1.67 | 1.00 | level |
| `strchr/8/aligned` | 2 | 2 | 3.67 | 6.67 | 1.00 | level |
| `strcmp/8/aligned` | 2 | 2 | 4.33 | 4.67 | 1.00 | level |
| `strcpy/8/aligned` | 2 | 2 | 4.33 | 3 | 1.00 | level |
| `memcpy/16/aligned` | 1.67 | 2 | 6 | 3 | 1.20 | won |
| `memmove/16/aligned` | 6.51 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/aligned` | 1.67 | 1.67 | 2 | 2.33 | 1.00 | level |
| `memcmp/16/aligned` | 1.67 | 1.67 | 8.67 | 2.33 | 1.00 | level |
| `memchr/16/aligned` | 2 | 1.67 | 3.33 | 4.33 | 0.83 | lost |
| `strlen/16/aligned` | 1.67 | 1.67 | 2.33 | 2 | 1.00 | level |
| `strchr/16/aligned` | 2 | 2 | 4 | 12 | 1.00 | level |
| `strcmp/16/aligned` | 2 | 2 | 7 | 7.33 | 1.00 | level |
| `strcpy/16/aligned` | 2 | 2 | 4.67 | 3.33 | 1.00 | level |
| `memcpy/31/aligned` | 1.67 | 2 | 12.7 | 3 | 1.20 | won |
| `memmove/31/aligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/aligned` | 1.67 | 1.67 | 2.33 | 2.33 | 1.00 | level |
| `memcmp/31/aligned` | 1.67 | 1.67 | 13.7 | 4 | 1.00 | level |
| `memchr/31/aligned` | 2 | 1.67 | 6.33 | 7 | 0.83 | lost |
| `strlen/31/aligned` | 1.67 | 1.67 | 5.33 | 2 | 1.00 | level |
| `strchr/31/aligned` | 2 | 2 | 7.67 | 23 | 1.00 | level |
| `strcmp/31/aligned` | 2 | 2 | 13 | 13.3 | 1.00 | level |
| `strcpy/31/aligned` | 2 | 2 | 7 | 3.33 | 1.00 | level |
| `memcpy/64/aligned` | 2 | 1.67 | 6 | 2.67 | 0.83 | lost |
| `memmove/64/aligned` | 2 | 1.67 | 6 | 2.67 | 0.83 | lost |
| `memset/64/aligned` | 1.67 | 1.67 | 5.67 | 3 | 1.00 | level |
| `memcmp/64/aligned` | 2 | 2 | 24.7 | 5.33 | 1.00 | level |
| `memchr/64/aligned` | 2 | 2.33 | 7.11 | 12.3 | 1.17 | won |
| `strlen/64/aligned` | 2.33 | 2.33 | 4.92 | 3.33 | 1.00 | level |
| `strchr/64/aligned` | 2.67 | 2.67 | 8.6 | 45 | 1.00 | level |
| `strcmp/64/aligned` | 2.34 | 2.67 | 24 | 24.3 | 1.14 | won |
| `strcpy/64/aligned` | 2.67 | 2.36 | 7.08 | 5.78 | 0.88 | lost |
| `memcpy/100/aligned` | 2.67 | 2 | 9.67 | 3.67 | 0.75 | lost |
| `memmove/100/aligned` | 7.49 | 7.37 | 105 | 7 | 0.94 | lost |
| `memset/100/aligned` | 2 | 1.67 | 5.67 | 3.67 | 0.83 | lost |
| `memcmp/100/aligned` | 2.67 | 2.33 | 36.7 | 7 | 0.87 | lost |
| `memchr/100/aligned` | 2.67 | 2.75 | 11.2 | 18.3 | 1.03 | level |
| `strlen/100/aligned` | 2.33 | 2.33 | 7.65 | 4.03 | 1.00 | level |
| `strchr/100/aligned` | 2.67 | 3 | 14.2 | 69 | 1.12 | won |
| `strcmp/100/aligned` | 3.18 | 3 | 36 | 36.3 | 0.94 | lost |
| `strcpy/100/aligned` | 2.67 | 2.68 | 9.72 | 6.59 | 1.00 | level |
| `memcpy/256/aligned` | 3.33 | 3 | 12.3 | 8.33 | 0.90 | lost |
| `memmove/256/aligned` | 3.33 | 3 | 157 | 7.33 | 0.90 | lost |
| `memset/256/aligned` | 3 | 3 | 13.7 | 5.33 | 1.00 | level |
| `memcmp/256/aligned` | 3.67 | 3.24 | 93.7 | 14 | 0.88 | lost |
| `memchr/256/aligned` | 3.5 | 4.89 | 24.5 | 44.3 | 1.40 | won |
| `strlen/256/aligned` | 3.33 | 4.81 | 18.3 | 10.5 | 1.44 | won |
| `strchr/256/aligned` | 4.19 | 5.83 | 32 | 173 | 1.39 | won |
| `strcmp/256/aligned` | 5.62 | 5.96 | 88 | 88.3 | 1.06 | won |
| `strcpy/256/aligned` | 5.39 | 5.7 | 20.1 | 15.9 | 1.06 | won |
| `memcpy/1000/aligned` | 11.7 | 12 | 19.3 | 21.3 | 1.03 | level |
| `memmove/1000/aligned` | 11.7 | 12 | 408 | 22.7 | 1.03 | level |
| `memset/1000/aligned` | 12 | 11 | 19.7 | 21.3 | 0.92 | lost |
| `memcmp/1000/aligned` | 11.9 | 12.2 | 342 | 45 | 1.02 | level |
| `memchr/1000/aligned` | 8.34 | 12.2 | 87.5 | 168 | 1.46 | won |
| `strlen/1000/aligned` | 10.2 | 8.84 | 73.6 | 36.5 | 0.87 | lost |
| `strchr/1000/aligned` | 15.2 | 12.4 | 132 | 675 | 0.82 | lost |
| `strcmp/1000/aligned` | 20.5 | 13 | 343 | 343 | 0.63 | lost |
| `strcpy/1000/aligned` | 17 | 13 | 76.5 | 48.7 | 0.76 | lost |
| `memcpy/4096/aligned` | 50.7 | 43.7 | 51.3 | 85.3 | 0.86 | lost |
| `memmove/4096/aligned` | 43.3 | 43.7 | 1,452 | 86.7 | 1.01 | level |
| `memset/4096/aligned` | 46.3 | 43 | 45 | 85.3 | 0.93 | lost |
| `memcmp/4096/aligned` | 46.4 | 44.6 | 1,374 | 181 | 0.96 | level |
| `memchr/4096/aligned` | 28.7 | 36.6 | 378 | 693 | 1.27 | won |
| `strlen/4096/aligned` | 30.3 | 27.9 | 307 | 153 | 0.92 | lost |
| `strchr/4096/aligned` | 47.9 | 37.3 | 574 | 2,739 | 0.78 | lost |
| `strcmp/4096/aligned` | 49.2 | 46.4 | 1,375 | 1,375 | 0.94 | lost |
| `strcpy/4096/aligned` | 67.6 | 54.3 | 322 | 219 | 0.80 | lost |
| `memcpy/65536/aligned` | 1,400 | 1,385 | 1,405 | 1,398 | 0.99 | level |
| `memmove/65536/aligned` | 702 | 686 | 22,589 | 1,367 | 0.98 | level |
| `memset/65536/aligned` | 694 | 689 | 696 | 1,365 | 0.99 | level |
| `memcmp/65536/aligned` | 1,368 | 1,371 | 22,208 | 2,994 | 1.00 | level |
| `memchr/65536/aligned` | 685 | 685 | 5,509 | 12,332 | 1.00 | level |
| `strlen/65536/aligned` | 711 | 703 | 4,696 | 2,296 | 0.99 | level |
| `strchr/65536/aligned` | 731 | 709 | 7,260 | 43,705 | 0.97 | level |
| `strcmp/65536/aligned` | 1,375 | 1,415 | 22,576 | 22,296 | 1.03 | level |
| `strcpy/65536/aligned` | 1,394 | 1,492 | 6,033 | 3,713 | 1.07 | won |
| `memcpy/1048576/aligned` | 26,079 | 27,600 | 26,749 | 28,359 | 1.03 | level |
| `memmove/1048576/aligned` | 13,251 | 13,815 | 361,296 | 21,902 | 1.04 | level |
| `memset/1048576/aligned` | 14,108 | 13,319 | 13,596 | 22,130 | 0.94 | lost |
| `memcmp/1048576/aligned` | 26,502 | 25,666 | 356,316 | 49,886 | 0.97 | level |
| `memchr/1048576/aligned` | 13,641 | 13,175 | 87,678 | 189,460 | 0.97 | level |
| `strlen/1048576/aligned` | 13,744 | 14,331 | 74,640 | 36,962 | 1.04 | level |
| `strchr/1048576/aligned` | 14,144 | 14,511 | 110,473 | 699,181 | 1.03 | level |
| `strcmp/1048576/aligned` | 27,427 | 26,258 | 364,090 | 359,572 | 0.96 | level |
| `strcpy/1048576/aligned` | 27,023 | 28,402 | 100,593 | 65,739 | 1.05 | won |
| `memcpy/16777216/aligned` | 1,071,162 | 1,152,562 | 1,115,522 | 1,119,972 | 1.04 | level |
| `memmove/16777216/aligned` | 434,031 | 576,451 | 5,888,892 | 561,250 | 1.29 | won |
| `memset/16777216/aligned` | 424,701 | 587,941 | 464,501 | 451,930 | 1.06 | won |
| `memcmp/16777216/aligned` | 1,097,911 | 1,026,451 | 5,875,162 | 1,141,892 | 0.93 | lost |
| `memchr/16777216/aligned` | 401,211 | 452,401 | 1,433,596 | 3,172,845 | 1.13 | won |
| `strlen/16777216/aligned` | 397,390 | 407,711 | 1,276,924 | 622,141 | 1.03 | level |
| `strchr/16777216/aligned` | 361,350 | 412,990 | 2,231,654 | 11,369,168 | 1.14 | won |
| `strcmp/16777216/aligned` | 1,057,372 | 1,026,671 | 5,948,782 | 5,874,389 | 0.97 | level |
| `strcpy/16777216/aligned` | 1,018,962 | 1,136,881 | 1,651,086 | 1,801,993 | 1.12 | won |
| `memcpy/67108864/aligned` | 4,372,676 | 5,544,187 | 3,878,735 | 5,247,868 | 0.89 | lost |
| `memmove/67108864/aligned` | 3,593,125 | 3,586,104 | 23,583,035 | 3,220,392 | 0.90 | lost |
| `memset/67108864/aligned` | 2,609,263 | 2,400,393 | 2,508,230 | 2,978,355 | 0.92 | lost |
| `memcmp/67108864/aligned` | 5,959,859 | 5,155,007 | 23,493,822 | 4,861,348 | 0.82 | lost |
| `memchr/67108864/aligned` | 2,892,744 | 2,713,059 | 5,796,850 | 12,801,731 | 0.94 | lost |
| `strlen/67108864/aligned` | 2,734,531 | 2,627,244 | 5,175,398 | 2,827,804 | 0.96 | level |
| `strchr/67108864/aligned` | 2,614,724 | 2,592,714 | 8,999,412 | 45,828,913 | 0.99 | level |
| `strcmp/67108864/aligned` | 5,792,259 | 4,933,488 | 23,935,040 | 23,579,068 | 0.85 | lost |
| `strcpy/67108864/aligned` | 5,827,229 | 5,963,359 | 6,712,221 | 8,318,341 | 1.02 | level |
| `memcpy/1/unaligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/unaligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/unaligned` | 1.67 | 1.67 | 1.67 | 1.67 | 1.00 | level |
| `memcmp/1/unaligned` | 1.67 | 1.67 | 2.67 | 2 | 1.00 | level |
| `memchr/1/unaligned` | 2 | 1.67 | 2 | 1.67 | 0.83 | lost |
| `strlen/1/unaligned` | 1.67 | 1.67 | 2 | 1.67 | 1.00 | level |
| `strchr/1/unaligned` | 2 | 2 | 4 | 2 | 1.00 | level |
| `strcmp/1/unaligned` | 2 | 2 | 2 | 2 | 1.00 | level |
| `strcpy/1/unaligned` | 2 | 2.33 | 3.67 | 2.33 | 1.17 | won |
| `memcpy/8/unaligned` | 1.67 | 2.33 | 13.7 | 2.33 | 1.40 | won |
| `memmove/8/unaligned` | 6.35 | 6.33 | 74.3 | 6.38 | 1.00 | level |
| `memset/8/unaligned` | 1.67 | 1.67 | 2 | 1.67 | 1.00 | level |
| `memcmp/8/unaligned` | 1.67 | 1.67 | 5 | 2.33 | 1.00 | level |
| `memchr/8/unaligned` | 2 | 1.67 | 5.67 | 4.33 | 0.83 | lost |
| `strlen/8/unaligned` | 1.67 | 1.67 | 4.67 | 2 | 1.00 | level |
| `strchr/8/unaligned` | 2 | 2 | 6.67 | 6.33 | 1.00 | level |
| `strcmp/8/unaligned` | 2 | 2 | 4.33 | 4.67 | 1.00 | level |
| `strcpy/8/unaligned` | 2 | 2 | 6 | 3 | 1.00 | level |
| `memcpy/16/unaligned` | 1.67 | 2 | 13.7 | 3 | 1.20 | won |
| `memmove/16/unaligned` | 6.5 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/unaligned` | 1.67 | 1.67 | 2 | 2.33 | 1.00 | level |
| `memcmp/16/unaligned` | 1.67 | 1.67 | 8.67 | 2.33 | 1.00 | level |
| `memchr/16/unaligned` | 2 | 1.67 | 7 | 5.33 | 0.83 | lost |
| `strlen/16/unaligned` | 1.67 | 1.67 | 5 | 2 | 1.00 | level |
| `strchr/16/unaligned` | 2 | 2 | 7 | 12 | 1.00 | level |
| `strcmp/16/unaligned` | 2 | 2 | 7 | 7.33 | 1.00 | level |
| `strcpy/16/unaligned` | 2 | 2 | 8.67 | 3.33 | 1.00 | level |
| `memcpy/31/unaligned` | 1.67 | 2 | 12.7 | 3 | 1.20 | won |
| `memmove/31/unaligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/unaligned` | 1.67 | 1.67 | 4 | 2.33 | 1.00 | level |
| `memcmp/31/unaligned` | 1.67 | 1.67 | 13.7 | 4 | 1.00 | level |
| `memchr/31/unaligned` | 2 | 1.67 | 6.67 | 7.33 | 0.83 | lost |
| `strlen/31/unaligned` | 1.67 | 1.67 | 5.67 | 2.67 | 1.00 | level |
| `strchr/31/unaligned` | 2 | 2 | 8 | 23 | 1.00 | level |
| `strcmp/31/unaligned` | 2 | 2 | 13 | 13.3 | 1.00 | level |
| `strcpy/31/unaligned` | 2 | 2 | 14.7 | 3.67 | 1.00 | level |
| `memcpy/64/unaligned` | 2 | 2.33 | 13.7 | 2.67 | 1.17 | won |
| `memmove/64/unaligned` | 2 | 2.34 | 13.7 | 2.67 | 1.17 | won |
| `memset/64/unaligned` | 1.67 | 2.33 | 5.67 | 3 | 1.40 | won |
| `memcmp/64/unaligned` | 2 | 2 | 24.7 | 5.33 | 1.00 | level |
| `memchr/64/unaligned` | 2 | 2.38 | 9.17 | 14.6 | 1.19 | won |
| `strlen/64/unaligned` | 2.33 | 2.33 | 7.33 | 3.33 | 1.00 | level |
| `strchr/64/unaligned` | 2.67 | 2.67 | 11 | 45 | 1.00 | level |
| `strcmp/64/unaligned` | 2.44 | 2.67 | 24 | 24.3 | 1.09 | won |
| `strcpy/64/unaligned` | 2.8 | 2.33 | 25.7 | 5.68 | 0.83 | lost |
| `memcpy/100/unaligned` | 2.67 | 2.33 | 9.67 | 4.33 | 0.87 | lost |
| `memmove/100/unaligned` | 7.49 | 7.38 | 105 | 7 | 0.94 | lost |
| `memset/100/unaligned` | 2.33 | 2.33 | 5.67 | 3.67 | 1.00 | level |
| `memcmp/100/unaligned` | 2.67 | 2.33 | 36.7 | 7 | 0.88 | lost |
| `memchr/100/unaligned` | 2.67 | 2.75 | 11.4 | 21.6 | 1.03 | level |
| `strlen/100/unaligned` | 2.33 | 2.33 | 7.67 | 4.75 | 1.00 | level |
| `strchr/100/unaligned` | 2.67 | 3 | 14.3 | 69 | 1.12 | won |
| `strcmp/100/unaligned` | 4.02 | 3.01 | 36 | 36.3 | 0.75 | lost |
| `strcpy/100/unaligned` | 3.74 | 2.67 | 37.7 | 6.36 | 0.71 | lost |
| `memcpy/256/unaligned` | 4.3 | 4.13 | 13.7 | 9 | 0.96 | level |
| `memmove/256/unaligned` | 9.11 | 9.28 | 157 | 9.4 | 1.02 | level |
| `memset/256/unaligned` | 3.33 | 3.33 | 17 | 6 | 1.00 | level |
| `memcmp/256/unaligned` | 4.59 | 4.42 | 93.7 | 14 | 0.96 | level |
| `memchr/256/unaligned` | 5.51 | 4.9 | 25.5 | 51.9 | 0.89 | lost |
| `strlen/256/unaligned` | 3.34 | 4.81 | 19.8 | 10.6 | 1.44 | won |
| `strchr/256/unaligned` | 4.2 | 5.75 | 35.1 | 173 | 1.37 | won |
| `strcmp/256/unaligned` | 7.2 | 6.49 | 88 | 88.3 | 0.90 | lost |
| `strcpy/256/unaligned` | 6.28 | 5.9 | 89.7 | 15.8 | 0.94 | lost |
| `memcpy/1000/unaligned` | 12 | 13.7 | 26.7 | 21.3 | 1.15 | won |
| `memmove/1000/unaligned` | 12 | 18 | 408 | 21.3 | 1.50 | won |
| `memset/1000/unaligned` | 13 | 11.3 | 22 | 21.3 | 0.87 | lost |
| `memcmp/1000/unaligned` | 15.5 | 15.1 | 342 | 45.2 | 0.98 | level |
| `memchr/1000/unaligned` | 8.56 | 12.2 | 87.4 | 178 | 1.42 | won |
| `strlen/1000/unaligned` | 10.3 | 8.98 | 74.9 | 37.4 | 0.87 | lost |
| `strchr/1000/unaligned` | 15.1 | 12.3 | 132 | 675 | 0.82 | lost |
| `strcmp/1000/unaligned` | 26.2 | 15.2 | 343 | 343 | 0.58 | lost |
| `strcpy/1000/unaligned` | 18.8 | 13.1 | 344 | 49.1 | 0.70 | lost |
| `memcpy/4096/unaligned` | 52.6 | 61.1 | 58.7 | 86.5 | 1.11 | won |
| `memmove/4096/unaligned` | 44 | 49.3 | 1,452 | 86.7 | 1.12 | won |
| `memset/4096/unaligned` | 59.3 | 57.3 | 49.3 | 86 | 0.83 | lost |
| `memcmp/4096/unaligned` | 62.5 | 58.3 | 1,374 | 190 | 0.93 | lost |
| `memchr/4096/unaligned` | 31 | 36.3 | 358 | 694 | 1.17 | won |
| `strlen/4096/unaligned` | 31.2 | 27.9 | 312 | 153 | 0.90 | lost |
| `strchr/4096/unaligned` | 48.6 | 37.7 | 504 | 2,739 | 0.78 | lost |
| `strcmp/4096/unaligned` | 89.6 | 60.9 | 1,375 | 1,375 | 0.68 | lost |
| `strcpy/4096/unaligned` | 72.5 | 66.7 | 1,376 | 218 | 0.92 | lost |
| `memcpy/65536/unaligned` | 1,530 | 1,437 | 1,525 | 1,564 | 0.94 | lost |
| `memmove/65536/unaligned` | 703 | 693 | 22,592 | 1,367 | 0.99 | level |
| `memset/65536/unaligned` | 710 | 721 | 701 | 1,372 | 0.99 | level |
| `memcmp/65536/unaligned` | 1,387 | 1,421 | 22,206 | 3,161 | 1.02 | level |
| `memchr/65536/unaligned` | 688 | 686 | 5,513 | 12,331 | 1.00 | level |
| `strlen/65536/unaligned` | 713 | 707 | 4,679 | 2,299 | 0.99 | level |
| `strchr/65536/unaligned` | 756 | 715 | 6,936 | 43,701 | 0.95 | lost |
| `strcmp/65536/unaligned` | 1,953 | 1,470 | 22,360 | 22,359 | 0.75 | lost |
| `strcpy/65536/unaligned` | 1,540 | 1,510 | 25,829 | 3,854 | 0.98 | level |
| `memcpy/1048576/unaligned` | 28,240 | 27,901 | 29,498 | 29,137 | 0.99 | level |
| `memmove/1048576/unaligned` | 13,298 | 13,206 | 361,381 | 21,970 | 0.99 | level |
| `memset/1048576/unaligned` | 14,070 | 13,289 | 13,523 | 22,158 | 0.94 | lost |
| `memcmp/1048576/unaligned` | 27,339 | 28,369 | 363,336 | 53,924 | 1.04 | level |
| `memchr/1048576/unaligned` | 13,841 | 13,120 | 87,508 | 181,650 | 0.95 | lost |
| `strlen/1048576/unaligned` | 13,884 | 13,795 | 73,464 | 36,961 | 0.99 | level |
| `strchr/1048576/unaligned` | 14,388 | 13,917 | 110,763 | 699,251 | 0.97 | level |
| `strcmp/1048576/unaligned` | 35,973 | 26,380 | 359,260 | 360,101 | 0.73 | lost |
| `strcpy/1048576/unaligned` | 30,064 | 29,053 | 413,031 | 66,687 | 0.97 | level |
| `memcpy/16777216/unaligned` | 1,274,154 | 931,601 | 1,202,902 | 1,243,475 | 0.73 | lost |
| `memmove/16777216/unaligned` | 418,731 | 499,281 | 5,926,263 | 611,462 | 1.19 | won |
| `memset/16777216/unaligned` | 408,021 | 586,431 | 437,480 | 487,012 | 1.07 | won |
| `memcmp/16777216/unaligned` | 1,152,062 | 908,481 | 5,852,869 | 1,156,961 | 0.79 | lost |
| `memchr/16777216/unaligned` | 394,560 | 426,201 | 1,433,095 | 3,170,684 | 1.08 | won |
| `strlen/16777216/unaligned` | 390,911 | 418,271 | 1,273,524 | 626,861 | 1.07 | won |
| `strchr/16777216/unaligned` | 367,036 | 411,690 | 2,214,978 | 11,459,675 | 1.12 | won |
| `strcmp/16777216/unaligned` | 1,082,402 | 931,481 | 5,916,519 | 5,907,968 | 0.86 | lost |
| `strcpy/16777216/unaligned` | 1,035,252 | 993,441 | 6,864,625 | 1,792,732 | 0.96 | level |
| `memcpy/67108864/unaligned` | 4,135,216 | 5,269,858 | 5,379,648 | 5,410,198 | 1.27 | won |
| `memmove/67108864/unaligned` | 3,350,601 | 3,622,746 | 23,621,716 | 3,271,011 | 0.98 | level |
| `memset/67108864/unaligned` | 2,589,284 | 2,390,313 | 2,523,164 | 3,065,581 | 0.92 | lost |
| `memcmp/67108864/unaligned` | 5,568,918 | 5,206,188 | 23,545,102 | 5,131,657 | 0.92 | lost |
| `memchr/67108864/unaligned` | 2,871,700 | 2,747,214 | 5,790,237 | 12,965,958 | 0.96 | level |
| `strlen/67108864/unaligned` | 2,854,921 | 2,392,153 | 5,145,808 | 2,794,800 | 0.84 | lost |
| `strchr/67108864/unaligned` | 2,689,719 | 2,365,823 | 9,061,364 | 45,734,974 | 0.88 | lost |
| `strcmp/67108864/unaligned` | 5,273,308 | 5,060,717 | 23,810,727 | 23,619,625 | 0.96 | level |
| `strcpy/67108864/unaligned` | 5,487,278 | 5,805,619 | 27,254,220 | 8,199,619 | 1.06 | won |
| `memcpy/mixed` | 3.34 | 3.44 | 22.8 | 4.12 | 1.03 | level |
| `memset/mixed` | 2.05 | 2.2 | 4 | 3.91 | 1.07 | won |
| `strlen/mixed` | 1.67 | 1.67 | 5.38 | 2.46 | 1.00 | level |
| `strcmp/mixed` | 2.33 | 2.44 | 7.35 | 6.6 | 1.05 | level |
| `strstr/70/found` | 14.3 | 10 | 9.67 | 29.3 | 0.68 | lost |
| `strstr/64K/missing` | 4,105 | 9,961 | 21,186 | 54,548 | 2.43 | won |
| `strstr/20K/hostile` | 1,127 | 100,330 | 33,534 | 1,349,846 | 29.76 | won |

## strings, avx2: 33 won, 71 level, 137 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/aligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/aligned` | 3 | 1.67 | 1.67 | 1.67 | 0.56 | lost |
| `memcmp/1/aligned` | 2.33 | 2 | 2.67 | 2 | 0.86 | lost |
| `memchr/1/aligned` | 2.33 | 2 | 3 | 1.67 | 0.71 | lost |
| `strlen/1/aligned` | 2 | 1.67 | 2.33 | 1.67 | 0.83 | lost |
| `strchr/1/aligned` | 2.33 | 2 | 4 | 2 | 0.86 | lost |
| `strcmp/1/aligned` | 2 | 2.33 | 2 | 2 | 1.00 | level |
| `strcpy/1/aligned` | 3.67 | 2.33 | 4 | 2.33 | 0.64 | lost |
| `memcpy/8/aligned` | 1.67 | 2 | 6 | 2.33 | 1.20 | won |
| `memmove/8/aligned` | 6.35 | 6.33 | 74.3 | 6.38 | 1.00 | level |
| `memset/8/aligned` | 2 | 2 | 2 | 1.67 | 0.83 | lost |
| `memcmp/8/aligned` | 2.33 | 2 | 5 | 2.33 | 0.86 | lost |
| `memchr/8/aligned` | 2.33 | 2 | 3 | 4.33 | 0.86 | lost |
| `strlen/8/aligned` | 2 | 1.67 | 2 | 1.67 | 0.83 | lost |
| `strchr/8/aligned` | 2.33 | 2 | 3.67 | 6.67 | 0.86 | lost |
| `strcmp/8/aligned` | 2 | 2.33 | 4.33 | 4.67 | 1.17 | won |
| `strcpy/8/aligned` | 2.67 | 2 | 4.33 | 3 | 0.75 | lost |
| `memcpy/16/aligned` | 1.67 | 2 | 6 | 3 | 1.20 | won |
| `memmove/16/aligned` | 6.51 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/aligned` | 2 | 2 | 2 | 2.33 | 1.00 | level |
| `memcmp/16/aligned` | 2.33 | 2 | 8.67 | 2.33 | 0.86 | lost |
| `memchr/16/aligned` | 2.33 | 2 | 3.33 | 4.33 | 0.86 | lost |
| `strlen/16/aligned` | 2 | 1.67 | 2.33 | 2 | 0.83 | lost |
| `strchr/16/aligned` | 2.33 | 2 | 4 | 12 | 0.86 | lost |
| `strcmp/16/aligned` | 2 | 2.33 | 7 | 7.33 | 1.17 | won |
| `strcpy/16/aligned` | 2.33 | 2 | 4.67 | 3.33 | 0.86 | lost |
| `memcpy/31/aligned` | 1.67 | 2 | 12.7 | 3 | 1.20 | won |
| `memmove/31/aligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/aligned` | 2 | 2 | 2.33 | 2.33 | 1.00 | level |
| `memcmp/31/aligned` | 2.33 | 2 | 13.7 | 4 | 0.86 | lost |
| `memchr/31/aligned` | 2.33 | 2 | 6.33 | 7 | 0.86 | lost |
| `strlen/31/aligned` | 2 | 1.67 | 5.33 | 2 | 0.83 | lost |
| `strchr/31/aligned` | 2.33 | 2 | 7.67 | 23 | 0.86 | lost |
| `strcmp/31/aligned` | 2 | 2.33 | 13 | 13.3 | 1.17 | won |
| `strcpy/31/aligned` | 2.33 | 2 | 7 | 3.33 | 0.86 | lost |
| `memcpy/64/aligned` | 2 | 1.67 | 6 | 2.67 | 0.83 | lost |
| `memmove/64/aligned` | 2 | 1.67 | 6 | 2.67 | 0.83 | lost |
| `memset/64/aligned` | 2.33 | 1.67 | 5.67 | 3 | 0.71 | lost |
| `memcmp/64/aligned` | 2.67 | 2.33 | 24.7 | 5.33 | 0.87 | lost |
| `memchr/64/aligned` | 2.33 | 2.33 | 7.11 | 12.3 | 1.00 | level |
| `strlen/64/aligned` | 3 | 2 | 4.93 | 3.33 | 0.67 | lost |
| `strchr/64/aligned` | 4.33 | 2.67 | 8.6 | 45 | 0.62 | lost |
| `strcmp/64/aligned` | 5 | 3 | 24 | 24.3 | 0.60 | lost |
| `strcpy/64/aligned` | 5.33 | 2.34 | 7.08 | 5.78 | 0.44 | lost |
| `memcpy/100/aligned` | 2.67 | 2.33 | 9.67 | 3.67 | 0.87 | lost |
| `memmove/100/aligned` | 6.83 | 6.71 | 105 | 7 | 0.98 | level |
| `memset/100/aligned` | 3.67 | 2 | 5.67 | 3.67 | 0.55 | lost |
| `memcmp/100/aligned` | 3.33 | 2.67 | 36.7 | 7 | 0.80 | lost |
| `memchr/100/aligned` | 3.67 | 3 | 10.9 | 18.3 | 0.82 | lost |
| `strlen/100/aligned` | 3.33 | 2.33 | 7.66 | 4 | 0.70 | lost |
| `strchr/100/aligned` | 4.33 | 3 | 14.3 | 69 | 0.69 | lost |
| `strcmp/100/aligned` | 5.33 | 3 | 36 | 36.3 | 0.56 | lost |
| `strcpy/100/aligned` | 5.67 | 2.62 | 9.72 | 6.6 | 0.46 | lost |
| `memcpy/256/aligned` | 3.33 | 3 | 12.3 | 8.33 | 0.90 | lost |
| `memmove/256/aligned` | 3.33 | 3 | 157 | 7.16 | 0.90 | lost |
| `memset/256/aligned` | 4 | 3 | 13.7 | 5.33 | 0.75 | lost |
| `memcmp/256/aligned` | 5 | 3.33 | 93.7 | 14 | 0.67 | lost |
| `memchr/256/aligned` | 5.11 | 4.33 | 23.7 | 44.3 | 0.85 | lost |
| `strlen/256/aligned` | 5.33 | 5.34 | 18.3 | 10.6 | 1.00 | level |
| `strchr/256/aligned` | 7.67 | 5.67 | 32 | 173 | 0.74 | lost |
| `strcmp/256/aligned` | 10.3 | 6.33 | 88 | 88.3 | 0.61 | lost |
| `strcpy/256/aligned` | 10.3 | 5.2 | 20.1 | 15.8 | 0.50 | lost |
| `memcpy/1000/aligned` | 11.7 | 11.7 | 19.3 | 21.3 | 1.00 | level |
| `memmove/1000/aligned` | 11.7 | 11.7 | 408 | 22.7 | 1.00 | level |
| `memset/1000/aligned` | 12 | 11 | 19.7 | 21.3 | 0.92 | lost |
| `memcmp/1000/aligned` | 12.1 | 12.2 | 342 | 45 | 1.01 | level |
| `memchr/1000/aligned` | 9.34 | 9.73 | 85.7 | 168 | 1.04 | level |
| `strlen/1000/aligned` | 10.7 | 10 | 73.2 | 36.5 | 0.93 | lost |
| `strchr/1000/aligned` | 14.3 | 11.9 | 132 | 675 | 0.83 | lost |
| `strcmp/1000/aligned` | 22 | 13.3 | 343 | 343 | 0.61 | lost |
| `strcpy/1000/aligned` | 19.7 | 13.3 | 76.5 | 48.7 | 0.68 | lost |
| `memcpy/4096/aligned` | 50.9 | 43.3 | 51.3 | 85.3 | 0.85 | lost |
| `memmove/4096/aligned` | 43.3 | 43.3 | 1,452 | 86.7 | 1.00 | level |
| `memset/4096/aligned` | 46.3 | 43 | 45 | 85.3 | 0.93 | lost |
| `memcmp/4096/aligned` | 44.7 | 45.5 | 1,374 | 181 | 1.02 | level |
| `memchr/4096/aligned` | 27 | 26.8 | 378 | 693 | 0.99 | level |
| `strlen/4096/aligned` | 25.7 | 26 | 307 | 153 | 1.01 | level |
| `strchr/4096/aligned` | 41.1 | 37.3 | 568 | 2,739 | 0.91 | lost |
| `strcmp/4096/aligned` | 69.3 | 47.4 | 1,375 | 1,375 | 0.68 | lost |
| `strcpy/4096/aligned` | 85.3 | 54.3 | 324 | 221 | 0.64 | lost |
| `memcpy/65536/aligned` | 1,400 | 1,388 | 1,406 | 1,392 | 0.99 | level |
| `memmove/65536/aligned` | 699 | 689 | 22,590 | 1,367 | 0.99 | level |
| `memset/65536/aligned` | 702 | 702 | 696 | 1,365 | 0.99 | level |
| `memcmp/65536/aligned` | 1,369 | 1,370 | 22,210 | 2,991 | 1.00 | level |
| `memchr/65536/aligned` | 686 | 685 | 5,510 | 12,326 | 1.00 | level |
| `strlen/65536/aligned` | 705 | 703 | 4,704 | 2,296 | 1.00 | level |
| `strchr/65536/aligned` | 728 | 713 | 6,914 | 43,704 | 0.98 | level |
| `strcmp/65536/aligned` | 1,370 | 1,401 | 22,544 | 22,306 | 1.02 | level |
| `strcpy/65536/aligned` | 2,116 | 1,448 | 6,013 | 3,718 | 0.68 | lost |
| `memcpy/1048576/aligned` | 26,158 | 26,872 | 26,340 | 27,572 | 1.01 | level |
| `memmove/1048576/aligned` | 13,451 | 13,351 | 361,372 | 22,017 | 0.99 | level |
| `memset/1048576/aligned` | 13,684 | 13,855 | 13,308 | 21,954 | 0.97 | level |
| `memcmp/1048576/aligned` | 25,918 | 26,143 | 355,632 | 50,220 | 1.01 | level |
| `memchr/1048576/aligned` | 13,436 | 13,689 | 87,625 | 180,600 | 1.02 | level |
| `strlen/1048576/aligned` | 13,447 | 13,646 | 73,824 | 37,164 | 1.01 | level |
| `strchr/1048576/aligned` | 14,943 | 15,356 | 110,983 | 699,151 | 1.03 | level |
| `strcmp/1048576/aligned` | 29,115 | 26,818 | 362,891 | 359,436 | 0.92 | lost |
| `strcpy/1048576/aligned` | 39,998 | 28,349 | 100,025 | 65,042 | 0.71 | lost |
| `memcpy/16777216/aligned` | 1,111,292 | 1,037,912 | 1,224,986 | 1,115,332 | 0.93 | lost |
| `memmove/16777216/aligned` | 402,910 | 488,491 | 5,899,158 | 559,872 | 1.21 | won |
| `memset/16777216/aligned` | 389,120 | 583,870 | 450,962 | 470,071 | 1.16 | won |
| `memcmp/16777216/aligned` | 1,025,582 | 980,452 | 5,858,045 | 1,114,052 | 0.96 | level |
| `memchr/16777216/aligned` | 370,021 | 408,420 | 1,436,032 | 3,169,574 | 1.10 | won |
| `strlen/16777216/aligned` | 350,726 | 391,001 | 1,274,802 | 609,902 | 1.11 | won |
| `strchr/16777216/aligned` | 365,961 | 398,881 | 2,239,263 | 11,395,496 | 1.09 | won |
| `strcmp/16777216/aligned` | 1,034,092 | 1,035,892 | 5,944,000 | 5,870,618 | 1.00 | level |
| `strcpy/16777216/aligned` | 1,745,433 | 1,141,342 | 1,660,597 | 1,781,782 | 0.65 | lost |
| `memcpy/67108864/aligned` | 4,352,395 | 5,206,188 | 4,493,427 | 5,137,638 | 1.03 | level |
| `memmove/67108864/aligned` | 3,525,546 | 3,323,815 | 23,584,613 | 2,991,230 | 0.85 | lost |
| `memset/67108864/aligned` | 2,550,944 | 2,390,913 | 2,767,480 | 2,826,240 | 0.94 | lost |
| `memcmp/67108864/aligned` | 5,349,998 | 5,306,717 | 23,563,984 | 4,599,496 | 0.86 | lost |
| `memchr/67108864/aligned` | 2,812,134 | 2,551,064 | 5,804,218 | 12,771,018 | 0.91 | lost |
| `strlen/67108864/aligned` | 2,826,685 | 2,772,224 | 5,158,088 | 2,735,950 | 0.97 | level |
| `strchr/67108864/aligned` | 2,671,465 | 2,587,134 | 9,045,691 | 45,761,683 | 0.97 | level |
| `strcmp/67108864/aligned` | 5,158,357 | 5,397,598 | 24,227,497 | 23,618,745 | 1.05 | level |
| `strcpy/67108864/aligned` | 7,527,122 | 6,199,509 | 6,702,914 | 8,164,088 | 0.82 | lost |
| `memcpy/1/unaligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/unaligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/unaligned` | 3 | 1.67 | 1.67 | 1.67 | 0.56 | lost |
| `memcmp/1/unaligned` | 2.33 | 2 | 2.67 | 2 | 0.86 | lost |
| `memchr/1/unaligned` | 2.33 | 2 | 2 | 1.67 | 0.71 | lost |
| `strlen/1/unaligned` | 2 | 1.67 | 2 | 1.67 | 0.83 | lost |
| `strchr/1/unaligned` | 2.33 | 2 | 4 | 2 | 0.86 | lost |
| `strcmp/1/unaligned` | 2 | 2.33 | 2 | 2 | 1.00 | level |
| `strcpy/1/unaligned` | 3.67 | 2.33 | 3.67 | 2.33 | 0.64 | lost |
| `memcpy/8/unaligned` | 1.67 | 2 | 13.7 | 2.33 | 1.20 | won |
| `memmove/8/unaligned` | 6.35 | 6.33 | 74.3 | 6.38 | 1.00 | level |
| `memset/8/unaligned` | 2 | 2 | 2 | 1.67 | 0.83 | lost |
| `memcmp/8/unaligned` | 2.33 | 2 | 5 | 2.33 | 0.86 | lost |
| `memchr/8/unaligned` | 2.33 | 2 | 6.36 | 4.33 | 0.86 | lost |
| `strlen/8/unaligned` | 2 | 1.67 | 4.67 | 2 | 0.83 | lost |
| `strchr/8/unaligned` | 2.33 | 2 | 6.67 | 6.67 | 0.86 | lost |
| `strcmp/8/unaligned` | 2 | 2.33 | 4.33 | 4.67 | 1.17 | won |
| `strcpy/8/unaligned` | 2.67 | 2 | 6 | 3 | 0.75 | lost |
| `memcpy/16/unaligned` | 1.67 | 2 | 13.7 | 3 | 1.20 | won |
| `memmove/16/unaligned` | 6.51 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/unaligned` | 2 | 2 | 2 | 2.33 | 1.00 | level |
| `memcmp/16/unaligned` | 2.33 | 2 | 8.67 | 2.33 | 0.86 | lost |
| `memchr/16/unaligned` | 2.33 | 2 | 7 | 5.33 | 0.86 | lost |
| `strlen/16/unaligned` | 2 | 1.67 | 5 | 2 | 0.83 | lost |
| `strchr/16/unaligned` | 2.33 | 2 | 7 | 12 | 0.86 | lost |
| `strcmp/16/unaligned` | 2 | 2.33 | 7 | 7.33 | 1.17 | won |
| `strcpy/16/unaligned` | 2.33 | 2 | 8.67 | 3.33 | 0.86 | lost |
| `memcpy/31/unaligned` | 1.67 | 2 | 12.7 | 3 | 1.20 | won |
| `memmove/31/unaligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/unaligned` | 2 | 2 | 4 | 2.33 | 1.00 | level |
| `memcmp/31/unaligned` | 2.33 | 2 | 13.7 | 4 | 0.86 | lost |
| `memchr/31/unaligned` | 2.33 | 2 | 7.33 | 7.33 | 0.86 | lost |
| `strlen/31/unaligned` | 2 | 1.67 | 5.67 | 2.67 | 0.83 | lost |
| `strchr/31/unaligned` | 2.33 | 2 | 8 | 23 | 0.86 | lost |
| `strcmp/31/unaligned` | 2 | 2.33 | 13 | 13.3 | 1.17 | won |
| `strcpy/31/unaligned` | 2.44 | 2 | 14.7 | 3.67 | 0.82 | lost |
| `memcpy/64/unaligned` | 2 | 1.67 | 13.7 | 2.67 | 0.83 | lost |
| `memmove/64/unaligned` | 2 | 1.67 | 13.7 | 2.67 | 0.83 | lost |
| `memset/64/unaligned` | 2.33 | 1.67 | 5.67 | 3 | 0.71 | lost |
| `memcmp/64/unaligned` | 2.67 | 2.33 | 24.7 | 5.33 | 0.87 | lost |
| `memchr/64/unaligned` | 2.33 | 2.67 | 9.52 | 14.6 | 1.14 | won |
| `strlen/64/unaligned` | 3 | 2 | 7.33 | 3.33 | 0.67 | lost |
| `strchr/64/unaligned` | 4.33 | 2.67 | 11 | 45 | 0.62 | lost |
| `strcmp/64/unaligned` | 5 | 3 | 24 | 24.3 | 0.60 | lost |
| `strcpy/64/unaligned` | 5.33 | 2.33 | 25.7 | 5.68 | 0.44 | lost |
| `memcpy/100/unaligned` | 2.67 | 2.33 | 9.67 | 4.33 | 0.87 | lost |
| `memmove/100/unaligned` | 6.83 | 6.72 | 105 | 7 | 0.98 | level |
| `memset/100/unaligned` | 3.67 | 2.33 | 5.67 | 3.67 | 0.64 | lost |
| `memcmp/100/unaligned` | 3.33 | 2.67 | 36.7 | 7 | 0.80 | lost |
| `memchr/100/unaligned` | 3.67 | 3 | 11.4 | 21.6 | 0.82 | lost |
| `strlen/100/unaligned` | 3.33 | 2.57 | 7.67 | 4.75 | 0.77 | lost |
| `strchr/100/unaligned` | 4.33 | 3 | 14.4 | 69 | 0.69 | lost |
| `strcmp/100/unaligned` | 5.33 | 3 | 36 | 36.3 | 0.56 | lost |
| `strcpy/100/unaligned` | 5.67 | 2.51 | 37.7 | 6.36 | 0.44 | lost |
| `memcpy/256/unaligned` | 4.33 | 4.67 | 13.7 | 9 | 1.08 | won |
| `memmove/256/unaligned` | 4.33 | 4.67 | 157 | 9.4 | 1.08 | won |
| `memset/256/unaligned` | 4.67 | 3.33 | 17 | 6 | 0.71 | lost |
| `memcmp/256/unaligned` | 6.24 | 4.51 | 93.7 | 14 | 0.72 | lost |
| `memchr/256/unaligned` | 5.67 | 5.04 | 25.3 | 51.9 | 0.89 | lost |
| `strlen/256/unaligned` | 5.33 | 5.42 | 19.7 | 10.6 | 1.02 | level |
| `strchr/256/unaligned` | 7.67 | 5.67 | 35.1 | 173 | 0.74 | lost |
| `strcmp/256/unaligned` | 10.3 | 6.39 | 88 | 88.3 | 0.62 | lost |
| `strcpy/256/unaligned` | 11 | 5.66 | 89.7 | 15.8 | 0.51 | lost |
| `memcpy/1000/unaligned` | 12 | 13 | 26.7 | 21.3 | 1.08 | won |
| `memmove/1000/unaligned` | 12 | 12 | 408 | 21.3 | 1.00 | level |
| `memset/1000/unaligned` | 13 | 11 | 22 | 21.3 | 0.85 | lost |
| `memcmp/1000/unaligned` | 15.3 | 15.1 | 342 | 45 | 0.99 | level |
| `memchr/1000/unaligned` | 9.34 | 9.68 | 87.5 | 178 | 1.04 | level |
| `strlen/1000/unaligned` | 10.7 | 10 | 75 | 37.3 | 0.93 | lost |
| `strchr/1000/unaligned` | 14.3 | 11.9 | 135 | 675 | 0.83 | lost |
| `strcmp/1000/unaligned` | 22 | 15.6 | 343 | 343 | 0.71 | lost |
| `strcpy/1000/unaligned` | 19.8 | 13.7 | 344 | 49.1 | 0.69 | lost |
| `memcpy/4096/unaligned` | 52.8 | 61.7 | 58.7 | 86.5 | 1.11 | won |
| `memmove/4096/unaligned` | 44 | 44 | 1,452 | 86.7 | 1.00 | level |
| `memset/4096/unaligned` | 59.3 | 55.7 | 49.3 | 86 | 0.83 | lost |
| `memcmp/4096/unaligned` | 60.1 | 57.8 | 1,374 | 189 | 0.96 | level |
| `memchr/4096/unaligned` | 27 | 25.7 | 358 | 694 | 0.95 | level |
| `strlen/4096/unaligned` | 25.7 | 26 | 313 | 153 | 1.01 | level |
| `strchr/4096/unaligned` | 41 | 37.3 | 551 | 2,739 | 0.91 | lost |
| `strcmp/4096/unaligned` | 72.3 | 60.9 | 1,375 | 1,375 | 0.84 | lost |
| `strcpy/4096/unaligned` | 85.9 | 66.3 | 1,377 | 218 | 0.77 | lost |
| `memcpy/65536/unaligned` | 1,529 | 1,393 | 1,524 | 1,565 | 0.91 | lost |
| `memmove/65536/unaligned` | 703 | 711 | 22,591 | 1,367 | 1.01 | level |
| `memset/65536/unaligned` | 710 | 726 | 700 | 1,371 | 0.99 | level |
| `memcmp/65536/unaligned` | 1,374 | 1,414 | 22,206 | 3,168 | 1.03 | level |
| `memchr/65536/unaligned` | 687 | 686 | 5,510 | 12,327 | 1.00 | level |
| `strlen/65536/unaligned` | 704 | 703 | 4,715 | 2,292 | 1.00 | level |
| `strchr/65536/unaligned` | 728 | 716 | 6,929 | 43,701 | 0.98 | level |
| `strcmp/65536/unaligned` | 1,425 | 1,454 | 22,353 | 22,307 | 1.02 | level |
| `strcpy/65536/unaligned` | 2,241 | 1,513 | 25,836 | 3,864 | 0.67 | lost |
| `memcpy/1048576/unaligned` | 27,984 | 26,488 | 28,585 | 29,550 | 0.95 | lost |
| `memmove/1048576/unaligned` | 13,451 | 13,378 | 362,982 | 21,940 | 0.99 | level |
| `memset/1048576/unaligned` | 13,707 | 13,493 | 13,508 | 22,125 | 0.98 | level |
| `memcmp/1048576/unaligned` | 26,518 | 25,909 | 361,656 | 53,308 | 0.98 | level |
| `memchr/1048576/unaligned` | 13,360 | 13,607 | 87,672 | 192,015 | 1.02 | level |
| `strlen/1048576/unaligned` | 13,443 | 13,305 | 73,822 | 37,074 | 0.99 | level |
| `strchr/1048576/unaligned` | 14,921 | 14,474 | 111,120 | 699,141 | 0.97 | level |
| `strcmp/1048576/unaligned` | 28,520 | 26,730 | 359,112 | 357,941 | 0.94 | lost |
| `strcpy/1048576/unaligned` | 42,769 | 29,473 | 413,732 | 66,764 | 0.69 | lost |
| `memcpy/16777216/unaligned` | 1,176,782 | 1,069,782 | 1,307,835 | 1,074,482 | 0.91 | lost |
| `memmove/16777216/unaligned` | 425,170 | 489,702 | 5,901,829 | 564,521 | 1.15 | won |
| `memset/16777216/unaligned` | 388,080 | 587,920 | 438,302 | 434,500 | 1.12 | won |
| `memcmp/16777216/unaligned` | 958,861 | 1,017,284 | 5,845,414 | 1,084,502 | 1.06 | won |
| `memchr/16777216/unaligned` | 381,991 | 428,371 | 1,436,546 | 3,170,614 | 1.12 | won |
| `strlen/16777216/unaligned` | 374,072 | 415,261 | 1,289,755 | 622,501 | 1.11 | won |
| `strchr/16777216/unaligned` | 382,651 | 408,860 | 2,220,327 | 11,387,656 | 1.07 | won |
| `strcmp/16777216/unaligned` | 986,001 | 1,037,232 | 5,905,224 | 5,904,050 | 1.05 | won |
| `strcpy/16777216/unaligned` | 1,878,673 | 1,122,292 | 6,786,377 | 1,747,412 | 0.60 | lost |
| `memcpy/67108864/unaligned` | 4,736,079 | 5,182,759 | 4,562,628 | 5,222,987 | 0.96 | level |
| `memmove/67108864/unaligned` | 3,398,662 | 3,467,415 | 23,680,867 | 2,920,819 | 0.86 | lost |
| `memset/67108864/unaligned` | 2,676,944 | 2,394,424 | 2,612,249 | 2,730,079 | 0.89 | lost |
| `memcmp/67108864/unaligned` | 5,278,227 | 5,152,918 | 23,758,588 | 4,892,667 | 0.93 | lost |
| `memchr/67108864/unaligned` | 2,508,279 | 2,476,459 | 5,774,408 | 12,753,904 | 0.99 | level |
| `strlen/67108864/unaligned` | 2,478,689 | 2,514,299 | 5,152,207 | 2,638,319 | 1.01 | level |
| `strchr/67108864/unaligned` | 2,462,339 | 2,543,684 | 8,994,601 | 45,686,103 | 1.03 | level |
| `strcmp/67108864/unaligned` | 5,029,498 | 5,233,398 | 23,729,917 | 23,622,173 | 1.04 | level |
| `strcpy/67108864/unaligned` | 7,809,742 | 5,980,099 | 27,186,472 | 7,820,907 | 0.77 | lost |
| `memcpy/mixed` | 3.39 | 3.29 | 22.8 | 4.11 | 0.97 | level |
| `memset/mixed` | 3.74 | 3.35 | 4 | 4.09 | 0.90 | lost |
| `strlen/mixed` | 2 | 1.67 | 5.38 | 2.47 | 0.83 | lost |
| `strcmp/mixed` | 2.67 | 2.75 | 7.21 | 6.56 | 1.03 | level |
| `strstr/70/found` | 14.3 | 11 | 9.67 | 29.3 | 0.67 | lost |
| `strstr/64K/missing` | 4,119 | 9,888 | 21,193 | 54,420 | 2.40 | won |
| `strstr/20K/hostile` | 997 | 100,305 | 33,603 | 1,351,355 | 33.70 | won |

## strings, plain: 35 won, 58 level, 148 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/aligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/aligned` | 3 | 1.67 | 1.67 | 1.67 | 0.56 | lost |
| `memcmp/1/aligned` | 3.33 | 2 | 2.67 | 2 | 0.60 | lost |
| `memchr/1/aligned` | 3.67 | 2 | 3 | 1.67 | 0.45 | lost |
| `strlen/1/aligned` | 2.67 | 2 | 2.33 | 1.67 | 0.63 | lost |
| `strchr/1/aligned` | 4.33 | 2 | 4 | 2 | 0.46 | lost |
| `strcmp/1/aligned` | 4.67 | 2.67 | 2 | 2 | 0.43 | lost |
| `strcpy/1/aligned` | 5 | 2.67 | 4 | 2.33 | 0.47 | lost |
| `memcpy/8/aligned` | 1.67 | 1.67 | 6 | 2.33 | 1.00 | level |
| `memmove/8/aligned` | 6.35 | 6.33 | 74.3 | 6.38 | 1.00 | level |
| `memset/8/aligned` | 2 | 2 | 2 | 1.67 | 0.83 | lost |
| `memcmp/8/aligned` | 3 | 1.67 | 5 | 2.33 | 0.56 | lost |
| `memchr/8/aligned` | 3.67 | 2 | 3 | 4.33 | 0.55 | lost |
| `strlen/8/aligned` | 2.67 | 2 | 2 | 1.67 | 0.63 | lost |
| `strchr/8/aligned` | 4.33 | 2 | 3.67 | 6.67 | 0.46 | lost |
| `strcmp/8/aligned` | 4.67 | 2.67 | 4.33 | 4.67 | 0.57 | lost |
| `strcpy/8/aligned` | 4 | 2.67 | 4.33 | 3 | 0.67 | lost |
| `memcpy/16/aligned` | 1.67 | 1.67 | 6 | 3 | 1.00 | level |
| `memmove/16/aligned` | 6.5 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/aligned` | 2 | 1.67 | 2 | 2.33 | 0.83 | lost |
| `memcmp/16/aligned` | 3 | 1.67 | 8.67 | 2.33 | 0.56 | lost |
| `memchr/16/aligned` | 3.67 | 2 | 3.33 | 4.33 | 0.55 | lost |
| `strlen/16/aligned` | 3 | 2.67 | 2.33 | 2 | 0.67 | lost |
| `strchr/16/aligned` | 4.33 | 3.17 | 4 | 12 | 0.73 | lost |
| `strcmp/16/aligned` | 5.67 | 3.11 | 7 | 7.33 | 0.55 | lost |
| `strcpy/16/aligned` | 4.33 | 3 | 4.67 | 3.33 | 0.69 | lost |
| `memcpy/31/aligned` | 1.67 | 1.67 | 12.7 | 3 | 1.00 | level |
| `memmove/31/aligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/aligned` | 2 | 1.67 | 2.33 | 2.33 | 0.83 | lost |
| `memcmp/31/aligned` | 3.33 | 2 | 13.7 | 4 | 0.60 | lost |
| `memchr/31/aligned` | 4.67 | 2.67 | 6.33 | 7 | 0.57 | lost |
| `strlen/31/aligned` | 3 | 2.67 | 5.33 | 2 | 0.67 | lost |
| `strchr/31/aligned` | 4.33 | 3.17 | 7.67 | 23 | 0.73 | lost |
| `strcmp/31/aligned` | 5.67 | 3.11 | 13 | 13.3 | 0.55 | lost |
| `strcpy/31/aligned` | 4.33 | 5.1 | 7 | 3.33 | 0.77 | lost |
| `memcpy/64/aligned` | 2 | 2 | 6 | 2.67 | 1.00 | level |
| `memmove/64/aligned` | 2 | 2 | 6 | 2.67 | 1.00 | level |
| `memset/64/aligned` | 2.33 | 2 | 5.67 | 3 | 0.86 | lost |
| `memcmp/64/aligned` | 5.67 | 2.33 | 24.7 | 5.33 | 0.41 | lost |
| `memchr/64/aligned` | 5 | 2.67 | 7.11 | 12.3 | 0.53 | lost |
| `strlen/64/aligned` | 4.33 | 4.67 | 4.93 | 3.33 | 0.77 | lost |
| `strchr/64/aligned` | 5.67 | 5.52 | 8.6 | 45 | 0.97 | level |
| `strcmp/64/aligned` | 10.3 | 6 | 24 | 24.3 | 0.58 | lost |
| `strcpy/64/aligned` | 8 | 6.79 | 7.02 | 5.78 | 0.72 | lost |
| `memcpy/100/aligned` | 4.33 | 3 | 9.67 | 3.67 | 0.69 | lost |
| `memmove/100/aligned` | 7.81 | 8.33 | 105 | 7 | 0.90 | lost |
| `memset/100/aligned` | 4 | 2.67 | 5.67 | 3.67 | 0.67 | lost |
| `memcmp/100/aligned` | 6.67 | 3.33 | 36.7 | 7 | 0.50 | lost |
| `memchr/100/aligned` | 5.34 | 3.67 | 10.9 | 18.3 | 0.69 | lost |
| `strlen/100/aligned` | 4.67 | 4.67 | 7.64 | 4.2 | 0.90 | lost |
| `strchr/100/aligned` | 6.67 | 5.52 | 14.3 | 69 | 0.83 | lost |
| `strcmp/100/aligned` | 14.7 | 8 | 36 | 36.3 | 0.55 | lost |
| `strcpy/100/aligned` | 8.33 | 9.96 | 9.74 | 6.6 | 0.79 | lost |
| `memcpy/256/aligned` | 6.87 | 5.33 | 12.3 | 8.33 | 0.78 | lost |
| `memmove/256/aligned` | 6.73 | 5.67 | 157 | 7.26 | 0.84 | lost |
| `memset/256/aligned` | 6 | 5.33 | 13.7 | 5.33 | 0.89 | lost |
| `memcmp/256/aligned` | 9 | 6 | 93.7 | 14 | 0.67 | lost |
| `memchr/256/aligned` | 8.67 | 7.66 | 23.7 | 44.3 | 0.88 | lost |
| `strlen/256/aligned` | 8.67 | 6.5 | 18.3 | 10.6 | 0.75 | lost |
| `strchr/256/aligned` | 11.7 | 9.24 | 32 | 173 | 0.79 | lost |
| `strcmp/256/aligned` | 16.3 | 18 | 88 | 88.3 | 1.10 | won |
| `strcpy/256/aligned` | 15.7 | 22.8 | 20 | 15.8 | 1.01 | level |
| `memcpy/1000/aligned` | 22.7 | 21.3 | 19.3 | 21.3 | 0.85 | lost |
| `memmove/1000/aligned` | 22.7 | 21.3 | 408 | 22.7 | 0.94 | lost |
| `memset/1000/aligned` | 21.3 | 21.3 | 19.7 | 21.3 | 0.92 | lost |
| `memcmp/1000/aligned` | 26.3 | 22 | 342 | 45 | 0.83 | lost |
| `memchr/1000/aligned` | 21.3 | 17.7 | 87.5 | 169 | 0.83 | lost |
| `strlen/1000/aligned` | 16.7 | 14 | 73.2 | 36.7 | 0.84 | lost |
| `strchr/1000/aligned` | 27.3 | 24.2 | 132 | 675 | 0.89 | lost |
| `strcmp/1000/aligned` | 47.3 | 64 | 343 | 343 | 1.35 | won |
| `strcpy/1000/aligned` | 36.6 | 88.5 | 76.6 | 48.7 | 1.33 | won |
| `memcpy/4096/aligned` | 53.8 | 85.3 | 51.3 | 85.3 | 0.95 | level |
| `memmove/4096/aligned` | 86.7 | 85.3 | 1,452 | 86.7 | 0.98 | level |
| `memset/4096/aligned` | 47.7 | 85.3 | 45 | 85.3 | 0.94 | lost |
| `memcmp/4096/aligned` | 99 | 86.6 | 1,374 | 181 | 0.87 | lost |
| `memchr/4096/aligned` | 72 | 66 | 351 | 693 | 0.92 | lost |
| `strlen/4096/aligned` | 49.1 | 46.4 | 307 | 153 | 0.95 | lost |
| `strchr/4096/aligned` | 91.7 | 89.7 | 579 | 2,739 | 0.98 | level |
| `strcmp/4096/aligned` | 156 | 258 | 1,375 | 1,375 | 1.65 | won |
| `strcpy/4096/aligned` | 106 | 366 | 326 | 219 | 2.06 | won |
| `memcpy/65536/aligned` | 1,407 | 1,403 | 1,408 | 1,399 | 0.99 | level |
| `memmove/65536/aligned` | 1,367 | 1,365 | 22,589 | 1,367 | 1.00 | level |
| `memset/65536/aligned` | 702 | 1,365 | 696 | 1,365 | 0.99 | level |
| `memcmp/65536/aligned` | 1,551 | 1,701 | 22,214 | 2,997 | 1.10 | won |
| `memchr/65536/aligned` | 1,102 | 1,032 | 5,509 | 12,326 | 0.94 | lost |
| `strlen/65536/aligned` | 793 | 780 | 4,641 | 2,292 | 0.98 | level |
| `strchr/65536/aligned` | 1,394 | 1,407 | 6,935 | 43,704 | 1.01 | level |
| `strcmp/65536/aligned` | 2,417 | 4,119 | 22,558 | 22,305 | 1.70 | won |
| `strcpy/65536/aligned` | 2,207 | 6,836 | 6,011 | 3,717 | 1.68 | won |
| `memcpy/1048576/aligned` | 25,932 | 27,904 | 26,708 | 27,705 | 1.03 | level |
| `memmove/1048576/aligned` | 21,940 | 21,950 | 361,391 | 21,874 | 1.00 | level |
| `memset/1048576/aligned` | 13,215 | 21,850 | 13,398 | 21,870 | 1.01 | level |
| `memcmp/1048576/aligned` | 25,898 | 28,940 | 356,032 | 50,401 | 1.12 | won |
| `memchr/1048576/aligned` | 18,948 | 17,876 | 87,488 | 183,164 | 0.94 | lost |
| `strlen/1048576/aligned` | 14,855 | 15,147 | 73,010 | 36,979 | 1.02 | level |
| `strchr/1048576/aligned` | 22,768 | 23,403 | 110,820 | 699,112 | 1.03 | level |
| `strcmp/1048576/aligned` | 38,596 | 65,806 | 362,820 | 358,887 | 1.70 | won |
| `strcpy/1048576/aligned` | 40,649 | 112,785 | 99,582 | 64,963 | 1.60 | won |
| `memcpy/16777216/aligned` | 1,082,062 | 938,791 | 1,174,315 | 1,097,681 | 0.87 | lost |
| `memmove/16777216/aligned` | 492,771 | 596,681 | 5,879,349 | 532,401 | 1.08 | won |
| `memset/16777216/aligned` | 411,281 | 587,501 | 479,861 | 429,471 | 1.04 | level |
| `memcmp/16777216/aligned` | 951,532 | 915,701 | 5,855,405 | 1,092,214 | 0.96 | level |
| `memchr/16777216/aligned` | 431,291 | 438,620 | 1,431,552 | 3,181,762 | 1.02 | level |
| `strlen/16777216/aligned` | 390,990 | 393,100 | 1,276,296 | 611,982 | 1.01 | level |
| `strchr/16777216/aligned` | 441,361 | 442,870 | 2,232,980 | 11,453,778 | 1.00 | level |
| `strcmp/16777216/aligned` | 964,801 | 1,137,572 | 5,939,223 | 5,893,083 | 1.18 | won |
| `strcpy/16777216/aligned` | 1,552,492 | 1,862,342 | 1,659,252 | 1,773,583 | 1.07 | won |
| `memcpy/67108864/aligned` | 4,114,276 | 3,936,464 | 4,458,288 | 5,246,878 | 0.96 | level |
| `memmove/67108864/aligned` | 3,200,114 | 3,035,420 | 23,629,907 | 3,086,495 | 0.95 | lost |
| `memset/67108864/aligned` | 2,436,401 | 2,388,343 | 2,619,729 | 2,677,005 | 0.98 | level |
| `memcmp/67108864/aligned` | 4,786,987 | 4,685,486 | 23,524,831 | 4,593,207 | 0.96 | level |
| `memchr/67108864/aligned` | 2,439,368 | 2,356,948 | 5,801,868 | 12,756,140 | 0.97 | level |
| `strlen/67108864/aligned` | 2,317,717 | 2,172,207 | 5,142,553 | 2,703,740 | 0.94 | lost |
| `strchr/67108864/aligned` | 2,438,699 | 2,303,258 | 8,921,646 | 45,549,604 | 0.94 | lost |
| `strcmp/67108864/aligned` | 4,516,480 | 4,633,266 | 23,838,833 | 23,507,953 | 1.03 | level |
| `strcpy/67108864/aligned` | 6,952,899 | 7,512,230 | 6,705,529 | 7,984,871 | 0.96 | level |
| `memcpy/1/unaligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/unaligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/unaligned` | 3 | 1.67 | 1.67 | 1.67 | 0.56 | lost |
| `memcmp/1/unaligned` | 3.33 | 2 | 2.67 | 2 | 0.60 | lost |
| `memchr/1/unaligned` | 3.67 | 2 | 2 | 1.67 | 0.45 | lost |
| `strlen/1/unaligned` | 2.67 | 2 | 2 | 1.67 | 0.63 | lost |
| `strchr/1/unaligned` | 4.33 | 2 | 4 | 2 | 0.46 | lost |
| `strcmp/1/unaligned` | 4.67 | 2.67 | 2 | 2 | 0.43 | lost |
| `strcpy/1/unaligned` | 5 | 3 | 3.67 | 2.33 | 0.47 | lost |
| `memcpy/8/unaligned` | 1.67 | 1.67 | 13.7 | 2.33 | 1.00 | level |
| `memmove/8/unaligned` | 6.35 | 6.33 | 74.3 | 6.38 | 1.00 | level |
| `memset/8/unaligned` | 2 | 2 | 2 | 1.67 | 0.83 | lost |
| `memcmp/8/unaligned` | 3 | 1.67 | 5 | 2.33 | 0.56 | lost |
| `memchr/8/unaligned` | 3.67 | 2 | 6 | 4.33 | 0.55 | lost |
| `strlen/8/unaligned` | 2.67 | 2 | 4.67 | 2 | 0.75 | lost |
| `strchr/8/unaligned` | 4.33 | 2 | 6.67 | 6.67 | 0.46 | lost |
| `strcmp/8/unaligned` | 4.67 | 2.67 | 4.33 | 4.67 | 0.57 | lost |
| `strcpy/8/unaligned` | 4 | 4 | 6 | 3 | 0.75 | lost |
| `memcpy/16/unaligned` | 1.67 | 1.67 | 13.7 | 3 | 1.00 | level |
| `memmove/16/unaligned` | 6.5 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/unaligned` | 2 | 1.67 | 2 | 2.33 | 0.83 | lost |
| `memcmp/16/unaligned` | 3 | 1.67 | 8.67 | 2.33 | 0.56 | lost |
| `memchr/16/unaligned` | 3.67 | 2 | 6.33 | 5.33 | 0.55 | lost |
| `strlen/16/unaligned` | 3 | 2.67 | 5 | 2 | 0.67 | lost |
| `strchr/16/unaligned` | 4.33 | 3.17 | 7 | 12 | 0.73 | lost |
| `strcmp/16/unaligned` | 5.67 | 4 | 7 | 7.33 | 0.71 | lost |
| `strcpy/16/unaligned` | 4.33 | 4 | 8.67 | 3.33 | 0.77 | lost |
| `memcpy/31/unaligned` | 1.67 | 1.67 | 12.7 | 3 | 1.00 | level |
| `memmove/31/unaligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/unaligned` | 2 | 1.67 | 4 | 2.33 | 0.83 | lost |
| `memcmp/31/unaligned` | 3.33 | 2 | 13.7 | 4 | 0.60 | lost |
| `memchr/31/unaligned` | 4.67 | 2.67 | 7.33 | 7.33 | 0.57 | lost |
| `strlen/31/unaligned` | 3.33 | 2.67 | 5.67 | 2.67 | 0.80 | lost |
| `strchr/31/unaligned` | 5 | 3.17 | 8 | 23 | 0.63 | lost |
| `strcmp/31/unaligned` | 5.67 | 5.33 | 13 | 13.3 | 0.94 | lost |
| `strcpy/31/unaligned` | 5 | 5.8 | 14.7 | 3.67 | 0.73 | lost |
| `memcpy/64/unaligned` | 2 | 2 | 13.7 | 2.67 | 1.00 | level |
| `memmove/64/unaligned` | 2 | 2 | 13.7 | 2.67 | 1.00 | level |
| `memset/64/unaligned` | 2.33 | 2 | 5.67 | 3 | 0.86 | lost |
| `memcmp/64/unaligned` | 5.67 | 2.33 | 24.7 | 5.33 | 0.41 | lost |
| `memchr/64/unaligned` | 5 | 2.95 | 9.34 | 14.6 | 0.59 | lost |
| `strlen/64/unaligned` | 4.33 | 4.67 | 7.33 | 3.33 | 0.77 | lost |
| `strchr/64/unaligned` | 5.67 | 5.5 | 11 | 45 | 0.97 | level |
| `strcmp/64/unaligned` | 10.3 | 7.67 | 24 | 24.3 | 0.74 | lost |
| `strcpy/64/unaligned` | 8 | 9.53 | 25.7 | 5.68 | 0.71 | lost |
| `memcpy/100/unaligned` | 4.67 | 4 | 9.67 | 4.33 | 0.86 | lost |
| `memmove/100/unaligned` | 7.67 | 8.79 | 105 | 7 | 0.91 | lost |
| `memset/100/unaligned` | 4 | 2.67 | 5.67 | 3.67 | 0.67 | lost |
| `memcmp/100/unaligned` | 6.67 | 3.67 | 36.7 | 7 | 0.55 | lost |
| `memchr/100/unaligned` | 5.67 | 4.11 | 11.4 | 21.6 | 0.72 | lost |
| `strlen/100/unaligned` | 5.33 | 4.67 | 7.67 | 4.74 | 0.87 | lost |
| `strchr/100/unaligned` | 7.33 | 5.5 | 14.3 | 69 | 0.75 | lost |
| `strcmp/100/unaligned` | 14.7 | 11 | 36 | 36.3 | 0.75 | lost |
| `strcpy/100/unaligned` | 8.33 | 11.7 | 37.7 | 6.36 | 0.76 | lost |
| `memcpy/256/unaligned` | 7.84 | 6.33 | 13.7 | 9 | 0.81 | lost |
| `memmove/256/unaligned` | 9.72 | 9.35 | 157 | 9.43 | 0.96 | level |
| `memset/256/unaligned` | 6.67 | 6.67 | 17 | 6 | 0.90 | lost |
| `memcmp/256/unaligned` | 9 | 7.21 | 93.7 | 14 | 0.80 | lost |
| `memchr/256/unaligned` | 9.67 | 7.59 | 25.3 | 51.7 | 0.79 | lost |
| `strlen/256/unaligned` | 8.67 | 7.76 | 19.9 | 10.6 | 0.90 | lost |
| `strchr/256/unaligned` | 11.7 | 9.2 | 35.8 | 173 | 0.79 | lost |
| `strcmp/256/unaligned` | 16.3 | 21.7 | 88 | 88.3 | 1.33 | won |
| `strcpy/256/unaligned` | 16.3 | 25 | 89.7 | 15.5 | 0.95 | lost |
| `memcpy/1000/unaligned` | 24 | 21.3 | 26.7 | 21.3 | 0.89 | lost |
| `memmove/1000/unaligned` | 23 | 21.3 | 408 | 21.3 | 0.93 | lost |
| `memset/1000/unaligned` | 21.3 | 21.3 | 22 | 21.3 | 1.00 | level |
| `memcmp/1000/unaligned` | 28.1 | 25 | 342 | 45.3 | 0.89 | lost |
| `memchr/1000/unaligned` | 21.3 | 18 | 87.5 | 178 | 0.84 | lost |
| `strlen/1000/unaligned` | 17.1 | 14 | 74.3 | 37.3 | 0.82 | lost |
| `strchr/1000/unaligned` | 27.7 | 24.1 | 135 | 675 | 0.87 | lost |
| `strcmp/1000/unaligned` | 47.3 | 76.3 | 343 | 343 | 1.61 | won |
| `strcpy/1000/unaligned` | 37.1 | 91.1 | 344 | 49 | 1.32 | won |
| `memcpy/4096/unaligned` | 55 | 94.2 | 58.7 | 86.4 | 1.07 | won |
| `memmove/4096/unaligned` | 86.7 | 86.3 | 1,452 | 86.7 | 1.00 | level |
| `memset/4096/unaligned` | 59.7 | 86.7 | 49.3 | 86 | 0.83 | lost |
| `memcmp/4096/unaligned` | 113 | 99.8 | 1,374 | 188 | 0.89 | lost |
| `memchr/4096/unaligned` | 73 | 66.3 | 355 | 694 | 0.91 | lost |
| `strlen/4096/unaligned` | 49 | 46.1 | 308 | 153 | 0.94 | lost |
| `strchr/4096/unaligned` | 91.7 | 88.5 | 448 | 2,739 | 0.97 | level |
| `strcmp/4096/unaligned` | 179 | 302 | 1,375 | 1,375 | 1.69 | won |
| `strcpy/4096/unaligned` | 107 | 369 | 1,376 | 219 | 2.04 | won |
| `memcpy/65536/unaligned` | 1,535 | 1,403 | 1,524 | 1,564 | 0.91 | lost |
| `memmove/65536/unaligned` | 1,367 | 1,366 | 22,592 | 1,367 | 1.00 | level |
| `memset/65536/unaligned` | 706 | 1,372 | 700 | 1,371 | 0.99 | level |
| `memcmp/65536/unaligned` | 1,790 | 1,984 | 22,207 | 3,160 | 1.11 | won |
| `memchr/65536/unaligned` | 1,103 | 1,033 | 5,505 | 12,331 | 0.94 | lost |
| `strlen/65536/unaligned` | 794 | 780 | 4,760 | 2,295 | 0.98 | level |
| `strchr/65536/unaligned` | 1,395 | 1,407 | 6,930 | 43,701 | 1.01 | level |
| `strcmp/65536/unaligned` | 2,754 | 4,892 | 22,351 | 22,302 | 1.78 | won |
| `strcpy/65536/unaligned` | 2,339 | 6,885 | 25,922 | 3,871 | 1.65 | won |
| `memcpy/1048576/unaligned` | 28,852 | 26,863 | 28,452 | 30,291 | 0.93 | lost |
| `memmove/1048576/unaligned` | 21,944 | 21,963 | 361,356 | 21,874 | 1.00 | level |
| `memset/1048576/unaligned` | 13,395 | 21,884 | 13,381 | 21,872 | 1.00 | level |
| `memcmp/1048576/unaligned` | 30,434 | 33,662 | 356,261 | 52,649 | 1.11 | won |
| `memchr/1048576/unaligned` | 18,930 | 17,778 | 87,508 | 179,506 | 0.94 | lost |
| `strlen/1048576/unaligned` | 14,854 | 15,122 | 73,032 | 37,137 | 1.02 | level |
| `strchr/1048576/unaligned` | 22,749 | 23,286 | 110,493 | 699,113 | 1.02 | level |
| `strcmp/1048576/unaligned` | 46,254 | 78,335 | 359,312 | 357,881 | 1.69 | won |
| `strcpy/1048576/unaligned` | 43,853 | 113,725 | 413,541 | 67,835 | 1.55 | won |
| `memcpy/16777216/unaligned` | 1,283,256 | 859,911 | 1,217,612 | 1,128,761 | 0.67 | lost |
| `memmove/16777216/unaligned` | 495,171 | 518,911 | 5,902,549 | 566,351 | 1.05 | level |
| `memset/16777216/unaligned` | 425,272 | 587,092 | 468,972 | 463,990 | 1.09 | won |
| `memcmp/16777216/unaligned` | 981,381 | 805,831 | 5,838,229 | 1,105,852 | 0.82 | lost |
| `memchr/16777216/unaligned` | 454,152 | 422,341 | 1,433,576 | 3,175,244 | 0.93 | lost |
| `strlen/16777216/unaligned` | 401,022 | 370,081 | 1,277,736 | 611,721 | 0.92 | lost |
| `strchr/16777216/unaligned` | 447,772 | 424,141 | 2,228,163 | 11,388,007 | 0.95 | lost |
| `strcmp/16777216/unaligned` | 1,025,041 | 1,286,042 | 5,902,315 | 5,886,788 | 1.25 | won |
| `strcpy/16777216/unaligned` | 1,683,892 | 1,882,339 | 6,760,819 | 1,778,686 | 1.06 | won |
| `memcpy/67108864/unaligned` | 4,711,296 | 3,841,724 | 4,386,406 | 5,225,998 | 0.82 | lost |
| `memmove/67108864/unaligned` | 3,024,155 | 2,918,910 | 23,562,963 | 3,013,284 | 0.97 | level |
| `memset/67108864/unaligned` | 2,397,403 | 2,384,324 | 2,569,619 | 2,714,504 | 0.99 | level |
| `memcmp/67108864/unaligned` | 4,776,736 | 4,409,396 | 23,441,873 | 4,849,537 | 0.92 | lost |
| `memchr/67108864/unaligned` | 2,455,853 | 2,301,728 | 5,777,128 | 12,694,564 | 0.94 | lost |
| `strlen/67108864/unaligned` | 2,461,258 | 2,161,098 | 5,143,027 | 2,735,274 | 0.88 | lost |
| `strchr/67108864/unaligned` | 2,429,484 | 2,396,639 | 9,023,941 | 45,642,311 | 0.99 | level |
| `strcmp/67108864/unaligned` | 4,186,255 | 5,482,690 | 23,617,523 | 23,651,417 | 1.31 | won |
| `strcpy/67108864/unaligned` | 7,342,230 | 7,547,732 | 27,091,238 | 7,961,072 | 1.03 | level |
| `memcpy/mixed` | 3.55 | 3.74 | 22.8 | 3.95 | 1.05 | won |
| `memset/mixed` | 3.89 | 3.4 | 3.99 | 4.09 | 0.87 | lost |
| `strlen/mixed` | 2.84 | 2.8 | 5.38 | 2.47 | 0.87 | lost |
| `strcmp/mixed` | 5.22 | 3.37 | 7.22 | 6.71 | 0.65 | lost |
| `strstr/70/found` | 17.3 | 11.7 | 9.67 | 29.3 | 0.56 | lost |
| `strstr/64K/missing` | 7,735 | 10,417 | 21,910 | 54,656 | 1.35 | won |
| `strstr/20K/hostile` | 1,436 | 100,375 | 33,569 | 1,348,541 | 23.37 | won |

## recorded: 15 won, 15 level, 4 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `bash/memchr` | 2 | 1.67 | 4.17 | 4.34 | 0.83 | lost |
| `bash/memcpy` | 2.4 | 2.92 | 7.96 | 2.92 | 1.22 | won |
| `bash/memset` | 1.67 | 1.67 | 2.33 | 2 | 1.00 | level |
| `bash/strchr` | 2.03 | 2.37 | 5.89 | 3.35 | 1.17 | won |
| `bash/strcmp` | 2.12 | 2.31 | 5.09 | 4.38 | 1.09 | won |
| `bash/strcpy` | 2.14 | 2.97 | 4.91 | 3.24 | 1.39 | won |
| `bash/strlen` | 1.72 | 1.71 | 3.81 | 2.08 | 0.99 | level |
| `bash/strncmp` | 2.22 | 2 | 2.33 |  | 0.90 | lost |
| `coreutils/memchr` | 2.14 | 2.37 | 12.4 | 14.8 | 1.11 | won |
| `coreutils/memcmp` | 2.44 | 2.35 | 5.44 | 5.04 | 0.96 | level |
| `coreutils/memcpy` | 2.44 | 3.21 | 8.3 | 3.96 | 1.31 | won |
| `coreutils/strlen` | 1.89 | 2.03 | 3.71 | 2.15 | 1.08 | won |
| `git/memchr` | 2.02 | 2.02 | 4.67 | 3.93 | 1.00 | level |
| `git/memcpy` | 2.35 | 2.85 | 8.11 | 4.58 | 1.21 | won |
| `git/strncmp` | 2.19 | 2.83 | 2.71 |  | 1.24 | won |
| `node/memcmp` | 2.05 | 2.05 | 10.1 | 6.68 | 1.00 | level |
| `node/memcpy` | 4.71 | 5.08 | 10.9 | 6.28 | 1.08 | won |
| `node/memmove` | 2.63 | 3.07 | 11.3 | 3.36 | 1.17 | won |
| `node/memset` | 2.48 | 2.55 | 4.09 | 3.75 | 1.03 | level |
| `perl/memchr` | 2.46 | 2.44 | 11.6 | 9.35 | 0.99 | level |
| `perl/memcmp` | 1.67 | 1.67 | 5.6 | 4.83 | 1.00 | level |
| `perl/memcpy` | 2.2 | 2.63 | 8.02 | 2.92 | 1.20 | won |
| `perl/memmove` | 2.46 | 2.33 | 9.11 | 4.03 | 0.95 | lost |
| `python3/memcmp` | 2.17 | 2.15 | 3.9 | 5.06 | 0.99 | level |
| `python3/memcpy` | 3.23 | 3.59 | 9.04 | 4.25 | 1.11 | won |
| `python3/memmove` | 4 | 4.14 | 7.67 | 4.8 | 1.04 | level |
| `python3/memset` | 2.57 | 2.67 | 5.64 | 4.46 | 1.04 | level |
| `python3/strchr` | 2 | 2 | 9.05 | 11.3 | 1.00 | level |
| `python3/strlen` | 2.08 | 2.1 | 5.64 | 2.67 | 1.01 | level |
| `sed/memcpy` | 3.15 | 3.3 | 8.57 | 3.59 | 1.05 | level |
| `sqlite3/memcmp` | 2.07 | 2.05 | 9.92 | 3.59 | 0.99 | level |
| `sqlite3/memcpy` | 2.27 | 2.55 | 11.4 | 2.9 | 1.13 | won |
| `sqlite3/memmove` | 2.36 | 2.35 | 6.05 | 1.7 | 0.72 | lost |
| `sqlite3/memset` | 1.95 | 2.18 | 2.55 | 2.51 | 1.12 | won |

## numbers: 28 won, 3 level, 17 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `snprintf/%d` | 22.3 | 33.7 | 73.6 | 33.6 | 1.51 | won |
| `snprintf/%5u|%-8x` | 85.7 | 68 | 154 | 71 | 0.79 | lost |
| `snprintf/%s:%d: %s` | 42.5 | 70.4 | 191 | 70.3 | 1.65 | won |
| `snprintf/%.2f` | 112 | 162 | 223 | 157 | 1.40 | won |
| `snprintf/%g` | 130 | 167 | 227 | 161 | 1.24 | won |
| `snprintf/%.17g` | 146 | 270 | 251 | 267 | 1.72 | won |
| `snprintf/%e/big` | 162 | 379 | 671 | 383 | 2.34 | won |
| `snprintf/%f/tiny` | 81.1 | 204 | 439 | 207 | 2.52 | won |
| `snprintf/%Lf` | 132 | 208 | 241 | 204 | 1.54 | won |
| `strtod/short` | 12.5 | 50 | 217 | 25.1 | 2.00 | won |
| `strtod/17` | 21.7 | 77 | 204 | 49.1 | 2.27 | won |
| `strtod/exponents` | 25.7 | 117 | 1,495 | 61.2 | 2.38 | won |
| `strtod/halfway` | 260 | 83.3 | 492 | 4,715 | 0.32 | lost |
| `strtol/10` | 18.8 | 16.1 | 13.9 | 15.8 | 0.74 | lost |
| `strtoul/16` | 18.4 | 14.9 | 13.1 | 17.5 | 0.71 | lost |
| `sscanf/%d %s %f` | 146 | 139 | 366 | 140 | 0.96 | level |
| `qsort/ints` | 7,387,051 | 10,496,597 | 66,220,712 | 4,380,606 | 0.59 | lost |
| `qsort/100` | 2,278 | 2,121 | 23,552 | 1,900 | 0.83 | lost |
| `qsort/sorted` | 326 | 1,173 | 1,469 | 1,729 | 3.59 | won |
| `qsort/strings` | 551,091 | 662,882 | 2,525,524 | 401,952 | 0.73 | lost |
| `exp` | 4.8 | 4.67 | 4.39 |  | 0.91 | lost |
| `log` | 4.92 | 4.42 | 5.61 |  | 0.90 | lost |
| `pow` | 12.8 | 11.9 | 16.2 |  | 0.94 | lost |
| `sin` | 9.7 | 10.9 | 9.44 |  | 0.97 | level |
| `sin/large` | 134 | 104 | 105 | 19.6 | 0.15 | lost |
| `atan2` | 15.5 | 14.1 | 11 |  | 0.71 | lost |
| `fputs/line` | 12.5 | 20.5 | 52 |  | 1.64 | won |
| `putc_unlocked` | 0.766 | 0.93 | 2.99 |  | 1.21 | won |
| `fgets/line` | 12.3 | 19.2 | 40.6 |  | 1.57 | won |
| `getline` | 12.7 | 17.4 | 34.5 |  | 1.36 | won |
| `getc` | 3.07 | 2.21 | 2.56 |  | 0.72 | lost |
| `fread/4K` | 344 | 664 | 852 |  | 1.93 | won |
| `fprintf/%d %s` | 40.8 | 55.9 | 122 |  | 1.37 | won |
| `fwrite/100` | 11.6 | 27 | 78 |  | 2.32 | won |
| `regexec/short/0` | 96.2 | 86 | 334 |  | 0.89 | lost |
| `regexec/20K/0` | 185 | 205 | 299 |  | 1.11 | won |
| `regexec/short/1` | 468 | 985 | 1,274 |  | 2.11 | won |
| `regexec/20K/1` | 33,728 | 65,468 | 305,975 |  | 1.94 | won |
| `regexec/short/2` | 26.9 | 70.2 | 557 |  | 2.61 | won |
| `regexec/20K/2` | 162 | 188 | 118,323 |  | 1.16 | won |
| `regexec/short/3` | 65.3 | 101 | 794 |  | 1.54 | won |
| `regexec/20K/3` | 13,495 | 20,118 | 184,527 |  | 1.49 | won |
| `regcomp` | 176 | 4,319 | 18,006 |  | 24.53 | won |
| `localtime_r` | 37.7 | 34.7 | 161 |  | 0.92 | lost |
| `mktime` | 87.7 | 1,535 | 317 |  | 3.62 | won |
| `strftime` | 96.3 | 68.4 | 568 |  | 0.71 | lost |
| `clock_gettime` | 28.3 | 28 | 28.3 |  | 0.99 | level |
| `getenv/missing` | 41.7 | 28 | 139 |  | 0.67 | lost |

## threads: 5 won, 1 level, 2 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `pthread_create+join` | 54,938 | 65,128 | 61,608 | 1.12 | won |
| `mutex/alone` | 5.36 | 8.83 | 5.33 | 1.00 | level |
| `rwlock/read` | 5.45 | 8.41 | 6.91 | 1.27 | won |
| `sem/alone` | 6.18 | 6.78 | 8 | 1.10 | won |
| `mutex/contended/few` | 18.2 | 26.2 | 61.3 | 1.44 | won |
| `mutex/contended/many` | 26.4 | 31.6 | 184 | 1.20 | won |
| `cond/pingpong` | 17,308 | 12,094 | 16,135 | 0.70 | lost |
| `sem/pingpong` | 15,276 | 13,663 | 296 | 0.02 | lost |

## heap: 3 won, 13 level, 16 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `one-block/1` | 10.2 | 8.43 | 278 | 6.41 | 12.1 | 8.58 | 0.63 | lost |
| `one-block/1/memory-KB` | 1,640 | 1,640 | 1,640 | 3,316 | 1,640 | 4,736 | 1.00 | level |
| `thousand-live/1` | 8.79 | 11.3 | 67.5 | 8.24 | 12.4 | 8.55 | 0.94 | lost |
| `thousand-live/1/memory-KB` | 1,640 | 1,664 | 1,640 | 5,374 | 2,432 | 5,760 | 1.00 | level |
| `freed-by-others/1` | 15 | 17.3 | 78 | 9.9 | 13.8 | 11 | 0.66 | lost |
| `freed-by-others/1/memory-KB` | 1,640 | 2,048 | 1,640 | 5,406 | 2,944 | 6,144 | 1.00 | level |
| `big/1` | 28.6 | 898 | 14,240 | 454 | 621 | 11.2 | 0.39 | lost |
| `big/1/memory-KB` | 9,536 | 3,460 | 1,640 | 11,520 | 5,632 | 14,208 | 0.17 | lost |
| `growing/1` | 108 | 108 | 1,034 | 198 | 258 | 105 | 0.97 | level |
| `growing/1/memory-KB` | 1,640 | 1,640 | 1,640 | 3,316 | 1,640 | 4,736 | 1.00 | level |
| `one-block/4` | 2.64 | 2.27 | 1,686 | 2.05 | 3.09 | 5.98 | 0.78 | lost |
| `one-block/4/memory-KB` | 1,640 | 1,640 | 1,640 | 5,376 | 1,920 | 4,736 | 1.00 | level |
| `thousand-live/4` | 2.35 | 3.04 | 743 | 2.8 | 3.68 | 2.46 | 1.05 | level |
| `thousand-live/4/memory-KB` | 4,096 | 4,352 | 2,432 | 11,542 | 5,504 | 8,448 | 0.59 | lost |
| `freed-by-others/4` | 17.4 | 33.2 | 601 | 54.9 | 18.6 | 17.2 | 0.99 | level |
| `freed-by-others/4/memory-KB` | 3,712 | 2,432 | 1,640 | 9,518 | 5,376 | 10,624 | 0.44 | lost |
| `big/4` | 8.06 | 323 | 26,731 | 341 | 155 | 38.9 | 4.82 | won |
| `big/4/memory-KB` | 31,808 | 10,690 | 1,640 | 50,468 | 18,176 | 47,368 | 0.05 | lost |
| `growing/4` | 26.1 | 27 | 20,424 | 54.9 | 68 | 76.4 | 1.03 | level |
| `growing/4/memory-KB` | 1,640 | 1,640 | 1,640 | 5,376 | 1,920 | 4,736 | 1.00 | level |
| `one-block/16` | 0.71 | 0.677 | 1,694 | 0.629 | 0.821 | 1.96 | 0.88 | lost |
| `one-block/16/memory-KB` | 1,640 | 1,640 | 1,640 | 13,618 | 3,584 | 4,736 | 1.00 | level |
| `thousand-live/16` | 0.756 | 0.952 | 1,379 | 0.887 | 1.05 | 0.909 | 1.17 | won |
| `thousand-live/16/memory-KB` | 16,320 | 14,912 | 9,024 | 32,186 | 17,920 | 19,712 | 0.55 | lost |
| `freed-by-others/16` | 7.66 | 16.5 | 902 | 24.7 | 7.03 | 6.27 | 0.82 | lost |
| `freed-by-others/16/memory-KB` | 10,368 | 3,712 | 1,640 | 21,888 | 13,568 | 21,888 | 0.16 | lost |
| `big/16` | 2.59 | 229 | 24,880 | 149 | 45.3 | 868 | 17.50 | won |
| `big/16/memory-KB` | 108,608 | 39,094 | 6,416 | 132,616 | 68,416 | 70,682 | 0.06 | lost |
| `growing/16` | 8.73 | 8.36 | 25,139 | 18.4 | 21.2 | 37.6 | 0.96 | level |
| `growing/16/memory-KB` | 1,640 | 1,640 | 1,640 | 11,560 | 3,584 | 4,736 | 1.00 | level |
| `a-second-after-freeing-all/1/memory-KB` | 1,764 | 7,860 | 112 | 81,190 | 69,958 | 72,480 | 0.06 | lost |
| `a-second-after-freeing-all/8/memory-KB` | 13,298 | 66,736 | 200 | 624,036 | 547,310 | 543,410 | 0.02 | lost |

## start: 3 won, 3 level, 2 lost, 1 not measured with ours

| row | blibc | glibc | glibc-dynamic | musl | musl-dynamic | x | |
|---|--:|--:|--:|--:|--:|--:|---|
| `an empty program` |  | 141 |  |  |  |  | missing |
| `hello` | 151 | 381 | 536 | 147 | 279 | 0.97 | level |
| `hello/faults` | 7 | 26 | 55 | 6 | 24 | 0.86 | lost |
| `hello/memory-KB` | 1,408 | 1,408 | 1,408 | 1,408 | 1,408 | 1.00 | level |
| `hello/system-calls` | 3 | 17 | 37 | 5 | 10 | 1.67 | won |
| `print` | 190 | 391 | 562 | 203 | 290 | 1.07 | won |
| `print/faults` | 14 | 30 | 64 | 9 | 29 | 0.64 | lost |
| `print/memory-KB` | 1,408 | 1,408 | 1,664 | 1,408 | 1,408 | 1.00 | level |
| `print/system-calls` | 5 | 18 | 40 | 11 | 11 | 2.20 | won |

## heapprograms: 0 won, 4 level, 11 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `cfrac` | 396,041 | 394,089 | 630,330 | 385,084 | 405,995 | 401,810 | 0.97 | level |
| `cfrac/faults` | 109 | 107 | 778 | 57 | 163 | 1,050 | 0.52 | lost |
| `cfrac/memory-KB` | 1,408 | 1,408 | 1,408 | 3,308 | 1,664 | 4,992 | 1.00 | level |
| `espresso` | 4,543,352 | 5,140,540 | 9,912,492 | 4,743,813 | 4,866,782 | 4,687,468 | 1.03 | level |
| `espresso/faults` | 523 | 714 | 427,636 | 66 | 477 | 1,348 | 0.13 | lost |
| `espresso/memory-KB` | 2,304 | 1,792 | 1,408 | 9,600 | 3,072 | 6,272 | 0.61 | lost |
| `mstress/1` | 14,900 | 19,366 | 35,499 | 12,690 | 14,151 | 19,606 | 0.85 | lost |
| `mstress/1/faults` | 855 | 2,496 | 6,174 | 64 | 1,049 | 1,777 | 0.07 | lost |
| `mstress/1/memory-KB` | 3,328 | 3,820 | 3,072 | 11,516 | 5,120 | 7,808 | 0.92 | lost |
| `mstress/4` | 124,142 | 160,664 | 522,952 | 122,333 | 249,640 | 140,156 | 0.99 | level |
| `mstress/4/faults` | 13,315 | 22,258 | 96,573 | 127 | 87,112 | 12,375 | 0.01 | lost |
| `mstress/4/memory-KB` | 52,608 | 68,688 | 38,080 | 66,844 | 46,112 | 49,664 | 0.72 | lost |
| `mstress/16` | 321,360 | 568,892 | 5,231,589 | 271,431 | 567,042 | 364,731 | 0.84 | lost |
| `mstress/16/faults` | 144,389 | 344,088 | 674,154 | 598 | 657,096 | 64,743 | 0.00 | lost |
| `mstress/16/memory-KB` | 314,496 | 482,772 | 239,400 | 329,076 | 267,064 | 257,276 | 0.76 | lost |

## programs: 8 won, 20 level, 15 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `lua/tables` | 188,200 | 204,460 | 222,859 | 1.09 | won |
| `lua/tables/faults` | 583 | 607 | 643 | 1.04 | level |
| `lua/tables/memory-KB` | 2,560 | 3,456 | 2,560 | 1.00 | level |
| `lua/strings` | 241,702 | 262,245 | 300,677 | 1.08 | won |
| `lua/strings/faults` | 5,306 | 5,089 | 5,159 | 0.96 | level |
| `lua/strings/memory-KB` | 21,248 | 20,312 | 19,228 | 0.90 | lost |
| `lua/sort` | 81,120 | 78,770 | 87,031 | 0.97 | level |
| `lua/sort/faults` | 982 | 964 | 1,056 | 0.98 | level |
| `lua/sort/memory-KB` | 4,224 | 3,920 | 3,104 | 0.73 | lost |
| `sqlite` | 123,638 | 119,880 | 170,158 | 0.97 | level |
| `sqlite/faults` | 3,399 | 2,598 | 4,732 | 0.76 | lost |
| `sqlite/memory-KB` | 14,848 | 10,624 | 10,244 | 0.69 | lost |
| `zstd/pack` | 27,906 | 27,276 | 29,036 | 0.98 | level |
| `zstd/pack/faults` | 1,538 | 1,539 | 1,520 | 0.99 | level |
| `zstd/pack/memory-KB` | 6,656 | 7,296 | 6,656 | 1.00 | level |
| `zstd/pack-4-threads` | 31,036 | 29,661 | 30,642 | 0.96 | level |
| `zstd/pack-4-threads/faults` | 1,551 | 1,546 | 1,523 | 0.98 | level |
| `zstd/pack-4-threads/memory-KB` | 6,784 | 7,296 | 6,656 | 0.98 | level |
| `zstd/unpack` | 12,273 | 11,481 | 9,984 | 0.81 | lost |
| `zstd/unpack/faults` | 960 | 963 | 944 | 0.98 | level |
| `zstd/unpack/memory-KB` | 4,352 | 4,992 | 4,096 | 0.94 | lost |
| `busybox/sort` | 28,661 | 30,775 | 88,588 | 1.07 | won |
| `busybox/sort/faults` | 1,025 | 836 | 1,754 | 0.82 | lost |
| `busybox/sort/memory-KB` | 4,736 | 4,736 | 3,328 | 0.70 | lost |
| `busybox/grep` | 9,273 | 11,094 | 42,504 | 1.20 | won |
| `busybox/grep/faults` | 52 | 65 | 28 | 0.54 | lost |
| `busybox/grep/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `busybox/awk` | 42,127 | 48,208 | 76,527 | 1.14 | won |
| `busybox/awk/faults` | 153 | 141 | 1,011 | 0.92 | lost |
| `busybox/awk/memory-KB` | 1,408 | 2,048 | 1,408 | 1.00 | level |
| `busybox/sed` | 23,334 | 26,854 | 64,588 | 1.15 | won |
| `busybox/sed/faults` | 54 | 62 | 26 | 0.48 | lost |
| `busybox/sed/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `busybox/sha256sum` | 5,642 | 6,054 | 5,722 | 1.01 | level |
| `busybox/sha256sum/faults` | 33 | 46 | 23 | 0.70 | lost |
| `busybox/sha256sum/memory-KB` | 1,408 | 1,536 | 1,408 | 1.00 | level |
| `busybox/sh` | 71,209 | 65,142 | 94,470 | 0.91 | lost |
| `busybox/sh/faults` | 39 | 49 | 24 | 0.62 | lost |
| `busybox/sh/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `redis/set` | 1,857 | 1,677 | 2,037 | 0.90 | lost |
| `redis/get` | 1,443 | 1,547 | 1,500 | 1.04 | level |
| `redis/lpush` | 1,590 | 1,733 | 3,743 | 1.09 | won |
| `redis/zadd` | 1,457 | 1,643 | 1,880 | 1.13 | won |

## debian: 17 won, 10 level, 5 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `python3/start` | 15,967 | 15,891 | 1.00 | level |
| `python3/start/memory-KB` | 7,552 | 8,192 | 1.08 | won |
| `python3/work` | 212,639 | 196,115 | 0.92 | lost |
| `python3/work/memory-KB` | 41,308 | 39,358 | 0.95 | level |
| `perl/start` | 2,261 | 2,360 | 1.04 | level |
| `perl/start/memory-KB` | 4,032 | 4,800 | 1.19 | won |
| `perl/work` | 293,759 | 319,980 | 1.09 | won |
| `perl/work/memory-KB` | 32,768 | 28,544 | 0.87 | lost |
| `node/start` | 104,507 | 117,836 | 1.13 | won |
| `node/start/memory-KB` | 49,664 | 51,404 | 1.04 | level |
| `node/work` | 337,688 | 357,441 | 1.06 | won |
| `node/work/memory-KB` | 133,368 | 125,156 | 0.94 | lost |
| `git/log` | 9,048 | 11,528 | 1.27 | won |
| `git/log/memory-KB` | 4,224 | 4,608 | 1.09 | won |
| `git/status` | 3,628 | 4,531 | 1.25 | won |
| `git/status/memory-KB` | 4,288 | 4,736 | 1.10 | won |
| `git/start` | 1,585 | 1,544 | 0.97 | level |
| `git/start/memory-KB` | 3,072 | 3,456 | 1.12 | won |
| `bash/start` | 1,568 | 1,517 | 0.97 | level |
| `bash/start/memory-KB` | 2,560 | 3,008 | 1.18 | won |
| `bash/work` | 210,850 | 214,880 | 1.02 | level |
| `bash/work/memory-KB` | 2,560 | 3,200 | 1.25 | won |
| `coreutils/sort` | 16,334 | 17,702 | 1.08 | won |
| `coreutils/sort/memory-KB` | 4,864 | 5,248 | 1.08 | won |
| `grep/pattern` | 1,599 | 1,663 | 1.04 | level |
| `grep/pattern/memory-KB` | 1,792 | 2,048 | 1.14 | won |
| `sed/replace` | 15,373 | 16,478 | 1.07 | won |
| `sed/replace/memory-KB` | 1,792 | 2,048 | 1.14 | won |
| `sqlite3/work` | 161,480 | 156,698 | 0.97 | level |
| `sqlite3/work/memory-KB` | 17,280 | 12,572 | 0.73 | lost |
| `xz/pack` | 179,201 | 160,350 | 0.89 | lost |
| `xz/pack/memory-KB` | 15,104 | 15,360 | 1.02 | level |

## shared: 10 won, 5 level, 1 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `libraries-0` | 267 | 535 | 267 | 1.00 | level |
| `libraries-0/faults` | 22 | 53.5 | 26.5 | 1.20 | won |
| `libraries-1` | 317 | 573 | 332 | 1.05 | level |
| `libraries-1/faults` | 28.5 | 57.5 | 30 | 1.05 | won |
| `libraries-5` | 472 | 756 | 534 | 1.13 | won |
| `libraries-5/faults` | 42 | 76.5 | 46.5 | 1.11 | won |
| `libraries-50` | 2,857 | 3,787 | 3,638 | 1.27 | won |
| `libraries-50/faults` | 196 | 275 | 230 | 1.17 | won |
| `git` | 1,167 | 1,169 |  | 1.00 | level |
| `git/faults` | 120 | 127 |  | 1.06 | won |
| `bash` | 1,114 | 1,345 |  | 1.21 | won |
| `bash/faults` | 116 | 128 |  | 1.10 | won |
| `python3` | 13,254 | 13,161 |  | 0.99 | level |
| `python3/faults` | 854 | 800 |  | 0.94 | lost |
| `node` | 104,907 | 115,206 |  | 1.10 | won |
| `node/faults` | 4,076 | 4,093 |  | 1.00 | level |

## size: 0 won, 3 level, 5 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `hello/bytes` | 10,720 | 692,648 | 4,528 |  | 0.42 | lost |
| `print/bytes` | 71,648 | 693,800 | 33,896 | 641,608 | 0.47 | lost |
| `lua/bytes` | 423,792 | 1,378,920 | 369,488 |  | 0.87 | lost |
| `sqlite/bytes` | 1,607,496 | 2,526,904 | 1,566,864 |  | 0.97 | level |
| `zstd/bytes` | 1,162,744 | 1,880,264 | 1,108,032 |  | 0.95 | level |
| `busybox/bytes` | 1,337,656 | 2,461,696 | 1,252,272 |  | 0.94 | lost |
| `redis/bytes` | 3,806,256 | 5,058,928 | 3,647,800 |  | 0.96 | level |
| `libc.a/code-and-data` | 1,138,814 | 1,969,538 | 688,387 |  | 0.60 | lost |

