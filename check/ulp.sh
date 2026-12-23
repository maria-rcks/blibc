#!/bin/bash
# check/ulp.sh [THOUSANDS]: how far our mathematics is from glibc's, in units of the last place
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check/ulp; mkdir -p $t; r=${1:-250}
clang -O1 -w -fno-builtin -c check/numerics.c -o $t/n.o; clang $t/n.o -lm -o $t/glibc; clang -static -nostdlib -fuse-ld=lld out/lib/crt1.o $t/n.o out/lib/libc.a -o $t/blibc
cat >$t/cmp.c <<'E'
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
int main(int c, char **v) { FILE *a = popen(v[1], "r"), *b = popen(v[2], "r"); static const char *n[] = {"exp", "log", "sin", "cos", "atan", "pow", "atan2", "sqrt"}; uint64_t x[8], y[8], worst[8] = {0}; long k = 0, d[8] = {0}; char l[1 << 16], m[1 << 16]; for (int i = 0; i < 23; i++) { fgets(l, sizeof l, a); fgets(m, sizeof m, b); if (strcmp(l, m)) printf("special values differ in row %d\n< %s> %s", i, l, m); }
  while (fread(x, 8, 8, a) == 8 && fread(y, 8, 8, b) == 8) { k++; for (int f = 0; f < 8; f++) { double p, q; memcpy(&p, x + f, 8); memcpy(&q, y + f, 8); if (x[f] == y[f] || (p != p && q != q)) continue; uint64_t u = x[f] > y[f] ? x[f] - y[f] : y[f] - x[f]; d[f]++; if (u > worst[f]) worst[f] = u; } } for (int f = 0; f < 8; f++) printf("%s %ld %ld %lu\n", n[f], k, d[f], worst[f]); }
E
clang -O2 -w $t/cmp.c -o $t/cmp; seq 16 | xargs -P16 -I{} $t/cmp "$t/glibc {} $r /tmp x" "$t/blibc {} $r /tmp x" >$t/out; grep -v '^[a-z0-9]* [0-9]* [0-9]* [0-9]*$' $t/out | sort -u | cut -c1-900 | head -8 || true
grep '^[a-z0-9]* [0-9]* [0-9]* [0-9]*$' $t/out | awk '{n[$1]+=$2;d[$1]+=$3;if($4>w[$1])w[$1]=$4} END{for(f in n)printf "%-6s %d values, %.4f%% differ, by %d at most\n",f,n[f],100*d[f]/n[f],w[f]}' | sort
