/* Programs, pipes, folders, signals and jumps. */
#define _GNU_SOURCE
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <setjmp.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
extern char **environ; static sigjmp_buf j; static volatile int hits; static void on(int n) { hits += n; } static void leap(int n) { siglongjmp(j, n); }
static int by(const void *a, const void *b) { return strcmp(*(char **)a, *(char **)b); }
int main(int c, char **v) {
  char b[4096], d[600]; int st; long r = atol(v[2]); setvbuf(stdout, 0, _IOLBF, 0);
  for (long i = 0; i < r; i++) {
    printf("%d %d\n", system("exit 3"), system("kill -9 $$")); FILE *p = popen("echo one; echo two; exit 5", "r"); while (fgets(b, sizeof b, p)) printf("got %s", b); printf("%d\n", pclose(p));
    fflush(stdout); p = popen("tr a-z A-Z", "w"); fputs("to the child\n", p); printf("%d\n", pclose(p));
    posix_spawn_file_actions_t fa; posix_spawn_file_actions_init(&fa); snprintf(d, sizeof d, "%s/out", v[3]); posix_spawn_file_actions_addopen(&fa, 1, d, O_WRONLY | O_CREAT | O_TRUNC, 0600); posix_spawn_file_actions_adddup2(&fa, 1, 2); posix_spawnattr_t at; posix_spawnattr_init(&at); posix_spawnattr_setflags(&at, POSIX_SPAWN_SETSIGMASK | POSIX_SPAWN_SETPGROUP); sigset_t m; sigemptyset(&m); posix_spawnattr_setsigmask(&at, &m);
    pid_t pid; char *av[] = {"sh", "-c", "echo $0 $1; echo err >&2; exit 7", "x", 0}; int e = posix_spawnp(&pid, "sh", &fa, &at, av, environ); waitpid(pid, &st, 0); printf("%d %d ", e, WEXITSTATUS(st)); int fd = open(d, O_RDONLY); ssize_t k = read(fd, b, sizeof b); close(fd); printf("%zd %.*s", k, (int)k, b); posix_spawn_file_actions_destroy(&fa); char *no[] = {"none", 0}; printf("%d %d\n", posix_spawn(&pid, "/no/such", 0, 0, no, environ), posix_spawnp(&pid, "nosuchprogram", 0, 0, no, environ));
    fflush(stdout); pid = fork(); if (!pid) { char *a2[] = {"echo", "from", "fork", 0}; execvp("echo", a2); _exit(9); } waitpid(pid, &st, 0); printf("%d\n", st); pid = vfork(); if (!pid) _exit(12); waitpid(pid, &st, 0); printf("%d\n", WEXITSTATUS(st)); pid = fork(); if (!pid) abort(); waitpid(pid, &st, 0); printf("aborted %d\n", WTERMSIG(st));
    snprintf(d, sizeof d, "%s/dir", v[3]); mkdir(d, 0700); for (int q = 0; q < 700; q++) { snprintf(b, sizeof b, "%s/file-%d-%0*d", d, q, q % 90 + 1, q); close(open(b, O_CREAT | O_WRONLY, 0600)); } DIR *dp = opendir(d); struct dirent *en; char *names[800]; int n = 0; while ((en = readdir(dp))) names[n++] = strdup(en->d_name); rewinddir(dp); int again = 0; while (readdir(dp)) again++; closedir(dp); qsort(names, n, sizeof *names, by); unsigned h = 5; for (int q = 0; q < n; q++) { for (char *x = names[q]; *x; x++) h = h * 31 + *x; if (*names[q] != '.') { snprintf(b, sizeof b, "%s/%s", d, names[q]); unlink(b); } free(names[q]); } printf("%d %d %u %d\n", n, again, h, rmdir(d));
    printf("%d %d\n", opendir("/no/such") == 0, errno); struct sigaction sa = {0}, old; sa.sa_handler = on; sa.sa_flags = SA_RESTART; sigaction(SIGUSR1, &sa, 0); sigaction(SIGUSR1, 0, &old); printf("%d %x ", old.sa_handler == on, old.sa_flags); raise(SIGUSR1); sigset_t s2, was; sigemptyset(&s2); sigaddset(&s2, SIGUSR1); sigprocmask(SIG_BLOCK, &s2, &was); raise(SIGUSR1); int before = hits; sigpending(&m); printf("%d %d ", sigismember(&m, SIGUSR1), hits == before); sigprocmask(SIG_SETMASK, &was, 0); printf("%d\n", hits); signal(SIGUSR2, leap); int z = sigsetjmp(j, 1); if (!z) { raise(SIGUSR2); printf("no\n"); } sigprocmask(0, 0, &m); printf("jumped %d %d\n", z, sigismember(&m, SIGUSR2)); jmp_buf jb; volatile int turns = 0; int w = setjmp(jb); if (turns++ < 4) longjmp(jb, turns - 1); printf("%d %d\n", w, turns);
    printf("%s %d %d\n", getcwd(b, sizeof b) ? "cwd" : "none", getcwd(b, 2) == 0, errno); char *own = getcwd(0, 0); printf("%d\n", !strcmp(own, getcwd(b, sizeof b))); free(own); printf("%ld %ld %d\n", sysconf(_SC_PAGESIZE), sysconf(_SC_NPROCESSORS_ONLN), isatty(0)); struct stat x; printf("%d %d %o\n", stat("/", &x), fstatat(AT_FDCWD, "/no", &x, 0), x.st_mode & 0170000);
  }
}
