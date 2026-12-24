#!/bin/bash
# check/reals.sh OPP [N] [SEED] [NAMES]: mathematics on real numbers against glibc and musl of bench/opponents.sh.
#   out/check/reals/differences   special values, rounding modes, error numbers and flags where we differ from glibc
#   out/check/reals/accuracy      the largest error of each function against MPFR, in units in the last place: ours, glibc's, musl's,
#                                 each with the percentage of answers that aren't the nearest number, and where ours was worst
# PLAIN=1 takes the forms for processors without AVX2, and OUT another folder than out/check/reals.
# Needs libmpfr-dev. NAMES, separated by spaces, limits it to these functions.
set -uo pipefail; cd "$(dirname "$0")/.."; O=$(realpath "$1") N=${2:-20000} S=${3:-1} only=${4:-} t=${OUT:-$PWD/out/check/reals}; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"
G=$O/deb/libc6-dev/usr/lib/x86_64-linux-gnu GI=$O/deb/libc6-dev/usr/include M=$O/deb/musl-dev/usr/lib/x86_64-linux-musl g="$(gcc -print-libgcc-file-name) $(gcc -print-file-name=libgcc_eh.a)" k=$t/kernel
mkdir -p "$k"; for d in linux asm-generic; do ln -sfn /usr/include/$d "$k/$d"; done; ln -sfn /usr/include/x86_64-linux-gnu/asm "$k/asm"
minc="-nostdinc -isystem $O/deb/musl-dev/usr/include/x86_64-linux-musl -isystem $(gcc -print-file-name=include) -idirafter $k"
inc="-nostdinc -isystem $GI -isystem $GI/x86_64-linux-gnu -isystem $(gcc -print-file-name=include) -idirafter $k"
gcc $inc -w -O1 -fno-builtin -frounding-math -c check/reals.c -o "$t/g.o" & gcc $inc -w -O1 -fno-builtin -frounding-math -DWEAK -c check/reals.c -o "$t/b.o" & gcc $minc -w -O1 -U_FORTIFY_SOURCE -fno-builtin -frounding-math -DWEAK -c check/reals.c -o "$t/m.o" & gcc -w -O2 -DJUDGE check/reals.c -lmpfr -lgmp -lm -o "$t/judge" & wait
ld.lld -static --gc-sections -o "$t/glibc" "$G/crt1.o" "$G/crti.o" "$t/g.o" --start-group "$G/libc.a" "$G"/libm-2.*.a $g --end-group "$G/crtn.o" &
[ -n "${PLAIN:-}" ] && gcc -w -O1 -c check/plain.c -o "$t/plain.o"
ld.lld -static -o "$t/blibc" out/lib/crt1.o "$t/b.o" $([ -n "${PLAIN:-}" ] && echo "$t/plain.o") out/lib/libc.a $g &
ld.lld -static -o "$t/musl" "$M/crt1.o" "$M/crti.o" "$t/m.o" --whole-archive "$M/libc.a" --no-whole-archive $g "$M/crtn.o" &
wait; [ -x "$t/glibc" ] && [ -x "$t/blibc" ] && [ -x "$t/musl" ] || { echo "a link failed"; exit 1; }
names=${only:-$("$t/glibc")}
export t N S; echo "$names" | tr ' ' '\n' | xargs -P"$(nproc)" -I{} sh -c '$t/glibc special {} >$t/s.{}.g; ${FORCE:-} $t/blibc special {} >$t/s.{}.b 2>&1 || echo "ours stops at the special values of {}" >>$t/stopped; python3 check/reals.py $t/s.{}.g $t/s.{}.b >$t/s.{}.d'
[ -n "$only" ] || { "$t/glibc" many 200000 >"$t/s.many.g" & { "$t/blibc" many 200000 >"$t/s.many.b" || echo "ours stops in: many" >>"$t/stopped"; } & wait; diff "$t/s.many.g" "$t/s.many.b" >"$t/s.many.d"; }
cat "$t"/s.*.d >"$t/differences"
n=0; for f in $("$t/glibc"); do case " $only " in "  " | *" $f "*) for y in 0 1 2; do echo $((n * 3 + y)); done ;; esac; n=$((n + 1)); done | awk -v m=$((3 * $("$t/glibc" | awk '/^floor$/{print NR-1}'))) '$1 < m' |
  xargs -P"$(nproc)" -I{} sh -c 'for l in blibc glibc musl; do $t/$l raw $N $S {} >$t/r.{}.$l 2>/dev/null || { r=$?; : >$t/r.{}.$l; [ $l$r = blibc3 ] || [ $l != blibc ] || echo "ours stops at random numbers, row {}" >>$t/stopped; }; done; $t/judge $N $S {} $t/r.{}.blibc $t/r.{}.glibc $t/r.{}.musl; rm -f $t/r.{}.*' | sort >"$t/accuracy"
grep '^missing' "$t/differences" | awk '{print $2}' | tr '\n' ' ' | sed 's/^/missing: /;s/$/\n/'
sed -E '/^#/d;s/\t.*//;s/([^ ]+) (.*)/^< \1 \2 /' check/known/reals >"$t/known"
grep '^<' "$t/differences" | grep -vEf "$t/known" | tee "$t/new" | awk '{n[$3" "$2]++} END{for(k in n)print n[k], k}' | sort -rn | awk '{s=s" "$2":"$3":"$1; t+=$1} END{print t+0" special values differ from glibc for no known reason:"s}'
awk -F'\t' '$2 != "-" { if ($2 > 1 && $4 != "-" && $4 <= 1) print "over one unit, glibc is not: " $0; else if ($6 != "-" && $2 > $6 + 0.02 && $2 > 1) print "worse than musl: " $0 }' "$t/accuracy" | tee "$t/far"
# a program that ended early printed less, and nothing of that would count as wrong
[ ! -s "$t/stopped" ] || sort "$t/stopped"; [ ! -s "$t/new" ] && [ ! -s "$t/far" ] && [ ! -s "$t/stopped" ]
