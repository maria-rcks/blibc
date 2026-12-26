#!/bin/bash
# bench/run.sh OPP [ROUNDS] [SET] [PARTS]: runs every row of the table for each library in turn, on this
# machine, and writes out/bench/results/<date>-<commit>-set<SET>.tsv. OPP is the folder of bench/opponents.sh;
# bench/build.sh must have run. SET 2 holds the inputs we don't tune with. PARTS are any of
#   start strings recorded numbers threads heap heapprograms programs debian shared size
# apps runs just the Lua, SQLite and zstd rows of programs (bench/build.sh OPP apps).
# Set BENCH_SAMPLES to append per-run command, microseconds, minor faults and peak KiB.
# recorded needs what bench/calls.sh leaves. debian and shared need docker, and check/debian.sh and check/dl.sh to have run once.
# Every value is a cost, so less is better. bench/table.py makes the table.
set -uo pipefail; cd "$(dirname "$0")/.."; O=$(realpath "$1") N=${2:-5} S=${3:-1} P=${4:-start strings recorded numbers threads heap heapprograms programs debian shared size}
B=$PWD/out/bench b=$PWD/out/bench/bin; mkdir -p "$B/results" "$B/data"; c=${COMMIT:-$(git rev-parse --short HEAD 2>/dev/null || echo unknown)}; f=${OUT:-$B/results/$(date -u +%Y%m%dT%H%M%S)-$c-set$S.tsv}
{ echo "# commit $c"; echo "# date $(date -u +%FT%TZ)"; echo "# machine $(sed -n 's/^model name.*: //p' /proc/cpuinfo | head -1), $(nproc) processors, Linux $(uname -r)"; echo "# rounds $N, inputs $S"; for v in "$O"/versions/*; do echo "# $(basename "$v") $(cat "$v")"; done; } >"$f"
has() { [[ " $P " == *" $1 "* ]]; }; add() { sed "s/^/$1\t$2\t$3\t/" >>"$f"; }   # part, processor kind, library, then row and value
if has start || has strings || has recorded || has numbers; then
  # The first allowed CPU may be nonzero, and the list can have gaps.
  if ! allowed=$(sed -n 's/^Cpus_allowed_list:[[:space:]]*//p' /proc/self/status) ||
     [[ ! $allowed =~ ^([0-9]+)([,-]|$) ]]; then
    echo "bench/run.sh: cannot determine CPU affinity" >&2
    exit 1
  fi
  cpu=${BASH_REMATCH[1]}
  echo "# single-CPU benchmarks: CPU $cpu (allowed $allowed)" >>"$f"
fi
llvm='^(memcpy|memmove|memset|memcmp|memchr|strlen|strchr|strcmp|strcpy|strstr|snprintf|strtod|strtol|strtoul|sscanf|qsort|exp|log|pow|sin|atan2)(/|$'\t')|^(exp|log|pow|sin|atan2)$'
# what each library made of a processor that lacks something, by the instructions that ran. Nothing hidden may have run
if has strings; then for k in best:none avx2:avx512 plain:avx2; do for l in blibc glibc musl llvm; do { "$B/hide" ${k#*:} -look "$b/func.$l" "$S" "" m >"$B/took.$l.${k%:*}" 2>&1 || echo failed >>"$B/took.$l.${k%:*}"; } & done; done; wait
  for k in best avx2 plain; do s=; for l in blibc glibc musl llvm; do o=$(<"$B/took.$l.$k"); [[ $o != *failed ]] || { echo "bench/run.sh: strings, $k: $l used what was hidden, or didn't run: $o" >&2; exit 1; }; s="$s, $l ${o%% (*}"; done; echo "# strings, $k: used${s/,/}" >>"$f"; done; fi
all="blibc glibc musl" heaps="blibc glibc musl mimalloc jemalloc tcmalloc"
failed=0
if has heap; then echo "# heap: fixed iterations per case, split across threads" >>"$f"; fi
for ((r = 0; r < N; r++)); do
  if has strings; then for k in best:none avx2:avx512 plain:avx2; do for l in blibc glibc musl llvm; do
    taskset -c "$cpu" "$B/hide" ${k#*:} "$b/func.$l" "$S" "" m | { [ $l = llvm ] && grep -E "$llvm" || cat; } | add strings ${k%:*} $l || exit 1; done; done; fi
  if has recorded && [ -d "$B/calls/tr" ]; then for l in blibc glibc musl llvm; do
    taskset -c "$cpu" "$b/replay.$l" "$B"/calls/tr/* | sed 's/\./\//' | { [ $l = llvm ] && grep -v strncmp || cat; } | add recorded best $l || exit 1; done; fi
  if has numbers; then for l in blibc glibc musl llvm; do
    for g in n s p r; do taskset -c "$cpu" "$b/func.$l" "$S" "" $g || exit 1; done | { [ $l = llvm ] && grep -E "$llvm" || cat; } | add numbers best $l || exit 1; done; fi
  if has threads; then for l in blibc glibc musl; do "$b/func.$l" "$S" "" t | add threads best $l; done; fi
  if has heap; then
    n=(one-block thousand-live freed-by-others big growing)
    for t in 1 4 16; do for k in 0 1 2 3 4; do for l in $heaps; do
      if result=$("$b/alloc.$l" "$t" "$k" "$S"); then
        IFS=$'\t' read -r time rss <<<"$result"
        printf '%s\t%s\n%s/memory-KB\t%s\n' "${n[k]}/$t" "$time" "${n[k]}/$t" "$rss" | add heap best "$l"
      else echo "heap: ${n[k]}/$t $l failed in round $r" >&2; failed=1; fi
    done; done; done
    for t in 1 8; do for l in $heaps; do
      if result=$("$b/idle.$l" "$t" 1); then
        IFS=$'\t' read -r full after rest <<<"$result"
        printf 'full/%s/memory-KB\t%s\nafter-freeing-all/%s/memory-KB\t%s\na-second-after-freeing-all/%s/memory-KB\t%s\n' "$t" "$full" "$t" "$after" "$t" "$rest" | add heap best "$l"
      else echo "idle: $t $l failed in round $r" >&2; failed=1; fi
    done; done
  fi
done
# programs, by bench/spawn: NAME, RUNS, COMMAND with @ where the library's name goes
progs() { local part=$1 name=$2 runs=$3 cmd=$4 libs=$5 a=() ls=() args=() input expected= digest result i=0
  for l in $libs; do
    read -ra args <<<"${cmd//@/$l}"
    [ -x "${args[0]}" ] || { echo "$name: no $l"; if has apps; then failed=1; fi; continue; }
    # Compare deterministic output outside the timed runs, with the same stdin as spawn.
    if [[ $part == programs && $name =~ ^(lua/|sqlite$|zstd/) ]]; then
      input=/dev/null
      if [[ ${args[-1]} == '<'* ]]; then input=${args[-1]:1}; unset 'args[-1]'; fi
      if ! digest=$("${args[@]}" <"$input" | sha256sum); then echo "$name: $l failed validation" >&2; failed=1; continue; fi
      echo "$name $l stdout ${digest%% *}"
      if [[ -n $expected && $digest != "$expected" ]]; then echo "$name: $l output differs from ${ls[0]}" >&2; failed=1; return 1; fi
      expected=$digest
    fi
    a+=("${cmd//@/$l}"); ls+=("$l")
  done
  (( ${#a[@]} )) || return 0
  if ! result=$("$B/spawn" "$runs" "${a[@]}" 2>>"$B/errors"); then
    echo "$name: spawn failed" >&2; failed=1; return 1
  fi
  while IFS=$'\t' read -r best mid faults mem; do
    if [ "$best" = -1.00 ]; then echo "$name: ${ls[i]} fails" >&2; failed=1
    else
      printf '%s\t%s\n%s\t%s\n%s\t%s\n' "$name" "$mid" "$name/faults" "$faults" "$name/memory-KB" "$mem" | add "$part" best "${ls[i]}"
    fi
    i=$((i + 1))
  done <<<"$result"
}
: >"$B/errors"
if has start; then
  # Require every startup executable before timing any of them.
  libs=($all glibc-dynamic musl-dynamic)
  for exe in none "${libs[@]/#/hello.}" "${libs[@]/#/print.}"; do
    if [[ ! -f $b/$exe || ! -x $b/$exe ]]; then
      echo "start: missing or non-executable $b/$exe" >&2
      exit 1
    fi
  done

  # Keep rows private until every timer and trace has succeeded.
  rows=()
  number='[0-9]+([.][0-9]+)?'
  tab=$'\t'
  for p in none hello print; do
    if [[ $p == none ]]; then
      cmds=("$b/none" "$b/hello.glibc-dynamic")
    else
      cmds=()
      for l in "${libs[@]}"; do cmds+=("$b/$p.$l"); done
    fi
    if ! result=$(ONE_CPU=$cpu "$B/spawn" $((N * 200)) "${cmds[@]}" 2>>"$B/errors"); then
      echo "start: spawn failed for $p (see $B/errors)" >&2
      exit 1
    fi
    mapfile -t times <<<"$result"
    if (( ${#times[@]} != ${#cmds[@]} )); then
      echo "start: unexpected number of timer rows for $p" >&2
      exit 1
    fi
    for i in "${!cmds[@]}"; do
      # spawn marks a failed warmup or measurement with a negative row.
      if [[ ! ${times[i]} =~ ^$number$tab$number$tab$number$tab$number$ ]]; then
        echo "start: invalid timer row for ${cmds[i]} (see $B/errors)" >&2
        exit 1
      fi
      IFS=$'\t' read -r best mid faults mem <<<"${times[i]}"
      if [[ $p == none ]]; then
        if (( i == 0 )); then rows+=("glibc${tab}an empty program$tab$mid"); fi
      else
        l=${libs[i]}
        rows+=("$l$tab$p$tab$mid" "$l$tab$p/faults$tab$faults" "$l$tab$p/memory-KB$tab$mem")
      fi
    done
    [[ $p == none ]] && continue
    for l in "${libs[@]}"; do
      if ! calls=$(strace -o /dev/fd/3 "$b/$p.$l" 3>&1 >/dev/null 2>>"$B/errors" | grep -c '^[a-z_0-9]*('); then
        echo "start: syscall trace failed for $p.$l (see $B/errors)" >&2
        exit 1
      fi
      rows+=("$l$tab$p/system-calls$tab$calls")
    done
  done
  printf 'start\tbest\t%s\n' "${rows[@]}" >>"$f" || exit 1
fi
# one run of a program says little: with many threads some allocators need 0.2 s in one and 1.3 s in the next
M=$((N * 3))
if has heapprograms; then H=$O/mimalloc-bench/bench; mkdir -p "$B/data"; e=$H/espresso/largest.espresso
  if [ "$S" = 1 ]; then progs heapprograms cfrac "$M" "$b/cfrac.@ 41757646344123832613190542166099121" "$heaps"; progs heapprograms espresso "$N" "$b/espresso.@ -s $e" "$heaps"; for t in 1 4 16; do progs heapprograms mstress/$t "$M" "$b/mstress.@ $t 50 8" "$heaps"; done
  else progs heapprograms cfrac "$M" "$b/cfrac.@ 4175764634412486014593803028771" "$heaps"; for t in 1 4 8; do progs heapprograms mstress/$t "$M" "$b/mstress.@ $t 25 16" "$heaps"; done; fi
fi
if has programs || has apps; then
  d=$B/data
  # Use one input for every library, made by the zstd we built against blibc.
  cat "$O"/lua/*.[ch] "$O"/zstd/lib/*/*.[ch] >"$d/text" || exit 1
  truncate -s '<8000000' "$d/text" || exit 1
  "$b/zstd.blibc" -q -T1 -3 -c "$d/text" >"$d/text.zst" || exit 1
  k=$([ "$S" = 1 ] && echo 1 || echo 2); w=$PWD/bench
  progs programs lua/tables "$M" "$b/lua.@ $w/work.lua tables $((400000 / k))" "$heaps"; progs programs lua/strings "$M" "$b/lua.@ $w/work.lua strings $((120000 / k))" "$heaps"; progs programs lua/sort "$M" "$b/lua.@ $w/work.lua sort $((100000 / k))" "$heaps"
  progs programs sqlite "$M" "$b/sqlite.@ :memory: <$w/work.sql" "$heaps"; progs programs zstd/pack "$M" "$b/zstd.@ -q -T1 -$((k * 3)) -c $d/text" "$heaps"; progs programs zstd/pack-4-threads "$M" "$b/zstd.@ -q -T4 -$((k * 3)) -c $d/text" "$heaps"; progs programs zstd/unpack "$M" "$b/zstd.@ -q -d -c $d/text.zst" "$heaps"
fi
if has programs; then
  head -c 1500000 "$d/text" >"$d/lines" || exit 1
  progs programs busybox/sort "$M" "$b/busybox.@ sort $d/lines" "$all"; progs programs busybox/grep "$M" "$b/busybox.@ grep -E ^[a-z]+.*(size|len)[^a-z] $d/lines" "$all"; progs programs busybox/awk "$M" "$b/busybox.@ awk {n[\$1]++;s+=length(\$0)}END{print(length(n),s)} $d/lines" "$all"; progs programs busybox/sed "$M" "$b/busybox.@ sed s/[a-z]*_t/<&>/g $d/lines" "$all"; progs programs busybox/sha256sum "$M" "$b/busybox.@ sha256sum $d/text" "$all"; progs programs busybox/sh "$M" "$b/busybox.@ sh $w/work.sh $((20000 / k))" "$all"
fi
# redis: ns a request, eight at a time from 50 connections
if has programs; then for ((r = 0; r < N; r++)); do for l in $all; do [ -x "$b/redis.$l" ] || continue
  "$b/redis.$l" --port 7391 --save "" --appendonly no --loglevel warning >/dev/null 2>&1 & pid=$!; for ((i = 0; i < 50; i++)); do (exec 3<>/dev/tcp/127.0.0.1/7391) 2>/dev/null && break; sleep 0.05; done
  "$B/redis-ask" -p 7391 -n 300000 -P 8 -t set,get,lpush,zadd -d "$([ "$S" = 1 ] && echo 30 || echo 400)" --csv 2>/dev/null | tr -d '"' | awk -F, '$2 > 0 && NR > 1 {print "redis/" tolower($1) "\t" 1e9 / $2}' | add programs best $l; kill $pid; wait $pid 2>/dev/null; done; done; fi
if has debian && docker image inspect blibc-debian >/dev/null 2>&1; then bench/debian.sh "$N" >>"$f"; fi
if has shared && docker image inspect blibc-debian blibc-build >/dev/null 2>&1; then bench/shared.sh "$O" $((N * 60)) >>"$f"; fi
if has size; then for p in hello print alloc lua sqlite zstd busybox redis; do for l in $heaps llvm; do [ -x "$b/$p.$l" ] && { strip -o "$B/s" "$b/$p.$l" || exit 1; printf "$p/bytes\t%s\n" "$(stat -c %s "$B/s")" | add size best $l; }; done; done
  for x in blibc:out/lib/libc.a glibc:"$O/deb/libc6-dev/usr/lib/x86_64-linux-gnu/libc.a" musl:"$O/deb/musl-dev/usr/lib/x86_64-linux-musl/libc.a"; do [ -f "${x#*:}" ] || continue; printf "libc.a/code-and-data\t%s\n" "$(size -t "${x#*:}" 2>/dev/null | tail -1 | awk '{print $1 + $2}')" | add size best "${x%%:*}"; done; fi
sort -u "$B/errors" | head -20; echo "$f"
exit "$failed"
