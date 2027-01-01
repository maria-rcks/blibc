#!/bin/bash
# bench/build.sh OPP [apps]: links every program of the table with each library, into out/bench. OPP is the folder of
# bench/opponents.sh. The same compiler, options and linker for all; musl's programs are compiled with musl's headers.
# With apps, build just the allocator and Lua, SQLite and zstd comparisons.
set -uo pipefail; cd "$(dirname "$0")/.."; O=$(realpath "$1") B=$PWD/out/bench R=$PWD/out/lib; mkdir -p "$B"/{o,om,bin}
G=$O/deb/libc6-dev/usr/lib/x86_64-linux-gnu M=$O/deb/musl-dev/usr/lib/x86_64-linux-musl; MI="-nostdinc -isystem $O/deb/musl-dev/usr/include/x86_64-linux-musl -isystem $(gcc -print-file-name=include) -idirafter $B/kernel"
mkdir -p "$B/kernel"; for d in linux asm-generic mtd; do ln -sfn /usr/include/$d "$B/kernel/$d"; done; ln -sfn /usr/include/x86_64-linux-gnu/asm "$B/kernel/asm"
gcc_="$(gcc -print-libgcc-file-name) $(gcc -print-file-name=libgcc_eh.a)" beg=$(gcc -print-file-name=crtbeginT.o) end=$(gcc -print-file-name=crtend.o)
# link LIBRARY OUTPUT OBJECTS...
link() { local l=$1 o=$2; shift 2; case $l in
  blibc) ld.lld -static --gc-sections --eh-frame-hdr -o "$o" "$R/crt1.o" "$@" --start-group "$R/libc.a" $gcc_ --end-group ;;
  glibc) ld.lld -static --gc-sections --eh-frame-hdr -o "$o" "$G/crt1.o" "$G/crti.o" "$beg" "$@" --start-group "$G/libc.a" "$G"/libm-2.*.a "$G/libmvec.a" "$G/libresolv.a" $gcc_ --end-group "$end" "$G/crtn.o" ;;
  musl) ld.lld -static --gc-sections --eh-frame-hdr -o "$o" "$M/crt1.o" "$M/crti.o" "$beg" "$@" --start-group "$M/libc.a" $gcc_ --end-group "$end" "$M/crtn.o" ;;
  llvm) link glibc "$o" "$@" "$O"/deb/llvm/usr/lib/llvm-*/lib/libllvmlibc.a ;;
  mimalloc) link glibc "$o" "$@" "$O/mimalloc/b/libmimalloc.a" ;; jemalloc) link glibc "$o" "$@" "$O/jemalloc/lib/libjemalloc.a" ;;
  tcmalloc) link glibc "$o" "$@" "$O/tcmalloc/.libs/libtcmalloc_minimal.a" "$(g++ -print-file-name=libstdc++.a)" ;; esac 2>"$o.err" || { echo "no $(basename "$o"): $(grep -oE 'undefined symbol: [^ ]*|duplicate symbol: [^ ]*' "$o.err" | sort -u | head -8 | tr '\n' ' ')"; rm -f "$o"; }; }
# cc NAME OPTIONS SOURCES...: objects in o/NAME and om/NAME
cc() { local n=$1 f=$2; shift 2; [ -f "$B/o/$n/.done" ] && return; rm -rf "$B/o/$n" "$B/om/$n"; mkdir -p "$B/o/$n" "$B/om/$n"; for s in "$@"; do echo "$s"; done | xargs -P"$(nproc)" -I{} sh -c 'o=$(basename {}); gcc -w '"$f"' -c {} -o '"$B/o/$n"'/$o.o || echo "glibc: {}"; gcc -w '"$MI $f"' -c {} -o '"$B/om/$n"'/$o.o || echo "musl: {}"' 2>&1 | grep -E 'error|^glibc|^musl' | head -8; touch "$B/o/$n/.done"; }
each() { local n=$1; shift; for l in "$@"; do d=o; [ "$l" = musl ] && d=om; link "$l" "$B/bin/$n.$l" "$B/$d/$n"/*.o ${PIN:-} & done; wait; }
# PIN: the same addresses for the test program in every library. The same code ran up to a quarter slower at others
rm -f "$B"/o/{func,alloc,idle,replay,hello,print}/.done; LIBS="blibc glibc musl" HEAPS="blibc glibc musl mimalloc jemalloc tcmalloc"
# Use the same static, Blood-built libc in the timing process for every competitor.
gcc -O2 -c bench/spawn.c -o "$B/spawn.o" || exit 1
link blibc "$B/spawn" "$B/spawn.o"
[ -x "$B/spawn" ] || exit 1
cc alloc "-O2 -fno-builtin" bench/alloc.c; cc idle "-O2 -fno-builtin" bench/idle.c
each alloc $HEAPS; each idle $HEAPS
# real programs
cc lua "-O2 -std=gnu99 -DLUA_USE_POSIX" $(ls "$O"/lua/*.c | grep -vE '/(luac|onelua|ltests)\.c$'); cc sqlite "-O2 -DSQLITE_OMIT_LOAD_EXTENSION -I$O/sqlite" "$O"/sqlite/{sqlite3,shell}.c
Z=$O/zstd; cc zstd "-O3 -DZSTD_MULTITHREAD -DZSTD_LEGACY_SUPPORT=0 -DBACKTRACE_ENABLE=0 -I$Z/lib -I$Z/lib/common -I$Z/programs" "$Z"/lib/{common,compress,decompress,dictBuilder}/*.c "$Z"/lib/decompress/*.S "$Z"/programs/*.c
for p in lua sqlite zstd; do each $p $HEAPS; done
if [ "${2:-}" = apps ]; then
  for p in alloc idle lua sqlite zstd; do for l in $HEAPS; do
    [ -x "$B/bin/$p.$l" ] || exit 1
  done; done
  exit 0
fi
echo 'int write(int, const void *, unsigned long); int main(void) { write(1, "hello\n", 6); return 0; }' >"$B/hello.c"; echo '#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int c, char **v) { char *volatile p = malloc(100); snprintf(p, 100, "%s, %d words, %.2f", "hello", c, c * 1.5); puts(p); free(p); return 0; }' >"$B/print.c"
printf '.globl _start\n_start: mov $231, %%eax\nxor %%edi, %%edi\nsyscall\n' >"$B/none.s"; gcc -c "$B/none.s" -o "$B/none.o"; ld.lld -static -o "$B/bin/none" "$B/none.o"
cc func "-O2 -fno-builtin -falign-functions=4096 -falign-loops=64" bench/func.c; cc replay "-O2 -fno-builtin -falign-functions=4096 -falign-loops=64" bench/replay.c; cc hello -O2 "$B/hello.c"; cc print -O2 "$B/print.c"
PIN='-Ttext=0x400000 -Tbss=0x800000'; each func $LIBS llvm; each replay $LIBS llvm; PIN=; each hello $LIBS; each print $LIBS llvm
for p in hello print; do gcc -o "$B/bin/$p.glibc-dynamic" "$B/o/$p/$p.c.o" -L"$O/deb/libc6/usr/lib/x86_64-linux-gnu" -Wl,-rpath,"$O/deb/libc6/usr/lib/x86_64-linux-gnu" -Wl,-dynamic-linker,"$O/deb/libc6/usr/lib/x86_64-linux-gnu/ld-linux-x86-64.so.2"; ld.lld --dynamic-linker "$O/deb/musl/usr/lib/x86_64-linux-musl/libc.so" -o "$B/bin/$p.musl-dynamic" "$M/crt1.o" "$M/crti.o" "$B/om/$p/$p.c.o" "$O/deb/musl/usr/lib/x86_64-linux-musl/libc.so" "$M/crtn.o"; done
# where each program asks the processor what it can do, for bench/hide.c
gcc -O2 -w -static bench/hide.c -o "$B/hide"; for l in $LIBS llvm; do objdump -d --no-show-raw-insn "$B/bin/func.$l" | awk '$2=="cpuid"{sub(":", "", $1); print $1}' >"$B/bin/func.$l.cpuid"; done
# the allocator programs of mimalloc-bench that are C
H=$O/mimalloc-bench/bench; cc cfrac "-O3 -DNOMEMOPT=1 -std=gnu89" $(ls "$H"/cfrac/*.c | grep -vE '/(getopt|pfactor)\.c$'); cc espresso "-O3 -std=gnu89" "$H"/espresso/*.c
cc mstress "-O3" "$H/mstress/mstress.c"
for p in cfrac espresso mstress; do each $p $HEAPS; done
# busybox, which has a build of its own: once with each kind of headers
bb() { local d=$B/$1/busybox cc=$2; [ -f "$d/.done" ] || { rm -rf "$d"; cp -r "$O/busybox" "$d"; (cd "$d" && make defconfig && sed -i -E 's/^# CONFIG_STATIC is not set/CONFIG_STATIC=y/; s/^CONFIG_(TC|FEATURE_TC_INGRESS|SSL_CLIENT|FEATURE_WGET_HTTPS)=y/# CONFIG_\1 is not set/' .config && { yes "" | make oldconfig; true; } && make -k -j"$(nproc)" CC="$cc" HOSTCC=gcc SKIP_STRIP=y) >"$d.log" 2>&1; touch "$d/.done"; }; }
bbobjs() { (cd "$B/$1/busybox" && find "$PWD" -name built-in.o -not -path '*/scripts/*' -size +0; find "$PWD" -name lib.a -not -path '*/scripts/*'); }
bb o gcc & bb om "gcc $MI" & wait
for l in $LIBS; do d=o; [ "$l" = musl ] && d=om; link "$l" "$B/bin/busybox.$l" --start-group $(bbobjs $d) --end-group; done
# redis, with the C library's own malloc; the program that asks it is always the one built with glibc
rd() { local d=$B/$1/redis cc=$2; [ -f "$d/.done" ] || { rm -rf "$d"; cp -r "$O/redis" "$d"; make -C "$d" -j"$(nproc)" MALLOC=libc USE_SYSTEMD=no BUILD_TLS=no OPTIMIZATION=-O2 CC="$cc" >"$d.log" 2>&1; touch "$d/.done"; }; }
rd o gcc; rd om "gcc $MI"
for l in $LIBS; do d=$B/o/redis; [ "$l" = musl ] && d=$B/om/redis; (cd "$d/src" && link "$l" "$B/bin/redis.$l" $(grep '^REDIS_SERVER_OBJ=' Makefile | cut -d= -f2) hnsw.o vset.o vset_config.o $(ls ../deps/*/*.a) ../deps/lua/src/liblua.a); done; cp "$B/o/redis/src/redis-benchmark" "$B/redis-ask" 2>/dev/null
ls "$B/bin" | grep -v err | tr '\n' ' '; echo
