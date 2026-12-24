# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. In `strings, avx2` the processor seems to have no AVX-512, and in `strings, plain` no AVX2 either: `bench/hide.c` answers for it, the same to every library. What each of them used then is below, by the instructions that ran. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.

**All rows against the best opponent in each: 362 won, 367 level, 239 lost, 1 not measured with ours.**

- commit e343a5a
- date 2026-12-24T17:58:44Z
- machine AMD EPYC 9555P 64-Core Processor, 16 processors, Linux 7.0.0-44-generic
- rounds 5, inputs 1, and that 4 times over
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
| strings (723) | 8.7% | 39% | 114% |
| recorded (35) | 23.3% | 50% | 123% |
| numbers (48) | 41.0% | 84% | 140% |
| threads (8) | 4.2% | 74% | 74% |
| heap (32) | 2.5% | 14% | 28% |
| start (8) | 0.6% | 12% | 12% |
| heapprograms (15) | 2.4% | 12% | 17% |
| programs (43) | 2.0% | 19% | 43% |
| debian (32) | 1.9% | 21% | 51% |
| shared (16) | 2.8% | 8% | 10% |
| size (8) | 0.0% | 0% | 0% |

## strings: 106 won, 87 level, 48 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 1.2 | 1.19 | 10.2 | 1.16 | 0.97 | level |
| `memmove/1/aligned` | 1.19 | 1.17 | 10.4 | 1.21 | 0.98 | level |
| `memset/1/aligned` | 1.3 | 1.41 | 0.96 | 1 | 0.74 | lost |
| `memcmp/1/aligned` | 0.998 | 1.35 | 1.25 | 1.2 | 1.20 | won |
| `memchr/1/aligned` | 1.46 | 1.22 | 1.68 | 1.44 | 0.84 | lost |
| `strlen/1/aligned` | 0.99 | 1.44 | 1.23 | 1.32 | 1.25 | won |
| `strchr/1/aligned` | 1.22 | 1.04 | 2.6 | 1.05 | 0.85 | lost |
| `strcmp/1/aligned` | 1.44 | 1.23 | 1.32 | 1.02 | 0.71 | lost |
| `strcpy/1/aligned` | 1.43 | 1.28 | 2.4 | 1.33 | 0.89 | lost |
| `memcpy/8/aligned` | 1.21 | 1.22 | 4.62 | 1.23 | 1.01 | level |
| `memmove/8/aligned` | 3.37 | 3.3 | 52.2 | 3.44 | 0.98 | level |
| `memset/8/aligned` | 1.15 | 1.07 | 1.2 | 1.2 | 0.93 | lost |
| `memcmp/8/aligned` | 1.42 | 1.35 | 2.77 | 1.23 | 0.87 | lost |
| `memchr/8/aligned` | 1.45 | 1.26 | 1.77 | 2.21 | 0.87 | lost |
| `strlen/8/aligned` | 1.39 | 1.34 | 1.23 | 0.984 | 0.71 | lost |
| `strchr/8/aligned` | 1.43 | 0.994 | 2.47 | 3.1 | 0.69 | lost |
| `strcmp/8/aligned` | 1.33 | 1.19 | 2.24 | 2.22 | 0.89 | lost |
| `strcpy/8/aligned` | 1.13 | 1.43 | 2.37 | 1.61 | 1.27 | won |
| `memcpy/16/aligned` | 1.25 | 1.22 | 4.59 | 1.47 | 0.98 | level |
| `memmove/16/aligned` | 3.27 | 3.56 | 53.7 | 3.63 | 1.09 | won |
| `memset/16/aligned` | 1.07 | 1 | 1.28 | 1.23 | 0.93 | lost |
| `memcmp/16/aligned` | 0.952 | 1.3 | 4.96 | 1.5 | 1.37 | won |
| `memchr/16/aligned` | 0.969 | 1.45 | 1.84 | 2.49 | 1.50 | won |
| `strlen/16/aligned` | 1.36 | 1.46 | 1.5 | 1.23 | 0.91 | lost |
| `strchr/16/aligned` | 1.38 | 1.46 | 2.73 | 5.31 | 1.06 | won |
| `strcmp/16/aligned` | 1.41 | 1.21 | 3.31 | 3.77 | 0.86 | lost |
| `strcpy/16/aligned` | 1.08 | 1.35 | 2.65 | 1.94 | 1.24 | won |
| `memcpy/31/aligned` | 1.2 | 1.2 | 9.57 | 1.49 | 1.00 | level |
| `memmove/31/aligned` | 3.51 | 3.57 | 57.8 | 3.63 | 1.02 | level |
| `memset/31/aligned` | 1.17 | 0.985 | 1.61 | 1.48 | 0.84 | lost |
| `memcmp/31/aligned` | 0.993 | 0.961 | 8.47 | 2.26 | 0.97 | level |
| `memchr/31/aligned` | 1.45 | 1.24 | 3.6 | 4.43 | 0.86 | lost |
| `strlen/31/aligned` | 1.23 | 1.02 | 3.18 | 1.24 | 0.83 | lost |
| `strchr/31/aligned` | 1.18 | 1.46 | 4.66 | 9.05 | 1.24 | won |
| `strcmp/31/aligned` | 1.22 | 1.2 | 6.29 | 7.22 | 0.98 | level |
| `strcpy/31/aligned` | 0.981 | 0.968 | 4.16 | 1.88 | 0.99 | level |
| `memcpy/64/aligned` | 1.22 | 1.41 | 4.45 | 1.43 | 1.15 | won |
| `memmove/64/aligned` | 1.28 | 1.38 | 4.5 | 1.45 | 1.08 | won |
| `memset/64/aligned` | 0.974 | 1.44 | 2.56 | 1.83 | 1.48 | won |
| `memcmp/64/aligned` | 0.972 | 1.21 | 16.3 | 2.67 | 1.24 | won |
| `memchr/64/aligned` | 1.22 | 1.45 | 4.25 | 7.84 | 1.18 | won |
| `strlen/64/aligned` | 1.16 | 1.21 | 2.85 | 1.75 | 1.04 | level |
| `strchr/64/aligned` | 1.22 | 1.21 | 5.4 | 17.3 | 0.99 | level |
| `strcmp/64/aligned` | 1.42 | 1.46 | 13.6 | 15.4 | 1.03 | level |
| `strcpy/64/aligned` | 1.18 | 1.44 | 3.89 | 3.4 | 1.22 | won |
| `memcpy/100/aligned` | 1.22 | 1.23 | 7.13 | 1.81 | 1.01 | level |
| `memmove/100/aligned` | 3.58 | 3.62 | 74.3 | 3.71 | 1.01 | level |
| `memset/100/aligned` | 1.25 | 0.952 | 2.62 | 1.99 | 0.76 | lost |
| `memcmp/100/aligned` | 1.22 | 1.45 | 24.8 | 3.43 | 1.19 | won |
| `memchr/100/aligned` | 1.25 | 1.25 | 6.76 | 12.1 | 1.00 | level |
| `strlen/100/aligned` | 1.22 | 1.2 | 4.46 | 2.21 | 0.98 | level |
| `strchr/100/aligned` | 1.21 | 1.2 | 8.66 | 25.5 | 1.00 | level |
| `strcmp/100/aligned` | 1.93 | 1.85 | 22.2 | 24.1 | 0.96 | level |
| `strcpy/100/aligned` | 1.26 | 1.63 | 6.51 | 3.66 | 1.30 | won |
| `memcpy/256/aligned` | 1.49 | 1.55 | 10.7 | 4.96 | 1.04 | level |
| `memmove/256/aligned` | 1.49 | 1.43 | 112 | 4.49 | 0.96 | level |
| `memset/256/aligned` | 1.35 | 1.2 | 10.8 | 2.49 | 0.88 | lost |
| `memcmp/256/aligned` | 1.52 | 2.12 | 88.1 | 6.62 | 1.39 | won |
| `memchr/256/aligned` | 1.4 | 1.57 | 15.5 | 29.4 | 1.12 | won |
| `strlen/256/aligned` | 1.24 | 1.29 | 10 | 4.27 | 1.04 | level |
| `strchr/256/aligned` | 1.64 | 2.48 | 19.1 | 81.3 | 1.51 | won |
| `strcmp/256/aligned` | 3.25 | 4.07 | 68.8 | 71.2 | 1.25 | won |
| `strcpy/256/aligned` | 1.71 | 3.9 | 13.1 | 8.34 | 2.29 | won |
| `memcpy/1000/aligned` | 5.26 | 5.34 | 13.5 | 11.7 | 1.01 | level |
| `memmove/1000/aligned` | 6.76 | 5.65 | 292 | 12.3 | 0.84 | lost |
| `memset/1000/aligned` | 4.02 | 4.15 | 12.4 | 7.88 | 1.03 | level |
| `memcmp/1000/aligned` | 5.65 | 8.35 | 260 | 29.2 | 1.48 | won |
| `memchr/1000/aligned` | 3.34 | 3.94 | 54.7 | 123 | 1.18 | won |
| `strlen/1000/aligned` | 3.85 | 3.65 | 37.8 | 15.6 | 0.95 | lost |
| `strchr/1000/aligned` | 5.06 | 6.84 | 72.1 | 277 | 1.35 | won |
| `strcmp/1000/aligned` | 8.69 | 9.35 | 245 | 251 | 1.08 | won |
| `strcpy/1000/aligned` | 5.31 | 7.89 | 49 | 25.8 | 1.49 | won |
| `memcpy/4096/aligned` | 16 | 16.3 | 28.6 | 44.8 | 1.02 | level |
| `memmove/4096/aligned` | 16.5 | 16.2 | 1,042 | 45.4 | 0.98 | level |
| `memset/4096/aligned` | 16.1 | 15.9 | 35.2 | 31.4 | 0.99 | level |
| `memcmp/4096/aligned` | 16.3 | 31.3 | 987 | 132 | 1.92 | won |
| `memchr/4096/aligned` | 10.9 | 14.2 | 228 | 460 | 1.31 | won |
| `strlen/4096/aligned` | 10.5 | 11.5 | 158 | 70.7 | 1.09 | won |
| `strchr/4096/aligned` | 15.3 | 20.9 | 316 | 1,008 | 1.37 | won |
| `strcmp/4096/aligned` | 22.5 | 31.6 | 975 | 966 | 1.41 | won |
| `strcpy/4096/aligned` | 16 | 29.6 | 203 | 117 | 1.85 | won |
| `memcpy/65536/aligned` | 522 | 916 | 503 | 768 | 0.96 | level |
| `memmove/65536/aligned` | 396 | 417 | 16,019 | 709 | 1.05 | won |
| `memset/65536/aligned` | 279 | 264 | 388 | 494 | 0.95 | lost |
| `memcmp/65536/aligned` | 661 | 640 | 15,591 | 1,991 | 0.97 | level |
| `memchr/65536/aligned` | 335 | 333 | 3,634 | 7,236 | 0.99 | level |
| `strlen/65536/aligned` | 362 | 347 | 2,431 | 998 | 0.96 | level |
| `strchr/65536/aligned` | 348 | 350 | 4,769 | 15,903 | 1.01 | level |
| `strcmp/65536/aligned` | 684 | 626 | 15,545 | 16,097 | 0.92 | lost |
| `strcpy/65536/aligned` | 682 | 661 | 3,325 | 1,780 | 0.97 | level |
| `memcpy/1048576/aligned` | 15,805 | 17,335 | 15,771 | 18,773 | 1.00 | level |
| `memmove/1048576/aligned` | 7,270 | 6,969 | 263,620 | 11,968 | 0.96 | level |
| `memset/1048576/aligned` | 6,122 | 6,680 | 6,173 | 8,557 | 1.01 | level |
| `memcmp/1048576/aligned` | 18,480 | 17,973 | 256,360 | 33,280 | 0.97 | level |
| `memchr/1048576/aligned` | 5,726 | 6,740 | 57,332 | 115,989 | 1.18 | won |
| `strlen/1048576/aligned` | 5,594 | 6,685 | 39,969 | 16,508 | 1.19 | won |
| `strchr/1048576/aligned` | 6,118 | 7,225 | 76,659 | 261,803 | 1.18 | won |
| `strcmp/1048576/aligned` | 18,639 | 18,372 | 254,112 | 261,898 | 0.99 | level |
| `strcpy/1048576/aligned` | 18,701 | 17,889 | 52,660 | 35,488 | 0.96 | level |
| `memcpy/16777216/aligned` | 353,832 | 357,066 | 341,863 | 557,487 | 0.97 | level |
| `memmove/16777216/aligned` | 191,999 | 195,904 | 4,123,950 | 229,504 | 1.02 | level |
| `memset/16777216/aligned` | 141,122 | 197,662 | 132,884 | 208,448 | 0.94 | lost |
| `memcmp/16777216/aligned` | 385,849 | 471,188 | 4,234,938 | 640,250 | 1.22 | won |
| `memchr/16777216/aligned` | 168,122 | 171,472 | 952,210 | 1,933,812 | 1.02 | level |
| `strlen/16777216/aligned` | 164,153 | 166,386 | 640,492 | 292,970 | 1.01 | level |
| `strchr/16777216/aligned` | 159,456 | 161,369 | 1,256,496 | 4,259,464 | 1.01 | level |
| `strcmp/16777216/aligned` | 448,153 | 413,110 | 4,261,916 | 4,211,201 | 0.92 | lost |
| `strcpy/16777216/aligned` | 454,111 | 456,185 | 908,352 | 948,372 | 1.00 | level |
| `memcpy/67108864/aligned` | 2,095,255 | 2,625,431 | 1,982,355 | 3,396,899 | 0.95 | lost |
| `memmove/67108864/aligned` | 1,623,898 | 1,623,657 | 16,418,945 | 1,860,793 | 1.00 | level |
| `memset/67108864/aligned` | 814,190 | 790,126 | 815,753 | 1,886,131 | 0.97 | level |
| `memcmp/67108864/aligned` | 2,642,778 | 2,809,497 | 17,583,154 | 2,982,186 | 1.06 | won |
| `memchr/67108864/aligned` | 1,250,928 | 1,348,113 | 3,886,024 | 7,402,462 | 1.08 | won |
| `strlen/67108864/aligned` | 1,162,185 | 1,260,442 | 2,716,792 | 1,682,135 | 1.08 | won |
| `strchr/67108864/aligned` | 1,263,117 | 1,388,273 | 5,045,693 | 17,294,700 | 1.10 | won |
| `strcmp/67108864/aligned` | 2,740,923 | 2,864,099 | 17,550,346 | 17,137,137 | 1.04 | level |
| `strcpy/67108864/aligned` | 2,866,012 | 3,055,336 | 4,244,549 | 5,377,725 | 1.07 | won |
| `memcpy/1/unaligned` | 1.23 | 1.24 | 10.3 | 1.21 | 0.98 | level |
| `memmove/1/unaligned` | 1.18 | 1.21 | 10.6 | 1.22 | 1.03 | level |
| `memset/1/unaligned` | 1.43 | 1.15 | 1.45 | 0.955 | 0.67 | lost |
| `memcmp/1/unaligned` | 1.18 | 0.956 | 1.29 | 1.21 | 0.81 | lost |
| `memchr/1/unaligned` | 0.993 | 1.35 | 1.22 | 1.3 | 1.23 | won |
| `strlen/1/unaligned` | 1.39 | 0.988 | 1.23 | 1.01 | 0.71 | lost |
| `strchr/1/unaligned` | 1.43 | 1.04 | 2.41 | 1.01 | 0.71 | lost |
| `strcmp/1/unaligned` | 1.04 | 1.22 | 1.2 | 1.01 | 0.97 | level |
| `strcpy/1/unaligned` | 1.07 | 1.35 | 1.98 | 1.21 | 1.13 | won |
| `memcpy/8/unaligned` | 1.17 | 1.18 | 15.5 | 1.24 | 1.01 | level |
| `memmove/8/unaligned` | 3.29 | 3.28 | 51.3 | 3.4 | 1.00 | level |
| `memset/8/unaligned` | 1.05 | 0.999 | 1.19 | 1.01 | 0.95 | level |
| `memcmp/8/unaligned` | 0.988 | 0.989 | 2.48 | 1.19 | 1.00 | level |
| `memchr/8/unaligned` | 0.992 | 1.29 | 3.31 | 2.15 | 1.30 | won |
| `strlen/8/unaligned` | 1.19 | 1.26 | 2.41 | 1.18 | 0.99 | level |
| `strchr/8/unaligned` | 1.43 | 1.4 | 3.9 | 2.96 | 0.98 | level |
| `strcmp/8/unaligned` | 1.18 | 1.16 | 2.18 | 2.16 | 0.98 | level |
| `strcpy/8/unaligned` | 1.46 | 1.35 | 3.14 | 1.55 | 0.93 | lost |
| `memcpy/16/unaligned` | 1.27 | 1.16 | 10.2 | 1.46 | 0.91 | lost |
| `memmove/16/unaligned` | 3.32 | 3.49 | 54 | 3.54 | 1.05 | won |
| `memset/16/unaligned` | 0.934 | 1.02 | 1.43 | 1.28 | 1.10 | won |
| `memcmp/16/unaligned` | 1.05 | 1.39 | 4.62 | 1.46 | 1.33 | won |
| `memchr/16/unaligned` | 1.12 | 1.4 | 3.49 | 3.09 | 1.25 | won |
| `strlen/16/unaligned` | 1.35 | 1.19 | 2.63 | 1.2 | 0.88 | lost |
| `strchr/16/unaligned` | 1.45 | 1.04 | 4.21 | 5.21 | 0.72 | lost |
| `strcmp/16/unaligned` | 1.27 | 1.2 | 3.18 | 3.66 | 0.95 | lost |
| `strcpy/16/unaligned` | 1.42 | 1.45 | 4.05 | 1.92 | 1.02 | level |
| `memcpy/31/unaligned` | 1.02 | 1.27 | 9.47 | 1.49 | 1.24 | won |
| `memmove/31/unaligned` | 3.53 | 3.52 | 56.6 | 3.51 | 1.00 | level |
| `memset/31/unaligned` | 0.987 | 1.05 | 1.57 | 1.44 | 1.07 | won |
| `memcmp/31/unaligned` | 1.26 | 0.99 | 8.35 | 2.14 | 0.79 | lost |
| `memchr/31/unaligned` | 1.44 | 1.38 | 3.48 | 4.68 | 0.96 | level |
| `strlen/31/unaligned` | 0.962 | 1.35 | 3.03 | 1.26 | 1.31 | won |
| `strchr/31/unaligned` | 1.24 | 1.42 | 4.4 | 9.25 | 1.14 | won |
| `strcmp/31/unaligned` | 0.985 | 1.2 | 6.1 | 7.47 | 1.21 | won |
| `strcpy/31/unaligned` | 1.36 | 1.17 | 7.65 | 1.94 | 0.86 | lost |
| `memcpy/64/unaligned` | 1.21 | 1.44 | 10.2 | 1.48 | 1.19 | won |
| `memmove/64/unaligned` | 1.27 | 1.03 | 10.2 | 1.41 | 0.82 | lost |
| `memset/64/unaligned` | 0.998 | 1.08 | 2.76 | 1.99 | 1.09 | won |
| `memcmp/64/unaligned` | 1.16 | 1.17 | 16.9 | 3.02 | 1.00 | level |
| `memchr/64/unaligned` | 1.41 | 1.31 | 5.58 | 9.06 | 0.93 | lost |
| `strlen/64/unaligned` | 1.22 | 1.15 | 4.17 | 1.74 | 0.94 | lost |
| `strchr/64/unaligned` | 1.24 | 1.29 | 6.92 | 16.2 | 1.04 | level |
| `strcmp/64/unaligned` | 1.32 | 1.47 | 13.7 | 14.6 | 1.11 | won |
| `strcpy/64/unaligned` | 1.23 | 1.32 | 15.5 | 3.04 | 1.07 | won |
| `memcpy/100/unaligned` | 1.32 | 1.26 | 7.33 | 1.81 | 0.96 | level |
| `memmove/100/unaligned` | 3.5 | 3.52 | 74.1 | 3.53 | 1.01 | level |
| `memset/100/unaligned` | 1.23 | 1.41 | 2.74 | 1.91 | 1.15 | won |
| `memcmp/100/unaligned` | 1.2 | 1.47 | 24.8 | 3.38 | 1.23 | won |
| `memchr/100/unaligned` | 1.2 | 1.17 | 6.91 | 12.6 | 0.97 | level |
| `strlen/100/unaligned` | 1.23 | 1.22 | 4.74 | 2.2 | 0.99 | level |
| `strchr/100/unaligned` | 1.2 | 1.17 | 8.77 | 25.9 | 0.98 | level |
| `strcmp/100/unaligned` | 1.92 | 1.89 | 22.5 | 24 | 0.98 | level |
| `strcpy/100/unaligned` | 1.42 | 1.7 | 24 | 3.78 | 1.20 | won |
| `memcpy/256/unaligned` | 2.01 | 2.3 | 9.88 | 5.16 | 1.14 | won |
| `memmove/256/unaligned` | 1.96 | 2.18 | 112 | 5.95 | 1.11 | won |
| `memset/256/unaligned` | 1.25 | 1.18 | 12.6 | 2.72 | 0.94 | lost |
| `memcmp/256/unaligned` | 2.15 | 2.85 | 86.6 | 6.84 | 1.32 | won |
| `memchr/256/unaligned` | 1.69 | 1.71 | 16.1 | 30.7 | 1.02 | level |
| `strlen/256/unaligned` | 1.26 | 1.39 | 10.8 | 4.36 | 1.10 | won |
| `strchr/256/unaligned` | 1.69 | 2.44 | 21.6 | 81.8 | 1.45 | won |
| `strcmp/256/unaligned` | 3.52 | 3.96 | 68.4 | 70.3 | 1.13 | won |
| `strcpy/256/unaligned` | 2.02 | 3.58 | 70.4 | 7.78 | 1.77 | won |
| `memcpy/1000/unaligned` | 7.34 | 7.48 | 20.7 | 11.7 | 1.02 | level |
| `memmove/1000/unaligned` | 7.3 | 6.47 | 294 | 11.3 | 0.89 | lost |
| `memset/1000/unaligned` | 4.13 | 4.19 | 14.1 | 8.05 | 1.01 | level |
| `memcmp/1000/unaligned` | 7.08 | 10.2 | 267 | 29.5 | 1.44 | won |
| `memchr/1000/unaligned` | 3.29 | 3.9 | 56.8 | 119 | 1.19 | won |
| `strlen/1000/unaligned` | 3.8 | 3.7 | 38.8 | 15.5 | 0.97 | level |
| `strchr/1000/unaligned` | 5 | 6.88 | 74.8 | 268 | 1.38 | won |
| `strcmp/1000/unaligned` | 9.24 | 10.5 | 251 | 244 | 1.14 | won |
| `strcpy/1000/unaligned` | 5.59 | 8.56 | 252 | 25.6 | 1.53 | won |
| `memcpy/4096/unaligned` | 26.3 | 25 | 31.7 | 46.8 | 0.95 | lost |
| `memmove/4096/unaligned` | 15.4 | 16.2 | 1,052 | 45.3 | 1.06 | won |
| `memset/4096/unaligned` | 20.7 | 21.9 | 29.3 | 37 | 1.06 | won |
| `memcmp/4096/unaligned` | 24 | 39.9 | 988 | 134 | 1.67 | won |
| `memchr/4096/unaligned` | 11.4 | 14.9 | 238 | 470 | 1.32 | won |
| `strlen/4096/unaligned` | 9.95 | 11.5 | 168 | 71.8 | 1.16 | won |
| `strchr/4096/unaligned` | 15.2 | 21.1 | 308 | 1,025 | 1.39 | won |
| `strcmp/4096/unaligned` | 26.4 | 40.9 | 973 | 971 | 1.55 | won |
| `strcpy/4096/unaligned` | 21 | 34.9 | 975 | 115 | 1.66 | won |
| `memcpy/65536/unaligned` | 497 | 710 | 497 | 859 | 1.00 | level |
| `memmove/65536/unaligned` | 389 | 485 | 15,874 | 717 | 1.25 | won |
| `memset/65536/unaligned` | 323 | 289 | 380 | 512 | 0.89 | lost |
| `memcmp/65536/unaligned` | 705 | 672 | 15,563 | 2,028 | 0.95 | level |
| `memchr/65536/unaligned` | 335 | 341 | 3,581 | 7,357 | 1.02 | level |
| `strlen/65536/unaligned` | 355 | 359 | 2,440 | 1,017 | 1.01 | level |
| `strchr/65536/unaligned` | 349 | 361 | 4,691 | 15,991 | 1.03 | level |
| `strcmp/65536/unaligned` | 722 | 702 | 15,993 | 16,357 | 0.97 | level |
| `strcpy/65536/unaligned` | 696 | 683 | 16,275 | 1,823 | 0.98 | level |
| `memcpy/1048576/unaligned` | 15,511 | 17,480 | 15,244 | 19,368 | 0.98 | level |
| `memmove/1048576/unaligned` | 6,961 | 7,100 | 262,348 | 11,932 | 1.02 | level |
| `memset/1048576/unaligned` | 6,265 | 6,491 | 6,305 | 8,467 | 1.01 | level |
| `memcmp/1048576/unaligned` | 17,850 | 18,843 | 255,888 | 34,156 | 1.06 | won |
| `memchr/1048576/unaligned` | 5,895 | 6,768 | 60,272 | 118,575 | 1.15 | won |
| `strlen/1048576/unaligned` | 5,773 | 6,436 | 40,603 | 16,562 | 1.11 | won |
| `strchr/1048576/unaligned` | 5,853 | 7,234 | 79,316 | 260,331 | 1.24 | won |
| `strcmp/1048576/unaligned` | 17,943 | 19,563 | 256,996 | 258,307 | 1.09 | won |
| `strcpy/1048576/unaligned` | 17,788 | 19,088 | 255,362 | 35,903 | 1.07 | won |
| `memcpy/16777216/unaligned` | 356,836 | 415,182 | 378,948 | 564,266 | 1.06 | won |
| `memmove/16777216/unaligned` | 157,501 | 180,121 | 4,257,606 | 218,437 | 1.14 | won |
| `memset/16777216/unaligned` | 133,684 | 194,267 | 133,250 | 172,628 | 1.00 | level |
| `memcmp/16777216/unaligned` | 490,387 | 418,598 | 4,129,200 | 687,861 | 0.85 | lost |
| `memchr/16777216/unaligned` | 157,121 | 195,548 | 966,741 | 1,948,315 | 1.24 | won |
| `strlen/16777216/unaligned` | 154,048 | 175,569 | 645,509 | 309,976 | 1.14 | won |
| `strchr/16777216/unaligned` | 153,337 | 174,096 | 1,325,550 | 4,367,561 | 1.14 | won |
| `strcmp/16777216/unaligned` | 514,811 | 484,366 | 4,169,009 | 4,252,743 | 0.94 | lost |
| `strcpy/16777216/unaligned` | 516,545 | 472,278 | 4,256,620 | 959,500 | 0.91 | lost |
| `memcpy/67108864/unaligned` | 2,016,366 | 2,654,825 | 2,175,695 | 3,279,265 | 1.08 | won |
| `memmove/67108864/unaligned` | 1,588,015 | 1,840,909 | 16,902,932 | 1,777,498 | 1.12 | won |
| `memset/67108864/unaligned` | 806,319 | 805,619 | 820,311 | 1,686,842 | 1.00 | level |
| `memcmp/67108864/unaligned` | 2,649,526 | 3,133,547 | 16,807,829 | 2,977,509 | 1.12 | won |
| `memchr/67108864/unaligned` | 1,179,460 | 1,438,226 | 3,786,073 | 7,681,479 | 1.22 | won |
| `strlen/67108864/unaligned` | 1,147,822 | 1,372,030 | 2,528,255 | 1,688,765 | 1.20 | won |
| `strchr/67108864/unaligned` | 1,216,485 | 1,454,523 | 4,869,539 | 17,400,834 | 1.20 | won |
| `strcmp/67108864/unaligned` | 2,826,773 | 3,047,216 | 16,162,770 | 17,294,199 | 1.08 | won |
| `strcpy/67108864/unaligned` | 2,845,070 | 3,107,874 | 17,154,529 | 5,063,149 | 1.09 | won |
| `memcpy/mixed` | 1.33 | 1.52 | 16.3 | 1.91 | 1.14 | won |
| `memset/mixed` | 1.04 | 1.08 | 2.4 | 2.01 | 1.04 | level |
| `strlen/mixed` | 1.15 | 0.983 | 2.29 | 1.07 | 0.86 | lost |
| `strcmp/mixed` | 1.43 | 1.43 | 3.51 | 3.63 | 1.00 | level |
| `strstr/70/found` | 4.08 | 5.93 | 5.67 | 14.9 | 1.39 | won |
| `strstr/64K/missing` | 2,982 | 5,789 | 12,166 | 24,757 | 1.94 | won |
| `strstr/20K/hostile` | 621 | 71,290 | 19,519 | 954,563 | 31.43 | won |

## strings, avx2: 58 won, 115 level, 68 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 1.22 | 1.18 | 10.2 | 1.21 | 0.97 | level |
| `memmove/1/aligned` | 1.18 | 1.18 | 10.1 | 1.25 | 1.00 | level |
| `memset/1/aligned` | 1.18 | 1.01 | 1.04 | 1.02 | 0.86 | lost |
| `memcmp/1/aligned` | 1.12 | 1.18 | 1.26 | 1.2 | 1.05 | won |
| `memchr/1/aligned` | 1.18 | 1.22 | 1.73 | 0.995 | 0.84 | lost |
| `strlen/1/aligned` | 0.952 | 1.44 | 1.19 | 1.02 | 1.07 | won |
| `strchr/1/aligned` | 1.26 | 1.44 | 2.65 | 1.07 | 0.85 | lost |
| `strcmp/1/aligned` | 1.42 | 1.23 | 1.2 | 1.03 | 0.73 | lost |
| `strcpy/1/aligned` | 1.41 | 1.72 | 2.4 | 1.3 | 0.92 | lost |
| `memcpy/8/aligned` | 1.25 | 1.24 | 4.6 | 1.19 | 0.95 | level |
| `memmove/8/aligned` | 3.34 | 3.39 | 51.3 | 3.39 | 1.01 | level |
| `memset/8/aligned` | 1.17 | 1.28 | 1.22 | 0.99 | 0.84 | lost |
| `memcmp/8/aligned` | 1.42 | 1.27 | 2.81 | 1.19 | 0.84 | lost |
| `memchr/8/aligned` | 1.19 | 1.23 | 1.69 | 2.21 | 1.04 | level |
| `strlen/8/aligned` | 1.16 | 1.47 | 1.2 | 1.35 | 1.03 | level |
| `strchr/8/aligned` | 1.25 | 1.48 | 2.5 | 3.11 | 1.18 | won |
| `strcmp/8/aligned` | 1.44 | 1.23 | 2.21 | 2.32 | 0.86 | lost |
| `strcpy/8/aligned` | 1.11 | 1.41 | 2.42 | 1.6 | 1.27 | won |
| `memcpy/16/aligned` | 1.21 | 1.25 | 4.59 | 1.46 | 1.03 | level |
| `memmove/16/aligned` | 3.33 | 3.66 | 55 | 3.65 | 1.10 | won |
| `memset/16/aligned` | 1.04 | 1.28 | 1.34 | 1.22 | 1.17 | won |
| `memcmp/16/aligned` | 1 | 1.4 | 4.39 | 1.48 | 1.40 | won |
| `memchr/16/aligned` | 1.25 | 1.2 | 1.7 | 2.45 | 0.96 | level |
| `strlen/16/aligned` | 1.42 | 1.44 | 1.45 | 1.22 | 0.86 | lost |
| `strchr/16/aligned` | 1.41 | 1.48 | 2.69 | 5.31 | 1.05 | level |
| `strcmp/16/aligned` | 1.27 | 1.22 | 3.22 | 3.75 | 0.96 | level |
| `strcpy/16/aligned` | 1.19 | 1.08 | 2.68 | 1.94 | 0.91 | lost |
| `memcpy/31/aligned` | 1.22 | 1.28 | 9.44 | 1.56 | 1.05 | level |
| `memmove/31/aligned` | 3.54 | 3.78 | 58.3 | 3.64 | 1.03 | level |
| `memset/31/aligned` | 1.36 | 1.26 | 1.65 | 1.47 | 0.93 | lost |
| `memcmp/31/aligned` | 1.27 | 1.23 | 8.54 | 2.18 | 0.97 | level |
| `memchr/31/aligned` | 1.25 | 1.21 | 3.68 | 4.37 | 0.97 | level |
| `strlen/31/aligned` | 1.4 | 1.01 | 2.9 | 1.22 | 0.73 | lost |
| `strchr/31/aligned` | 1.42 | 1.02 | 4.64 | 9.04 | 0.72 | lost |
| `strcmp/31/aligned` | 1.36 | 1.2 | 6.31 | 7.27 | 0.89 | lost |
| `strcpy/31/aligned` | 1.26 | 1.05 | 4.17 | 1.85 | 0.83 | lost |
| `memcpy/64/aligned` | 1.18 | 1.4 | 4.57 | 1.47 | 1.18 | won |
| `memmove/64/aligned` | 1.25 | 1.12 | 4.57 | 1.45 | 0.90 | lost |
| `memset/64/aligned` | 1.23 | 1.02 | 2.59 | 1.69 | 0.83 | lost |
| `memcmp/64/aligned` | 1.18 | 1.02 | 16.5 | 2.87 | 0.86 | lost |
| `memchr/64/aligned` | 1.4 | 1.29 | 4.41 | 7.88 | 0.92 | lost |
| `strlen/64/aligned` | 1.17 | 1.22 | 2.92 | 1.69 | 1.04 | level |
| `strchr/64/aligned` | 1.45 | 1.58 | 5.55 | 16.7 | 1.09 | won |
| `strcmp/64/aligned` | 1.19 | 1.78 | 13.9 | 15.1 | 1.50 | won |
| `strcpy/64/aligned` | 1.47 | 1.48 | 3.96 | 3.33 | 1.01 | level |
| `memcpy/100/aligned` | 1.18 | 1.24 | 7.32 | 1.85 | 1.05 | level |
| `memmove/100/aligned` | 4.07 | 3.73 | 73.2 | 3.72 | 0.91 | lost |
| `memset/100/aligned` | 1.19 | 1.25 | 2.63 | 1.99 | 1.05 | level |
| `memcmp/100/aligned` | 1.25 | 1.32 | 24.9 | 3.42 | 1.06 | won |
| `memchr/100/aligned` | 1.67 | 1.51 | 6.69 | 12 | 0.90 | lost |
| `strlen/100/aligned` | 1.25 | 1.22 | 4.54 | 1.99 | 0.98 | level |
| `strchr/100/aligned` | 1.45 | 1.55 | 8.49 | 25.5 | 1.07 | won |
| `strcmp/100/aligned` | 1.54 | 1.57 | 22.3 | 24.1 | 1.02 | level |
| `strcpy/100/aligned` | 1.67 | 1.74 | 6.36 | 3.71 | 1.04 | level |
| `memcpy/256/aligned` | 1.55 | 1.66 | 10.6 | 4.57 | 1.07 | won |
| `memmove/256/aligned` | 1.6 | 1.69 | 112 | 4.37 | 1.05 | level |
| `memset/256/aligned` | 1.28 | 1.22 | 10.8 | 2.41 | 0.95 | level |
| `memcmp/256/aligned` | 2.17 | 2.23 | 86.6 | 6.49 | 1.03 | level |
| `memchr/256/aligned` | 2.21 | 2.14 | 15 | 29.7 | 0.97 | level |
| `strlen/256/aligned` | 2.21 | 2.21 | 10.2 | 4.15 | 1.00 | level |
| `strchr/256/aligned` | 3.27 | 3.24 | 19.2 | 80.7 | 0.99 | level |
| `strcmp/256/aligned` | 3.44 | 3.45 | 69.8 | 71.4 | 1.00 | level |
| `strcpy/256/aligned` | 3.39 | 3.15 | 13.2 | 8.07 | 0.93 | lost |
| `memcpy/1000/aligned` | 6.26 | 6.4 | 13.4 | 11.8 | 1.02 | level |
| `memmove/1000/aligned` | 6.76 | 6.47 | 290 | 11.7 | 0.96 | level |
| `memset/1000/aligned` | 4.19 | 4.21 | 12.6 | 7.84 | 1.00 | level |
| `memcmp/1000/aligned` | 8.18 | 8.12 | 258 | 28.4 | 0.99 | level |
| `memchr/1000/aligned` | 4.86 | 4.55 | 55.5 | 118 | 0.94 | lost |
| `strlen/1000/aligned` | 4.71 | 4.36 | 37.4 | 15 | 0.93 | lost |
| `strchr/1000/aligned` | 7.56 | 7.65 | 71.1 | 273 | 1.01 | level |
| `strcmp/1000/aligned` | 8.8 | 8.28 | 245 | 248 | 0.94 | lost |
| `strcpy/1000/aligned` | 7.01 | 6.91 | 48.9 | 25.4 | 0.99 | level |
| `memcpy/4096/aligned` | 22.3 | 24.1 | 29.2 | 45 | 1.08 | won |
| `memmove/4096/aligned` | 21.8 | 23.1 | 1,051 | 45.4 | 1.06 | won |
| `memset/4096/aligned` | 15.4 | 15.8 | 35.9 | 31.3 | 1.03 | level |
| `memcmp/4096/aligned` | 30.9 | 31.8 | 1,014 | 132 | 1.03 | level |
| `memchr/4096/aligned` | 16.2 | 16.8 | 234 | 464 | 1.04 | level |
| `strlen/4096/aligned` | 15.9 | 16.4 | 162 | 72.3 | 1.04 | level |
| `strchr/4096/aligned` | 25 | 27 | 312 | 1,052 | 1.08 | won |
| `strcmp/4096/aligned` | 32.3 | 33.3 | 988 | 992 | 1.03 | level |
| `strcpy/4096/aligned` | 24.2 | 25 | 211 | 118 | 1.03 | level |
| `memcpy/65536/aligned` | 509 | 773 | 511 | 750 | 1.00 | level |
| `memmove/65536/aligned` | 386 | 404 | 16,328 | 720 | 1.05 | level |
| `memset/65536/aligned` | 323 | 334 | 393 | 498 | 1.03 | level |
| `memcmp/65536/aligned` | 588 | 682 | 15,808 | 2,011 | 1.16 | won |
| `memchr/65536/aligned` | 331 | 341 | 3,762 | 7,341 | 1.03 | level |
| `strlen/65536/aligned` | 337 | 346 | 2,444 | 1,002 | 1.03 | level |
| `strchr/65536/aligned` | 430 | 420 | 4,779 | 15,877 | 0.97 | level |
| `strcmp/65536/aligned` | 644 | 617 | 15,702 | 15,991 | 0.96 | level |
| `strcpy/65536/aligned` | 668 | 687 | 3,400 | 1,801 | 1.03 | level |
| `memcpy/1048576/aligned` | 15,822 | 17,614 | 15,458 | 19,041 | 0.98 | level |
| `memmove/1048576/aligned` | 7,136 | 7,528 | 255,864 | 11,500 | 1.05 | won |
| `memset/1048576/aligned` | 6,133 | 6,570 | 6,113 | 8,257 | 1.00 | level |
| `memcmp/1048576/aligned` | 17,770 | 19,281 | 254,616 | 33,181 | 1.09 | won |
| `memchr/1048576/aligned` | 6,027 | 7,663 | 58,754 | 118,312 | 1.27 | won |
| `strlen/1048576/aligned` | 6,072 | 7,621 | 39,070 | 16,232 | 1.25 | won |
| `strchr/1048576/aligned` | 7,312 | 8,127 | 78,372 | 259,934 | 1.11 | won |
| `strcmp/1048576/aligned` | 17,825 | 18,926 | 258,648 | 258,277 | 1.06 | won |
| `strcpy/1048576/aligned` | 17,993 | 18,496 | 54,364 | 35,191 | 1.03 | level |
| `memcpy/16777216/aligned` | 350,326 | 355,344 | 342,824 | 591,566 | 0.98 | level |
| `memmove/16777216/aligned` | 174,993 | 202,573 | 4,120,864 | 238,288 | 1.16 | won |
| `memset/16777216/aligned` | 134,725 | 192,474 | 131,512 | 180,606 | 0.98 | level |
| `memcmp/16777216/aligned` | 371,387 | 469,365 | 4,266,383 | 647,700 | 1.26 | won |
| `memchr/16777216/aligned` | 133,050 | 193,806 | 934,563 | 1,917,964 | 1.46 | won |
| `strlen/16777216/aligned` | 136,712 | 174,682 | 633,241 | 274,596 | 1.28 | won |
| `strchr/16777216/aligned` | 139,419 | 167,561 | 1,283,187 | 4,193,894 | 1.20 | won |
| `strcmp/16777216/aligned` | 425,968 | 496,987 | 4,187,745 | 4,210,609 | 1.17 | won |
| `strcpy/16777216/aligned` | 426,180 | 475,855 | 974,741 | 1,024,766 | 1.12 | won |
| `memcpy/67108864/aligned` | 1,968,064 | 2,509,958 | 1,869,776 | 3,473,394 | 0.95 | level |
| `memmove/67108864/aligned` | 1,581,303 | 1,883,586 | 16,550,332 | 1,995,419 | 1.19 | won |
| `memset/67108864/aligned` | 816,876 | 810,826 | 850,556 | 1,823,433 | 0.99 | level |
| `memcmp/67108864/aligned` | 2,646,683 | 2,822,045 | 16,517,193 | 3,052,494 | 1.07 | won |
| `memchr/67108864/aligned` | 1,220,763 | 1,550,205 | 3,738,191 | 7,780,579 | 1.27 | won |
| `strlen/67108864/aligned` | 1,175,203 | 1,430,674 | 2,578,421 | 1,831,274 | 1.22 | won |
| `strchr/67108864/aligned` | 1,365,119 | 1,594,660 | 5,108,708 | 17,186,512 | 1.17 | won |
| `strcmp/67108864/aligned` | 2,684,360 | 2,671,851 | 17,605,846 | 17,175,756 | 1.00 | level |
| `strcpy/67108864/aligned` | 3,013,182 | 2,768,225 | 4,554,216 | 5,032,130 | 0.92 | lost |
| `memcpy/1/unaligned` | 1.24 | 1.22 | 10.2 | 1.19 | 0.96 | level |
| `memmove/1/unaligned` | 1.26 | 1.19 | 10.6 | 1.21 | 0.95 | lost |
| `memset/1/unaligned` | 1.21 | 1.11 | 1.06 | 1.04 | 0.86 | lost |
| `memcmp/1/unaligned` | 1.01 | 1.19 | 1.28 | 1.22 | 1.18 | won |
| `memchr/1/unaligned` | 1.21 | 1.19 | 1.27 | 1.03 | 0.85 | lost |
| `strlen/1/unaligned` | 1.32 | 0.966 | 1.24 | 0.988 | 0.73 | lost |
| `strchr/1/unaligned` | 1.27 | 1.02 | 2.44 | 1.33 | 0.80 | lost |
| `strcmp/1/unaligned` | 1.23 | 1.19 | 1.24 | 1.27 | 0.97 | level |
| `strcpy/1/unaligned` | 1.44 | 1.68 | 1.95 | 1.23 | 0.86 | lost |
| `memcpy/8/unaligned` | 1.27 | 1.2 | 16.3 | 1.23 | 0.94 | lost |
| `memmove/8/unaligned` | 3.44 | 3.35 | 53.3 | 3.44 | 0.98 | level |
| `memset/8/unaligned` | 1.19 | 1.21 | 1.48 | 0.984 | 0.82 | lost |
| `memcmp/8/unaligned` | 1.02 | 1.19 | 2.81 | 1.24 | 1.17 | won |
| `memchr/8/unaligned` | 1.2 | 1.22 | 3.14 | 2.18 | 1.02 | level |
| `strlen/8/unaligned` | 1 | 1.15 | 2.59 | 1.21 | 1.15 | won |
| `strchr/8/unaligned` | 1.26 | 0.978 | 3.88 | 3.11 | 0.78 | lost |
| `strcmp/8/unaligned` | 1.43 | 1.18 | 2.26 | 2.18 | 0.82 | lost |
| `strcpy/8/unaligned` | 1.23 | 1.04 | 3.15 | 1.61 | 0.84 | lost |
| `memcpy/16/unaligned` | 1.24 | 1.2 | 10.5 | 1.49 | 0.97 | level |
| `memmove/16/unaligned` | 3.35 | 3.48 | 55.6 | 3.6 | 1.04 | level |
| `memset/16/unaligned` | 1.17 | 1.25 | 1.26 | 1.2 | 1.03 | level |
| `memcmp/16/unaligned` | 1.39 | 1.24 | 4.66 | 1.45 | 0.89 | lost |
| `memchr/16/unaligned` | 1.25 | 1.17 | 3.66 | 3.12 | 0.94 | lost |
| `strlen/16/unaligned` | 0.998 | 1.01 | 2.65 | 1.21 | 1.02 | level |
| `strchr/16/unaligned` | 1.36 | 1.02 | 4.42 | 5.11 | 0.75 | lost |
| `strcmp/16/unaligned` | 1.51 | 1.19 | 3.17 | 3.73 | 0.78 | lost |
| `strcpy/16/unaligned` | 1.25 | 0.999 | 4.11 | 1.76 | 0.80 | lost |
| `memcpy/31/unaligned` | 1.11 | 1.24 | 9.55 | 1.43 | 1.12 | won |
| `memmove/31/unaligned` | 3.76 | 3.55 | 57.9 | 3.57 | 0.94 | lost |
| `memset/31/unaligned` | 1.25 | 1.27 | 1.63 | 1.43 | 1.02 | level |
| `memcmp/31/unaligned` | 1 | 1.06 | 8.58 | 2.2 | 1.06 | won |
| `memchr/31/unaligned` | 1.26 | 1.18 | 3.58 | 4.55 | 0.94 | lost |
| `strlen/31/unaligned` | 1.42 | 1.02 | 2.97 | 1.21 | 0.71 | lost |
| `strchr/31/unaligned` | 1.23 | 1.42 | 4.62 | 8.91 | 1.15 | won |
| `strcmp/31/unaligned` | 1.21 | 1.18 | 6.22 | 7.21 | 0.98 | level |
| `strcpy/31/unaligned` | 1.24 | 1.22 | 7.82 | 1.89 | 0.98 | level |
| `memcpy/64/unaligned` | 1.28 | 1.01 | 10.4 | 1.45 | 0.79 | lost |
| `memmove/64/unaligned` | 1.24 | 1.02 | 10.2 | 1.47 | 0.82 | lost |
| `memset/64/unaligned` | 1.23 | 1.19 | 2.82 | 1.68 | 0.97 | level |
| `memcmp/64/unaligned` | 1.22 | 0.998 | 16.6 | 2.83 | 0.82 | lost |
| `memchr/64/unaligned` | 1.43 | 1.29 | 5.78 | 8.6 | 0.90 | lost |
| `strlen/64/unaligned` | 1.2 | 1.21 | 4.01 | 1.71 | 1.00 | level |
| `strchr/64/unaligned` | 1.46 | 1.56 | 6.92 | 17 | 1.07 | won |
| `strcmp/64/unaligned` | 1.5 | 1.72 | 13.8 | 15.3 | 1.15 | won |
| `strcpy/64/unaligned` | 1.45 | 1.44 | 15.6 | 3.25 | 0.99 | level |
| `memcpy/100/unaligned` | 1.25 | 1.44 | 7.35 | 1.99 | 1.15 | won |
| `memmove/100/unaligned` | 4.12 | 3.92 | 73.6 | 3.62 | 0.88 | lost |
| `memset/100/unaligned` | 1.24 | 1.24 | 2.75 | 1.93 | 1.00 | level |
| `memcmp/100/unaligned` | 1.45 | 1.47 | 24.9 | 3.41 | 1.01 | level |
| `memchr/100/unaligned` | 1.66 | 1.46 | 7.02 | 12.7 | 0.88 | lost |
| `strlen/100/unaligned` | 1.22 | 1.25 | 4.8 | 2.22 | 1.03 | level |
| `strchr/100/unaligned` | 1.55 | 1.53 | 8.94 | 25.6 | 0.98 | level |
| `strcmp/100/unaligned` | 1.73 | 1.67 | 22.6 | 23.8 | 0.96 | level |
| `strcpy/100/unaligned` | 1.6 | 1.71 | 24.3 | 3.69 | 1.07 | won |
| `memcpy/256/unaligned` | 2.39 | 2.47 | 10 | 5.05 | 1.03 | level |
| `memmove/256/unaligned` | 2.18 | 2.2 | 110 | 5.75 | 1.01 | level |
| `memset/256/unaligned` | 1.6 | 1.61 | 12.5 | 2.65 | 1.01 | level |
| `memcmp/256/unaligned` | 4.13 | 2.93 | 81.1 | 6.74 | 0.71 | lost |
| `memchr/256/unaligned` | 2.67 | 2.39 | 16.1 | 30.1 | 0.89 | lost |
| `strlen/256/unaligned` | 2.27 | 2.21 | 10.7 | 4.2 | 0.97 | level |
| `strchr/256/unaligned` | 3.39 | 3.21 | 21.8 | 78.9 | 0.95 | lost |
| `strcmp/256/unaligned` | 4.3 | 3.96 | 69.3 | 70.9 | 0.92 | lost |
| `strcpy/256/unaligned` | 3.24 | 3.12 | 70.6 | 7.72 | 0.96 | level |
| `memcpy/1000/unaligned` | 7.71 | 7.18 | 20.2 | 11.6 | 0.93 | lost |
| `memmove/1000/unaligned` | 7.08 | 6.41 | 293 | 11.1 | 0.90 | lost |
| `memset/1000/unaligned` | 4.42 | 4.33 | 14 | 7.94 | 0.98 | level |
| `memcmp/1000/unaligned` | 10.3 | 9.92 | 263 | 29.9 | 0.96 | level |
| `memchr/1000/unaligned` | 4.92 | 4.46 | 56.8 | 121 | 0.91 | lost |
| `strlen/1000/unaligned` | 4.78 | 4.12 | 37.6 | 15.6 | 0.86 | lost |
| `strchr/1000/unaligned` | 7.73 | 7.28 | 73.4 | 275 | 0.94 | lost |
| `strcmp/1000/unaligned` | 11.7 | 10 | 247 | 253 | 0.86 | lost |
| `strcpy/1000/unaligned` | 7.84 | 7.66 | 250 | 25.7 | 0.98 | level |
| `memcpy/4096/unaligned` | 26.8 | 26.1 | 31.5 | 46.3 | 0.97 | level |
| `memmove/4096/unaligned` | 22.8 | 23.5 | 1,051 | 45.4 | 1.03 | level |
| `memset/4096/unaligned` | 22.3 | 21.6 | 28.4 | 37.3 | 0.97 | level |
| `memcmp/4096/unaligned` | 39.9 | 38.9 | 984 | 133 | 0.97 | level |
| `memchr/4096/unaligned` | 17.3 | 16.4 | 232 | 470 | 0.95 | lost |
| `strlen/4096/unaligned` | 16.1 | 16.4 | 166 | 72.4 | 1.02 | level |
| `strchr/4096/unaligned` | 25.1 | 26.4 | 296 | 1,056 | 1.05 | won |
| `strcmp/4096/unaligned` | 41.9 | 39.8 | 964 | 990 | 0.95 | lost |
| `strcpy/4096/unaligned` | 35.5 | 35.2 | 977 | 117 | 0.99 | level |
| `memcpy/65536/unaligned` | 525 | 746 | 509 | 821 | 0.97 | level |
| `memmove/65536/unaligned` | 426 | 384 | 16,000 | 722 | 0.90 | lost |
| `memset/65536/unaligned` | 329 | 334 | 381 | 499 | 1.01 | level |
| `memcmp/65536/unaligned` | 666 | 704 | 15,685 | 2,039 | 1.06 | won |
| `memchr/65536/unaligned` | 338 | 333 | 3,654 | 7,363 | 0.99 | level |
| `strlen/65536/unaligned` | 353 | 339 | 2,477 | 1,006 | 0.96 | level |
| `strchr/65536/unaligned` | 444 | 409 | 4,663 | 16,289 | 0.92 | lost |
| `strcmp/65536/unaligned` | 734 | 805 | 15,505 | 16,054 | 1.10 | won |
| `strcpy/65536/unaligned` | 674 | 676 | 16,085 | 1,825 | 1.00 | level |
| `memcpy/1048576/unaligned` | 15,383 | 17,235 | 15,781 | 19,027 | 1.03 | level |
| `memmove/1048576/unaligned` | 7,449 | 7,554 | 256,866 | 11,537 | 1.01 | level |
| `memset/1048576/unaligned` | 6,355 | 6,924 | 6,142 | 8,389 | 0.97 | level |
| `memcmp/1048576/unaligned` | 18,495 | 18,677 | 253,841 | 33,474 | 1.01 | level |
| `memchr/1048576/unaligned` | 6,720 | 7,615 | 57,011 | 117,140 | 1.13 | won |
| `strlen/1048576/unaligned` | 6,854 | 7,613 | 39,012 | 16,301 | 1.11 | won |
| `strchr/1048576/unaligned` | 7,824 | 7,883 | 75,193 | 254,827 | 1.01 | level |
| `strcmp/1048576/unaligned` | 18,836 | 19,622 | 251,287 | 259,144 | 1.04 | level |
| `strcpy/1048576/unaligned` | 18,353 | 18,271 | 256,550 | 36,183 | 1.00 | level |
| `memcpy/16777216/unaligned` | 359,630 | 356,425 | 385,027 | 535,323 | 0.99 | level |
| `memmove/16777216/unaligned` | 201,768 | 187,662 | 4,115,057 | 201,376 | 0.93 | lost |
| `memset/16777216/unaligned` | 134,175 | 191,116 | 134,181 | 174,304 | 1.00 | level |
| `memcmp/16777216/unaligned` | 436,135 | 479,280 | 4,080,865 | 670,135 | 1.10 | won |
| `memchr/16777216/unaligned` | 167,436 | 174,841 | 957,126 | 1,907,188 | 1.04 | level |
| `strlen/16777216/unaligned` | 150,793 | 160,908 | 678,608 | 279,414 | 1.07 | won |
| `strchr/16777216/unaligned` | 156,970 | 172,164 | 1,365,427 | 4,230,501 | 1.10 | won |
| `strcmp/16777216/unaligned` | 461,503 | 496,035 | 4,525,692 | 4,291,493 | 1.07 | won |
| `strcpy/16777216/unaligned` | 471,897 | 442,615 | 4,205,611 | 868,833 | 0.94 | lost |
| `memcpy/67108864/unaligned` | 2,007,243 | 2,527,314 | 2,107,779 | 3,005,641 | 1.05 | won |
| `memmove/67108864/unaligned` | 1,593,242 | 1,635,355 | 16,885,346 | 1,932,110 | 1.03 | level |
| `memset/67108864/unaligned` | 795,204 | 798,939 | 837,506 | 1,810,132 | 1.00 | level |
| `memcmp/67108864/unaligned` | 2,638,760 | 2,640,103 | 17,095,880 | 3,121,016 | 1.00 | level |
| `memchr/67108864/unaligned` | 1,266,120 | 1,292,370 | 3,851,591 | 7,777,455 | 1.02 | level |
| `strlen/67108864/unaligned` | 1,192,720 | 1,243,927 | 2,665,231 | 1,842,032 | 1.04 | level |
| `strchr/67108864/unaligned` | 1,336,887 | 1,392,691 | 5,310,388 | 18,458,629 | 1.04 | level |
| `strcmp/67108864/unaligned` | 2,663,999 | 2,700,584 | 16,322,430 | 17,187,514 | 1.01 | level |
| `strcpy/67108864/unaligned` | 2,785,921 | 2,766,303 | 17,558,280 | 4,990,789 | 0.99 | level |
| `memcpy/mixed` | 1.36 | 1.35 | 15.2 | 2 | 0.99 | level |
| `memset/mixed` | 1.33 | 1.34 | 2.29 | 1.99 | 1.01 | level |
| `strlen/mixed` | 1.41 | 1.01 | 2.25 | 1.1 | 0.71 | lost |
| `strcmp/mixed` | 1.45 | 1.39 | 3.51 | 3.67 | 0.96 | level |
| `strstr/70/found` | 4.06 | 6.36 | 5.45 | 15 | 1.34 | won |
| `strstr/64K/missing` | 2,998 | 5,820 | 12,314 | 24,822 | 1.94 | won |
| `strstr/20K/hostile` | 698 | 74,141 | 18,993 | 957,735 | 27.22 | won |

## strings, plain: 88 won, 95 level, 58 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 1.47 | 1.18 | 10 | 1.21 | 0.81 | lost |
| `memmove/1/aligned` | 0.989 | 1.18 | 10.4 | 1.21 | 1.20 | won |
| `memset/1/aligned` | 1.46 | 1.46 | 1.11 | 1.02 | 0.70 | lost |
| `memcmp/1/aligned` | 1.2 | 1.21 | 1.28 | 1.22 | 1.01 | level |
| `memchr/1/aligned` | 1.2 | 1.04 | 1.8 | 1.14 | 0.87 | lost |
| `strlen/1/aligned` | 0.99 | 1.44 | 1.32 | 1.15 | 1.16 | won |
| `strchr/1/aligned` | 1.33 | 1.44 | 2.58 | 1.41 | 1.06 | won |
| `strcmp/1/aligned` | 1.43 | 1.44 | 1.2 | 1.06 | 0.74 | lost |
| `strcpy/1/aligned` | 1.31 | 1.44 | 2.33 | 1.31 | 1.00 | level |
| `memcpy/8/aligned` | 1.23 | 1.23 | 4.39 | 1.24 | 1.00 | level |
| `memmove/8/aligned` | 3.38 | 3.34 | 50.9 | 3.38 | 0.99 | level |
| `memset/8/aligned` | 1.24 | 1.19 | 1.45 | 0.986 | 0.79 | lost |
| `memcmp/8/aligned` | 1.2 | 0.949 | 2.77 | 1.2 | 0.79 | lost |
| `memchr/8/aligned` | 1.2 | 0.977 | 1.78 | 2.15 | 0.81 | lost |
| `strlen/8/aligned` | 1.41 | 1.23 | 1.2 | 1.06 | 0.75 | lost |
| `strchr/8/aligned` | 1.24 | 0.95 | 2.42 | 3.2 | 0.77 | lost |
| `strcmp/8/aligned` | 1.29 | 1.41 | 2.18 | 2.29 | 1.09 | won |
| `strcpy/8/aligned` | 0.969 | 1.42 | 2.42 | 1.6 | 1.47 | won |
| `memcpy/16/aligned` | 1.45 | 1.2 | 4.44 | 1.47 | 0.83 | lost |
| `memmove/16/aligned` | 3.41 | 3.63 | 54.3 | 3.73 | 1.07 | won |
| `memset/16/aligned` | 0.972 | 0.947 | 1.23 | 1.22 | 0.97 | level |
| `memcmp/16/aligned` | 1.22 | 1.25 | 4.74 | 1.49 | 1.02 | level |
| `memchr/16/aligned` | 1.22 | 0.958 | 1.74 | 2.52 | 0.79 | lost |
| `strlen/16/aligned` | 1.2 | 1.21 | 1.44 | 1.29 | 1.01 | level |
| `strchr/16/aligned` | 1.59 | 1.67 | 2.6 | 5.32 | 1.05 | won |
| `strcmp/16/aligned` | 1.21 | 1.83 | 3.14 | 3.77 | 1.51 | won |
| `strcpy/16/aligned` | 1.22 | 1.88 | 2.59 | 1.9 | 1.55 | won |
| `memcpy/31/aligned` | 0.982 | 0.996 | 9.3 | 1.47 | 1.01 | level |
| `memmove/31/aligned` | 3.64 | 3.61 | 57.1 | 3.65 | 0.99 | level |
| `memset/31/aligned` | 1.4 | 1.06 | 1.57 | 1.47 | 0.76 | lost |
| `memcmp/31/aligned` | 1.23 | 1.22 | 8.25 | 2.22 | 1.00 | level |
| `memchr/31/aligned` | 1.34 | 1.34 | 3.5 | 4.46 | 1.00 | level |
| `strlen/31/aligned` | 1.21 | 1.23 | 2.87 | 1.27 | 1.01 | level |
| `strchr/31/aligned` | 1.46 | 1.69 | 4.41 | 9.47 | 1.15 | won |
| `strcmp/31/aligned` | 1.21 | 1.83 | 6.07 | 7.17 | 1.51 | won |
| `strcpy/31/aligned` | 1.21 | 3.69 | 4.04 | 1.86 | 1.53 | won |
| `memcpy/64/aligned` | 1.22 | 1.2 | 4.52 | 1.5 | 0.98 | level |
| `memmove/64/aligned` | 1.22 | 1.2 | 4.5 | 1.43 | 0.99 | level |
| `memset/64/aligned` | 1.23 | 1.21 | 2.5 | 1.78 | 0.99 | level |
| `memcmp/64/aligned` | 1.23 | 1.23 | 15.9 | 2.83 | 1.00 | level |
| `memchr/64/aligned` | 1.53 | 1.45 | 4.29 | 7.71 | 0.94 | lost |
| `strlen/64/aligned` | 1.22 | 2.15 | 2.84 | 1.64 | 1.34 | won |
| `strchr/64/aligned` | 1.96 | 2.92 | 5.41 | 16.5 | 1.49 | won |
| `strcmp/64/aligned` | 3.12 | 3.82 | 13.5 | 15 | 1.22 | won |
| `strcpy/64/aligned` | 1.92 | 3.73 | 3.87 | 3.35 | 1.75 | won |
| `memcpy/100/aligned` | 1.8 | 2.16 | 7.33 | 1.84 | 1.02 | level |
| `memmove/100/aligned` | 3.93 | 4.76 | 73 | 3.74 | 0.95 | level |
| `memset/100/aligned` | 1.46 | 1.2 | 2.6 | 2 | 0.82 | lost |
| `memcmp/100/aligned` | 2.2 | 2.1 | 24.8 | 3.49 | 0.96 | level |
| `memchr/100/aligned` | 2.3 | 1.95 | 6.67 | 12 | 0.85 | lost |
| `strlen/100/aligned` | 1.5 | 2.2 | 4.46 | 2.15 | 1.44 | won |
| `strchr/100/aligned` | 3.42 | 2.98 | 8.33 | 25.7 | 0.87 | lost |
| `strcmp/100/aligned` | 3.89 | 5.33 | 22.4 | 24 | 1.37 | won |
| `strcpy/100/aligned` | 2.3 | 6.52 | 6.3 | 3.62 | 1.57 | won |
| `memcpy/256/aligned` | 3.43 | 3.02 | 11 | 4.64 | 0.88 | lost |
| `memmove/256/aligned` | 4.46 | 3.91 | 109 | 4.41 | 0.88 | lost |
| `memset/256/aligned` | 2.05 | 2.05 | 11 | 2.45 | 1.00 | level |
| `memcmp/256/aligned` | 4.07 | 4.05 | 85.3 | 6.78 | 1.00 | level |
| `memchr/256/aligned` | 3.67 | 3.35 | 14.7 | 29.6 | 0.91 | lost |
| `strlen/256/aligned` | 3.32 | 3.22 | 9.87 | 4.27 | 0.97 | level |
| `strchr/256/aligned` | 5.12 | 5.08 | 18.8 | 80.7 | 0.99 | level |
| `strcmp/256/aligned` | 7.39 | 12.4 | 68.6 | 70.3 | 1.68 | won |
| `strcpy/256/aligned` | 4.64 | 12.9 | 13 | 8 | 1.72 | won |
| `memcpy/1000/aligned` | 11.6 | 11.3 | 13.3 | 11.8 | 0.98 | level |
| `memmove/1000/aligned` | 11.5 | 11.2 | 290 | 12.5 | 0.97 | level |
| `memset/1000/aligned` | 7.97 | 7.92 | 12.5 | 8.05 | 0.99 | level |
| `memcmp/1000/aligned` | 15.4 | 15.5 | 261 | 29.2 | 1.01 | level |
| `memchr/1000/aligned` | 8.68 | 8.79 | 55 | 132 | 1.01 | level |
| `strlen/1000/aligned` | 8.83 | 8.17 | 36.9 | 15.4 | 0.93 | lost |
| `strchr/1000/aligned` | 15.5 | 15.4 | 71.4 | 279 | 0.99 | level |
| `strcmp/1000/aligned` | 24 | 44.9 | 244 | 254 | 1.87 | won |
| `strcpy/1000/aligned` | 14.5 | 48.5 | 48.9 | 25.9 | 1.78 | won |
| `memcpy/4096/aligned` | 28.4 | 43.9 | 28.5 | 45.7 | 1.00 | level |
| `memmove/4096/aligned` | 45.3 | 44 | 1,060 | 45.6 | 0.97 | level |
| `memset/4096/aligned` | 30.4 | 30.7 | 35.8 | 32.3 | 1.01 | level |
| `memcmp/4096/aligned` | 61.5 | 60.9 | 997 | 139 | 0.99 | level |
| `memchr/4096/aligned` | 31.6 | 32.3 | 232 | 496 | 1.02 | level |
| `strlen/4096/aligned` | 31.5 | 32 | 161 | 75.7 | 1.01 | level |
| `strchr/4096/aligned` | 57 | 63 | 315 | 1,119 | 1.11 | won |
| `strcmp/4096/aligned` | 93.7 | 185 | 972 | 1,026 | 1.98 | won |
| `strcpy/4096/aligned` | 60.7 | 205 | 206 | 123 | 2.03 | won |
| `memcpy/65536/aligned` | 514 | 720 | 502 | 757 | 0.98 | level |
| `memmove/65536/aligned` | 686 | 720 | 15,877 | 755 | 1.05 | level |
| `memset/65536/aligned` | 388 | 503 | 391 | 503 | 1.01 | level |
| `memcmp/65536/aligned` | 1,046 | 1,009 | 15,289 | 1,997 | 0.96 | level |
| `memchr/65536/aligned` | 525 | 548 | 3,615 | 7,252 | 1.04 | level |
| `strlen/65536/aligned` | 513 | 553 | 2,468 | 1,003 | 1.08 | won |
| `strchr/65536/aligned` | 890 | 1,013 | 4,777 | 15,633 | 1.14 | won |
| `strcmp/65536/aligned` | 1,545 | 2,980 | 15,387 | 15,734 | 1.93 | won |
| `strcpy/65536/aligned` | 990 | 3,449 | 3,195 | 1,828 | 1.85 | won |
| `memcpy/1048576/aligned` | 14,903 | 16,598 | 14,894 | 18,433 | 1.00 | level |
| `memmove/1048576/aligned` | 11,374 | 11,575 | 252,980 | 12,025 | 1.02 | level |
| `memset/1048576/aligned` | 6,405 | 8,398 | 6,007 | 8,571 | 0.94 | lost |
| `memcmp/1048576/aligned` | 20,217 | 19,719 | 246,630 | 33,939 | 0.98 | level |
| `memchr/1048576/aligned` | 9,584 | 9,963 | 56,113 | 118,482 | 1.04 | level |
| `strlen/1048576/aligned` | 9,521 | 9,410 | 38,604 | 16,576 | 0.99 | level |
| `strchr/1048576/aligned` | 14,342 | 16,675 | 77,108 | 259,409 | 1.16 | won |
| `strcmp/1048576/aligned` | 26,076 | 50,329 | 248,513 | 259,869 | 1.93 | won |
| `strcpy/1048576/aligned` | 18,922 | 52,117 | 51,010 | 35,474 | 1.87 | won |
| `memcpy/16777216/aligned` | 330,306 | 280,411 | 376,003 | 529,604 | 0.85 | lost |
| `memmove/16777216/aligned` | 203,420 | 218,218 | 4,094,145 | 256,115 | 1.07 | won |
| `memset/16777216/aligned` | 137,857 | 193,264 | 131,688 | 171,662 | 0.96 | level |
| `memcmp/16777216/aligned` | 497,516 | 564,217 | 4,140,035 | 639,338 | 1.13 | won |
| `memchr/16777216/aligned` | 182,970 | 213,144 | 925,219 | 1,954,953 | 1.16 | won |
| `strlen/16777216/aligned` | 165,008 | 176,720 | 632,800 | 328,284 | 1.07 | won |
| `strchr/16777216/aligned` | 242,018 | 295,463 | 1,294,554 | 4,390,981 | 1.22 | won |
| `strcmp/16777216/aligned` | 593,311 | 962,425 | 4,140,454 | 4,239,544 | 1.62 | won |
| `strcpy/16777216/aligned` | 503,426 | 1,001,229 | 873,421 | 930,388 | 1.73 | won |
| `memcpy/67108864/aligned` | 2,220,243 | 2,182,504 | 1,901,680 | 3,032,524 | 0.86 | lost |
| `memmove/67108864/aligned` | 1,836,286 | 2,022,171 | 16,621,179 | 1,856,937 | 1.01 | level |
| `memset/67108864/aligned` | 799,369 | 803,687 | 807,209 | 1,834,886 | 1.01 | level |
| `memcmp/67108864/aligned` | 2,829,638 | 3,161,285 | 16,712,025 | 2,969,208 | 1.05 | level |
| `memchr/67108864/aligned` | 1,585,931 | 1,732,627 | 3,887,756 | 7,609,231 | 1.09 | won |
| `strlen/67108864/aligned` | 1,341,413 | 1,495,215 | 2,649,567 | 1,784,014 | 1.11 | won |
| `strchr/67108864/aligned` | 1,616,537 | 1,769,848 | 5,130,089 | 17,493,618 | 1.09 | won |
| `strcmp/67108864/aligned` | 2,808,285 | 4,196,415 | 16,928,609 | 17,325,881 | 1.49 | won |
| `strcpy/67108864/aligned` | 2,824,881 | 4,531,761 | 3,783,709 | 5,405,640 | 1.34 | won |
| `memcpy/1/unaligned` | 1.4 | 1.19 | 10.1 | 1.25 | 0.85 | lost |
| `memmove/1/unaligned` | 1.02 | 1.19 | 10.7 | 1.24 | 1.16 | won |
| `memset/1/unaligned` | 1.26 | 1.09 | 1.07 | 1.37 | 0.85 | lost |
| `memcmp/1/unaligned` | 1.36 | 1.16 | 1.26 | 1.24 | 0.86 | lost |
| `memchr/1/unaligned` | 1.19 | 0.921 | 1.2 | 1.01 | 0.77 | lost |
| `strlen/1/unaligned` | 1 | 1.03 | 1.2 | 1.42 | 1.03 | level |
| `strchr/1/unaligned` | 1.4 | 1.4 | 2.32 | 0.994 | 0.71 | lost |
| `strcmp/1/unaligned` | 1.3 | 1.43 | 1.18 | 1.33 | 0.91 | lost |
| `strcpy/1/unaligned` | 1.21 | 1.43 | 1.88 | 1.23 | 1.02 | level |
| `memcpy/8/unaligned` | 1.21 | 1.38 | 15.5 | 1.23 | 1.01 | level |
| `memmove/8/unaligned` | 3.37 | 3.33 | 51 | 3.44 | 0.99 | level |
| `memset/8/unaligned` | 1.01 | 1.19 | 1.26 | 1.42 | 1.17 | won |
| `memcmp/8/unaligned` | 1.25 | 1.07 | 2.62 | 1.21 | 0.85 | lost |
| `memchr/8/unaligned` | 1.22 | 0.984 | 3.18 | 2.2 | 0.81 | lost |
| `strlen/8/unaligned` | 1.03 | 0.997 | 2.6 | 1.23 | 0.97 | level |
| `strchr/8/unaligned` | 1.25 | 1.03 | 3.82 | 3.13 | 0.83 | lost |
| `strcmp/8/unaligned` | 1.22 | 1.45 | 2.23 | 2.26 | 1.18 | won |
| `strcpy/8/unaligned` | 0.967 | 2.52 | 3.03 | 1.61 | 1.67 | won |
| `memcpy/16/unaligned` | 1 | 1.4 | 10 | 1.49 | 1.40 | won |
| `memmove/16/unaligned` | 3.37 | 3.58 | 52.8 | 3.62 | 1.06 | won |
| `memset/16/unaligned` | 1.07 | 1.05 | 1.34 | 1.2 | 0.98 | level |
| `memcmp/16/unaligned` | 1.21 | 1.06 | 4.5 | 1.48 | 0.88 | lost |
| `memchr/16/unaligned` | 1.2 | 0.947 | 3.25 | 3.15 | 0.79 | lost |
| `strlen/16/unaligned` | 1.2 | 1.21 | 2.62 | 1.21 | 1.00 | level |
| `strchr/16/unaligned` | 1.53 | 1.69 | 4.03 | 5.06 | 1.11 | won |
| `strcmp/16/unaligned` | 1.22 | 2.39 | 3.24 | 3.77 | 1.95 | won |
| `strcpy/16/unaligned` | 1.25 | 2.79 | 4.23 | 1.73 | 1.39 | won |
| `memcpy/31/unaligned` | 1.22 | 1.27 | 9.28 | 1.52 | 1.04 | level |
| `memmove/31/unaligned` | 3.63 | 3.6 | 57.6 | 3.64 | 0.99 | level |
| `memset/31/unaligned` | 1.03 | 0.989 | 1.58 | 1.45 | 0.96 | level |
| `memcmp/31/unaligned` | 1.26 | 1.19 | 8.42 | 2.19 | 0.94 | lost |
| `memchr/31/unaligned` | 1.54 | 1.35 | 3.68 | 4.64 | 0.88 | lost |
| `strlen/31/unaligned` | 1.21 | 1.2 | 2.95 | 1.23 | 0.99 | level |
| `strchr/31/unaligned` | 1.43 | 1.65 | 4.48 | 9.19 | 1.15 | won |
| `strcmp/31/unaligned` | 1.24 | 2.89 | 6.03 | 7.31 | 2.33 | won |
| `strcpy/31/unaligned` | 1.2 | 3.92 | 7.62 | 1.94 | 1.62 | won |
| `memcpy/64/unaligned` | 1.19 | 1.2 | 10.2 | 1.48 | 1.01 | level |
| `memmove/64/unaligned` | 1.2 | 1.19 | 10.3 | 1.49 | 0.99 | level |
| `memset/64/unaligned` | 1.21 | 1.2 | 2.78 | 1.7 | 0.99 | level |
| `memcmp/64/unaligned` | 1.22 | 1.19 | 16.5 | 2.82 | 0.98 | level |
| `memchr/64/unaligned` | 1.76 | 1.55 | 5.64 | 8.73 | 0.88 | lost |
| `strlen/64/unaligned` | 1.29 | 2.11 | 3.91 | 1.61 | 1.25 | won |
| `strchr/64/unaligned` | 1.94 | 2.82 | 7.05 | 16.9 | 1.45 | won |
| `strcmp/64/unaligned` | 3.25 | 4.38 | 13.8 | 15.5 | 1.34 | won |
| `strcpy/64/unaligned` | 1.62 | 6.5 | 15.6 | 3.22 | 1.99 | won |
| `memcpy/100/unaligned` | 1.93 | 2.91 | 7.12 | 1.9 | 0.98 | level |
| `memmove/100/unaligned` | 3.9 | 5.4 | 73.7 | 3.64 | 0.93 | lost |
| `memset/100/unaligned` | 1.46 | 1.35 | 2.76 | 2 | 0.92 | lost |
| `memcmp/100/unaligned` | 2.47 | 2.33 | 24.6 | 3.44 | 0.94 | lost |
| `memchr/100/unaligned` | 2.46 | 2.02 | 6.94 | 12.7 | 0.82 | lost |
| `strlen/100/unaligned` | 1.5 | 2.08 | 4.72 | 2.33 | 1.39 | won |
| `strchr/100/unaligned` | 3.7 | 2.85 | 8.82 | 26 | 0.77 | lost |
| `strcmp/100/unaligned` | 4.43 | 6.59 | 22.6 | 24.5 | 1.49 | won |
| `strcpy/100/unaligned` | 2.59 | 6.87 | 24.2 | 3.77 | 1.45 | won |
| `memcpy/256/unaligned` | 4.57 | 5.24 | 10.1 | 5.26 | 1.15 | won |
| `memmove/256/unaligned` | 5.94 | 5.47 | 111 | 5.85 | 0.92 | lost |
| `memset/256/unaligned` | 2.75 | 2.69 | 12.8 | 2.72 | 0.98 | level |
| `memcmp/256/unaligned` | 4.92 | 4.93 | 85.3 | 6.89 | 1.00 | level |
| `memchr/256/unaligned` | 4.31 | 3.63 | 16.1 | 31.4 | 0.84 | lost |
| `strlen/256/unaligned` | 3.28 | 3.18 | 10.6 | 4.16 | 0.97 | level |
| `strchr/256/unaligned` | 5.03 | 5.13 | 21.4 | 82.3 | 1.02 | level |
| `strcmp/256/unaligned` | 7.78 | 12.8 | 69.5 | 70.6 | 1.64 | won |
| `strcpy/256/unaligned` | 4.48 | 14.7 | 71.8 | 7.94 | 1.77 | won |
| `memcpy/1000/unaligned` | 11.7 | 16.3 | 20.6 | 12 | 1.03 | level |
| `memmove/1000/unaligned` | 11.8 | 11.5 | 292 | 11.3 | 0.95 | level |
| `memset/1000/unaligned` | 8.17 | 8 | 14.2 | 8.09 | 0.98 | level |
| `memcmp/1000/unaligned` | 19.4 | 17.6 | 260 | 30.7 | 0.91 | lost |
| `memchr/1000/unaligned` | 8.77 | 8.86 | 56.7 | 121 | 1.01 | level |
| `strlen/1000/unaligned` | 9.08 | 8.07 | 38.3 | 15.8 | 0.89 | lost |
| `strchr/1000/unaligned` | 15.9 | 15.3 | 72.9 | 278 | 0.96 | level |
| `strcmp/1000/unaligned` | 26.3 | 46.9 | 250 | 254 | 1.78 | won |
| `strcpy/1000/unaligned` | 15 | 51.3 | 251 | 25.8 | 1.73 | won |
| `memcpy/4096/unaligned` | 29 | 61.4 | 31.8 | 46.5 | 1.10 | won |
| `memmove/4096/unaligned` | 46.7 | 43.8 | 1,056 | 45.4 | 0.94 | lost |
| `memset/4096/unaligned` | 36.5 | 35.5 | 29.2 | 37.4 | 0.80 | lost |
| `memcmp/4096/unaligned` | 76.4 | 67.9 | 1,018 | 132 | 0.89 | lost |
| `memchr/4096/unaligned` | 33.2 | 31.8 | 242 | 469 | 0.96 | level |
| `strlen/4096/unaligned` | 32.1 | 31.8 | 167 | 72.8 | 0.99 | level |
| `strchr/4096/unaligned` | 57.9 | 61.1 | 324 | 1,039 | 1.06 | won |
| `strcmp/4096/unaligned` | 103 | 181 | 1,003 | 989 | 1.77 | won |
| `strcpy/4096/unaligned` | 62 | 207 | 1,014 | 116 | 1.87 | won |
| `memcpy/65536/unaligned` | 516 | 964 | 513 | 895 | 0.99 | level |
| `memmove/65536/unaligned` | 707 | 712 | 16,246 | 724 | 1.01 | level |
| `memset/65536/unaligned` | 404 | 493 | 385 | 502 | 0.95 | level |
| `memcmp/65536/unaligned` | 1,301 | 1,142 | 15,934 | 2,052 | 0.88 | lost |
| `memchr/65536/unaligned` | 529 | 533 | 3,707 | 7,398 | 1.01 | level |
| `strlen/65536/unaligned` | 518 | 531 | 2,518 | 1,014 | 1.02 | level |
| `strchr/65536/unaligned` | 904 | 1,002 | 4,767 | 16,264 | 1.11 | won |
| `strcmp/65536/unaligned` | 1,720 | 3,042 | 16,179 | 16,155 | 1.77 | won |
| `strcpy/65536/unaligned` | 1,003 | 3,457 | 16,391 | 1,887 | 1.88 | won |
| `memcpy/1048576/unaligned` | 15,873 | 18,270 | 15,512 | 18,444 | 0.98 | level |
| `memmove/1048576/unaligned` | 11,385 | 11,386 | 262,534 | 11,786 | 1.00 | level |
| `memset/1048576/unaligned` | 6,193 | 8,218 | 6,296 | 8,398 | 1.02 | level |
| `memcmp/1048576/unaligned` | 22,907 | 20,861 | 254,222 | 33,560 | 0.91 | lost |
| `memchr/1048576/unaligned` | 9,289 | 9,692 | 57,953 | 118,550 | 1.04 | level |
| `strlen/1048576/unaligned` | 9,124 | 9,355 | 39,199 | 16,581 | 1.03 | level |
| `strchr/1048576/unaligned` | 14,392 | 16,553 | 75,996 | 256,040 | 1.15 | won |
| `strcmp/1048576/unaligned` | 28,848 | 48,363 | 251,542 | 260,932 | 1.68 | won |
| `strcpy/1048576/unaligned` | 19,251 | 54,108 | 251,382 | 35,952 | 1.87 | won |
| `memcpy/16777216/unaligned` | 352,329 | 277,307 | 352,218 | 557,245 | 0.79 | lost |
| `memmove/16777216/unaligned` | 207,201 | 213,120 | 4,152,533 | 232,269 | 1.03 | level |
| `memset/16777216/unaligned` | 141,676 | 190,441 | 130,380 | 179,254 | 0.92 | lost |
| `memcmp/16777216/unaligned` | 615,024 | 558,218 | 4,244,912 | 632,258 | 0.91 | lost |
| `memchr/16777216/unaligned` | 201,092 | 208,358 | 951,556 | 1,948,300 | 1.04 | level |
| `strlen/16777216/unaligned` | 200,210 | 198,162 | 639,348 | 304,977 | 0.99 | level |
| `strchr/16777216/unaligned` | 257,852 | 274,428 | 1,246,417 | 4,308,345 | 1.06 | won |
| `strcmp/16777216/unaligned` | 686,871 | 910,676 | 4,097,350 | 4,289,567 | 1.33 | won |
| `strcpy/16777216/unaligned` | 503,385 | 1,000,221 | 4,164,741 | 890,173 | 1.77 | won |
| `memcpy/67108864/unaligned` | 2,129,126 | 1,966,440 | 2,120,808 | 3,137,742 | 0.92 | lost |
| `memmove/67108864/unaligned` | 1,804,910 | 1,727,924 | 17,108,066 | 1,820,579 | 0.96 | level |
| `memset/67108864/unaligned` | 830,734 | 783,816 | 817,916 | 1,727,519 | 0.94 | lost |
| `memcmp/67108864/unaligned` | 2,890,039 | 2,701,244 | 17,529,847 | 3,082,779 | 0.93 | lost |
| `memchr/67108864/unaligned` | 1,537,083 | 1,506,501 | 3,875,887 | 7,711,104 | 0.98 | level |
| `strlen/67108864/unaligned` | 1,428,672 | 1,390,967 | 2,700,697 | 1,826,438 | 0.97 | level |
| `strchr/67108864/unaligned` | 1,602,725 | 1,584,339 | 5,123,648 | 18,663,545 | 0.99 | level |
| `strcmp/67108864/unaligned` | 3,515,326 | 3,582,667 | 16,166,316 | 17,284,138 | 1.02 | level |
| `strcpy/67108864/unaligned` | 3,004,890 | 4,529,819 | 17,275,751 | 5,073,949 | 1.51 | won |
| `memcpy/mixed` | 1.4 | 1.67 | 15.8 | 1.97 | 1.19 | won |
| `memset/mixed` | 1.38 | 1.4 | 2.27 | 2.06 | 1.02 | level |
| `strlen/mixed` | 1.2 | 1.11 | 2.29 | 1.09 | 0.92 | lost |
| `strcmp/mixed` | 1.25 | 1.73 | 3.62 | 3.63 | 1.38 | won |
| `strstr/70/found` | 4.3 | 6.92 | 5.64 | 14.6 | 1.31 | won |
| `strstr/64K/missing` | 5,798 | 6,169 | 12,421 | 24,461 | 1.06 | won |
| `strstr/20K/hostile` | 1,008 | 73,220 | 19,842 | 503,305 | 19.68 | won |

## recorded: 19 won, 9 level, 7 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `bash/memchr` | 1.41 | 1.46 | 2.58 | 2.13 | 1.03 | level |
| `bash/memcpy` | 1.43 | 1.59 | 11.3 | 1.77 | 1.12 | won |
| `bash/memset` | 1 | 1.45 | 1.44 | 1.22 | 1.22 | won |
| `bash/strchr` | 1.72 | 1.52 | 3.35 | 1.74 | 0.88 | lost |
| `bash/strcmp` | 1.33 | 1.7 | 2.22 | 2.01 | 1.28 | won |
| `bash/strcpy` | 1.25 | 1.73 | 2.87 | 1.97 | 1.39 | won |
| `bash/strlen` | 1.22 | 1.24 | 2.24 | 1.53 | 1.01 | level |
| `bash/strncmp` | 1.43 | 1.45 | 1.26 |  | 0.88 | lost |
| `coreutils/memchr` | 2.37 | 2.01 | 13.2 | 25 | 0.85 | lost |
| `coreutils/memcmp` | 1.51 | 1.83 | 5.55 | 2.85 | 1.21 | won |
| `coreutils/memcpy` | 1.47 | 1.72 | 10.5 | 2.65 | 1.17 | won |
| `coreutils/strlen` | 1.3 | 1.27 | 2.55 | 1.3 | 0.98 | level |
| `git/memchr` | 1.2 | 1.25 | 2.6 | 2.31 | 1.04 | level |
| `git/memcpy` | 1.5 | 1.77 | 11.7 | 1.95 | 1.18 | won |
| `git/strncmp` | 1.27 | 1.71 | 1.65 |  | 1.30 | won |
| `grep/memchr` | 1.42 | 1.54 | 12.8 | 15.7 | 1.08 | won |
| `node/memcmp` | 1.28 | 1.77 | 7.37 | 4.79 | 1.38 | won |
| `node/memcpy` | 2.15 | 2.33 | 11.2 | 3.49 | 1.08 | won |
| `node/memmove` | 1.34 | 1.7 | 17.4 | 1.5 | 1.12 | won |
| `node/memset` | 1.4 | 1.66 | 2.27 | 1.94 | 1.18 | won |
| `perl/memchr` | 1.81 | 1.33 | 9.05 | 7.21 | 0.73 | lost |
| `perl/memcmp` | 1.04 | 0.985 | 4.32 | 4.06 | 0.95 | lost |
| `perl/memcpy` | 1.48 | 1.73 | 9.58 | 2.06 | 1.17 | won |
| `perl/memmove` | 1.65 | 1.75 | 14.1 | 2.96 | 1.06 | won |
| `python3/memcmp` | 1.36 | 1.38 | 2.2 | 3.74 | 1.01 | level |
| `python3/memcpy` | 2.3 | 2.17 | 15.1 | 2.84 | 0.95 | lost |
| `python3/memmove` | 2.22 | 2.29 | 6.07 | 3.8 | 1.03 | level |
| `python3/memset` | 1.33 | 1.56 | 3.61 | 2.39 | 1.17 | won |
| `python3/strchr` | 1.45 | 1.47 | 7.38 | 8.4 | 1.01 | level |
| `python3/strlen` | 1.46 | 1.86 | 3.08 | 1.49 | 1.02 | level |
| `sed/memcpy` | 1.47 | 1.57 | 14.8 | 2.36 | 1.07 | won |
| `sqlite3/memcmp` | 1.28 | 1.3 | 7.23 | 3.12 | 1.02 | level |
| `sqlite3/memcpy` | 1.54 | 1.74 | 12.8 | 1.9 | 1.13 | won |
| `sqlite3/memmove` | 1.24 | 1.5 | 10.2 | 1 | 0.81 | lost |
| `sqlite3/memset` | 1.04 | 1.1 | 1.35 | 1.32 | 1.06 | won |

## numbers: 39 won, 6 level, 3 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `snprintf/%d` | 14.3 | 21.8 | 67 | 21.8 | 1.53 | won |
| `snprintf/%5u|%-8x` | 35.1 | 42.8 | 194 | 43 | 1.22 | won |
| `snprintf/%s:%d: %s` | 27 | 41.4 | 238 | 42.8 | 1.53 | won |
| `snprintf/%.2f` | 75.8 | 108 | 197 | 110 | 1.42 | won |
| `snprintf/%g` | 85.1 | 109 | 200 | 109 | 1.28 | won |
| `snprintf/%.17g` | 101 | 199 | 223 | 200 | 1.98 | won |
| `snprintf/%e/big` | 104 | 254 | 552 | 250 | 2.39 | won |
| `snprintf/%f/tiny` | 53.8 | 140 | 396 | 142 | 2.60 | won |
| `snprintf/%Lf` | 90.1 | 146 | 188 | 148 | 1.62 | won |
| `strtod/short` | 9.94 | 37.7 | 125 | 19.2 | 1.93 | won |
| `strtod/17` | 14.5 | 59.9 | 145 | 37 | 2.56 | won |
| `strtod/exponents` | 17.4 | 83.1 | 987 | 39.9 | 2.29 | won |
| `strtod/halfway` | 52.2 | 49.4 | 313 | 3,424 | 0.95 | lost |
| `strtol/10` | 6.91 | 8.41 | 8.75 | 8.03 | 1.16 | won |
| `strtoul/16` | 5.02 | 8.11 | 7.47 | 9.6 | 1.49 | won |
| `sscanf/%d %s %f` | 83.6 | 82.2 | 277 | 81.8 | 0.98 | level |
| `qsort/ints` | 2,462,356 | 8,376,841 | 49,603,072 | 2,812,741 | 1.14 | won |
| `qsort/100` | 967 | 1,996 | 17,694 | 1,472 | 1.52 | won |
| `qsort/sorted` | 131 | 758 | 901 | 1,195 | 5.77 | won |
| `qsort/strings` | 238,192 | 536,093 | 1,645,276 | 324,706 | 1.36 | won |
| `exp` | 1.94 | 2.67 | 2.85 |  | 1.37 | won |
| `log` | 2.66 | 2.73 | 3.94 |  | 1.02 | level |
| `pow` | 7.24 | 7.84 | 10.4 |  | 1.08 | won |
| `sin` | 5.5 | 8.33 | 6 |  | 1.09 | won |
| `sin/large` | 12.7 | 70.4 | 70.9 | 13.1 | 1.03 | level |
| `atan2` | 6.3 | 9.8 | 6.86 |  | 1.09 | won |
| `fputs/line` | 7.13 | 8.95 | 25.1 |  | 1.25 | won |
| `putc_unlocked` | 0.386 | 0.416 | 1.49 |  | 1.08 | won |
| `fgets/line` | 7.08 | 11.6 | 18.5 |  | 1.63 | won |
| `getline` | 7.11 | 10.9 | 19.9 |  | 1.53 | won |
| `getc` | 1.06 | 1.33 | 1.39 |  | 1.25 | won |
| `fread/4K` | 146 | 190 | 282 |  | 1.30 | won |
| `fprintf/%d %s` | 23.5 | 32.8 | 145 |  | 1.39 | won |
| `fwrite/100` | 5.33 | 9.33 | 32.1 |  | 1.75 | won |
| `regexec/short/0` | 52.2 | 51.5 | 202 |  | 0.99 | level |
| `regexec/20K/0` | 68.2 | 96.4 | 189 |  | 1.41 | won |
| `regexec/short/1` | 267 | 595 | 838 |  | 2.22 | won |
| `regexec/20K/1` | 21,776 | 35,124 | 194,722 |  | 1.61 | won |
| `regexec/short/2` | 14.6 | 46.5 | 374 |  | 3.18 | won |
| `regexec/20K/2` | 54 | 83 | 64,239 |  | 1.54 | won |
| `regexec/short/3` | 37.2 | 63.8 | 502 |  | 1.72 | won |
| `regexec/20K/3` | 8,538 | 11,428 | 118,101 |  | 1.34 | won |
| `regcomp` | 98 | 2,799 | 8,461 |  | 28.56 | won |
| `localtime_r` | 26.8 | 24.3 | 101 |  | 0.91 | lost |
| `mktime` | 55.7 | 528 | 195 |  | 3.50 | won |
| `strftime` | 37.2 | 38.4 | 691 |  | 1.03 | level |
| `clock_gettime` | 24.1 | 24 | 23.9 |  | 0.99 | level |
| `getenv/missing` | 17.5 | 16.1 | 80.3 |  | 0.92 | lost |

## threads: 2 won, 3 level, 3 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `pthread_create+join` | 34,575 | 50,656 | 47,997 | 1.39 | won |
| `mutex/alone` | 11 | 12.1 | 11.1 | 1.01 | level |
| `rwlock/read` | 11.7 | 11.8 | 12.3 | 1.00 | level |
| `sem/alone` | 11 | 11.2 | 12.2 | 1.02 | level |
| `mutex/contended/few` | 29.1 | 38 | 52.7 | 1.31 | won |
| `mutex/contended/many` | 37.9 | 35.4 | 128 | 0.93 | lost |
| `cond/pingpong` | 11,265 | 10,586 | 10,993 | 0.94 | lost |
| `sem/pingpong` | 5,237 | 10,164 | 386 | 0.07 | lost |

## heap: 6 won, 10 level, 16 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `one-block/1` | 6.76 | 6.33 | 202 | 5.33 | 8 | 5.96 | 0.79 | lost |
| `one-block/1/memory-KB` | 1,674 | 1,674 | 1,674 | 3,284 | 1,674 | 4,708 | 1.00 | level |
| `thousand-live/1` | 7.07 | 9.46 | 60.4 | 6.97 | 9.58 | 7.1 | 0.99 | level |
| `thousand-live/1/memory-KB` | 1,674 | 1,674 | 1,672 | 5,340 | 2,496 | 5,604 | 1.00 | level |
| `freed-by-others/1` | 9.2 | 13.8 | 60.1 | 9.12 | 11.9 | 9.82 | 0.99 | level |
| `freed-by-others/1/memory-KB` | 1,674 | 1,996 | 1,674 | 5,376 | 3,008 | 6,116 | 1.00 | level |
| `big/1` | 24 | 503 | 6,785 | 430 | 578 | 10.1 | 0.42 | lost |
| `big/1/memory-KB` | 9,856 | 3,408 | 1,674 | 13,536 | 5,696 | 14,308 | 0.17 | lost |
| `growing/1` | 90.5 | 124 | 652 | 154 | 176 | 79.7 | 0.88 | lost |
| `growing/1/memory-KB` | 1,674 | 1,674 | 1,668 | 3,284 | 1,674 | 4,708 | 1.00 | level |
| `one-block/4` | 1.76 | 1.61 | 1,123 | 1.49 | 2.07 | 5.85 | 0.85 | lost |
| `one-block/4/memory-KB` | 1,668 | 1,674 | 1,674 | 5,344 | 1,984 | 4,708 | 1.00 | level |
| `thousand-live/4` | 1.66 | 2.23 | 360 | 2.12 | 2.5 | 2.02 | 1.21 | won |
| `thousand-live/4/memory-KB` | 4,096 | 4,300 | 2,560 | 11,512 | 5,568 | 8,420 | 0.62 | lost |
| `freed-by-others/4` | 19.3 | 35.7 | 536 | 55.5 | 19.2 | 16.3 | 0.84 | lost |
| `freed-by-others/4/memory-KB` | 3,712 | 2,572 | 1,674 | 9,484 | 5,504 | 10,788 | 0.45 | lost |
| `big/4` | 6.97 | 184 | 15,238 | 292 | 141 | 28.4 | 4.07 | won |
| `big/4/memory-KB` | 33,088 | 10,744 | 1,674 | 50,440 | 18,240 | 47,616 | 0.05 | lost |
| `growing/4` | 23.6 | 31.4 | 8,483 | 49.5 | 47.1 | 81.8 | 1.33 | won |
| `growing/4/memory-KB` | 1,674 | 1,674 | 1,674 | 5,340 | 1,984 | 4,708 | 1.00 | level |
| `one-block/16` | 0.463 | 0.443 | 1,661 | 0.427 | 0.552 | 1.81 | 0.92 | lost |
| `one-block/16/memory-KB` | 1,674 | 1,668 | 1,674 | 13,602 | 3,648 | 4,708 | 1.00 | level |
| `thousand-live/16` | 0.464 | 0.625 | 1,980 | 0.552 | 0.671 | 0.617 | 1.19 | won |
| `thousand-live/16/memory-KB` | 16,384 | 14,924 | 8,960 | 32,166 | 17,984 | 19,812 | 0.55 | lost |
| `freed-by-others/16` | 6.5 | 15 | 1,071 | 20.1 | 5.97 | 5.57 | 0.86 | lost |
| `freed-by-others/16/memory-KB` | 10,368 | 4,428 | 1,674 | 21,876 | 13,888 | 22,564 | 0.16 | lost |
| `big/16` | 2.02 | 84.2 | 18,416 | 158 | 36.7 | 700 | 18.18 | won |
| `big/16/memory-KB` | 116,928 | 38,812 | 6,582 | 132,580 | 68,864 | 71,816 | 0.06 | lost |
| `growing/16` | 6.31 | 8.36 | 19,412 | 15.1 | 13 | 33.2 | 1.33 | won |
| `growing/16/memory-KB` | 1,674 | 1,668 | 1,674 | 11,538 | 3,648 | 4,708 | 1.00 | level |
| `a-second-after-freeing-all/1/memory-KB` | 1,780 | 7,860 | 112 | 81,196 | 69,968 | 72,480 | 0.06 | lost |
| `a-second-after-freeing-all/8/memory-KB` | 13,314 | 66,736 | 200 | 624,044 | 547,252 | 543,406 | 0.02 | lost |

## start: 2 won, 4 level, 2 lost, 1 not measured with ours

| row | blibc | glibc | glibc-dynamic | musl | musl-dynamic | x | |
|---|--:|--:|--:|--:|--:|--:|---|
| `an empty program` |  | 54.1 |  |  |  |  | missing |
| `hello` | 56.1 | 131 | 221 | 53.5 | 106 | 0.95 | level |
| `hello/faults` | 8 | 27 | 57 | 6 | 25 | 0.75 | lost |
| `hello/memory-KB` | 1,512 | 1,512 | 1,512 | 1,512 | 1,512 | 1.00 | level |
| `hello/system-calls` | 4 | 17 | 37 | 5 | 10 | 1.25 | won |
| `print` | 69.6 | 138 | 232 | 72 | 111 | 1.03 | level |
| `print/faults` | 15 | 29 | 64 | 9 | 26 | 0.60 | lost |
| `print/memory-KB` | 1,512 | 1,512 | 1,680 | 1,512 | 1,512 | 1.00 | level |
| `print/system-calls` | 6 | 18 | 40 | 11 | 11 | 1.83 | won |

## heapprograms: 1 won, 3 level, 11 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `cfrac` | 271,723 | 283,314 | 413,508 | 261,488 | 274,991 | 284,997 | 0.96 | level |
| `cfrac/faults` | 114 | 107 | 777 | 59 | 164 | 1,050 | 0.52 | lost |
| `cfrac/memory-KB` | 1,508 | 1,508 | 1,508 | 3,292 | 1,672 | 4,992 | 1.00 | level |
| `espresso` | 3,680,464 | 4,038,407 | 6,171,831 | 3,557,908 | 3,606,074 | 3,548,339 | 0.96 | level |
| `espresso/faults` | 557 | 714 | 427,636 | 67 | 469 | 1,348 | 0.12 | lost |
| `espresso/memory-KB` | 2,444 | 1,916 | 1,512 | 9,636 | 3,080 | 6,240 | 0.62 | lost |
| `mstress/1` | 7,702 | 10,083 | 16,417 | 8,198 | 8,773 | 9,998 | 1.06 | won |
| `mstress/1/faults` | 865 | 2,496 | 6,174 | 66 | 1,049 | 1,777 | 0.08 | lost |
| `mstress/1/memory-KB` | 3,328 | 3,764 | 3,072 | 11,484 | 5,180 | 7,784 | 0.92 | lost |
| `mstress/4` | 76,597 | 98,395 | 403,167 | 65,449 | 128,146 | 94,212 | 0.85 | lost |
| `mstress/4/faults` | 12,906 | 21,862 | 96,361 | 153 | 87,394 | 12,317 | 0.01 | lost |
| `mstress/4/memory-KB` | 51,072 | 68,168 | 39,032 | 91,388 | 47,208 | 49,512 | 0.76 | lost |
| `mstress/16` | 263,002 | 438,046 | 6,482,864 | 171,206 | 356,655 | 310,048 | 0.65 | lost |
| `mstress/16/faults` | 111,140 | 287,450 | 668,496 | 557 | 659,376 | 65,816 | 0.01 | lost |
| `mstress/16/memory-KB` | 281,912 | 466,744 | 237,320 | 304,492 | 292,128 | 261,460 | 0.84 | lost |

## programs: 10 won, 21 level, 12 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `lua/tables` | 168,405 | 179,948 | 219,701 | 1.07 | won |
| `lua/tables/faults` | 592 | 607 | 644 | 1.03 | level |
| `lua/tables/memory-KB` | 2,608 | 3,460 | 2,604 | 1.00 | level |
| `lua/strings` | 197,975 | 248,017 | 323,469 | 1.25 | won |
| `lua/strings/faults` | 5,316 | 5,127 | 5,161 | 0.96 | level |
| `lua/strings/memory-KB` | 21,168 | 20,432 | 19,272 | 0.91 | lost |
| `lua/sort` | 73,212 | 82,930 | 79,449 | 1.09 | won |
| `lua/sort/faults` | 991 | 965 | 1,058 | 0.97 | level |
| `lua/sort/memory-KB` | 4,144 | 3,924 | 3,148 | 0.76 | lost |
| `sqlite` | 100,268 | 95,937 | 136,044 | 0.96 | level |
| `sqlite/faults` | 3,409 | 2,598 | 4,731 | 0.76 | lost |
| `sqlite/memory-KB` | 14,908 | 10,632 | 10,192 | 0.68 | lost |
| `zstd/pack` | 16,027 | 17,059 | 16,593 | 1.04 | level |
| `zstd/pack/faults` | 1,544 | 1,541 | 1,521 | 0.99 | level |
| `zstd/pack/memory-KB` | 6,520 | 7,368 | 6,596 | 1.01 | level |
| `zstd/pack-4-threads` | 17,097 | 17,174 | 17,244 | 1.00 | level |
| `zstd/pack-4-threads/faults` | 1,558 | 1,548 | 1,525 | 0.98 | level |
| `zstd/pack-4-threads/memory-KB` | 6,648 | 7,368 | 6,468 | 0.97 | level |
| `zstd/unpack` | 5,693 | 6,222 | 6,470 | 1.09 | won |
| `zstd/unpack/faults` | 967 | 963 | 945 | 0.98 | level |
| `zstd/unpack/memory-KB` | 4,472 | 5,084 | 4,156 | 0.93 | lost |
| `busybox/sort` | 21,609 | 26,224 | 69,216 | 1.21 | won |
| `busybox/sort/faults` | 1,077 | 836 | 1,754 | 0.78 | lost |
| `busybox/sort/memory-KB` | 5,088 | 4,724 | 3,276 | 0.64 | lost |
| `busybox/grep` | 7,356 | 8,551 | 24,424 | 1.16 | won |
| `busybox/grep/faults` | 54 | 64 | 27 | 0.50 | lost |
| `busybox/grep/memory-KB` | 1,512 | 1,780 | 1,512 | 1.00 | level |
| `busybox/awk` | 25,626 | 25,642 | 46,146 | 1.00 | level |
| `busybox/awk/faults` | 158 | 140 | 955 | 0.89 | lost |
| `busybox/awk/memory-KB` | 1,512 | 2,164 | 1,512 | 1.00 | level |
| `busybox/sed` | 14,486 | 18,364 | 40,271 | 1.27 | won |
| `busybox/sed/faults` | 55 | 62 | 26 | 0.47 | lost |
| `busybox/sed/memory-KB` | 1,512 | 1,780 | 1,512 | 1.00 | level |
| `busybox/sha256sum` | 3,855 | 4,079 | 3,903 | 1.01 | level |
| `busybox/sha256sum/faults` | 33 | 46 | 23 | 0.70 | lost |
| `busybox/sha256sum/memory-KB` | 1,512 | 1,524 | 1,512 | 1.00 | level |
| `busybox/sh` | 55,120 | 57,679 | 88,309 | 1.05 | level |
| `busybox/sh/faults` | 40 | 49 | 24 | 0.60 | lost |
| `busybox/sh/memory-KB` | 1,512 | 1,652 | 1,512 | 1.00 | level |
| `redis/set` | 997 | 980 | 1,300 | 0.98 | level |
| `redis/get` | 743 | 833 | 957 | 1.12 | won |
| `redis/lpush` | 1,020 | 1,200 | 2,640 | 1.18 | won |
| `redis/zadd` | 933 | 993 | 1,187 | 1.06 | won |

## debian: 22 won, 7 level, 3 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `python3/start` | 12,038 | 12,700 | 1.05 | won |
| `python3/start/memory-KB` | 7,780 | 8,204 | 1.05 | won |
| `python3/work` | 201,700 | 196,330 | 0.97 | level |
| `python3/work/memory-KB` | 41,418 | 39,426 | 0.95 | level |
| `perl/start` | 1,740 | 2,036 | 1.17 | won |
| `perl/start/memory-KB` | 4,240 | 4,826 | 1.14 | won |
| `perl/work` | 266,113 | 315,232 | 1.18 | won |
| `perl/work/memory-KB` | 32,932 | 28,548 | 0.87 | lost |
| `node/start` | 83,389 | 98,118 | 1.18 | won |
| `node/start/memory-KB` | 50,092 | 51,310 | 1.02 | level |
| `node/work` | 254,719 | 275,840 | 1.08 | won |
| `node/work/memory-KB` | 133,056 | 125,108 | 0.94 | lost |
| `git/log` | 6,058 | 6,664 | 1.10 | won |
| `git/log/memory-KB` | 4,388 | 4,710 | 1.07 | won |
| `git/status` | 2,783 | 3,006 | 1.08 | won |
| `git/status/memory-KB` | 4,494 | 4,736 | 1.05 | won |
| `git/start` | 1,119 | 1,370 | 1.22 | won |
| `git/start/memory-KB` | 3,140 | 3,448 | 1.10 | won |
| `bash/start` | 1,228 | 1,522 | 1.24 | won |
| `bash/start/memory-KB` | 2,672 | 3,074 | 1.15 | won |
| `bash/work` | 160,925 | 184,655 | 1.15 | won |
| `bash/work/memory-KB` | 2,676 | 3,186 | 1.19 | won |
| `coreutils/sort` | 12,520 | 13,310 | 1.06 | won |
| `coreutils/sort/memory-KB` | 5,130 | 5,300 | 1.03 | level |
| `grep/pattern` | 1,222 | 1,411 | 1.15 | won |
| `grep/pattern/memory-KB` | 1,838 | 2,032 | 1.11 | won |
| `sed/replace` | 10,045 | 11,051 | 1.10 | won |
| `sed/replace/memory-KB` | 1,940 | 2,072 | 1.07 | won |
| `sqlite3/work` | 139,440 | 138,253 | 0.99 | level |
| `sqlite3/work/memory-KB` | 17,360 | 12,500 | 0.72 | lost |
| `xz/pack` | 167,295 | 161,326 | 0.96 | level |
| `xz/pack/memory-KB` | 15,080 | 15,480 | 1.03 | level |

## shared: 9 won, 5 level, 2 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `libraries-0` | 135 | 304 | 130 | 0.97 | level |
| `libraries-0/faults` | 22.5 | 54 | 24 | 1.07 | won |
| `libraries-1` | 171 | 318 | 166 | 0.97 | level |
| `libraries-1/faults` | 30.5 | 59.5 | 27 | 0.89 | lost |
| `libraries-5` | 262 | 417 | 272 | 1.04 | level |
| `libraries-5/faults` | 42 | 76.5 | 45.5 | 1.08 | won |
| `libraries-50` | 1,656 | 2,084 | 2,090 | 1.26 | won |
| `libraries-50/faults` | 198 | 277 | 230 | 1.16 | won |
| `git` | 749 | 873 |  | 1.17 | won |
| `git/faults` | 116 | 128 |  | 1.10 | won |
| `bash` | 707 | 1,021 |  | 1.44 | won |
| `bash/faults` | 115 | 128 |  | 1.11 | won |
| `python3` | 9,904 | 10,045 |  | 1.01 | level |
| `python3/faults` | 866 | 805 |  | 0.93 | lost |
| `node` | 74,816 | 86,493 |  | 1.16 | won |
| `node/faults` | 4,153 | 4,090 |  | 0.98 | level |

## size: 0 won, 2 level, 6 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `hello/bytes` | 11,120 | 692,648 | 4,528 |  | 0.41 | lost |
| `print/bytes` | 71,232 | 693,800 | 33,896 | 641,608 | 0.48 | lost |
| `lua/bytes` | 443,992 | 1,378,920 | 369,488 |  | 0.83 | lost |
| `sqlite/bytes` | 1,626,008 | 2,526,904 | 1,566,864 |  | 0.96 | level |
| `zstd/bytes` | 1,176,232 | 1,880,264 | 1,108,032 |  | 0.94 | lost |
| `busybox/bytes` | 1,363,560 | 2,461,696 | 1,252,272 |  | 0.92 | lost |
| `redis/bytes` | 3,836,904 | 5,058,928 | 3,647,800 |  | 0.95 | level |
| `libc.a/code-and-data` | 1,212,091 | 1,969,538 | 688,387 |  | 0.57 | lost |

