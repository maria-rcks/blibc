#!/bin/bash
# bench/reals.sh OPP [NAMES]: the speed of mathematics against glibc, musl and LLVM's libc, whose functions stand in front
# of glibc's and are only counted where LLVM has them. OPP is the folder of bench/opponents.sh. Writes out/bench/reals.tsv for bench/table.py.
set -uo pipefail; cd "$(dirname "$0")/.."; O=$(realpath "$1"); shift; t=$PWD/out/bench/reals; mkdir -p "$t"
G=$O/deb/libc6-dev/usr/lib/x86_64-linux-gnu M=$O/deb/musl-dev/usr/lib/x86_64-linux-musl g="$(gcc -print-libgcc-file-name) $(gcc -print-file-name=libgcc_eh.a)" V=$(ls "$O"/deb/llvm/usr/lib/llvm-*/lib/libllvmlibc.a 2>/dev/null | tail -1)
gcc -w -O2 -U_FORTIFY_SOURCE -fno-builtin -c bench/reals.c -o "$t/o.o"; undefined=$(nm "$t/o.o" | awk '$1=="w"{print "-u " $2}' | tr '\n' ' ')
ld.lld -static -o "$t/blibc" out/lib/crt1.o "$t/o.o" out/lib/libc.a $g & ld.lld -static $undefined -o "$t/glibc" "$G/crt1.o" "$G/crti.o" "$t/o.o" --start-group "$G/libc.a" "$G"/libm-2.*.a $g --end-group "$G/crtn.o" &
ld.lld -static -o "$t/musl" "$M/crt1.o" "$M/crti.o" "$t/o.o" --whole-archive "$M/libc.a" --no-whole-archive $g "$M/crtn.o" &
[ -n "$V" ] && ld.lld -static $undefined -o "$t/llvm" "$G/crt1.o" "$G/crti.o" "$t/o.o" --start-group "$V" "$G/libc.a" "$G"/libm-2.*.a $g --end-group "$G/crtn.o" & wait
f=$PWD/out/bench/reals.tsv; { echo "# commit $(git rev-parse --short HEAD 2>/dev/null)"; echo "# date $(date -u +%FT%TZ)"; echo "# machine $(sed -n 's/^model name.*: //p' /proc/cpuinfo | head -1), $(nproc) processors, Linux $(uname -r)"; for v in glibc musl llvm; do echo "# $v $(cat "$O/versions/$v")"; done; } >"$f"
[ -n "$V" ] && nm --defined-only "$V" 2>/dev/null | awk 'NF==3{print $3}' | sort -u >"$t/has"
# four passes, in which the libraries take turns on four processors that share no core
for r in 1 2 3 4; do c=0; for l in blibc glibc musl llvm; do [ -x "$t/$l" ] || continue; taskset -c $((2 * ((c + r) % 4))) "$t/$l" "$@" >"$t/$l.$r" & c=$((c + 1)); done; wait; done
for l in blibc glibc musl llvm; do cat "$t/$l".[1234] 2>/dev/null | { [ $l = llvm ] && awk 'NR==FNR{h[$1]=1;next} $1 in h' "$t/has" - || cat; } | sed "s/^/numbers\tmaths\t$l\t/"; done >>"$f"; echo "$f"
