#!/bin/bash
# check/speed.sh [ROUNDS]: hot functions against glibc (dynamic, so that it picks its best forms) and musl, interleaved. Nanoseconds a call, median.
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check/speed; mkdir -p $t; rm -f $t/r.*; export TZ=Europe/Berlin
clang -O2 -fno-builtin -w -c check/speed.c -o $t/s.o; clang $t/s.o -lm -o $t/glibc; clang -static -nostdlib -fuse-ld=lld out/lib/crt1.o $t/s.o out/lib/libc.a -o $t/blibc; musl-gcc -O2 -fno-builtin -w -static check/speed.c -o $t/musl
for i in $(seq "${1:-3}"); do for l in blibc glibc musl; do taskset -c 2 $t/$l >$t/r.$l.$i; done; done
for l in blibc glibc musl; do cat $t/r.$l.* | awk -v n="${1:-3}" '{v=$NF; $NF=""; if(!($0 in c)) o[++k]=$0; a[$0,++c[$0]]=v} END{for(i=1;i<=k;i++){m=c[o[i]]; for(x=1;x<m;x++)for(y=x+1;y<=m;y++)if(a[o[i],y]+0<a[o[i],x]+0){q=a[o[i],x];a[o[i],x]=a[o[i],y];a[o[i],y]=q} print o[i]"\t"a[o[i],int((m+1)/2)]}}' >$t/$l.txt; done
paste $t/blibc.txt $t/glibc.txt $t/musl.txt | awk -F'\t' '{printf "%-22s %10.2f %10.2f %10.2f   %5.2fx\n",$1,$2,$4,$6,$4/$2}' | sed '1i name                        blibc      glibc       musl   glibc/blibc'
