#!/bin/bash
# check/defend.sh: the loader's protections. Every check runs three times in containers: on out/lib/libc.so.6, where it must hold, and
# on the same sources with the protections cut out (check/defend/cut.py), where it must fail, so that a check that sees nothing is
# found out. What a set-uid program does is compared with glibc. Damaged libraries and caches must never crash the loader:
# check/defend.sh [N [SEED]] makes 2 * N such libraries (1500), and loads each by a short and by a long path. Then every single byte
# of three small ones is changed, to 9 values or, with BYTES=all, to all 255 others.
set -uo pipefail; cd "$(dirname "$0")/.."; root=$PWD t=$PWD/out/check/defend; docker run --rm --entrypoint /b/busybox -v "$PWD/out:/o" blibc-build rm -rf /o/check/defend 2>/dev/null; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"/{new,cut}; cp check/defend/* "$t/"; cp out/lib/libc.so.6 "$t/new/"; N=${1:-1500}
docker image inspect blibc-build >/dev/null 2>&1 || check/dl.sh >/dev/null 2>&1
# the undefended library
( d=$(mktemp -d); cp -r build crt prim src package.blood symbols.txt symbols-math.txt versions.txt "$d/"; python3 check/defend/cut.py "$d/src" && (cd "$d" && build/build.sh >"$t/cut.log" 2>&1); cp "$d/out/lib/libc.so.6" "$t/cut/"; rm -rf "$d" ) & docker run --rm -v "$t:/t" blibc-build bash /t/build.sh & wait
[ -f "$t/cut/libc.so.6" ] || { echo "the undefended library doesn't build:"; tail -3 "$t/cut.log"; exit 1; }
python3 -I check/defend/damage.py "$t/good.so" "$t/bad" "$N" ${2:-}
cat >"$t/run.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; w=$1; $B cp /t/$w/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; cd /t
t() { n=$1; shift; o=$($B timeout -s KILL 20 "$@" 2>&1); r=$?; echo "$n	$([ $r = 0 ] && echo held || echo open)	$(echo "$o" | $B tail -1 | $B cut -c1-120)"; }
t "read-only after binding" ./probe relro /t/good.so; t "nothing writable and executable" $B sh -c './probe maps && ./probe refuse ./wx.so'; t "executable stack refused" ./probe refuse ./stack.so; t "code with relocations refused" ./probe refuse ./textrel.so
t "canary and guard are random" $B sh -c 'a=$(./probe words) && b=$(./probe words) && set -- $a $b && [ $1 != $5 ] && [ $2 != $6 ]'; t "libraries at a new place each time" $B sh -c 'p() { ./probe relro ./good.so >/dev/null; $B env LD_PRELOAD=/t/good.so ./probe where; }; a=$(LD_PRELOAD=/t/good.so $B timeout 5 ./probe maps2 2>/dev/null); m() { LD_PRELOAD=/t/good.so ./probe base; }; x=$(m); y=$(m); echo "$x $y"; [ -n "$x" ] && [ "$x" != "$y" ]'
t "constructors once, with 16 threads" ./probe once ./once.so
cat >/tmp/group <<'G'
# each file by a short path and by a long one: what lies behind the library's own tables in memory is another thing each time
B=/b/busybox; cd $1; long=/t/bad/$($B printf '%0100d' 0 | $B sed 's|0|./|g')${1##*/}
for f in *.so; do for p in ./$f $long/$f; do o=$(/t/probe load $p 2>&1); r=$?; [ $r = 0 ] || { echo "damaged: $1/$f by a path of ${#p} ends with $r, $o"; exit; }; done; done
G
$B ls -d /t/bad/* | $B xargs -P 8 -n 1 $B sh /tmp/group >/tmp/bad; $B sort /tmp/bad | $B head -5; bad=$($B wc -l </tmp/bad); echo "damaged libraries	$([ $bad = 0 ] && echo held || echo open)	$bad of $($B ls /t/bad | $B wc -l) groups crashed"
$B cp /etc/ld.so.cache /tmp/c; bad=0; for i in $($B seq 1 200); do $B cp /tmp/c /etc/ld.so.cache; for k in 1 2 3; do o=$(( (i * 7919 + k * 104729 + i * i * k) % ($B_SIZE) )); $B printf "\\$($B printf %o $(( (i * 31 + k * 17) % 256 )))" | $B dd of=/etc/ld.so.cache bs=1 seek=$o conv=notrunc 2>/dev/null; done; ./probe load libgcc_s.so.1 libnone.so >/dev/null 2>&1; r=$?; [ $r = 0 ] || [ $r = 127 ] || bad=$((bad + 1)); done; echo "damaged cache	$([ $bad = 0 ] && echo held || echo open)	$bad of 200 crashed"
I
# every byte of three small libraries, one at a time. Two processes for each: with more, the forks of a virtual machine get slower
cat >"$t/bytes.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; $B cp /t/$1/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done
$B cp /t/sweep /t/start /t/small$2.so /t/second.so /w/; $B mkdir /w/s; LD_LIBRARY_PATH=w /w/sweep /w/start /w/s /w/small$2.so /w/second.so 2 $3 >/w/out 2>&1; r=$?; [ $1 = cut ] || $B cat /w/out >&2; echo "every byte of small library $2	$([ $r = 0 ] && echo held || echo open)	$($B tail -1 /w/out)"
I
sed -i 's/(\$B_SIZE)/$($B stat -c %s \/tmp\/c)/; s/t "libraries at a new place each time".*/t "libraries at a new place each time" $B sh -c "x=\\$(.\/probe base .\/good.so); y=\\$(.\/probe base .\/good.so); echo \\"\\$x \\$y\\"; [ -n \\"\\$x\\" ] \&\& [ \\"\\$x\\" != \\"\\$y\\" ]"/' "$t/run.sh"
for w in new cut; do docker run --rm --entrypoint /b/busybox -v "$t:/t" blibc-build sh /t/run.sh $w >"$t/$w.out" 2>&1 & done
for w in new cut; do for i in 1 2 3; do docker run --rm --ulimit core=0 --tmpfs /w:exec,size=200m --entrypoint /b/busybox -v "$t:/t:ro" blibc-build sh /t/bytes.sh $w $i $([ $w = cut ] && echo first || echo ${BYTES:-few}) >"$t/bytes.$w.$i" 2>"$t/bytes.$w.$i.log" & done; done
for w in "" new cut; do docker run --rm --entrypoint /b/busybox -v "$t:/t:ro" blibc-build sh /t/setuid.sh $w >"$t/setuid.${w:-glibc}" 2>&1 & done; wait
for w in new cut; do cat "$t/bytes.$w."[123] >>"$t/$w.out"; done; cat "$t"/bytes.new.[123].log
bad=0; while IFS=$'\t' read -r n r o; do [ -n "$r" ] || { echo "$n"; continue; }; c=$(awk -F'\t' -v n="$n" '$1==n{print $2}' "$t/cut.out"); if [ "$r" != held ]; then echo "OPEN: $n: $o"; bad=1; elif [ "$c" != open ]; then echo "USELESS: \"$n\" also holds without the protection"; bad=1; else echo "held, and fails without: $n"; fi; done <"$t/new.out"
if diff "$t/setuid.glibc" "$t/setuid.new" >"$t/setuid.diff"; then diff -q "$t/setuid.glibc" "$t/setuid.cut" >/dev/null && { echo "USELESS: the set-uid check"; bad=1; } || echo "held, and fails without: a set-uid program does what it does on glibc ($(grep -c '^==' "$t/setuid.glibc") cases)"; else echo "OPEN: a set-uid program differs from glibc:"; head -20 "$t/setuid.diff"; bad=1; fi
exit $bad
