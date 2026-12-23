#!/bin/bash
# bench/calls.sh [PROGRAM...]: what Debian's own programs ask of their C library. Runs them on Debian's glibc with
# bench/calls.c in front of it, and leaves in out/bench/calls: PROGRAM.calls, for bench/table.py --felt, and tr/PROGRAM.FUNCTION,
# sequences of real calls for the program replay of bench/build.sh. Without names: all of them. Needs docker and the image that
# check/debian.sh makes, and for T3 Code that of check/t3code.sh.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/bench/calls img=${IMAGE:-blibc-debian}; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was measured"; exit 1; }; mkdir -p "$t/tr"
gcc -O2 -w -shared -fPIC -o "$t/calls.so" bench/calls.c || exit 1; cp bench/work.* "$t/"
if [ -s out/bench/data/text ]; then head -c 1500000 out/bench/data/text; else cat bench/*.c src/*.blood; fi >"$t/lines"
cat >"$t/in.sh" <<'I'
export HOME=/w PATH=/usr/bin:/bin LC_ALL=C.UTF-8 GIT_PAGER=cat; mkdir -p /w/r; cd /w/r; me='-c user.name=t -c user.email=t@t'
C() { local n=$1; shift; CALLS_TRACE=/t/tr/$n CALLS_OUT=/t/$n.calls LD_PRELOAD=/t/calls.so "$@" >/dev/null 2>/w/err || { echo "$n: $*"; head -2 /w/err; }; }
do_git() { git init -q .; for i in $(seq 25); do mkdir -p d$i; for j in $(seq 25); do seq $i $((i * j)) >d$i/f$j; done; git add .; git $me commit -qm "change $i"; done; echo x >>d1/f1
  C git git status; C git git log --stat; C git git diff; C git git grep -n 77; C git git blame d9/f9; C git git $me commit -qam x; }
do_python3() { C python3 python3 /t/work.py 30000; C python3 python3 -c "import json, re, asyncio, http.client, subprocess, argparse, logging, typing, dataclasses"; }
do_node() { C node node /t/work.js 60000; }
do_bash() { C bash bash /t/work.sh 20000; }
do_perl() { C perl perl /t/work.pl 100000; }
do_coreutils() { C coreutils sort /t/lines; C coreutils ls -lR /usr/share; C coreutils wc /t/lines; }
do_grep() { C grep grep -nE "[a-z]+_t (size|len)" /t/lines; }
do_sed() { C sed sed "s/[a-z]*_t/<&>/g" /t/lines; }
do_sqlite3() { C sqlite3 sqlite3 :memory: </t/work.sql; }
do_$1
I
# T3 Code's server, while its page is used as in check/t3code.sh, whose image it takes
t3code() { docker run --rm --hostname x --entrypoint /b/busybox -v "$PWD/check/t3code:/t:ro" -v "$t:/c" -e CALLS_ONLY=serve -e CALLS_OUT=/c/t3code.calls -e CALLS_TRACE=/c/tr/t3code -e LD_PRELOAD=/c/calls.so blibc-t3code sh /t/run.sh use g | grep -a FAILED; }
if [ $# = 0 ] && docker image inspect blibc-t3code >/dev/null 2>&1; then t3code & fi
for p in ${@:-git python3 node bash perl coreutils grep sed sqlite3}; do docker run --rm --entrypoint /bin/bash -v "$t:/t" "$img" /t/in.sh "$p" & done; wait
docker run --rm --entrypoint /bin/chown -v "$t:/t" "$img" -R "$(id -u):$(id -g)" /t
wc -l "$t"/*.calls | tail -n +1; ls "$t/tr" | wc -l
