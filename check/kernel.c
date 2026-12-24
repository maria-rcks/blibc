/* check/kernel.sh runs this under strace on both libraries: threads, memory, time, files, processes, signals and names, with a mark before each part. */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <pthread.h>
#include <time.h>
#include <fcntl.h>
#include <signal.h>
#include <semaphore.h>
#include <netdb.h>
#include <dirent.h>
#include <pwd.h>
#include <locale.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <math.h>
static void m(const char *s) { write(-1, s, strlen(s)); }
static pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER; static pthread_cond_t co = PTHREAD_COND_INITIALIZER; static int go; static __thread int tl;
static void *w(void *a) { tl++; void *p[200]; for (int k = 0; k < 20; k++) { for (int i = 0; i < 200; i++) memset(p[i] = malloc(16 + i * 40), 1, 16); for (int i = 0; i < 200; i++) free(p[i]); } pthread_mutex_lock(&mu); go++; pthread_cond_broadcast(&co); while (go < 4) pthread_cond_wait(&co, &mu); pthread_mutex_unlock(&mu); return 0; }
static void *q(void *a) { return 0; } static void h(int s) {}
#include <sys/prctl.h>
#include <sys/syscall.h>
#include <linux/seccomp.h>
/* the strictest filter there is: read, write and an end. With much memory free, a read must be a read and nothing else */
static void strict(int how) { int p[2]; pipe(p); if (!fork()) { void *b[40]; for (int i = 0; i < 40; i++) memset(b[i] = malloc(400000), 1, 400000); for (int i = 0; i < 40; i++) free(b[i]); if (how) syscall(SYS_seccomp, SECCOMP_SET_MODE_STRICT, 0, 0); else prctl(PR_SET_SECCOMP, SECCOMP_MODE_STRICT); char c; ssize_t r = read(p[0], &c, 1); write(1, r == 1 ? "strict: read\n" : "strict: no\n", 13); syscall(SYS_exit, 0); } usleep(700000); write(p[1], "x", 1); int st; wait(&st); if (WIFSIGNALED(st)) { m("=strict filter ended it"); exit(9); } close(p[0]); close(p[1]); }
int main(void) {
  strict(0); strict(1); m("=thread"); pthread_t t[4]; for (int i = 0; i < 4; i++) pthread_create(t + i, 0, w, 0); for (int i = 0; i < 4; i++) pthread_join(t[i], 0);
  m("=detached"); pthread_attr_t at; pthread_attr_init(&at); pthread_attr_setdetachstate(&at, 1); pthread_attr_setstacksize(&at, 1 << 20); for (int i = 0; i < 5; i++) pthread_create(t, &at, q, 0); usleep(20000); pthread_getattr_np(pthread_self(), &at);
  m("=heap"); void *b[64]; for (int k = 0; k < 3; k++) { for (int i = 0; i < 64; i++) memset(b[i] = malloc((size_t)1 << (i % 24)), 1, (size_t)1 << (i % 24)); for (int i = 0; i < 64; i++) b[i] = realloc(b[i], 100000); for (int i = 0; i < 64; i++) free(b[i]); } free(malloc(300 << 20)); calloc(1000, 1000);
  m("=time"); struct timespec ts = {0, 1000000}; nanosleep(&ts, 0); clock_nanosleep(CLOCK_MONOTONIC, 0, &ts, 0); time_t n = time(0); char o[99]; strftime(o, 99, "%c", localtime(&n)); clock(); sleep(1);
  m("=stdio"); FILE *f = fopen("/tmp/x", "w+"); for (int i = 0; i < 5000; i++) fprintf(f, "line %d %g\n", i, i / 3.0); fflush(f); rewind(f); while (fgets(o, 99, f)); fseek(f, 100, SEEK_SET); fclose(f); f = fopen("/tmp/x", "a"); fputs("x", f); fclose(f); f = tmpfile(); fclose(f); puts("out"); fflush(stdout); mkstemp(strcpy(o, "/tmp/yXXXXXX"));
  m("=files"); DIR *d = opendir("/etc"); while (readdir(d)); closedir(d); realpath("/etc/../tmp/x", 0); getcwd(o, 99); isatty(0); access("/etc", R_OK); system("true"); f = popen("echo a", "r"); fgets(o, 99, f); pclose(f); m("=child"); if (!fork()) { pthread_t c; pthread_create(&c, 0, q, 0); pthread_join(c, 0); for (int i = 0; i < 3; i++) { pthread_create(&c, 0, q, 0); pthread_detach(c); } usleep(20000); free(malloc(1 << 22)); FILE *k = fopen("/tmp/x", "r"); fgets(o, 99, k); fclose(k); if (!fork()) { pthread_create(&c, 0, q, 0); pthread_join(c, 0); _exit(0); } wait(0); exit(0); } wait(0);
  m("=signals"); signal(SIGUSR1, h); raise(SIGUSR1); sigset_t s; sigemptyset(&s); pthread_sigmask(SIG_BLOCK, &s, 0); pthread_kill(pthread_self(), SIGUSR1); sem_t se; sem_init(&se, 0, 1); sem_wait(&se); sem_post(&se);
  m("=names"); struct addrinfo *a = 0; getaddrinfo("localhost", "80", 0, &a); getaddrinfo("nowhere.invalid", 0, 0, &a); setlocale(LC_ALL, ""); gethostname(o, 99); sysconf(_SC_NPROCESSORS_ONLN); sysconf(_SC_PAGESIZE); sysconf(_SC_OPEN_MAX); random(); arc4random(); volatile double x = 2; x = pow(x, 3) + sin(x); m("=exit"); return 0; }
