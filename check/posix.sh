#!/bin/bash
# check/posix.sh LTP [PATTERN] [JOBS]: the Open POSIX tests in LTP, each compiled once and linked with
# glibc and with ours. Most of them only wait, so many run at once. A test counts as equal when both
# libraries give the same verdict (0 pass, 1 fail, 2 unresolved, 4 unsupported, 5 untested).
set -uo pipefail; cd "$(dirname "$0")/.."; s=$(realpath "$1")/testcases/open_posix_testsuite t=$PWD/out/check/posix root=$PWD; pat=${2:-.} j=${3:-$(( $(nproc) * 3 ))}; mkdir -p "$t/run"; rm -f "$t"/*.o "$t"/*.g "$t"/*.b
export s t root; clang -w -O1 -D_GNU_SOURCE -I"$s/include" -c "$s/lib/common.c" -o "$t/common.obj"
one() { f=$1; k=$(echo "${f%.c}" | tr / -); o=$t/$k; d=$(dirname "$s/conformance/interfaces/$f")
  clang -w -O1 -fno-builtin -D_GNU_SOURCE -D_POSIX_C_SOURCE=200809L -D_XOPEN_SOURCE=700 -I"$s/include" -I"$d" -c "$d/$(basename "$f")" -o "$o.o" 2>/dev/null || { echo "nocompile $f"; return; }
  clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections "$root/out/lib/crt1.o" "$o.o" "$t/common.obj" "$root/out/lib/libc.a" -o "$o.blibc" 2>"$o.ld" || { echo "nolink $f: $(grep -o 'symbol: .*' "$o.ld" | sort -u | cut -c9- | tr '\n' ' ')"; return; }
  clang -static "$o.o" "$t/common.obj" -lm -o "$o.glibc" 2>/dev/null
  mkdir -p "$t/run/$k"; cd "$t/run/$k"; timeout -k 1 40 "$o.blibc" >"$o.b" 2>&1 </dev/null; b=$?
  [ $b = 0 ] && { echo "pass $f"; return; }
  timeout -k 1 40 "$o.glibc" >"$o.g" 2>&1 </dev/null; g=$?
  [ $b = $g ] && echo "same($b) $f" || echo "differs(ours $b, glibc $g) $f: $(tail -1 "$o.b" | cut -c1-120)"; }
export -f one
(cd "$s/conformance/interfaces" && ls */*-*.c | grep -E "$pat") | xargs -P"$j" -I{} bash -c 'one {}' 2>/dev/null | sort >"$t/result"
cut -d' ' -f1 "$t/result" | sed 's/(.*//' | sort | uniq -c | tr '\n' ' '; echo; grep '^differs' "$t/result"
