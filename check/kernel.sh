#!/bin/bash
# check/kernel.sh: which system calls a program makes once it has started, on glibc and on out/lib/libc.so.6. Servers such as chrony allow
# themselves only a list of them from then on, made for glibc, and one that isn't on it ends the program. So ours may make none that glibc
# doesn't make in the same program, but for clone in clone3's place. Needs docker.
set -uo pipefail; cd "$(dirname "$0")/.."; t=$PWD/out/check/kernel; rm -rf "$t" && [ ! -e "$t" ] || { echo "$0: cannot remove $t of an earlier run, so nothing was checked"; exit 1; }; mkdir -p "$t"; cp out/lib/libc.so.6 check/kernel.c "$t/"
docker image inspect blibc-build >/dev/null 2>&1 || check/dl.sh >/dev/null 2>&1
cat >"$t/run.sh" <<'I'
B=/b/busybox; L=/lib/x86_64-linux-gnu; [ $1 = g ] || { $B cp /t/libc.so.6 $L/libblibc.so; for f in libc.so.6 libm.so.6 libpthread.so.0 libdl.so.2 librt.so.1 libresolv.so.2 ld-linux-x86-64.so.2; do $B ln -sf libblibc.so $L/$f; done; }; strace -f -o /t/$1 /t/kernel >/dev/null 2>&1; echo "exit $?" >>/t/$1; $B chmod 666 /t/$1
I
docker run --rm -v "$t:/t" blibc-build gcc -w -O1 -fno-builtin /t/kernel.c -o /t/kernel -lm -lpthread
for k in g b; do docker run --rm --cap-add SYS_PTRACE --security-opt seccomp=unconfined --entrypoint /b/busybox -v "$t:/t" blibc-build sh /t/run.sh $k & done; wait
python3 -I - "$t/g" "$t/b" <<'P'
import re, sys
def calls(path):
    part, made, text, other = 'start', {}, open(path, errors='replace').read(), set()
    for line in text.split('\n'):
        # a process that became another program is none of ours any more; the first execve is the program itself
        pid = line.split(' ')[0]
        if 'execve(' in line and part != 'start': other.add(pid)
        if pid in other: continue
        m = re.match(r'\d+\s+(?:<\.\.\. )?(\w+)(?:\(| resumed)', line)
        k = re.search(r'write\(-1, "=(\w+)"', line)
        if k: part = k[1]
        elif m: made.setdefault(m[1], set()).add(part)
    if 'exit 0' not in text: sys.exit(f'the program failed: {path}')
    return made
glibc, ours = calls(sys.argv[1]), calls(sys.argv[2])
# memory, output and waiting are allowed everywhere, and so is asking for a file's kind and place where files are. What else a part of the program needs, glibc must need in that part too
common = set('clone madvise munmap mmap mprotect write futex fcntl getrandom sched_getaffinity exit exit_group rt_sigprocmask newfstatat lseek poll'.split())
odd = {c: p - glibc.get(c, set()) - {'start'} for c, p in ours.items() if c not in common and p - glibc.get(c, set()) - {'start'}}
# what glibc asks only at its start, a filter may leave out
late = {c: p - {'start'} for c, p in ours.items() if glibc.get(c) == {'start'} and p - {'start'}}
for c, p in {**odd, **late}.items(): print(f'{c}: only ours calls it after the start, for {", ".join(sorted(p))}')
if odd or late: sys.exit(1)
print(f'system calls after the start: {len([c for c, p in ours.items() if p != {"start"}])}, none that glibc does not make')
P
