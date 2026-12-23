#!/bin/bash
# bench/debian.sh [ROUNDS]: Debian's own programs, unchanged, on Debian's glibc and on blibc, in turn. Prints the lines
# of bench/run.sh's results: part, kind, library, row, value. In each container only glibc's files differ, as in
# check/debian.sh, which must have run once to make the image. Needs docker. Time in microseconds, memory in KB.
set -uo pipefail; cd "$(dirname "$0")/.."; n=${1:-5} t=$PWD/out/bench/debian img=${IMAGE:-blibc-debian}; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was measured"; exit 1; }; mkdir -p "$t"
gcc -O2 -w -static bench/spawn.c -o "$t/spawn"; cp bench/work.* out/lib/libc.so.6 "$t/"; head -c 1500000 out/bench/data/text >"$t/lines" 2>/dev/null
cat >"$t/list" <<'L'
python3/start	/usr/bin/python3 -c pass
python3/work	/usr/bin/python3 /t/work.py 30000
perl/start	/usr/bin/perl -e 1
perl/work	/usr/bin/perl /t/work.pl 100000
node/start	/usr/bin/node -e 0
node/work	/usr/bin/node /t/work.js 60000
git/log	/usr/bin/git -C /w/r log --stat --format=%H
git/status	/usr/bin/git -C /w/r status --short
git/start	/usr/bin/git --version
bash/start	/usr/bin/bash -c :
bash/work	/usr/bin/bash /t/work.sh 20000
coreutils/sort	/usr/bin/sort /t/lines
grep/pattern	/usr/bin/grep -cE ^[a-z]+.*(size|len)[^a-z] /t/lines
sed/replace	/usr/bin/sed s/[a-z]*_t/<&>/g /t/lines
sqlite3/work	/usr/bin/sqlite3 :memory: </t/work.sql
xz/pack	/usr/bin/xz -2 -k -c /t/lines
L
cat >"$t/in.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu
if [ $1 = blibc ]; then $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; fi
export PATH=/usr/bin:/bin LC_ALL=C HOME=/w GIT_PAGER=cat; $B mkdir -p /w/r; cd /w/r
/usr/bin/git init -q . 2>/dev/null; for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do $B mkdir -p d$i; for j in 1 2 3 4 5 6 7 8 9; do echo "$i $j" >d$i/f$j; done; /usr/bin/git add . ; /usr/bin/git -c user.name=t -c user.email=t@t commit -qm $i; done 2>/dev/null; echo x >>d1/f1
cd /w; $B cut -f1 /t/list >/w/names; set --; while IFS= read -r l; do set -- "$@" "${l#*	}"; done </t/list
/t/spawn 5 "$@" 2>/w/err | $B paste /w/names - ; $B cat /w/err >&2
I
for ((r = 0; r < n; r++)); do for l in glibc blibc; do docker run --rm --entrypoint /b/busybox -v "$t:/t" "$img" sh /t/in.sh $l 2>>"$t/errors.$l" | while IFS=$'\t' read -r name best mid faults mem; do [ "$best" = -1.00 ] && continue; printf 'debian\tbest\t%s\t%s\t%s\ndebian\tbest\t%s\t%s/memory-KB\t%s\n' $l "$name" "$mid" $l "$name" "$mem"; done; done; done
sort "$t"/errors.* | uniq -c | head -8 >&2
