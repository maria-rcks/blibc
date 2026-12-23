# Every row

What `bench/run.sh` measured and `bench/table.py --page` printed, for the commit below. All values are costs, so less is better: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours. A row is won when `x` is over 1.05, lost when it is under 0.95, and level between them. `strings, avx2` hides AVX-512 from every library, `strings, plain` hides AVX2 as well. LLVM's libc is linked in front of glibc, which gives it what it lacks.

To repeat it on a machine of your own: `build/build.sh && bench/opponents.sh DIR && bench/build.sh DIR && bench/run.sh DIR`, then `bench/table.py` with the file it names.

**All rows against the best opponent in each: 184 won, 253 level, 448 lost, 1 not measured with ours.**

- commit 8005985
- date 2026-12-23T14:23:56Z
- machine AMD EPYC, 16 processors, Linux 6.8.0-117-generic
- rounds 5, inputs 1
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
| strings (723) | 2.4% | 16% | 51% |
| numbers (48) | 1.5% | 6% | 33% |
| threads (8) | 14.6% | 65% | 65% |
| heap (32) | 2.5% | 14% | 26% |
| start (8) | 0.0% | 11% | 11% |
| heapprograms (15) | 3.4% | 31% | 44% |
| programs (43) | 1.0% | 17% | 40% |
| size (8) | 0.0% | 0% | 0% |

## strings: 36 won, 77 level, 128 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.48 | 2 | 6.67 | 2.57 | 0.81 | lost |
| `memmove/1/aligned` | 2.38 | 2 | 32.6 | 2.53 | 0.84 | lost |
| `memset/1/aligned` | 2 | 1.67 | 1.68 | 2.14 | 0.83 | lost |
| `memcmp/1/aligned` | 2.14 | 1.68 | 2 | 2.67 | 0.79 | lost |
| `memchr/1/aligned` | 2.34 | 1.67 | 3 | 2.96 | 0.71 | lost |
| `strlen/1/aligned` | 1.71 | 1.67 | 2.35 | 1.83 | 0.97 | level |
| `strchr/1/aligned` | 2.48 | 2 | 4.45 | 2.41 | 0.81 | lost |
| `strcmp/1/aligned` | 2.69 | 2 | 2.04 | 2.28 | 0.74 | lost |
| `strcpy/1/aligned` | 3.36 | 2.33 | 4.14 | 2.44 | 0.70 | lost |
| `memcpy/8/aligned` | 2.35 | 2.33 | 6.32 | 2.5 | 0.99 | level |
| `memmove/8/aligned` | 6.38 | 6.33 | 74.3 | 6.55 | 0.99 | level |
| `memset/8/aligned` | 2 | 1.67 | 2.06 | 2.11 | 0.83 | lost |
| `memcmp/8/aligned` | 2.04 | 1.7 | 5 | 2.81 | 0.83 | lost |
| `memchr/8/aligned` | 2.33 | 1.67 | 3 | 5.33 | 0.71 | lost |
| `strlen/8/aligned` | 1.67 | 1.67 | 2 | 1.74 | 1.00 | level |
| `strchr/8/aligned` | 2.33 | 2 | 3.98 | 5.36 | 0.86 | lost |
| `strcmp/8/aligned` | 2.33 | 2 | 4.37 | 7.14 | 0.86 | lost |
| `strcpy/8/aligned` | 3 | 2 | 4.33 | 2.78 | 0.67 | lost |
| `memcpy/16/aligned` | 2.09 | 2 | 6.05 | 3 | 0.96 | level |
| `memmove/16/aligned` | 6.52 | 7 | 77.5 | 7 | 1.07 | won |
| `memset/16/aligned` | 2 | 1.67 | 2.28 | 2.67 | 0.83 | lost |
| `memcmp/16/aligned` | 2 | 1.67 | 8.52 | 3.44 | 0.83 | lost |
| `memchr/16/aligned` | 2.33 | 1.88 | 3.43 | 5.23 | 0.80 | lost |
| `strlen/16/aligned` | 1.67 | 1.67 | 2.33 | 2.2 | 1.00 | level |
| `strchr/16/aligned` | 2.33 | 2 | 4.2 | 7.86 | 0.86 | lost |
| `strcmp/16/aligned` | 2.33 | 2 | 7.28 | 12.3 | 0.86 | lost |
| `strcpy/16/aligned` | 3 | 2 | 4.75 | 3.67 | 0.67 | lost |
| `memcpy/31/aligned` | 1.71 | 2 | 12.7 | 3 | 1.17 | won |
| `memmove/31/aligned` | 7 | 7 | 82.5 | 7.04 | 1.00 | level |
| `memset/31/aligned` | 2 | 1.67 | 2.38 | 2.33 | 0.83 | lost |
| `memcmp/31/aligned` | 2 | 1.67 | 13.6 | 4.33 | 0.83 | lost |
| `memchr/31/aligned` | 2.33 | 1.67 | 7.47 | 7.67 | 0.71 | lost |
| `strlen/31/aligned` | 1.67 | 1.67 | 5.33 | 2.33 | 1.00 | level |
| `strchr/31/aligned` | 2.33 | 2 | 7.67 | 13.7 | 0.86 | lost |
| `strcmp/31/aligned` | 2.4 | 2 | 13.7 | 23.3 | 0.83 | lost |
| `strcpy/31/aligned` | 3.1 | 2 | 7.14 | 3.67 | 0.64 | lost |
| `memcpy/64/aligned` | 2.15 | 1.67 | 6 | 2.67 | 0.77 | lost |
| `memmove/64/aligned` | 2.06 | 1.67 | 6.08 | 2.67 | 0.81 | lost |
| `memset/64/aligned` | 2 | 1.67 | 5.78 | 3.33 | 0.83 | lost |
| `memcmp/64/aligned` | 2.09 | 2.05 | 24.3 | 5.67 | 0.98 | level |
| `memchr/64/aligned` | 2.33 | 2.33 | 7.12 | 13 | 1.00 | level |
| `strlen/64/aligned` | 2.33 | 2.33 | 4.95 | 3.33 | 1.00 | level |
| `strchr/64/aligned` | 2.67 | 2.67 | 8.56 | 24.7 | 1.00 | level |
| `strcmp/64/aligned` | 3 | 2.67 | 24 | 45.3 | 0.89 | lost |
| `strcpy/64/aligned` | 3.67 | 2.36 | 7.1 | 7 | 0.64 | lost |
| `memcpy/100/aligned` | 2.67 | 2 | 9.67 | 3.67 | 0.75 | lost |
| `memmove/100/aligned` | 7.49 | 7.36 | 105 | 7 | 0.94 | lost |
| `memset/100/aligned` | 2.33 | 1.67 | 5.67 | 3.33 | 0.71 | lost |
| `memcmp/100/aligned` | 2.67 | 2.67 | 36.3 | 7.42 | 1.00 | level |
| `memchr/100/aligned` | 3.33 | 2.79 | 11.2 | 19 | 0.84 | lost |
| `strlen/100/aligned` | 2.33 | 2.33 | 7.33 | 4.42 | 1.00 | level |
| `strchr/100/aligned` | 2.67 | 3 | 14 | 36.7 | 1.12 | won |
| `strcmp/100/aligned` | 3 | 3.33 | 36.3 | 69 | 1.11 | won |
| `strcpy/100/aligned` | 3.67 | 2.68 | 9.74 | 8.33 | 0.73 | lost |
| `memcpy/256/aligned` | 3.33 | 3 | 12.3 | 6.67 | 0.90 | lost |
| `memmove/256/aligned` | 3.36 | 3 | 157 | 7.33 | 0.89 | lost |
| `memset/256/aligned` | 3 | 3 | 13.7 | 5.33 | 1.00 | level |
| `memcmp/256/aligned` | 5.33 | 3.32 | 93.7 | 13.7 | 0.62 | lost |
| `memchr/256/aligned` | 4 | 4.92 | 24.5 | 50.7 | 1.23 | won |
| `strlen/256/aligned` | 3.33 | 4.68 | 18.5 | 10.7 | 1.40 | won |
| `strchr/256/aligned` | 4.24 | 5.81 | 33.8 | 88.3 | 1.37 | won |
| `strcmp/256/aligned` | 9.75 | 6.16 | 88 | 173 | 0.63 | lost |
| `strcpy/256/aligned` | 5.74 | 5.69 | 20.1 | 22 | 0.99 | level |
| `memcpy/1000/aligned` | 11.8 | 12 | 19.3 | 21.3 | 1.02 | level |
| `memmove/1000/aligned` | 11.7 | 12 | 408 | 22.7 | 1.03 | level |
| `memset/1000/aligned` | 12.3 | 11 | 19.7 | 21.3 | 0.89 | lost |
| `memcmp/1000/aligned` | 13 | 12.3 | 342 | 49 | 0.95 | lost |
| `memchr/1000/aligned` | 8.76 | 12 | 101 | 169 | 1.37 | won |
| `strlen/1000/aligned` | 12.5 | 9.02 | 81.8 | 36.8 | 0.72 | lost |
| `strchr/1000/aligned` | 15.3 | 12.5 | 139 | 343 | 0.82 | lost |
| `strcmp/1000/aligned` | 21.3 | 13 | 352 | 675 | 0.61 | lost |
| `strcpy/1000/aligned` | 17.4 | 13 | 76.8 | 57.3 | 0.75 | lost |
| `memcpy/4096/aligned` | 51.3 | 43.7 | 52.7 | 85.3 | 0.85 | lost |
| `memmove/4096/aligned` | 43.6 | 43.7 | 1,452 | 86.7 | 1.00 | level |
| `memset/4096/aligned` | 46.3 | 43 | 47 | 85.3 | 0.93 | lost |
| `memcmp/4096/aligned` | 47.3 | 45 | 1,374 | 187 | 0.95 | level |
| `memchr/4096/aligned` | 29.1 | 36 | 379 | 694 | 1.24 | won |
| `strlen/4096/aligned` | 32.9 | 28.6 | 307 | 153 | 0.87 | lost |
| `strchr/4096/aligned` | 49 | 37.6 | 572 | 1,375 | 0.77 | lost |
| `strcmp/4096/aligned` | 53.6 | 46.9 | 1,376 | 2,842 | 0.88 | lost |
| `strcpy/4096/aligned` | 68.4 | 54.3 | 326 | 263 | 0.79 | lost |
| `memcpy/65536/aligned` | 1,401 | 1,384 | 1,423 | 1,438 | 0.99 | level |
| `memmove/65536/aligned` | 708 | 686 | 22,596 | 1,367 | 0.97 | level |
| `memset/65536/aligned` | 701 | 687 | 697 | 1,374 | 0.98 | level |
| `memcmp/65536/aligned` | 1,381 | 1,372 | 22,540 | 3,008 | 0.99 | level |
| `memchr/65536/aligned` | 687 | 685 | 5,518 | 12,340 | 1.00 | level |
| `strlen/65536/aligned` | 689 | 704 | 4,896 | 2,298 | 1.02 | level |
| `strchr/65536/aligned` | 739 | 710 | 7,877 | 21,864 | 0.96 | level |
| `strcmp/65536/aligned` | 1,391 | 1,409 | 23,586 | 43,705 | 1.01 | level |
| `strcpy/65536/aligned` | 1,408 | 1,455 | 6,174 | 4,161 | 1.03 | level |
| `memcpy/1048576/aligned` | 27,590 | 27,211 | 28,046 | 27,082 | 0.98 | level |
| `memmove/1048576/aligned` | 13,990 | 13,337 | 367,580 | 22,018 | 0.95 | level |
| `memset/1048576/aligned` | 14,416 | 13,455 | 14,582 | 21,991 | 0.93 | lost |
| `memcmp/1048576/aligned` | 28,505 | 25,555 | 378,090 | 49,893 | 0.90 | lost |
| `memchr/1048576/aligned` | 14,309 | 13,337 | 89,437 | 177,164 | 0.93 | lost |
| `strlen/1048576/aligned` | 15,190 | 14,524 | 76,202 | 36,890 | 0.96 | level |
| `strchr/1048576/aligned` | 14,980 | 14,432 | 114,838 | 349,886 | 0.96 | level |
| `strcmp/1048576/aligned` | 30,048 | 26,362 | 362,028 | 699,441 | 0.88 | lost |
| `strcpy/1048576/aligned` | 30,310 | 29,209 | 99,655 | 73,842 | 0.96 | level |
| `memcpy/16777216/aligned` | 1,656,053 | 1,389,962 | 1,569,952 | 1,303,392 | 0.79 | lost |
| `memmove/16777216/aligned` | 637,097 | 594,601 | 6,038,406 | 623,611 | 0.93 | lost |
| `memset/16777216/aligned` | 473,872 | 590,627 | 562,935 | 500,551 | 1.06 | won |
| `memcmp/16777216/aligned` | 1,535,943 | 1,133,873 | 5,962,911 | 1,178,492 | 0.74 | lost |
| `memchr/16777216/aligned` | 601,329 | 444,270 | 1,442,997 | 3,184,846 | 0.74 | lost |
| `strlen/16777216/aligned` | 478,802 | 434,371 | 1,283,492 | 645,711 | 0.91 | lost |
| `strchr/16777216/aligned` | 480,733 | 429,110 | 2,275,317 | 5,726,021 | 0.89 | lost |
| `strcmp/16777216/aligned` | 1,307,472 | 1,078,622 | 6,048,361 | 11,834,542 | 0.82 | lost |
| `strcpy/16777216/aligned` | 1,322,293 | 1,168,952 | 1,750,423 | 2,219,044 | 0.88 | lost |
| `memcpy/67108864/aligned` | 5,938,576 | 5,708,656 | 5,856,801 | 6,039,082 | 0.96 | level |
| `memmove/67108864/aligned` | 3,842,521 | 3,539,093 | 23,682,195 | 3,637,825 | 0.92 | lost |
| `memset/67108864/aligned` | 3,389,400 | 3,015,327 | 3,423,930 | 2,977,996 | 0.88 | lost |
| `memcmp/67108864/aligned` | 6,529,572 | 5,796,222 | 24,062,225 | 5,610,890 | 0.86 | lost |
| `memchr/67108864/aligned` | 3,049,241 | 2,641,140 | 6,074,531 | 12,894,004 | 0.87 | lost |
| `strlen/67108864/aligned` | 2,841,845 | 2,608,528 | 5,027,106 | 3,026,779 | 0.92 | lost |
| `strchr/67108864/aligned` | 2,859,235 | 2,687,251 | 8,795,425 | 23,603,328 | 0.94 | lost |
| `strcmp/67108864/aligned` | 6,073,885 | 5,834,640 | 24,325,506 | 47,055,859 | 0.96 | level |
| `strcpy/67108864/aligned` | 6,389,012 | 6,932,743 | 7,125,844 | 9,982,511 | 1.09 | won |
| `memcpy/1/unaligned` | 2.44 | 2 | 6.67 | 2.57 | 0.82 | lost |
| `memmove/1/unaligned` | 2.37 | 2 | 32.5 | 2.35 | 0.84 | lost |
| `memset/1/unaligned` | 2 | 1.68 | 1.68 | 2 | 0.84 | lost |
| `memcmp/1/unaligned` | 2.12 | 1.75 | 2 | 2.66 | 0.83 | lost |
| `memchr/1/unaligned` | 2.33 | 1.81 | 2.02 | 2.33 | 0.78 | lost |
| `strlen/1/unaligned` | 1.68 | 1.67 | 2.02 | 1.68 | 0.99 | level |
| `strchr/1/unaligned` | 2.33 | 2 | 4.22 | 2.15 | 0.86 | lost |
| `strcmp/1/unaligned` | 2.46 | 2 | 2 | 2 | 0.81 | lost |
| `strcpy/1/unaligned` | 3.02 | 2.37 | 3.67 | 2.33 | 0.77 | lost |
| `memcpy/8/unaligned` | 2.18 | 2.33 | 13.7 | 2.4 | 1.07 | won |
| `memmove/8/unaligned` | 6.39 | 6.33 | 74.3 | 6.38 | 0.99 | level |
| `memset/8/unaligned` | 2 | 1.67 | 2 | 2 | 0.83 | lost |
| `memcmp/8/unaligned` | 2.35 | 1.74 | 4.67 | 2.71 | 0.74 | lost |
| `memchr/8/unaligned` | 2.35 | 1.67 | 6.26 | 5 | 0.71 | lost |
| `strlen/8/unaligned` | 1.84 | 1.67 | 4.67 | 2 | 0.91 | lost |
| `strchr/8/unaligned` | 2.33 | 2 | 6.85 | 4.67 | 0.86 | lost |
| `strcmp/8/unaligned` | 2.33 | 2.02 | 4.6 | 7.08 | 0.86 | lost |
| `strcpy/8/unaligned` | 3.3 | 2 | 6 | 2.69 | 0.61 | lost |
| `memcpy/16/unaligned` | 2.48 | 2.02 | 13.7 | 3.14 | 0.81 | lost |
| `memmove/16/unaligned` | 6.64 | 7.07 | 77 | 7.06 | 1.06 | won |
| `memset/16/unaligned` | 2.05 | 1.7 | 2.11 | 2.69 | 0.83 | lost |
| `memcmp/16/unaligned` | 2.15 | 1.75 | 8.33 | 3.36 | 0.81 | lost |
| `memchr/16/unaligned` | 2.33 | 1.68 | 6.55 | 6.05 | 0.72 | lost |
| `strlen/16/unaligned` | 1.73 | 1.67 | 5 | 2 | 0.96 | level |
| `strchr/16/unaligned` | 2.35 | 2.17 | 7.25 | 7.33 | 0.92 | lost |
| `strcmp/16/unaligned` | 2.74 | 2.02 | 7.33 | 12.4 | 0.74 | lost |
| `strcpy/16/unaligned` | 3.05 | 2 | 8.74 | 3.67 | 0.66 | lost |
| `memcpy/31/unaligned` | 1.71 | 2 | 12.7 | 3.02 | 1.17 | won |
| `memmove/31/unaligned` | 7.02 | 7.04 | 82 | 7.06 | 1.00 | level |
| `memset/31/unaligned` | 2.07 | 1.75 | 4 | 2.6 | 0.85 | lost |
| `memcmp/31/unaligned` | 2.19 | 1.85 | 13.3 | 4.33 | 0.84 | lost |
| `memchr/31/unaligned` | 2.33 | 1.78 | 7.9 | 8.33 | 0.76 | lost |
| `strlen/31/unaligned` | 1.67 | 1.67 | 6.17 | 2.67 | 1.00 | level |
| `strchr/31/unaligned` | 2.37 | 2.02 | 8.65 | 13.3 | 0.85 | lost |
| `strcmp/31/unaligned` | 2.5 | 2.25 | 13.3 | 23 | 0.90 | lost |
| `strcpy/31/unaligned` | 3 | 2.64 | 14.7 | 4.33 | 0.88 | lost |
| `memcpy/64/unaligned` | 2.37 | 2.37 | 13.7 | 2.67 | 1.00 | level |
| `memmove/64/unaligned` | 2.25 | 2.5 | 13.7 | 2.67 | 1.11 | won |
| `memset/64/unaligned` | 2.02 | 2.37 | 5.67 | 3.33 | 1.18 | won |
| `memcmp/64/unaligned` | 2.03 | 2.05 | 24.3 | 5.67 | 1.01 | level |
| `memchr/64/unaligned` | 2.61 | 2.52 | 9.59 | 14.3 | 0.96 | level |
| `strlen/64/unaligned` | 2.33 | 2.39 | 7.67 | 3.33 | 1.03 | level |
| `strchr/64/unaligned` | 2.67 | 2.67 | 11 | 24.7 | 1.00 | level |
| `strcmp/64/unaligned` | 3.31 | 2.71 | 24 | 46.9 | 0.82 | lost |
| `strcpy/64/unaligned` | 3.67 | 4.38 | 25.7 | 7 | 1.19 | won |
| `memcpy/100/unaligned` | 2.67 | 2.39 | 9.67 | 4.42 | 0.90 | lost |
| `memmove/100/unaligned` | 7.49 | 7.49 | 105 | 7.06 | 0.94 | lost |
| `memset/100/unaligned` | 2.33 | 2.37 | 5.67 | 3.36 | 1.02 | level |
| `memcmp/100/unaligned` | 2.67 | 2.69 | 36.3 | 7.71 | 1.01 | level |
| `memchr/100/unaligned` | 3.33 | 2.81 | 11.4 | 21.3 | 0.84 | lost |
| `strlen/100/unaligned` | 2.33 | 2.33 | 8.33 | 4.76 | 1.00 | level |
| `strchr/100/unaligned` | 2.8 | 3 | 14.4 | 37.3 | 1.07 | won |
| `strcmp/100/unaligned` | 3.1 | 3.52 | 36.3 | 69 | 1.14 | won |
| `strcpy/100/unaligned` | 4 | 2.72 | 38.3 | 8.85 | 0.68 | lost |
| `memcpy/256/unaligned` | 4.3 | 4.21 | 13.8 | 7.55 | 0.98 | level |
| `memmove/256/unaligned` | 9.5 | 9.75 | 162 | 9.81 | 1.03 | level |
| `memset/256/unaligned` | 3.42 | 3.33 | 17.1 | 6.05 | 0.97 | level |
| `memcmp/256/unaligned` | 5.34 | 4.47 | 95.3 | 14 | 0.84 | lost |
| `memchr/256/unaligned` | 5.76 | 5.46 | 27.3 | 54.2 | 0.95 | lost |
| `strlen/256/unaligned` | 3.37 | 4.8 | 20.4 | 10.6 | 1.43 | won |
| `strchr/256/unaligned` | 4.41 | 5.82 | 34.6 | 89.1 | 1.32 | won |
| `strcmp/256/unaligned` | 10.3 | 6.78 | 94.1 | 186 | 0.66 | lost |
| `strcpy/256/unaligned` | 6.12 | 5.9 | 94 | 21.4 | 0.97 | level |
| `memcpy/1000/unaligned` | 12.2 | 13.7 | 28.3 | 21.3 | 1.12 | won |
| `memmove/1000/unaligned` | 12 | 18.1 | 422 | 21.3 | 1.50 | won |
| `memset/1000/unaligned` | 13 | 11.6 | 22.4 | 21.6 | 0.89 | lost |
| `memcmp/1000/unaligned` | 15.6 | 15.5 | 353 | 45.9 | 0.99 | level |
| `memchr/1000/unaligned` | 8.71 | 12 | 90.5 | 178 | 1.38 | won |
| `strlen/1000/unaligned` | 10.4 | 9.06 | 77.6 | 37.3 | 0.87 | lost |
| `strchr/1000/unaligned` | 15.2 | 12.3 | 140 | 349 | 0.81 | lost |
| `strcmp/1000/unaligned` | 26.5 | 15.3 | 355 | 675 | 0.58 | lost |
| `strcpy/1000/unaligned` | 19.9 | 13.4 | 356 | 55.9 | 0.67 | lost |
| `memcpy/4096/unaligned` | 53.3 | 61.6 | 60.7 | 87 | 1.14 | won |
| `memmove/4096/unaligned` | 44 | 49.3 | 1,502 | 86.7 | 1.12 | won |
| `memset/4096/unaligned` | 59.3 | 57.3 | 51 | 86.6 | 0.86 | lost |
| `memcmp/4096/unaligned` | 61.9 | 59.4 | 1,434 | 188 | 0.96 | level |
| `memchr/4096/unaligned` | 30.5 | 35.7 | 381 | 694 | 1.17 | won |
| `strlen/4096/unaligned` | 31.1 | 28 | 324 | 153 | 0.90 | lost |
| `strchr/4096/unaligned` | 49.2 | 37.5 | 589 | 1,375 | 0.76 | lost |
| `strcmp/4096/unaligned` | 93.6 | 60.9 | 1,411 | 2,739 | 0.65 | lost |
| `strcpy/4096/unaligned` | 73.2 | 66.7 | 1,413 | 255 | 0.91 | lost |
| `memcpy/65536/unaligned` | 1,531 | 1,445 | 1,578 | 1,585 | 0.94 | lost |
| `memmove/65536/unaligned` | 704 | 701 | 23,178 | 1,367 | 0.99 | level |
| `memset/65536/unaligned` | 716 | 724 | 701 | 1,371 | 0.98 | level |
| `memcmp/65536/unaligned` | 1,401 | 1,417 | 22,550 | 3,173 | 1.01 | level |
| `memchr/65536/unaligned` | 691 | 692 | 5,530 | 12,331 | 1.00 | level |
| `strlen/65536/unaligned` | 695 | 715 | 4,837 | 2,301 | 1.03 | level |
| `strchr/65536/unaligned` | 747 | 728 | 7,909 | 21,866 | 0.97 | level |
| `strcmp/65536/unaligned` | 1,986 | 1,500 | 22,694 | 44,070 | 0.76 | lost |
| `strcpy/65536/unaligned` | 1,571 | 1,568 | 25,971 | 4,363 | 1.00 | level |
| `memcpy/1048576/unaligned` | 29,372 | 28,776 | 30,295 | 30,318 | 0.98 | level |
| `memmove/1048576/unaligned` | 13,700 | 13,817 | 377,479 | 22,216 | 1.01 | level |
| `memset/1048576/unaligned` | 14,013 | 13,896 | 14,485 | 22,870 | 0.99 | level |
| `memcmp/1048576/unaligned` | 27,887 | 28,773 | 371,828 | 56,206 | 1.03 | level |
| `memchr/1048576/unaligned` | 13,624 | 13,553 | 89,894 | 178,105 | 0.99 | level |
| `strlen/1048576/unaligned` | 13,717 | 14,762 | 76,632 | 36,954 | 1.08 | won |
| `strchr/1048576/unaligned` | 14,060 | 14,815 | 116,760 | 350,096 | 1.05 | won |
| `strcmp/1048576/unaligned` | 37,123 | 29,008 | 365,909 | 703,341 | 0.78 | lost |
| `strcpy/1048576/unaligned` | 30,544 | 31,754 | 414,381 | 76,295 | 1.04 | level |
| `memcpy/16777216/unaligned` | 1,671,855 | 1,362,183 | 1,715,916 | 1,257,472 | 0.75 | lost |
| `memmove/16777216/unaligned` | 560,275 | 606,321 | 5,915,071 | 661,161 | 1.08 | won |
| `memset/16777216/unaligned` | 522,825 | 733,882 | 560,226 | 603,225 | 1.07 | won |
| `memcmp/16777216/unaligned` | 1,374,883 | 1,103,792 | 5,861,521 | 1,300,242 | 0.80 | lost |
| `memchr/16777216/unaligned` | 562,795 | 476,152 | 1,461,313 | 3,310,696 | 0.85 | lost |
| `strlen/16777216/unaligned` | 499,981 | 441,672 | 1,302,742 | 679,371 | 0.88 | lost |
| `strchr/16777216/unaligned` | 461,851 | 441,741 | 2,280,634 | 5,772,245 | 0.96 | level |
| `strcmp/16777216/unaligned` | 1,119,092 | 1,141,302 | 5,911,991 | 11,763,912 | 1.02 | level |
| `strcpy/16777216/unaligned` | 1,160,302 | 1,406,401 | 6,785,413 | 2,038,263 | 1.21 | won |
| `memcpy/67108864/unaligned` | 5,543,590 | 6,469,372 | 5,428,380 | 5,807,691 | 0.98 | level |
| `memmove/67108864/unaligned` | 3,572,545 | 3,603,655 | 24,351,075 | 3,509,021 | 0.98 | level |
| `memset/67108864/unaligned` | 3,196,814 | 3,097,923 | 3,303,517 | 3,461,460 | 0.97 | level |
| `memcmp/67108864/unaligned` | 6,107,851 | 5,650,274 | 24,553,836 | 5,370,550 | 0.88 | lost |
| `memchr/67108864/unaligned` | 3,041,610 | 2,774,864 | 5,879,511 | 13,097,205 | 0.91 | lost |
| `strlen/67108864/unaligned` | 3,059,780 | 3,217,144 | 5,184,530 | 3,057,250 | 1.00 | level |
| `strchr/67108864/unaligned` | 2,758,683 | 2,969,828 | 9,142,647 | 24,339,096 | 1.08 | won |
| `strcmp/67108864/unaligned` | 5,685,820 | 5,823,340 | 24,071,965 | 48,782,051 | 1.02 | level |
| `strcpy/67108864/unaligned` | 5,982,851 | 6,693,195 | 28,711,694 | 9,879,616 | 1.12 | won |
| `memcpy/mixed` | 3.66 | 3.5 | 22.9 | 3.87 | 0.96 | level |
| `memset/mixed` | 2.54 | 2.22 | 4.31 | 4.11 | 0.87 | lost |
| `strlen/mixed` | 1.67 | 1.68 | 5.87 | 2.47 | 1.01 | level |
| `strcmp/mixed` | 2.69 | 2.5 | 7.64 | 9.3 | 0.93 | lost |
| `strstr/70/found` | 14.1 | 10.4 | 9.98 | 29.3 | 0.71 | lost |
| `strstr/64K/missing` | 4,245 | 9,969 | 21,645 | 54,297 | 2.35 | won |
| `strstr/20K/hostile` | 25,304 | 101,218 | 33,598 | 763,640 | 1.33 | won |

## strings, avx2: 40 won, 85 level, 116 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.37 | 2 | 0.84 | lost |
| `memmove/1/aligned` | 2.55 | 2 | 0.78 | lost |
| `memset/1/aligned` | 2.23 | 1.67 | 0.75 | lost |
| `memcmp/1/aligned` | 2.05 | 2 | 0.97 | level |
| `memchr/1/aligned` | 2.53 | 2 | 0.79 | lost |
| `strlen/1/aligned` | 1.72 | 1.67 | 0.97 | level |
| `strchr/1/aligned` | 2.41 | 2 | 0.83 | lost |
| `strcmp/1/aligned` | 2.54 | 2.33 | 0.92 | lost |
| `strcpy/1/aligned` | 3.13 | 2.33 | 0.75 | lost |
| `memcpy/8/aligned` | 2.14 | 2 | 0.93 | lost |
| `memmove/8/aligned` | 6.54 | 6.33 | 0.97 | level |
| `memset/8/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/8/aligned` | 2.05 | 1.82 | 0.89 | lost |
| `memchr/8/aligned` | 2.4 | 2.2 | 0.92 | lost |
| `strlen/8/aligned` | 1.67 | 1.71 | 1.02 | level |
| `strchr/8/aligned` | 2.33 | 2.26 | 0.97 | level |
| `strcmp/8/aligned` | 2.41 | 2.55 | 1.06 | won |
| `strcpy/8/aligned` | 3 | 2 | 0.67 | lost |
| `memcpy/16/aligned` | 2.05 | 2 | 0.97 | level |
| `memmove/16/aligned` | 6.52 | 7 | 1.07 | won |
| `memset/16/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/16/aligned` | 2 | 1.67 | 0.83 | lost |
| `memchr/16/aligned` | 2.33 | 2 | 0.86 | lost |
| `strlen/16/aligned` | 1.67 | 1.67 | 1.00 | level |
| `strchr/16/aligned` | 2.33 | 2 | 0.86 | lost |
| `strcmp/16/aligned` | 2.67 | 2.33 | 0.88 | lost |
| `strcpy/16/aligned` | 3 | 2 | 0.67 | lost |
| `memcpy/31/aligned` | 1.71 | 2.02 | 1.18 | won |
| `memmove/31/aligned` | 7 | 7 | 1.00 | level |
| `memset/31/aligned` | 2 | 2 | 1.00 | level |
| `memcmp/31/aligned` | 2.25 | 1.75 | 0.78 | lost |
| `memchr/31/aligned` | 2.33 | 2 | 0.86 | lost |
| `strlen/31/aligned` | 1.67 | 1.67 | 1.00 | level |
| `strchr/31/aligned` | 2.33 | 2.08 | 0.89 | lost |
| `strcmp/31/aligned` | 2.67 | 2.41 | 0.90 | lost |
| `strcpy/31/aligned` | 3 | 2 | 0.67 | lost |
| `memcpy/64/aligned` | 2.09 | 1.67 | 0.80 | lost |
| `memmove/64/aligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/aligned` | 2 | 1.67 | 0.83 | lost |
| `memcmp/64/aligned` | 2.06 | 2.05 | 1.00 | level |
| `memchr/64/aligned` | 2.33 | 2.33 | 1.00 | level |
| `strlen/64/aligned` | 2.33 | 2 | 0.86 | lost |
| `strchr/64/aligned` | 2.67 | 3 | 1.12 | won |
| `strcmp/64/aligned` | 3.05 | 3.33 | 1.09 | won |
| `strcpy/64/aligned` | 3.67 | 2.34 | 0.64 | lost |
| `memcpy/100/aligned` | 2.67 | 2.33 | 0.87 | lost |
| `memmove/100/aligned` | 7.49 | 6.74 | 0.90 | lost |
| `memset/100/aligned` | 2.33 | 2 | 0.86 | lost |
| `memcmp/100/aligned` | 2.67 | 2.33 | 0.88 | lost |
| `memchr/100/aligned` | 3.33 | 3 | 0.90 | lost |
| `strlen/100/aligned` | 2.33 | 2.57 | 1.10 | won |
| `strchr/100/aligned` | 2.67 | 3 | 1.12 | won |
| `strcmp/100/aligned` | 3 | 3 | 1.00 | level |
| `strcpy/100/aligned` | 3.67 | 2.63 | 0.72 | lost |
| `memcpy/256/aligned` | 3.33 | 3 | 0.90 | lost |
| `memmove/256/aligned` | 3.33 | 3 | 0.90 | lost |
| `memset/256/aligned` | 3 | 3 | 1.00 | level |
| `memcmp/256/aligned` | 5.33 | 3.34 | 0.63 | lost |
| `memchr/256/aligned` | 4 | 4.67 | 1.17 | won |
| `strlen/256/aligned` | 3.39 | 5.39 | 1.59 | won |
| `strchr/256/aligned` | 4.35 | 5.67 | 1.30 | won |
| `strcmp/256/aligned` | 9.84 | 6.35 | 0.65 | lost |
| `strcpy/256/aligned` | 5.69 | 5.23 | 0.92 | lost |
| `memcpy/1000/aligned` | 12.1 | 11.7 | 0.97 | level |
| `memmove/1000/aligned` | 11.7 | 11.7 | 1.00 | level |
| `memset/1000/aligned` | 12.1 | 11 | 0.91 | lost |
| `memcmp/1000/aligned` | 12.2 | 12.4 | 1.01 | level |
| `memchr/1000/aligned` | 8.71 | 10.1 | 1.16 | won |
| `strlen/1000/aligned` | 10.6 | 10.1 | 0.96 | level |
| `strchr/1000/aligned` | 15.4 | 11.3 | 0.74 | lost |
| `strcmp/1000/aligned` | 21.6 | 13.5 | 0.62 | lost |
| `strcpy/1000/aligned` | 17.4 | 13.3 | 0.76 | lost |
| `memcpy/4096/aligned` | 51.1 | 44.4 | 0.87 | lost |
| `memmove/4096/aligned` | 43.3 | 43.3 | 1.00 | level |
| `memset/4096/aligned` | 46.3 | 43 | 0.93 | lost |
| `memcmp/4096/aligned` | 47.5 | 45.7 | 0.96 | level |
| `memchr/4096/aligned` | 29.1 | 27.4 | 0.94 | lost |
| `strlen/4096/aligned` | 31.3 | 26.1 | 0.83 | lost |
| `strchr/4096/aligned` | 48.6 | 37.3 | 0.77 | lost |
| `strcmp/4096/aligned` | 52.5 | 47.6 | 0.91 | lost |
| `strcpy/4096/aligned` | 68 | 54.3 | 0.80 | lost |
| `memcpy/65536/aligned` | 1,400 | 1,388 | 0.99 | level |
| `memmove/65536/aligned` | 702 | 692 | 0.98 | level |
| `memset/65536/aligned` | 701 | 713 | 1.02 | level |
| `memcmp/65536/aligned` | 1,381 | 1,384 | 1.00 | level |
| `memchr/65536/aligned` | 692 | 691 | 1.00 | level |
| `strlen/65536/aligned` | 695 | 709 | 1.02 | level |
| `strchr/65536/aligned` | 705 | 764 | 1.08 | won |
| `strcmp/65536/aligned` | 1,388 | 1,409 | 1.01 | level |
| `strcpy/65536/aligned` | 1,402 | 1,459 | 1.04 | level |
| `memcpy/1048576/aligned` | 27,284 | 27,710 | 1.02 | level |
| `memmove/1048576/aligned` | 14,324 | 14,297 | 1.00 | level |
| `memset/1048576/aligned` | 16,353 | 14,403 | 0.88 | lost |
| `memcmp/1048576/aligned` | 29,299 | 29,094 | 0.99 | level |
| `memchr/1048576/aligned` | 15,053 | 14,631 | 0.97 | level |
| `strlen/1048576/aligned` | 15,096 | 14,415 | 0.95 | level |
| `strchr/1048576/aligned` | 16,734 | 16,105 | 0.96 | level |
| `strcmp/1048576/aligned` | 30,013 | 29,124 | 0.97 | level |
| `strcpy/1048576/aligned` | 29,602 | 29,770 | 1.01 | level |
| `memcpy/16777216/aligned` | 1,380,239 | 1,413,973 | 1.02 | level |
| `memmove/16777216/aligned` | 515,194 | 575,135 | 1.12 | won |
| `memset/16777216/aligned` | 458,693 | 746,581 | 1.63 | won |
| `memcmp/16777216/aligned` | 1,312,729 | 1,228,183 | 0.94 | lost |
| `memchr/16777216/aligned` | 500,563 | 464,882 | 0.93 | lost |
| `strlen/16777216/aligned` | 444,313 | 468,722 | 1.05 | won |
| `strchr/16777216/aligned` | 412,343 | 471,183 | 1.14 | won |
| `strcmp/16777216/aligned` | 1,227,609 | 1,317,523 | 1.07 | won |
| `strcpy/16777216/aligned` | 1,193,439 | 1,256,851 | 1.05 | won |
| `memcpy/67108864/aligned` | 5,508,980 | 5,892,820 | 1.07 | won |
| `memmove/67108864/aligned` | 3,895,270 | 3,626,874 | 0.93 | lost |
| `memset/67108864/aligned` | 3,184,873 | 3,118,971 | 0.98 | level |
| `memcmp/67108864/aligned` | 6,551,137 | 5,985,111 | 0.91 | lost |
| `memchr/67108864/aligned` | 3,081,580 | 3,352,846 | 1.09 | won |
| `strlen/67108864/aligned` | 2,847,514 | 3,351,427 | 1.18 | won |
| `strchr/67108864/aligned` | 2,969,601 | 2,944,157 | 0.99 | level |
| `strcmp/67108864/aligned` | 5,596,300 | 5,830,431 | 1.04 | level |
| `strcpy/67108864/aligned` | 6,021,493 | 6,426,787 | 1.07 | won |
| `memcpy/1/unaligned` | 2.6 | 2 | 0.77 | lost |
| `memmove/1/unaligned` | 2.34 | 2 | 0.85 | lost |
| `memset/1/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memcmp/1/unaligned` | 2.14 | 2 | 0.94 | lost |
| `memchr/1/unaligned` | 2.35 | 2.1 | 0.89 | lost |
| `strlen/1/unaligned` | 1.68 | 1.67 | 0.99 | level |
| `strchr/1/unaligned` | 2.35 | 2.17 | 0.92 | lost |
| `strcmp/1/unaligned` | 2.35 | 2.67 | 1.13 | won |
| `strcpy/1/unaligned` | 3.08 | 2.33 | 0.76 | lost |
| `memcpy/8/unaligned` | 2.05 | 2 | 0.98 | level |
| `memmove/8/unaligned` | 6.35 | 6.33 | 1.00 | level |
| `memset/8/unaligned` | 2.02 | 2.02 | 1.00 | level |
| `memcmp/8/unaligned` | 2.08 | 1.73 | 0.83 | lost |
| `memchr/8/unaligned` | 2.33 | 2.35 | 1.01 | level |
| `strlen/8/unaligned` | 1.67 | 1.73 | 1.04 | level |
| `strchr/8/unaligned` | 2.34 | 2.32 | 0.99 | level |
| `strcmp/8/unaligned` | 2.46 | 2.56 | 1.04 | level |
| `strcpy/8/unaligned` | 3.02 | 2 | 0.66 | lost |
| `memcpy/16/unaligned` | 2.06 | 2 | 0.97 | level |
| `memmove/16/unaligned` | 6.52 | 7 | 1.07 | won |
| `memset/16/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/16/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memchr/16/unaligned` | 2.33 | 2.33 | 1.00 | level |
| `strlen/16/unaligned` | 1.67 | 1.67 | 1.00 | level |
| `strchr/16/unaligned` | 2.33 | 2.15 | 0.92 | lost |
| `strcmp/16/unaligned` | 2.37 | 2.39 | 1.01 | level |
| `strcpy/16/unaligned` | 3 | 2 | 0.67 | lost |
| `memcpy/31/unaligned` | 1.76 | 2 | 1.13 | won |
| `memmove/31/unaligned` | 7 | 7 | 1.00 | level |
| `memset/31/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/31/unaligned` | 2.06 | 1.74 | 0.84 | lost |
| `memchr/31/unaligned` | 2.33 | 2 | 0.86 | lost |
| `strlen/31/unaligned` | 1.67 | 1.67 | 1.00 | level |
| `strchr/31/unaligned` | 2.35 | 2 | 0.85 | lost |
| `strcmp/31/unaligned` | 2.42 | 2.6 | 1.08 | won |
| `strcpy/31/unaligned` | 3 | 2.03 | 0.68 | lost |
| `memcpy/64/unaligned` | 2.09 | 1.67 | 0.80 | lost |
| `memmove/64/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/unaligned` | 2.05 | 1.67 | 0.81 | lost |
| `memcmp/64/unaligned` | 2.12 | 2.21 | 1.04 | level |
| `memchr/64/unaligned` | 2.37 | 2.67 | 1.12 | won |
| `strlen/64/unaligned` | 2.35 | 2.03 | 0.86 | lost |
| `strchr/64/unaligned` | 2.69 | 3.05 | 1.13 | won |
| `strcmp/64/unaligned` | 3.5 | 3.33 | 0.95 | level |
| `strcpy/64/unaligned` | 3.7 | 2.44 | 0.66 | lost |
| `memcpy/100/unaligned` | 2.73 | 2.46 | 0.90 | lost |
| `memmove/100/unaligned` | 7.67 | 7.06 | 0.92 | lost |
| `memset/100/unaligned` | 2.37 | 2.33 | 0.98 | level |
| `memcmp/100/unaligned` | 2.8 | 2.63 | 0.94 | lost |
| `memchr/100/unaligned` | 3.39 | 3.03 | 0.89 | lost |
| `strlen/100/unaligned` | 2.35 | 2.43 | 1.03 | level |
| `strchr/100/unaligned` | 2.69 | 3.02 | 1.12 | won |
| `strcmp/100/unaligned` | 3.16 | 3 | 0.95 | lost |
| `strcpy/100/unaligned` | 4.09 | 2.58 | 0.63 | lost |
| `memcpy/256/unaligned` | 4.38 | 4.75 | 1.08 | won |
| `memmove/256/unaligned` | 9.24 | 4.71 | 0.51 | lost |
| `memset/256/unaligned` | 3.54 | 3.33 | 0.94 | lost |
| `memcmp/256/unaligned` | 5.56 | 4.65 | 0.84 | lost |
| `memchr/256/unaligned` | 6.05 | 5.25 | 0.87 | lost |
| `strlen/256/unaligned` | 3.53 | 5.5 | 1.56 | won |
| `strchr/256/unaligned` | 4.51 | 5.67 | 1.26 | won |
| `strcmp/256/unaligned` | 12 | 6.48 | 0.54 | lost |
| `strcpy/256/unaligned` | 6.21 | 5.68 | 0.92 | lost |
| `memcpy/1000/unaligned` | 12.4 | 13.1 | 1.06 | won |
| `memmove/1000/unaligned` | 12.4 | 12 | 0.97 | level |
| `memset/1000/unaligned` | 13.2 | 11 | 0.83 | lost |
| `memcmp/1000/unaligned` | 16.2 | 15.4 | 0.95 | level |
| `memchr/1000/unaligned` | 8.94 | 10 | 1.12 | won |
| `strlen/1000/unaligned` | 10.7 | 10.1 | 0.94 | lost |
| `strchr/1000/unaligned` | 15.6 | 11.5 | 0.74 | lost |
| `strcmp/1000/unaligned` | 26.6 | 15.6 | 0.59 | lost |
| `strcpy/1000/unaligned` | 19.5 | 13.7 | 0.70 | lost |
| `memcpy/4096/unaligned` | 54.1 | 62.3 | 1.15 | won |
| `memmove/4096/unaligned` | 46.7 | 44.5 | 0.95 | level |
| `memset/4096/unaligned` | 60.6 | 55.7 | 0.92 | lost |
| `memcmp/4096/unaligned` | 66.5 | 61.8 | 0.93 | lost |
| `memchr/4096/unaligned` | 33.3 | 26.7 | 0.80 | lost |
| `strlen/4096/unaligned` | 32.2 | 26.2 | 0.81 | lost |
| `strchr/4096/unaligned` | 49.8 | 38.3 | 0.77 | lost |
| `strcmp/4096/unaligned` | 98.2 | 62.7 | 0.64 | lost |
| `strcpy/4096/unaligned` | 79.1 | 66.9 | 0.85 | lost |
| `memcpy/65536/unaligned` | 1,578 | 1,397 | 0.89 | lost |
| `memmove/65536/unaligned` | 734 | 715 | 0.97 | level |
| `memset/65536/unaligned` | 742 | 735 | 0.99 | level |
| `memcmp/65536/unaligned` | 1,473 | 1,443 | 0.98 | level |
| `memchr/65536/unaligned` | 713 | 697 | 0.98 | level |
| `strlen/65536/unaligned` | 719 | 726 | 1.01 | level |
| `strchr/65536/unaligned` | 757 | 735 | 0.97 | level |
| `strcmp/65536/unaligned` | 1,951 | 1,488 | 0.76 | lost |
| `strcpy/65536/unaligned` | 1,657 | 1,562 | 0.94 | lost |
| `memcpy/1048576/unaligned` | 30,548 | 28,463 | 0.93 | lost |
| `memmove/1048576/unaligned` | 14,915 | 14,906 | 1.00 | level |
| `memset/1048576/unaligned` | 15,306 | 14,739 | 0.96 | level |
| `memcmp/1048576/unaligned` | 27,725 | 28,346 | 1.02 | level |
| `memchr/1048576/unaligned` | 14,721 | 14,611 | 0.99 | level |
| `strlen/1048576/unaligned` | 14,880 | 14,463 | 0.97 | level |
| `strchr/1048576/unaligned` | 15,527 | 16,169 | 1.04 | level |
| `strcmp/1048576/unaligned` | 38,449 | 28,956 | 0.75 | lost |
| `strcpy/1048576/unaligned` | 31,795 | 31,625 | 0.99 | level |
| `memcpy/16777216/unaligned` | 1,542,795 | 1,264,462 | 0.82 | lost |
| `memmove/16777216/unaligned` | 605,872 | 610,111 | 1.01 | level |
| `memset/16777216/unaligned` | 499,617 | 737,771 | 1.48 | won |
| `memcmp/16777216/unaligned` | 1,249,854 | 1,133,013 | 0.91 | lost |
| `memchr/16777216/unaligned` | 477,527 | 475,341 | 1.00 | level |
| `strlen/16777216/unaligned` | 463,076 | 431,360 | 0.93 | lost |
| `strchr/16777216/unaligned` | 501,868 | 438,572 | 0.87 | lost |
| `strcmp/16777216/unaligned` | 1,111,569 | 1,067,852 | 0.96 | level |
| `strcpy/16777216/unaligned` | 1,285,615 | 1,217,622 | 0.95 | lost |
| `memcpy/67108864/unaligned` | 6,063,983 | 5,785,151 | 0.95 | level |
| `memmove/67108864/unaligned` | 3,804,868 | 3,660,875 | 0.96 | level |
| `memset/67108864/unaligned` | 3,473,450 | 2,421,924 | 0.70 | lost |
| `memcmp/67108864/unaligned` | 6,635,064 | 5,131,850 | 0.77 | lost |
| `memchr/67108864/unaligned` | 3,099,050 | 2,743,771 | 0.89 | lost |
| `strlen/67108864/unaligned` | 3,161,522 | 2,613,567 | 0.83 | lost |
| `strchr/67108864/unaligned` | 2,909,375 | 2,731,300 | 0.94 | lost |
| `strcmp/67108864/unaligned` | 5,569,167 | 5,494,241 | 0.99 | level |
| `strcpy/67108864/unaligned` | 5,763,789 | 6,094,842 | 1.06 | won |
| `memcpy/mixed` | 3.81 | 3.44 | 0.90 | lost |
| `memset/mixed` | 2.63 | 3.47 | 1.32 | won |
| `strlen/mixed` | 1.73 | 1.71 | 0.99 | level |
| `strcmp/mixed` | 2.78 | 2.57 | 0.92 | lost |
| `strstr/70/found` | 14.7 | 11.4 | 0.77 | lost |
| `strstr/64K/missing` | 4,279 | 9,891 | 2.31 | won |
| `strstr/20K/hostile` | 24,415 | 101,300 | 4.15 | won |

## strings, plain: 64 won, 41 level, 136 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `memcpy/1/aligned` | 2.49 | 2.03 | 0.82 | lost |
| `memmove/1/aligned` | 2.35 | 2.04 | 0.86 | lost |
| `memset/1/aligned` | 2.33 | 1.67 | 0.71 | lost |
| `memcmp/1/aligned` | 2.67 | 2.04 | 0.77 | lost |
| `memchr/1/aligned` | 3 | 2.33 | 0.78 | lost |
| `strlen/1/aligned` | 2.35 | 2 | 0.85 | lost |
| `strchr/1/aligned` | 2.88 | 2.33 | 0.81 | lost |
| `strcmp/1/aligned` | 3.84 | 2.72 | 0.71 | lost |
| `strcpy/1/aligned` | 4.8 | 3.23 | 0.67 | lost |
| `memcpy/8/aligned` | 2.31 | 2.03 | 0.88 | lost |
| `memmove/8/aligned` | 6.41 | 6.33 | 0.99 | level |
| `memset/8/aligned` | 1.67 | 2 | 1.20 | won |
| `memcmp/8/aligned` | 2.05 | 2 | 0.97 | level |
| `memchr/8/aligned` | 3 | 2.67 | 0.89 | lost |
| `strlen/8/aligned` | 2.33 | 2.02 | 0.87 | lost |
| `strchr/8/aligned` | 2.93 | 2.39 | 0.81 | lost |
| `strcmp/8/aligned` | 3.79 | 2.71 | 0.72 | lost |
| `strcpy/8/aligned` | 4.17 | 3.12 | 0.75 | lost |
| `memcpy/16/aligned` | 2.09 | 2.45 | 1.17 | won |
| `memmove/16/aligned` | 6.57 | 7.09 | 1.08 | won |
| `memset/16/aligned` | 2.02 | 1.97 | 0.97 | level |
| `memcmp/16/aligned` | 2 | 2.34 | 1.17 | won |
| `memchr/16/aligned` | 3 | 3.35 | 1.12 | won |
| `strlen/16/aligned` | 2.79 | 3.82 | 1.37 | won |
| `strchr/16/aligned` | 3.4 | 3.25 | 0.95 | level |
| `strcmp/16/aligned` | 4.71 | 3.64 | 0.77 | lost |
| `strcpy/16/aligned` | 4.91 | 4.5 | 0.92 | lost |
| `memcpy/31/aligned` | 1.95 | 2.45 | 1.26 | won |
| `memmove/31/aligned` | 7.17 | 7.23 | 1.01 | level |
| `memset/31/aligned` | 2.05 | 1.74 | 0.85 | lost |
| `memcmp/31/aligned` | 2.73 | 2.44 | 0.89 | lost |
| `memchr/31/aligned` | 3.76 | 3 | 0.80 | lost |
| `strlen/31/aligned` | 2.73 | 2.88 | 1.05 | won |
| `strchr/31/aligned` | 3.39 | 3.17 | 0.93 | lost |
| `strcmp/31/aligned` | 4.75 | 3.33 | 0.70 | lost |
| `strcpy/31/aligned` | 4.67 | 6.96 | 1.49 | won |
| `memcpy/64/aligned` | 2.04 | 1.79 | 0.87 | lost |
| `memmove/64/aligned` | 2 | 1.68 | 0.84 | lost |
| `memset/64/aligned` | 2.04 | 2.02 | 0.99 | level |
| `memcmp/64/aligned` | 6.05 | 2.35 | 0.39 | lost |
| `memchr/64/aligned` | 4.03 | 3.1 | 0.77 | lost |
| `strlen/64/aligned` | 3.36 | 4.84 | 1.44 | won |
| `strchr/64/aligned` | 4.82 | 5.85 | 1.21 | won |
| `strcmp/64/aligned` | 9.67 | 6.22 | 0.64 | lost |
| `strcpy/64/aligned` | 7.33 | 9.09 | 1.24 | won |
| `memcpy/100/aligned` | 4.33 | 2.97 | 0.69 | lost |
| `memmove/100/aligned` | 7.89 | 7.17 | 0.91 | lost |
| `memset/100/aligned` | 3.34 | 2.83 | 0.85 | lost |
| `memcmp/100/aligned` | 7.18 | 3.45 | 0.48 | lost |
| `memchr/100/aligned` | 5.47 | 3.79 | 0.69 | lost |
| `strlen/100/aligned` | 4.41 | 4.84 | 1.10 | won |
| `strchr/100/aligned` | 5.47 | 5.75 | 1.05 | won |
| `strcmp/100/aligned` | 14.4 | 8.28 | 0.58 | lost |
| `strcpy/100/aligned` | 8.21 | 10.2 | 1.24 | won |
| `memcpy/256/aligned` | 7.04 | 3.03 | 0.43 | lost |
| `memmove/256/aligned` | 7.76 | 3 | 0.39 | lost |
| `memset/256/aligned` | 5.33 | 5.33 | 1.00 | level |
| `memcmp/256/aligned` | 9.71 | 6.22 | 0.64 | lost |
| `memchr/256/aligned` | 8.67 | 7.67 | 0.88 | lost |
| `strlen/256/aligned` | 7.67 | 7.89 | 1.03 | level |
| `strchr/256/aligned` | 11 | 9.37 | 0.85 | lost |
| `strcmp/256/aligned` | 15.7 | 18 | 1.15 | won |
| `strcpy/256/aligned` | 14.3 | 22.8 | 1.59 | won |
| `memcpy/1000/aligned` | 23.5 | 11.7 | 0.50 | lost |
| `memmove/1000/aligned` | 22.9 | 11.7 | 0.51 | lost |
| `memset/1000/aligned` | 21.3 | 21.3 | 1.00 | level |
| `memcmp/1000/aligned` | 26.7 | 22.2 | 0.83 | lost |
| `memchr/1000/aligned` | 23.8 | 17.7 | 0.74 | lost |
| `strlen/1000/aligned` | 16.2 | 14.4 | 0.88 | lost |
| `strchr/1000/aligned` | 26.7 | 24.5 | 0.92 | lost |
| `strcmp/1000/aligned` | 46.7 | 64 | 1.37 | won |
| `strcpy/1000/aligned` | 37.2 | 88.8 | 2.39 | won |
| `memcpy/4096/aligned` | 88.3 | 43.3 | 0.49 | lost |
| `memmove/4096/aligned` | 88.3 | 43.9 | 0.50 | lost |
| `memset/4096/aligned` | 85.9 | 85.3 | 0.99 | level |
| `memcmp/4096/aligned` | 101 | 87.1 | 0.87 | lost |
| `memchr/4096/aligned` | 82 | 66.6 | 0.81 | lost |
| `strlen/4096/aligned` | 49.1 | 47.2 | 0.96 | level |
| `strchr/4096/aligned` | 99.3 | 107 | 1.07 | won |
| `strcmp/4096/aligned` | 156 | 260 | 1.67 | won |
| `strcpy/4096/aligned` | 147 | 366 | 2.48 | won |
| `memcpy/65536/aligned` | 1,422 | 1,389 | 0.98 | level |
| `memmove/65536/aligned` | 1,390 | 693 | 0.50 | lost |
| `memset/65536/aligned` | 1,400 | 1,377 | 0.98 | level |
| `memcmp/65536/aligned` | 1,578 | 1,755 | 1.11 | won |
| `memchr/65536/aligned` | 1,295 | 1,033 | 0.80 | lost |
| `strlen/65536/aligned` | 815 | 781 | 0.96 | level |
| `strchr/65536/aligned` | 1,443 | 1,443 | 1.00 | level |
| `strcmp/65536/aligned` | 2,581 | 4,154 | 1.61 | won |
| `strcpy/65536/aligned` | 2,323 | 7,008 | 3.02 | won |
| `memcpy/1048576/aligned` | 28,540 | 26,643 | 0.93 | lost |
| `memmove/1048576/aligned` | 22,930 | 14,018 | 0.61 | lost |
| `memset/1048576/aligned` | 23,624 | 22,714 | 0.96 | level |
| `memcmp/1048576/aligned` | 30,538 | 31,099 | 1.02 | level |
| `memchr/1048576/aligned` | 22,138 | 18,848 | 0.85 | lost |
| `strlen/1048576/aligned` | 18,642 | 15,719 | 0.84 | lost |
| `strchr/1048576/aligned` | 24,365 | 24,834 | 1.02 | level |
| `strcmp/1048576/aligned` | 43,408 | 69,222 | 1.59 | won |
| `strcpy/1048576/aligned` | 45,133 | 116,598 | 2.58 | won |
| `memcpy/16777216/aligned` | 1,319,277 | 1,249,450 | 0.95 | lost |
| `memmove/16777216/aligned` | 741,701 | 681,304 | 0.92 | lost |
| `memset/16777216/aligned` | 516,528 | 758,594 | 1.47 | won |
| `memcmp/16777216/aligned` | 1,211,873 | 1,070,991 | 0.88 | lost |
| `memchr/16777216/aligned` | 591,141 | 526,776 | 0.89 | lost |
| `strlen/16777216/aligned` | 495,804 | 487,982 | 0.98 | level |
| `strchr/16777216/aligned` | 526,945 | 543,696 | 1.03 | level |
| `strcmp/16777216/aligned` | 1,156,223 | 1,279,753 | 1.11 | won |
| `strcpy/16777216/aligned` | 1,820,112 | 1,950,730 | 1.07 | won |
| `memcpy/67108864/aligned` | 6,194,874 | 5,975,649 | 0.96 | level |
| `memmove/67108864/aligned` | 3,946,451 | 3,591,012 | 0.91 | lost |
| `memset/67108864/aligned` | 3,515,671 | 3,136,103 | 0.89 | lost |
| `memcmp/67108864/aligned` | 5,574,150 | 5,033,693 | 0.90 | lost |
| `memchr/67108864/aligned` | 2,936,295 | 2,573,426 | 0.88 | lost |
| `strlen/67108864/aligned` | 2,745,130 | 2,709,397 | 0.99 | level |
| `strchr/67108864/aligned` | 2,740,030 | 2,907,863 | 1.06 | won |
| `strcmp/67108864/aligned` | 5,727,972 | 5,414,514 | 0.95 | lost |
| `strcpy/67108864/aligned` | 8,969,325 | 7,779,861 | 0.87 | lost |
| `memcpy/1/unaligned` | 2.59 | 2 | 0.77 | lost |
| `memmove/1/unaligned` | 2.38 | 2 | 0.84 | lost |
| `memset/1/unaligned` | 2.33 | 1.67 | 0.71 | lost |
| `memcmp/1/unaligned` | 2.69 | 2.18 | 0.81 | lost |
| `memchr/1/unaligned` | 3.03 | 2.49 | 0.82 | lost |
| `strlen/1/unaligned` | 2.4 | 2 | 0.83 | lost |
| `strchr/1/unaligned` | 2.83 | 2.21 | 0.78 | lost |
| `strcmp/1/unaligned` | 3.7 | 2.67 | 0.72 | lost |
| `strcpy/1/unaligned` | 4.67 | 2.78 | 0.60 | lost |
| `memcpy/8/unaligned` | 2.2 | 2.05 | 0.93 | lost |
| `memmove/8/unaligned` | 6.35 | 6.35 | 1.00 | level |
| `memset/8/unaligned` | 1.67 | 2.02 | 1.21 | won |
| `memcmp/8/unaligned` | 2 | 1.8 | 0.90 | lost |
| `memchr/8/unaligned` | 3.05 | 2.35 | 0.77 | lost |
| `strlen/8/unaligned` | 2.33 | 2.02 | 0.86 | lost |
| `strchr/8/unaligned` | 2.83 | 2.31 | 0.81 | lost |
| `strcmp/8/unaligned` | 3.73 | 2.97 | 0.80 | lost |
| `strcpy/8/unaligned` | 4.45 | 3.76 | 0.85 | lost |
| `memcpy/16/unaligned` | 2.08 | 2.05 | 0.99 | level |
| `memmove/16/unaligned` | 6.55 | 7.15 | 1.09 | won |
| `memset/16/unaligned` | 2.02 | 1.67 | 0.83 | lost |
| `memcmp/16/unaligned` | 2.02 | 1.8 | 0.89 | lost |
| `memchr/16/unaligned` | 3.03 | 2.6 | 0.86 | lost |
| `strlen/16/unaligned` | 2.67 | 2.93 | 1.10 | won |
| `strchr/16/unaligned` | 3.33 | 3.32 | 1.00 | level |
| `strcmp/16/unaligned` | 4.67 | 4 | 0.86 | lost |
| `strcpy/16/unaligned` | 4.67 | 4.04 | 0.86 | lost |
| `memcpy/31/unaligned` | 1.71 | 2 | 1.17 | won |
| `memmove/31/unaligned` | 7 | 7 | 1.00 | level |
| `memset/31/unaligned` | 2 | 1.71 | 0.85 | lost |
| `memcmp/31/unaligned` | 2.67 | 2.07 | 0.78 | lost |
| `memchr/31/unaligned` | 4 | 2.67 | 0.67 | lost |
| `strlen/31/unaligned` | 3 | 2.74 | 0.91 | lost |
| `strchr/31/unaligned` | 3.67 | 3.28 | 0.89 | lost |
| `strcmp/31/unaligned` | 4.67 | 5.59 | 1.20 | won |
| `strcpy/31/unaligned` | 5.33 | 5.83 | 1.09 | won |
| `memcpy/64/unaligned` | 2.11 | 1.67 | 0.79 | lost |
| `memmove/64/unaligned` | 2 | 1.67 | 0.83 | lost |
| `memset/64/unaligned` | 2 | 2 | 1.00 | level |
| `memcmp/64/unaligned` | 6 | 2.33 | 0.39 | lost |
| `memchr/64/unaligned` | 4.67 | 3.14 | 0.67 | lost |
| `strlen/64/unaligned` | 3.33 | 4.67 | 1.40 | won |
| `strchr/64/unaligned` | 4.67 | 5.5 | 1.18 | won |
| `strcmp/64/unaligned` | 9.33 | 7.67 | 0.82 | lost |
| `strcpy/64/unaligned` | 7.33 | 9.55 | 1.30 | won |
| `memcpy/100/unaligned` | 4.67 | 2.33 | 0.50 | lost |
| `memmove/100/unaligned` | 7.67 | 6.67 | 0.87 | lost |
| `memset/100/unaligned` | 3.33 | 2.69 | 0.81 | lost |
| `memcmp/100/unaligned` | 7 | 3.7 | 0.53 | lost |
| `memchr/100/unaligned` | 5.86 | 4.55 | 0.78 | lost |
| `strlen/100/unaligned` | 4.67 | 4.67 | 1.00 | level |
| `strchr/100/unaligned` | 6 | 5.74 | 0.96 | level |
| `strcmp/100/unaligned` | 14 | 11.1 | 0.79 | lost |
| `strcpy/100/unaligned` | 8.01 | 11.8 | 1.47 | won |
| `memcpy/256/unaligned` | 8.18 | 4.99 | 0.61 | lost |
| `memmove/256/unaligned` | 9.73 | 4.71 | 0.48 | lost |
| `memset/256/unaligned` | 6.67 | 6.73 | 1.01 | level |
| `memcmp/256/unaligned` | 9.27 | 7.33 | 0.79 | lost |
| `memchr/256/unaligned` | 9.78 | 7.64 | 0.78 | lost |
| `strlen/256/unaligned` | 7.67 | 8.62 | 1.12 | won |
| `strchr/256/unaligned` | 11 | 9.52 | 0.87 | lost |
| `strcmp/256/unaligned` | 15.7 | 21.7 | 1.38 | won |
| `strcpy/256/unaligned` | 15.1 | 26.5 | 1.75 | won |
| `memcpy/1000/unaligned` | 24.2 | 13 | 0.54 | lost |
| `memmove/1000/unaligned` | 23 | 12 | 0.52 | lost |
| `memset/1000/unaligned` | 21.5 | 21.3 | 0.99 | level |
| `memcmp/1000/unaligned` | 28.4 | 26.1 | 0.92 | lost |
| `memchr/1000/unaligned` | 23.7 | 18 | 0.76 | lost |
| `strlen/1000/unaligned` | 17 | 14.2 | 0.83 | lost |
| `strchr/1000/unaligned` | 27.2 | 23.8 | 0.87 | lost |
| `strcmp/1000/unaligned` | 47.1 | 76.3 | 1.62 | won |
| `strcpy/1000/unaligned` | 38.3 | 91.8 | 2.40 | won |
| `memcpy/4096/unaligned` | 108 | 62.2 | 0.58 | lost |
| `memmove/4096/unaligned` | 88.1 | 45.6 | 0.52 | lost |
| `memset/4096/unaligned` | 87.6 | 88.9 | 1.01 | level |
| `memcmp/4096/unaligned` | 114 | 104 | 0.91 | lost |
| `memchr/4096/unaligned` | 85.8 | 71.1 | 0.83 | lost |
| `strlen/4096/unaligned` | 51.6 | 48 | 0.93 | lost |
| `strchr/4096/unaligned` | 93.3 | 93.9 | 1.01 | level |
| `strcmp/4096/unaligned` | 184 | 310 | 1.68 | won |
| `strcpy/4096/unaligned` | 148 | 375 | 2.53 | won |
| `memcpy/65536/unaligned` | 1,494 | 1,425 | 0.95 | level |
| `memmove/65536/unaligned` | 1,402 | 735 | 0.52 | lost |
| `memset/65536/unaligned` | 1,402 | 1,403 | 1.00 | level |
| `memcmp/65536/unaligned` | 1,850 | 2,039 | 1.10 | won |
| `memchr/65536/unaligned` | 1,296 | 1,051 | 0.81 | lost |
| `strlen/65536/unaligned` | 814 | 795 | 0.98 | level |
| `strchr/65536/unaligned` | 1,423 | 1,447 | 1.02 | level |
| `strcmp/65536/unaligned` | 2,811 | 4,955 | 1.76 | won |
| `strcpy/65536/unaligned` | 2,342 | 7,009 | 2.99 | won |
| `memcpy/1048576/unaligned` | 29,811 | 27,651 | 0.93 | lost |
| `memmove/1048576/unaligned` | 22,536 | 14,290 | 0.63 | lost |
| `memset/1048576/unaligned` | 22,461 | 22,598 | 1.01 | level |
| `memcmp/1048576/unaligned` | 31,901 | 35,761 | 1.12 | won |
| `memchr/1048576/unaligned` | 22,157 | 19,847 | 0.90 | lost |
| `strlen/1048576/unaligned` | 16,597 | 17,048 | 1.03 | level |
| `strchr/1048576/unaligned` | 24,874 | 26,221 | 1.05 | won |
| `strcmp/1048576/unaligned` | 48,040 | 83,432 | 1.74 | won |
| `strcpy/1048576/unaligned` | 46,292 | 122,544 | 2.65 | won |
| `memcpy/16777216/unaligned` | 1,302,403 | 1,308,837 | 1.00 | level |
| `memmove/16777216/unaligned` | 656,097 | 605,030 | 0.92 | lost |
| `memset/16777216/unaligned` | 551,484 | 748,093 | 1.36 | won |
| `memcmp/16777216/unaligned` | 1,127,792 | 1,037,503 | 0.92 | lost |
| `memchr/16777216/unaligned` | 602,668 | 516,026 | 0.86 | lost |
| `strlen/16777216/unaligned` | 551,215 | 457,695 | 0.83 | lost |
| `strchr/16777216/unaligned` | 573,586 | 604,439 | 1.05 | won |
| `strcmp/16777216/unaligned` | 1,290,257 | 1,394,220 | 1.08 | won |
| `strcpy/16777216/unaligned` | 1,804,981 | 1,918,335 | 1.06 | won |
| `memcpy/67108864/unaligned` | 6,086,672 | 5,385,353 | 0.88 | lost |
| `memmove/67108864/unaligned` | 3,615,682 | 3,951,792 | 1.09 | won |
| `memset/67108864/unaligned` | 3,570,692 | 2,462,300 | 0.69 | lost |
| `memcmp/67108864/unaligned` | 5,861,496 | 4,415,955 | 0.75 | lost |
| `memchr/67108864/unaligned` | 2,507,035 | 2,658,145 | 1.06 | won |
| `strlen/67108864/unaligned` | 2,413,192 | 2,617,605 | 1.08 | won |
| `strchr/67108864/unaligned` | 2,740,390 | 2,828,403 | 1.03 | level |
| `strcmp/67108864/unaligned` | 4,782,576 | 5,599,979 | 1.17 | won |
| `strcpy/67108864/unaligned` | 9,341,555 | 7,885,174 | 0.84 | lost |
| `memcpy/mixed` | 3.83 | 3.3 | 0.86 | lost |
| `memset/mixed` | 3.9 | 3.52 | 0.90 | lost |
| `strlen/mixed` | 3.28 | 2.8 | 0.85 | lost |
| `strcmp/mixed` | 3.89 | 3.12 | 0.80 | lost |
| `strstr/70/found` | 24 | 12.3 | 0.51 | lost |
| `strstr/64K/missing` | 76,338 | 10,420 | 0.14 | lost |
| `strstr/20K/hostile` | 24,085 | 100,556 | 4.17 | won |

## numbers: 28 won, 2 level, 18 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `snprintf/%d` | 22.5 | 34.2 | 75 | 35.1 | 1.52 | won |
| `snprintf/%5u|%-8x` | 87.2 | 70.7 | 155 | 71.2 | 0.81 | lost |
| `snprintf/%s:%d: %s` | 42.9 | 71.6 | 190 | 71.3 | 1.66 | won |
| `snprintf/%.2f` | 118 | 160 | 224 | 156 | 1.33 | won |
| `snprintf/%g` | 136 | 165 | 227 | 165 | 1.22 | won |
| `snprintf/%.17g` | 148 | 283 | 251 | 275 | 1.69 | won |
| `snprintf/%e/big` | 169 | 396 | 672 | 384 | 2.28 | won |
| `snprintf/%f/tiny` | 87.2 | 209 | 441 | 209 | 2.39 | won |
| `snprintf/%Lf` | 148 | 222 | 248 | 213 | 1.44 | won |
| `strtod/short` | 12.9 | 53.4 | 217 | 25.3 | 1.96 | won |
| `strtod/17` | 23 | 86.8 | 208 | 48.8 | 2.12 | won |
| `strtod/exponents` | 25.8 | 128 | 1,369 | 62.4 | 2.42 | won |
| `strtod/halfway` | 278 | 88.1 | 501 | 4,728 | 0.32 | lost |
| `strtol/10` | 20.3 | 16.7 | 13.9 | 15.8 | 0.68 | lost |
| `strtoul/16` | 18.9 | 15.8 | 13.6 | 17.7 | 0.72 | lost |
| `sscanf/%d %s %f` | 156 | 153 | 370 | 143 | 0.92 | lost |
| `qsort/ints` | 7,468,935 | 10,727,958 | 67,851,778 | 4,004,180 | 0.54 | lost |
| `qsort/100` | 2,337 | 2,123 | 27,925 | 1,856 | 0.79 | lost |
| `qsort/sorted` | 360 | 1,105 | 1,767 | 1,676 | 3.07 | won |
| `qsort/strings` | 671,091 | 678,471 | 2,603,753 | 411,694 | 0.61 | lost |
| `exp` | 4.81 | 5 | 4.54 |  | 0.94 | lost |
| `log` | 4.93 | 4.52 | 5.67 |  | 0.92 | lost |
| `pow` | 12.8 | 12 | 16.5 |  | 0.94 | lost |
| `sin` | 9.75 | 11 | 9.47 |  | 0.97 | level |
| `sin/large` | 134 | 104 | 106 | 19.9 | 0.15 | lost |
| `atan2` | 15.5 | 14.5 | 11.1 |  | 0.71 | lost |
| `fputs/line` | 13.4 | 21.2 | 53.6 |  | 1.58 | won |
| `putc_unlocked` | 0.773 | 0.939 | 3.72 |  | 1.21 | won |
| `fgets/line` | 12.3 | 19.8 | 48.4 |  | 1.60 | won |
| `getline` | 12.7 | 17.7 | 45 |  | 1.39 | won |
| `getc` | 3.3 | 2.18 | 2.69 |  | 0.66 | lost |
| `fread/4K` | 353 | 673 | 902 |  | 1.91 | won |
| `fprintf/%d %s` | 44.6 | 57.8 | 134 |  | 1.30 | won |
| `fwrite/100` | 11.9 | 28.5 | 79 |  | 2.38 | won |
| `regexec/short/0` | 96.2 | 88 | 335 |  | 0.91 | lost |
| `regexec/20K/0` | 185 | 209 | 299 |  | 1.13 | won |
| `regexec/short/1` | 489 | 970 | 1,275 |  | 1.99 | won |
| `regexec/20K/1` | 33,537 | 65,198 | 318,419 |  | 1.94 | won |
| `regexec/short/2` | 26.8 | 72.4 | 563 |  | 2.71 | won |
| `regexec/20K/2` | 163 | 192 | 121,041 |  | 1.18 | won |
| `regexec/short/3` | 64.4 | 104 | 821 |  | 1.62 | won |
| `regexec/20K/3` | 13,990 | 20,084 | 190,854 |  | 1.44 | won |
| `regcomp` | 163 | 4,347 | 19,718 |  | 26.63 | won |
| `localtime_r` | 38.5 | 34.9 | 161 |  | 0.91 | lost |
| `mktime` | 93.7 | 1,565 | 319 |  | 3.41 | won |
| `strftime` | 139 | 66.6 | 592 |  | 0.48 | lost |
| `clock_gettime` | 28.3 | 28 | 28.3 |  | 0.99 | level |
| `getenv/missing` | 44.7 | 28.5 | 156 |  | 0.64 | lost |

## threads: 3 won, 1 level, 4 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `pthread_create+join` | 68,402 | 79,822 | 87,218 | 1.17 | won |
| `mutex/alone` | 6.29 | 8.29 | 5.57 | 0.89 | lost |
| `rwlock/read` | 5.52 | 7.64 | 7 | 1.27 | won |
| `sem/alone` | 7.08 | 7.22 | 7.7 | 1.02 | level |
| `mutex/contended/few` | 20.6 | 29.6 | 52.1 | 1.44 | won |
| `mutex/contended/many` | 34.7 | 31.5 | 158 | 0.91 | lost |
| `cond/pingpong` | 19,320 | 20,111 | 12,933 | 0.67 | lost |
| `sem/pingpong` | 109 | 12,120 | 86.6 | 0.79 | lost |

## heap: 4 won, 12 level, 16 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `one-block/1` | 11.2 | 9 | 313 | 7.56 | 12.2 | 9 | 0.68 | lost |
| `one-block/1/memory-KB` | 1,496 | 1,496 | 1,496 | 3,316 | 1,536 | 4,736 | 1.00 | level |
| `thousand-live/1` | 10.5 | 14 | 80.2 | 10.4 | 14.2 | 10.8 | 0.99 | level |
| `thousand-live/1/memory-KB` | 1,496 | 1,664 | 1,496 | 5,376 | 2,432 | 5,760 | 1.00 | level |
| `freed-by-others/1` | 15.4 | 19.2 | 91.2 | 10.3 | 17 | 12.1 | 0.67 | lost |
| `freed-by-others/1/memory-KB` | 1,536 | 2,048 | 1,496 | 5,404 | 2,944 | 6,144 | 0.97 | level |
| `big/1` | 32.9 | 951 | 14,809 | 497 | 749 | 13.7 | 0.42 | lost |
| `big/1/memory-KB` | 9,216 | 3,460 | 1,496 | 11,520 | 5,632 | 14,208 | 0.16 | lost |
| `growing/1` | 118 | 129 | 1,042 | 195 | 286 | 113 | 0.96 | level |
| `growing/1/memory-KB` | 1,496 | 1,496 | 1,496 | 3,316 | 1,536 | 4,736 | 1.00 | level |
| `one-block/4` | 2.81 | 2.58 | 2,246 | 2.33 | 3.27 | 6.94 | 0.83 | lost |
| `one-block/4/memory-KB` | 1,496 | 1,496 | 1,496 | 5,376 | 1,920 | 4,736 | 1.00 | level |
| `thousand-live/4` | 2.55 | 3.3 | 649 | 3.71 | 3.98 | 3.11 | 1.22 | won |
| `thousand-live/4/memory-KB` | 4,096 | 4,352 | 2,560 | 11,544 | 5,504 | 8,448 | 0.62 | lost |
| `freed-by-others/4` | 23.5 | 43 | 738 | 55.3 | 20.3 | 19.2 | 0.82 | lost |
| `freed-by-others/4/memory-KB` | 3,712 | 2,432 | 1,496 | 9,524 | 5,376 | 10,368 | 0.40 | lost |
| `big/4` | 9.8 | 369 | 29,084 | 348 | 182 | 43.9 | 4.48 | won |
| `big/4/memory-KB` | 30,976 | 10,716 | 1,496 | 50,472 | 18,176 | 47,120 | 0.05 | lost |
| `growing/4` | 31.1 | 31.4 | 21,764 | 62.4 | 76.5 | 115 | 1.01 | level |
| `growing/4/memory-KB` | 1,496 | 1,496 | 1,496 | 5,372 | 1,920 | 4,736 | 1.00 | level |
| `one-block/16` | 0.765 | 0.746 | 1,973 | 0.723 | 0.925 | 2.3 | 0.95 | lost |
| `one-block/16/memory-KB` | 1,496 | 1,496 | 1,496 | 13,636 | 3,584 | 4,736 | 1.00 | level |
| `thousand-live/16` | 0.824 | 1.12 | 1,751 | 1.17 | 1.29 | 1.06 | 1.28 | won |
| `thousand-live/16/memory-KB` | 16,384 | 14,848 | 8,960 | 32,212 | 17,920 | 19,712 | 0.55 | lost |
| `freed-by-others/16` | 8.72 | 19.4 | 932 | 26.5 | 7.8 | 7.16 | 0.82 | lost |
| `freed-by-others/16/memory-KB` | 9,984 | 3,840 | 1,496 | 21,916 | 13,184 | 21,120 | 0.15 | lost |
| `big/16` | 3.13 | 762 | 35,083 | 567 | 52.4 | 893 | 16.73 | won |
| `big/16/memory-KB` | 103,168 | 38,824 | 6,380 | 122,376 | 68,224 | 72,172 | 0.06 | lost |
| `growing/16` | 10.3 | 9.91 | 36,828 | 21.2 | 24.2 | 43.9 | 0.96 | level |
| `growing/16/memory-KB` | 1,496 | 1,496 | 1,496 | 11,564 | 3,584 | 4,736 | 1.00 | level |
| `a-second-after-freeing-all/1/memory-KB` | 1,432 | 7,860 | 112 | 81,192 | 69,956 | 72,480 | 0.08 | lost |
| `a-second-after-freeing-all/8/memory-KB` | 10,496 | 66,736 | 200 | 624,036 | 547,252 | 543,440 | 0.02 | lost |

## start: 2 won, 4 level, 2 lost, 1 not measured with ours

| row | blibc | glibc | glibc-dynamic | musl | musl-dynamic | x | |
|---|--:|--:|--:|--:|--:|--:|---|
| `an empty program` |  | 187 |  |  |  |  | missing |
| `hello` | 184 | 453 | 650 | 179 | 338 | 0.98 | level |
| `hello/faults` | 7 | 27 | 56 | 6 | 26 | 0.86 | lost |
| `hello/memory-KB` | 1,408 | 1,408 | 1,408 | 1,408 | 1,408 | 1.00 | level |
| `hello/system-calls` | 3 | 17 | 37 | 5 | 10 | 1.67 | won |
| `print` | 232 | 492 | 762 | 240 | 363 | 1.03 | level |
| `print/faults` | 13 | 30 | 65 | 9 | 28 | 0.69 | lost |
| `print/memory-KB` | 1,408 | 1,408 | 1,664 | 1,408 | 1,408 | 1.00 | level |
| `print/system-calls` | 5 | 18 | 40 | 11 | 11 | 2.20 | won |

## heapprograms: 2 won, 3 level, 10 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `cfrac` | 452,831 | 433,596 | 706,672 | 487,033 | 449,828 | 434,782 | 0.96 | level |
| `cfrac/faults` | 89 | 108 | 778 | 57 | 163 | 1,050 | 0.64 | lost |
| `cfrac/memory-KB` | 1,408 | 1,408 | 1,408 | 3,308 | 1,664 | 4,992 | 1.00 | level |
| `espresso` | 4,845,442 | 5,358,620 | 10,815,273 | 5,256,938 | 4,877,098 | 4,911,821 | 1.01 | level |
| `espresso/faults` | 695 | 714 | 427,637 | 78 | 454 | 1,348 | 0.11 | lost |
| `espresso/memory-KB` | 2,944 | 1,792 | 1,580 | 9,596 | 3,072 | 6,272 | 0.54 | lost |
| `mstress/1` | 14,450 | 19,269 | 39,105 | 15,418 | 16,589 | 18,289 | 1.07 | won |
| `mstress/1/faults` | 853 | 2,497 | 6,175 | 64 | 1,047 | 1,778 | 0.08 | lost |
| `mstress/1/memory-KB` | 3,328 | 3,824 | 3,076 | 11,516 | 5,120 | 7,936 | 0.92 | lost |
| `mstress/4` | 126,565 | 189,081 | 666,352 | 144,749 | 252,567 | 146,010 | 1.14 | won |
| `mstress/4/faults` | 13,998 | 27,307 | 97,923 | 141 | 87,228 | 13,006 | 0.01 | lost |
| `mstress/4/memory-KB` | 55,296 | 77,196 | 41,480 | 89,376 | 46,272 | 52,224 | 0.75 | lost |
| `mstress/16` | 373,738 | 624,938 | 6,246,260 | 313,468 | 637,441 | 427,384 | 0.84 | lost |
| `mstress/16/faults` | 147,724 | 330,785 | 675,907 | 607 | 657,652 | 66,966 | 0.00 | lost |
| `mstress/16/memory-KB` | 307,476 | 474,292 | 252,672 | 329,148 | 294,204 | 266,292 | 0.82 | lost |

## programs: 5 won, 25 level, 13 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `lua/tables` | 239,724 | 215,117 | 243,155 | 0.90 | lost |
| `lua/tables/faults` | 584 | 608 | 644 | 1.04 | level |
| `lua/tables/memory-KB` | 2,560 | 3,456 | 2,560 | 1.00 | level |
| `lua/strings` | 270,046 | 274,925 | 350,983 | 1.02 | level |
| `lua/strings/faults` | 5,317 | 5,128 | 5,241 | 0.96 | level |
| `lua/strings/memory-KB` | 21,376 | 20,456 | 19,372 | 0.91 | lost |
| `lua/sort` | 88,719 | 104,466 | 142,140 | 1.18 | won |
| `lua/sort/faults` | 976 | 964 | 1,056 | 0.99 | level |
| `lua/sort/memory-KB` | 4,096 | 3,920 | 3,104 | 0.76 | lost |
| `sqlite` | 156,254 | 203,118 | 260,642 | 1.30 | won |
| `sqlite/faults` | 3,604 | 2,598 | 4,732 | 0.72 | lost |
| `sqlite/memory-KB` | 15,616 | 10,624 | 10,244 | 0.66 | lost |
| `zstd/pack` | 29,878 | 30,673 | 37,375 | 1.03 | level |
| `zstd/pack/faults` | 1,538 | 1,539 | 1,520 | 0.99 | level |
| `zstd/pack/memory-KB` | 6,656 | 7,296 | 6,656 | 1.00 | level |
| `zstd/pack-4-threads` | 34,001 | 37,397 | 30,877 | 0.91 | lost |
| `zstd/pack-4-threads/faults` | 1,550 | 1,546 | 1,523 | 0.98 | level |
| `zstd/pack-4-threads/memory-KB` | 6,784 | 7,296 | 6,656 | 0.98 | level |
| `zstd/unpack` | 10,949 | 12,046 | 11,580 | 1.06 | won |
| `zstd/unpack/faults` | 961 | 963 | 945 | 0.98 | level |
| `zstd/unpack/memory-KB` | 4,352 | 4,992 | 4,096 | 0.94 | lost |
| `busybox/sort` | 45,056 | 45,694 | 129,579 | 1.01 | level |
| `busybox/sort/faults` | 953 | 836 | 1,755 | 0.88 | lost |
| `busybox/sort/memory-KB` | 4,480 | 4,736 | 3,328 | 0.74 | lost |
| `busybox/grep` | 13,210 | 12,961 | 36,528 | 0.98 | level |
| `busybox/grep/faults` | 52 | 65 | 28 | 0.54 | lost |
| `busybox/grep/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `busybox/awk` | 54,129 | 51,444 | 87,736 | 0.95 | level |
| `busybox/awk/faults` | 131 | 141 | 1,127 | 1.08 | won |
| `busybox/awk/memory-KB` | 1,408 | 2,048 | 1,408 | 1.00 | level |
| `busybox/sed` | 24,688 | 32,454 | 80,125 | 1.31 | won |
| `busybox/sed/faults` | 55 | 63 | 27 | 0.49 | lost |
| `busybox/sed/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `busybox/sha256sum` | 6,387 | 6,175 | 6,624 | 0.97 | level |
| `busybox/sha256sum/faults` | 33 | 45 | 24 | 0.73 | lost |
| `busybox/sha256sum/memory-KB` | 1,408 | 1,536 | 1,408 | 1.00 | level |
| `busybox/sh` | 84,732 | 83,165 | 129,294 | 0.98 | level |
| `busybox/sh/faults` | 38 | 49 | 25 | 0.66 | lost |
| `busybox/sh/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 | level |
| `redis/set` | 2,550 | 2,670 | 2,663 | 1.04 | level |
| `redis/get` | 2,340 | 2,367 | 2,553 | 1.01 | level |
| `redis/lpush` | 2,853 | 2,827 | 5,317 | 0.99 | level |
| `redis/zadd` | 2,807 | 2,793 | 2,753 | 0.98 | level |

## size: 0 won, 3 level, 5 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `hello/bytes` | 10,592 | 692,648 | 4,528 |  | 0.43 | lost |
| `print/bytes` | 69,600 | 693,800 | 33,896 | 641,608 | 0.49 | lost |
| `lua/bytes` | 417,264 | 1,378,920 | 369,488 |  | 0.89 | lost |
| `sqlite/bytes` | 1,602,784 | 2,526,904 | 1,566,864 |  | 0.98 | level |
| `zstd/bytes` | 1,158,672 | 1,880,264 | 1,108,032 |  | 0.96 | level |
| `busybox/bytes` | 1,332,104 | 2,461,696 | 1,252,272 |  | 0.94 | lost |
| `redis/bytes` | 3,769,040 | 5,058,928 | 3,647,800 |  | 0.97 | level |
| `libc.a/code-and-data` | 744,374 | 1,969,538 | 688,387 |  | 0.92 | lost |

