#!/bin/bash
# check/quads.sh [N] [SEED]: _Float128, and jnl and ynl. Special values in four rounding modes beside the system's glibc, and random
# numbers against the truth from MPFR and MPC, a fifth each rounded downwards, upwards and towards 0.
#   out/check/quads/accuracy   each function's largest error in units in the last place and how many of its answers aren't rounded as
#                              they should be, in percent: ours, glibc's; how many numbers; where ours was wrong
# Fails when a special value differs that check/quads.py doesn't let through, or when any of our answers is rounded wrongly.
# Needs libmpc-dev.
set -uo pipefail; cd "$(dirname "$0")/.."; export N=${1:-200} S=${2:-1} t=$PWD/out/check/quads; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"
echo "#include <mpc.h>" | gcc -E - >/dev/null 2>&1 || { echo "$0: needs MPC and MPFR: install libmpc-dev"; exit 1; }
gcc -w -O1 -fno-builtin -c check/quads.c -o "$t/o.o" && gcc "$t/o.o" -lm -o "$t/glibc" & gcc -w -O2 -DJUDGE check/quads.c -lmpc -lmpfr -lgmp -lquadmath -lm -o "$t/judge" & wait
ld.lld -static -o "$t/blibc" out/lib/crt1.o "$t/o.o" out/lib/libc.a "$(gcc -print-libgcc-file-name)" && [ -x "$t/glibc" ] && [ -x "$t/judge" ] || { echo "a link failed"; exit 1; }
"$t/glibc" special >"$t/s.g" & "$t/blibc" special >"$t/s.b" & wait; python3 check/quads.py "$t/s.g" "$t/s.b" >"$t/special"
[ -s "$t/s.g" ] && [ "$(wc -l <"$t/s.g")" = "$(wc -l <"$t/s.b")" ] || { echo "special values: not all answers came"; exit 1; }
f=0; while "$t/glibc" raw 0 0 $f; do echo $f; f=$((f + 1)); done >"$t/list"
xargs -P"$(nproc)" -I{} sh -c '$t/glibc raw $N $S {} >$t/r.{}.g; $t/blibc raw $N $S {} >$t/r.{}.b; timeout 60 $t/judge $t/r.{}.b $t/r.{}.g >$t/a.{} || echo "no judgement of function {}" >>$t/far; rm $t/r.{}.*' <"$t/list"
cat "$t"/a.* >"$t/accuracy"; awk -F'\t' '$3 > 0 || $2 > 1 {print "rounded wrongly: " $0}' "$t/accuracy" >>"$t/far"
echo "_Float128: $(wc -l <"$t/s.g") special answers, $(grep -c '^<' "$t/special") differ from glibc for no known reason; $(awk -F'\t' '{n += $6; g += $6 * $5 / 100} END{printf "%d answers of %d functions judged, glibc rounds %d of them wrongly", n, NR, g}' "$t/accuracy"), we $(grep -c rounded "$t/far")"
head -20 "$t/special" | cut -c1-200; cat "$t/far"; [ ! -s "$t/special" ] && [ ! -s "$t/far" ]
