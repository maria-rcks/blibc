#!/bin/bash
# check/t3code.sh: T3 Code (https://github.com/pingdotgg/t3code), unchanged, on the shared library, in containers. The published
# server, its native modules, the agents' programs, and a whole turn of Claude against a stand-in for the API run on glibc and
# on blibc, and must say the same. The first run downloads about 1 GB. Needs docker.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/t3code; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; cp check/t3code/* out/lib/libc.so.6 "$t/"
docker image inspect blibc-t3code >/dev/null 2>&1 || docker build -q -t blibc-t3code - >/dev/null <<'D' || exit 1
FROM node:24-trixie
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends busybox-static >/dev/null 2>&1; mkdir /b; cp /bin/busybox /b/busybox
RUN npm install -g t3@0.1.17 @anthropic-ai/claude-code@2.1.357 @openai/codex@0.180.0 opencode-ai@1.19.6 >/dev/null 2>&1 && t3 --help >/dev/null
D
for p in ${1:-use mods agents turn}; do for l in g b; do docker run --rm --hostname x --entrypoint /b/busybox -v "$t:/t:ro" blibc-t3code sh /t/run.sh $p $l >"$t/$p.$l" 2>&1 & done; done; wait
bad=0; for p in ${1:-use mods agents turn}; do if grep -qE "FAILED|doesn't answer|can't open" "$t/$p.g"; then echo "$p: fails on glibc, and proves nothing: $(grep -m1 -E "FAILED|doesn't answer|can't open" "$t/$p.g" | cut -c1-200)"; bad=1; elif diff "$t/$p.g" "$t/$p.b" >"$t/$p.diff"; then echo "T3 Code, $p: $(wc -l <"$t/$p.g") lines, the same as on glibc"; else echo "T3 Code, $p: differs"; head -10 "$t/$p.diff" | cut -c1-300; bad=1; fi; done; exit $bad
