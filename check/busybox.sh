#!/bin/bash
# check/busybox.sh SOURCE: links a finished build of busybox (compiled with glibc's headers) with blibc, and
# runs busybox's own test suite on both. SOURCE is busybox's folder after `make` with CONFIG_STATIC=y.
set -uo pipefail; cd "$(dirname "$0")/.."; s=$(realpath "$1") t=$PWD/out/check/busybox r=$PWD; mkdir -p "$t"
objs=$(cd "$s" && find . -name built-in.o -not -path './scripts/*' | xargs -I{} sh -c '[ $(stat -c %s {}) -gt 0 ] && echo {}'); libs=$(cd "$s" && find . -name lib.a -not -path './scripts/*')
(cd "$s" && ld.lld -static --gc-sections --allow-multiple-definition -o "$t/busybox-blibc" "$r/out/lib/crt1.o" $(echo $objs $libs) --start-group "$r/out/lib/libc.a" "$(gcc -print-libgcc-file-name)" "$(gcc -print-file-name=libgcc_eh.a)" --end-group) 2>&1 | grep -v warning | head -${ERRS:-20}
[ -x "$t/busybox-blibc" ] || exit 1
cp "$s/busybox" "$t/busybox-glibc"; ls -l "$t"/busybox-* | awk '{print $5,$9}' | sed 's:/.*/::'
[ -n "${LINK_ONLY:-}" ] && exit
gcc -w -O1 "$s/scripts/echo.c" -o "$t/echo-ne" 2>/dev/null
for l in glibc blibc; do d="$t/$l"; rm -rf "$d"; mkdir -p "$d"; cp -r "$s/testsuite" "$d/"; cp "$t/echo-ne" "$d/testsuite/"; cp "$s/.config" "$d/"; cp "$t/busybox-$l" "$d/busybox"; done
# one process for each applet's tests: they are independent, and each gets its own folder
one() { l=$1 a=$2; d=$t/$l/run-$a; mkdir -p "$d/testsuite"; cp -r "$t/$l/testsuite/." "$d/testsuite/"; ln -s "$t/$l/busybox" "$d/busybox"; ln -s "$t/$l/.config" "$d/.config"; ln -s "$src/scripts" "$d/scripts"; cd "$d/testsuite" && timeout 50 env bindir="$d" tsdir="$d/testsuite" LC_ALL=C ./runtest -v "$a" </dev/null >"$d/log" 2>&1; grep -aE '^(PASS|FAIL|SKIPPED|UNTESTED):' "$d/log" | sed "s/^/$a /"; }
export -f one; export t src=$s
for l in glibc blibc; do (cd "$s/testsuite" && ls | sed -n 's/\.tests$//p'; ls -d */ | tr -d /) | sort -u | xargs -P8 -I{} bash -c "one $l {}" 2>/dev/null | sort >"$t/$l.out" & done; wait
for l in glibc blibc; do echo "$l: $(awk '{print $2}' "$t/$l.out" | sort | uniq -c | tr -s ' \n' ' ')"; done
echo "only with blibc:"; diff <(grep FAIL "$t/glibc.out") <(grep FAIL "$t/blibc.out") | grep '^>' | cut -c1-140
# the shells have their own suites: a folder of scripts, each with its expected output
shell() { l=$1 k=$2 g=$3; d=$t/$l/sh-$k-$g; rm -rf "$d"; mkdir -p "$d"; cp -r "$src/shell/${k}_test/$g" "$d/"; ln -s "$t/$l/busybox" "$d/$k"; cd "$d/$g"; export PATH=$d:$PATH THIS_SH=$d/$k; for f in *.tests; do n=${f%.tests}; [ -f "$n.right" ] || continue; timeout 20 "$THIS_SH" "./$f" >"$n.out" 2>&1 </dev/null; r=$?; cmp -s "$n.out" "$n.right" && echo "PASS $k/$g/$n" || echo "FAIL $k/$g/$n"; done; }
export -f shell
for l in glibc blibc; do for k in ash hush; do (cd "$s/shell/${k}_test" && ls -d */ | tr -d / | sed "s/^/$k /"); done | xargs -P8 -L1 bash -c 'shell '$l' $0 $1' 2>/dev/null | sort >"$t/$l.shells" & done; wait
for l in glibc blibc; do echo "shells on $l: $(cut -d' ' -f1 "$t/$l.shells" | sort | uniq -c | tr -s ' \n' ' ')"; done; diff "$t/glibc.shells" "$t/blibc.shells" | grep '^[<>]'
