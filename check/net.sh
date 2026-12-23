#!/bin/bash
# check/net.sh: names and addresses, with our own hosts file and name server. Needs sudo, for a network and
# a view of /etc that only this script sees; nothing on the machine changes.
set -euo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/net; mkdir -p "$t"
clang -w -O1 -fno-builtin -c check/net.c -o "$t/n.o"; clang "$t/n.o" -lresolv -o "$t/glibc"; clang -static -nostdlib -fuse-ld=lld out/lib/crt1.o "$t/n.o" out/lib/libc.a -o "$t/blibc"
printf '127.0.0.1 localhost\n::1 localhost ip6-localhost\n10.0.0.1 host1.test host1 # remark\n10.0.0.2\thost2.test  host2\nfd00::2 host2.test host2\n' >"$t/hosts"; printf 'nameserver 127.0.0.1\nsearch search.test\noptions timeout:1 attempts:1\n' >"$t/resolv"; printf 'hosts: files dns\nservices: files\nprotocols: files\n' >"$t/nss"
sudo unshare -nm bash -c 't=$1; r=$2; ip link set lo up; for f in hosts resolv.conf:resolv nsswitch.conf:nss; do mount --bind $t/${f#*:} $(readlink -f /etc/${f%:*} || echo /etc/${f%:*}); done; python3 $r/check/dns.py >$t/dns.log 2>&1 & sleep 0.5; for l in glibc blibc; do timeout 50 $1/$l 1 2000 x names >$1/$l.out 2>&1 & done; wait %2 %3 2>/dev/null; sleep 0.1; kill %1' _ "$t" "$PWD" || true
d=$(diff -a "$t/glibc.out" "$t/blibc.out" | grep -ac '^<' || true); echo "net: $(wc -l <"$t/glibc.out") lines, $d differ"; diff -a "$t/glibc.out" "$t/blibc.out" | cut -c1-220 | head -${1:-20} || true
