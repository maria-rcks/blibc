#!/bin/bash
# check/all.sh [LIBC_TEST]: every check, side by side, in about half a minute on 16 cores. Build first with KEEP=1.
cd "$(dirname "$0")/.."; o=out/check/logs; mkdir -p $o
for t in letters:1 numbers:2000 files:500 heap:100 times:3000 system:3; do check/same.sh ${t%:*} ${t#*:} >$o/${t%:*} 2>&1 & done
check/strings.sh 60000 >$o/strings 2>&1 & check/guard.sh >$o/guard 2>&1 &
[ -n "${1:-}" ] && check/suite.sh "$1" >$o/suite 2>/dev/null &
wait; cd $o; for f in letters numbers files heap times system strings guard ${1:+suite}; do cut -c1-160 $f; done
