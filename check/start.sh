#!/bin/bash
# check/start.sh [RUNS] [MORE PROGRAMS...]: start-up of the same small C program on each library
set -euo pipefail; cd "$(dirname "$0")/.."; t=out/check/start; mkdir -p $t; r=${1:-3000}; shift || true
cat >$t/none.s <<'E'
.globl _start
_start: mov $231,%eax
 xor %edi,%edi
 syscall
E
cat >$t/hello.c <<'E'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int c, char **v) { char *p = malloc(100); snprintf(p, 100, "hello %s %d", c > 1 ? v[1] : "world", c); puts(p); free(p); return 0; }
E
clang -nostdlib -static $t/none.s -o $t/none
clang -O2 -c $t/hello.c -o $t/hello.o
clang -static -nostdlib -fuse-ld=lld -Wl,--gc-sections -s out/lib/crt1.o $t/hello.o out/lib/libc.a -o $t/hello-blibc
clang -static -s $t/hello.o -o $t/hello-glibc-static
clang -s $t/hello.o -o $t/hello-glibc-dynamic
musl-gcc -O2 -s -static $t/hello.c -o $t/hello-musl-static
musl-gcc -O2 -s $t/hello.c -o $t/hello-musl-dynamic
clang -O2 check/start.c -o $t/start
$t/start "$r" $t/none $t/hello-blibc $t/hello-musl-static $t/hello-glibc-static $t/hello-musl-dynamic $t/hello-glibc-dynamic "$@"
