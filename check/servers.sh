#!/bin/bash
# check/servers.sh: Debian 13's servers, unchanged, each started and asked something, on glibc and on out/lib/libc.so.6 in containers: dbus, cron,
# rsyslog, nginx, PostgreSQL, sudo, chrony, git's daemon, and python3 and perl as servers. Then a whole Debian that systemd starts, with
# sshd, cron, rsyslog, nginx, PostgreSQL and podman as its services, and a login over ssh. Both must say the same. Needs docker, with
# --privileged for systemd.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/servers; mkdir -p out/check; docker run --rm -v "$PWD/out/check:/o" debian:trixie rm -rf /o/servers 2>/dev/null; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; cp out/lib/libc.so.6 "$t/"
docker image inspect blibc-services >/dev/null 2>&1 || docker build -q -t blibc-services - >/dev/null <<'D' || exit 1
FROM debian:trixie
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends systemd systemd-sysv dbus dbus-user-session libpam-systemd openssh-server openssh-client sshpass cron rsyslog nginx-light postgresql sudo python3 perl git podman crun fuse-overlayfs chrony curl procps busybox-static >/dev/null 2>&1; mkdir -p /b /run/sshd; cp /bin/busybox /b/busybox
RUN useradd -m -s /bin/bash maja; echo maja:made-up | chpasswd; echo "maja ALL=(ALL) NOPASSWD: /usr/bin/id" >/etc/sudoers.d/maja; echo "otto ALL=(ALL) ALL" >/etc/sudoers.d/otto; useradd -m otto; echo otto:made-up | chpasswd; ssh-keygen -q -t ed25519 -N "" -f /root/k; mkdir -p /home/maja/.ssh; cp /root/k.pub /home/maja/.ssh/authorized_keys; chown -R maja /home/maja/.ssh; chmod 700 /home/maja/.ssh; sed -i 's/^module(load="imklog"/#&/' /etc/rsyslog.conf; echo "* * * * * root echo ran >>/tmp/cron.ran" >/etc/cron.d/x; echo "a page" >/var/www/html/index.html; systemctl enable ssh nginx cron rsyslog postgresql >/dev/null 2>&1; systemctl mask systemd-networkd-wait-online.service >/dev/null 2>&1; echo 'root:100000:65536' >/etc/subuid; echo 'root:100000:65536' >/etc/subgid; echo 'DAEMON_OPTS="-F 1 -x"' >/etc/default/chrony
D
cat >"$t/swap.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done
I
cat >"$t/one.sh" <<'I'
B=/b/busybox; [ "$1" = g ] || . /t/swap.sh; cd /tmp
wait_for() { for i in $(seq 100); do eval "$1" >/dev/null 2>&1 && return; $B sleep 0.1; done; echo "nothing came of: $1"; }
used() { for p in $(pgrep -x "$1"); do $B cat /proc/$p/maps; done 2>/dev/null | $B grep -q libblibc.so && echo "$1" >>/t/on.$who; }; who=$1
mkdir -p /run/dbus; dbus-daemon --system --fork; echo "dbus: $(dbus-send --system --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.ListNames 2>&1 | grep -c 'org.freedesktop.DBus"')"; used dbus-daemon
rsyslogd; wait_for "[ -S /dev/log ]"; logger -t check "a line for the log"; wait_for "grep -q 'a line for' /var/log/syslog"; echo "rsyslog: $(sed 's/^[^ ]* //' /var/log/syslog | grep 'a line for')"; used rsyslogd
nginx; wait_for "curl -s http://127.0.0.1/"; echo "nginx: $(curl -s http://127.0.0.1/) $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1/none)"; for i in $(seq 200); do echo "url = http://127.0.0.1/?$i"; done >u; echo "200 at once: $(curl -s -Z --parallel-max 50 -K u | sort | uniq -c | tr -s ' ')"; nginx -s reload 2>/dev/null; $B sleep 0.3; echo "after a reload: $(curl -s http://127.0.0.1/)"; used nginx
pg_ctlcluster 17 main start; q() { su postgres -c "psql -At -c \"$1\"" 2>&1; }; wait_for "su postgres -c 'psql -c \"select 1\"'"; q "create table t(a int, b text, c timestamptz, d numeric)" ; q "insert into t select i, md5(i::text), '2026-01-01'::timestamptz + i * interval '1 hour', i / 7.0 from generate_series(1, 50000) i"; echo "postgres: $(q "select count(*), sum(a), max(b), min(d), sum(d) from t")"; echo "sorted: $(q "select b from t order by b collate \\\"C\\\" limit 2" | tr '\n' ' ')$(q "select to_char(max(c) at time zone 'UTC', 'Day DD Mon YYYY') from t")"; (for i in 1 2 3 4 5 6 7 8; do q "select count(*) from t where b like '%$i%'" & done; wait) | sort -n | tr '\n' ' '; echo; q "select error" ; used postgres; su postgres -c "/usr/lib/postgresql/17/bin/pg_ctl -D /var/lib/postgresql/17/main -m fast stop" >/dev/null; pg_ctlcluster 17 main start; echo "after a restart: $(q "select count(*) from t")"
echo "sudo: $(su maja -c 'sudo -n /usr/bin/id -un') $(su maja -c 'sudo -n /usr/bin/whoami' 2>&1 | tail -1) $(su otto -c 'echo made-up | sudo -S -p "" whoami' 2>&1) $(su otto -c 'echo wrong | sudo -S -p "" whoami' 2>&1 | grep -c -i 'sorry\|incorrect\|no password')"
cron; used cron
mkdir -p g; cd g; git init -q --bare a.git; git daemon --base-path=. --export-all --enable=receive-pack --reuseaddr --detach --listen=127.0.0.1 >/dev/null 2>&1; $B sleep 0.3; git clone -q git://127.0.0.1/a.git w 2>/dev/null; cd w; git config user.name x; git config user.email x@x; for i in $(seq 300); do echo $i >f$i; done; git add .; GIT_AUTHOR_DATE="@1 +0000" GIT_COMMITTER_DATE="@1 +0000" git commit -q -m one; git push -q origin HEAD 2>&1; cd ..; git clone -q git://127.0.0.1/a.git v; echo "git: $(git -C v log --format=%H) $(ls v | wc -l)"; used git-daemon
python3 -m http.server 8001 --bind 127.0.0.1 >/dev/null 2>&1 & wait_for "curl -s http://127.0.0.1:8001/"; echo "python: $(curl -s http://127.0.0.1:8001/v/f7)"; used python3
perl -MIO::Socket::INET -e '$s=IO::Socket::INET->new(LocalAddr=>"127.0.0.1:8002",Listen=>5,ReuseAddr=>1); for(1..20){$c=$s->accept; if(!fork){print $c "perl ".scalar(<$c>); exit} close $c}' & $B sleep 0.3; for i in 1 2 3 4 5; do printf "$i\n" | $B timeout 2 $B nc 127.0.0.1 8002; done | tr '\n' ' '; echo; used perl
chronyd -x -Q -t 1 'server 127.0.0.1 iburst' 2>&1 | sed 's/^[^ ]* //; s/([^)]*)//; s/version [0-9.]*//' | grep -v "^ *$" | head -3
wait_for "[ -s /tmp/cron.ran ]"; for i in $(seq 50); do [ -s /tmp/cron.ran ] && break; $B sleep 1; done; echo "cron: $(head -1 /tmp/cron.ran)"
I
cat >"$t/all.sh" <<'I'
# from outside: a Debian that systemd has started
c=$1; x() { docker exec "$c" "$@"; }
for i in $(seq 120); do s=$(x systemctl is-system-running 2>/dev/null); case $s in running|degraded) break;; esac; sleep 0.5; done; [ "$s" = running ] || [ "$s" = degraded ] && echo "systemd is up"
# a container has no terminal of its own and loads no modules, and that fails on glibc too
x systemctl --failed --no-legend --plain | awk '$1 !~ /^getty@|modules-load/ {print "failed: " $1}'
for u in chrony ssh nginx cron rsyslog postgresql@17-main dbus systemd-journald systemd-logind; do echo "$u: $(x systemctl is-active $u)"; done
x bash -c 'o="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"; echo "ssh by key: $(ssh $o -i /root/k -o BatchMode=yes maja@127.0.0.1 "id -un; echo \$XDG_RUNTIME_DIR; loginctl --no-legend list-sessions | grep -c maja" | tr "\n" " ")"; echo "by password: $(sshpass -p made-up ssh $o -o PubkeyAuthentication=no maja@127.0.0.1 id -un)"; curl -s http://127.0.0.1/; su postgres -c "psql -At -c \"select 6*7\""; journalctl -u ssh --no-pager -o cat | grep -c Accepted; systemd-run --wait -q --pipe echo "a unit of its own"; systemctl restart nginx; curl -s http://127.0.0.1/; systemctl --user -M maja@ is-active default.target 2>&1 | tail -1; hostnamectl --static; timedatectl show -p Timezone; busctl --list --no-legend --no-pager 2>/dev/null | grep -c org.freedesktop.systemd1'
x bash -c 'cd /tmp; mkdir -p r/bin; cp /b/busybox r/bin/sh; tar -C r -c . | podman import -q - made >/dev/null 2>&1; echo "podman: $(podman run --rm --network=none --cgroups=disabled made /bin/sh -c "echo in a container; id -u" 2>&1 | tr "\n" " ")"; podman images --format "{{.Repository}}"'
x bash -c 'cat /proc/1/maps | grep -c libblibc.so' >"$2"; x systemctl poweroff >/dev/null 2>&1; for i in $(seq 40); do [ -z "$(docker ps -q -f id=$c)" ] && break; sleep 0.25; done; [ -z "$(docker ps -q -f id=$c)" ] && echo "went down by itself" || echo "still up after ten seconds"
I
one() { timeout 150 docker run --rm --init --hostname x --entrypoint /bin/bash -v "$t:/t" blibc-services /t/one.sh $1 >"$t/one.$1" 2>&1; }
all() { local c; c=$(docker run -d --privileged --cgroupns=private --tmpfs /run --tmpfs /run/lock --hostname x --stop-signal SIGRTMIN+3 -v "$t:/t" --entrypoint /b/busybox blibc-services sh -c "$([ $1 = g ] || echo '. /t/swap.sh;') exec /sbin/init"); timeout 120 bash "$t/all.sh" "$c" "$t/all.on.$1" >"$t/all.$1" 2>&1; docker logs "$c" >"$t/all.log.$1" 2>&1; docker rm -f "$c" >/dev/null 2>&1; }
# one Debian after the other: both would set up the same kernel. chrony never touches the clock (-x), which is the machine's
one g & one b & wait; all g; all b
[ "$(sort -u "$t/on.b" 2>/dev/null | wc -l)" -ge 6 ] && [ ! -e "$t/on.g" ] && [ "$(cat "$t/all.on.b")" -gt 0 ] && [ "$(cat "$t/all.on.g")" = 0 ] || { echo "it isn't certain that the servers ran on blibc: $(sort -u "$t/on.b" 2>/dev/null | tr '\n' ' ')"; tail -n 5 "$t/one.b" "$t/all.b"; exit 1; }
bad=0; for p in one all; do diff "$t/$p.g" "$t/$p.b" && echo "servers, $p: $(wc -l <"$t/$p.b") lines, the same as on glibc" || bad=1; done; exit $bad
