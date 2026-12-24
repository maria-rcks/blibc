#!/bin/bash
# check/debian.sh [blibc-many]: Debian's own programs, unchanged, on the shared library. Each line of check/debian.list runs in a fresh
# container on glibc and in another where only glibc's files were replaced by out/lib/libc.so.6, and both answers are
# compared. blibc-many has a list of its own, check/many.list, and an image of 5 GB: databases, compilers, mathematics, media. Writes out/check/debian/result: package, version, what became of it. check/known/debian has the lines that
# may fail, by their first differing line. FOREIGN=1 gives every program a malloc of its own (check/foreign.c), which ends it when
# the library mixes up whose memory is whose. Which library answered is proven, not assumed: out/lib/libc.so.6 must be blibc, and
# Debian's own cat must have that very file in memory, and nothing of glibc's. The last line has its sha256. Needs docker.
# The library never replaces anything outside a container.
set -uo pipefail; cd "$(dirname "$0")/.."; img=${1:-blibc-debian} list=check/debian.list; [ "$img" != blibc-many ] || list=check/many.list; t=$PWD/out/check/$(basename $list .list); rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"/{g,b}
[ "$img" != blibc-many ] || docker image inspect "$img" >/dev/null 2>&1 || docker build -q -t "$img" - >/dev/null <<'D' || exit 1
FROM debian:trixie
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends bash git python3 python3-numpy perl vim-tiny curl wget openssh-client rsync gawk jq tmux strace gdb gcc g++ clang cmake ninja-build cargo golang-go ruby php-cli lua5.4 postgresql redis-server ffmpeg imagemagick gnuplot-nox man-db sudo systemd procps iproute2 iputils-ping nftables ghostscript poppler-utils r-base-core octave-dev sox flac xz-utils unzip 7zip gnupg openssl btrfs-progs e2fsprogs parted qemu-utils valgrind elfutils binutils busybox-static >/dev/null 2>&1; mkdir /b; cp /bin/busybox /b/busybox
D
docker image inspect "$img" >/dev/null 2>&1 || docker build -q -t "$img" - >/dev/null <<'D'
FROM debian:trixie
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends git python3 perl bc sqlite3 file procps openssl xz-utils zstd binutils netbase bsdextrautils uuid-runtime strace gdb nodejs busybox-static >/dev/null 2>&1; mkdir /b; cp /bin/busybox /b/busybox
D
pre=; [ -z "${FOREIGN:-}" ] || { docker image inspect blibc-build >/dev/null 2>&1 || check/dl.sh >/dev/null 2>&1; docker run --rm -v "$PWD/check:/c:ro" -v "$t:/t" blibc-build gcc -O1 -w -fno-builtin -shared -fPIC /c/foreign.c -o /t/foreign.so || exit 1; pre="/usr/bin/env LD_PRELOAD=/t/foreign.so"; }
so=$(sha256sum <out/lib/libc.so.6 | cut -d' ' -f1); [ -n "$so" ] && grep -qa 'blibc: internal check failed' out/lib/libc.so.6 || { echo "out/lib/libc.so.6 (sha256 $so) is not blibc, so nothing was compared"; exit 1; }
cp out/lib/libc.so.6 "$t/"; grep -v '^#' $list >"$t/list"
# inside: busybox only swaps the files and starts the lines, four at a time. Debian's bash runs them: busybox's shell would take
# its own ls, sort and grep instead of Debian's, and every line would pass
cat >"$t/run.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; o=/t/$1
if [ $1 = b ]; then $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; fi
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C HOSTNAME=x B o PRE="$2"
# which files Debian's cat has in memory as its C library and loader, by their contents
who() { /bin/cat /proc/self/maps >/tmp/maps; echo "cat ends with $?"; $B awk '$6 ~ /^\// && $6 !~ /\/cat$/ {print $6}' /tmp/maps | $B grep -E '/(lib(blibc|c|m|pthread|dl|rt|util|resolv|anl)|ld-linux[^/]*)[.]so[^/]*$' | $B sort -u | $B xargs -r $B sha256sum; }; who >$o/who
[ $1 = g ] || $B grep -q 'ends with 0' $o/who || exit
$B awk -F'\t' '{print NR}' /t/list | $B xargs -P4 -n1 $B sh -c '$B sed -n "${0}p" /t/list | $B cut -f2- >$o/$0.sh; $B mkdir -p /w/$0; cd /w/$0; $B timeout -s KILL 20 $PRE /bin/bash $o/$0.sh >$o/$0 2>&1; echo "exit $?" >>$o/$0'
I
for l in g b; do docker run --rm --hostname x --entrypoint /b/busybox -v "$t:/t" "$img" sh /t/run.sh $l "$pre" & done; wait
grep -q 'ends with 0' "$t/b/who" 2>/dev/null || { echo "with out/lib/libc.so.6 (sha256 $so) in glibc's place not even Debian's cat runs: $(cat "$t/b/who" 2>/dev/null)"; exit 1; }
[ "$(sed 1d "$t/b/who")" = "$so  /usr/lib/x86_64-linux-gnu/libblibc.so" ] && ! grep -q "$so\|libblibc" "$t/g/who" && grep -q '/libc.so.6$' "$t/g/who" || { echo "it isn't certain which library answered. In the place of blibc (sha256 $so):"; cat "$t/b/who"; echo "in the place of glibc:"; cat "$t/g/who"; exit 1; }
docker run --rm --entrypoint /b/busybox "$img" cat /var/lib/dpkg/status | awk '/^Package: /{p=$2} /^Version: /{print p, $2}' >"$t/versions"
# a line that already fails on glibc proves nothing
grep -laE 'command not found|No such file|invalid option|Traceback|^exit (1[02-9][0-9]|2[0-9])' "$t"/g/[0-9]* | grep -v '\.sh$' | while read -r f; do echo "$list, line $(basename "$f") of the commands, fails on glibc: $(grep -aE 'not found|No such|invalid|Traceback|^exit' "$f" | head -1)"; done | tee "$t/useless"
i=0; while IFS=$'\t' read -r p c; do i=$((i + 1)); v=$(awk -v p="$p" '$1==p{print $2}' "$t/versions"); if cmp -s "$t/g/$i" "$t/b/$i"; then echo "same	$i	$p $v"; else w=$(diff -a "$t/g/$i" "$t/b/$i" | grep -a '^>' | head -1 | cut -c3-160); echo "differs	$i	$p $v	$w"; fi; done <"$t/list" >"$t/result"
awk -F'\t' '{n[$1]++} END{print n["same"]+0 " of " NR " lines of Debian'"'"'s programs give the same answer as on glibc. blibc answered: sha256 '"$so"'"}' "$t/result"; [ ! -s "$t/useless" ] || exit 1; new=$(grep '^differs' "$t/result" | cut -f3- | { [ -f check/known/debian ] && grep -vFf <(grep -v '^#' check/known/debian) || cat; }); [ -z "$new" ] || { echo "$new" | cut -c1-230; exit 1; }
