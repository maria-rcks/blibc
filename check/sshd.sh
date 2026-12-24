#!/bin/bash
# check/sshd.sh: Debian 13's own sshd, unchanged, on glibc and on out/lib/libc.so.6, in containers: logins by key and by password, a wrong
# password, exit codes, a terminal, sftp, scp, twenty at once, and the records in utmp and wtmp. Both must say the same. Needs docker.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/sshd; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; cp out/lib/libc.so.6 "$t/"
docker image inspect blibc-logins >/dev/null 2>&1 || docker build -q -t blibc-logins - >/dev/null <<'D' || exit 1
FROM debian:trixie
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends openssh-server openssh-client sshpass busybox-static >/dev/null 2>&1; mkdir -p /b /run/sshd; cp /bin/busybox /b/busybox; useradd -m -s /bin/bash maja; echo maja:made-up | chpasswd; ssh-keygen -q -t ed25519 -N "" -f /root/k; mkdir -p /home/maja/.ssh; cp /root/k.pub /home/maja/.ssh/authorized_keys; chown -R maja /home/maja/.ssh; chmod 700 /home/maja/.ssh; printf "MaxStartups 100\nPerSourcePenalties no\n" >/etc/ssh/sshd_config.d/x.conf
D
cat >"$t/run.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; [ "$1" = g ] || { $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; }
# type, terminal, user and host of each record
records() { od -An -v -w384 -tu1 "$1" | while read -r -a r; do s=; for k in "8 32" "44 32" "76 256"; do set -- $k; w=; for ((i = $1; i < $1 + $2; i++)); do [ "${r[i]}" = 0 ] || w+=$(printf "\\$(printf %03o "${r[i]}")"); done; s+=" <$w>"; done; echo "type ${r[0]}$s, process $((r[4] + r[5] + r[6] > 0)), time $((r[340] + r[341] > 0))"; done; }
: >/var/run/utmp; : >/var/log/wtmp; /usr/sbin/sshd -E /tmp/log -p 2222 || { echo "sshd doesn't start"; cat /tmp/log; exit 1; }; $B sleep 0.5
o="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"; key="$o -i /root/k -o BatchMode=yes"; at=maja@127.0.0.1
echo "by key: $(ssh $key -p 2222 $at 'id -un; echo $HOME' | tr '\n' ' ')"; ssh $key -p 2222 $at 'exit 3'; echo "exit code: $?"
echo "by password: $(sshpass -p made-up ssh $o -o PubkeyAuthentication=no -p 2222 $at id -un)"; sshpass -p wrong ssh $o -o PubkeyAuthentication=no -o NumberOfPasswordPrompts=1 -p 2222 $at true 2>/dev/null; echo "wrong password: $?"
echo "put /etc/passwd copy" | sftp -q $key -P 2222 -b - $at >/dev/null; cmp /etc/passwd /home/maja/copy && echo "sftp: the same"; scp -q $key -P 2222 $at:copy /tmp/back && cmp /tmp/back /etc/passwd && echo "scp: the same"
for i in $(seq 20); do ssh $key -p 2222 $at "echo $i" & done >/tmp/n; wait; echo "at once: $(sort -n /tmp/n | tr '\n' ' ')"
echo "on a terminal: $(ssh $key -tt -p 2222 $at 'tty | tr -d 0-9; test -t 0 && echo yes' </dev/null | tr -d '\r' | tr '\n' ' ')"
ssh $key -tt -p 2222 $at 'sleep 2' </dev/null >/dev/null 2>&1 & $B sleep 1; echo "while somebody is there:"; records /var/run/utmp; for p in $($B pidof sshd); do $B cat /proc/$p/maps; done 2>/dev/null | $B grep -c libblibc.so >/t/who.$1; wait; $B sleep 0.3
echo "afterwards:"; records /var/run/utmp; echo "wtmp:"; records /var/log/wtmp; echo "sshd's complaints:"; grep -v "Accepted\|Failed password\|Server listening\|session\|Connection closed\|Disconnected\|disconnect" /tmp/log | sed 's/[0-9]\+/N/g' | sort -u
I
for l in g b; do timeout 60 docker run --rm --hostname x --entrypoint /bin/bash -v "$t:/t" blibc-logins /t/run.sh $l >"$t/$l" 2>&1 & done; wait
[ "$(cat "$t/who.b" 2>/dev/null || echo 0)" -gt 0 ] && [ "$(cat "$t/who.g")" = 0 ] || { echo "it isn't certain that sshd ran on blibc:"; head -5 "$t/b"; exit 1; }
grep -q "^by key: maja" "$t/g" && grep -q "^by password: maja" "$t/g" || { echo "the logins fail on glibc, and prove nothing"; exit 1; }
if diff "$t/g" "$t/b"; then echo "sshd: $(wc -l <"$t/b") lines, the same as on glibc"; else exit 1; fi
