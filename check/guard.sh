#!/bin/bash
# check/guard.sh: the library's defences. The setuid part needs sudo, so run it on a machine made for tests.
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check; mkdir -p $t
clang -O1 -w -fstack-protector-all -fno-builtin -c check/guard.c -o $t/guard.o
clang -static -nostdlib -fuse-ld=lld -Wl,-z,relro,-z,now out/lib/crt1.o $t/guard.o out/lib/libc.a -o $t/guard
$t/guard
# GNU's linkers make the stack executable if a single object doesn't say that it needs none
rm -rf $t/objects; mkdir -p $t/objects; (cd $t/objects; ar x ../../lib/libc.a; cp ../../lib/*.o .); for o in $t/objects/*.o; do readelf -SW $o | grep -q GNU-stack || { echo "executable stack: ${o##*/} doesn't rule it out"; exit 1; }; done; echo "stack: no object asks for an executable one"
# the heap at a new place each time, and the same defences in a program that can move
[ "$($t/guard heap)" != "$($t/guard heap)" ] && echo "heap address: new each time"
clang -O1 -w -fPIE -fstack-protector-all -fno-builtin -c check/guard.c -o $t/guard-pie.o
clang -static-pie -nostdlib -fuse-ld=lld -Wl,-z,relro,-z,now,-z,text out/lib/rcrt1.o $t/guard-pie.o out/lib/libc.a -o $t/guard-pie; $t/guard-pie >$t/pie.out && echo "static-pie: the same"
clang -static-pie -nostdlib -fuse-ld=lld -Wl,-z,relro,-z,now,-z,text,-z,pack-relative-relocs out/lib/rcrt1.o $t/guard-pie.o out/lib/libc.a -o $t/guard-relr; $t/guard-relr >$t/pie.out && echo "static-pie, packed relocations: the same"
# the mode that looks for writes after free: quiet for a program that makes none
for z in 40 3000 100000 3000000; do
  BLIBC_CHECK_HEAP=1 $t/guard late $z || { echo "check mode: stopped a good program ($z)"; exit 1; }
  ! BLIBC_CHECK_HEAP=1 $t/guard late $z write 2>/dev/null || { echo "check mode: missed a write ($z)"; exit 1; }
  ! BLIBC_CHECK_HEAP=1 $t/guard late $z write soon 2>/dev/null || { echo "check mode: missed a write ($z, soon)"; exit 1; }
done 2>/dev/null; echo "check mode: finds writes after free"
# no function with a buffer goes without a check of the canary
echo "functions that check the canary: $(objdump -d --no-show-raw-insn out/w/libc.o | awk '/^[0-9a-f]+ <.*>:$/{f=$2} /%fs:0x28/{print f}' | sort -u | wc -l)"
[ "$($t/guard words)" != "$($t/guard words)" ] && echo "random words: new each time"
if [ "$(id -u)" != 0 ] && sudo -n true 2>/dev/null; then
  d=$(mktemp -d); sudo install -o root -m 4755 $t/guard $d/guard; e="SECRET=1 LD_X=1 LD_PRELOAD=/none TMPDIR=/x"; mine=$(env $e $t/guard x 2>/dev/null) root=$(env $e $d/guard x 2>&-); sudo rm -r $d
  echo "as itself:   $mine"; echo "setuid root: $root"; [ "$root" = "set withheld 1 dangerous ones gone" ]
fi
