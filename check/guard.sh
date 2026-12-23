#!/bin/bash
# check/guard.sh: the library's defences. The setuid part needs sudo, so run it on a machine made for tests.
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check; mkdir -p $t
clang -O1 -w -fstack-protector-all -fno-builtin -c check/guard.c -o $t/guard.o
clang -static -nostdlib -fuse-ld=lld -Wl,-z,relro,-z,now out/lib/crt1.o $t/guard.o out/lib/libc.a -o $t/guard
$t/guard
[ "$($t/guard words)" != "$($t/guard words)" ] && echo "random words: new each time"
if [ "$(id -u)" != 0 ] && sudo -n true 2>/dev/null; then
  d=$(mktemp -d); sudo install -o root -m 4755 $t/guard $d/guard; echo "as itself:   $(SECRET=1 $t/guard x)"; echo "setuid root: $(SECRET=1 $d/guard x 2>&-)"; sudo rm -r $d
fi
