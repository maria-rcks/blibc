/* A case for each fault that an independent check found, and for others of the same kinds: sizes that wrap, fixed room for text of any
   length, failures of the kernel that nobody looks at, locks in two orders, locks of threads that are cancelled, open descriptors.
   Each case runs in a process of its own with a limit of 55 seconds, all side by side. usage: SEED ROUNDS FOLDER [CASE] */
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <arpa/nameser.h>
#include <err.h>
#include <errno.h>
#include <fcntl.h>
#include <fnmatch.h>
#include <getopt.h>
#include <glob.h>
#include <grp.h>
#include <linux/filter.h>
#include <linux/seccomp.h>
#include <locale.h>
#include <malloc.h>
#include <mntent.h>
#include <pthread.h>
#include <pwd.h>
#include <regex.h>
#include <resolv.h>
#include <search.h>
#include <semaphore.h>
#include <shadow.h>
#include <gshadow.h>
#include <signal.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/random.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <syslog.h>
#include <time.h>
#include <unistd.h>
#include <wchar.h>
static uint64_t s; static unsigned rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull) >> 33; }
static int pick(int n) { return rnd() % n; }
static const char *dir; static void *volatile keep;
static char *path(const char *n) { static char b[4][600]; static int i; i = (i + 1) & 3; snprintf(b[i], 600, "%s/%s", dir, n); return b[i]; }
/* what a piece of code does to its process: 0 for a normal end, otherwise the signal */
#define ENDS(...) ({ fflush(stdout); pid_t p_ = fork(); if (!p_) { close(2); open("/dev/null", 1); __VA_ARGS__; _exit(0); } int st_; waitpid(p_, &st_, 0); WIFSIGNALED(st_) ? WTERMSIG(st_) : 0; })
static char *at_page_end(const char *t) { long n = strlen(t) + 1; char *m = mmap(0, 8192, 3, MAP_PRIVATE | MAP_ANON, -1, 0); munmap(m + 4096, 4096); return memcpy(m + 4096 - n, t, n); }

// --- memory
static void realloc_huge(void) {
  static const size_t have[] = {1, 100, 2000, 17000, 20000, 65536, 300000, 900000, 1100000, 5000000}, less[] = {0, 1, 15, 4095, 4096, 65535, 70000, 1 << 20, 1ul << 40, 1ul << 62, (1ul << 63) - 1};
  for (int i = 0; i < 10; i++) for (int j = 0; j < 11; j++) { char *p = malloc(have[i]); memset(p, 7, have[i]); errno = 0; char *q = realloc(p, SIZE_MAX - less[j]); int e = errno, ok = !q; if (!q) { for (size_t k = 0; k < have[i]; k++) ok &= p[k] == 7; free(p); } printf("%zu %d %s %d\n", have[i], j, q ? "GIVEN" : "refused", e); if (!ok) puts("damaged"); }
  errno = 0; keep = reallocarray(0, 1ul << 40, 1ul << 40); printf("%d %d\n", !keep, errno); errno = 0; keep = calloc(1ul << 40, 1ul << 40); printf("%d %d\n", !keep, errno); errno = 0; keep = malloc(PTRDIFF_MAX); printf("%d %d\n", !keep, errno); errno = 0; keep = valloc(SIZE_MAX - 100); printf("%d %d\n", !keep, errno);
}
static void align_huge(void) {
  for (int a = 3; a < 64; a++) for (int k = 0; k < 9; k++) { static const size_t n[] = {0, 1, 5000, 0x7fffffffffff0000, 0x7fffffffffff0001, PTRDIFF_MAX, 1ul << 63, SIZE_MAX - 4096, SIZE_MAX}; void *p = 0; if (n[k] <= 5000 && a > 24) continue; errno = 0; int r = posix_memalign(&p, 1ul << a, n[k]); printf("%d %d: %d %d", a, k, r, p && (uintptr_t)p % (1ul << a)); if (n[k] > 5000) { errno = 0; p = aligned_alloc(1ul << a, n[k]); printf(" %d %d", !p, errno); errno = 0; p = memalign(1ul << a, n[k]); printf(" %d %d", !p, errno); } else free(p); puts(""); }
  errno = 0; keep = memalign((1ul << 63) + 1, 8); printf("%d %d\n", !keep, errno); keep = memalign(48, 100); printf("%d\n", (int)((uintptr_t)keep % 64)); free(keep);
}
static void free_middle(void) {
  int stopped = 0, all = 0; for (int a = 32; a <= 2048; a *= 2) for (int n = 24; n < 3000; n += n / 2) { all++; stopped += ENDS(({ void *m[40]; for (int i = 0; i < 40; i++) m[i] = aligned_alloc(a, n); char *volatile p = malloc(n + a - 16); memset(p, 0, n + a - 16); free(p + 16); keep = m; })) == SIGABRT; } printf("into the middle of a block: %d of %d stopped\n", stopped, all);
  static const size_t big[] = {17000, 70000, 300000, 2000000}; for (int i = 0; i < 4; i++) printf("%zu: %d %d\n", big[i], ENDS(({ char *volatile p = malloc(big[i]); memset(p, 0, big[i]); free(p + 16); })), ENDS(({ char *volatile p = malloc(big[i]); memset(p, 0, big[i]); free(p + 4096); })));
  printf("twice: %d\n", ENDS(({ char *volatile p = aligned_alloc(64, 40); keep = aligned_alloc(64, 40); free(p); free(p); })));
  /* and what was handed out from a middle comes back whole, in any order and from another thread */
  for (int turn = 0; turn < 300; turn++) { char *m[60]; int n[60]; for (int i = 0; i < 60; i++) { int a = 16 << pick(8); n[i] = pick(9000); m[i] = pick(3) ? aligned_alloc(a, n[i]) : malloc(n[i]); memset(m[i], i, n[i]); } for (int i = 0; i < 60; i++) { int j = pick(60); char *t = m[i]; int k = n[i]; m[i] = m[j]; n[i] = n[j]; m[j] = t; n[j] = k; } for (int i = 0; i < 60; i++) { char c = n[i] ? *m[i] : 0; for (int k = 0; k < n[i]; k++) if (m[i][k] != c) { puts("two owners"); return; } if (pick(3)) free(m[i]); else { int k = pick(9000), l = k < n[i] ? k : n[i]; m[i] = realloc(m[i], k + 1); for (int q = 0; q < l; q++) if (m[i][q] != c) { puts("lost by realloc"); return; } free(m[i]); } } } puts("blocks whole");
}
static void calloc_locked(void) {
  static const size_t n[] = {1500, 20000, 100000, 900000, 3000000}; for (int all = 0; all < 2; all++) { if (all) mlockall(MCL_CURRENT); for (int i = 0; i < 5; i++) { char *m[20]; for (int k = 0; k < 20; k++) { m[k] = malloc(n[i]); if (!all && n[i] < 200000) mlock(m[k], n[i]); memset(m[k], 'S', n[i]); } for (int k = 0; k < 20; k++) free(m[k]); malloc_trim(0); size_t bad = 0; for (int k = 0; k < 20; k++) { m[k] = calloc(1, n[i]); for (size_t j = 0; j < n[i]; j++) bad += m[k][j] != 0; } printf("%zu: %zu old bytes\n", n[i], bad); for (int k = 0; k < 20; k++) free(m[k]); } }
}
static void sizes_huge(void) {
  errno = 0; printf("%d", hcreate(SIZE_MAX / 2)); printf(" %d\n", errno); char *b = 0; size_t n = 0; FILE *f = open_memstream(&b, &n); fputs("abc", f); int r = fseeko(f, (1ll << 62) + 5, SEEK_SET); printf("%d\n", r == 0 && fputc('x', f) == 'x' && fflush(f) == 0); fclose(f);
  static const size_t st[] = {SIZE_MAX, SIZE_MAX - 4096, SIZE_MAX - 100000, 1ul << 60, 1ul << 47}; for (int i = 0; i < 5; i++) { pthread_attr_t a; pthread_attr_init(&a); int x = pthread_attr_setstacksize(&a, st[i]); pthread_t t; int y = pthread_create(&t, &a, (void *(*)(void *))strlen, "x"); printf("%d %s\n", x, y ? "refused" : "STARTED"); if (!y) pthread_join(t, 0); pthread_attr_init(&a); pthread_attr_setguardsize(&a, st[i]); y = pthread_create(&t, &a, (void *(*)(void *))strlen, "x"); printf("%s\n", y ? "refused" : "STARTED"); if (!y) pthread_join(t, 0); }
}

// --- patterns
static void patterns_broken(void) {
  static const char *p[] = {"*(", "a*(b", "*(a", "**(", "+(", "?(", "!(", "@(a|", "*(*(", "a**(b*", "[", "[[", "[[.", "[[.a", "[[.a.", "[[=", "[[=a", "[[:", "[[:alpha", "[[:alpha:", "[a-", "[a-[.", "[!", "[]", "[!]", "\\", "[\\", "[a\\", "*[", "(", "*(a)(", "*(a)*("}, *t[] = {"", "x", "ab", "a(b", "(", "[", "a", "xyz(", "[[.", "\\", "*(", "a*(b", "[[=", "[[=a", "[[:", "[[.a", "[=", "[a-", "[!"};
  for (int i = 0; i < 32; i++) for (int j = 0; j < 19; j++) { char *a = at_page_end(p[i]), *b = at_page_end(t[j]); printf("%s %s:", p[i], t[j]); for (int f = 0; f < 6; f++) printf(" %d", fnmatch(a, b, f == 0 ? 0 : f == 1 ? FNM_EXTMATCH : f == 2 ? FNM_PATHNAME : f == 3 ? FNM_NOESCAPE : f == 4 ? FNM_EXTMATCH | FNM_PATHNAME | FNM_PERIOD : FNM_CASEFOLD)); puts(""); munmap((void *)((uintptr_t)a & -4096), 4096); munmap((void *)((uintptr_t)b & -4096), 4096); }
}
/* numbers that end with the page behind them missing: many zeros, a second point, an exponent without digits, and any other mix of those signs */
static void numbers_end(void) {
  static const char *part[] = {"0", "0", "00000000", "0000000000000000", ".", ".", "1", "9", "123456789", "e", "e5", "E-", "-", "+", "x", "0x", "p", "f", "a", " ", "inf", "nan("};
  for (int i = 0; i < 30000; i++) { char t[260] = ""; int n = 1 + rnd() % 9; while (n--) strcat(t, part[rnd() % 22]);
    char *a = at_page_end(t), *e; errno = 0; double d = strtod(a, &e); printf("<%s> %a %d %d", t, d, (int)(e - a), errno); errno = 0; float f = strtof(a, &e); printf(" %a %d", f, errno); long double l = strtold(a, &e); printf(" %La %d", l, (int)(e - a));
    int k = strlen(t); char *m = mmap(0, 8192, 3, MAP_PRIVATE | MAP_ANON, -1, 0); munmap(m + 4096, 4096); wchar_t *w = (wchar_t *)(m + 4096) - k - 1, *we; for (int j = 0; j <= k; j++) w[j] = t[j]; d = wcstod(w, &we); printf(" %a %d\n", d, (int)(we - w)); munmap(m, 4096); munmap((char *)((uintptr_t)a & -4096), 4096); }
}
static void braces(void) {
  /* deep, wide and without an end */
  char b[9000]; glob_t g; chdir(dir); static const int n[] = {1, 10, 100, 2000}; for (int i = 0; i < 4; i++) for (int k = 0; k < 4; k++) { char *p = b; for (int j = 0; j < n[i]; j++) *p++ = '{'; *p++ = 'a'; if (k & 1) *p++ = ',', *p++ = 'b'; for (int j = k & 2 ? 1 : 0; j < n[i]; j++) *p++ = '}'; *p = 0; int r = glob(b, GLOB_BRACE | GLOB_NOCHECK, 0, &g); printf("%d %d: %d %zu %.40s\n", n[i], k, r, r ? 0 : g.gl_pathc, r || !g.gl_pathc ? "" : g.gl_pathv[0]); if (!r) globfree(&g); }
}

// --- random bytes when the kernel gives none
static void deny(int nr, int nr2) { struct sock_filter f[] = {BPF_STMT(BPF_LD | BPF_W | BPF_ABS, 0), BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, nr, 1, 0), BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, nr2, 0, 1), BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ERRNO | EPERM), BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW)}; struct sock_fprog p = {5, f}; prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0); if (prctl(PR_SET_SECCOMP, SECCOMP_MODE_FILTER, &p)) puts("no filter"); }
static void random_denied(void) {
  for (int k = 0; k < 2; k++) for (int f = 0; f < 3; f++) { int r = ENDS(({ deny(SYS_getrandom, k ? SYS_openat : SYS_getrandom); unsigned a[4]; int same = 0; memset(a, 0x55, sizeof a); for (int i = 0; i < 4; i++) { if (f == 0) a[i] = arc4random(); else if (f == 1) a[i] = arc4random_uniform(-5); else arc4random_buf(&a[i], 4); for (int j = 0; j < i; j++) same += a[i] == a[j]; same += a[i] == 0x55555555; } if (same) _exit(raise(SIGUSR1)); })); printf("%d %d: %s\n", k, f, r == SIGUSR1 ? "NOT RANDOM" : "random or stopped"); }
  int r = ENDS(({ deny(SYS_getrandom, SYS_openat); char b[16]; if (!getentropy(b, 16)) raise(SIGUSR1); })); printf("getentropy: %d\n", r); r = ENDS(({ chdir(dir); deny(SYS_getrandom, SYS_getrandom); for (int i = 0; i < 9; i++) { char t[] = "tXXXXXX"; if (mkstemp(t) < 0) raise(SIGUSR1); unlink(t); } })); printf("mkstemp: %d\n", r);
}

// --- streams and threads
static int fd[2]; static FILE *pipe_in; static volatile int here;
static void full_pipe(void) { pipe(fd); fcntl(fd[1], F_SETFL, O_NONBLOCK); char b[4096] = {0}; while (write(fd[1], b, 4096) > 0); while (write(fd[1], b, 1) > 0); fcntl(fd[1], F_SETFL, 0); }
static void drain(void) { static char b[4096]; fcntl(fd[0], F_SETFL, O_NONBLOCK); while (read(fd[0], b, 4096) > 0); }
static ssize_t leave_cookie(void *c, char *b, size_t n) { pthread_exit((void *)5); }
static void *blocks(void *a) {
  char b[100]; char *l = 0; size_t n = 0; here = 1; switch ((long)a) {
    case 0: fgets(b, 100, pipe_in); break; case 1: fgetc(pipe_in); break; case 2: getline(&l, &n, pipe_in); break; case 3: fread(b, 1, 100, pipe_in); break; case 4: fscanf(pipe_in, "%99s", b); break;
    case 5: flockfile(pipe_in); pthread_cleanup_push((void (*)(void *))funlockfile, pipe_in); fgets(b, 100, pipe_in); pthread_cleanup_pop(1); break; case 6: fprintf(pipe_in, "%0200d\n", 5); break; case 7: fputs("text\n", pipe_in); fflush(pipe_in); break; case 8: fputs("more\n", pipe_in); fflush(0); break; case 9: case 10: fprintf(stderr, "%d %s\n", 5, "x"); break; case 11: fgetc(pipe_in); break; }
  return 0; }
static void cancelled(void) {
  for (long k = 0; k < 12; k++) { if (k < 6) { pipe(fd); pipe_in = fdopen(fd[0], "r"); } else { full_pipe(); if (k == 6) { pipe_in = fdopen(fd[1], "w"); setvbuf(pipe_in, 0, _IONBF, 0); } else if (k < 9) pipe_in = fdopen(fd[1], "w"); else if (k < 11) dup2(fd[1], 2); else { cookie_io_functions_t io = {leave_cookie}; pipe_in = fopencookie(0, "r", io); } }
    pthread_t t; void *r = 0; here = 0; pthread_create(&t, 0, blocks, (void *)k); while (!here) usleep(1000); usleep(30000); if (k < 11) pthread_cancel(t); pthread_join(t, &r); printf("%ld: ended %s", k, k == 11 ? r == (void *)5 ? "itself" : "?" : r == PTHREAD_CANCELED ? "cancelled" : "?");
    /* the program goes on with the stream, and with every other */
    if (k < 6) { write(fd[1], "ab\n", 3); char b[9]; printf(", next line %s", fgets(b, 9, pipe_in) && !strcmp(b, "ab\n") ? "read" : "?"); } else if (k < 11) { FILE *f = k < 9 ? pipe_in : stderr; drain(); printf(", next text %d %d", fputs("z", f) >= 0, fflush(f)); } else printf(", lock %s", ftrylockfile(pipe_in) ? "STAYS" : "is free");
    FILE *f = fopen("/dev/null", "w"); printf(", %d %d", f != 0, fclose(f)); printf(" %d\n", fflush(0)); if (k < 9) printf("closed %d\n", fclose(pipe_in)); fflush(stdout); }
}
static volatile int stop; static void *opens(void *a) { for (int i = 0; i < 15000; i++) { FILE *f = fopen("/dev/null", "w"); if (!f) return (void *)1; fputs("x", f); if (fclose(f)) return (void *)1; } return 0; }
static void *flushes(void *a) { while (!stop) fflush(0); return 0; }
/* Two threads call exit, and POSIX.1-2024 says that the second one waits: the first one's code counts, and its functions run to their
   end. glibc does that since 2.41; before, the second one ended the program in the middle of them. No time decides here: the second
   one calls exit when the first is in its function, and that goes on when the kernel says that the second one sleeps */
static sem_t in_function; static volatile pid_t second;
static int sleeps(pid_t t) { char n[64], b[512] = ""; snprintf(n, 64, "/proc/self/task/%d/stat", t); int f = open(n, O_RDONLY); read(f, b, 511); close(f); char *e = strrchr(b, ')'); return e && e[1] && e[2] == 'S'; }
static void slowly(void) { sem_post(&in_function); while (!second || !sleeps(second)) usleep(1000); write(1, "all done\n", 9); }
static void leave_second(int code) { while (sem_wait(&in_function)); second = gettid(); exit(code); }
static void *exits(void *a) { if (a) exit(4); leave_second(4); return 0; }
static void two_exits(void) { for (long i = 0; i < 5; i++) { fflush(stdout); pid_t p = fork(); if (!p) { sem_init(&in_function, 0, 0); atexit(slowly); fputs("text ", stdout); if (i & 1) fflush(stdout); pthread_t t; pthread_create(&t, 0, exits, (void *)(i & 1)); if (i & 1) leave_second(3); exit(3); } int st; waitpid(p, &st, 0); printf("%d %d\n", WIFEXITED(st), WEXITSTATUS(st)); } }
static void close_and_flush(void) { pthread_t t[4]; void *r; long bad = 0; for (int i = 0; i < 4; i++) pthread_create(&t[i], 0, i ? opens : flushes, 0); for (int i = 1; i < 4; i++) pthread_join(t[i], &r), bad += (long)r; stop = 1; pthread_join(t[0], &r); printf("%ld failed\n", bad); }
static void *nothing(void *a) { return a; } static void *starts(void *a) { for (int i = 0; i < 400; i++) { pthread_t t; if (pthread_create(&t, 0, nothing, a)) return (void *)1; pthread_join(t, 0); } return 0; }
static void on_time(union sigval v) { here = 1; } static void *asks(void *a) { while (!stop) { if (setuid(getuid())) return (void *)1; usleep(50); } return 0; }
static void users_and_threads(void) {
  pthread_t t[4]; void *r; long bad = 0; for (int i = 0; i < 4; i++) pthread_create(&t[i], 0, i < 2 ? asks : starts, 0); for (int i = 2; i < 4; i++) pthread_join(t[i], &r), bad += (long)r; stop = 1; for (int i = 0; i < 2; i++) pthread_join(t[i], &r), bad += (long)r; printf("%ld failed\n", bad);
  struct sigevent e = {0}; e.sigev_notify = SIGEV_THREAD; e.sigev_notify_function = on_time; timer_t m; here = 0; printf("%d", timer_create(CLOCK_MONOTONIC, &e, &m)); struct itimerspec i = {{0}, {0, 20000000}}; timer_settime(m, 0, &i, 0); printf(" %d", setuid(getuid())); while (!here) usleep(1000); printf(" %d %d\n", setgid(getgid()), timer_delete(m));
}
static void pipes_of_others(void) {
  char b[100]; FILE *a = popen("cat >/dev/null", "w"), *c = popen("sleep 0.1; echo x", "r"), *d = popen("cat", "we"); int more = 0; for (int i = 0; i < 2; i++) { FILE *f = popen("ls -l /proc/self/fd | grep -c pipe:", "r"); fgets(b, 100, f); printf("pipes in the child: %s", b); printf("%d\n", pclose(f)); } printf("%s", fgets(b, 100, c)); printf("%d %d %d\n", pclose(a), pclose(c), pclose(d));
  close(0); a = popen("cat >/dev/null", "w"); c = popen("echo y", "r"); printf("%d %s", fileno(a), fgets(b, 100, c)); printf("%d %d\n", pclose(c), pclose(a));
  /* and in a race: what one thread opens, no child of another keeps */
}

// --- text of any length
static long long file_size(const char *p) { struct stat t; return stat(p, &t) ? -1 : t.st_size; }
static const char *err_file; static void shown(const char *what, int from) { fflush(stderr); int n = file_size(path(err_file)); char *b = calloc(1, n + 1); int f = open(path(err_file), O_RDONLY); read(f, b, n); close(f); unsigned h = 0; for (int i = from; i < n; i++) h = h * 31 + (unsigned char)b[i]; printf("%s: %d %x %.60s\n", what, n, h, n > from ? b + from : ""); ftruncate(2, 0); lseek(2, 0, SEEK_SET); free(b); }
static void messages(void) {
  err_file = "err1"; freopen(path(err_file), "w+", stderr); setvbuf(stderr, 0, _IONBF, 0); static const int n[] = {1, 100, 255, 256, 500, 1000, 1023, 1024, 1500, 2000, 2048, 3000, 8000, 40000};
  extern char *program_invocation_short_name, *program_invocation_name; program_invocation_name = program_invocation_short_name = "prog"; for (int i = 0; i < 14; i++) { char *l = malloc(n[i] + 1); memset(l, 'n', n[i]); l[n[i]] = 0; openlog(l, LOG_PERROR, LOG_USER); syslog(LOG_INFO, "hello %d", 5); shown("syslog", 0); openlog("short", LOG_PERROR, LOG_USER); syslog(LOG_INFO, "%s|\n", l); shown("syslog", 0); errno = 2; syslog(LOG_INFO, "%m %s", l); shown("syslog", 0); closelog(); errno = 5; perror(l); shown("perror", 0); errno = 5; warn("%s", l); shown("warn", 0); warnx("%s!", l); shown("warnx", 0); program_invocation_short_name = l; warnx("x"); shown("name", 0); program_invocation_short_name = "prog"; free(l); }
}
static void long_numbers(void) {
  char *b = malloc(20000); for (int i = 0; i < 300; i++) { int z = i < 40 ? 1480 + i : pick(9000), d = pick(30), n = 0, f = pick(6); if (!pick(3)) b[n++] = "+-"[pick(2)]; if (f == 1) b[n++] = '0', b[n++] = '.'; if (f == 2) b[n++] = '1'; if (f == 3) b[n++] = '0', b[n++] = 'x'; memset(b + n, '0', z); n += z; for (int k = 0; k < d; k++) b[n++] = '0' + pick(10); b[n] = 0; if (f == 1) sprintf(b + n, "1e%d", z); if (f == 2) sprintf(b + n, "e-%d", z); if (f == 4) sprintf(b + n, ".5e2x"); if (f == 5) memmove(b + n, "zz", 3);
    long v = -7; unsigned long u = 7; int k = -1; double x = -7; long double y = -7; char *e; int r = sscanf(b, "%ld%n", &v, &k); printf("%d %ld %d", r, v, k); r = sscanf(b, "%li", &v); printf(" %d %ld", r, v); r = sscanf(b, "%lx", &u); printf(" %d %lx", r, u); k = -1; r = sscanf(b, "%lf%n", &x, &k); printf(" %d %a %d %a %d", r, x, k, strtod(b, &e), (int)(e - b)); r = sscanf(b, "%Lf", &y); printf(" %d %La", r, y); r = sscanf(b, "%1600lf", &x); printf(" %d %a", r, x); r = sscanf(b, "%*f%n", &k); printf(" %d %d\n", r, k); }
}
static void wide_text(void) {
  static wchar_t w[9000], o[3000]; char b[9000]; for (int i = 0; i < 200; i++) { int z = i < 60 ? 480 + i : pick(8000), n = 0, d = pick(25); if (!pick(3)) w[n++] = L' '; if (!pick(3)) w[n++] = L'-'; if (pick(2)) w[n++] = L'0', w[n++] = pick(2) ? L'.' : L'0'; for (int k = 0; k < z; k++) w[n++] = L'0'; for (int k = 0; k < d; k++) w[n++] = L'0' + pick(10); w[n] = 0; wcscpy(w + n, i % 3 == 0 ? L"e5" : i % 3 == 1 ? L" 7" : L"\u00e9"); wchar_t *e; long v = wcstol(w, &e, 10); printf("%ld %d", v, (int)(e - w)); double x = wcstod(w, &e); printf(" %a %d", x, (int)(e - w)); printf(" %lx %a\n", wcstoul(w, &e, 16), wcstof(w, 0)); }
  static const wchar_t *t[] = {L"abc", L"\u00e9\u20ac", L"a\U0001F600b", L"\xd800", 0}; for (int l = 0; l < 2; l++) { setlocale(LC_ALL, l ? "C.UTF-8" : "C"); for (int i = 0; i < 5; i++) for (int p = -1; p < 9; p++) { if (!t[i] && p >= 0 && p < 6) continue; memset(b, '#', 60); errno = 0; int r = snprintf(b, 60, "[%.*ls|%8.*ls|%-8ls]", p, t[i], p, t[i], t[i]); printf("%d %d %d %s\n", l, r, r < 0 ? errno : 0, r < 0 ? "" : b); errno = 0; if (t[i]) { r = snprintf(b, 60, "%lc|%3lc", t[i][0], t[i][1]); printf("%d %d\n", r, r < 0 ? errno : 0); } } }
  char form[4000]; int n = 0; for (int i = 130; i > 0; i--) n += sprintf(form + n, "%%%d$d ", i); int m = snprintf(b, 9000, form, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130); printf("%d %s\n", m, b);
  printf("%2$*1$d|%3$.*1$f|%1$d\n", 7, 42, 1.5); printf("%d %ls\n", swprintf(o, SIZE_MAX / 4, L"%d %s", 5, "x"), o);
}
// formats with numbered arguments, and long doubles of every pattern of bits, those included that no processor makes
static void odd_formats(void) {
  char fm[300], o[9000]; for (int i = 0; i < 30000; i++) { /* every argument is named once, or nobody knows the kinds of those before the last */ int n = sprintf(fm, "%%1$d%%2$d%%3$.1f%%4$.0s%%5$d%%6$.0Lf "); for (int k = 1 + pick(4); k > 0; k--) { int a = 1 + pick(6); static const char *fl[] = {"", "-", "0", "+", " ", "#", "-0", "'", "+0"};
      /* 1 int, 2 int, 3 double, 4 text, 5 int, 6 long double */
      const char *cv = a == 3 ? (const char *[]){"f", "e", "g", "a", "E"}[pick(5)] : a == 4 ? "s" : a == 6 ? (const char *[]){"Lf", "Le", "Lg", "La", "LG"}[pick(5)] : (const char *[]){"d", "u", "x", "o", "X", "i", "c", "hhd", "#x", "hu"}[pick(10)]; if (*cv == '#') cv++;
      /* glibc fills a negative width with zeros on the right, if there is a 0 */ const char *z = fl[pick(9)]; n += sprintf(fm + n, "%%%d$%s", a, z); if (pick(2)) n += pick(2) || strchr(z, '0') ? sprintf(fm + n, "%d", pick(40)) : sprintf(fm + n, "*%d$", (int[]){1, 2, 5}[pick(3)]); if (pick(2)) n += pick(3) ? sprintf(fm + n, ".%d", pick(30)) : pick(2) ? sprintf(fm + n, ".*%d$", (int[]){1, 2, 5}[pick(3)]) : sprintf(fm + n, "."); n += sprintf(fm + n, "%s|", cv); }
    union { long double l; struct { uint64_t m; uint16_t e; } p; } v; memset(&v, 0, sizeof v); v.p.m = (uint64_t)rnd() << 33 ^ (uint64_t)rnd() << 5 ^ rnd(); if (!pick(3)) v.p.m &= ~0ull << pick(64); if (!pick(3)) v.p.m >>= pick(64); if (pick(2)) v.p.m |= 1ull << 63; v.p.e = pick(4) == 0 ? pick(3) : pick(4) == 0 ? 0x7ffd + pick(3) : 0x3fff - 40 + pick(80); if (pick(2)) v.p.e |= 0x8000; if ((v.p.e & 0x7fff) && !(v.p.m >> 63)) v.p.m |= pick(2) ? 1ull << 63 : 0;
    /* the smallest numbers have no first bit. With one, glibc prints another number than the processor sees */ if (!(v.p.e & 0x7fff)) v.p.m &= ~(1ull << 63);
    if ((v.p.e & 0x7fff) && !(v.p.m >> 63)) v.p.m |= 1ull << 63; static const double d[] = {0, 1.5, -2.25, 1e300, 1e-310, 0.1, 123456.789, -0.0}; double x = pick(3) ? d[pick(8)] : (rnd() - 1e9) * d[pick(8)]; int p = pick(60) - 20, q = pick(40) - 10, r = snprintf(o, 9000, fm, p, q, x, "text \xc3\xa9", pick(30) - 5, v.l); printf("%s %04x%016llx %a: %d %s\n", fm, v.p.e, (unsigned long long)v.p.m, x, r, r < 0 ? "" : o); }
}
// a text that ends inside a character, right before memory that isn't there; and one far longer than the stack of its thread
static void *deep(void *a) { regex_t r; regmatch_t m[5]; int n = 60000; char *t = malloc(n + 1); for (int i = 0; i < n; i++) t[i] = "ab"[pick(2)]; t[n] = 0; t[n - 1] = 'c'; int e = regcomp(&r, a, REG_EXTENDED); int x = regexec(&r, t, 5, m, 0); printf("%s %d %d", (char *)a, e, x); if (!x) for (int i = 0; i < 5; i++) printf(" %d-%d", (int)m[i].rm_so, (int)m[i].rm_eo); puts(""); regfree(&r); return 0; }
static void regex_edges(void) {
  setlocale(LC_ALL, "C.UTF-8"); static const char *p[] = {"a.*", "[^x]*", "\\w+", "(a|\\W)*", "a|b", "\\xe9", ".$", "(.)\\1"}, *t[] = {"aa\xc3", "aa\xe2\x82", "aa\xf0\x9f\x98", "\xe2", "a\xc3\xa9", "aaa"};
  for (int i = 0; i < 8; i++) for (int j = 0; j < 6; j++) { char *a = at_page_end(t[j]) + 1; int n = strlen(t[j]); memmove(a, a - 1, n); regex_t r; regmatch_t m[2] = {{0, n}}; int e = regcomp(&r, p[i], REG_EXTENDED), x = e ? -1 : regexec(&r, a, 2, m, REG_STARTEND); printf("%d %d: %d %d", i, j, e, x); if (!x) printf(" %d-%d", (int)m[0].rm_so, (int)m[0].rm_eo); struct re_pattern_buffer b = {0}; re_set_syntax(RE_SYNTAX_GREP); const char *w = re_compile_pattern(a, n, &b); printf(" %d", w != 0); if (!w) printf(" %d", (int)re_search(&b, a, n, 0, n, 0)); puts(""); if (!e) regfree(&r); }
  static char *q[] = {"(a|b)*c", "((a)|(b))*(c)", "(a*b*)*c$"}; for (int i = 0; i < 3; i++) { pthread_attr_t a; pthread_attr_init(&a); pthread_attr_setstacksize(&a, 131072); pthread_t h; pthread_create(&h, &a, deep, q[i]); pthread_join(h, 0); }
}
// messages of a name server, damaged, right before memory that isn't there
static void dns_messages(void) {
  char *page = mmap(0, 8192, 3, MAP_PRIVATE | MAP_ANON, -1, 0); munmap(page + 4096, 4096);
  for (int i = 0; i < 20000; i++) {
    unsigned char m[600]; int n = 12, at[9], k = 0; memset(m, 0, 12); m[2] = 0x81; m[5] = 1; m[7] = pick(4); m[9] = pick(2);
    for (int r = 0; r < 1 + m[7] + m[9]; r++) { at[k++ % 9] = n; for (int l = pick(4); l > 0; l--) { int c = 1 + pick(9); m[n++] = c; while (c--) m[n++] = "abcxyz-_019*."[pick(pick(9) ? 11 : 13)]; } if (r && pick(2)) m[n++] = 0xc0, m[n++] = at[pick(k < 9 ? k : 9)]; else m[n++] = 0; m[n++] = 0; m[n++] = 1; m[n++] = 0; m[n++] = 1; if (r) { memset(m + n, 0, 6); n += 4; int d = pick(9); n++; m[n++] = d; while (d--) m[n++] = rnd(); } }
    for (int d = pick(4); d > 0; d--) switch (pick(4)) { case 0: m[pick(n)] = rnd(); break; case 1: n = 1 + pick(n); break; case 2: m[4 + pick(8)] = pick(5); break; case 3: { int a = pick(n - 1 ? n - 1 : 1); m[a] = 0xc0 | pick(2); if (a + 1 < n) m[a + 1] = pick(n); } }
    unsigned char *b = (unsigned char *)page + 4096 - n; memcpy(b, m, n); char o[1100]; ns_msg h; printf("%d", i);
    int from = pick(n);
    int e = dn_expand(b, b + n, b + from, o, pick(9) ? 300 : pick(20)); printf(" %d %s %d", e, e < 0 ? "" : o, dn_skipname(b + from, b + n)); if (n < 12) { puts(""); continue; }
    errno = 0; e = ns_initparse(b, n, &h); printf(" | %d", e); if (!e) for (int s = 0; s < 3; s++) for (int j = 0; j < ns_msg_count(h, s) && j < 5; j++) { ns_rr r; e = ns_parserr(&h, s, j, &r); printf(" %d", e); if (!e) printf(" %s %d %d", ns_rr_name(r), ns_rr_type(r), ns_rr_rdlen(r)); } puts(""); }
}
static void complaints(void) {
  err_file = "err2"; freopen(path(err_file), "w+", stderr); setvbuf(stderr, 0, _IONBF, 0); static const int n[] = {10, 190, 200, 480, 512, 1000, 5000}; for (int i = 0; i < 7; i++) { char *l = malloc(n[i] + 9), *k = malloc(n[i] + 9); memset(l, 'o', n[i]); strcpy(l + n[i], "k"); memcpy(k, "--", 2); strcpy(k + 2, l); struct option o[] = {{l, 1, 0, 'k'}, {"no", 0, 0, 'n'}, {"other", 0, 0, 0}, {"others", 0, 0, 1}, {0}}; for (int j = 0; j < 4; j++) { char *a[] = {j == 3 ? l : "prog", j == 0 ? "-z" : j == 1 ? k : j == 2 ? "--ot" : "--no=1", 0}; if (j == 1 && i & 1) strcat(k, "x"); optind = 0; printf("%d ", getopt_long(2, a, "k:", o, 0)); shown("getopt", 0); } }
}
static void hex_numbers(void) {
  for (int i = 0; i < 20000; i++) { char b[90] = "0x", *p = b + 2, *e; int n = 1 + pick(40), dot = pick(3) ? pick(n) : -1; if (i < 4000) n = 12 + pick(8); for (int k = 0; k < n; k++) { if (k == dot) *p++ = '.'; *p++ = "00000008f1234567"[pick(k > 8 && k < 24 ? 16 : 8)]; } if (pick(2)) p += sprintf(p, "p%d", pick(3) ? pick(60) - 30 : pick(3) == 0 ? pick(400) - 1200 : pick(900) - 16500); *p = 0; long double v = strtold(b, &e); unsigned char *q = (void *)&v; printf("%s %d ", b, (int)(e - b)); for (int k = 9; k >= 0; k--) printf("%02x", q[k]); printf(" %a %a\n", strtod(b, 0), strtof(b, 0)); }
}

// --- zones
static void zone_names(void) {
  static const char *z[] = {"AAA-1BBB,J60/2,J300/2", "UTC", "Europe/Paris", "CCC5", "<a-long-name-of-a-zone-that-has-more-than-forty-letters-in-it>3", "Asia/Kolkata", "NoSuch/Zone", "", "<a b>3", "<ab>3", "ab3", "<+123", "DDD4EEE", "America/New_York"}; struct tm t[56]; char *a[56], *b[56]; time_t w = 1700000000;
  for (int i = 0; i < 56; i++) { setenv("TZ", z[i % 14], 1); time_t v = w + (i / 14) * 12000000; t[i] = *localtime(&v); a[i] = tzname[0]; b[i] = tzname[1]; } for (int i = 0; i < 56; i++) printf("%s: %s %s %s %d %ld\n", z[i % 14], t[i].tm_zone, a[i], b[i], t[i].tm_isdst, t[i].tm_gmtoff);
  char *l = malloc(3000); memset(l, 'Q', 3000); strcpy(l + 2990, "-3"); setenv("TZ", l, 1); struct tm *g = localtime(&w); printf("%d %zu\n", g->tm_hour, strlen(g->tm_zone)); memcpy(l + 2990, "-4", 2); setenv("TZ", l, 1); g = localtime(&w); printf("%d\n", g->tm_hour);
  /* a zone file that is cut short while it is in use */
  FILE *f = fopen("/usr/share/zoneinfo/Europe/Paris", "r"); char d[5000]; int n = fread(d, 1, 5000, f); fclose(f); f = fopen(path("zone"), "w"); fwrite(d, 1, n, f); fclose(f); sprintf(l, ":%s", path("zone")); setenv("TZ", l, 1); g = localtime(&w); printf("%d %s\n", g->tm_hour, g->tm_zone); truncate(path("zone"), 0); w += 20000000; g = localtime(&w); printf("%d %s\n", g->tm_hour, g->tm_zone);
}
static void zone_damaged(void) {
  static const char *from[] = {"Europe/Paris", "Africa/Casablanca", "Asia/Tokyo", "Europe/Dublin"}; char l[700], q[600]; int n[4]; static unsigned char d[4][5000], b[5000]; for (int i = 0; i < 4; i++) { sprintf(l, "/usr/share/zoneinfo/%s", from[i]); FILE *f = fopen(l, "r"); n[i] = fread(d[i], 1, 5000, f); fclose(f); }
  for (int i = 0; i < 6000; i++) { int k = pick(4), m = n[k], p = 0; memcpy(b, d[k], m); while (memcmp(b + p, "TZif", 4) || !p) p++; for (int j = pick(3); j >= 0; j--) switch (pick(6)) { case 0: b[(pick(2) ? p : 0) + pick(44)] = rnd(); break; case 1: b[(pick(2) ? p : 0) + 20 + pick(6) * 4 + pick(4)] ^= 1 << pick(8); break; case 2: if (m) b[pick(m)] = rnd(); break; case 3: if (m) m = pick(m); break; case 4: { int h = p + 20 + pick(6) * 4; b[h] = 255; b[h + 1] = 255; break; } case 5: if (m > 60) b[m - 1 - pick(60)] = rnd(); }
    sprintf(q, "%s/z%d", dir, i); int f = open(q, O_CREAT | O_WRONLY | O_TRUNC, 0644); write(f, b, m); close(f); sprintf(l, ":%s", q); setenv("TZ", l, 1); static const time_t w[] = {-3000000000, 0, 700000000, 1000000000, 1700000000, 1720000000, 2100000000, 9000000000}; printf("%d", i); /* glibc takes any other rule at the end for UTC, and here the last zone goes on */ /* nor are changes out of their order the same to both */ for (p = 4; memcmp(d[k] + p, "TZif", 4); p++) ; if (m != n[k] || memcmp(b + m - 60, d[k] + m - 60, 60) || memcmp(b + p + 44, d[k] + p + 44, 8 * (d[k][p + 34] << 8 | d[k][p + 35]))) { localtime(&w[7]); puts(""); continue; } for (int j = 0; j < 8; j++) { struct tm *g = localtime(&w[j]); if (g) printf(" %ld", g->tm_gmtoff); } puts(""); }
}

// --- files of accounts and mounts
static void people(void) {
  static const char *id[] = {"0", "5", "4294967295", "4294967296", "4294967297", "18446744073709551616", "-1", "-4294967296", "+7", " 8", "9 ", "0x10", "010", "", "1a", "99999999999999999999999"}; char b[3000], *l; struct passwd p, *r; struct group g, *h; static char x[300000];
  for (int i = 0; i < 4000; i++) { char c[400]; int k = i < 16 ? i : pick(16), j = pick(16); if (i < 1000) sprintf(c, "%s:x:%s:%s:g:/h:/s", pick(5) ? "u" : "", id[k], id[j]); else { char *q = c; /* what begins with + or - is for NIS, and left out here */ if (pick(2)) *q++ = 'u'; for (int m = pick(24); m > 0; m--) *q++ = "::::::a0 1u-,#\t"[pick(15)]; *q = 0; if (c[strspn(c, " \t")] == '-') *c = 'v'; } FILE *f = fopen(path("p"), "w+"); fprintf(f, "%s\nlast:x:1:1:::\n", c); rewind(f); printf("{%s}", c); for (int m = 0; m < 3; m++) { int e = fgetpwent_r(f, &p, b, 3000, &r); if (e) { printf(" %d", e); break; } printf(" [%s|%s|%u|%u|%s|%s|%s]", p.pw_name, p.pw_passwd, p.pw_uid, p.pw_gid, p.pw_gecos, p.pw_dir, p.pw_shell); } rewind(f); for (int m = 0; m < 3; m++) { int e = fgetgrent_r(f, &g, b, 3000, &h); if (e) { printf(" %d", e); break; } printf(" (%s|%s|%u", g.gr_name, g.gr_passwd, g.gr_gid); for (char **a = g.gr_mem; *a; a++) printf("|%s", *a); printf(")"); } puts(""); fclose(f); }
  /* more text in a line than any fixed room */
  FILE *f = fopen(path("g"), "w+"); fprintf(f, "a:x:1:"); for (int i = 0; i < 20000; i++) fprintf(f, "%suser%d", i ? "," : "", i); fprintf(f, "\nb:x:2:me\n"); rewind(f); h = fgetgrent(f); int n = 0; if (h) while (h->gr_mem[n]) n++; printf("%d %s\n", n, h && n ? h->gr_mem[n - 1] : "-"); h = fgetgrent(f); printf("%s\n", h ? h->gr_name : "-"); rewind(f); fclose(f);
  memset(x, 'h', 5000); f = fopen(path("s"), "w+"); fprintf(f, "a:%.5000s:1:2:3:4:5:6:7\nb:y:1:2:3:4:5:6:7\n", x); rewind(f); struct spwd *s1 = fgetspent(f); printf("%zu", s1 ? strlen(s1->sp_pwdp) : 0); s1 = fgetspent(f); printf(" %s", s1 ? s1->sp_namp : "-"); sprintf(b, "c:z:1:2:3:4:5:6:7"); s1 = sgetspent(b); printf(" %s\n", s1 ? s1->sp_namp : "-"); fclose(f);
  f = fopen(path("gs"), "w+"); fprintf(f, "a:%.5000s:x,y:z\nb:y::\n", x); rewind(f); struct sgrp *s2 = fgetsgent(f); printf("%zu", s2 ? strlen(s2->sg_passwd) : 0); s2 = fgetsgent(f); printf(" %s\n", s2 ? s2->sg_namp : "-"); fclose(f);
  f = fopen(path("m"), "w+"); memset(x, 'o', 9000); fprintf(f, "a /a t rw 0 0\nb /b overlay %.9000s 0 0\n#%.9000s\nc /c t ro,x=\\040y 1 2\n", x, x); rewind(f); struct mntent *m; while ((m = getmntent(f))) printf("%s %s %s %zu %d %d\n", m->mnt_fsname, m->mnt_dir, m->mnt_type, strlen(m->mnt_opts), m->mnt_freq, m->mnt_passno); fclose(f);
  static const char *net[] = {"10", "10.1", "10.1.2", "10.1.2.3", "10.1.2.3.4", "256", "10.", ".1", "0x7f.1", "017", "", "1 ", "1 x", "1.2x", "300.1"}; for (int i = 0; i < 15; i++) printf("%s %x\n", net[i], inet_network(net[i]));
}

static const struct { const char *name; void (*f)(void); } cases[] = {{"realloc", realloc_huge}, {"align", align_huge}, {"middle", free_middle}, {"calloc", calloc_locked}, {"sizes", sizes_huge}, {"fnmatch", patterns_broken}, {"numbers", numbers_end}, {"braces", braces}, {"random", random_denied}, {"cancel", cancelled}, {"flush", close_and_flush}, {"exit", two_exits}, {"setuid", users_and_threads}, {"popen", pipes_of_others}, {"messages", messages}, {"scanf", long_numbers}, {"wide", wide_text}, {"formats", odd_formats}, {"regex", regex_edges}, {"getopt", complaints}, {"dns", dns_messages}, {"hex", hex_numbers}, {"names", zone_names}, {"damaged", zone_damaged}, {"people", people}};
#define N (int)(sizeof cases / sizeof *cases)
int main(int c, char **v) {
  static char full[4096]; dir = realpath(v[3], full); pid_t p[N]; char o[N][40]; signal(SIGPIPE, SIG_IGN); setvbuf(stdout, 0, _IOFBF, 1 << 16);
  /* children that are meant to crash leave no core. 1 and not 0: only that keeps the kernel from waiting for a program that collects them */
  setrlimit(RLIMIT_CORE, &(struct rlimit){1, 1});
  for (int i = 0; i < N; i++) { p[i] = 0; if (c > 4 && strcmp(v[4], cases[i].name)) continue; snprintf(o[i], 40, "out.%s", cases[i].name); if (!(p[i] = fork())) { s = atoi(v[1]) * 7919 + 17; for (const char *k = cases[i].name; *k; k++) s = s * 131 + *k; freopen(path(o[i]), "w", stdout); alarm(55); cases[i].f(); fflush(stdout); _exit(0); } }
  for (int i = 0; i < N; i++) { if (!p[i]) continue; int st; waitpid(p[i], &st, 0); printf("== %s\n", cases[i].name); FILE *f = fopen(path(o[i]), "r"); int k; while ((k = getc(f)) != EOF) putchar(k); fclose(f); if (WIFSIGNALED(st)) printf("%s: %s\n", cases[i].name, WTERMSIG(st) == SIGALRM ? "NEVER ENDED" : strsignal(WTERMSIG(st))); }
}
