#!/bin/bash
# check/same.sh NAME ROUNDS [SEEDS]: links one object of check/NAME.c with the system's libc (dynamic,
# as programs use it) and with ours, runs both with the same seeds, and compares output, errors and exit codes.
# PLAIN=1 takes the forms for processors without AVX2.
set -euo pipefail; cd "$(dirname "$0")/.."
n=$1 r=$2 k=${3:-$(nproc)} b=$(ls -d /usr/lib/llvm-*/bin | sort -V | tail -1) t=out/check/$1; rm -rf "$t"; mkdir -p "$t"/{a,b}
"$b/clang" -O1 -w -fno-builtin -c "check/$n.c" -o "$t/$n.o"
"$b/clang" "$t/$n.o" -lm -o "$t/glibc"
extra=(); [ -n "${PLAIN:-}" ] && { "$b/clang" -O1 -w -c check/plain.c -o "$t/plain.o"; extra=("$t/plain.o"); }
"$b/clang" -static -nostdlib -fuse-ld=lld out/lib/crt1.o "$t/$n.o" ${extra[@]+"${extra[@]}"} out/lib/libc.a -o "$t/blibc"
export t r LIMIT; seq "$k" | xargs -P"$(nproc)" -I{} sh -c 'mkdir -p $t/a/d{} $t/b/d{}; timeout ${LIMIT:-60} $t/glibc {} $r $t/a/d{} >$t/a/{} 2>$t/a/e{}; echo "exit $?" >>$t/a/{}; timeout ${LIMIT:-60} $t/blibc {} $r $t/b/d{} >$t/b/{} 2>$t/b/e{}; echo "exit $?" >>$t/b/{}; for x in a b; do grep -av "^timeout: " $t/$x/e{} >>$t/$x/{}; done
  cmp -s $t/a/{} $t/b/{} && echo same || echo "seed {} differs: $(diff -a $t/a/{} $t/b/{} | head -4 | cut -c1-300)"' >"$t/result"
echo "$n: $(grep -c '^same' "$t/result" || true) of $k equal, $(cat "$t"/a/[0-9]* | wc -l) lines"; grep -v '^same' "$t/result" | head -${LINES_MAX:-30} || true
