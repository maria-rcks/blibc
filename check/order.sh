#!/bin/bash
# check/order.sh OPP [LIBC_TEST]: whether the exception flags of the mathematics depend on what LLVM feels like. It takes floating-point
# steps for harmless and may do both sides of a branch, and then the side not taken raises its flags. Here the library is built in
# a folder of its own with LLVM made eager to do that, and must still answer as glibc does. Not part of check/all.sh, because it
# builds the library once more: about 70 seconds. Run it after changes in the mathematics, and with every new LLVM.
set -uo pipefail; cd "$(dirname "$0")/.."; opp=$(realpath "$1") lt=${2:+$(realpath "$2")} t=$PWD/out/order
rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; cp -r build check crt prim src package.blood symbols.txt symbols-math.txt versions.txt "$t/"; cd "$t"
python3 - <<'E' || exit 1
p = 'build/build.sh'; s = open(p).read(); eager = '-two-entry-phi-node-folding-threshold=60 -phi-node-folding-threshold=60'
for old, new in (('"$bin/opt" -internalize', f'"$bin/opt" {eager} -bonus-inst-threshold=20 -internalize'), ('globaldce,default<O2>', 'globaldce,always-inline,function(sroa,early-cse,simplifycfg),default<O2>'),
                 ('cc="$bin/clang -c -O2', 'cc="$bin/clang -c ' + ' '.join('-mllvm ' + x for x in eager.split()) + ' -O2')):
    if s.count(old) != 1: raise SystemExit(f'check/order.sh: build/build.sh has changed, {s.count(old)} places for: {old}')
    s = s.replace(old, new)
open(p, 'w').write(s)
E
build/build.sh >log 2>&1 || { tail -3 log; exit 1; }
[ -z "$lt" ] || { check/suite.sh "$lt" math >suite 2>&1; echo $? >suite.code; } & check/reals.sh "$opp" 6000 1 >reals 2>&1; r=$?; wait
grep "special values" reals; [ $r = 0 ] || { head -12 out/check/reals/new | cut -c1-140; bad=1; }
[ -z "$lt" ] || [ "$(cat suite.code)" = 0 ] || { grep "^new" suite; bad=1; }
[ -z "${bad:-}" ] && echo "the flags don't depend on LLVM's choices"
