#!/bin/bash
# check/small.sh: the smallest static program, one that only calls write, must not carry what it never uses: neither the
# allocator nor threads nor the loader. The limit is its size, stripped, when this was last looked at, with a little room. It was 10800
# until streams could be given back when their thread is cancelled: `exit` writes what waits in them, and brings that along.
set -euo pipefail; cd "$(dirname "$0")/.."; ls out/w/part*.o >/dev/null 2>&1 && { echo "a quick build has another size"; exit 0; }; t=out/check/small; mkdir -p $t; limit=12000
echo 'int write(int, const void *, unsigned long); int main(void) { write(1, "hello\n", 6); return 0; }' >$t/hello.c
gcc -w -O2 -c $t/hello.c -o $t/hello.o; ld.lld -static --gc-sections -o $t/hello out/lib/crt1.o $t/hello.o out/lib/libc.a
[ "$($t/hello)" = hello ]; strip -o $t/stripped $t/hello; n=$(stat -c %s $t/stripped)
echo "the smallest static program: $n bytes, limit $limit"
[ "$n" -le $limit ] || { echo "the largest pieces:"; nm -S --size-sort $t/hello | tail -12 | cut -c18-120; exit 1; }
