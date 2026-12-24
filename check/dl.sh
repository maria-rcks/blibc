#!/bin/bash
# check/dl.sh [IMAGE]: check/dl built on Debian, and run on glibc and on blibc in containers: the same words, in the same order.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/dl; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; cp check/dl/* "$t/"; mkdir "$t/new"; cp out/lib/libc.so.6 "$t/new/"
docker image inspect blibc-build >/dev/null 2>&1 || docker build -q -t blibc-build - >/dev/null <<'D'
FROM debian:trixie
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends gcc g++ libc6-dev busybox-static strace >/dev/null 2>&1; mkdir /b; cp /bin/busybox /b/busybox
D
cat >"$t/build.sh" <<'I'
cd /t; s="gcc -O1 -w -shared -fPIC libs.c"; $s -DDEEP -o libdeep.so; $s -DNEEDED -o libneeded.so -L. -ldeep -Wl,-rpath,'$ORIGIN'; $s -DLATE -o late.so -L. -ldeep -Wl,-rpath,'$ORIGIN'; $s -DFIXED -o fixed.so; $s -DBROKEN -Wl,-z,now -o broken.so; echo text >text.so
g++ -O1 -shared -fPIC throws.cc -o throws.so; gcc -O1 -w -rdynamic main.c -o main -L. -lneeded -ldeep -Wl,-rpath,'$ORIGIN' -Wl,--no-as-needed; ./main x >glibc.out 2>&1; echo "exit $?" >>glibc.out
gcc -O1 -w -fno-builtin -fno-stack-protector -shared -fPIC -DSECOND addresses.c -o second.so; gcc -O1 -w -fno-builtin -fno-pie -no-pie addresses.c -o fixed; gcc -O1 -w -fno-builtin -fPIE -pie addresses.c -o moving; for p in fixed moving; do ./$p; echo "$p: exit $?"; done >>glibc.out 2>&1
gcc -O1 -w logins.c -o logins -lutil; { ./logins; ./logins none; echo "logins: exit $?"; } >>glibc.out 2>&1
I
cat >"$t/run.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; $B cp /t/new/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; cd /t; $B timeout -s KILL 20 ./main x >blibc.out 2>&1; echo "exit $?" >>blibc.out; for p in fixed moving; do $B timeout -s KILL 20 ./$p; echo "$p: exit $?"; done >>blibc.out 2>&1; { $B timeout -s KILL 20 ./logins; $B timeout -s KILL 20 ./logins none; echo "logins: exit $?"; } >>blibc.out 2>&1
I
docker run --rm -v "$t:/t" blibc-build bash /t/build.sh && docker run --rm --entrypoint /b/busybox -v "$t:/t" blibc-build sh /t/run.sh
if diff -a "$t/glibc.out" "$t/blibc.out"; then echo "libraries at run time: $(wc -l <"$t/glibc.out") lines, the same as on glibc"; else exit 1; fi
