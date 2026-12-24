#!/bin/bash
# check/same.sh NAME ROUNDS [SEEDS]: links one object of check/NAME.c with the system's libc (dynamic,
# as programs use it) and with ours, runs both with the same seeds, and compares output, errors and exit codes.
# SEEDS is 16 or the number of processors, so that a small machine tests no less than others.
# PLAIN=1 takes the forms for processors without AVX2. It fails when a line differs that check/known/NAME
# doesn't hold: there, each line is one of ours that may differ from glibc's, after a remark that says why.
set -euo pipefail; cd "$(dirname "$0")/.."
n=$1 r=$2 k=${3:-$(($(nproc) > 16 ? $(nproc) : 16))} b=$(ls -d /usr/lib/llvm-*/bin | sort -V | tail -1) t=out/check/$1; rm -rf "$t"; mkdir -p "$t"/{a,b}
"$b/clang" -O1 -w -fno-builtin -c "check/$n.c" -o "$t/$n.o"
"$b/clang" "$t/$n.o" -lm -lresolv -o "$t/glibc"
extra=(); [ -n "${PLAIN:-}" ] && { "$b/clang" -O1 -w -c check/plain.c -o "$t/plain.o"; extra=("$t/plain.o"); while read -r x; do extra+=("-Wl,--defsym=$x=blc_$(case $x in memmove) echo memcpy;; bcmp) echo memcmp;; index) echo strchr;; __stpcpy) echo stpcpy;; __strchrnul) echo strchrnul;; *) echo "$x";; esac)_v1"); done <out/w/bare/chosen; }
"$b/clang" -static -nostdlib -fuse-ld=lld out/lib/crt1.o "$t/$n.o" ${extra[@]+"${extra[@]}"} out/lib/libc.a -o "$t/blibc"
known=$PWD/check/known/$n; [ -f "$known" ] || known=/dev/null
export t r LIMIT known; seq "$k" | xargs -P"$(nproc)" -I{} sh -c 'mkdir -p $t/a/d{} $t/b/d{}; timeout ${LIMIT:-60} $t/glibc {} $r $t/a/d{} >$t/a/{} 2>$t/a/e{}; echo "exit $?" >>$t/a/{}; timeout ${LIMIT:-60} $t/blibc {} $r $t/b/d{} >$t/b/{} 2>$t/b/e{}; echo "exit $?" >>$t/b/{}; for x in a b; do grep -avE "^timeout: |dumped core|core dumped" $t/$x/e{} >>$t/$x/{}; done
  cmp -s $t/a/{} $t/b/{} && { echo same; exit; }
  new=$(diff -a $t/a/{} $t/b/{} | sed -n "s/^> //p" | grep -avxFf $known); gone=$(diff -a $t/a/{} $t/b/{} | grep -ac "^<"); have=$(diff -a $t/a/{} $t/b/{} | grep -ac "^>")
  [ -z "$new" ] && [ $gone = $have ] && echo "known $have" || echo "seed {} differs: $(diff -a $t/a/{} $t/b/{} | head -4 | cut -c1-300)"' >"$t/result"
same=$(grep -c '^same' "$t/result" || true) near=$(grep -c '^known' "$t/result" || true)
echo "$n: $same of $k equal$([ "$near" = 0 ] || echo ", $near more but for differences in check/known/$n"), $(cat "$t"/a/[0-9]* | wc -l) lines"; grep -vE '^(same|known)' "$t/result" | head -${LINES_MAX:-30} || true
ref=$(getconf GNU_LIBC_VERSION | cut -d' ' -f2); [ $((same + near)) = "$k" ] || [ "$(printf '%s\n' "$ref" 2.41 | sort -V | head -1)" = 2.41 ] || echo "$n: compared with glibc $ref. The answers here are those of 2.41, which knows newer letters and lets a second exit wait: Debian 13 has it"
[ $((same + near)) = "$k" ]
