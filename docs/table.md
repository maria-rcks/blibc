# Every row, at the start of the climb

What `bench/run.sh` measured and `bench/table.py` printed for the commit below. All values are costs: nanoseconds a call for strings, numbers, threads and heap (heap: all threads together), microseconds a run for start and programs, or as the row says. `x` is the best opponent's cost divided by ours, so under 1 is a loss. `strings, avx2` hides AVX-512 from glibc, and `strings, plain` hides AVX2 from both. LLVM's libc is linked in front of glibc, which gives it what it lacks. The host is shared, so single rows move: see `docs/climb.md`.

commit ee80683
date 2026-12-23T12:30:28Z
machine AMD EPYC, 16 processors, Linux 6.8.0-117-generic
rounds 5, inputs 1
busybox busybox-1.38.0
glibc 2.44-6
jemalloc 5.4.0
llvm 1:23.1.8-1
lua v5.5.1
mimalloc v3.7.3
musl 1.2.6-2
redis 8.12.2
sqlite sqlite-autoconf-3550000
tcmalloc gperftools-2.19.3
zstd v1.6.0

## strings: 26 won, 215 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `memcpy/1/aligned` | 4.3 | 2.07 | 6.78 | 2.33 | 0.48 | lost |
| `memmove/1/aligned` | 3.67 | 2.07 | 32.6 | 2.33 | 0.56 | lost |
| `memset/1/aligned` | 3.67 | 1.72 | 1.7 | 2 | 0.46 | lost |
| `memcmp/1/aligned` | 3.05 | 1.72 | 2 | 2.67 | 0.57 | lost |
| `memchr/1/aligned` | 3.05 | 1.67 | 3.08 | 2.73 | 0.55 | lost |
| `strlen/1/aligned` | 2.07 | 1.68 | 2.33 | 1.67 | 0.81 | lost |
| `strchr/1/aligned` | 3.33 | 2.15 | 4.33 | 2.41 | 0.65 | lost |
| `strcmp/1/aligned` | 4.71 | 2.18 | 2 | 2 | 0.42 | lost |
| `strcpy/1/aligned` | 5.38 | 2.33 | 4 | 2.33 | 0.43 | lost |
| `memcpy/8/aligned` | 3.86 | 2.38 | 6.37 | 2.33 | 0.60 | lost |
| `memmove/8/aligned` | 6.47 | 6.41 | 74.3 | 6.46 | 0.99 | lost |
| `memset/8/aligned` | 4.08 | 1.94 | 2.09 | 2.33 | 0.48 | lost |
| `memcmp/8/aligned` | 4.13 | 1.85 | 4.67 | 2.67 | 0.45 | lost |
| `memchr/8/aligned` | 3 | 3.12 | 3 | 5.17 | 1.00 |  |
| `strlen/8/aligned` | 2 | 1.95 | 2 | 1.67 | 0.83 | lost |
| `strchr/8/aligned` | 3.33 | 3.7 | 3.84 | 5 | 1.11 |  |
| `strcmp/8/aligned` | 4.67 | 3.04 | 4.63 | 6.8 | 0.65 | lost |
| `strcpy/8/aligned` | 5.29 | 3.04 | 4.44 | 2.67 | 0.50 | lost |
| `memcpy/16/aligned` | 3.32 | 2.77 | 6.17 | 3 | 0.83 | lost |
| `memmove/16/aligned` | 7 | 7.09 | 77.7 | 7.15 | 1.01 |  |
| `memset/16/aligned` | 3 | 2.28 | 2.21 | 2.67 | 0.74 | lost |
| `memcmp/16/aligned` | 3 | 1.89 | 8.62 | 3.46 | 0.63 | lost |
| `memchr/16/aligned` | 3.05 | 1.81 | 3.68 | 5.34 | 0.59 | lost |
| `strlen/16/aligned` | 2 | 1.87 | 2.58 | 2 | 0.94 | lost |
| `strchr/16/aligned` | 3.33 | 2.33 | 4.33 | 7.67 | 0.70 | lost |
| `strcmp/16/aligned` | 4.71 | 2.35 | 7.51 | 12.3 | 0.50 | lost |
| `strcpy/16/aligned` | 4.67 | 2 | 4.98 | 3.67 | 0.43 | lost |
| `memcpy/31/aligned` | 3.33 | 2.29 | 12.7 | 3.44 | 0.69 | lost |
| `memmove/31/aligned` | 7 | 7.12 | 84.8 | 7.1 | 1.01 |  |
| `memset/31/aligned` | 3 | 2.39 | 2.33 | 4.17 | 0.78 | lost |
| `memcmp/31/aligned` | 2.74 | 2 | 13.3 | 4.33 | 0.73 | lost |
| `memchr/31/aligned` | 3 | 2.94 | 7.68 | 8 | 0.98 | lost |
| `strlen/31/aligned` | 2 | 1.7 | 5.38 | 2.86 | 0.85 | lost |
| `strchr/31/aligned` | 3.46 | 2.92 | 8.87 | 13.7 | 0.84 | lost |
| `strcmp/31/aligned` | 4.67 | 2 | 15.7 | 23.8 | 0.43 | lost |
| `strcpy/31/aligned` | 4.74 | 2.11 | 7 | 5.28 | 0.45 | lost |
| `memcpy/64/aligned` | 3.36 | 1.68 | 6.3 | 2.67 | 0.50 | lost |
| `memmove/64/aligned` | 3.02 | 1.68 | 6.07 | 2.67 | 0.56 | lost |
| `memset/64/aligned` | 3.33 | 1.7 | 5.76 | 4.02 | 0.51 | lost |
| `memcmp/64/aligned` | 3.33 | 2.42 | 24.5 | 5.67 | 0.73 | lost |
| `memchr/64/aligned` | 3.73 | 2.35 | 7.69 | 13 | 0.63 | lost |
| `strlen/64/aligned` | 3.67 | 2.33 | 5.38 | 3.34 | 0.64 | lost |
| `strchr/64/aligned` | 4 | 2.92 | 9.15 | 36.9 | 0.73 | lost |
| `strcmp/64/aligned` | 8 | 3.31 | 25.6 | 45.3 | 0.41 | lost |
| `strcpy/64/aligned` | 6.78 | 2.47 | 8.57 | 7 | 0.36 | lost |
| `memcpy/100/aligned` | 4 | 2.1 | 9.67 | 3.89 | 0.53 | lost |
| `memmove/100/aligned` | 6.92 | 7.61 | 112 | 7 | 1.01 |  |
| `memset/100/aligned` | 3.39 | 1.71 | 6.13 | 3.33 | 0.50 | lost |
| `memcmp/100/aligned` | 5 | 2.67 | 39.7 | 7.33 | 0.53 | lost |
| `memchr/100/aligned` | 5 | 2.91 | 11.4 | 19 | 0.58 | lost |
| `strlen/100/aligned` | 4.46 | 2.44 | 9.85 | 5.51 | 0.55 | lost |
| `strchr/100/aligned` | 4.33 | 3.2 | 15 | 36.7 | 0.74 | lost |
| `strcmp/100/aligned` | 9.67 | 3.36 | 38.2 | 69.4 | 0.35 | lost |
| `strcpy/100/aligned` | 10.3 | 2.94 | 10 | 9.08 | 0.28 | lost |
| `memcpy/256/aligned` | 6.21 | 3.08 | 12.7 | 7.55 | 0.50 | lost |
| `memmove/256/aligned` | 4.03 | 3.11 | 157 | 7.33 | 0.77 | lost |
| `memset/256/aligned` | 4.67 | 3.15 | 14.1 | 5.33 | 0.67 | lost |
| `memcmp/256/aligned` | 5.67 | 3.48 | 100 | 14 | 0.61 | lost |
| `memchr/256/aligned` | 8.07 | 5.01 | 24.5 | 45.3 | 0.62 | lost |
| `strlen/256/aligned` | 7.2 | 4.91 | 18.7 | 10.7 | 0.68 | lost |
| `strchr/256/aligned` | 6.05 | 5.85 | 35.3 | 88.7 | 0.97 | lost |
| `strcmp/256/aligned` | 14.8 | 6.19 | 88.4 | 293 | 0.42 | lost |
| `strcpy/256/aligned` | 10.5 | 5.98 | 23.3 | 34.4 | 0.57 | lost |
| `memcpy/1000/aligned` | 13.2 | 12.2 | 20.2 | 23.1 | 0.93 | lost |
| `memmove/1000/aligned` | 20.9 | 12.2 | 416 | 23.2 | 0.58 | lost |
| `memset/1000/aligned` | 11.5 | 11.1 | 20.2 | 21.9 | 0.96 | lost |
| `memcmp/1000/aligned` | 14.7 | 12.4 | 359 | 46.6 | 0.84 | lost |
| `memchr/1000/aligned` | 13.1 | 12 | 91.7 | 185 | 0.92 | lost |
| `strlen/1000/aligned` | 11.1 | 8.96 | 76.8 | 38.3 | 0.80 | lost |
| `strchr/1000/aligned` | 19.6 | 12.5 | 135 | 349 | 0.64 | lost |
| `strcmp/1000/aligned` | 26.4 | 13.2 | 358 | 687 | 0.50 | lost |
| `strcpy/1000/aligned` | 18.2 | 14.7 | 83 | 96 | 0.81 | lost |
| `memcpy/4096/aligned` | 51.6 | 44.8 | 53.7 | 86.8 | 0.87 | lost |
| `memmove/4096/aligned` | 43.3 | 44.8 | 1,464 | 89.5 | 1.03 |  |
| `memset/4096/aligned` | 45.1 | 43.4 | 46.9 | 86.9 | 0.96 | lost |
| `memcmp/4096/aligned` | 51.1 | 44.4 | 1,374 | 254 | 0.87 | lost |
| `memchr/4096/aligned` | 32.2 | 36 | 391 | 1,060 | 1.12 |  |
| `strlen/4096/aligned` | 28 | 28.5 | 307 | 169 | 1.02 |  |
| `strchr/4096/aligned` | 79.7 | 38.1 | 550 | 1,826 | 0.48 | lost |
| `strcmp/4096/aligned` | 83 | 47.1 | 1,387 | 4,668 | 0.57 | lost |
| `strcpy/4096/aligned` | 87.6 | 55.1 | 325 | 401 | 0.63 | lost |
| `memcpy/65536/aligned` | 1,410 | 1,429 | 1,412 | 1,909 | 1.00 |  |
| `memmove/65536/aligned` | 716 | 703 | 22,592 | 1,433 | 0.98 | lost |
| `memset/65536/aligned` | 718 | 705 | 696 | 1,421 | 0.97 | lost |
| `memcmp/65536/aligned` | 1,430 | 1,406 | 22,566 | 4,603 | 0.98 | lost |
| `memchr/65536/aligned` | 728 | 717 | 5,501 | 12,754 | 0.98 | lost |
| `strlen/65536/aligned` | 767 | 734 | 4,835 | 2,361 | 0.96 | lost |
| `strchr/65536/aligned` | 1,433 | 753 | 7,751 | 24,218 | 0.53 | lost |
| `strcmp/65536/aligned` | 1,577 | 1,507 | 22,830 | 45,608 | 0.96 | lost |
| `strcpy/65536/aligned` | 2,378 | 1,573 | 6,164 | 4,286 | 0.66 | lost |
| `memcpy/1048576/aligned` | 29,427 | 29,742 | 27,680 | 29,045 | 0.94 | lost |
| `memmove/1048576/aligned` | 16,207 | 15,371 | 389,988 | 22,888 | 0.95 | lost |
| `memset/1048576/aligned` | 16,775 | 15,444 | 14,147 | 23,018 | 0.84 | lost |
| `memcmp/1048576/aligned` | 32,670 | 29,056 | 380,519 | 57,992 | 0.89 | lost |
| `memchr/1048576/aligned` | 15,967 | 15,109 | 91,515 | 193,524 | 0.95 | lost |
| `strlen/1048576/aligned` | 15,874 | 17,818 | 74,784 | 39,319 | 1.12 |  |
| `strchr/1048576/aligned` | 24,730 | 15,994 | 128,720 | 366,589 | 0.65 | lost |
| `strcmp/1048576/aligned` | 30,588 | 29,280 | 368,459 | 739,717 | 0.96 | lost |
| `strcpy/1048576/aligned` | 46,720 | 32,293 | 103,797 | 103,843 | 0.69 | lost |
| `memcpy/16777216/aligned` | 1,645,155 | 1,640,405 | 1,808,294 | 1,602,525 | 0.97 | lost |
| `memmove/16777216/aligned` | 879,877 | 1,032,038 | 6,319,253 | 930,086 | 1.06 |  |
| `memset/16777216/aligned` | 657,808 | 765,918 | 630,928 | 701,927 | 0.96 | lost |
| `memcmp/16777216/aligned` | 1,377,225 | 1,343,056 | 6,499,442 | 1,542,954 | 0.98 | lost |
| `memchr/16777216/aligned` | 604,538 | 676,098 | 1,478,205 | 3,332,899 | 1.12 |  |
| `strlen/16777216/aligned` | 577,908 | 631,628 | 1,322,905 | 732,148 | 1.09 |  |
| `strchr/16777216/aligned` | 598,429 | 611,538 | 2,306,542 | 6,211,003 | 1.02 |  |
| `strcmp/16777216/aligned` | 1,340,517 | 1,328,507 | 6,159,298 | 11,698,528 | 0.99 | lost |
| `strcpy/16777216/aligned` | 2,364,772 | 1,537,316 | 1,826,396 | 2,612,223 | 0.65 | lost |
| `memcpy/67108864/aligned` | 6,356,768 | 6,721,879 | 5,976,645 | 6,952,726 | 0.94 | lost |
| `memmove/67108864/aligned` | 4,759,923 | 4,925,094 | 24,504,205 | 4,416,936 | 0.93 | lost |
| `memset/67108864/aligned` | 3,995,384 | 3,297,690 | 3,902,169 | 3,931,629 | 0.83 | lost |
| `memcmp/67108864/aligned` | 6,442,137 | 6,401,564 | 24,989,912 | 5,963,456 | 0.93 | lost |
| `memchr/67108864/aligned` | 3,750,747 | 3,483,981 | 6,314,880 | 14,297,844 | 0.93 | lost |
| `strlen/67108864/aligned` | 3,754,847 | 3,724,367 | 5,283,241 | 3,530,629 | 0.94 | lost |
| `strchr/67108864/aligned` | 3,427,521 | 3,539,311 | 9,141,071 | 23,668,237 | 1.03 |  |
| `strcmp/67108864/aligned` | 6,488,131 | 6,454,914 | 26,237,198 | 48,622,208 | 0.99 | lost |
| `strcpy/67108864/aligned` | 9,853,311 | 7,561,646 | 7,371,317 | 10,665,921 | 0.75 | lost |
| `memcpy/1/unaligned` | 4.59 | 2.02 | 6.67 | 2.33 | 0.44 | lost |
| `memmove/1/unaligned` | 3.67 | 2 | 32.3 | 2.33 | 0.55 | lost |
| `memset/1/unaligned` | 3.67 | 1.67 | 1.71 | 2.05 | 0.45 | lost |
| `memcmp/1/unaligned` | 3 | 2.18 | 2 | 2.81 | 0.67 | lost |
| `memchr/1/unaligned` | 5.04 | 2.02 | 2.34 | 3.67 | 0.40 | lost |
| `strlen/1/unaligned` | 2.16 | 1.7 | 2 | 1.72 | 0.78 | lost |
| `strchr/1/unaligned` | 3.51 | 2.26 | 4.2 | 2.4 | 0.64 | lost |
| `strcmp/1/unaligned` | 5.1 | 2.33 | 2.1 | 2.33 | 0.41 | lost |
| `strcpy/1/unaligned` | 5.33 | 2.35 | 3.67 | 2.33 | 0.44 | lost |
| `memcpy/8/unaligned` | 3.76 | 2.35 | 13.7 | 2.33 | 0.62 | lost |
| `memmove/8/unaligned` | 6.51 | 6.34 | 74.3 | 6.55 | 0.97 | lost |
| `memset/8/unaligned` | 3 | 1.67 | 2.33 | 2 | 0.56 | lost |
| `memcmp/8/unaligned` | 3.33 | 1.67 | 4.67 | 2.69 | 0.50 | lost |
| `memchr/8/unaligned` | 3 | 1.86 | 5.67 | 5 | 0.62 | lost |
| `strlen/8/unaligned` | 2.39 | 1.67 | 5.18 | 2 | 0.70 | lost |
| `strchr/8/unaligned` | 4.74 | 2.21 | 7 | 4.67 | 0.47 | lost |
| `strcmp/8/unaligned` | 8.22 | 2.21 | 4.55 | 7 | 0.27 | lost |
| `strcpy/8/unaligned` | 7.09 | 2 | 6 | 2.67 | 0.28 | lost |
| `memcpy/16/unaligned` | 4.28 | 2.14 | 13.7 | 4.15 | 0.50 | lost |
| `memmove/16/unaligned` | 7 | 7 | 77 | 7.14 | 1.00 | lost |
| `memset/16/unaligned` | 3.81 | 1.68 | 2.04 | 2.67 | 0.44 | lost |
| `memcmp/16/unaligned` | 4.48 | 1.77 | 8.33 | 3.33 | 0.40 | lost |
| `memchr/16/unaligned` | 3.21 | 1.94 | 6.33 | 10.4 | 0.60 | lost |
| `strlen/16/unaligned` | 2.25 | 1.69 | 5 | 2.33 | 0.75 | lost |
| `strchr/16/unaligned` | 3.36 | 2.35 | 7 | 7.67 | 0.70 | lost |
| `strcmp/16/unaligned` | 4.71 | 2.09 | 7.17 | 12.3 | 0.44 | lost |
| `strcpy/16/unaligned` | 4.86 | 2 | 8.67 | 3.67 | 0.41 | lost |
| `memcpy/31/unaligned` | 3.5 | 2.02 | 14.9 | 3 | 0.58 | lost |
| `memmove/31/unaligned` | 7.12 | 7.06 | 82 | 7.03 | 0.99 | lost |
| `memset/31/unaligned` | 3.17 | 1.68 | 4.39 | 2.82 | 0.53 | lost |
| `memcmp/31/unaligned` | 3 | 1.91 | 13.4 | 5.41 | 0.64 | lost |
| `memchr/31/unaligned` | 3.7 | 1.67 | 7.39 | 12.9 | 0.45 | lost |
| `strlen/31/unaligned` | 2.67 | 1.67 | 6 | 2.67 | 0.63 | lost |
| `strchr/31/unaligned` | 3.67 | 2.08 | 8 | 13.3 | 0.57 | lost |
| `strcmp/31/unaligned` | 4.75 | 2.37 | 13.3 | 24 | 0.50 | lost |
| `strcpy/31/unaligned` | 6.26 | 2.17 | 16.7 | 6.6 | 0.35 | lost |
| `memcpy/64/unaligned` | 3.39 | 2.33 | 13.7 | 3.08 | 0.69 | lost |
| `memmove/64/unaligned` | 3.36 | 2.6 | 13.7 | 2.67 | 0.77 | lost |
| `memset/64/unaligned` | 4.25 | 2.37 | 5.67 | 3.33 | 0.56 | lost |
| `memcmp/64/unaligned` | 3.36 | 2.1 | 24.3 | 5.67 | 0.62 | lost |
| `memchr/64/unaligned` | 5.1 | 2.52 | 9.94 | 14.5 | 0.49 | lost |
| `strlen/64/unaligned` | 3.85 | 2.42 | 7.67 | 4.99 | 0.63 | lost |
| `strchr/64/unaligned` | 4.28 | 2.83 | 11 | 40.6 | 0.66 | lost |
| `strcmp/64/unaligned` | 9.02 | 2.83 | 24.3 | 45.3 | 0.31 | lost |
| `strcpy/64/unaligned` | 7.93 | 2.35 | 25.7 | 8.62 | 0.30 | lost |
| `memcpy/100/unaligned` | 3.96 | 2.35 | 9.93 | 6.45 | 0.59 | lost |
| `memmove/100/unaligned` | 7.17 | 7.67 | 105 | 7.11 | 0.99 | lost |
| `memset/100/unaligned` | 3.42 | 2.51 | 5.67 | 3.33 | 0.73 | lost |
| `memcmp/100/unaligned` | 5.26 | 4.17 | 36.3 | 7.33 | 0.79 | lost |
| `memchr/100/unaligned` | 5.04 | 2.93 | 11.5 | 20.3 | 0.58 | lost |
| `strlen/100/unaligned` | 4.33 | 2.33 | 7.67 | 4.76 | 0.54 | lost |
| `strchr/100/unaligned` | 4.58 | 3 | 14.4 | 37.9 | 0.65 | lost |
| `strcmp/100/unaligned` | 10.6 | 3.36 | 36.3 | 71.7 | 0.32 | lost |
| `strcpy/100/unaligned` | 9.7 | 2.81 | 37.7 | 8.33 | 0.29 | lost |
| `memcpy/256/unaligned` | 7.38 | 4.42 | 13.7 | 9.73 | 0.60 | lost |
| `memmove/256/unaligned` | 5.13 | 10.7 | 158 | 10.6 | 2.07 |  |
| `memset/256/unaligned` | 4.83 | 3.44 | 17 | 6 | 0.71 | lost |
| `memcmp/256/unaligned` | 5.86 | 4.46 | 93.7 | 14.2 | 0.76 | lost |
| `memchr/256/unaligned` | 11 | 6.45 | 25.4 | 58 | 0.58 | lost |
| `strlen/256/unaligned` | 9.01 | 5.02 | 20.5 | 10.7 | 0.56 | lost |
| `strchr/256/unaligned` | 6.25 | 6.42 | 34.3 | 88.7 | 1.03 |  |
| `strcmp/256/unaligned` | 15.3 | 6.78 | 88.3 | 173 | 0.44 | lost |
| `strcpy/256/unaligned` | 9.67 | 6.36 | 89.7 | 20 | 0.66 | lost |
| `memcpy/1000/unaligned` | 15.2 | 13.9 | 26.7 | 23.8 | 0.91 | lost |
| `memmove/1000/unaligned` | 22.5 | 19.3 | 408 | 21.3 | 0.86 | lost |
| `memset/1000/unaligned` | 15 | 12.7 | 22 | 21.3 | 0.84 | lost |
| `memcmp/1000/unaligned` | 23.2 | 15.5 | 342 | 47.6 | 0.67 | lost |
| `memchr/1000/unaligned` | 20.1 | 12.2 | 87.5 | 221 | 0.61 | lost |
| `strlen/1000/unaligned` | 11.4 | 8.99 | 75.4 | 42.7 | 0.79 | lost |
| `strchr/1000/unaligned` | 23.8 | 12.4 | 138 | 448 | 0.52 | lost |
| `strcmp/1000/unaligned` | 40.7 | 15.5 | 412 | 701 | 0.38 | lost |
| `strcpy/1000/unaligned` | 32.4 | 14 | 584 | 96.6 | 0.43 | lost |
| `memcpy/4096/unaligned` | 64.7 | 62.4 | 78.7 | 99 | 0.97 | lost |
| `memmove/4096/unaligned` | 102 | 50.3 | 1,794 | 93.5 | 0.49 | lost |
| `memset/4096/unaligned` | 55.7 | 57.3 | 63.6 | 96 | 1.03 |  |
| `memcmp/4096/unaligned` | 83.2 | 59.3 | 2,317 | 307 | 0.71 | lost |
| `memchr/4096/unaligned` | 43 | 36 | 442 | 886 | 0.84 | lost |
| `strlen/4096/unaligned` | 34.5 | 28.8 | 321 | 162 | 0.84 | lost |
| `strchr/4096/unaligned` | 83.3 | 37.7 | 543 | 2,361 | 0.45 | lost |
| `strcmp/4096/unaligned` | 115 | 61.7 | 1,387 | 4,722 | 0.54 | lost |
| `strcpy/4096/unaligned` | 89.9 | 67.2 | 1,669 | 256 | 0.75 | lost |
| `memcpy/65536/unaligned` | 1,544 | 1,446 | 1,720 | 1,800 | 0.94 | lost |
| `memmove/65536/unaligned` | 1,638 | 716 | 26,209 | 1,481 | 0.44 | lost |
| `memset/65536/unaligned` | 780 | 742 | 707 | 1,469 | 0.91 | lost |
| `memcmp/65536/unaligned` | 1,619 | 1,439 | 37,649 | 3,282 | 0.89 | lost |
| `memchr/65536/unaligned` | 747 | 707 | 6,637 | 13,226 | 0.95 | lost |
| `strlen/65536/unaligned` | 781 | 735 | 4,790 | 2,333 | 0.94 | lost |
| `strchr/65536/unaligned` | 1,416 | 746 | 8,497 | 21,866 | 0.53 | lost |
| `strcmp/65536/unaligned` | 2,715 | 1,586 | 22,592 | 45,477 | 0.58 | lost |
| `strcpy/65536/unaligned` | 2,475 | 1,617 | 25,993 | 4,514 | 0.65 | lost |
| `memcpy/1048576/unaligned` | 33,275 | 30,737 | 30,326 | 37,350 | 0.91 | lost |
| `memmove/1048576/unaligned` | 28,331 | 15,834 | 447,249 | 25,248 | 0.56 | lost |
| `memset/1048576/unaligned` | 16,881 | 15,507 | 15,414 | 24,048 | 0.91 | lost |
| `memcmp/1048576/unaligned` | 30,054 | 31,618 | 373,149 | 75,005 | 1.05 |  |
| `memchr/1048576/unaligned` | 14,344 | 16,169 | 89,560 | 235,460 | 1.13 |  |
| `strlen/1048576/unaligned` | 14,585 | 17,101 | 76,338 | 41,420 | 1.17 |  |
| `strchr/1048576/unaligned` | 23,360 | 18,305 | 123,762 | 352,809 | 0.78 | lost |
| `strcmp/1048576/unaligned` | 38,601 | 32,190 | 373,129 | 935,997 | 0.83 | lost |
| `strcpy/1048576/unaligned` | 49,776 | 34,446 | 422,958 | 116,313 | 0.69 | lost |
| `memcpy/16777216/unaligned` | 1,971,474 | 1,645,314 | 1,758,995 | 1,678,705 | 0.83 | lost |
| `memmove/16777216/unaligned` | 957,978 | 912,088 | 5,913,051 | 1,005,036 | 0.95 | lost |
| `memset/16777216/unaligned` | 674,188 | 759,078 | 752,518 | 786,978 | 1.12 |  |
| `memcmp/16777216/unaligned` | 1,495,135 | 1,268,006 | 6,455,425 | 1,518,625 | 0.85 | lost |
| `memchr/16777216/unaligned` | 598,828 | 709,748 | 1,515,746 | 3,729,258 | 1.19 |  |
| `strlen/16777216/unaligned` | 562,628 | 606,749 | 1,320,786 | 829,517 | 1.08 |  |
| `strchr/16777216/unaligned` | 630,548 | 560,058 | 2,277,183 | 8,516,784 | 0.89 | lost |
| `strcmp/16777216/unaligned` | 1,390,887 | 1,281,795 | 6,079,751 | 11,669,426 | 0.92 | lost |
| `strcpy/16777216/unaligned` | 2,497,172 | 1,501,565 | 7,431,984 | 2,440,022 | 0.60 | lost |
| `memcpy/67108864/unaligned` | 6,742,167 | 6,480,010 | 7,430,741 | 6,585,510 | 0.96 | lost |
| `memmove/67108864/unaligned` | 5,030,316 | 5,493,943 | 24,948,734 | 4,403,633 | 0.88 | lost |
| `memset/67108864/unaligned` | 4,073,708 | 3,152,223 | 3,959,321 | 3,824,349 | 0.77 | lost |
| `memcmp/67108864/unaligned` | 6,402,217 | 6,046,655 | 25,303,606 | 6,083,192 | 0.94 | lost |
| `memchr/67108864/unaligned` | 3,852,295 | 3,692,431 | 6,170,541 | 14,208,616 | 0.96 | lost |
| `strlen/67108864/unaligned` | 3,830,736 | 3,437,501 | 5,188,510 | 3,572,050 | 0.90 | lost |
| `strchr/67108864/unaligned` | 3,509,836 | 3,378,881 | 9,320,431 | 28,413,991 | 0.96 | lost |
| `strcmp/67108864/unaligned` | 6,459,995 | 6,009,195 | 24,433,506 | 48,904,530 | 0.93 | lost |
| `strcpy/67108864/unaligned` | 10,571,840 | 7,156,332 | 28,877,460 | 10,113,349 | 0.68 | lost |
| `memcpy/mixed` | 5.65 | 3.5 | 22.9 | 3.89 | 0.62 | lost |
| `memset/mixed` | 5.54 | 2.24 | 4.32 | 4.16 | 0.40 | lost |
| `strlen/mixed` | 2.57 | 1.67 | 5.82 | 2.47 | 0.65 | lost |
| `strcmp/mixed` | 5.12 | 2.47 | 7.55 | 9.62 | 0.48 | lost |
| `strstr/70/found` | 24.4 | 10.4 | 9.67 | 29 | 0.40 | lost |
| `strstr/64K/missing` | 6,177 | 10,203 | 23,424 | 54,823 | 1.65 |  |
| `strstr/20K/hostile` | 21,409 | 100,752 | 34,102 | 700,347 | 1.59 |  |

## strings, avx2: 41 won, 200 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `memcpy/1/aligned` | 4 | 2 | 0.50 | lost |
| `memmove/1/aligned` | 4.16 | 2 | 0.48 | lost |
| `memset/1/aligned` | 3.75 | 1.67 | 0.44 | lost |
| `memcmp/1/aligned` | 3.08 | 2.06 | 0.67 | lost |
| `memchr/1/aligned` | 3.05 | 2 | 0.66 | lost |
| `strlen/1/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/1/aligned` | 3.33 | 2 | 0.60 | lost |
| `strcmp/1/aligned` | 4.67 | 2.33 | 0.50 | lost |
| `strcpy/1/aligned` | 5.66 | 2.33 | 0.41 | lost |
| `memcpy/8/aligned` | 3.67 | 2 | 0.55 | lost |
| `memmove/8/aligned` | 6.43 | 6.33 | 0.98 | lost |
| `memset/8/aligned` | 3 | 2 | 0.67 | lost |
| `memcmp/8/aligned` | 3.33 | 1.67 | 0.50 | lost |
| `memchr/8/aligned` | 3 | 2.05 | 0.68 | lost |
| `strlen/8/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/8/aligned` | 3.33 | 2.1 | 0.63 | lost |
| `strcmp/8/aligned` | 4.67 | 2.46 | 0.53 | lost |
| `strcpy/8/aligned` | 5 | 2 | 0.40 | lost |
| `memcpy/16/aligned` | 3.09 | 2 | 0.65 | lost |
| `memmove/16/aligned` | 7 | 7 | 1.00 |  |
| `memset/16/aligned` | 3 | 2 | 0.67 | lost |
| `memcmp/16/aligned` | 2.97 | 1.67 | 0.56 | lost |
| `memchr/16/aligned` | 3 | 2.21 | 0.74 | lost |
| `strlen/16/aligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/16/aligned` | 3.39 | 2.07 | 0.61 | lost |
| `strcmp/16/aligned` | 4.67 | 2.33 | 0.50 | lost |
| `strcpy/16/aligned` | 4.67 | 2 | 0.43 | lost |
| `memcpy/31/aligned` | 3.33 | 2 | 0.60 | lost |
| `memmove/31/aligned` | 7 | 7 | 1.00 |  |
| `memset/31/aligned` | 3 | 2 | 0.67 | lost |
| `memcmp/31/aligned` | 2.73 | 1.71 | 0.63 | lost |
| `memchr/31/aligned` | 3 | 2.06 | 0.69 | lost |
| `strlen/31/aligned` | 2 | 1.82 | 0.91 | lost |
| `strchr/31/aligned` | 3.41 | 2.44 | 0.72 | lost |
| `strcmp/31/aligned` | 4.67 | 2.69 | 0.58 | lost |
| `strcpy/31/aligned` | 4.67 | 2 | 0.43 | lost |
| `memcpy/64/aligned` | 3.33 | 1.72 | 0.51 | lost |
| `memmove/64/aligned` | 3 | 1.67 | 0.56 | lost |
| `memset/64/aligned` | 3.33 | 1.83 | 0.55 | lost |
| `memcmp/64/aligned` | 3.33 | 3.4 | 1.02 |  |
| `memchr/64/aligned` | 3.67 | 3.89 | 1.06 |  |
| `strlen/64/aligned` | 3.67 | 2.02 | 0.55 | lost |
| `strchr/64/aligned` | 4 | 3.39 | 0.85 | lost |
| `strcmp/64/aligned` | 8.55 | 3.78 | 0.44 | lost |
| `strcpy/64/aligned` | 6.67 | 3.97 | 0.60 | lost |
| `memcpy/100/aligned` | 4 | 2.38 | 0.60 | lost |
| `memmove/100/aligned` | 6.83 | 7.08 | 1.04 |  |
| `memset/100/aligned` | 3.33 | 2.06 | 0.62 | lost |
| `memcmp/100/aligned` | 5 | 2.73 | 0.55 | lost |
| `memchr/100/aligned` | 5 | 4.65 | 0.93 | lost |
| `strlen/100/aligned` | 4.33 | 2.73 | 0.63 | lost |
| `strchr/100/aligned` | 4.33 | 3.06 | 0.71 | lost |
| `strcmp/100/aligned` | 9.67 | 3 | 0.31 | lost |
| `strcpy/100/aligned` | 7.67 | 2.62 | 0.34 | lost |
| `memcpy/256/aligned` | 4.33 | 3.02 | 0.70 | lost |
| `memmove/256/aligned` | 4 | 3.02 | 0.76 | lost |
| `memset/256/aligned` | 4.67 | 3 | 0.64 | lost |
| `memcmp/256/aligned` | 5.8 | 3.33 | 0.58 | lost |
| `memchr/256/aligned` | 8 | 4.74 | 0.59 | lost |
| `strlen/256/aligned` | 7.19 | 5.5 | 0.77 | lost |
| `strchr/256/aligned` | 6 | 5.67 | 0.94 | lost |
| `strcmp/256/aligned` | 14.8 | 6.33 | 0.43 | lost |
| `strcpy/256/aligned` | 10.3 | 5.28 | 0.51 | lost |
| `memcpy/1000/aligned` | 14.9 | 11.8 | 0.79 | lost |
| `memmove/1000/aligned` | 20.7 | 11.8 | 0.57 | lost |
| `memset/1000/aligned` | 11.4 | 11.1 | 0.97 | lost |
| `memcmp/1000/aligned` | 14.9 | 12.7 | 0.85 | lost |
| `memchr/1000/aligned` | 19.8 | 10 | 0.50 | lost |
| `strlen/1000/aligned` | 12.7 | 10.1 | 0.80 | lost |
| `strchr/1000/aligned` | 24.7 | 11.5 | 0.47 | lost |
| `strcmp/1000/aligned` | 26.9 | 13.4 | 0.50 | lost |
| `strcpy/1000/aligned` | 18.5 | 13.6 | 0.74 | lost |
| `memcpy/4096/aligned` | 55.4 | 43.3 | 0.78 | lost |
| `memmove/4096/aligned` | 49.9 | 44.3 | 0.89 | lost |
| `memset/4096/aligned` | 53.5 | 43 | 0.80 | lost |
| `memcmp/4096/aligned` | 66.3 | 46.8 | 0.71 | lost |
| `memchr/4096/aligned` | 33.8 | 30 | 0.89 | lost |
| `strlen/4096/aligned` | 28.6 | 26.5 | 0.93 | lost |
| `strchr/4096/aligned` | 81.1 | 37.3 | 0.46 | lost |
| `strcmp/4096/aligned` | 85.2 | 53.9 | 0.63 | lost |
| `strcpy/4096/aligned` | 89.3 | 55.7 | 0.62 | lost |
| `memcpy/65536/aligned` | 1,444 | 1,420 | 0.98 | lost |
| `memmove/65536/aligned` | 722 | 696 | 0.96 | lost |
| `memset/65536/aligned` | 725 | 733 | 1.01 |  |
| `memcmp/65536/aligned` | 1,430 | 1,445 | 1.01 |  |
| `memchr/65536/aligned` | 731 | 709 | 0.97 | lost |
| `strlen/65536/aligned` | 748 | 734 | 0.98 | lost |
| `strchr/65536/aligned` | 1,376 | 750 | 0.55 | lost |
| `strcmp/65536/aligned` | 1,496 | 1,494 | 1.00 | lost |
| `strcpy/65536/aligned` | 2,290 | 1,575 | 0.69 | lost |
| `memcpy/1048576/aligned` | 27,743 | 27,865 | 1.00 |  |
| `memmove/1048576/aligned` | 14,327 | 15,568 | 1.09 |  |
| `memset/1048576/aligned` | 15,848 | 17,468 | 1.10 |  |
| `memcmp/1048576/aligned` | 28,871 | 29,350 | 1.02 |  |
| `memchr/1048576/aligned` | 15,234 | 16,350 | 1.07 |  |
| `strlen/1048576/aligned` | 15,277 | 15,220 | 1.00 | lost |
| `strchr/1048576/aligned` | 23,456 | 19,949 | 0.85 | lost |
| `strcmp/1048576/aligned` | 29,806 | 29,973 | 1.01 |  |
| `strcpy/1048576/aligned` | 45,646 | 31,378 | 0.69 | lost |
| `memcpy/16777216/aligned` | 1,788,665 | 1,531,035 | 0.86 | lost |
| `memmove/16777216/aligned` | 715,779 | 866,497 | 1.21 |  |
| `memset/16777216/aligned` | 590,518 | 756,448 | 1.28 |  |
| `memcmp/16777216/aligned` | 1,393,576 | 1,328,066 | 0.95 | lost |
| `memchr/16777216/aligned` | 612,819 | 619,049 | 1.01 |  |
| `strlen/16777216/aligned` | 533,279 | 561,719 | 1.05 |  |
| `strchr/16777216/aligned` | 622,178 | 561,928 | 0.90 | lost |
| `strcmp/16777216/aligned` | 1,372,956 | 1,409,957 | 1.03 |  |
| `strcpy/16777216/aligned` | 2,447,033 | 1,659,624 | 0.68 | lost |
| `memcpy/67108864/aligned` | 6,450,121 | 6,145,451 | 0.95 | lost |
| `memmove/67108864/aligned` | 5,361,164 | 4,985,181 | 0.93 | lost |
| `memset/67108864/aligned` | 3,952,609 | 3,257,419 | 0.82 | lost |
| `memcmp/67108864/aligned` | 6,500,920 | 6,494,694 | 1.00 | lost |
| `memchr/67108864/aligned` | 3,752,459 | 3,825,841 | 1.02 |  |
| `strlen/67108864/aligned` | 3,723,130 | 3,924,168 | 1.05 |  |
| `strchr/67108864/aligned` | 3,266,691 | 3,564,809 | 1.09 |  |
| `strcmp/67108864/aligned` | 6,237,572 | 6,396,710 | 1.03 |  |
| `strcpy/67108864/aligned` | 9,851,390 | 7,132,178 | 0.72 | lost |
| `memcpy/1/unaligned` | 4 | 2 | 0.50 | lost |
| `memmove/1/unaligned` | 4.33 | 2 | 0.46 | lost |
| `memset/1/unaligned` | 3.67 | 1.67 | 0.45 | lost |
| `memcmp/1/unaligned` | 3 | 2 | 0.67 | lost |
| `memchr/1/unaligned` | 3.05 | 2 | 0.66 | lost |
| `strlen/1/unaligned` | 2 | 1.67 | 0.83 | lost |
| `strchr/1/unaligned` | 3.33 | 2.25 | 0.67 | lost |
| `strcmp/1/unaligned` | 4.82 | 2.38 | 0.49 | lost |
| `strcpy/1/unaligned` | 5.33 | 2.33 | 0.44 | lost |
| `memcpy/8/unaligned` | 3.99 | 2 | 0.50 | lost |
| `memmove/8/unaligned` | 6.49 | 6.33 | 0.98 | lost |
| `memset/8/unaligned` | 3.02 | 2 | 0.66 | lost |
| `memcmp/8/unaligned` | 3.36 | 1.71 | 0.51 | lost |
| `memchr/8/unaligned` | 3.02 | 2.06 | 0.68 | lost |
| `strlen/8/unaligned` | 2.02 | 1.67 | 0.83 | lost |
| `strchr/8/unaligned` | 3.39 | 2 | 0.59 | lost |
| `strcmp/8/unaligned` | 4.67 | 2.48 | 0.53 | lost |
| `strcpy/8/unaligned` | 5.08 | 2.1 | 0.41 | lost |
| `memcpy/16/unaligned` | 3 | 2 | 0.67 | lost |
| `memmove/16/unaligned` | 7 | 7 | 1.00 |  |
| `memset/16/unaligned` | 3 | 2 | 0.67 | lost |
| `memcmp/16/unaligned` | 2.99 | 1.74 | 0.58 | lost |
| `memchr/16/unaligned` | 3 | 2.38 | 0.79 | lost |
| `strlen/16/unaligned` | 2.06 | 1.67 | 0.81 | lost |
| `strchr/16/unaligned` | 3.33 | 2.05 | 0.62 | lost |
| `strcmp/16/unaligned` | 4.67 | 2.38 | 0.51 | lost |
| `strcpy/16/unaligned` | 4.75 | 2 | 0.42 | lost |
| `memcpy/31/unaligned` | 3.26 | 2 | 0.61 | lost |
| `memmove/31/unaligned` | 7 | 7 | 1.00 |  |
| `memset/31/unaligned` | 3 | 2 | 0.67 | lost |
| `memcmp/31/unaligned` | 2.77 | 1.67 | 0.60 | lost |
| `memchr/31/unaligned` | 3.67 | 2.42 | 0.66 | lost |
| `strlen/31/unaligned` | 2.67 | 1.67 | 0.63 | lost |
| `strchr/31/unaligned` | 3.67 | 2 | 0.55 | lost |
| `strcmp/31/unaligned` | 4.67 | 2.33 | 0.50 | lost |
| `strcpy/31/unaligned` | 5.33 | 2 | 0.38 | lost |
| `memcpy/64/unaligned` | 3.33 | 1.67 | 0.50 | lost |
| `memmove/64/unaligned` | 3.03 | 1.7 | 0.56 | lost |
| `memset/64/unaligned` | 3.33 | 1.67 | 0.50 | lost |
| `memcmp/64/unaligned` | 3.33 | 2.1 | 0.63 | lost |
| `memchr/64/unaligned` | 4.33 | 2.67 | 0.62 | lost |
| `strlen/64/unaligned` | 3.67 | 2.03 | 0.55 | lost |
| `strchr/64/unaligned` | 4 | 3 | 0.75 | lost |
| `strcmp/64/unaligned` | 8 | 3.33 | 0.42 | lost |
| `strcpy/64/unaligned` | 6.67 | 2.33 | 0.35 | lost |
| `memcpy/100/unaligned` | 3.7 | 2.42 | 0.65 | lost |
| `memmove/100/unaligned` | 6.91 | 7.17 | 1.04 |  |
| `memset/100/unaligned` | 3.33 | 2.48 | 0.74 | lost |
| `memcmp/100/unaligned` | 5 | 2.73 | 0.55 | lost |
| `memchr/100/unaligned` | 5 | 3.19 | 0.64 | lost |
| `strlen/100/unaligned` | 4.33 | 2.64 | 0.61 | lost |
| `strchr/100/unaligned` | 4.33 | 3 | 0.69 | lost |
| `strcmp/100/unaligned` | 9.83 | 3 | 0.31 | lost |
| `strcpy/100/unaligned` | 7.06 | 2.53 | 0.36 | lost |
| `memcpy/256/unaligned` | 5.04 | 4.75 | 0.94 | lost |
| `memmove/256/unaligned` | 5.04 | 4.8 | 0.95 | lost |
| `memset/256/unaligned` | 4.71 | 3.42 | 0.73 | lost |
| `memcmp/256/unaligned` | 5.84 | 4.62 | 0.79 | lost |
| `memchr/256/unaligned` | 6.08 | 5.2 | 0.86 | lost |
| `strlen/256/unaligned` | 7.2 | 5.5 | 0.76 | lost |
| `strchr/256/unaligned` | 6 | 5.67 | 0.94 | lost |
| `strcmp/256/unaligned` | 14.8 | 6.49 | 0.44 | lost |
| `strcpy/256/unaligned` | 9.79 | 5.71 | 0.58 | lost |
| `memcpy/1000/unaligned` | 13.2 | 13.4 | 1.02 |  |
| `memmove/1000/unaligned` | 21.7 | 12 | 0.55 | lost |
| `memset/1000/unaligned` | 12.1 | 11 | 0.91 | lost |
| `memcmp/1000/unaligned` | 18.1 | 15.6 | 0.86 | lost |
| `memchr/1000/unaligned` | 13.2 | 10.2 | 0.77 | lost |
| `strlen/1000/unaligned` | 11.1 | 10.1 | 0.91 | lost |
| `strchr/1000/unaligned` | 19.7 | 11.6 | 0.59 | lost |
| `strcmp/1000/unaligned` | 26.1 | 15.9 | 0.61 | lost |
| `strcpy/1000/unaligned` | 19.3 | 14.1 | 0.73 | lost |
| `memcpy/4096/unaligned` | 53.9 | 64.3 | 1.19 |  |
| `memmove/4096/unaligned` | 97.3 | 44.5 | 0.46 | lost |
| `memset/4096/unaligned` | 48.1 | 55.7 | 1.16 |  |
| `memcmp/4096/unaligned` | 71.7 | 58.7 | 0.82 | lost |
| `memchr/4096/unaligned` | 32.4 | 25.6 | 0.79 | lost |
| `strlen/4096/unaligned` | 28.2 | 27 | 0.96 | lost |
| `strchr/4096/unaligned` | 79.1 | 56.6 | 0.72 | lost |
| `strcmp/4096/unaligned` | 112 | 73.7 | 0.66 | lost |
| `strcpy/4096/unaligned` | 87.3 | 89.7 | 1.03 |  |
| `memcpy/65536/unaligned` | 1,557 | 1,536 | 0.99 | lost |
| `memmove/65536/unaligned` | 1,568 | 819 | 0.52 | lost |
| `memset/65536/unaligned` | 707 | 743 | 1.05 |  |
| `memcmp/65536/unaligned` | 1,402 | 1,495 | 1.07 |  |
| `memchr/65536/unaligned` | 721 | 703 | 0.98 | lost |
| `strlen/65536/unaligned` | 743 | 738 | 0.99 | lost |
| `strchr/65536/unaligned` | 1,364 | 790 | 0.58 | lost |
| `strcmp/65536/unaligned` | 1,927 | 1,688 | 0.88 | lost |
| `strcpy/65536/unaligned` | 2,349 | 1,825 | 0.78 | lost |
| `memcpy/1048576/unaligned` | 30,820 | 30,695 | 1.00 | lost |
| `memmove/1048576/unaligned` | 27,233 | 17,004 | 0.62 | lost |
| `memset/1048576/unaligned` | 15,493 | 16,937 | 1.09 |  |
| `memcmp/1048576/unaligned` | 32,592 | 29,078 | 0.89 | lost |
| `memchr/1048576/unaligned` | 14,904 | 15,306 | 1.03 |  |
| `strlen/1048576/unaligned` | 15,067 | 15,266 | 1.01 |  |
| `strchr/1048576/unaligned` | 23,429 | 17,613 | 0.75 | lost |
| `strcmp/1048576/unaligned` | 36,822 | 31,763 | 0.86 | lost |
| `strcpy/1048576/unaligned` | 47,582 | 32,686 | 0.69 | lost |
| `memcpy/16777216/unaligned` | 1,907,553 | 1,386,676 | 0.73 | lost |
| `memmove/16777216/unaligned` | 811,138 | 781,938 | 0.96 | lost |
| `memset/16777216/unaligned` | 678,188 | 758,008 | 1.12 |  |
| `memcmp/16777216/unaligned` | 1,376,366 | 1,347,707 | 0.98 | lost |
| `memchr/16777216/unaligned` | 710,538 | 654,598 | 0.92 | lost |
| `strlen/16777216/unaligned` | 673,758 | 586,208 | 0.87 | lost |
| `strchr/16777216/unaligned` | 652,369 | 584,229 | 0.90 | lost |
| `strcmp/16777216/unaligned` | 1,361,965 | 1,315,816 | 0.97 | lost |
| `strcpy/16777216/unaligned` | 2,715,432 | 1,643,565 | 0.61 | lost |
| `memcpy/67108864/unaligned` | 6,707,302 | 6,245,491 | 0.93 | lost |
| `memmove/67108864/unaligned` | 5,275,234 | 4,926,518 | 0.93 | lost |
| `memset/67108864/unaligned` | 3,877,639 | 3,215,282 | 0.83 | lost |
| `memcmp/67108864/unaligned` | 6,309,351 | 6,232,724 | 0.99 | lost |
| `memchr/67108864/unaligned` | 3,709,420 | 3,712,101 | 1.00 |  |
| `strlen/67108864/unaligned` | 3,780,799 | 3,822,890 | 1.01 |  |
| `strchr/67108864/unaligned` | 3,315,451 | 3,529,300 | 1.06 |  |
| `strcmp/67108864/unaligned` | 6,146,223 | 6,248,515 | 1.02 |  |
| `strcpy/67108864/unaligned` | 10,319,112 | 7,328,049 | 0.71 | lost |
| `memcpy/mixed` | 5.27 | 3.28 | 0.62 | lost |
| `memset/mixed` | 5.22 | 3.38 | 0.65 | lost |
| `strlen/mixed` | 2 | 1.67 | 0.83 | lost |
| `strcmp/mixed` | 4.97 | 2.54 | 0.51 | lost |
| `strstr/70/found` | 14.3 | 11 | 0.77 | lost |
| `strstr/64K/missing` | 4,416 | 9,898 | 2.24 |  |
| `strstr/20K/hostile` | 20,664 | 100,380 | 4.86 |  |

## strings, plain: 70 won, 171 lost

| row | blibc | glibc | x | |
|---|--:|--:|--:|---|
| `memcpy/1/aligned` | 4 | 2.04 | 0.51 | lost |
| `memmove/1/aligned` | 4 | 2 | 0.50 | lost |
| `memset/1/aligned` | 3.67 | 1.72 | 0.47 | lost |
| `memcmp/1/aligned` | 3 | 2.75 | 0.92 | lost |
| `memchr/1/aligned` | 2.5 | 3.29 | 1.32 |  |
| `strlen/1/aligned` | 2 | 2.08 | 1.04 |  |
| `strchr/1/aligned` | 2.67 | 2.35 | 0.88 | lost |
| `strcmp/1/aligned` | 3.33 | 3.08 | 0.92 | lost |
| `strcpy/1/aligned` | 3.33 | 2.45 | 0.74 | lost |
| `memcpy/8/aligned` | 3.67 | 2.65 | 0.72 | lost |
| `memmove/8/aligned` | 6.33 | 6.36 | 1.00 |  |
| `memset/8/aligned` | 2.33 | 2.07 | 0.89 | lost |
| `memcmp/8/aligned` | 3 | 2.06 | 0.69 | lost |
| `memchr/8/aligned` | 2.5 | 2.64 | 1.06 |  |
| `strlen/8/aligned` | 2.03 | 2.15 | 1.06 |  |
| `strchr/8/aligned` | 2.67 | 2.55 | 0.95 | lost |
| `strcmp/8/aligned` | 3.33 | 3.08 | 0.92 | lost |
| `strcpy/8/aligned` | 3 | 2.37 | 0.79 | lost |
| `memcpy/16/aligned` | 3.77 | 2.03 | 0.54 | lost |
| `memmove/16/aligned` | 7.17 | 7.04 | 0.98 | lost |
| `memset/16/aligned` | 2 | 1.82 | 0.91 | lost |
| `memcmp/16/aligned` | 3 | 2.22 | 0.74 | lost |
| `memchr/16/aligned` | 3.9 | 2.59 | 0.66 | lost |
| `strlen/16/aligned` | 3.16 | 2.88 | 0.91 | lost |
| `strchr/16/aligned` | 3.91 | 3.68 | 0.94 | lost |
| `strcmp/16/aligned` | 5.47 | 3.96 | 0.72 | lost |
| `strcpy/16/aligned` | 4.72 | 3.55 | 0.75 | lost |
| `memcpy/31/aligned` | 3.81 | 2.09 | 0.55 | lost |
| `memmove/31/aligned` | 7.12 | 7.19 | 1.01 |  |
| `memset/31/aligned` | 2 | 1.71 | 0.85 | lost |
| `memcmp/31/aligned` | 3.33 | 3.51 | 1.05 |  |
| `memchr/31/aligned` | 3 | 3.76 | 1.25 |  |
| `strlen/31/aligned` | 2.15 | 3.97 | 1.84 |  |
| `strchr/31/aligned` | 3 | 5.37 | 1.79 |  |
| `strcmp/31/aligned` | 4 | 3.46 | 0.86 | lost |
| `strcpy/31/aligned` | 4.47 | 4.96 | 1.11 |  |
| `memcpy/64/aligned` | 5.96 | 1.73 | 0.29 | lost |
| `memmove/64/aligned` | 5.77 | 1.68 | 0.29 | lost |
| `memset/64/aligned` | 3.47 | 2 | 0.58 | lost |
| `memcmp/64/aligned` | 5 | 2.35 | 0.47 | lost |
| `memchr/64/aligned` | 4.02 | 3.06 | 0.76 | lost |
| `strlen/64/aligned` | 3.56 | 4.68 | 1.31 |  |
| `strchr/64/aligned` | 4.33 | 5.57 | 1.28 |  |
| `strcmp/64/aligned` | 7 | 6.25 | 0.89 | lost |
| `strcpy/64/aligned` | 7.67 | 6.81 | 0.89 | lost |
| `memcpy/100/aligned` | 7.33 | 2.62 | 0.36 | lost |
| `memmove/100/aligned` | 8.39 | 6.93 | 0.83 | lost |
| `memset/100/aligned` | 4 | 2.67 | 0.67 | lost |
| `memcmp/100/aligned` | 6.56 | 3.33 | 0.51 | lost |
| `memchr/100/aligned` | 5.8 | 3.7 | 0.64 | lost |
| `strlen/100/aligned` | 4.88 | 5.72 | 1.17 |  |
| `strchr/100/aligned` | 5.17 | 5.99 | 1.16 |  |
| `strcmp/100/aligned` | 9 | 8.71 | 0.97 | lost |
| `strcpy/100/aligned` | 10.3 | 10.4 | 1.01 |  |
| `memcpy/256/aligned` | 13.3 | 3.31 | 0.25 | lost |
| `memmove/256/aligned` | 6.33 | 3.03 | 0.48 | lost |
| `memset/256/aligned` | 7.33 | 5.45 | 0.74 | lost |
| `memcmp/256/aligned` | 13.6 | 6.05 | 0.45 | lost |
| `memchr/256/aligned` | 12.3 | 7.73 | 0.63 | lost |
| `strlen/256/aligned` | 11.3 | 8.29 | 0.74 | lost |
| `strchr/256/aligned` | 10.6 | 9.48 | 0.90 | lost |
| `strcmp/256/aligned` | 21.1 | 18.3 | 0.87 | lost |
| `strcpy/256/aligned` | 23.7 | 23.2 | 0.98 | lost |
| `memcpy/1000/aligned` | 51 | 11.8 | 0.23 | lost |
| `memmove/1000/aligned` | 31.4 | 11.7 | 0.37 | lost |
| `memset/1000/aligned` | 23.7 | 21.7 | 0.92 | lost |
| `memcmp/1000/aligned` | 49 | 22.1 | 0.45 | lost |
| `memchr/1000/aligned` | 45.3 | 17.7 | 0.39 | lost |
| `strlen/1000/aligned` | 37.8 | 14.1 | 0.37 | lost |
| `strchr/1000/aligned` | 38.6 | 24.1 | 0.63 | lost |
| `strcmp/1000/aligned` | 82.3 | 64 | 0.78 | lost |
| `strcpy/1000/aligned` | 87 | 88.5 | 1.02 |  |
| `memcpy/4096/aligned` | 175 | 43.3 | 0.25 | lost |
| `memmove/4096/aligned` | 85.3 | 44.3 | 0.52 | lost |
| `memset/4096/aligned` | 88.3 | 85.3 | 0.97 | lost |
| `memcmp/4096/aligned` | 212 | 86.7 | 0.41 | lost |
| `memchr/4096/aligned` | 185 | 66.6 | 0.36 | lost |
| `strlen/4096/aligned` | 157 | 47 | 0.30 | lost |
| `strchr/4096/aligned` | 158 | 109 | 0.69 | lost |
| `strcmp/4096/aligned` | 330 | 260 | 0.79 | lost |
| `strcpy/4096/aligned` | 347 | 391 | 1.13 |  |
| `memcpy/65536/aligned` | 2,764 | 1,443 | 0.52 | lost |
| `memmove/65536/aligned` | 1,367 | 753 | 0.55 | lost |
| `memset/65536/aligned` | 1,394 | 1,435 | 1.03 |  |
| `memcmp/65536/aligned` | 3,317 | 1,747 | 0.53 | lost |
| `memchr/65536/aligned` | 2,819 | 1,068 | 0.38 | lost |
| `strlen/65536/aligned` | 2,639 | 810 | 0.31 | lost |
| `strchr/65536/aligned` | 2,538 | 1,475 | 0.58 | lost |
| `strcmp/65536/aligned` | 5,047 | 4,413 | 0.87 | lost |
| `strcpy/65536/aligned` | 5,495 | 7,012 | 1.28 |  |
| `memcpy/1048576/aligned` | 43,965 | 28,492 | 0.65 | lost |
| `memmove/1048576/aligned` | 22,075 | 14,390 | 0.65 | lost |
| `memset/1048576/aligned` | 23,075 | 22,717 | 0.98 | lost |
| `memcmp/1048576/aligned` | 54,592 | 31,462 | 0.58 | lost |
| `memchr/1048576/aligned` | 45,784 | 24,200 | 0.53 | lost |
| `strlen/1048576/aligned` | 41,924 | 16,587 | 0.40 | lost |
| `strchr/1048576/aligned` | 41,409 | 27,049 | 0.65 | lost |
| `strcmp/1048576/aligned` | 82,725 | 72,180 | 0.87 | lost |
| `strcpy/1048576/aligned` | 94,008 | 131,404 | 1.40 |  |
| `memcpy/16777216/aligned` | 1,284,776 | 1,509,176 | 1.17 |  |
| `memmove/16777216/aligned` | 834,147 | 923,967 | 1.11 |  |
| `memset/16777216/aligned` | 653,998 | 773,657 | 1.18 |  |
| `memcmp/16777216/aligned` | 1,219,186 | 1,248,206 | 1.02 |  |
| `memchr/16777216/aligned` | 769,238 | 641,098 | 0.83 | lost |
| `strlen/16777216/aligned` | 711,087 | 534,479 | 0.75 | lost |
| `strchr/16777216/aligned` | 686,468 | 678,328 | 0.99 | lost |
| `strcmp/16777216/aligned` | 1,418,996 | 1,452,616 | 1.02 |  |
| `strcpy/16777216/aligned` | 2,093,875 | 1,953,695 | 0.93 | lost |
| `memcpy/67108864/aligned` | 5,628,774 | 6,307,831 | 1.12 |  |
| `memmove/67108864/aligned` | 3,985,439 | 4,783,493 | 1.20 |  |
| `memset/67108864/aligned` | 3,427,381 | 4,014,189 | 1.17 |  |
| `memcmp/67108864/aligned` | 5,308,486 | 6,110,531 | 1.15 |  |
| `memchr/67108864/aligned` | 3,324,381 | 3,540,300 | 1.06 |  |
| `strlen/67108864/aligned` | 3,113,881 | 3,309,471 | 1.06 |  |
| `strchr/67108864/aligned` | 3,210,361 | 3,353,041 | 1.04 |  |
| `strcmp/67108864/aligned` | 6,765,911 | 5,851,744 | 0.86 | lost |
| `strcpy/67108864/aligned` | 9,200,465 | 7,868,649 | 0.86 | lost |
| `memcpy/1/unaligned` | 4.27 | 2 | 0.47 | lost |
| `memmove/1/unaligned` | 4 | 2.17 | 0.54 | lost |
| `memset/1/unaligned` | 3.67 | 2.06 | 0.56 | lost |
| `memcmp/1/unaligned` | 3 | 2.46 | 0.82 | lost |
| `memchr/1/unaligned` | 2.5 | 2.39 | 0.95 | lost |
| `strlen/1/unaligned` | 2 | 2 | 1.00 |  |
| `strchr/1/unaligned` | 2.79 | 2 | 0.72 | lost |
| `strcmp/1/unaligned` | 3.89 | 2.83 | 0.73 | lost |
| `strcpy/1/unaligned` | 3.88 | 2.67 | 0.69 | lost |
| `memcpy/8/unaligned` | 3.66 | 2.05 | 0.56 | lost |
| `memmove/8/unaligned` | 6.33 | 6.44 | 1.02 |  |
| `memset/8/unaligned` | 2.33 | 2.03 | 0.87 | lost |
| `memcmp/8/unaligned` | 3 | 1.8 | 0.60 | lost |
| `memchr/8/unaligned` | 3.05 | 2.45 | 0.80 | lost |
| `strlen/8/unaligned` | 2 | 2.03 | 1.02 |  |
| `strchr/8/unaligned` | 3 | 2 | 0.67 | lost |
| `strcmp/8/unaligned` | 3.38 | 2.85 | 0.84 | lost |
| `strcpy/8/unaligned` | 3.33 | 3.67 | 1.10 |  |
| `memcpy/16/unaligned` | 3.74 | 2.02 | 0.54 | lost |
| `memmove/16/unaligned` | 7 | 7.02 | 1.00 |  |
| `memset/16/unaligned` | 2 | 1.74 | 0.87 | lost |
| `memcmp/16/unaligned` | 3.07 | 2 | 0.65 | lost |
| `memchr/16/unaligned` | 3.1 | 2.67 | 0.86 | lost |
| `strlen/16/unaligned` | 2 | 2.78 | 1.39 |  |
| `strchr/16/unaligned` | 3 | 3.45 | 1.15 |  |
| `strcmp/16/unaligned` | 4.08 | 4.14 | 1.01 |  |
| `strcpy/16/unaligned` | 3.33 | 4 | 1.20 |  |
| `memcpy/31/unaligned` | 3.67 | 2.67 | 0.73 | lost |
| `memmove/31/unaligned` | 7 | 7.07 | 1.01 |  |
| `memset/31/unaligned` | 2 | 1.73 | 0.87 | lost |
| `memcmp/31/unaligned` | 3.33 | 3.15 | 0.94 | lost |
| `memchr/31/unaligned` | 3.33 | 3.76 | 1.13 |  |
| `strlen/31/unaligned` | 2.36 | 3.62 | 1.53 |  |
| `strchr/31/unaligned` | 3.33 | 4.32 | 1.30 |  |
| `strcmp/31/unaligned` | 4 | 6.21 | 1.55 |  |
| `strcpy/31/unaligned` | 3.96 | 7.11 | 1.80 |  |
| `memcpy/64/unaligned` | 5.42 | 1.87 | 0.34 | lost |
| `memmove/64/unaligned` | 5 | 1.8 | 0.36 | lost |
| `memset/64/unaligned` | 3.33 | 2.06 | 0.62 | lost |
| `memcmp/64/unaligned` | 4.08 | 2.51 | 0.62 | lost |
| `memchr/64/unaligned` | 4.38 | 3.34 | 0.76 | lost |
| `strlen/64/unaligned` | 3.56 | 5.13 | 1.44 |  |
| `strchr/64/unaligned` | 4.41 | 5.8 | 1.32 |  |
| `strcmp/64/unaligned` | 7.17 | 9.42 | 1.31 |  |
| `strcpy/64/unaligned` | 7.67 | 10.1 | 1.32 |  |
| `memcpy/100/unaligned` | 7.33 | 2.64 | 0.36 | lost |
| `memmove/100/unaligned` | 10.1 | 6.9 | 0.68 | lost |
| `memset/100/unaligned` | 4 | 2.67 | 0.67 | lost |
| `memcmp/100/unaligned` | 6.59 | 3.8 | 0.58 | lost |
| `memchr/100/unaligned` | 6.59 | 4.41 | 0.67 | lost |
| `strlen/100/unaligned` | 5.61 | 4.91 | 0.88 | lost |
| `strchr/100/unaligned` | 5.67 | 5.62 | 0.99 | lost |
| `strcmp/100/unaligned` | 9 | 11 | 1.22 |  |
| `strcpy/100/unaligned` | 10.5 | 11.9 | 1.14 |  |
| `memcpy/256/unaligned` | 13.6 | 4.67 | 0.34 | lost |
| `memmove/256/unaligned` | 8.55 | 4.67 | 0.55 | lost |
| `memset/256/unaligned` | 7.46 | 6.67 | 0.89 | lost |
| `memcmp/256/unaligned` | 13.6 | 7.32 | 0.54 | lost |
| `memchr/256/unaligned` | 13 | 7.72 | 0.59 | lost |
| `strlen/256/unaligned` | 11.3 | 8.02 | 0.71 | lost |
| `strchr/256/unaligned` | 10.6 | 9.27 | 0.88 | lost |
| `strcmp/256/unaligned` | 21 | 22.4 | 1.07 |  |
| `strcpy/256/unaligned` | 23.7 | 25.2 | 1.07 |  |
| `memcpy/1000/unaligned` | 51 | 13 | 0.26 | lost |
| `memmove/1000/unaligned` | 32.2 | 12.2 | 0.38 | lost |
| `memset/1000/unaligned` | 24.3 | 21.6 | 0.89 | lost |
| `memcmp/1000/unaligned` | 48.6 | 25.2 | 0.52 | lost |
| `memchr/1000/unaligned` | 45.1 | 18.5 | 0.41 | lost |
| `strlen/1000/unaligned` | 38.5 | 14.7 | 0.38 | lost |
| `strchr/1000/unaligned` | 39.5 | 27.9 | 0.71 | lost |
| `strcmp/1000/unaligned` | 77.9 | 85.3 | 1.09 |  |
| `strcpy/1000/unaligned` | 87 | 91.1 | 1.05 |  |
| `memcpy/4096/unaligned` | 178 | 62.3 | 0.35 | lost |
| `memmove/4096/unaligned` | 139 | 49.3 | 0.35 | lost |
| `memset/4096/unaligned` | 108 | 97.6 | 0.91 | lost |
| `memcmp/4096/unaligned` | 211 | 120 | 0.57 | lost |
| `memchr/4096/unaligned` | 187 | 86.5 | 0.46 | lost |
| `strlen/4096/unaligned` | 157 | 57.1 | 0.36 | lost |
| `strchr/4096/unaligned` | 162 | 134 | 0.83 | lost |
| `strcmp/4096/unaligned` | 351 | 361 | 1.03 |  |
| `strcpy/4096/unaligned` | 395 | 382 | 0.97 | lost |
| `memcpy/65536/unaligned` | 2,797 | 1,586 | 0.57 | lost |
| `memmove/65536/unaligned` | 2,257 | 861 | 0.38 | lost |
| `memset/65536/unaligned` | 1,604 | 1,496 | 0.93 | lost |
| `memcmp/65536/unaligned` | 3,263 | 2,329 | 0.71 | lost |
| `memchr/65536/unaligned` | 2,807 | 1,337 | 0.48 | lost |
| `strlen/65536/unaligned` | 2,639 | 1,012 | 0.38 | lost |
| `strchr/65536/unaligned` | 2,575 | 1,524 | 0.59 | lost |
| `strcmp/65536/unaligned` | 5,369 | 5,435 | 1.01 |  |
| `strcpy/65536/unaligned` | 7,432 | 7,986 | 1.07 |  |
| `memcpy/1048576/unaligned` | 50,323 | 30,185 | 0.60 | lost |
| `memmove/1048576/unaligned` | 39,017 | 17,339 | 0.44 | lost |
| `memset/1048576/unaligned` | 28,372 | 23,008 | 0.81 | lost |
| `memcmp/1048576/unaligned` | 59,253 | 36,646 | 0.62 | lost |
| `memchr/1048576/unaligned` | 49,080 | 18,900 | 0.39 | lost |
| `strlen/1048576/unaligned` | 42,382 | 16,232 | 0.38 | lost |
| `strchr/1048576/unaligned` | 41,067 | 24,974 | 0.61 | lost |
| `strcmp/1048576/unaligned` | 94,950 | 86,697 | 0.91 | lost |
| `strcpy/1048576/unaligned` | 94,337 | 122,997 | 1.30 |  |
| `memcpy/16777216/unaligned` | 1,239,097 | 1,461,175 | 1.18 |  |
| `memmove/16777216/unaligned` | 675,198 | 858,857 | 1.27 |  |
| `memset/16777216/unaligned` | 494,288 | 777,357 | 1.57 |  |
| `memcmp/16777216/unaligned` | 1,158,727 | 1,260,575 | 1.09 |  |
| `memchr/16777216/unaligned` | 758,827 | 625,478 | 0.82 | lost |
| `strlen/16777216/unaligned` | 707,648 | 557,708 | 0.79 | lost |
| `strchr/16777216/unaligned` | 699,408 | 670,198 | 0.96 | lost |
| `strcmp/16777216/unaligned` | 1,492,885 | 1,422,337 | 0.95 | lost |
| `strcpy/16777216/unaligned` | 1,998,535 | 1,945,163 | 0.97 | lost |
| `memcpy/67108864/unaligned` | 6,019,934 | 6,123,523 | 1.02 |  |
| `memmove/67108864/unaligned` | 4,072,159 | 4,763,877 | 1.17 |  |
| `memset/67108864/unaligned` | 3,825,029 | 2,485,053 | 0.65 | lost |
| `memcmp/67108864/unaligned` | 5,687,725 | 5,147,706 | 0.91 | lost |
| `memchr/67108864/unaligned` | 3,536,970 | 3,077,812 | 0.87 | lost |
| `strlen/67108864/unaligned` | 3,441,231 | 2,893,692 | 0.84 | lost |
| `strchr/67108864/unaligned` | 3,536,841 | 2,972,142 | 0.84 | lost |
| `strcmp/67108864/unaligned` | 6,408,894 | 6,164,343 | 0.96 | lost |
| `strcpy/67108864/unaligned` | 9,686,953 | 8,155,845 | 0.84 | lost |
| `memcpy/mixed` | 6.15 | 3.48 | 0.57 | lost |
| `memset/mixed` | 4.81 | 3.49 | 0.73 | lost |
| `strlen/mixed` | 2.65 | 2.81 | 1.06 |  |
| `strcmp/mixed` | 3.51 | 3.23 | 0.92 | lost |
| `strstr/70/found` | 23.3 | 12 | 0.51 | lost |
| `strstr/64K/missing` | 79,960 | 10,475 | 0.13 | lost |
| `strstr/20K/hostile` | 20,913 | 100,630 | 4.81 |  |

## numbers: 13 won, 35 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `snprintf/%d` | 40 | 33.8 | 73.7 | 33.8 | 0.84 | lost |
| `snprintf/%5u|%-8x` | 91.2 | 68.4 | 155 | 71.9 | 0.75 | lost |
| `snprintf/%s:%d: %s` | 99.9 | 71 | 191 | 71.3 | 0.71 | lost |
| `snprintf/%.2f` | 118 | 167 | 224 | 161 | 1.36 |  |
| `snprintf/%g` | 134 | 169 | 233 | 175 | 1.26 |  |
| `snprintf/%.17g` | 146 | 280 | 259 | 281 | 1.77 |  |
| `snprintf/%e/big` | 594 | 392 | 692 | 400 | 0.66 | lost |
| `snprintf/%f/tiny` | 2,126 | 201 | 446 | 217 | 0.09 | lost |
| `snprintf/%Lf` | 134 | 215 | 249 | 204 | 1.53 |  |
| `strtod/short` | 72.1 | 49.3 | 215 | 24.8 | 0.34 | lost |
| `strtod/17` | 138 | 86 | 204 | 48.7 | 0.35 | lost |
| `strtod/exponents` | 987 | 124 | 1,229 | 61.3 | 0.06 | lost |
| `strtod/halfway` | 203 | 83.7 | 496 | 4,716 | 0.41 | lost |
| `strtol/10` | 19.5 | 16.8 | 13.9 | 15.8 | 0.71 | lost |
| `strtoul/16` | 19.9 | 15 | 13.2 | 21 | 0.66 | lost |
| `sscanf/%d %s %f` | 212 | 144 | 370 | 145 | 0.68 | lost |
| `qsort/ints` | 11,365,239 | 10,577,348 | 67,436,267 | 4,026,965 | 0.35 | lost |
| `qsort/100` | 2,466 | 2,303 | 23,979 | 1,791 | 0.73 | lost |
| `qsort/sorted` | 404 | 1,216 | 1,535 | 1,674 | 3.01 |  |
| `qsort/strings` | 659,277 | 696,177 | 2,677,933 | 414,958 | 0.63 | lost |
| `exp` | 4.84 | 5 | 4.49 |  | 0.93 | lost |
| `log` | 5.27 | 4.46 | 5.77 |  | 0.85 | lost |
| `pow` | 23.4 | 12.5 | 16.4 |  | 0.53 | lost |
| `sin` | 9.7 | 13.1 | 9.47 |  | 0.98 | lost |
| `sin/large` | 140 | 106 | 107 | 19.8 | 0.14 | lost |
| `atan2` | 12.3 | 16 | 11.1 |  | 0.91 | lost |
| `fputs/line` | 14.1 | 20.8 | 79.4 |  | 1.47 |  |
| `putc_unlocked` | 0.769 | 0.936 | 3.54 |  | 1.22 |  |
| `fgets/line` | 13.3 | 19.7 | 57.2 |  | 1.48 |  |
| `getline` | 17.1 | 17.4 | 48.3 |  | 1.02 |  |
| `getc` | 3.43 | 2.17 | 3.21 |  | 0.63 | lost |
| `fread/4K` | 411 | 667 | 1,149 |  | 1.62 |  |
| `fprintf/%d %s` | 77.2 | 55.9 | 131 |  | 0.72 | lost |
| `fwrite/100` | 12 | 27.6 | 79 |  | 2.30 |  |
| `regexec/short/0` | 517 | 88.9 | 336 |  | 0.17 | lost |
| `regexec/20K/0` | 624 | 208 | 317 |  | 0.33 | lost |
| `regexec/short/1` | 2,247 | 981 | 1,336 |  | 0.44 | lost |
| `regexec/20K/1` | 561,669 | 65,192 | 322,709 |  | 0.12 | lost |
| `regexec/short/2` | 190 | 73.9 | 871 |  | 0.39 | lost |
| `regexec/20K/2` | 301 | 196 | 120,090 |  | 0.65 | lost |
| `regexec/short/3` | 198 | 113 | 1,271 |  | 0.57 | lost |
| `regexec/20K/3` | 32,275 | 20,778 | 230,980 |  | 0.64 | lost |
| `regcomp` | 181 | 6,844 | 20,473 |  | 37.88 |  |
| `localtime_r` | 66.7 | 35 | 161 |  | 0.53 | lost |
| `mktime` | 95.5 | 1,597 | 321 |  | 3.36 |  |
| `strftime` | 141 | 65.2 | 608 |  | 0.46 | lost |
| `clock_gettime` | 28.3 | 28 | 28.3 |  | 0.99 | lost |
| `getenv/missing` | 31 | 30.9 | 156 |  | 1.00 | lost |

## threads: 2 won, 6 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `pthread_create+join` | 48,706 | 69,984 | 93,240 | 1.44 |  |
| `mutex/alone` | 6.09 | 7.31 | 5.99 | 0.98 | lost |
| `rwlock/read` | 5.59 | 7.38 | 9.33 | 1.32 |  |
| `sem/alone` | 8.54 | 6.55 | 12.7 | 0.77 | lost |
| `mutex/contended/few` | 62.7 | 21.4 | 116 | 0.34 | lost |
| `mutex/contended/many` | 53.5 | 42.2 | 202 | 0.79 | lost |
| `cond/pingpong` | 16,873 | 13,692 | 20,933 | 0.81 | lost |
| `sem/pingpong` | 15,417 | 18,530 | 311 | 0.02 | lost |

## heap: 10 won, 20 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `one-block/1` | 12.7 | 10.5 | 370 | 9.59 | 12.5 | 9.04 | 0.71 | lost |
| `one-block/1/memory-KB` | 1,624 | 1,624 | 1,624 | 3,312 | 1,624 | 4,736 | 1.00 |  |
| `thousand-live/1` | 16.6 | 13 | 83.8 | 8.67 | 15.4 | 9.57 | 0.52 | lost |
| `thousand-live/1/memory-KB` | 1,624 | 1,664 | 1,624 | 5,372 | 2,432 | 5,760 | 1.00 |  |
| `freed-by-others/1` | 18.5 | 18.9 | 91.3 | 11.6 | 15.8 | 12 | 0.63 | lost |
| `freed-by-others/1/memory-KB` | 1,624 | 2,048 | 1,624 | 5,408 | 2,944 | 6,144 | 1.00 |  |
| `big/1` | 25.9 | 944 | 15,186 | 592 | 769 | 15 | 0.58 | lost |
| `big/1/memory-KB` | 1,920 | 3,460 | 1,624 | 11,520 | 5,632 | 14,080 | 0.85 | lost |
| `growing/1` | 176 | 125 | 1,164 | 272 | 341 | 140 | 0.71 | lost |
| `growing/1/memory-KB` | 1,624 | 1,624 | 1,624 | 3,316 | 1,624 | 4,736 | 1.00 |  |
| `one-block/4` | 3.71 | 2.62 | 1,993 | 2.64 | 3.3 | 5.73 | 0.71 | lost |
| `one-block/4/memory-KB` | 1,624 | 1,624 | 1,624 | 5,376 | 1,920 | 4,736 | 1.00 |  |
| `thousand-live/4` | 5.04 | 3.65 | 849 | 3.62 | 4.31 | 3.49 | 0.69 | lost |
| `thousand-live/4/memory-KB` | 3,584 | 4,352 | 2,560 | 11,552 | 5,504 | 8,448 | 0.71 | lost |
| `freed-by-others/4` | 78.3 | 49.2 | 812 | 73.9 | 24.7 | 22.5 | 0.29 | lost |
| `freed-by-others/4/memory-KB` | 5,248 | 2,560 | 1,624 | 9,516 | 5,504 | 10,112 | 0.31 | lost |
| `big/4` | 8.12 | 386 | 29,333 | 395 | 197 | 39.1 | 4.81 |  |
| `big/4/memory-KB` | 6,640 | 10,696 | 1,624 | 50,468 | 18,176 | 47,672 | 0.24 | lost |
| `growing/4` | 45.5 | 35.1 | 17,861 | 69.9 | 86.6 | 196 | 0.77 | lost |
| `growing/4/memory-KB` | 1,624 | 1,624 | 1,624 | 5,372 | 1,920 | 4,736 | 1.00 |  |
| `one-block/16` | 1.12 | 0.811 | 2,006 | 0.814 | 1.04 | 2.12 | 0.72 | lost |
| `one-block/16/memory-KB` | 1,624 | 1,624 | 1,624 | 13,612 | 3,456 | 4,736 | 1.00 |  |
| `thousand-live/16` | 1.55 | 1.14 | 3,073 | 1.15 | 1.33 | 1.12 | 0.73 | lost |
| `thousand-live/16/memory-KB` | 14,848 | 14,976 | 8,832 | 32,216 | 17,920 | 19,584 | 0.59 | lost |
| `freed-by-others/16` | 27.7 | 21.9 | 902 | 27.9 | 8.37 | 7.45 | 0.27 | lost |
| `freed-by-others/16/memory-KB` | 16,128 | 4,608 | 1,624 | 21,856 | 13,696 | 20,480 | 0.10 | lost |
| `big/16` | 11.4 | 1,292 | 35,100 | 357 | 54.6 | 840 | 4.79 |  |
| `big/16/memory-KB` | 24,656 | 38,648 | 6,080 | 128,512 | 67,968 | 74,788 | 0.25 | lost |
| `growing/16` | 14.1 | 10.4 | 38,332 | 23.8 | 27.2 | 37.7 | 0.74 | lost |
| `growing/16/memory-KB` | 1,624 | 1,624 | 1,624 | 11,564 | 3,584 | 4,736 | 1.00 |  |

## start: 4 won, 4 lost

| row | blibc | glibc | glibc-dynamic | musl | musl-dynamic | x | |
|---|--:|--:|--:|--:|--:|--:|---|
| `hello` | 221 | 505 | 779 | 198 | 411 | 0.90 | lost |
| `hello/faults` | 9 | 28 | 56 | 6 | 26 | 0.67 | lost |
| `hello/memory-KB` | 1,408 | 1,408 | 1,408 | 1,408 | 1,408 | 1.00 |  |
| `hello/system-calls` | 3 | 17 | 37 | 5 | 10 | 1.67 |  |
| `print` | 239 | 522 | 854 | 222 | 427 | 0.93 | lost |
| `print/faults` | 10 | 28 | 64 | 7 | 28 | 0.70 | lost |
| `print/memory-KB` | 1,408 | 1,408 | 1,664 | 1,408 | 1,408 | 1.00 |  |
| `print/system-calls` | 4 | 18 | 40 | 6 | 11 | 1.50 |  |

## heapprograms: 1 won, 14 lost

| row | blibc | glibc | musl | mimalloc | jemalloc | tcmalloc | x | |
|---|--:|--:|--:|--:|--:|--:|--:|---|
| `cfrac` | 595,278 | 545,519 | 934,134 | 561,476 | 596,383 | 539,577 | 0.91 | lost |
| `cfrac/faults` | 81 | 106 | 778 | 58 | 163 | 1,050 | 0.72 | lost |
| `cfrac/memory-KB` | 1,408 | 1,408 | 1,408 | 3,308 | 1,664 | 4,992 | 1.00 |  |
| `espresso` | 6,162,878 | 6,931,872 | 12,777,986 | 6,328,694 | 6,412,760 | 5,932,777 | 0.96 | lost |
| `espresso/faults` | 378 | 714 | 427,637 | 66 | 478 | 1,348 | 0.17 | lost |
| `espresso/memory-KB` | 1,664 | 1,792 | 1,436 | 9,600 | 3,072 | 6,272 | 0.86 | lost |
| `mstress/1` | 16,907 | 25,155 | 47,304 | 14,958 | 19,357 | 20,473 | 0.88 | lost |
| `mstress/1/faults` | 848 | 2,496 | 6,175 | 65 | 1,051 | 1,777 | 0.08 | lost |
| `mstress/1/memory-KB` | 3,328 | 3,820 | 3,076 | 11,520 | 5,120 | 7,808 | 0.92 | lost |
| `mstress/4` | 251,704 | 212,293 | 735,801 | 137,006 | 344,629 | 174,042 | 0.54 | lost |
| `mstress/4/faults` | 50,297 | 25,159 | 96,697 | 146 | 87,316 | 12,806 | 0.00 | lost |
| `mstress/4/memory-KB` | 45,768 | 77,984 | 38,660 | 99,616 | 45,848 | 51,328 | 0.84 | lost |
| `mstress/16` | 2,429,358 | 1,259,050 | 11,327,362 | 1,247,218 | 1,497,093 | 834,870 | 0.34 | lost |
| `mstress/16/faults` | 440,760 | 310,577 | 677,908 | 520 | 660,706 | 66,917 | 0.00 | lost |
| `mstress/16/memory-KB` | 248,300 | 451,320 | 239,144 | 314,728 | 338,636 | 265,952 | 0.96 | lost |

## programs: 15 won, 24 lost

| row | blibc | glibc | musl | x | |
|---|--:|--:|--:|--:|---|
| `lua/tables` | 401,038 | 385,782 | 390,661 | 0.96 | lost |
| `lua/tables/faults` | 577 | 608 | 643 | 1.05 |  |
| `lua/tables/memory-KB` | 2,432 | 3,456 | 2,560 | 1.05 |  |
| `lua/strings` | 467,101 | 516,683 | 588,100 | 1.11 |  |
| `lua/strings/faults` | 5,753 | 5,089 | 5,242 | 0.88 | lost |
| `lua/strings/memory-KB` | 22,656 | 20,312 | 19,376 | 0.86 | lost |
| `lua/sort` | 122,651 | 130,461 | 159,652 | 1.06 |  |
| `lua/sort/faults` | 968 | 964 | 1,056 | 1.00 | lost |
| `lua/sort/memory-KB` | 3,968 | 3,964 | 3,104 | 0.78 | lost |
| `sqlite` | 221,501 | 201,005 | 276,092 | 0.91 | lost |
| `sqlite/faults` | 4,022 | 2,598 | 4,732 | 0.65 | lost |
| `sqlite/memory-KB` | 16,596 | 10,624 | 10,248 | 0.62 | lost |
| `zstd/pack` | 36,570 | 35,950 | 37,085 | 0.98 | lost |
| `zstd/pack/faults` | 1,532 | 1,539 | 1,519 | 0.99 | lost |
| `zstd/pack/memory-KB` | 6,656 | 7,296 | 6,656 | 1.00 |  |
| `zstd/pack-4-threads` | 35,353 | 40,290 | 38,031 | 1.08 |  |
| `zstd/pack-4-threads/faults` | 1,537 | 1,546 | 1,523 | 0.99 | lost |
| `zstd/pack-4-threads/memory-KB` | 6,656 | 7,296 | 6,656 | 1.00 |  |
| `zstd/unpack` | 14,910 | 14,337 | 14,765 | 0.96 | lost |
| `zstd/unpack/faults` | 947 | 995 | 1,006 | 1.05 |  |
| `zstd/unpack/memory-KB` | 4,096 | 5,120 | 4,352 | 1.06 |  |
| `busybox/sort` | 50,029 | 49,476 | 122,842 | 0.99 | lost |
| `busybox/sort/faults` | 1,175 | 836 | 1,754 | 0.71 | lost |
| `busybox/sort/memory-KB` | 5,248 | 4,736 | 3,328 | 0.63 | lost |
| `busybox/grep` | 21,596 | 13,135 | 41,975 | 0.61 | lost |
| `busybox/grep/faults` | 43 | 65 | 28 | 0.65 | lost |
| `busybox/grep/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 |  |
| `busybox/awk` | 58,823 | 53,223 | 94,831 | 0.90 | lost |
| `busybox/awk/faults` | 123 | 141 | 1,128 | 1.15 |  |
| `busybox/awk/memory-KB` | 1,408 | 2,048 | 1,408 | 1.00 |  |
| `busybox/sed` | 100,312 | 34,484 | 76,380 | 0.34 | lost |
| `busybox/sed/faults` | 45 | 61 | 26 | 0.58 | lost |
| `busybox/sed/memory-KB` | 1,408 | 1,536 | 1,408 | 1.00 |  |
| `busybox/sha256sum` | 6,584 | 6,881 | 6,556 | 1.00 | lost |
| `busybox/sha256sum/faults` | 28 | 46 | 24 | 0.86 | lost |
| `busybox/sha256sum/memory-KB` | 1,408 | 1,536 | 1,408 | 1.00 |  |
| `busybox/sh` | 124,995 | 104,082 | 145,063 | 0.83 | lost |
| `busybox/sh/faults` | 33 | 49 | 25 | 0.76 | lost |
| `busybox/sh/memory-KB` | 1,408 | 1,664 | 1,408 | 1.00 |  |

## size: 2 won, 5 lost

| row | blibc | glibc | musl | llvm | x | |
|---|--:|--:|--:|--:|--:|---|
| `hello/bytes` | 16,296 | 692,648 | 4,528 |  | 0.28 | lost |
| `print/bytes` | 35,424 | 692,904 | 25,032 | 640,584 | 0.71 | lost |
| `lua/bytes` | 378,568 | 1,378,920 | 369,488 |  | 0.98 | lost |
| `sqlite/bytes` | 1,554,920 | 2,526,904 | 1,566,864 |  | 1.01 |  |
| `zstd/bytes` | 1,117,656 | 1,880,264 | 1,108,032 |  | 0.99 | lost |
| `busybox/bytes` | 1,301,360 | 2,461,696 | 1,252,272 |  | 0.96 | lost |
| `libc.a/code-and-data` | 388,217 | 1,969,538 | 688,387 |  | 1.77 |  |

