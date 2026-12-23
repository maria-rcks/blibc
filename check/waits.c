/* Waits must take as long as asked and end when they should, also when much memory is free: then the library
   cuts them in two to give it back. */
#define _GNU_SOURCE
#include <errno.h>
#include <poll.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/epoll.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec / 1e9; }
static void big(void) { static char *p[2000]; for (int i = 0; i < 2000; i++) p[i] = memset(malloc(20000 + i), 1, 20000); for (int i = 0; i < 2000; i++) free(p[i]); }
static void h(int s) {} static int fd[2]; static pthread_mutex_t m = PTHREAD_MUTEX_INITIALIZER; static pthread_cond_t c = PTHREAD_COND_INITIALIZER; static int go;
static void *late(void *a) { usleep(800000); switch ((long)a) { case 0: write(fd[1], "x", 1); break; case 1: pthread_mutex_lock(&m); go = 1; pthread_cond_signal(&c); pthread_mutex_unlock(&m); break; } return 0; }
static void *wait_for(void *a) { big(); char b; if (a) pause(); read(fd[0], &b, 1); return 0; }
#define T(name, want, ...) do { big(); double t0 = now(); errno = 0; long r = __VA_ARGS__; int e = r < 0 ? errno : 0; double d = now() - t0; printf("%s: %ld %d %s\n", name, r, e, d > want - 0.1 && d < want + 0.4 ? "on time" : "WRONG TIME"); if (!(d > want - 0.1 && d < want + 0.4)) fprintf(stderr, "%s took %.3f, not %.3f\n", name, d, want); } while (0)
int main(void) { pipe(fd); struct pollfd p = {fd[0], POLLIN}; struct timespec ts = {1, 200000000}, rem = {0}; char b; pthread_t t; int ep = epoll_create1(0); struct epoll_event ev = {EPOLLIN}; epoll_ctl(ep, EPOLL_CTL_ADD, fd[0], &ev); struct sigaction sa = {0}; sa.sa_handler = h; sigaction(SIGALRM, &sa, 0);
  T("nanosleep", 1.2, nanosleep(&ts, &rem)); T("poll", 1.1, poll(&p, 1, 1100)); T("poll short", 0.2, poll(&p, 1, 200)); T("epoll", 0.9, epoll_wait(ep, &ev, 1, 900));
  T("poll event", 0.8, ({ pthread_create(&t, 0, late, 0); poll(&p, 1, -1); })); pthread_join(t, 0); T("read ready", 0, read(fd[0], &b, 1)); T("read later", 0.8, ({ pthread_create(&t, 0, late, 0); read(fd[0], &b, 1); })); pthread_join(t, 0);
  T("ppoll", 0.8, ({ pthread_create(&t, 0, late, 0); ppoll(&p, 1, 0, 0); })); pthread_join(t, 0); read(fd[0], &b, 1);
  T("cond", 0.8, ({ pthread_mutex_lock(&m); pthread_create(&t, 0, late, (void *)1); while (!go) pthread_cond_wait(&c, &m); 0; })); pthread_mutex_unlock(&m); pthread_join(t, 0);
  T("nanosleep signal", 0.7, ({ ualarm(700000, 0); nanosleep(&ts, &rem); })); printf("rest %s\n", rem.tv_sec == 0 && rem.tv_nsec > 400000000 && rem.tv_nsec < 600000000 ? "right" : "WRONG");
  T("poll signal", 0.3, ({ ualarm(300000, 0); poll(&p, 1, -1); })); void *v;
  for (long k = 0; k < 2; k++) { pthread_create(&t, 0, wait_for, (void *)k); usleep(k ? 200000 : 900000); double t0 = now(); pthread_cancel(t); pthread_join(t, &v); printf("cancel %d %s\n", v == PTHREAD_CANCELED, now() - t0 < 0.4 ? "at once" : "LATE"); }
  T("join", 0.8, ({ pthread_create(&t, 0, late, (void *)2); pthread_join(t, 0); }));
}
