#!/bin/bash
# check/heapspeed.sh [ROUNDS]: allocator speed against glibc and musl, interleaved. Millions of operations a second, median, and peak MB.
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check/heapspeed; mkdir -p $t; r=${1:-3}
clang -O2 -fno-builtin -c check/heapspeed.c -o $t/h.o; clang -static $t/h.o -o $t/glibc; musl-gcc -O2 -fno-builtin -static check/heapspeed.c -o $t/musl
clang -static -nostdlib -fuse-ld=lld out/lib/crt1.o $t/h.o out/lib/libc.a -o $t/blibc
names=("one block" "1000 live" "freed by others" "big blocks" "growing"); printf '%-16s %3s  %18s %18s %18s\n' "" "" blibc glibc musl
for k in 0 1 2 3 4; do for n in 1 16; do rm -f $t/r.*; for i in $(seq "$r"); do for l in blibc glibc musl; do $t/$l $n $k >>$t/r.$l; done; done
  printf '%-16s %3d ' "${names[$k]}" $n; for l in blibc glibc musl; do sort -n $t/r.$l | awk '{a[NR]=$1;m[NR]=$2} END{printf "%9.1f %6.0f MB",a[int((NR+1)/2)],m[int((NR+1)/2)]}'; done; echo; done; done
