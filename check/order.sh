#!/bin/bash
# check/order.sh OPP [LIBC_TEST]: whether the exception flags of the mathematics depend on what LLVM feels like. It takes floating-point
# steps for harmless and may do both sides of a branch, and then the side not taken raises its flags. Here the library is built in
# folders of its own with LLVM made eager to do that, and must still answer as glibc does. Not part of check/all.sh, because it
# builds the library once more: about 70 seconds. Run it after changes in the mathematics.
#   LLVM=/usr/lib/llvm-20/bin check/order.sh ..   does it with another LLVM, eager and as it is. Run that with every new one: 19 and 20
#   turn whole numbers' comparisons into floating-point ones, which no order of passes did in 18.
set -uo pipefail; cd "$(dirname "$0")/.."; opp=$(realpath "$1") lt=${2:+$(realpath "$2")} o=$PWD/out/order
rm -rf "$o" && [ ! -e "$o" ] || { echo "$0: cannot remove $o of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$o"
try() {
  local how=$1 t=$o/$1; mkdir -p "$t"; cp -r build check crt prim src package.blood package.lock symbols.txt symbols-math.txt versions.txt "$t/"; cd "$t"
  [ "$how" = plain ] || python3 - <<'E' || return 1
p = 'build/build.sh'; s = open(p).read(); eager = '-two-entry-phi-node-folding-threshold=60 -phi-node-folding-threshold=60'
for old, new in (('"$bin/opt" -internalize', f'"$bin/opt" {eager} -bonus-inst-threshold=20 -internalize'), ('globaldce,default<O2>', 'globaldce,always-inline,function(sroa,early-cse,simplifycfg),default<O2>'),
                 ('cc="$bin/clang -c -O2', 'cc="$bin/clang -c ' + ' '.join('-mllvm ' + x for x in eager.split()) + ' -O2')):
    if s.count(old) != 1: raise SystemExit(f'check/order.sh: build/build.sh has changed, {s.count(old)} places for: {old}')
    s = s.replace(old, new)
open(p, 'w').write(s)
E
  LD_LIBRARY_PATH=${LLVM_LIBS:-} build/build.sh >log 2>&1 || { tail -3 log; return 1; }
  [ -z "$lt" ] || { check/suite.sh "$lt" math >suite 2>&1; echo $? >suite.code; } & check/quads.sh 60 >quads 2>&1 & local q=$!; check/reals.sh "$opp" 6000 1 >reals 2>&1; local r=$? bad=; wait $q || { head -5 quads; bad=1; }; wait
  grep "special values" reals; [ $r = 0 ] || { head -12 out/check/reals/new | cut -c1-140; bad=1; }
  [ -z "$lt" ] || [ "$(cat suite.code)" = 0 ] || { grep "^new" suite; bad=1; }
  [ -z "$bad" ]
}
for how in eager ${LLVM:+plain}; do (try $how >"$o/$how.log" 2>&1; echo $? >"$o/$how.code") & done; wait
for how in eager ${LLVM:+plain}; do echo "== $how, $("${LLVM:-$(ls -d /usr/lib/llvm-*/bin | sort -V | tail -1)}/llvm-config" --version 2>/dev/null || echo "${LLVM:-}")"; cat "$o/$how.log"; [ "$(cat "$o/$how.code")" = 0 ] || failed=1; done
[ -z "${failed:-}" ] && echo "the flags don't depend on LLVM's choices" || { echo "the flags depend on LLVM"; exit 1; }
