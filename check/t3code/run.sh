# inside the container, on what check/t3code.sh put there: run.sh PART LIBRARY
exec 2>&1    # one stream: Docker brings two in any order
B=/b/busybox; L=/lib/x86_64-linux-gnu; if [ "$2" = b ]; then $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libutil.so.1 libresolv.so.2 libanl.so.1 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; fi
export T3=$($B echo /root/.t3/runtime/versions/*/t3) HOME=/root PATH=/usr/local/bin:/usr/bin:/bin SHELL=/bin/bash IS_SANDBOX=1 DISABLE_TELEMETRY=1 DISABLE_AUTOUPDATER=1 GIT_AUTHOR_DATE=2026-01-01T00:00:00Z GIT_COMMITTER_DATE=2026-01-01T00:00:00Z
$B mkdir -p /w/repo/src; cd /w/repo; echo 'console.log("hello world")' >src/hello.ts; echo '# demo' >README.md; git config --global user.name x; git config --global user.email x@example.com; git init -q -b main; git add .; git commit -qm first; git branch side
server() { $T3 serve --port 3999 --host 127.0.0.1 >/tmp/log 2>&1 & p=$!; i=0; while [ $i -lt 80 ]; do $B wget -q -O /dev/null http://127.0.0.1:3999/ 2>/dev/null && return; $B sleep 0.25; i=$((i + 1)); done; echo "the server doesn't answer:"; $B tail -5 /tmp/log; }
end() { $B kill -TERM $p; wait $p; echo "server ends with $?"; }
t() { echo "== $*"; $B timeout -s KILL 40 "$@" 2>&1 </dev/null | $B head -4 | $B cut -c1-200; }
ids() { $B sed 's/[0-9a-f]\{8\}-[0-9a-f-]\{27\}/ID/g'; }
case $1 in
  use) server; $B timeout -s KILL 70 node /t/use.mjs 2>&1; echo "client ends with $?"; end; node /t/base.mjs 2>&1 ;;
  mods) $B timeout -s KILL 60 node /t/mods.mjs 2>&1 | $B sed 's/sidecarPid.*//'; ;;
  agents) t $T3 --version; t claude --version; t claude --help; t claude -p hi; t codex --version; t codex --help; t codex exec hi; t opencode --version ;;
  turn) export ANTHROPIC_BASE_URL=http://127.0.0.1:4999 ANTHROPIC_API_KEY=none; node /t/api.mjs & api=$!; $B sleep 0.5; t claude -p count --dangerously-skip-permissions; server; $T3 project add /w/repo --title demo | ids
    $B timeout -s KILL 60 $T3 thread start --wait --provider claudeAgent --model claude-sonnet-5-6 /w/repo "count the letters" 2>&1 | ids; end; $B kill $api ;;
esac
