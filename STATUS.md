# blibc: where it stands

A static C library for Linux x86-64: 1,926 functions and 869 more names for them, in 1,210 KB of code and tables. There is also a shared library, `out/lib/libc.so.6`, which is its own loader. **Both are young: try them in a container or a virtual machine first.** What was checked by somebody else, and what wasn't, is [below](#checked-by-somebody-else). What runs on it is listed under "Debian programs that start".

## What works

| Part | State |
|---|---|
| Start and end of a program | constructors, thread-local variables, IFUNCs a program brings, `atexit`, `abort`, programs that can move (`-static-pie`) |
| Strings and memory | all common functions, plain, AVX2 or AVX-512 by processor |
| Allocator | a store for each thread, blocks freed by other threads, memory given back. It has no settings: `mallopt` returns 0 |
| Threads | start, join, cancellation, keys, all kinds of mutex except priority ceilings, conditions, semaphores, read-write locks, barriers, C11 threads |
| Streams | every kind of buffer, `popen`, `open_memstream`, `fmemopen`, `fopencookie`, wide characters |
| `printf`, `scanf`, `strtod` and their families | exact for every precision and for `long double`; wide `scanf` is missing |
| Regular expressions, `fnmatch`, `glob` | with GNU's additions |
| Locales | C, C.UTF-8 and en_US.UTF-8 for characters. Sorting, dates and numbers are always C's |
| Names on the network | `/etc/hosts` and DNS, without plugins |
| Time | clocks without a system call, zone files, rules in `TZ`, `strftime`, `strptime`, timers |
| Programs, signals, terminals, users, mounts, message queues, asynchronous I/O | the usual functions |
| Mathematics | everything of `<math.h>` and `<fenv.h>` for `double`, `float` and `long double`, the functions of C23 too, and complex numbers. Of `_Float128` the 32 functions that Debian's programs ask for, each rounded as the program has set it. `libm.a` exists so that `-lm` works, and is empty: the functions are in `libc.a` |
| Loader | needed libraries, versions, `RPATH`, `RUNPATH`, `$ORIGIN`, `ld.so.cache`, preloading, copies, thread-local variables, constructors; `dlopen`, `dlsym`, `dlvsym`, `dladdr`, `dlinfo`, `dl_iterate_phdr`, `_dl_find_object`, with `RTLD_NEXT` and local names. Binding is always immediate. A library stays loaded after `dlclose`. Destructors run in the exact reverse of the constructors, where glibc sorts libraries that don't need each other |
| **Missing** | lazy binding, running the loader as a program (`ldd`), other namespaces with `dlmopen`, message catalogs behind `gettext`, encodings with tables in `iconv`, the rest of `_Float128` mathematics, wide `scanf`, `crypt`, sorting rules of en_US, forced unwinding of C++ frames on cancellation |

### Names that are there and don't do the work

A program that calls one of these starts and gets an answer, but not what it gets on glibc.

| Names | What they answer | When it matters |
|---|---|---|
| `getpwnam`, `getgrnam`, `getpwuid`, `getgrouplist` and the like | only what `/etc/passwd` and `/etc/group` say. `/etc/nsswitch.conf` counts for host names alone, and its plugins are never loaded | **users and groups from LDAP, SSSD or systemd don't exist** |
| `innetgr`, `setnetgrent`, `getnetgrent`, `getnetgrent_r`, `endnetgrent` | the netgroups of `/etc/netgroup`, where `/etc/nsswitch.conf` says `files` or nothing. One from LDAP, SSSD or NIS is empty | **a rule that lets in everybody but such a netgroup lets that netgroup in too.** Don't use blibc where access depends on one |
| `ruserok`, `ruserok_af` | always no. `.rhosts` and `/etc/hosts.equiv` aren't read | logging in by the name of a machine. Refusing is the safe answer |
| `gettext` and its relatives, `catopen`, `catgets`, `catclose` | the message as it is in the program | translated programs speak English |
| `mtrace`, `muntrace`, `monstartup`, `_mcleanup`, `malloc_info`, `mallopt` | nothing is traced, counted or set. `mallopt` says so with 0 | measuring a program with glibc's own tools |
| `getttyent`, `getttynam`, `setttyent` | no terminal is listed: `/etc/ttys` isn't read | hardly ever: Linux systems don't have that file |
| `__nss_configure_lookup` | says yes and changes nothing | programs that choose their own sources of names |

## How it was checked

On a virtual machine, AMD EPYC, 16 cores. `check/all.sh` and the rows that say so compare with glibc 2.41, in a container of Debian 13 with its `locales` and `tzdata`. The other rows were last run on Ubuntu 24.04 with glibc 2.39 and musl 1.2.4. Beside 2.39, `faults`, `seldom` and `texts` differ: it knows fewer letters, and a second `exit` ends the program in the middle of the first. `check/` has a script for each row. `check/all.sh` runs the quick ones and fails when anything differs that `check/known` doesn't list with its cause.

| Check | Result |
|---|---|
| One object file, linked with both libraries, same random seeds: numbers, streams, heap, dates, processes, texts and patterns by format, letters, threads | equal, except for the differences listed below |
| Faults that an independent check found, and others of the same kinds (`check/faults.c`), beside glibc 2.41: sizes that wrap, text longer than any fixed room, no random bytes from the kernel, cancelled threads, two threads that call `exit`, locks in two orders, open descriptors, 6,000 damaged zone files, 20,000 damaged messages of a name server, account files | equal, with five random seeds, without AVX2, and with `BLIBC_CHECK_HEAP=1` |
| String functions against glibc, blocks at the edge of a page | 3.2 million rounds in each of four modes (plain, AVX2, AVX2 with `rep movsb`, AVX-512), equal |
| Regular expressions against glibc, 24,000 patterns, with every group | 29 lines differ, listed with their causes in `check/known/patterns`: 7 in the verdict or the match, 22 only in a group |
| Names and addresses, with a name server that also sends forged, looping and cut answers, and questions of up to 65,000 bytes, beside glibc 2.41 (`check/net.sh`) | 3 of 6,347 lines differ |
| Mathematics against the true value, from MPFR, 20,000 arguments for each of 93 functions (`check/reals.sh`) | with and without AVX2: 69 functions within 0.6 units in the last place, the others within 1, except for the Bessel functions near their zeros |
| Mathematics against glibc 2.44 on special values, in all four rounding modes, with error numbers and flags | equal, but for what `check/known/reals` lists with its cause |
| musl's libc-test, mathematics | 193 programs pass, 3 fail that fail on glibc too, 3 don't compile with glibc's headers |
| Defences: smashed stack, double free, stray pointers, overwritten links and constants, the mode that finds writes after free, `__*_chk`, a new heap address in each run, a set-uid program's variables, all of it again with `-static-pie` | as they should be |
| musl's libc-test, functional and regression, static, beside glibc 2.41 | 139 programs: 121 pass, 14 fail that fail on glibc too, 1 doesn't compile with glibc's headers, 3 need something that is missing here. Its mathematics has a row of its own |
| Open POSIX tests from LTP, beside glibc 2.41 | 1,570 programs: 1,425 pass, 133 end with the same verdict as on glibc, 1 doesn't link, 11 differ. Of these, 8 are for priority ceilings, 1 needs message catalogs, and 2 end by chance on both: one reads a structure it never filled, in the other two processes race for a semaphore |
| busybox 1.36.1, its own suite | 907 pass, 18 fail, the same as on glibc |
| Its shells `ash` and `hush`, 692 scripts | the same as on glibc, except for one or two that depend on timing on both |
| Thread stress | 241 runs of `check/threads.c`, 16 at a time, without a hang in the current version, and 24 runs each of the cases for cancellation, `fclose` beside `fflush(0)`, `setuid` and `popen`. One run of an earlier version was still alive at its time limit, and the cause wasn't found |
| Without AVX2, with `PLAIN=1` | every comparison above that runs one object on both libraries: the same result as with AVX2 |
| Debian 13's own programs on the shared library, in a container (`check/debian.sh`, and with `blibc-many`) | 34 of 34 and 37 of 37 lines give the same output and exit code as on glibc. Debian's `cat` says which library it has in memory: the file that was checked, by its sha256, and nothing of glibc's |
| The loader's protections (`check/defend.sh`): read-only after binding, no executable stacks or writable code, random places and canaries, constructors once, 40,000 damaged libraries (`check/defend.sh 20000`), each by a short and by a long path, every single byte of the headers, tables and data of three small libraries with all 255 other values (`BYTES=all`), opened by a path and by a name, and with nine values at a program's start, 200 damaged caches, set-uid programs beside glibc | all hold, and each check fails on a library without them |
| T3 Code 0.1.17 in a container (`check/t3code.sh`): its server, pairing, search, git, terminals and database; its native modules (ONNX, koffi, ffi-rs, node-pty, tree-sitter, speech); Claude Code, Codex and OpenCode start; one whole turn of Claude in a thread, against a stand-in for its API | the same as on glibc |
| Debian's lines once more, each program with a `malloc` of its own (`FOREIGN=1 check/debian.sh`) | the library never mixes up whose memory is whose |
| Complex numbers, all three types (`check/cplx.sh`): 60,552 special answers beside glibc's, 14,400 random numbers for each function against MPC | special answers as glibc, but for 52 where glibc's are less exact. `double`: `cexp`, `csin`, `ccosh` and the like are wrong by 1.9 units in the last place at most (glibc 2.6), `ctan` and `ctanh` by 4.4 (4.9), `clog`, `csqrt` and the arc functions by 1.1 (4.0) |
| The mathematics once more, built by an LLVM made eager to do both sides of a branch (`check/order.sh`) | the same values and exception flags, with LLVM 18, 19 and 20. Before this check 2,166 special values depended on LLVM's choices, and 48 on its version |
| `_Float128`, `jnl` and `ynl` (`check/quads.sh`): 141,384 special values in four rounding modes beside glibc, and random numbers against MPFR and MPC | every one of 32,385 random answers is rounded as it should be. glibc rounds 8,072 of them wrongly. Two to six times as fast as glibc for most functions, slower for `sqrtf128`, `erfcf128`, `lroundf128`, `jnl` and `ynl` |
| The names of glibc that 4,162 packages of Debian 13 import, with their versions (`check/names.sh`) | 1,783 of 1,796 are there, the others are in `check/known/names` with who needs them |
| `wordexp`, `getaddrinfo_a`, the old number and random functions, `ungetc` 500 times, dates out of range and others (`check/needed.c`) | the same as on glibc. Where glibc leaves POSIX's rules for `wordexp`, ours follow them |
| System calls after a program's start (`check/kernel.sh`), which filters such as chrony's list one by one | none that glibc doesn't make in the same work; of 302 functions called one after another, 9 make one that glibc doesn't make there, `clone` and `rt_sigaction` for `clone3`, or `lseek` when a stream that was read is closed, with the reason in `check/known/kernel` |
| Debian 13's servers (`check/servers.sh`): dbus, cron, rsyslog, nginx with 200 requests at once, PostgreSQL, sudo, git's daemon, chrony, python3 and perl. And a whole Debian that systemd starts, with a login over ssh, a user's session, the journal, and a container in podman | the same as on glibc |
| Debian 13's sshd (`check/sshd.sh`): logins by key and by password, a wrong one, exit codes, a terminal, sftp, scp, 20 at once, and the records in utmp and wtmp | the same as on glibc |
| Libraries at run time (`check/dl.sh`): names, errors, variables in 300 threads, exceptions through libraries | the same as on glibc |

Where we differ from glibc on purpose:

- `%#g` keeps its zeros when rounding reaches the next power of ten.
- Rules in `TZ` hold before 1970, and summer time holds in very far years.
- `PST8PDT` and its like have no rule. Without a zone file of that name, both libraries take New York's dates. Ours change at two o'clock by the zone's own clocks. glibc changes at New York's hour or some hours beside it, and gives New York's time itself after 2037.
- A name of a time zone in a damaged file, or a damaged rule at its end, can give another answer. glibc turns to UTC where we go on with the last time known.
- In UTF-8, `?` in a shell pattern is one character. glibc also lets it match one byte of several.
- `^`, `$` and `\b` in regular expressions hold only where they should. glibc sometimes takes them wrongly after a line's end or when they are repeated.
- `rand_r` gives other numbers for the same seed.
- `fgetpwent` and `fgetgrent` leave out the lines for NIS, which begin with `+` or `-`, as `getpwnam` does in both libraries.
- Ranges such as `[à-ï]` go by character number in every locale. In en_US.UTF-8, glibc goes by its sorting table.

Known limits: `swscanf` counts bytes and not characters in widths and `%n`, which differs beyond ASCII. priority ceilings for mutexes (`PTHREAD_PRIO_PROTECT`) are refused. 32 `pthread_atfork` sets, 56 named semaphores open at once, 48 addresses for one name. `mlockall` also counts the memory that the heap has reserved and not used, up to 64 MiB at a time, so it can fail where the limit for locked memory is low. `/etc/localtime` is read once. `%n` works in a format that can be written to. Cancelling a thread doesn't run the destructors of C++ objects.

### Checked by somebody else

An independent check of aa2de56 found 17 faults, and three more rounds found others, mostly in how damaged library files are loaded. All of those are fixed, each with a case in `check/`. The fourth round, on c4646e5, found nothing more at first, and later the first fault below: Debian's programs, 2.2 million loads of damaged libraries, and libraries made for that check alone.

A fifth check was for use below logins. It found faults in several builds, each fixed and checked again, and passed commit e343a5a on December 24, 2026: `libc.so.6` with the sha256 `30c2eb6f714a03e9f2a0e0d63522280c10c73e448c07557b5c183746b4e779a2`.

- **On that build:** 1,500 runs of random calls on the records of logins, with records cut short among them, bursts and ends of detached threads, sshd, and libraries at run time.
- **On b7b8907, which differs only in how one such record is read:** a whole Debian that systemd starts, with real logins; chrony with its seccomp filter, and filters made for the check that end a program at a call glibc doesn't make; detached threads that end during signals, `setuid` and `fork`; random lines for `wordexp`; and this project's own checks, with Debian's programs and damaged libraries.
- **Not checked by anybody else on it:** processors without AVX-512, which were emulated on an earlier build; the build without assembly (`TEXT=blood`); the numbers for speed; programs that run for days; and the test suites of SQLite, OpenSSH and curl.

The author's own checks passed on that build too. Without assembly, those were `check/all.sh`, `check/dl.sh` and `check/debian.sh`. For processors without AVX-512, eleven of the programs in `check/` ran with QEMU as a Haswell and as a Nehalem, and gave the same answers except where QEMU lacks a system call. No such processor was at hand. The POSIX tests from LTP were last run on an earlier build.

### Known faults

- Fixed on December 24, 2026, and present in earlier versions, ab3c304 included. With AVX2 but without AVX-512, as in most desktop computers, `memcmp` and `bcmp` of no bytes read 32, so an empty slice in Rust could crash. With AVX2 or AVX-512, `strncmp` could read past its limit where the limit and a page end together. The independent check has passed the fixes.
- Commit 062965a alone has a fault that is fixed since: `exp10f`, and `pow10f`, its other name, stop the program for arguments from -45.15 to -37.93, where the result is smaller than a normal `float`.
- Commit fcd519e and all before it have a fault that is fixed since: `strtod`, `strtof`, `atof` and `wcstod` read behind the end of a text of more than 19 zeros with a point, a second point and a zero, such as `0.00000000000000000000.0`. The number was wrong, and a program could crash.
- What `popen` and `posix_spawn` start calls `rt_sigaction` before the new program runs, where glibc's `clone3` does without. A filter that forbids that call ends it.
- `wordexp` has no `%`, `<<`, `==` or `?:` in `$((...))`, and leaves the `~` in `a=~` as it is.
- Many detached threads made at once take two to three times as long as on glibc.
- After a burst of threads that detach themselves, some of their stacks stay mapped until the next thread is made or ends.
- `dl_iterate_phdr` in one thread while a `dlopen` fails in another can see the library that is just going away.

### Mistakes with memory

- **Always on:** a double free, a pointer into a block and a pointer that was never handed out stop the program, in `free` and in `realloc`. So does a link between free blocks that was written over, when it is used.
- **Not always noticed:** a write to a block after it was freed. The blocks a thread keeps for its next `malloc` hold no links, so such a write changes nothing the allocator relies on, and the program goes on. It can still damage the program's own data, once the block is handed out again.
- **`BLIBC_CHECK_HEAP=1` in the environment finds those writes.** Freed blocks are filled with a pattern and wait behind up to 8191 others or 64 MiB. A damaged one stops the program when its turn comes, or when the program ends. Blocks over 16 KiB can't be touched while they wait. The mode costs time and memory, and is off for set-uid programs.

### Memory that is given back

What a program frees goes back to the kernel after about a second of rest. There is no helper thread. A later `malloc` or `free` does it, or the first call that waits: `poll`, `epoll_wait`, `read`, `accept`, `nanosleep`, a mutex or condition and others wait for half a second, give the memory back if nothing came, and go on waiting. That only happens when more than about 4 MiB is free. A program that frees and then computes without waiting or allocating keeps what it freed. `select` with a time limit, `clock_nanosleep` and `waitpid` don't give anything back that was freed in the last half second.

### Cancellation

Reading and writing a stream is where a thread can be cancelled. The library then lets go of every stream it held for the thread, and what the program locked with `flockfile` stays the program's to unlock. `fopen` with `c` in the mode turns that off, as in glibc.

## Debian programs that start

Unchanged, from Debian 13, in a container where only glibc's files were replaced. `check/debian.sh` and `check/debian.sh blibc-many` run what is listed here, in `check/debian.list` and in `check/many.list`, on glibc too and compare. That they pass says that these uses work, not that all do.

| Package | Version | What was tried |
|---|---|---|
| coreutils | 9.7-3 | `ls`, `sort`, `cp`, `chmod`, `stat`, `du`, `date`, `id`, `factor` and others |
| bash | 5.2.37-2+b10 | arithmetic, arrays, traps, jobs, process substitution, UTF-8 |
| grep | 3.11-4 | basic, extended and Perl patterns |
| sed | 4.9-2+deb13u1 | addresses, groups, `y` |
| mawk | 1.3.4.20250131-1 | fields, arrays, `printf` |
| findutils | 4.10.0-3 | `find`, `xargs` |
| tar | 1.35+dfsg-3.1 | packs and unpacks, with gzip |
| perl-base | 5.40.1-6+deb13u1 | hashes, patterns, users, services |
| perl | 5.40.1-6+deb13u1 | modules in C: `POSIX`, `List::Util`, `Data::Dumper` |
| git | 1:2.47.3-0+deb13u1 | init, commit, log, diff, clone, push, gc, blame, grep, fsck |
| python3 | 3.13.5-1 | threads, processes, `json`, `re`, `hashlib`, `ctypes`, `sqlite3`, `decimal` |
| sqlite3 | 3.46.1-7+deb13u2 | tables, sums, functions |
| bc | 1.07.1-4 | 30 digits of pi |
| file | 1:5.46-5 | text and ELF |
| procps | 2:4.0.4-9 | `ps`, `free`, `uptime` |
| util-linux | 2.41.5-0+deb13u1 | `column`, `lsblk`, `uuidgen`, `hexdump`, `mountpoint` |
| openssl | 3.5.10-1~deb13u1 | a digest |
| xz-utils | 5.8.1-1+deb13u2 | `xz` and `zstd`, there and back |
| binutils | 2.44-3 | `readelf`, `strings`, `objdump` |
| nodejs | 20.19.2+dfsg-1+deb13u3 | HTTP server and `fetch`, 24 starts of it, workers, child processes, files, `crypto`, `zlib`, `Intl`, WebAssembly |
| python3-numpy | 1:2.2.4+ds-1 | complex numbers in `double` and `long double`, eigenvalues |
| octave | 9.4.0-1 | roots, a Fourier transform, complex arcs |
| r-base-core | 4.5.0-3 | a linear model, roots, complex numbers |
| gnuplot-nox | 6.0.2+dfsg1-1 | complex powers |
| postgresql-17 | 17.12-0+deb13u1 | `initdb`, a query in single-user mode |
| redis-server | 5:8.0.2-3+deb13u3 | server and client, a script |
| gcc-14, clang-19 | 14.2.0-19, 1:19.1.7-3+b1 | C and C++ programs with exceptions, compiled, linked and run |
| golang-1.24-go, rustc, cmake | 1.24.4-1, 1.85.1+dfsg1-1+deb13u1, 3.31.6-2 | a program built and run, a project with Ninja |
| ruby3.3, php8.4-cli, lua5.4 | 3.3.14-0+deb13u1, 8.4.29-1~deb13u1, 5.4.7-1+b2 | threads, complex numbers, JSON, dates |
| ffmpeg, imagemagick, ghostscript, sox | 7:7.1.6-0+deb13u1, 8:7.1.1.43+dfsg1-1+deb13u15, 10.05.1~dfsg-1+deb13u3, 14.4.2+git20190427-5+b3 | test pictures and tones, blur, PostScript, FLAC |
| e2fsprogs, btrfs-progs, parted, qemu-utils | 1.47.2-3+b12, 6.14-1, 3.6-5+deb13u1, 1:10.0.13+ds-0+deb13u1 | file systems and partitions in a file, checked again |
| passwd, sudo | 1:4.17.5-0+deb13u1, 1.9.16p2-3+deb13u8 | adds, changes and removes a user and a group; `sudo`, `su` |
| elfutils, gdb | 0.192-4, 16.3-1 | help, headers, a breakpoint and a variable |
| tmux, rsync, 7zip, vim-tiny, iproute2, man-db | 3.5a-3, 3.5.0+ds1-0+deb13u2, 25.01+dfsg-1~deb13u2, 2:9.1.1230-2+deb13u2, 6.15.0-1, 2.13.1-1 | a session, a copy, an archive, a sorted file, links, a page |

glibc's own tools `getent`, `iconv` and `gencat` don't start: they use private parts of glibc and belong to it. `locale`, `getconf` and `zdump` do.

## Speed

`bench/run.sh` measures every row against glibc, musl, LLVM's libc, mimalloc, jemalloc and tcmalloc in their newest releases, and `bench/table.py` prints the table, lost rows too.

`docs/table.md` is that table, and `docs/climb.md` says what was changed for it, and what each step cost.

### Start-up

Microseconds from `vfork` to `waitpid` above an assembly program that only exits. Middle of six passes of 4,000 starts each, in random order on one core, commit e8cbcb2; in brackets the lowest and highest pass. Every defence listed above is in.

| | Memory, `snprintf`, `puts` | Only `write` | System calls of the first |
|---|---|---|---|
| **blibc, static** | **34** (32 to 36) | 10.4 (10.3 to 12.7) | 6 |
| musl 1.2.6, static | 44 (43 to 46) | 10.2 (9.8 to 10.6) | 11 |
| musl, dynamic | 103 (101 to 107) | | |
| glibc 2.44, static | 173 (170 to 181) | | 18 |
| glibc, dynamic | 305 (301 to 314) | | 40 |

The host was slower in this hour than when this page said 22 and 28 µs: only numbers of one table can be compared. An early version of it claimed 10 µs and a clear lead over musl. That measurement was wrong: the assembly program always ran right after the slowest one, which made it look slower and everything else faster.

Shared programs, with the loader's work: microseconds from `vfork` to `waitpid`, middle of 200 starts (38 for git, bash and python3, 16 for node), in random order. All but node are held on one core. The first four rows are small programs with that many libraries of 40 functions each. The others are Debian 13's own files, and only the loader's path in them was changed. `bench/shared.sh` repeats it.

| | blibc | glibc 2.41 | musl 1.2.6 | |
|---|---|---|---|---|
| no library of its own | **103** | 238 | 107 | level with musl |
| 1 library | **129** | 247 | 129 | level with musl |
| 5 libraries | **193** | 320 | 218 | 1.13x faster |
| 50 libraries | **1,203** | 1,559 | 1,580 | 1.30x faster |
| `git --version` | **548** | 661 | | 1.21x faster |
| `bash -c :` | **497** | 717 | | 1.44x faster |
| `python3 -c pass` | 6,695 | 6,737 | | level |
| `node -e 0` | **54,964** | 61,490 | | 1.12x faster |

Between runs the times of git and python3 moved by up to 40% with the load of the host, for both libraries together. Every function is still bound at the start. Binding is about 5% of node's start, the largest program here, so lazy binding would gain little and leave the tables of addresses writable.

## The hardest parts ahead

1. **The dynamic loader with glibc's versions.** Debian's `libstdc++`, `libgcc_s` and NSS modules use names marked `GLIBC_PRIVATE` and the loader's inner structures. No public document describes them. They can only be learned from the symbol tables of the programs and from behavior.
2. **All or nothing.** One missing name stops a program before `main`, and glibc has thousands.
3. **Mathematics.** Programs compare digits, and glibc 2.44 rounds most functions of `double` correctly. Ours are within one unit, not equal.
4. **Sorting rules and `iconv`.** Tables of tens of thousands of entries, and `sort` must give the same order as before.
5. **Blood itself** is pre-alpha. The build depends on the shape of its output, and says so when that changes.

## For the next one here

- `src/` is Blood, `prim/` is LLVM IR for what Blood can't say, `crt/` is assembly, `build/` turns them into `out/lib`, `check/` compares with glibc.
- To add a function: `@export("blc_NAME") pub fn c_NAME(...) needs { Raw }` in `src/`. Other names for it go in `symbols.txt`. Pointers are `u64`. Put `@overflow(wrap)` on anything that does arithmetic on addresses.
- Blood refuses a function with more than about 180 statements, and an `@export` without `needs` can't be called from Blood. A text literal inside a loop or before an early return can pull in Blood's runtime: the build then stops, and moving the literal out helps.
- A struct of 16 bytes comes back in two registers, a larger one through memory. `bare.py` compares the types of each primitive, because the linker doesn't.
- Memory the library uses for itself comes from `c_malloc` and goes to `c_free`. What a program gets to free comes from `Raw.pub_malloc`, so that a program's own allocator serves both.
- Build and test on a virtual machine, never on one that people use.
