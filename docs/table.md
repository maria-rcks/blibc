# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. `strings, avx2` hides AVX-512 from every library, `strings, plain` hides AVX2 as well. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.

**All rows against the best opponent in each: 229 won, 319 level, 419 lost, 1 not measured with ours.**

- commit 12c2acf
- date 2026-12-23T16:57:42Z
- machine AMD EPYC, 16 processors, Linux 6.8.0-117-generic
- rounds 5, inputs 1, and that 2 times over
- strings, avx2: measured on the same machine at 18:50 the same day, because blibc had kept AVX-512 in the first run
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

How far `x` moved between two runs of the same code, on a host that others use too:

| rows | half of them under | nine in ten under | the most |
|---|--:|--:|--:|
| strings (723) | 0.0% | 5% | 29% |
| recorded (34) | 0.2% | 4% | 14% |
| numbers (48) | 0.6% | 3% | 4% |
| threads (8) | 3.5% | 12% | 12% |
| heap (32) | 5.3% | 15% | 32% |
| start (8) | 0.7% | 14% | 14% |
| heapprograms (15) | 4.9% | 27% | 43% |
| programs (43) | 0.5% | 18% | 42% |
| debian (32) | 2.4% | 19% | 34% |
| shared (16) | 0.9% | 7% | 16% |
| size (8) | 0.0% | 0% | 0% |

## strings: 51 won, 122 level, 68 lost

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
| `memmove/16/aligned` | 6.5 | 7 | 77 | 7 | 1.08 | won |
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
| `memchr/31/aligned` | 2 | 1.67 | 6.67 | 7 | 0.83 | lost |
| `strlen/31/aligned` | 1.67 | 1.67 | 5.33 | 2 | 1.00 | level |
| `strchr/31/aligned` | 2 | 2 | 7.67 | 23 | 1.00 | level |
| `strcmp/31/aligned` | 2 | 2 | 13 | 13.3 | 1.00 | level |
| `strcpy/31/aligned` | 2 | 2 | 7 | 3.33 | 1.00 | level |
| `memcpy/64/aligned` | 2 | 1.67 | 6 | 2.67 | 0.83 | lost |
| `memmove/64/aligned` | 2 | 1.67 | 6 | 2.67 | 0.83 | lost |
| `memset/64/aligned` | 1.67 | 1.67 | 5.67 | 3 | 1.00 | level |
| `memcmp/64/aligned` | 2 | 2 | 24.7 | 5.33 | 1.00 | level |
| `memchr/64/aligned` | 2 | 2.33 | 7.11 | 12.3 | 1.17 | won |
| `strlen/64/aligned` | 2.33 | 2.33 | 4.93 | 3.33 | 1.00 | level |
| `strchr/64/aligned` | 2.67 | 2.67 | 8.6 | 45 | 1.00 | level |
| `strcmp/64/aligned` | 2.34 | 2.67 | 24 | 24.3 | 1.14 | won |
| `strcpy/64/aligned` | 2.67 | 2.35 | 7.08 | 5.78 | 0.88 | lost |
| `memcpy/100/aligned` | 2.67 | 2 | 9.67 | 3.67 | 0.75 | lost |
| `memmove/100/aligned` | 7.49 | 7.36 | 105 | 7 | 0.94 | lost |
| `memset/100/aligned` | 2 | 1.67 | 5.67 | 3.67 | 0.83 | lost |
| `memcmp/100/aligned` | 2.67 | 2.33 | 36.7 | 7 | 0.87 | lost |
| `memchr/100/aligned` | 3 | 2.75 | 11.2 | 18.3 | 0.92 | lost |
| `strlen/100/aligned` | 2.33 | 2.33 | 7.45 | 4.12 | 1.00 | level |
| `strchr/100/aligned` | 2.67 | 3 | 14.3 | 69 | 1.12 | won |
| `strcmp/100/aligned` | 3.14 | 3 | 36 | 36.3 | 0.96 | level |
| `strcpy/100/aligned` | 2.67 | 2.68 | 9.73 | 6.59 | 1.00 | level |
| `memcpy/256/aligned` | 3.33 | 3 | 12.3 | 8.33 | 0.90 | lost |
| `memmove/256/aligned` | 3.33 | 3 | 157 | 7.27 | 0.90 | lost |
| `memset/256/aligned` | 3 | 3 | 13.7 | 5.33 | 1.00 | level |
| `memcmp/256/aligned` | 3.67 | 3.27 | 93.7 | 14 | 0.89 | lost |
| `memchr/256/aligned` | 3.5 | 4.89 | 23.7 | 44.3 | 1.40 | won |
| `strlen/256/aligned` | 3.33 | 4.81 | 18.3 | 10.4 | 1.44 | won |
| `strchr/256/aligned` | 4.19 | 5.76 | 32 | 173 | 1.37 | won |
| `strcmp/256/aligned` | 5.46 | 6 | 88 | 88.3 | 1.10 | won |
| `strcpy/256/aligned` | 5.35 | 5.7 | 20.1 | 15.8 | 1.07 | won |
| `memcpy/1000/aligned` | 11.7 | 12 | 19.3 | 21.3 | 1.03 | level |
| `memmove/1000/aligned` | 11.7 | 12 | 408 | 22.7 | 1.03 | level |
| `memset/1000/aligned` | 12 | 11 | 19.7 | 21.3 | 0.92 | lost |
| `memcmp/1000/aligned` | 12.2 | 12.3 | 342 | 45 | 1.00 | level |
| `memchr/1000/aligned` | 8.34 | 12.2 | 87.4 | 170 | 1.46 | won |
| `strlen/1000/aligned` | 10.2 | 9.03 | 73.2 | 36.8 | 0.88 | lost |
| `strchr/1000/aligned` | 14.8 | 12.4 | 132 | 675 | 0.84 | lost |
| `strcmp/1000/aligned` | 20.7 | 12.5 | 343 | 343 | 0.60 | lost |
| `strcpy/1000/aligned` | 16.9 | 13 | 76.1 | 48.7 | 0.77 | lost |
| `memcpy/4096/aligned` | 50.8 | 43.7 | 51.3 | 85.3 | 0.86 | lost |
| `memmove/4096/aligned` | 43.3 | 43.7 | 1,452 | 86.7 | 1.01 | level |
| `memset/4096/aligned` | 46.3 | 43 | 45 | 85.3 | 0.93 | lost |
| `memcmp/4096/aligned` | 46.5 | 44.8 | 1,374 | 181 | 0.96 | level |
| `memchr/4096/aligned` | 28.3 | 36.6 | 378 | 693 | 1.29 | won |
| `strlen/4096/aligned` | 30.2 | 28.5 | 307 | 153 | 0.94 | lost |
| `strchr/4096/aligned` | 47.8 | 37.6 | 578 | 2,739 | 0.79 | lost |
| `strcmp/4096/aligned` | 49 | 46.3 | 1,375 | 1,375 | 0.94 | lost |
| `strcpy/4096/aligned` | 67.7 | 54.3 | 322 | 221 | 0.80 | lost |
| `memcpy/65536/aligned` | 1,400 | 1,385 | 1,406 | 1,397 | 0.99 | level |
| `memmove/65536/aligned` | 700 | 686 | 22,590 | 1,367 | 0.98 | level |
| `memset/65536/aligned` | 694 | 686 | 696 | 1,365 | 0.99 | level |
| `memcmp/65536/aligned` | 1,370 | 1,371 | 22,295 | 2,992 | 1.00 | level |
| `memchr/65536/aligned` | 686 | 685 | 5,509 | 12,331 | 1.00 | level |
| `strlen/65536/aligned` | 710 | 703 | 4,702 | 2,294 | 0.99 | level |
| `strchr/65536/aligned` | 720 | 709 | 6,914 | 43,703 | 0.98 | level |
| `strcmp/65536/aligned` | 1,379 | 1,393 | 22,542 | 22,296 | 1.01 | level |
| `strcpy/65536/aligned` | 1,396 | 1,439 | 6,015 | 3,715 | 1.03 | level |
| `memcpy/1048576/aligned` | 26,020 | 26,675 | 26,279 | 26,701 | 1.01 | level |
| `memmove/1048576/aligned` | 13,181 | 13,316 | 361,354 | 21,880 | 1.01 | level |
| `memset/1048576/aligned` | 13,444 | 13,281 | 13,405 | 21,862 | 0.99 | level |
| `memcmp/1048576/aligned` | 25,876 | 25,646 | 358,979 | 49,812 | 0.99 | level |
| `memchr/1048576/aligned` | 13,162 | 13,133 | 87,526 | 184,232 | 1.00 | level |
| `strlen/1048576/aligned` | 13,228 | 14,017 | 73,705 | 37,074 | 1.06 | won |
| `strchr/1048576/aligned` | 13,668 | 14,113 | 110,896 | 699,148 | 1.03 | level |
| `strcmp/1048576/aligned` | 26,442 | 25,901 | 361,173 | 358,443 | 0.98 | level |
| `strcpy/1048576/aligned` | 26,588 | 27,177 | 99,559 | 64,455 | 1.02 | level |
| `memcpy/16777216/aligned` | 934,680 | 965,126 | 954,211 | 1,098,812 | 1.02 | level |
| `memmove/16777216/aligned` | 364,129 | 502,032 | 5,871,562 | 572,016 | 1.38 | won |
| `memset/16777216/aligned` | 358,248 | 584,860 | 384,204 | 473,295 | 1.07 | won |
| `memcmp/16777216/aligned` | 1,109,441 | 948,301 | 5,857,625 | 1,100,820 | 0.85 | lost |
| `memchr/16777216/aligned` | 363,254 | 432,624 | 1,429,835 | 3,181,371 | 1.19 | won |
| `strlen/16777216/aligned` | 353,428 | 413,315 | 1,270,583 | 609,456 | 1.17 | won |
| `strchr/16777216/aligned` | 319,614 | 396,904 | 2,187,731 | 11,377,506 | 1.24 | won |
| `strcmp/16777216/aligned` | 1,106,360 | 896,060 | 5,934,086 | 5,883,944 | 0.81 | lost |
| `strcpy/16777216/aligned` | 987,430 | 991,441 | 1,648,046 | 1,737,018 | 1.00 | level |
| `memcpy/67108864/aligned` | 4,105,634 | 5,152,677 | 3,807,151 | 5,006,153 | 0.93 | lost |
| `memmove/67108864/aligned` | 2,593,887 | 2,662,749 | 23,578,022 | 2,832,523 | 1.03 | level |
| `memset/67108864/aligned` | 2,321,465 | 2,373,345 | 2,349,255 | 2,609,202 | 1.01 | level |
| `memcmp/67108864/aligned` | 5,702,544 | 4,994,677 | 23,481,970 | 4,669,649 | 0.82 | lost |
| `memchr/67108864/aligned` | 2,340,594 | 2,232,964 | 5,791,517 | 12,647,014 | 0.95 | level |
| `strlen/67108864/aligned` | 2,344,264 | 2,203,973 | 4,884,062 | 2,544,047 | 0.94 | lost |
| `strchr/67108864/aligned` | 2,181,013 | 2,201,794 | 9,032,276 | 45,600,452 | 1.01 | level |
| `strcmp/67108864/aligned` | 5,663,296 | 4,876,364 | 23,843,854 | 23,559,359 | 0.86 | lost |
| `strcpy/67108864/aligned` | 5,242,000 | 5,702,321 | 6,664,324 | 7,534,450 | 1.09 | won |
| `memcpy/1/unaligned` | 2.33 | 2 | 6.67 | 2.33 | 0.86 | lost |
| `memmove/1/unaligned` | 2.33 | 2 | 32.3 | 2.33 | 0.86 | lost |
| `memset/1/unaligned` | 1.67 | 1.67 | 1.67 | 1.67 | 1.00 | level |
| `memcmp/1/unaligned` | 1.67 | 1.67 | 2.67 | 2 | 1.00 | level |
| `memchr/1/unaligned` | 2 | 1.67 | 2.33 | 1.67 | 0.83 | lost |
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
| `strchr/8/unaligned` | 2 | 2 | 6.67 | 6.67 | 1.00 | level |
| `strcmp/8/unaligned` | 2 | 2 | 4.33 | 4.67 | 1.00 | level |
| `strcpy/8/unaligned` | 2 | 2 | 6 | 3 | 1.00 | level |
| `memcpy/16/unaligned` | 1.67 | 2 | 13.7 | 3 | 1.20 | won |
| `memmove/16/unaligned` | 6.51 | 7 | 77 | 7 | 1.08 | won |
| `memset/16/unaligned` | 1.67 | 1.67 | 2 | 2.33 | 1.00 | level |
| `memcmp/16/unaligned` | 1.67 | 1.67 | 8.67 | 2.33 | 1.00 | level |
| `memchr/16/unaligned` | 2 | 1.67 | 6.33 | 5.33 | 0.83 | lost |
| `strlen/16/unaligned` | 1.67 | 1.67 | 5 | 2 | 1.00 | level |
| `strchr/16/unaligned` | 2 | 2 | 7 | 12 | 1.00 | level |
| `strcmp/16/unaligned` | 2 | 2 | 7 | 7.33 | 1.00 | level |
| `strcpy/16/unaligned` | 2 | 2 | 8.67 | 3.33 | 1.00 | level |
| `memcpy/31/unaligned` | 1.67 | 2 | 12.7 | 3 | 1.20 | won |
| `memmove/31/unaligned` | 7 | 7 | 82 | 7 | 1.00 | level |
| `memset/31/unaligned` | 1.67 | 1.67 | 4 | 2.33 | 1.00 | level |
| `memcmp/31/unaligned` | 1.67 | 1.67 | 13.7 | 4 | 1.00 | level |
| `memchr/31/unaligned` | 2 | 1.67 | 7.33 | 7.33 | 0.83 | lost |
| `strlen/31/unaligned` | 1.67 | 1.67 | 5.67 | 2.67 | 1.00 | level |
| `strchr/31/unaligned` | 2 | 2 | 8 | 23 | 1.00 | level |
| `strcmp/31/unaligned` | 2 | 2 | 13 | 13.3 | 1.00 | level |
| `strcpy/31/unaligned` | 2 | 2 | 14.7 | 3.67 | 1.00 | level |
| `memcpy/64/unaligned` | 2 | 2.33 | 13.7 | 3 | 1.17 | won |
| `memmove/64/unaligned` | 2 | 2.34 | 13.7 | 2.67 | 1.17 | won |
| `memset/64/unaligned` | 1.67 | 2.33 | 5.67 | 3 | 1.40 | won |
| `memcmp/64/unaligned` | 2 | 2 | 24.7 | 5.33 | 1.00 | level |
| `memchr/64/unaligned` | 2 | 2.37 | 9.33 | 14.6 | 1.18 | won |
| `strlen/64/unaligned` | 2.33 | 2.33 | 7.33 | 3.33 | 1.00 | level |
| `strchr/64/unaligned` | 2.67 | 2.67 | 11 | 45 | 1.00 | level |
| `strcmp/64/unaligned` | 2.44 | 2.67 | 24 | 24.3 | 1.10 | won |
| `strcpy/64/unaligned` | 2.78 | 2.33 | 25.7 | 5.68 | 0.84 | lost |
| `memcpy/100/unaligned` | 2.67 | 2.33 | 9.67 | 4.33 | 0.87 | lost |
| `memmove/100/unaligned` | 7.49 | 7.38 | 105 | 7 | 0.94 | lost |
| `memset/100/unaligned` | 2.33 | 2.33 | 5.67 | 3.67 | 1.00 | level |
| `memcmp/100/unaligned` | 2.67 | 2.33 | 36.7 | 7 | 0.88 | lost |
| `memchr/100/unaligned` | 3 | 2.75 | 11.4 | 21.6 | 0.92 | lost |
| `strlen/100/unaligned` | 2.33 | 2.33 | 7.67 | 4.74 | 1.00 | level |
| `strchr/100/unaligned` | 2.67 | 3 | 14.3 | 67.7 | 1.12 | won |
| `strcmp/100/unaligned` | 3.65 | 3.01 | 36 | 36.3 | 0.82 | lost |
| `strcpy/100/unaligned` | 3.7 | 2.67 | 37.7 | 6.36 | 0.72 | lost |
| `memcpy/256/unaligned` | 4.3 | 4.16 | 13.7 | 9 | 0.97 | level |
| `memmove/256/unaligned` | 9.13 | 9.68 | 157 | 9.41 | 1.03 | level |
| `memset/256/unaligned` | 3.33 | 3.33 | 17 | 6 | 1.00 | level |
| `memcmp/256/unaligned` | 4.52 | 4.38 | 93.7 | 14 | 0.97 | level |
| `memchr/256/unaligned` | 5.58 | 4.95 | 25.3 | 51.9 | 0.89 | lost |
| `strlen/256/unaligned` | 3.36 | 4.81 | 19.7 | 10.6 | 1.43 | won |
| `strchr/256/unaligned` | 4.2 | 5.76 | 35.1 | 173 | 1.37 | won |
| `strcmp/256/unaligned` | 7.28 | 6.44 | 88 | 88.3 | 0.89 | lost |
| `strcpy/256/unaligned` | 6.1 | 5.88 | 89.7 | 15.8 | 0.96 | level |
| `memcpy/1000/unaligned` | 12 | 13.6 | 26.7 | 21.3 | 1.14 | won |
| `memmove/1000/unaligned` | 12 | 18.2 | 408 | 21.3 | 1.51 | won |
| `memset/1000/unaligned` | 13 | 11.3 | 22 | 21.3 | 0.87 | lost |
| `memcmp/1000/unaligned` | 15.8 | 15.1 | 342 | 45.2 | 0.95 | level |
| `memchr/1000/unaligned` | 8.58 | 12.2 | 87.5 | 178 | 1.42 | won |
| `strlen/1000/unaligned` | 10.3 | 8.93 | 75 | 37.3 | 0.86 | lost |
| `strchr/1000/unaligned` | 14.9 | 12.5 | 135 | 675 | 0.84 | lost |
| `strcmp/1000/unaligned` | 25.4 | 14.7 | 343 | 343 | 0.58 | lost |
| `strcpy/1000/unaligned` | 18.7 | 13.2 | 344 | 49.1 | 0.71 | lost |
| `memcpy/4096/unaligned` | 52.3 | 61 | 58.7 | 86.4 | 1.12 | won |
| `memmove/4096/unaligned` | 44 | 49.3 | 1,452 | 86.7 | 1.12 | won |
| `memset/4096/unaligned` | 59.3 | 57.3 | 49.3 | 86 | 0.83 | lost |
| `memcmp/4096/unaligned` | 62.5 | 58.4 | 1,374 | 187 | 0.93 | lost |
| `memchr/4096/unaligned` | 31.2 | 36.3 | 363 | 694 | 1.16 | won |
| `strlen/4096/unaligned` | 30.9 | 28.3 | 308 | 152 | 0.91 | lost |
| `strchr/4096/unaligned` | 48.5 | 37.2 | 448 | 2,739 | 0.77 | lost |
| `strcmp/4096/unaligned` | 90 | 60.1 | 1,375 | 1,375 | 0.67 | lost |
| `strcpy/4096/unaligned` | 72.1 | 66.6 | 1,376 | 218 | 0.92 | lost |
| `memcpy/65536/unaligned` | 1,530 | 1,437 | 1,524 | 1,564 | 0.94 | lost |
| `memmove/65536/unaligned` | 701 | 693 | 22,591 | 1,367 | 0.99 | level |
| `memset/65536/unaligned` | 710 | 719 | 699 | 1,372 | 0.98 | level |
| `memcmp/65536/unaligned` | 1,388 | 1,414 | 22,364 | 3,160 | 1.02 | level |
| `memchr/65536/unaligned` | 689 | 686 | 5,512 | 11,950 | 1.00 | level |
| `strlen/65536/unaligned` | 689 | 703 | 4,199 | 2,298 | 1.02 | level |
| `strchr/65536/unaligned` | 729 | 709 | 6,930 | 43,699 | 0.97 | level |
| `strcmp/65536/unaligned` | 1,954 | 1,451 | 22,358 | 22,306 | 0.74 | lost |
| `strcpy/65536/unaligned` | 1,539 | 1,504 | 25,920 | 3,874 | 0.98 | level |
| `memcpy/1048576/unaligned` | 27,913 | 27,463 | 28,643 | 29,565 | 0.98 | level |
| `memmove/1048576/unaligned` | 13,387 | 13,293 | 361,444 | 21,879 | 0.99 | level |
| `memset/1048576/unaligned` | 13,664 | 13,365 | 13,472 | 21,859 | 0.98 | level |
| `memcmp/1048576/unaligned` | 25,975 | 25,906 | 365,484 | 52,643 | 1.00 | level |
| `memchr/1048576/unaligned` | 13,146 | 13,155 | 87,735 | 183,527 | 1.00 | level |
| `strlen/1048576/unaligned` | 13,281 | 13,813 | 73,784 | 37,082 | 1.04 | level |
| `strchr/1048576/unaligned` | 13,698 | 14,170 | 111,124 | 699,097 | 1.03 | level |
| `strcmp/1048576/unaligned` | 34,756 | 26,274 | 362,944 | 358,275 | 0.76 | lost |
| `strcpy/1048576/unaligned` | 28,880 | 28,531 | 415,644 | 66,322 | 0.99 | level |
| `memcpy/16777216/unaligned` | 1,112,722 | 913,020 | 1,140,203 | 1,091,091 | 0.82 | lost |
| `memmove/16777216/unaligned` | 373,584 | 474,415 | 5,883,635 | 535,485 | 1.27 | won |
| `memset/16777216/unaligned` | 366,234 | 584,750 | 449,694 | 449,650 | 1.23 | won |
| `memcmp/16777216/unaligned` | 1,027,391 | 862,240 | 5,862,836 | 1,104,041 | 0.84 | lost |
| `memchr/16777216/unaligned` | 393,625 | 408,195 | 1,432,296 | 3,163,943 | 1.04 | level |
| `strlen/16777216/unaligned` | 374,874 | 413,684 | 1,273,884 | 599,827 | 1.10 | won |
| `strchr/16777216/unaligned` | 338,604 | 402,445 | 2,214,401 | 11,383,775 | 1.19 | won |
| `strcmp/16777216/unaligned` | 972,840 | 883,070 | 5,890,785 | 5,896,416 | 0.91 | lost |
| `strcpy/16777216/unaligned` | 974,910 | 939,050 | 6,818,027 | 1,666,858 | 0.96 | level |
| `memcpy/67108864/unaligned` | 4,450,989 | 5,074,866 | 4,735,620 | 4,840,981 | 1.06 | won |
| `memmove/67108864/unaligned` | 2,569,677 | 3,088,370 | 23,596,471 | 2,681,168 | 1.04 | level |
| `memset/67108864/unaligned` | 2,439,603 | 2,385,863 | 2,498,847 | 2,485,177 | 0.98 | level |
| `memcmp/67108864/unaligned` | 5,183,409 | 4,883,997 | 23,457,788 | 4,658,231 | 0.90 | lost |
| `memchr/67108864/unaligned` | 2,453,176 | 2,353,763 | 5,801,580 | 12,667,064 | 0.96 | level |
| `strlen/67108864/unaligned` | 2,427,936 | 2,336,182 | 5,135,046 | 2,592,397 | 0.96 | level |
| `strchr/67108864/unaligned` | 2,034,182 | 2,334,743 | 8,987,483 | 45,650,054 | 1.15 | won |
| `strcmp/67108864/unaligned` | 4,975,758 | 4,791,789 | 23,748,076 | 23,611,980 | 0.96 | level |
| `strcpy/67108864/unaligned` | 5,356,042 | 5,592,153 | 27,119,943 | 7,458,039 | 1.04 | level |
| `memcpy/mixed` | 3.36 | 3.44 | 22.8 | 4.11 | 1.03 | level |
| `memset/mixed` | 2.07 | 2.2 | 3.99 | 4.09 | 1.06 | won |
| `strlen/mixed` | 1.67 | 1.67 | 5.38 | 2.46 | 1.00 | level |
| `strcmp/mixed` | 2.26 | 2.44 | 7.35 | 6.58 | 1.08 | won |
| `strstr/70/found` | 14.6 | 10.3 | 9.67 | 29.3 | 0.66 | lost |
| `strstr/64K/missing` | 4,103 | 9,962 | 21,077 | 54,602 | 2.43 | won |
| `strstr/20K/hostile` | 1,118 | 100,256 | 33,590 | 1,351,223 | 30.04 | won |

## strings, avx2: 22 won, 86 level, 133 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.33 | 2 | 0.86 | lost |
| `memmove/1/aligned` | 2.33 | 2 | 0.86 | lost |
| `memset/1/aligned` | 3 | 1.67 | 0.56 | lost |
| `memcmp/1/aligned` | 2.67 | 2 | 0.75 | lost |
| `memchr/1/aligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/1/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/1/aligned` | 3 | 2 | 0.67 | lost |
| `strcmp/1/aligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/1/aligned` | 4.33 | 2.33 | 0.54 | lost |
| `memcpy/8/aligned` | 1.67 | 2 | 1.20 | won |
| `memmove/8/aligned` | 6.35 | 6.33 | 1.00 | level |
| `memset/8/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/8/aligned` | 2.33 | 2 | 0.86 | lost |
| `memchr/8/aligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/8/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/8/aligned` | 3 | 2 | 0.67 | lost |
| `strcmp/8/aligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/8/aligned` | 4 | 2 | 0.50 | lost |
| `memcpy/16/aligned` | 1.67 | 2 | 1.20 | won |
| `memmove/16/aligned` | 6.51 | 7 | 1.08 | won |
| `memset/16/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/16/aligned` | 2.33 | 2 | 0.86 | lost |
| `memchr/16/aligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/16/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/16/aligned` | 3 | 2 | 0.67 | lost |
| `strcmp/16/aligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/16/aligned` | 3.67 | 2 | 0.55 | lost |
| `memcpy/31/aligned` | 1.67 | 2 | 1.20 | won |
| `memmove/31/aligned` | 7 | 7 | 1.00 | level |
| `memset/31/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/31/aligned` | 3.33 | 2 | 0.60 | lost |
| `memchr/31/aligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/31/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/31/aligned` | 3 | 2 | 0.67 | lost |
| `strcmp/31/aligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/31/aligned` | 3.67 | 2 | 0.55 | lost |
| `memcpy/64/aligned` | 2 | 1.67 | 0.83 | lost |
| `memmove/64/aligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/aligned` | 2.33 | 1.67 | 0.71 | lost |
| `memcmp/64/aligned` | 3.33 | 2.33 | 0.70 | lost |
| `memchr/64/aligned` | 3.33 | 2.33 | 0.70 | lost |
| `strlen/64/aligned` | 3 | 2 | 0.67 | lost |
| `strchr/64/aligned` | 4.33 | 2.67 | 0.62 | lost |
| `strcmp/64/aligned` | 5.33 | 3 | 0.56 | lost |
| `strcpy/64/aligned` | 5.33 | 2.34 | 0.44 | lost |
| `memcpy/100/aligned` | 2.67 | 2.33 | 0.87 | lost |
| `memmove/100/aligned` | 6.83 | 6.74 | 0.99 | level |
| `memset/100/aligned` | 3.67 | 2 | 0.55 | lost |
| `memcmp/100/aligned` | 4 | 2.67 | 0.67 | lost |
| `memchr/100/aligned` | 3.67 | 3 | 0.82 | lost |
| `strlen/100/aligned` | 3.33 | 2.25 | 0.68 | lost |
| `strchr/100/aligned` | 5 | 3 | 0.60 | lost |
| `strcmp/100/aligned` | 5.67 | 3 | 0.53 | lost |
| `strcpy/100/aligned` | 6 | 2.62 | 0.44 | lost |
| `memcpy/256/aligned` | 3.33 | 3 | 0.90 | lost |
| `memmove/256/aligned` | 3.33 | 3 | 0.90 | lost |
| `memset/256/aligned` | 4 | 3 | 0.75 | lost |
| `memcmp/256/aligned` | 5.67 | 3.33 | 0.59 | lost |
| `memchr/256/aligned` | 4.67 | 4.32 | 0.93 | lost |
| `strlen/256/aligned` | 5.33 | 5.47 | 1.03 | level |
| `strchr/256/aligned` | 7.33 | 5.67 | 0.77 | lost |
| `strcmp/256/aligned` | 10.3 | 6.33 | 0.61 | lost |
| `strcpy/256/aligned` | 10.7 | 5.2 | 0.49 | lost |
| `memcpy/1000/aligned` | 11.7 | 11.7 | 1.00 | level |
| `memmove/1000/aligned` | 11.7 | 11.7 | 1.00 | level |
| `memset/1000/aligned` | 12 | 11 | 0.92 | lost |
| `memcmp/1000/aligned` | 12.1 | 12.2 | 1.00 | level |
| `memchr/1000/aligned` | 8.67 | 9.69 | 1.12 | won |
| `strlen/1000/aligned` | 10.7 | 10 | 0.93 | lost |
| `strchr/1000/aligned` | 13.7 | 11.7 | 0.85 | lost |
| `strcmp/1000/aligned` | 21.7 | 13.3 | 0.62 | lost |
| `strcpy/1000/aligned` | 19.4 | 13.3 | 0.69 | lost |
| `memcpy/4096/aligned` | 50.8 | 43.3 | 0.85 | lost |
| `memmove/4096/aligned` | 43.3 | 43.3 | 1.00 | level |
| `memset/4096/aligned` | 46.3 | 43 | 0.93 | lost |
| `memcmp/4096/aligned` | 44.8 | 45.4 | 1.01 | level |
| `memchr/4096/aligned` | 25.9 | 26.5 | 1.02 | level |
| `strlen/4096/aligned` | 25.6 | 26.1 | 1.02 | level |
| `strchr/4096/aligned` | 40.3 | 37.3 | 0.93 | lost |
| `strcmp/4096/aligned` | 69 | 47.4 | 0.69 | lost |
| `strcpy/4096/aligned` | 84.2 | 54.2 | 0.64 | lost |
| `memcpy/65536/aligned` | 1,400 | 1,388 | 0.99 | level |
| `memmove/65536/aligned` | 698 | 690 | 0.99 | level |
| `memset/65536/aligned` | 696 | 700 | 1.01 | level |
| `memcmp/65536/aligned` | 1,368 | 1,370 | 1.00 | level |
| `memchr/65536/aligned` | 686 | 685 | 1.00 | level |
| `strlen/65536/aligned` | 704 | 703 | 1.00 | level |
| `strchr/65536/aligned` | 710 | 714 | 1.01 | level |
| `strcmp/65536/aligned` | 1,370 | 1,396 | 1.02 | level |
| `strcpy/65536/aligned` | 2,112 | 1,441 | 0.68 | lost |
| `memcpy/1048576/aligned` | 25,836 | 26,490 | 1.03 | level |
| `memmove/1048576/aligned` | 13,107 | 13,341 | 1.02 | level |
| `memset/1048576/aligned` | 13,423 | 13,458 | 1.00 | level |
| `memcmp/1048576/aligned` | 25,723 | 26,183 | 1.02 | level |
| `memchr/1048576/aligned` | 12,903 | 13,178 | 1.02 | level |
| `strlen/1048576/aligned` | 13,087 | 13,371 | 1.02 | level |
| `strchr/1048576/aligned` | 14,564 | 14,302 | 0.98 | level |
| `strcmp/1048576/aligned` | 30,097 | 26,599 | 0.88 | lost |
| `strcpy/1048576/aligned` | 39,726 | 27,841 | 0.70 | lost |
| `memcpy/16777216/aligned` | 1,101,172 | 1,058,661 | 0.96 | level |
| `memmove/16777216/aligned` | 489,241 | 474,640 | 0.97 | level |
| `memset/16777216/aligned` | 447,491 | 585,841 | 1.31 | won |
| `memcmp/16777216/aligned` | 990,412 | 966,431 | 0.98 | level |
| `memchr/16777216/aligned` | 415,260 | 390,081 | 0.94 | lost |
| `strlen/16777216/aligned` | 408,901 | 366,160 | 0.90 | lost |
| `strchr/16777216/aligned` | 392,730 | 415,940 | 1.06 | won |
| `strcmp/16777216/aligned` | 988,601 | 1,000,192 | 1.01 | level |
| `strcpy/16777216/aligned` | 1,709,033 | 1,077,853 | 0.63 | lost |
| `memcpy/67108864/aligned` | 4,599,848 | 5,275,010 | 1.15 | won |
| `memmove/67108864/aligned` | 3,998,618 | 3,807,527 | 0.95 | level |
| `memset/67108864/aligned` | 2,609,975 | 2,408,294 | 0.92 | lost |
| `memcmp/67108864/aligned` | 5,020,539 | 5,358,130 | 1.07 | won |
| `memchr/67108864/aligned` | 3,061,725 | 3,054,506 | 1.00 | level |
| `strlen/67108864/aligned` | 3,074,055 | 3,074,155 | 1.00 | level |
| `strchr/67108864/aligned` | 2,817,085 | 2,647,694 | 0.94 | lost |
| `strcmp/67108864/aligned` | 4,906,429 | 5,140,289 | 1.05 | level |
| `strcpy/67108864/aligned` | 7,600,413 | 6,183,261 | 0.81 | lost |
| `memcpy/1/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memmove/1/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memset/1/unaligned` | 3 | 1.67 | 0.56 | lost |
| `memcmp/1/unaligned` | 2.67 | 2 | 0.75 | lost |
| `memchr/1/unaligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/1/unaligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/1/unaligned` | 3 | 2 | 0.67 | lost |
| `strcmp/1/unaligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/1/unaligned` | 4.33 | 2.33 | 0.54 | lost |
| `memcpy/8/unaligned` | 1.67 | 2 | 1.20 | won |
| `memmove/8/unaligned` | 6.35 | 6.33 | 1.00 | level |
| `memset/8/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/8/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memchr/8/unaligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/8/unaligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/8/unaligned` | 3 | 2 | 0.67 | lost |
| `strcmp/8/unaligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/8/unaligned` | 4 | 2 | 0.50 | lost |
| `memcpy/16/unaligned` | 1.67 | 2 | 1.20 | won |
| `memmove/16/unaligned` | 6.5 | 7 | 1.08 | won |
| `memset/16/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/16/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memchr/16/unaligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/16/unaligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/16/unaligned` | 3 | 2 | 0.67 | lost |
| `strcmp/16/unaligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/16/unaligned` | 3.67 | 2 | 0.55 | lost |
| `memcpy/31/unaligned` | 1.67 | 2 | 1.20 | won |
| `memmove/31/unaligned` | 7 | 7 | 1.00 | level |
| `memset/31/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/31/unaligned` | 3.33 | 2 | 0.60 | lost |
| `memchr/31/unaligned` | 2.67 | 2 | 0.75 | lost |
| `strlen/31/unaligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/31/unaligned` | 3 | 2 | 0.67 | lost |
| `strcmp/31/unaligned` | 2.33 | 2.33 | 1.00 | level |
| `strcpy/31/unaligned` | 3.67 | 2 | 0.55 | lost |
| `memcpy/64/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memmove/64/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/unaligned` | 2.33 | 1.67 | 0.71 | lost |
| `memcmp/64/unaligned` | 3.33 | 2.33 | 0.70 | lost |
| `memchr/64/unaligned` | 3.67 | 2.67 | 0.73 | lost |
| `strlen/64/unaligned` | 3 | 2 | 0.67 | lost |
| `strchr/64/unaligned` | 4.33 | 2.67 | 0.62 | lost |
| `strcmp/64/unaligned` | 5.33 | 3 | 0.56 | lost |
| `strcpy/64/unaligned` | 5.33 | 2.33 | 0.44 | lost |
| `memcpy/100/unaligned` | 2.67 | 2.33 | 0.87 | lost |
| `memmove/100/unaligned` | 6.83 | 6.74 | 0.99 | level |
| `memset/100/unaligned` | 3.67 | 2.33 | 0.64 | lost |
| `memcmp/100/unaligned` | 4 | 2.67 | 0.67 | lost |
| `memchr/100/unaligned` | 3.67 | 3 | 0.82 | lost |
| `strlen/100/unaligned` | 3.33 | 2.38 | 0.71 | lost |
| `strchr/100/unaligned` | 5 | 3 | 0.60 | lost |
| `strcmp/100/unaligned` | 5.67 | 3 | 0.53 | lost |
| `strcpy/100/unaligned` | 6 | 2.5 | 0.42 | lost |
| `memcpy/256/unaligned` | 4.33 | 4.67 | 1.08 | won |
| `memmove/256/unaligned` | 4.33 | 4.67 | 1.08 | won |
| `memset/256/unaligned` | 4.67 | 3.33 | 0.71 | lost |
| `memcmp/256/unaligned` | 6.67 | 4.41 | 0.66 | lost |
| `memchr/256/unaligned` | 5.33 | 5 | 0.94 | lost |
| `strlen/256/unaligned` | 5.33 | 5.47 | 1.03 | level |
| `strchr/256/unaligned` | 7.33 | 5.67 | 0.77 | lost |
| `strcmp/256/unaligned` | 10.3 | 6.38 | 0.62 | lost |
| `strcpy/256/unaligned` | 11 | 5.66 | 0.51 | lost |
| `memcpy/1000/unaligned` | 12 | 13 | 1.08 | won |
| `memmove/1000/unaligned` | 12 | 12 | 1.00 | level |
| `memset/1000/unaligned` | 13 | 11 | 0.85 | lost |
| `memcmp/1000/unaligned` | 15.1 | 14.9 | 0.99 | level |
| `memchr/1000/unaligned` | 8.67 | 9.67 | 1.12 | won |
| `strlen/1000/unaligned` | 10.7 | 10 | 0.93 | lost |
| `strchr/1000/unaligned` | 13.7 | 11.9 | 0.87 | lost |
| `strcmp/1000/unaligned` | 21.7 | 15.5 | 0.71 | lost |
| `strcpy/1000/unaligned` | 19.1 | 13.7 | 0.71 | lost |
| `memcpy/4096/unaligned` | 52.7 | 61.7 | 1.17 | won |
| `memmove/4096/unaligned` | 44 | 44 | 1.00 | level |
| `memset/4096/unaligned` | 59.3 | 55.7 | 0.94 | lost |
| `memcmp/4096/unaligned` | 60.2 | 58.3 | 0.97 | level |
| `memchr/4096/unaligned` | 26.8 | 25.8 | 0.96 | level |
| `strlen/4096/unaligned` | 25.7 | 26 | 1.01 | level |
| `strchr/4096/unaligned` | 40.3 | 37.3 | 0.93 | lost |
| `strcmp/4096/unaligned` | 72.1 | 60.8 | 0.84 | lost |
| `strcpy/4096/unaligned` | 85.5 | 66.3 | 0.78 | lost |
| `memcpy/65536/unaligned` | 1,528 | 1,393 | 0.91 | lost |
| `memmove/65536/unaligned` | 701 | 711 | 1.01 | level |
| `memset/65536/unaligned` | 710 | 720 | 1.01 | level |
| `memcmp/65536/unaligned` | 1,374 | 1,417 | 1.03 | level |
| `memchr/65536/unaligned` | 687 | 686 | 1.00 | level |
| `strlen/65536/unaligned` | 704 | 703 | 1.00 | level |
| `strchr/65536/unaligned` | 726 | 714 | 0.98 | level |
| `strcmp/65536/unaligned` | 1,424 | 1,443 | 1.01 | level |
| `strcpy/65536/unaligned` | 2,226 | 1,508 | 0.68 | lost |
| `memcpy/1048576/unaligned` | 27,998 | 26,346 | 0.94 | lost |
| `memmove/1048576/unaligned` | 13,089 | 13,217 | 1.01 | level |
| `memset/1048576/unaligned` | 13,401 | 13,241 | 0.99 | level |
| `memcmp/1048576/unaligned` | 25,950 | 27,452 | 1.06 | won |
| `memchr/1048576/unaligned` | 13,263 | 13,157 | 0.99 | level |
| `strlen/1048576/unaligned` | 13,454 | 13,098 | 0.97 | level |
| `strchr/1048576/unaligned` | 14,837 | 14,281 | 0.96 | level |
| `strcmp/1048576/unaligned` | 26,523 | 27,084 | 1.02 | level |
| `strcpy/1048576/unaligned` | 42,299 | 28,572 | 0.68 | lost |
| `memcpy/16777216/unaligned` | 1,303,552 | 1,106,442 | 0.85 | lost |
| `memmove/16777216/unaligned` | 521,261 | 520,351 | 1.00 | level |
| `memset/16777216/unaligned` | 454,821 | 590,151 | 1.30 | won |
| `memcmp/16777216/unaligned` | 992,262 | 990,492 | 1.00 | level |
| `memchr/16777216/unaligned` | 437,111 | 416,320 | 0.95 | level |
| `strlen/16777216/unaligned` | 402,940 | 385,441 | 0.96 | level |
| `strchr/16777216/unaligned` | 416,010 | 403,501 | 0.97 | level |
| `strcmp/16777216/unaligned` | 1,021,182 | 945,492 | 0.93 | lost |
| `strcpy/16777216/unaligned` | 2,029,633 | 1,027,492 | 0.51 | lost |
| `memcpy/67108864/unaligned` | 5,280,509 | 5,219,829 | 0.99 | level |
| `memmove/67108864/unaligned` | 3,967,006 | 3,901,687 | 0.98 | level |
| `memset/67108864/unaligned` | 2,444,624 | 2,442,814 | 1.00 | level |
| `memcmp/67108864/unaligned` | 5,259,089 | 5,188,650 | 0.99 | level |
| `memchr/67108864/unaligned` | 3,086,965 | 3,026,775 | 0.98 | level |
| `strlen/67108864/unaligned` | 3,092,015 | 3,105,925 | 1.00 | level |
| `strchr/67108864/unaligned` | 2,777,115 | 2,684,925 | 0.97 | level |
| `strcmp/67108864/unaligned` | 5,078,489 | 5,144,909 | 1.01 | level |
| `strcpy/67108864/unaligned` | 8,203,304 | 6,017,021 | 0.73 | lost |
| `memcpy/mixed` | 3.38 | 3.29 | 0.97 | level |
| `memset/mixed` | 3.74 | 3.35 | 0.90 | lost |
| `strlen/mixed` | 2 | 1.67 | 0.83 | lost |
| `strcmp/mixed` | 2.67 | 2.75 | 1.03 | level |
| `strstr/70/found` | 15 | 11 | 0.73 | lost |
| `strstr/64K/missing` | 4,117 | 9,888 | 2.40 | won |
| `strstr/20K/hostile` | 1,021 | 100,242 | 98.23 | won |

## strings, plain: 62 won, 37 level, 142 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.33 | 2 | 0.86 | lost |
| `memmove/1/aligned` | 2.33 | 2 | 0.86 | lost |
| `memset/1/aligned` | 3 | 1.67 | 0.56 | lost |
| `memcmp/1/aligned` | 2.67 | 2 | 0.75 | lost |
| `memchr/1/aligned` | 3.33 | 2 | 0.60 | lost |
| `strlen/1/aligned` | 2.67 | 2 | 0.75 | lost |
| `strchr/1/aligned` | 3.33 | 2 | 0.60 | lost |
| `strcmp/1/aligned` | 4 | 2.67 | 0.67 | lost |
| `strcpy/1/aligned` | 5 | 2.67 | 0.53 | lost |
| `memcpy/8/aligned` | 1.67 | 2 | 1.20 | won |
| `memmove/8/aligned` | 6.35 | 6.33 | 1.00 | level |
| `memset/8/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/8/aligned` | 2.33 | 1.67 | 0.71 | lost |
| `memchr/8/aligned` | 3.33 | 2 | 0.60 | lost |
| `strlen/8/aligned` | 2.67 | 2 | 0.75 | lost |
| `strchr/8/aligned` | 3.33 | 2 | 0.60 | lost |
| `strcmp/8/aligned` | 4 | 2.67 | 0.67 | lost |
| `strcpy/8/aligned` | 4.33 | 2.67 | 0.62 | lost |
| `memcpy/16/aligned` | 1.67 | 2 | 1.20 | won |
| `memmove/16/aligned` | 6.51 | 7 | 1.07 | won |
| `memset/16/aligned` | 2 | 1.67 | 0.83 | lost |
| `memcmp/16/aligned` | 2.33 | 1.67 | 0.71 | lost |
| `memchr/16/aligned` | 3.33 | 2 | 0.60 | lost |
| `strlen/16/aligned` | 3 | 2.67 | 0.89 | lost |
| `strchr/16/aligned` | 4 | 3.17 | 0.79 | lost |
| `strcmp/16/aligned` | 5 | 3.11 | 0.62 | lost |
| `strcpy/16/aligned` | 4.33 | 3 | 0.69 | lost |
| `memcpy/31/aligned` | 1.67 | 2 | 1.20 | won |
| `memmove/31/aligned` | 7 | 7 | 1.00 | level |
| `memset/31/aligned` | 2 | 1.67 | 0.83 | lost |
| `memcmp/31/aligned` | 3.33 | 2 | 0.60 | lost |
| `memchr/31/aligned` | 4.33 | 2.67 | 0.62 | lost |
| `strlen/31/aligned` | 3 | 2.67 | 0.89 | lost |
| `strchr/31/aligned` | 4 | 3.17 | 0.79 | lost |
| `strcmp/31/aligned` | 5 | 3.11 | 0.62 | lost |
| `strcpy/31/aligned` | 4.33 | 5.13 | 1.18 | won |
| `memcpy/64/aligned` | 2 | 1.67 | 0.83 | lost |
| `memmove/64/aligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/aligned` | 2.33 | 2 | 0.86 | lost |
| `memcmp/64/aligned` | 6.33 | 2.33 | 0.37 | lost |
| `memchr/64/aligned` | 4.67 | 2.67 | 0.57 | lost |
| `strlen/64/aligned` | 4.33 | 4.67 | 1.08 | won |
| `strchr/64/aligned` | 5.33 | 5.55 | 1.04 | level |
| `strcmp/64/aligned` | 9.67 | 6 | 0.62 | lost |
| `strcpy/64/aligned` | 8 | 6.79 | 0.85 | lost |
| `memcpy/100/aligned` | 4.33 | 2.33 | 0.54 | lost |
| `memmove/100/aligned` | 7.83 | 6.72 | 0.86 | lost |
| `memset/100/aligned` | 4 | 2.67 | 0.67 | lost |
| `memcmp/100/aligned` | 7.33 | 3.33 | 0.45 | lost |
| `memchr/100/aligned` | 5.41 | 3.67 | 0.68 | lost |
| `strlen/100/aligned` | 4.67 | 4.67 | 1.00 | level |
| `strchr/100/aligned` | 6 | 5.51 | 0.92 | lost |
| `strcmp/100/aligned` | 14.7 | 8 | 0.55 | lost |
| `strcpy/100/aligned` | 8.33 | 9.93 | 1.19 | won |
| `memcpy/256/aligned` | 6.86 | 3 | 0.44 | lost |
| `memmove/256/aligned` | 6.74 | 3 | 0.45 | lost |
| `memset/256/aligned` | 6 | 5.33 | 0.89 | lost |
| `memcmp/256/aligned` | 9.33 | 6 | 0.64 | lost |
| `memchr/256/aligned` | 8.67 | 7.66 | 0.88 | lost |
| `strlen/256/aligned` | 8.67 | 7.91 | 0.91 | lost |
| `strchr/256/aligned` | 11.7 | 9.31 | 0.80 | lost |
| `strcmp/256/aligned` | 16.3 | 18 | 1.10 | won |
| `strcpy/256/aligned` | 15.7 | 22.6 | 1.44 | won |
| `memcpy/1000/aligned` | 22.7 | 11.7 | 0.51 | lost |
| `memmove/1000/aligned` | 22.7 | 11.7 | 0.51 | lost |
| `memset/1000/aligned` | 21.3 | 21.3 | 1.00 | level |
| `memcmp/1000/aligned` | 26.7 | 22 | 0.83 | lost |
| `memchr/1000/aligned` | 21.3 | 17.7 | 0.83 | lost |
| `strlen/1000/aligned` | 16.7 | 14.1 | 0.85 | lost |
| `strchr/1000/aligned` | 27 | 24.4 | 0.90 | lost |
| `strcmp/1000/aligned` | 47.3 | 64 | 1.35 | won |
| `strcpy/1000/aligned` | 36.7 | 88.7 | 2.42 | won |
| `memcpy/4096/aligned` | 54 | 43.3 | 0.80 | lost |
| `memmove/4096/aligned` | 86.7 | 43.3 | 0.50 | lost |
| `memset/4096/aligned` | 47.7 | 85.3 | 1.79 | won |
| `memcmp/4096/aligned` | 99.3 | 86.5 | 0.87 | lost |
| `memchr/4096/aligned` | 72 | 66 | 0.92 | lost |
| `strlen/4096/aligned` | 48.8 | 46.3 | 0.95 | lost |
| `strchr/4096/aligned` | 91.7 | 90.1 | 0.98 | level |
| `strcmp/4096/aligned` | 156 | 258 | 1.65 | won |
| `strcpy/4096/aligned` | 106 | 365 | 3.43 | won |
| `memcpy/65536/aligned` | 1,405 | 1,388 | 0.99 | level |
| `memmove/65536/aligned` | 1,367 | 689 | 0.50 | lost |
| `memset/65536/aligned` | 702 | 1,365 | 1.95 | won |
| `memcmp/65536/aligned` | 1,552 | 1,697 | 1.09 | won |
| `memchr/65536/aligned` | 1,101 | 1,032 | 0.94 | lost |
| `strlen/65536/aligned` | 793 | 780 | 0.98 | level |
| `strchr/65536/aligned` | 1,394 | 1,406 | 1.01 | level |
| `strcmp/65536/aligned` | 2,417 | 4,119 | 1.70 | won |
| `strcpy/65536/aligned` | 2,206 | 6,824 | 3.09 | won |
| `memcpy/1048576/aligned` | 25,961 | 26,583 | 1.02 | level |
| `memmove/1048576/aligned` | 21,907 | 13,292 | 0.61 | lost |
| `memset/1048576/aligned` | 13,693 | 21,862 | 1.60 | won |
| `memcmp/1048576/aligned` | 26,586 | 29,600 | 1.11 | won |
| `memchr/1048576/aligned` | 19,079 | 17,758 | 0.93 | lost |
| `strlen/1048576/aligned` | 15,527 | 15,066 | 0.97 | level |
| `strchr/1048576/aligned` | 23,245 | 23,086 | 0.99 | level |
| `strcmp/1048576/aligned` | 40,068 | 65,706 | 1.64 | won |
| `strcpy/1048576/aligned` | 42,271 | 113,246 | 2.68 | won |
| `memcpy/16777216/aligned` | 1,123,882 | 1,028,721 | 0.92 | lost |
| `memmove/16777216/aligned` | 568,075 | 438,934 | 0.77 | lost |
| `memset/16777216/aligned` | 457,215 | 585,967 | 1.28 | won |
| `memcmp/16777216/aligned` | 963,477 | 952,280 | 0.99 | level |
| `memchr/16777216/aligned` | 452,244 | 434,574 | 0.96 | level |
| `strlen/16777216/aligned` | 417,234 | 370,113 | 0.89 | lost |
| `strchr/16777216/aligned` | 454,635 | 439,364 | 0.97 | level |
| `strcmp/16777216/aligned` | 959,357 | 1,157,932 | 1.21 | won |
| `strcpy/16777216/aligned` | 1,531,197 | 1,889,500 | 1.23 | won |
| `memcpy/67108864/aligned` | 4,561,858 | 5,070,746 | 1.11 | won |
| `memmove/67108864/aligned` | 2,658,666 | 2,798,396 | 1.05 | won |
| `memset/67108864/aligned` | 2,269,712 | 2,386,175 | 1.05 | won |
| `memcmp/67108864/aligned` | 4,333,301 | 4,034,884 | 0.93 | lost |
| `memchr/67108864/aligned` | 2,066,730 | 1,957,980 | 0.95 | lost |
| `strlen/67108864/aligned` | 2,022,391 | 1,946,370 | 0.96 | level |
| `strchr/67108864/aligned` | 2,064,832 | 2,100,371 | 1.02 | level |
| `strcmp/67108864/aligned` | 4,409,191 | 4,799,991 | 1.09 | won |
| `strcpy/67108864/aligned` | 6,720,384 | 7,518,856 | 1.12 | won |
| `memcpy/1/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memmove/1/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memset/1/unaligned` | 3 | 1.67 | 0.56 | lost |
| `memcmp/1/unaligned` | 2.67 | 2 | 0.75 | lost |
| `memchr/1/unaligned` | 3.33 | 2 | 0.60 | lost |
| `strlen/1/unaligned` | 2.67 | 2 | 0.75 | lost |
| `strchr/1/unaligned` | 3.33 | 2 | 0.60 | lost |
| `strcmp/1/unaligned` | 4 | 2.67 | 0.67 | lost |
| `strcpy/1/unaligned` | 5 | 3 | 0.60 | lost |
| `memcpy/8/unaligned` | 1.67 | 2 | 1.20 | won |
| `memmove/8/unaligned` | 6.35 | 6.33 | 1.00 | level |
| `memset/8/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/8/unaligned` | 2.33 | 1.67 | 0.71 | lost |
| `memchr/8/unaligned` | 3.33 | 2 | 0.60 | lost |
| `strlen/8/unaligned` | 2.67 | 2 | 0.75 | lost |
| `strchr/8/unaligned` | 3.33 | 2 | 0.60 | lost |
| `strcmp/8/unaligned` | 4 | 2.67 | 0.67 | lost |
| `strcpy/8/unaligned` | 4.33 | 4 | 0.92 | lost |
| `memcpy/16/unaligned` | 1.67 | 2 | 1.20 | won |
| `memmove/16/unaligned` | 6.51 | 7 | 1.08 | won |
| `memset/16/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memcmp/16/unaligned` | 2.33 | 1.67 | 0.71 | lost |
| `memchr/16/unaligned` | 3.33 | 2 | 0.60 | lost |
| `strlen/16/unaligned` | 3 | 2.67 | 0.89 | lost |
| `strchr/16/unaligned` | 4 | 3.17 | 0.79 | lost |
| `strcmp/16/unaligned` | 5 | 4 | 0.80 | lost |
| `strcpy/16/unaligned` | 4.33 | 4 | 0.92 | lost |
| `memcpy/31/unaligned` | 1.67 | 2 | 1.20 | won |
| `memmove/31/unaligned` | 7 | 7 | 1.00 | level |
| `memset/31/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memcmp/31/unaligned` | 3.33 | 2 | 0.60 | lost |
| `memchr/31/unaligned` | 4.33 | 2.67 | 0.62 | lost |
| `strlen/31/unaligned` | 3.33 | 2.67 | 0.80 | lost |
| `strchr/31/unaligned` | 4.33 | 3.17 | 0.73 | lost |
| `strcmp/31/unaligned` | 5 | 5.33 | 1.07 | won |
| `strcpy/31/unaligned` | 5 | 5.82 | 1.16 | won |
| `memcpy/64/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memmove/64/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/unaligned` | 2.33 | 2 | 0.86 | lost |
| `memcmp/64/unaligned` | 6.33 | 2.33 | 0.37 | lost |
| `memchr/64/unaligned` | 4.67 | 2.94 | 0.63 | lost |
| `strlen/64/unaligned` | 4.33 | 4.67 | 1.08 | won |
| `strchr/64/unaligned` | 5.33 | 5.5 | 1.03 | level |
| `strcmp/64/unaligned` | 9.67 | 7.67 | 0.79 | lost |
| `strcpy/64/unaligned` | 8 | 9.52 | 1.19 | won |
| `memcpy/100/unaligned` | 4.67 | 2.33 | 0.50 | lost |
| `memmove/100/unaligned` | 7.67 | 6.72 | 0.88 | lost |
| `memset/100/unaligned` | 4 | 2.67 | 0.67 | lost |
| `memcmp/100/unaligned` | 7.33 | 3.67 | 0.50 | lost |
| `memchr/100/unaligned` | 5.68 | 4.1 | 0.72 | lost |
| `strlen/100/unaligned` | 5.33 | 4.67 | 0.88 | lost |
| `strchr/100/unaligned` | 6.67 | 5.5 | 0.83 | lost |
| `strcmp/100/unaligned` | 14.7 | 11 | 0.75 | lost |
| `strcpy/100/unaligned` | 8.33 | 11.7 | 1.40 | won |
| `memcpy/256/unaligned` | 7.83 | 4.67 | 0.60 | lost |
| `memmove/256/unaligned` | 9.72 | 4.67 | 0.48 | lost |
| `memset/256/unaligned` | 6.67 | 6.67 | 1.00 | level |
| `memcmp/256/unaligned` | 9.33 | 7.22 | 0.77 | lost |
| `memchr/256/unaligned` | 9.67 | 7.53 | 0.78 | lost |
| `strlen/256/unaligned` | 8.67 | 7.76 | 0.90 | lost |
| `strchr/256/unaligned` | 11.7 | 9.33 | 0.80 | lost |
| `strcmp/256/unaligned` | 16.3 | 21.7 | 1.33 | won |
| `strcpy/256/unaligned` | 16.3 | 24.7 | 1.51 | won |
| `memcpy/1000/unaligned` | 24 | 13 | 0.54 | lost |
| `memmove/1000/unaligned` | 23 | 12 | 0.52 | lost |
| `memset/1000/unaligned` | 21.3 | 21.3 | 1.00 | level |
| `memcmp/1000/unaligned` | 28 | 24.9 | 0.89 | lost |
| `memchr/1000/unaligned` | 21.3 | 18 | 0.84 | lost |
| `strlen/1000/unaligned` | 17.1 | 14.1 | 0.83 | lost |
| `strchr/1000/unaligned` | 27.7 | 24 | 0.87 | lost |
| `strcmp/1000/unaligned` | 47.3 | 76.3 | 1.61 | won |
| `strcpy/1000/unaligned` | 37.1 | 91 | 2.45 | won |
| `memcpy/4096/unaligned` | 55.2 | 61.7 | 1.12 | won |
| `memmove/4096/unaligned` | 86.7 | 44 | 0.51 | lost |
| `memset/4096/unaligned` | 59.7 | 86.7 | 1.45 | won |
| `memcmp/4096/unaligned` | 112 | 99.9 | 0.89 | lost |
| `memchr/4096/unaligned` | 73 | 66.3 | 0.91 | lost |
| `strlen/4096/unaligned` | 49.1 | 46.3 | 0.94 | lost |
| `strchr/4096/unaligned` | 91.7 | 89.7 | 0.98 | level |
| `strcmp/4096/unaligned` | 180 | 302 | 1.68 | won |
| `strcpy/4096/unaligned` | 107 | 369 | 3.44 | won |
| `memcpy/65536/unaligned` | 1,532 | 1,395 | 0.91 | lost |
| `memmove/65536/unaligned` | 1,367 | 713 | 0.52 | lost |
| `memset/65536/unaligned` | 706 | 1,372 | 1.94 | won |
| `memcmp/65536/unaligned` | 1,787 | 1,985 | 1.11 | won |
| `memchr/65536/unaligned` | 1,103 | 1,033 | 0.94 | lost |
| `strlen/65536/unaligned` | 793 | 780 | 0.98 | level |
| `strchr/65536/unaligned` | 1,394 | 1,408 | 1.01 | level |
| `strcmp/65536/unaligned` | 2,755 | 4,812 | 1.75 | won |
| `strcpy/65536/unaligned` | 2,339 | 6,818 | 2.91 | won |
| `memcpy/1048576/unaligned` | 27,953 | 26,376 | 0.94 | lost |
| `memmove/1048576/unaligned` | 21,889 | 13,356 | 0.61 | lost |
| `memset/1048576/unaligned` | 13,546 | 21,876 | 1.61 | won |
| `memcmp/1048576/unaligned` | 29,340 | 33,529 | 1.14 | won |
| `memchr/1048576/unaligned` | 19,082 | 17,801 | 0.93 | lost |
| `strlen/1048576/unaligned` | 15,152 | 15,027 | 0.99 | level |
| `strchr/1048576/unaligned` | 22,711 | 23,178 | 1.02 | level |
| `strcmp/1048576/unaligned` | 44,090 | 77,019 | 1.75 | won |
| `strcpy/1048576/unaligned` | 42,473 | 112,691 | 2.65 | won |
| `memcpy/16777216/unaligned` | 1,134,630 | 1,047,800 | 0.92 | lost |
| `memmove/16777216/unaligned` | 498,768 | 424,534 | 0.85 | lost |
| `memset/16777216/unaligned` | 416,364 | 584,386 | 1.40 | won |
| `memcmp/16777216/unaligned` | 926,010 | 931,790 | 1.01 | level |
| `memchr/16777216/unaligned` | 462,639 | 412,674 | 0.89 | lost |
| `strlen/16777216/unaligned` | 420,774 | 345,469 | 0.82 | lost |
| `strchr/16777216/unaligned` | 451,864 | 425,941 | 0.94 | lost |
| `strcmp/16777216/unaligned` | 979,089 | 1,308,023 | 1.34 | won |
| `strcpy/16777216/unaligned` | 1,699,325 | 1,858,318 | 1.09 | won |
| `memcpy/67108864/unaligned` | 4,655,744 | 5,045,471 | 1.08 | won |
| `memmove/67108864/unaligned` | 2,745,926 | 2,863,467 | 1.04 | level |
| `memset/67108864/unaligned` | 2,317,582 | 2,395,874 | 1.03 | level |
| `memcmp/67108864/unaligned` | 4,440,489 | 4,064,980 | 0.92 | lost |
| `memchr/67108864/unaligned` | 2,074,280 | 2,098,910 | 1.01 | level |
| `strlen/67108864/unaligned` | 2,023,711 | 1,971,731 | 0.97 | level |
| `strchr/67108864/unaligned` | 2,117,452 | 2,080,602 | 0.98 | level |
| `strcmp/67108864/unaligned` | 4,284,371 | 5,257,459 | 1.23 | won |
| `strcpy/67108864/unaligned` | 7,208,408 | 7,529,066 | 1.04 | level |
| `memcpy/mixed` | 3.55 | 3.28 | 0.92 | lost |
| `memset/mixed` | 3.95 | 3.4 | 0.86 | lost |
| `strlen/mixed` | 2.84 | 2.8 | 0.99 | level |
| `strcmp/mixed` | 4.56 | 3.38 | 0.74 | lost |
| `strstr/70/found` | 16.7 | 11.7 | 0.70 | lost |
| `strstr/64K/missing` | 7,698 | 10,420 | 1.35 | won |
| `strstr/20K/hostile` | 1,492 | 100,464 | 67.32 | won |

## recorded: 16 won, 15 level, 3 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `bash/memchr` | 2 | 1.67 | 4.17 | 4.34 | 0.83 | lost |
| `bash/memcpy` | 2.4 | 2.92 | 7.96 | 2.92 | 1.22 | won |
| `bash/memset` | 1.67 | 1.67 | 2 | 2 | 1.00 | level |
| `bash/strchr` | 2.03 | 2.37 | 5.88 | 3.35 | 1.17 | won |
| `bash/strcmp` | 2.11 | 2.64 | 4.71 | 4.85 | 1.25 | won |
| `bash/strcpy` | 2.13 | 2.95 | 4.91 | 3.24 | 1.38 | won |
| `bash/strlen` | 1.72 | 1.71 | 3.81 | 2.08 | 0.99 | level |
| `bash/strncmp` | 2.21 | 2 | 2.33 |  | 0.91 | lost |
| `coreutils/memchr` | 2.14 | 2.37 | 12.4 | 14.9 | 1.11 | won |
| `coreutils/memcmp` | 2.45 | 2.35 | 5.45 | 5.04 | 0.96 | level |
| `coreutils/memcpy` | 2.44 | 3.19 | 8.3 | 3.86 | 1.31 | won |
| `coreutils/strlen` | 1.89 | 2.03 | 3.71 | 2.15 | 1.08 | won |
| `git/memchr` | 2.02 | 2.02 | 4.67 | 3.92 | 1.00 | level |
| `git/memcpy` | 2.35 | 2.85 | 8.11 | 4.58 | 1.21 | won |
| `git/strncmp` | 2.19 | 2.82 | 2.71 |  | 1.24 | won |
| `node/memcmp` | 2.05 | 2.05 | 10.1 | 6.6 | 1.00 | level |
| `node/memcpy` | 4.7 | 5.05 | 10.8 | 6.27 | 1.07 | won |
| `node/memmove` | 2.62 | 3.07 | 11.3 | 3.37 | 1.17 | won |
| `node/memset` | 2.5 | 2.55 | 4.09 | 3.75 | 1.02 | level |
| `perl/memchr` | 2.46 | 2.44 | 11.5 | 9.15 | 0.99 | level |
| `perl/memcmp` | 1.67 | 1.67 | 5.59 | 4.84 | 1.00 | level |
| `perl/memcpy` | 2.2 | 2.66 | 8.02 | 2.92 | 1.21 | won |
| `perl/memmove` | 2.43 | 2.36 | 9.11 | 4.03 | 0.97 | level |
| `python3/memcmp` | 2.17 | 2.16 | 3.89 | 5.09 | 0.99 | level |
| `python3/memcpy` | 3.21 | 3.58 | 9.02 | 4.32 | 1.12 | won |
| `python3/memmove` | 3.94 | 4.18 | 7.7 | 4.84 | 1.06 | won |
| `python3/memset` | 2.59 | 2.67 | 5.63 | 4.45 | 1.03 | level |
| `python3/strchr` | 2 | 2 | 8.94 | 11.2 | 1.00 | level |
| `python3/strlen` | 2.08 | 2.1 | 5.64 | 2.67 | 1.01 | level |
| `sed/memcpy` | 3.15 | 3.29 | 8.57 | 3.56 | 1.04 | level |
| `sqlite3/memcmp` | 2.07 | 2.05 | 9.98 | 3.59 | 0.99 | level |
| `sqlite3/memcpy` | 2.27 | 2.56 | 11.4 | 2.86 | 1.13 | won |
| `sqlite3/memmove` | 2.36 | 2.34 | 6.05 | 1.7 | 0.72 | lost |
| `sqlite3/memset` | 1.95 | 2.18 | 2.55 | 2.51 | 1.12 | won |

## numbers: 28 won, 3 level, 17 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `snprintf/%d` | 22.1 | 33.7 | 73.8 | 33.6 | 1.52 | won |
| `snprintf/%5u|%-8x` | 86.1 | 68 | 155 | 71 | 0.79 | lost |
| `snprintf/%s:%d: %s` | 42.6 | 70 | 191 | 70.3 | 1.64 | won |
| `snprintf/%.2f` | 111 | 159 | 197 | 155 | 1.39 | won |
| `snprintf/%g` | 130 | 164 | 227 | 161 | 1.24 | won |
| `snprintf/%.17g` | 145 | 268 | 250 | 264 | 1.73 | won |
| `snprintf/%e/big` | 161 | 381 | 670 | 384 | 2.37 | won |
| `snprintf/%f/tiny` | 82.7 | 201 | 440 | 208 | 2.43 | won |
| `snprintf/%Lf` | 132 | 211 | 243 | 206 | 1.56 | won |
| `strtod/short` | 12.5 | 49 | 206 | 25.1 | 2.00 | won |
| `strtod/17` | 21.6 | 75.1 | 204 | 49.1 | 2.27 | won |
| `strtod/exponents` | 25.8 | 117 | 1,197 | 61.1 | 2.37 | won |
| `strtod/halfway` | 260 | 83.3 | 485 | 4,714 | 0.32 | lost |
| `strtol/10` | 18.8 | 16.1 | 13.9 | 15.8 | 0.74 | lost |
| `strtoul/16` | 18.4 | 15 | 13.1 | 17.4 | 0.71 | lost |
| `sscanf/%d %s %f` | 145 | 140 | 368 | 139 | 0.96 | level |
| `qsort/ints` | 7,398,391 | 10,501,986 | 65,769,310 | 4,370,868 | 0.59 | lost |
| `qsort/100` | 2,277 | 2,104 | 23,382 | 1,906 | 0.84 | lost |
| `qsort/sorted` | 315 | 1,145 | 1,398 | 1,732 | 3.63 | won |
| `qsort/strings` | 551,765 | 665,321 | 2,520,907 | 401,434 | 0.73 | lost |
| `exp` | 4.8 | 4.67 | 4.46 |  | 0.93 | lost |
| `log` | 4.92 | 4.38 | 5.62 |  | 0.89 | lost |
| `pow` | 12.7 | 12 | 16.3 |  | 0.94 | lost |
| `sin` | 9.7 | 10.9 | 9.44 |  | 0.97 | level |
| `sin/large` | 134 | 104 | 105 | 19.7 | 0.15 | lost |
| `atan2` | 15.5 | 14.1 | 11 |  | 0.71 | lost |
| `fputs/line` | 12.3 | 20.8 | 52 |  | 1.69 | won |
| `putc_unlocked` | 0.767 | 0.931 | 3 |  | 1.21 | won |
| `fgets/line` | 12.3 | 19 | 39.5 |  | 1.55 | won |
| `getline` | 12.7 | 17.5 | 41.8 |  | 1.38 | won |
| `getc` | 3.09 | 2.16 | 2.56 |  | 0.70 | lost |
| `fread/4K` | 343 | 663 | 851 |  | 1.93 | won |
| `fprintf/%d %s` | 40.5 | 55.5 | 122 |  | 1.37 | won |
| `fwrite/100` | 11.6 | 26.9 | 78.1 |  | 2.31 | won |
| `regexec/short/0` | 96.2 | 86 | 334 |  | 0.89 | lost |
| `regexec/20K/0` | 185 | 203 | 299 |  | 1.10 | won |
| `regexec/short/1` | 467 | 984 | 1,273 |  | 2.11 | won |
| `regexec/20K/1` | 33,709 | 65,331 | 310,562 |  | 1.94 | won |
| `regexec/short/2` | 27.4 | 70.7 | 561 |  | 2.58 | won |
| `regexec/20K/2` | 161 | 186 | 118,408 |  | 1.15 | won |
| `regexec/short/3` | 65.9 | 102 | 795 |  | 1.55 | won |
| `regexec/20K/3` | 13,434 | 20,141 | 184,582 |  | 1.50 | won |
| `regcomp` | 175 | 4,319 | 17,777 |  | 24.71 | won |
| `localtime_r` | 37.7 | 34.5 | 161 |  | 0.92 | lost |
| `mktime` | 87.5 | 1,540 | 318 |  | 3.63 | won |
| `strftime` | 96.4 | 67.7 | 571 |  | 0.70 | lost |
| `clock_gettime` | 28.3 | 28 | 28.3 |  | 0.99 | level |
| `getenv/missing` | 41.7 | 28 | 139 |  | 0.67 | lost |

## threads: 5 won, 2 level, 1 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `pthread_create+join` | 44,969 | 52,079 | 51,284 | 1.14 | won |
| `mutex/alone` | 5.36 | 5.33 | 5.4 | 1.00 | level |
| `rwlock/read` | 5.44 | 7.19 | 6.91 | 1.27 | won |
| `sem/alone` | 6.18 | 6.32 | 8.07 | 1.02 | level |
| `mutex/contended/few` | 18.4 | 25.4 | 71.3 | 1.38 | won |
| `mutex/contended/many` | 26 | 29.5 | 194 | 1.13 | won |
| `cond/pingpong` | 13,893 | 13,247 | 12,814 | 0.92 | lost |
| `sem/pingpong` | 180 | 15,386 | 287 | 1.60 | won |

## heap: 4 won, 12 level, 16 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `one-block/1` | 10.1 | 7.96 | 268 | 6.49 | 11.9 | 7.74 | 0.64 | lost |
| `one-block/1/memory-KB` | 1,564 | 1,564 | 1,564 | 3,314 | 1,582 | 4,736 | 1.00 | level |
| `thousand-live/1` | 8.71 | 10.7 | 67.3 | 7.72 | 12.5 | 8.51 | 0.89 | lost |
| `thousand-live/1/memory-KB` | 1,564 | 1,664 | 1,564 | 5,376 | 2,432 | 5,760 | 1.00 | level |
| `freed-by-others/1` | 14.8 | 16.8 | 75.2 | 9.88 | 13.6 | 10.9 | 0.67 | lost |
| `freed-by-others/1/memory-KB` | 1,628 | 2,048 | 1,582 | 5,408 | 2,944 | 6,144 | 0.97 | level |
| `big/1` | 27 | 828 | 13,815 | 367 | 536 | 10.3 | 0.38 | lost |
| `big/1/memory-KB` | 9,664 | 3,460 | 1,564 | 11,516 | 5,632 | 14,208 | 0.16 | lost |
| `growing/1` | 97.2 | 97.1 | 863 | 167 | 218 | 94.9 | 0.98 | level |
| `growing/1/memory-KB` | 1,564 | 1,564 | 1,564 | 3,314 | 1,582 | 4,736 | 1.00 | level |
| `one-block/4` | 2.62 | 2.06 | 1,626 | 1.71 | 3.02 | 5.33 | 0.65 | lost |
| `one-block/4/memory-KB` | 1,564 | 1,564 | 1,564 | 5,374 | 1,920 | 4,736 | 1.00 | level |
| `thousand-live/4` | 2.04 | 2.6 | 584 | 2.6 | 3.23 | 2.22 | 1.09 | won |
| `thousand-live/4/memory-KB` | 4,096 | 4,352 | 2,496 | 11,540 | 5,504 | 8,448 | 0.61 | lost |
| `freed-by-others/4` | 14.8 | 36.6 | 619 | 51.6 | 16.6 | 14.6 | 0.98 | level |
| `freed-by-others/4/memory-KB` | 3,648 | 2,432 | 1,564 | 9,520 | 5,504 | 11,136 | 0.43 | lost |
| `big/4` | 7.17 | 291 | 25,577 | 295 | 137 | 30.3 | 4.22 | won |
| `big/4/memory-KB` | 33,152 | 10,768 | 1,564 | 50,470 | 18,240 | 47,460 | 0.05 | lost |
| `growing/4` | 24.4 | 24.7 | 18,458 | 44.1 | 57.2 | 87.3 | 1.01 | level |
| `growing/4/memory-KB` | 1,564 | 1,564 | 1,564 | 5,376 | 1,920 | 4,736 | 1.00 | level |
| `one-block/16` | 0.679 | 0.586 | 1,607 | 0.51 | 0.764 | 1.94 | 0.75 | lost |
| `one-block/16/memory-KB` | 1,564 | 1,564 | 1,564 | 13,616 | 3,584 | 4,736 | 1.00 | level |
| `thousand-live/16` | 0.606 | 0.781 | 1,223 | 0.793 | 0.92 | 0.805 | 1.29 | won |
| `thousand-live/16/memory-KB` | 16,384 | 14,976 | 9,024 | 32,180 | 17,920 | 19,648 | 0.55 | lost |
| `freed-by-others/16` | 7.14 | 13.8 | 802 | 21 | 6 | 5.48 | 0.77 | lost |
| `freed-by-others/16/memory-KB` | 10,368 | 3,520 | 1,564 | 21,884 | 13,696 | 22,976 | 0.15 | lost |
| `big/16` | 2.14 | 176 | 22,030 | 126 | 42.2 | 830 | 19.70 | won |
| `big/16/memory-KB` | 115,264 | 38,992 | 6,518 | 132,612 | 68,608 | 70,934 | 0.06 | lost |
| `growing/16` | 8.42 | 8.04 | 22,762 | 16.5 | 19.3 | 32 | 0.96 | level |
| `growing/16/memory-KB` | 1,564 | 1,564 | 1,564 | 11,570 | 3,584 | 4,736 | 1.00 | level |
| `a-second-after-freeing-all/1/memory-KB` | 1,764 | 7,860 | 116 | 81,188 | 69,952 | 72,480 | 0.07 | lost |
| `a-second-after-freeing-all/8/memory-KB` | 13,306 | 66,736 | 200 | 623,012 | 547,266 | 543,410 | 0.02 | lost |

## start: 2 won, 4 level, 2 lost, 1 not measured with ours

| row | blibc | glibc | glibc-dynamic | musl | musl-dynamic | x | |
|---|--:|--:|--:|--:|--:|--:|---|
| `an empty program` |  | 145 |  |  |  |  | missing |
| `hello` | 144 | 338 | 495 | 141 | 261 | 0.98 | level |
| `hello/faults` | 6.5 | 27.5 | 55.5 | 6 | 26.5 | 0.92 | lost |
| `hello/memory-KB` | 1,408 | 1,408 | 1,408 | 1,408 | 1,408 | 1.00 | level |
| `hello/system-calls` | 3 | 17 | 37 | 5 | 10 | 1.67 | won |
| `print` | 174 | 341 | 536 | 183 | 268 | 1.05 | level |
| `print/faults` | 13.5 | 30.5 | 65.5 | 9 | 27 | 0.67 | lost |
| `print/memory-KB` | 1,408 | 1,408 | 1,664 | 1,408 | 1,408 | 1.00 | level |
| `print/system-calls` | 5 | 18 | 40 | 11 | 11 | 2.20 | won |

## heapprograms: 0 won, 4 level, 11 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `cfrac` | 407,603 | 422,978 | 678,100 | 411,909 | 431,461 | 429,424 | 1.01 | level |
| `cfrac/faults` | 109 | 107 | 778 | 57 | 163 | 1,050 | 0.52 | lost |
| `cfrac/memory-KB` | 1,408 | 1,408 | 1,408 | 3,308 | 1,664 | 4,992 | 1.00 | level |
| `espresso` | 4,954,398 | 5,342,972 | 10,451,171 | 4,875,439 | 5,092,142 | 4,825,349 | 0.97 | level |
| `espresso/faults` | 517 | 715 | 427,637 | 65.5 | 462 | 1,349 | 0.13 | lost |
| `espresso/memory-KB` | 2,240 | 1,792 | 1,408 | 9,598 | 3,072 | 6,272 | 0.63 | lost |
| `mstress/1` | 14,179 | 21,573 | 38,436 | 13,420 | 16,917 | 18,029 | 0.95 | lost |
| `mstress/1/faults` | 856 | 2,496 | 6,174 | 65 | 1,048 | 1,777 | 0.08 | lost |
| `mstress/1/memory-KB` | 3,328 | 3,820 | 3,074 | 11,520 | 5,120 | 7,808 | 0.92 | lost |
| `mstress/4` | 123,757 | 165,837 | 490,638 | 121,532 | 254,753 | 143,850 | 0.98 | level |
| `mstress/4/faults` | 13,594 | 27,144 | 96,515 | 145 | 87,454 | 12,471 | 0.01 | lost |
| `mstress/4/memory-KB` | 53,504 | 77,224 | 38,590 | 94,496 | 46,846 | 50,240 | 0.72 | lost |
| `mstress/16` | 339,900 | 573,199 | 5,475,722 | 292,319 | 596,392 | 382,614 | 0.86 | lost |
| `mstress/16/faults` | 146,286 | 355,304 | 674,256 | 610 | 657,424 | 67,044 | 0.00 | lost |
| `mstress/16/memory-KB` | 313,908 | 488,110 | 241,930 | 329,014 | 285,812 | 266,118 | 0.77 | lost |

## programs: 8 won, 20 level, 15 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `lua/tables` | 201,509 | 201,035 | 225,034 | 1.00 | level |
| `lua/tables/faults` | 584 | 608 | 644 | 1.04 | level |
| `lua/tables/memory-KB` | 2,560 | 3,456 | 2,560 | 1.00 | level |
| `lua/strings` | 242,707 | 273,451 | 313,553 | 1.13 | won |
| `lua/strings/faults` | 5,340 | 5,127 | 5,200 | 0.96 | level |
| `lua/strings/memory-KB` | 21,376 | 20,452 | 19,302 | 0.90 | lost |
| `lua/sort` | 88,116 | 92,783 | 97,807 | 1.05 | won |
| `lua/sort/faults` | 980 | 964 | 1,057 | 0.98 | level |
| `lua/sort/memory-KB` | 4,096 | 3,920 | 3,108 | 0.76 | lost |
| `sqlite` | 131,496 | 131,214 | 186,523 | 1.00 | level |
| `sqlite/faults` | 3,406 | 2,598 | 4,732 | 0.76 | lost |
| `sqlite/memory-KB` | 14,848 | 10,622 | 10,244 | 0.69 | lost |
| `zstd/pack` | 30,301 | 32,433 | 32,065 | 1.06 | won |
| `zstd/pack/faults` | 1,538 | 1,540 | 1,520 | 0.99 | level |
| `zstd/pack/memory-KB` | 6,656 | 7,296 | 6,656 | 1.00 | level |
| `zstd/pack-4-threads` | 33,097 | 29,355 | 32,739 | 0.89 | lost |
| `zstd/pack-4-threads/faults` | 1,551 | 1,546 | 1,523 | 0.98 | level |
| `zstd/pack-4-threads/memory-KB` | 6,784 | 7,296 | 6,656 | 0.98 | level |
| `zstd/unpack` | 11,585 | 12,996 | 10,976 | 0.95 | lost |
| `zstd/unpack/faults` | 960 | 962 | 945 | 0.98 | level |
| `zstd/unpack/memory-KB` | 4,352 | 4,992 | 4,096 | 0.94 | lost |
| `busybox/sort` | 34,701 | 36,008 | 90,901 | 1.04 | level |
| `busybox/sort/faults` | 1,024 | 836 | 1,754 | 0.82 | lost |
| `busybox/sort/memory-KB` | 4,736 | 4,736 | 3,328 | 0.70 | lost |
| `busybox/grep` | 13,761 | 16,970 | 47,739 | 1.23 | won |
| `busybox/grep/faults` | 52.5 | 65 | 28 | 0.53 | lost |
| `busybox/grep/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `busybox/awk` | 47,662 | 50,157 | 74,257 | 1.05 | won |
| `busybox/awk/faults` | 153 | 142 | 1,012 | 0.92 | lost |
| `busybox/awk/memory-KB` | 1,408 | 2,048 | 1,408 | 1.00 | level |
| `busybox/sed` | 26,141 | 29,468 | 61,498 | 1.13 | won |
| `busybox/sed/faults` | 55 | 62 | 26.5 | 0.48 | lost |
| `busybox/sed/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `busybox/sha256sum` | 8,102 | 9,523 | 9,168 | 1.13 | won |
| `busybox/sha256sum/faults` | 32.5 | 45.5 | 24 | 0.74 | lost |
| `busybox/sha256sum/memory-KB` | 1,408 | 1,536 | 1,408 | 1.00 | level |
| `busybox/sh` | 71,135 | 78,500 | 102,628 | 1.10 | won |
| `busybox/sh/faults` | 39 | 49 | 24 | 0.62 | lost |
| `busybox/sh/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `redis/set` | 2,170 | 2,038 | 2,432 | 0.94 | lost |
| `redis/get` | 2,060 | 2,042 | 1,985 | 0.96 | level |
| `redis/lpush` | 2,147 | 2,150 | 4,102 | 1.00 | level |
| `redis/zadd` | 2,043 | 2,003 | 2,185 | 0.98 | level |

## debian: 19 won, 8 level, 5 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `python3/start` | 16,489 | 16,965 | 1.03 | level |
| `python3/start/memory-KB` | 7,424 | 8,192 | 1.10 | won |
| `python3/work` | 219,458 | 226,545 | 1.03 | level |
| `python3/work/memory-KB` | 41,518 | 39,356 | 0.95 | lost |
| `perl/start` | 1,989 | 2,458 | 1.24 | won |
| `perl/start/memory-KB` | 3,712 | 4,864 | 1.31 | won |
| `perl/work` | 313,154 | 345,892 | 1.10 | won |
| `perl/work/memory-KB` | 32,640 | 28,608 | 0.88 | lost |
| `node/start` | 107,351 | 118,262 | 1.10 | won |
| `node/start/memory-KB` | 49,600 | 51,406 | 1.04 | level |
| `node/work` | 351,319 | 387,310 | 1.10 | won |
| `node/work/memory-KB` | 132,958 | 124,756 | 0.94 | lost |
| `git/log` | 10,873 | 10,794 | 0.99 | level |
| `git/log/memory-KB` | 3,968 | 4,672 | 1.18 | won |
| `git/status` | 3,714 | 3,904 | 1.05 | won |
| `git/status/memory-KB` | 4,096 | 4,736 | 1.16 | won |
| `git/start` | 1,498 | 1,620 | 1.08 | won |
| `git/start/memory-KB` | 2,944 | 3,456 | 1.17 | won |
| `bash/start` | 1,458 | 1,677 | 1.15 | won |
| `bash/start/memory-KB` | 2,432 | 3,072 | 1.26 | won |
| `bash/work` | 208,325 | 223,772 | 1.07 | won |
| `bash/work/memory-KB` | 2,432 | 3,200 | 1.32 | won |
| `coreutils/sort` | 15,773 | 15,740 | 1.00 | level |
| `coreutils/sort/memory-KB` | 4,800 | 5,248 | 1.09 | won |
| `grep/pattern` | 1,450 | 1,735 | 1.20 | won |
| `grep/pattern/memory-KB` | 1,536 | 2,048 | 1.33 | won |
| `sed/replace` | 14,353 | 14,571 | 1.02 | level |
| `sed/replace/memory-KB` | 1,664 | 2,048 | 1.23 | won |
| `sqlite3/work` | 173,823 | 164,103 | 0.94 | lost |
| `sqlite3/work/memory-KB` | 17,088 | 12,578 | 0.74 | lost |
| `xz/pack` | 196,222 | 194,293 | 0.99 | level |
| `xz/pack/memory-KB` | 14,848 | 15,488 | 1.04 | level |

## shared: 12 won, 3 level, 1 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `libraries-0` | 282 | 589 | 297 | 1.05 | won |
| `libraries-0/faults` | 21.5 | 54 | 26.5 | 1.23 | won |
| `libraries-1` | 339 | 637 | 368 | 1.08 | won |
| `libraries-1/faults` | 28 | 58 | 30 | 1.07 | won |
| `libraries-5` | 520 | 840 | 589 | 1.13 | won |
| `libraries-5/faults` | 42 | 75.5 | 47 | 1.12 | won |
| `libraries-50` | 3,134 | 4,164 | 3,921 | 1.25 | won |
| `libraries-50/faults` | 197 | 276 | 230 | 1.17 | won |
| `git` | 1,041 | 1,114 |  | 1.07 | won |
| `git/faults` | 118 | 127 |  | 1.08 | won |
| `bash` | 987 | 1,267 |  | 1.28 | won |
| `bash/faults` | 114 | 128 |  | 1.12 | won |
| `python3` | 12,676 | 12,645 |  | 1.00 | level |
| `python3/faults` | 850 | 799 |  | 0.94 | lost |
| `node` | 113,727 | 117,989 |  | 1.04 | level |
| `node/faults` | 4,131 | 4,081 |  | 0.99 | level |

## size: 0 won, 3 level, 5 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `hello/bytes` | 10,784 | 692,648 | 4,528 |  | 0.42 | lost |
| `print/bytes` | 72,160 | 693,800 | 33,896 | 641,608 | 0.47 | lost |
| `lua/bytes` | 421,616 | 1,378,920 | 369,488 |  | 0.88 | lost |
| `sqlite/bytes` | 1,606,472 | 2,526,904 | 1,566,864 |  | 0.98 | level |
| `zstd/bytes` | 1,161,848 | 1,880,264 | 1,108,032 |  | 0.95 | level |
| `busybox/bytes` | 1,334,968 | 2,461,696 | 1,252,272 |  | 0.94 | lost |
| `redis/bytes` | 3,802,288 | 5,058,928 | 3,647,800 |  | 0.96 | level |
| `libc.a/code-and-data` | 956,817 | 1,969,538 | 688,387 |  | 0.72 | lost |

