#!/bin/bash
# check/ulp.sh [THOUSANDS]: how far our mathematics is from glibc's, in units of the last place
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check/ulp; mkdir -p $t; r=${1:-250}
clang -O1 -w -fno-builtin -c check/numerics.c -o $t/n.o; clang $t/n.o -lm -o $t/glibc; clang -static -nostdlib -fuse-ld=lld out/lib/crt1.o $t/n.o out/lib/libc.a -o $t/blibc
cat >$t/cmp.c <<'E'
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
int main(int c, char **v) { FILE *a = popen(v[1], "r"), *b = popen(v[2], "r"), *l = fopen(v[3], "r"); static char n[64][20], p[1 << 17], q[1 << 17]; int k = 0; while (k < 64 && fscanf(l, "%19s", n[k]) == 1) k++;
  for (int i = 0;; i++) { if (!fgets(p, sizeof p, a) || !fgets(q, sizeof q, b)) { puts("ended early"); return 1; } if (strcmp(p, q)) printf("special values differ in row %d\n< %s> %s", i, p, q); if (!strcmp(p, "END\n")) break; }
  uint64_t x[64], y[64], worst[64] = {0}; long d[64] = {0}, m = 0; while (fread(x, 8, k, a) == k && fread(y, 8, k, b) == k) { m++; for (int f = 0; f < k; f++) { double s, t; memcpy(&s, x + f, 8); memcpy(&t, y + f, 8); if (x[f] == y[f] || (s != s && t != t)) continue; uint64_t u = (x[f] ^ y[f]) >> 63 ? -1ul : x[f] > y[f] ? x[f] - y[f] : y[f] - x[f]; d[f]++; if (u > worst[f]) worst[f] = u; } }
  for (int f = 0; f < k; f++) printf("%s %ld %ld %lu\n", n[f], m, d[f], worst[f]); }
E
$t/glibc >$t/names; clang -O2 -w $t/cmp.c -o $t/cmp; seq 16 | xargs -P16 -I{} $t/cmp "$t/glibc {} $r /tmp x" "$t/blibc {} $r /tmp x" $t/names >$t/out; grep -v '^[a-z0-9]* [0-9]* [0-9]* [0-9]*$' $t/out | sort -u | cut -c1-900 | head -8 || true
grep '^[a-z0-9]* [0-9]* [0-9]* [0-9]*$' $t/out | awk '{n[$1]+=$2;d[$1]+=$3;if($4>w[$1])w[$1]=$4} END{for(f in n)printf "%-6s %d values, %.4f%% differ, by %d at most\n",f,n[f],100*d[f]/n[f],w[f]}' | sort
# more than two units in the last place, or another special value, is a failure
! grep -qE 'differ in row|ended early' $t/out && awk '$4 > 2 && NF == 4 { bad = 1 } END { exit bad }' $t/out
