#!/bin/bash
# check/all.sh [LIBC_TEST] [OPP]: every check, side by side, in about half a minute on 16 cores. Build first with KEEP=1.
# With OPP, the folder of bench/opponents.sh, also mathematics against glibc 2.44 and MPFR.
# Ends with 1 when a check fails, or differs from glibc in a way that check/known doesn't explain.
cd "$(dirname "$0")/.."; o=out/check/logs; rm -rf $o; mkdir -p $o; : >$o/started
# whatever is started here is looked at in the end, and counts as failed when it leaves no result
run() { local n=$1; shift; echo $n >>$o/started; "$@" >$o/$n 2>&1; echo $? >$o/$n.code; }
export GROUPS_TOO=1
for t in letters:1 numbers:1500 files:400 heap:80 keep:10 times:2500 system:3 texts:400 patterns:1500 threads:2 forms:1500 seldom:300 formats:3000 options:400 modes:4000 sort:4000 needed:300; do run ${t%:*} check/same.sh ${t%:*} ${t#*:} & done
run block python3 check/block.py & run names check/names.sh & run waits check/same.sh waits 1 2 & run strings check/strings.sh 60000 & run guard check/guard.sh & run small check/small.sh & LIMIT=90 run faults check/same.sh faults 1 2 & run complex check/cplx.sh 60 8 & run quads check/quads.sh 100 & run ulp check/ulp.sh 20 &
[ -n "${1:-}" ] && { run suite check/suite.sh "$1"; T=maths run maths check/suite.sh "$1" math; } &
[ -n "${2:-}" ] && run reals check/reals.sh "$2" &
wait
# on a busy machine glibc's side is sometimes late, and then the two differ: once more, alone
[ "$(cat $o/waits.code)" = 0 ] || run waits check/same.sh waits 1 2
bad=; for f in $(sort -u $o/started); do cut -c1-160 $o/$f; [ "$(cat $o/$f.code 2>/dev/null)" = 0 ] || bad="$bad $f"; done
[ -z "$bad" ] && echo "all checks passed" || { echo "FAILED:$bad"; exit 1; }
