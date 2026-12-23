#!/bin/bash
# bench/shared.sh OPP [RUNS]: what it costs to start a program with shared libraries, on Debian's glibc, blibc and musl. All run in one
# container, on one processor, each once in every round and in a new random order. The programs for glibc and blibc are the same file but for
# the path of the loader. Prints rows for bench/table.py: microseconds from vfork to the end, page faults, system calls. Needs docker and
# the images of check/debian.sh.
set -uo pipefail; cd "$(dirname "$0")/.."; O=$(realpath "$1") N=${2:-300} t=$PWD/out/bench/shared; docker run --rm --entrypoint /b/busybox -v "$PWD/out:/o" blibc-debian rm -rf /o/bench/shared 2>/dev/null; mkdir -p "$t/s"
gcc -O2 -w -static bench/spawn.c -o "$t/spawn"; cp ${LIBC:-out/lib/libc.so.6} "$t/libc.so.6"; mkdir -p "$t/m"; cp "$O"/deb/musl/usr/lib/x86_64-linux-musl/libc.so "$t/m/"; M=$O/deb/musl-dev/usr
# 50 libraries of 40 functions: each function calls one of the libraries before it and one of libc, and a table points at all of them
python3 - "$t/s" <<'P'
import sys
for i in range(50):
    f = open(f'{sys.argv[1]}/l{i}.c', 'w')
    f.write('unsigned long strlen(const char *); int atoi(const char *); void *memcpy(void *, const void *, unsigned long); extern char **environ;\n')
    for k in range(40):
        j = (i * 7 + k * 3) % i if i else 0
        if i: f.write(f'int lib{j}_function_number_{k}(int);\n')
        f.write(f'int lib{i}_function_number_{k}(int x) {{ return x + {"lib%d_function_number_%d(x)" % (j, k) if i else "0"} + {["strlen(*environ)", "atoi(*environ)", "(memcpy(&x, environ, 4) != 0)"][k % 3]}; }}\n')
    f.write(f'int (*lib{i}_table[])(int) = {{' + ', '.join(f'lib{i}_function_number_{k}' for k in range(40)) + '};\n')
for n in (0, 1, 5, 50):
    open(f'{sys.argv[1]}/m{n}.c', 'w').write(''.join(f'int lib{i}_function_number_0(int);\n' for i in range(n)) + 'int main(int c, char **v) { return c > 1 ? 0' + ''.join(f' + lib{i}_function_number_0(c)' for i in range(n)) + ' : 0; }\n')
P
# each library names those it calls, so they are linked in order
export S=$t/s; one() { local d=$t/$1 i j; shift; mkdir -p "$d"; for i in $(seq 0 49); do need=$(for k in $(seq 0 39); do [ $i -gt 0 ] && echo "-ll$(((i * 7 + k * 3) % i))"; done | sort -u | tr '\n' ' '); gcc -O2 -w -fPIC -shared -nostdlib "$@" $S/l$i.c -o "$d/libl$i.so" -Wl,-soname,libl$i.so -L"$d" $need -Wl,-rpath,/t/$(basename "$d"); done; }
one g & one m & wait
# the programs, with Debian's own crt and libc for glibc
cat >"$t/link.sh" <<'I'
cd /t; for n in 0 1 5 50; do gcc -O2 -w s/m$n.c -o p$n.glibc -Lg $(for i in $(seq 0 $((n - 1))); do echo -ll$i; done) -Wl,--as-needed -Wl,-rpath,/t/g -Wl,-z,relro; done
for f in p0 p1 p5 p50; do sed 's#/lib64/ld-linux-x86-64.so.2#/bli64/ld-linux-x86-64.so.2#' $f.glibc >$f.blibc; chmod +x $f.blibc; done
I
docker run --rm -v "$t:/t" blibc-build bash /t/link.sh
for n in 0 1 5 50; do gcc -O2 -w -nostdinc -c "$t/s/m$n.c" -o "$t/m$n.o"; ld.lld --dynamic-linker /t/m/libc.so -o "$t/p$n.musl" $M/lib/x86_64-linux-musl/crt1.o $M/lib/x86_64-linux-musl/crti.o "$t/m$n.o" -L"$t/m" $(for i in $(seq 0 $((n - 1))); do echo -ll$i; done) -rpath /t/m -l:libc.so $M/lib/x86_64-linux-musl/crtn.o; done
cat >"$t/in.sh" <<'I'
B=/b/busybox; $B mkdir -p /bli64 /w /usr/blib; $B cp /t/libc.so.6 /bli64/ld-linux-x86-64.so.2; for p in git python3.13 node bash; do $B sed 's#/lib64/ld-linux-x86-64.so.2#/bli64/ld-linux-x86-64.so.2#' /usr/bin/$p >/usr/blib/$p; $B chmod +x /usr/blib/$p; done; export PATH=/usr/bin:/bin LC_ALL=C HOME=/w; cd /w
small="/t/p0.glibc /t/p0.blibc /t/p0.musl /t/p1.glibc /t/p1.blibc /t/p1.musl /t/p5.glibc /t/p5.blibc /t/p5.musl /t/p50.glibc /t/p50.blibc /t/p50.musl"; set --; for f in $small; do set -- "$@" $f; done
ONE_CPU=${CPU:-3} /t/spawn $1n "$@" >/dev/null 2>&1; ONE_CPU=3 /t/spawn NRUNS "$@" >/w/a; ONE_CPU=3 /t/spawn $((NRUNS / 6 + 5)) "/usr/bin/git --version" "/usr/blib/git --version" "/usr/bin/bash -c :" "/usr/blib/bash -c :" "/usr/bin/python3.13 -c pass" "/usr/blib/python3.13 -c pass" >/w/b; /t/spawn $((NRUNS / 15 + 3)) "/usr/bin/node -e 0" "/usr/blib/node -e 0" >/w/c
$B cat /w/a /w/b /w/c
I
sed -i "s/NRUNS/$N/g; /^ONE_CPU=\${CPU/s/^ONE_CPU=\${CPU:-3} [^;]*; //" "$t/in.sh"
printf '%s\n' libraries-{0,1,5,50}/{glibc,blibc,musl} git/{glibc,blibc} bash/{glibc,blibc} python3/{glibc,blibc} node/{glibc,blibc} >"$t/names"
docker run --rm --entrypoint /b/busybox -v "$t:/t" blibc-debian sh /t/in.sh >"$t/out" 2>"$t/err"
# a program that fails is fast, and must not have a time
if [ -s "$t/err" ]; then echo "bench/shared.sh: these failed, so there are no numbers:" >&2; sort "$t/err" | uniq -c | sort -rn | head -12 >&2; exit 1; fi
paste "$t/names" "$t/out" | awk -F'\t' '{split($1, a, "/"); printf "shared\tbest\t%s\t%s\t%s\nshared\tbest\t%s\t%s/faults\t%s\n", a[2], a[1], $3, a[2], a[1], $4}'
