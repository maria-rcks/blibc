#!/bin/bash
# check/debian.sh [IMAGE]: Debian's own programs, unchanged, on the shared library. Each line of check/debian.list runs in a fresh
# container on glibc and in another where only glibc's files were replaced by out/lib/libc.so.6, and both answers are
# compared. Writes out/check/debian/result: package, version, what became of it. check/known/debian has the lines that
# may fail, by their first differing line. FOREIGN=1 gives every program a malloc of its own (check/foreign.c), which ends it when
# the library mixes up whose memory is whose. Needs docker. The library never replaces anything outside a container.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/debian; rm -rf "$t"; mkdir -p "$t"/{g,b}; img=${1:-blibc-debian}
docker image inspect "$img" >/dev/null 2>&1 || docker build -q -t "$img" - >/dev/null <<'D'
FROM debian:trixie
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends git python3 perl bc sqlite3 file procps openssl xz-utils zstd binutils netbase bsdextrautils uuid-runtime strace gdb nodejs busybox-static >/dev/null 2>&1; mkdir /b; cp /bin/busybox /b/busybox
D
pre=; [ -z "${FOREIGN:-}" ] || { docker image inspect blibc-build >/dev/null 2>&1 || check/dl.sh >/dev/null 2>&1; docker run --rm -v "$PWD/check:/c:ro" -v "$t:/t" blibc-build gcc -O1 -w -fno-builtin -shared -fPIC /c/foreign.c -o /t/foreign.so || exit 1; pre="/usr/bin/env LD_PRELOAD=/t/foreign.so"; }
cp out/lib/libc.so.6 "$t/"; grep -v '^#' check/debian.list >"$t/list"
# inside: busybox only swaps the files and starts the lines, four at a time. Debian's bash runs them: busybox's shell would take
# its own ls, sort and grep instead of Debian's, and every line would pass
cat >"$t/run.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; o=/t/$1
if [ $1 = b ]; then $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; fi
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C HOSTNAME=x B o PRE="$2"
$B awk -F'\t' '{print NR}' /t/list | $B xargs -P4 -n1 $B sh -c '$B sed -n "${0}p" /t/list | $B cut -f2- >$o/$0.sh; $B mkdir -p /w/$0; cd /w/$0; $B timeout -s KILL 20 $PRE /bin/bash $o/$0.sh >$o/$0 2>&1; echo "exit $?" >>$o/$0'
I
for l in g b; do docker run --rm --hostname x --entrypoint /b/busybox -v "$t:/t" "$img" sh /t/run.sh $l "$pre" & done; wait
docker run --rm --entrypoint /b/busybox "$img" cat /var/lib/dpkg/status | awk '/^Package: /{p=$2} /^Version: /{print p, $2}' >"$t/versions"
# a line that already fails on glibc proves nothing
grep -laE 'command not found|No such file|invalid option|Traceback|^exit (1[02-9][0-9]|2[0-9])' "$t"/g/[0-9]* | grep -v '\.sh$' | while read -r f; do echo "check/debian.list, line $(basename "$f") of the commands, fails on glibc: $(grep -aE 'not found|No such|invalid|Traceback|^exit' "$f" | head -1)"; done | tee "$t/useless"
i=0; while IFS=$'\t' read -r p c; do i=$((i + 1)); v=$(awk -v p="$p" '$1==p{print $2}' "$t/versions"); if cmp -s "$t/g/$i" "$t/b/$i"; then echo "same	$i	$p $v"; else w=$(diff -a "$t/g/$i" "$t/b/$i" | grep -a '^>' | head -1 | cut -c3-160); echo "differs	$i	$p $v	$w"; fi; done <"$t/list" >"$t/result"
awk -F'\t' '{n[$1]++} END{print n["same"]+0 " of " NR " lines of Debian'"'"'s programs give the same answer as on glibc"}' "$t/result"; [ ! -s "$t/useless" ] || exit 1; new=$(grep '^differs' "$t/result" | cut -f3- | { [ -f check/known/debian ] && grep -vFf <(grep -v '^#' check/known/debian) || cat; }); [ -z "$new" ] || { echo "$new" | cut -c1-230; exit 1; }
