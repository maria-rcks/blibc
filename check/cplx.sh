#!/bin/bash
# check/cplx.sh [N] [SEEDS]: complex numbers. Special values beside the system's glibc, and random ones against the truth from
# MPC. Prints each function's largest error for its real and imaginary part, ours and glibc's, in units in the last place.
# Fails when a special value differs that check/known/cplx doesn't name, or when an error is over 1.5 units and over glibc's.
# Needs libmpc-dev.
set -uo pipefail; cd "$(dirname "$0")/.."; N=${1:-700} S=${2:-8} t=$PWD/out/check/cplx; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"
echo "#include <mpc.h>" | gcc -E - >/dev/null 2>&1 || { echo "$0: needs MPC and MPFR: install libmpc-dev"; exit 1; }
gcc -w -O1 -fno-builtin -c check/cplx.c -o "$t/o.o" && gcc "$t/o.o" -lm -o "$t/glibc" & gcc -w -O2 -DJUDGE check/cplx.c -lmpc -lmpfr -lgmp -lm -o "$t/judge" & wait
ld.lld -static -o "$t/blibc" out/lib/crt1.o "$t/o.o" out/lib/libc.a "$(gcc -print-libgcc-file-name)" || exit 1
"$t/glibc" special >"$t/s.g" & "$t/blibc" special >"$t/s.b" & wait; python3 check/cplx.py "$t/s.g" "$t/s.b" >"$t/special"
export t N; seq "$S" | xargs -P"$(nproc)" -I{} sh -c '$t/glibc raw $N {} >$t/r.{}.g; $t/blibc raw $N {} >$t/r.{}.b; timeout 100 $t/judge $t/r.{}.b $t/r.{}.g >$t/a.{}; rm $t/r.{}.*'
cat "$t"/a.* | awk -F'\t' '{split($2,o," "); split($3,g," "); if(!($1 in n)){n[$1]=++m; k[m]=$1} for(i=1;i<=2;i++){if(o[i]+0>O[$1,i]+0){O[$1,i]=o[i]; if(o[i]+0>=(O[$1,3-i]+0)) w[$1]=$4} if(g[i]+0>G[$1,i]+0)G[$1,i]=g[i]}} END{for(j=1;j<=m;j++){f=k[j]; printf "%s\t%s %s\t%s %s\t%s\n",f,O[f,1]+0,O[f,2]+0,G[f,1]+0,G[f,2]+0,w[f]}}' >"$t/accuracy"
awk -F'\t' '{split($2,o," "); split($3,g," "); bad=0; for(i=1;i<=2;i++) if(o[i]>1.5 && o[i]>g[i]*1.05) bad=1; if(bad) print "less exact than glibc: " $0}' "$t/accuracy" | tee "$t/far"
grep '^<' "$t/special" | { [ -f check/known/cplx ] && grep -vEf <(grep -v '^#' check/known/cplx) || cat; } >"$t/new"; echo "complex numbers: $(wc -l <"$t/s.g") special answers, $(wc -l <"$t/new") differ from glibc for no known reason; $((N * S * 6)) numbers for each function"
cut -d'(' -f1 "$t/new"  | sort | uniq -c | sort -rn | head -40; [ ! -s "$t/new" ] && [ ! -s "$t/far" ]
