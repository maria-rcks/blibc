#!/bin/bash
# check/strings.sh [ROUNDS]: one process for each processor, each with its own seed. Needs build/build.sh before, with KEEP=1.
set -euo pipefail; cd "$(dirname "$0")/.."
b=$(ls -d /usr/lib/llvm-*/bin | sort -V | tail -1) t=out/check; mkdir -p $t; rm -f $t/strings.*
# every public name gets my_ in front, so that both libraries fit in one program
nm --defined-only -g out/w/libc.o out/w/arch.o out/w/text.o | awk 'NF==3{print $3" my_"$3}' | grep -v ' my_blp_' | sort -u >$t/names
$b/llvm-objcopy --redefine-syms=$t/names out/w/libc.o $t/libc.o; $b/llvm-objcopy --redefine-syms=$t/names out/w/arch.o $t/arch.o; $b/llvm-objcopy --redefine-syms=$t/names out/w/text.o $t/text.o
printf '%s\n' '__preinit_array_start __preinit_array_end' >/dev/null
$b/clang -O1 -fno-builtin -w check/strings.c $t/libc.o $t/arch.o $t/text.o -fuse-ld=lld -Wl,--gc-sections -Wl,-z,undefs -o $t/strings
bad=$(seq "$(nproc)" | xargs -P"$(nproc)" -I{} sh -c "$t/strings ${1:-60000} {} >$t/strings.{} 2>&1 || { echo seed {}: exit \$?; tail -3 $t/strings.{}; }"); echo "$bad"
cat $t/strings.* | sort | uniq -c
[ -z "$bad" ]
