#!/bin/bash
# check/suite.sh LIBC_TEST [FOLDERS]: musl's libc-test, compiled once and linked with glibc and with ours
set -uo pipefail; cd "$(dirname "$0")/.."; s=$(realpath "$1") t=$PWD/out/check/${T:-suite}; shift; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; root=$PWD
export s t root; gen="$s/src/common"
for f in print path vmfill fdfill utf8 memfill setrlim rand mtest; do [ -f "$gen/$f.c" ] && clang -w -O1 -fno-builtin -D_GNU_SOURCE -I"$gen" -c "$gen/$f.c" -o "$t/common-$f.o"; done
one() { n=$1; k=$(echo "$n" | tr / -); o=$t/$k; f=$s/src/$n.c
  clang -w -O1 -fno-builtin -D_GNU_SOURCE -I"$s/src/common" -c "$f" -o "$o.o" 2>"$o.cc" || { echo "nocompile $n"; return; }
  clang -static "$o.o" "$t"/common-*.o -lm -o "$o.glibc" 2>/dev/null && { (cd "$t" && timeout 20 "$o.glibc" >"$o.g" 2>&1); g=$?; } || g=link
  clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections "$root/out/lib/crt1.o" "$o.o" "$t"/common-*.o "$root/out/lib/libc.a" -o "$o.blibc" 2>"$o.ld" || { echo "nolink(glibc:$g) $n: $(grep -o 'symbol: .*' "$o.ld" | sort -u | cut -c9- | tr '\n' ' ')"; return; }
  (cd "$t" && timeout 20 "$o.blibc" >"$o.b" 2>&1); b=$?
  [ $b = 0 ] && echo "pass $n" || echo "fail(glibc:$g) $n: $(head -1 "$o.b" | cut -c1-150)"; }
export -f one
for d in "${@:-functional regression}"; do for x in $d; do (cd "$s/src" && ls $x/*.c); done; done | sed 's/\.c$//' | grep -vE 'dlopen|dso|tls_init|tls_align' | xargs -P"$(nproc)" -I{} bash -c 'one {}' | sort >"$t/result"
cut -d' ' -f1 "$t/result" | sort | uniq -c; grep '^fail' "$t/result"
# what glibc passes and we don't, or what doesn't link: only what check/known/suite names
new=$(grep -E '^(fail\(glibc:0\)|nolink)' "$t/result" | sed -E 's/^[^ ]+ ([^:]+):.*/\1/' | grep -vxFf check/known/suite || true); [ -z "$new" ] || { echo "new:" $new; exit 1; }
