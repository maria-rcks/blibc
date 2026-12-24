# What bernel lacks for Debian's programs on blibc

For the kernel of the same family, [bernel](https://github.com/maria-rcks/bernel), at 12f7bee. The system calls that Debian 13's own programs make on blibc were recorded on Linux and compared with the numbers in bernel's `kernel/syscall.blood` and `io/calls.blood`. Then each program ran again on Linux while one call at a time answered `ENOSYS`, as bernel answers for a call it doesn't know. The last column is what changed. None of this ran on bernel itself.

## Needed

| Program | System call | Number | Without it |
|---|---|--:|---|
| bash at a terminal (`bash -i`) | `pselect6` | 270 | what is typed is lost: the command never runs |
| node's HTTP server and `fetch` | `socket` for TCP | 41 | an unhandled error, and node ends. The calls exist, but only for Unix sockets, says bernel's STATUS |

## Not needed: the program falls back

The output and the exit code stayed the same.

| Program | System calls |
|---|---|
| `ls -la` | `llistxattr` (194) |
| `cp -a` | `llistxattr` (194), `flistxattr` (196), `copy_file_range` (326) |
| bash at a terminal | `setfsuid` (122), `setfsgid` (123) |
| python3 with `subprocess` | `close_range` (436) |
| node, also with files, child processes and workers | `capget` (125), `io_uring_setup` (425) |

git (init, add, commit, log, clone, push), perl with modules in C and python3 with `sqlite3` make no call that bernel lacks.

blibc itself asks for limits with `prlimit64` (302), which bernel has. Up to cf1f8fe it used `getrlimit` (97) and `setrlimit` (160), which bernel lacks: threads then got stacks of 16 KB, and `git push` crashed.

## What the loader uses

Starting `/bin/true` takes `execve`, `mmap`, `open`, `mprotect` and `exit_group`. A program with libraries adds `fstat`, `pread64`, `close` and `munmap`. `readlink` of `/proc/self/exe` comes in only for a program whose own library path uses `$ORIGIN`: without `/proc`, that path is skipped.

## How to do it again

`strace -f -n` lists the calls with their numbers, and `strace -f -e inject=NAME:error=ENOSYS` takes one away. strace itself has to run on glibc.
