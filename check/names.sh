#!/bin/bash
# check/names.sh: whether out/lib/libc.so.6 has every name of glibc, under the same version, that the packages in check/names.list import.
# check/known/names has those that are left out, with the reason. Fails when another one is missing, or when one of them is there by now.
set -euo pipefail; export LC_ALL=C; cd "$(dirname "$0")/.."; t=out/check/names; rm -rf "$t"; mkdir -p "$t"
grep -v '^#' check/names.list | awk '{for (i = 2; i <= NF; i++) print $i "@" $1}' | sort -u >"$t/wanted"
readelf --dyn-syms -W out/lib/libc.so.6 | awk '$7 != "UND" && $8 ~ /@/ {sub("@@", "@", $8); print $8}' | sort -u >"$t/there"
awk -F'\t' '!/^#/ {n = split($1, a, " "); for (i = 1; i <= n; i++) print a[i]}' check/known/names | sort -u >"$t/known"
comm -23 "$t/wanted" "$t/there" >"$t/missing"; new=$(comm -23 "$t/missing" "$t/known"); old=$(comm -13 "$t/missing" "$t/known")
n() { wc -l <"$1"; }; packages=$(sed -n '1s/^# What \([0-9]*\) packages.*/\1/p' check/names.list)
echo "names: $packages packages of Debian 13 import $(cut -d@ -f1 "$t/wanted" | sort -u | wc -l) names of glibc, and with their versions $(n "$t/wanted"). blibc has $(comm -12 "$t/wanted" "$t/there" | wc -l) of these, and $(n "$t/missing") are left out"
[ -z "$new" ] || { echo "missing, and check/known/names doesn't say why:" $new; }
[ -z "$old" ] || { echo "there by now, or not asked for:" $old; }
[ -z "$new$old" ]
