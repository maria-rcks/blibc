/* Threads: every kind of lock under load with a count that must come out right, cancellation in
   every kind of wait, keys, forks, and the allocator with blocks that change hands. */
#define _GNU_SOURCE
#include <errno.h>
#include <pthread.h>
#include <semaphore.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <threads.h>
#include <time.h>
#include <unistd.h>
#define T 12
static long n, total; static pthread_mutex_t m = PTHREAD_MUTEX_INITIALIZER, rec = PTHREAD_RECURSIVE_MUTEX_INITIALIZER_NP, mm; static pthread_cond_t c = PTHREAD_COND_INITIALIZER, c2 = PTHREAD_COND_INITIALIZER; static sem_t sem; static pthread_rwlock_t rw = PTHREAD_RWLOCK_INITIALIZER; static pthread_barrier_t bar; static pthread_spinlock_t spin; static __thread int mine = 5; static pthread_key_t key; static pthread_once_t once = PTHREAD_ONCE_INIT; static int onces, dtors, cleaned; static volatile int stop;
static struct timespec in(long ms) { struct timespec t; clock_gettime(CLOCK_REALTIME, &t); t.tv_nsec += ms * 1000000; t.tv_sec += t.tv_nsec / 1000000000; t.tv_nsec %= 1000000000; return t; }
static void all(void *(*f)(void *)) { pthread_t t[T]; void *r; long sum = 0; for (long i = 0; i < T; i++) if (pthread_create(&t[i], 0, f, (void *)i)) { puts("no thread"); exit(1); } for (int i = 0; i < T; i++) pthread_join(t[i], &r), sum += (long)r; printf("%ld %ld\n", total, sum); total = 0; }
static void *f_mutex(void *a) { for (long i = 0; i < n; i++) { pthread_mutex_lock(&mm); total++; pthread_mutex_unlock(&mm); } return a; }
static void *f_try(void *a) { for (long i = 0; i < n; i++) { while (pthread_mutex_trylock(&m)) sched_yield(); total++; pthread_mutex_unlock(&m); } return a; }
static void *f_rec(void *a) { for (long i = 0; i < n; i++) { pthread_mutex_lock(&rec); pthread_mutex_lock(&rec); total++; pthread_mutex_unlock(&rec); pthread_mutex_unlock(&rec); } return a; }
static void *f_timed(void *a) { for (long i = 0; i < n; i++) { struct timespec t = in(rand() % 3); if (pthread_mutex_timedlock(&m, &t)) { i--; continue; } total++; pthread_mutex_unlock(&m); } return a; }
static void *f_spin(void *a) { for (long i = 0; i < n / 8; i++) { pthread_spin_lock(&spin); total++; pthread_spin_unlock(&spin); } return a; }
static long rx, ry; static void *f_rw(void *a) { long bad = 0; for (long i = 0; i < n; i++) { if ((i + (long)a) % 8) { pthread_rwlock_rdlock(&rw); bad += rx != ry; } else { pthread_rwlock_wrlock(&rw); rx++; ry++; } pthread_rwlock_unlock(&rw); } __atomic_add_fetch(&total, bad, 5); return a; }
/* a ring of eight, filled and emptied by both kinds */
static int q[8], qn; static long got; static void *f_cond(void *a) { long s = 0; for (long i = 0; i < n; i++) if ((long)a & 1) { pthread_mutex_lock(&m); while (qn == 8) pthread_cond_wait(&c, &m); q[qn++] = i; pthread_cond_signal(&c2); pthread_mutex_unlock(&m); } else { pthread_mutex_lock(&m); while (!qn) pthread_cond_wait(&c2, &m); s += q[--qn]; pthread_mutex_unlock(&m); pthread_cond_signal(&c); } __atomic_add_fetch(&total, s, 5); return a; }
static void *f_sem(void *a) { for (long i = 0; i < n; i++) { while (sem_wait(&sem)) ; __atomic_add_fetch(&total, 1, 5); sem_post(&sem); } return a; }
static void *f_bar(void *a) { long s = 0; for (long i = 0; i < n / 20; i++) s += pthread_barrier_wait(&bar) == PTHREAD_BARRIER_SERIAL_THREAD; __atomic_add_fetch(&total, s, 5); return a; }
static void one(void) { onces++; usleep(1000); } static void *f_once(void *a) { pthread_once(&once, one); __atomic_add_fetch(&total, onces, 5); return a; }
static void bye(void *p) { __atomic_add_fetch(&dtors, 1, 5); free(p); } static void *f_key(void *a) { mine += (long)a; for (int i = 0; i < 50; i++) { free(pthread_getspecific(key)); pthread_setspecific(key, malloc(30)); } __atomic_add_fetch(&total, mine, 5); return a; }
/* blocks made by one thread and freed by another */
static void *volatile box[256]; static void *f_heap(void *a) { unsigned s = (long)a * 7919 + 1; long bad = 0; for (long i = 0; i < n * 4; i++) { s = s * 1103515245 + 12345; size_t z = (s >> 8) % ((s >> 20) % 16 ? 400 : 30000) + 8; unsigned *p = malloc(z); *p = z; ((char *)p)[z - 1] = (char)z; p = __atomic_exchange_n(&box[(s >> 3) % 256], p, 5); if (p) { bad += ((char *)p)[*p - 1] != (char)*p; if (s % 7 == 0) p = realloc(p, *p + 50), bad += ((char *)p)[*p - 1] != (char)*p; free(p); } } __atomic_add_fetch(&total, bad, 5); return a; }
static void clean(void *p) { cleaned += (int)(long)p; } static void *wait_in(void *a) { long k = (long)a; int p[2]; char b; pipe(p); pthread_cleanup_push(clean, (void *)1); pthread_cleanup_push(clean, (void *)10); switch (k) {
  case 0: read(p[0], &b, 1); break; case 1: pause(); break; case 2: sleep(100); break; case 3: pthread_mutex_lock(&m); pthread_cleanup_push((void (*)(void *))pthread_mutex_unlock, &m); while (1) pthread_cond_wait(&c, &m); pthread_cleanup_pop(1); break; case 4: { sem_t s; sem_init(&s, 0, 0); sem_wait(&s); break; } case 5: while (1) pthread_testcancel(); break; case 6: pthread_setcanceltype(PTHREAD_CANCEL_ASYNCHRONOUS, 0); while (1) ; break; case 7: pthread_join(pthread_self() + 0 == 0 ? 0 : *(pthread_t *)&total, 0); break; case 8: { int o; pthread_setcancelstate(PTHREAD_CANCEL_DISABLE, &o); usleep(300000); pthread_setcancelstate(PTHREAD_CANCEL_ENABLE, 0); usleep(1); break; } case 9: waitpid(-1, 0, 0); while (1) sleep(1); }
  pthread_cleanup_pop(0); pthread_cleanup_pop(0); return 0; }
static void on(int s) { __atomic_add_fetch(&total, s, 5); } static void *idle(void *a) { while (!stop) usleep(500); return a; }
/* what libstdc++ asks before it leaves out its locks */
extern char __libc_single_threaded; static void *look(void *a) { return (void *)(long)__libc_single_threaded; }
int main(int argc, char **v) {
  { pthread_t t; void *r; int before = __libc_single_threaded; pthread_create(&t, 0, look, 0); pthread_join(t, &r); printf("alone %d, with a second thread %ld\n", before, (long)r); }
  n = atol(v[2]) * 1000; pthread_mutexattr_t ma; pthread_mutexattr_init(&ma); pthread_barrier_init(&bar, 0, T); sem_init(&sem, 0, 3); pthread_spin_init(&spin, 0); pthread_key_create(&key, bye);
  for (int k = 0; k < 6; k++) { pthread_mutexattr_init(&ma); pthread_mutexattr_settype(&ma, k & 3); if (k > 3) pthread_mutexattr_setrobust(&ma, 1); if (k == 5) pthread_mutexattr_setprotocol(&ma, PTHREAD_PRIO_INHERIT); pthread_mutex_init(&mm, &ma); printf("kind %d ", k); all(f_mutex); printf("%d\n", pthread_mutex_destroy(&mm)); }
  all(f_try); all(f_rec); all(f_timed); all(f_spin); printf("rw "); all(f_rw); printf("%d cond ", rx == ry); all(f_cond); printf("sem "); all(f_sem); printf("bar "); all(f_bar); printf("once "); all(f_once); printf("%d key ", onces); all(f_key); printf("%d heap ", dtors); all(f_heap); for (int i = 0; i < 256; i++) free(box[i]);
  char *mp; size_t ms; FILE *mf = open_memstream(&mp, &ms); char nm[300]; snprintf(nm, 300, "%s/p", v[3]); FILE *pf = fopen(nm, "w+"); pthread_t pt[T]; extern void *f_print2(void *); for (long i = 0; i < T; i++) pthread_create(&pt[i], 0, f_print2, pf); for (int i = 0; i < T; i++) pthread_join(pt[i], 0); rewind(pf); long lines = 0, odd = 0; char lb[200]; while (fgets(lb, 200, pf)) lines++, odd += lb[strlen(lb) - 2] != '|' || strchr(lb, '|') != lb + strlen(lb) - 2; printf("lines %ld broken %ld\n", lines, odd); fclose(mf); free(mp);
  /* cancellation in each kind of wait */
  pthread_t other; pthread_create(&other, 0, idle, 0); total = (long)other; for (long k = 0; k < 10; k++) { cleaned = 0; pthread_t t; void *r = 0; pthread_create(&t, 0, wait_in, (void *)k); usleep(k % 3 * 2000); int e = pthread_cancel(t); pthread_join(t, &r); printf("cancel %ld: %d %d %d\n", k, e, r == PTHREAD_CANCELED, cleaned); } printf("mutex free %d\n", pthread_mutex_trylock(&m)); pthread_mutex_unlock(&m); total = 0;
  signal(SIGUSR1, on); printf("kill %d ", pthread_kill(other, SIGUSR1)); for (int w = 0; w < 2000 && !total; w++) usleep(1000); printf("%ld ", total); char name[16]; pthread_setname_np(other, "worker"); pthread_getname_np(other, name, 16); puts(name);
  /* timeouts, errors */
  struct timespec t = in(5); pthread_mutex_lock(&m); int e1 = pthread_cond_timedwait(&c, &m, &t); pthread_mutex_unlock(&m); sem_t z; sem_init(&z, 0, 0); t = in(5); int e2 = sem_timedwait(&z, &t), e3 = errno; pthread_mutexattr_settype(&ma, PTHREAD_MUTEX_ERRORCHECK); pthread_mutexattr_setrobust(&ma, 0); pthread_mutexattr_setprotocol(&ma, 0); pthread_mutex_init(&mm, &ma); int e4 = pthread_mutex_unlock(&mm); pthread_mutex_lock(&mm); int e5 = pthread_mutex_lock(&mm), e6 = pthread_mutex_destroy(&mm); printf("%d %d %d %d %d %d %d\n", e1, e2, e3, e4, e5, e6, pthread_join(pthread_self(), 0));
  /* detached threads made as fast as they run: their stacks, 8 MB each, must not pile up while it goes on */
  for (int k = 0; k < 3; k++) { extern void *brief(void *); extern int begun; __atomic_store_n(&begun, 0, 5); int e = 0, i = 0; pthread_attr_t da; pthread_attr_init(&da); pthread_attr_setdetachstate(&da, k != 1); for (; i < 5000 && !e; i++) { pthread_t d; e = pthread_create(&d, &da, brief, (void *)(long)k); while (!e && i - __atomic_load_n(&begun, 5) > 50) sched_yield(); }
    long mb = 0; FILE *sf = fopen("/proc/self/statm", "r"); fscanf(sf, "%ld", &mb); fclose(sf); mb /= 256; printf("detached %d: %d %d, %s\n", k, i, e, mb < 8000 ? "few left" : "piled up"); while (!e && __atomic_load_n(&begun, 5) < i) usleep(1000); }
  /* fork while others work, a robust mutex whose owner died, a shared barrier */
  pthread_t ft[4]; stop = 0; extern void *busy(void *); for (int i = 0; i < 4; i++) pthread_create(&ft[i], 0, busy, 0); int fine = 0; for (int i = 0; i < 60; i++) { pid_t p = fork(); if (!p) { alarm(5); for (int k = 0; k < 50; k++) free(malloc(k * 40)); char b[50]; snprintf(b, 50, "%d", i); pthread_t x; if (pthread_create(&x, 0, f_key, 0) || pthread_join(x, 0)) _exit(2); _exit(7); } int st; waitpid(p, &st, 0); fine += WIFEXITED(st) && WEXITSTATUS(st) == 7; } stop = 1; for (int i = 0; i < 4; i++) pthread_join(ft[i], 0); pthread_join(other, 0); printf("forks %d\n", fine); total = 0;
  struct { pthread_mutex_t m; pthread_barrier_t b; pthread_cond_t c; int v; } *sh = mmap(0, 4096, 3, MAP_SHARED | MAP_ANONYMOUS, -1, 0); pthread_mutexattr_init(&ma); pthread_mutexattr_setpshared(&ma, 1); pthread_mutexattr_setrobust(&ma, 1); pthread_mutex_init(&sh->m, &ma); pthread_barrierattr_t ba; pthread_barrierattr_init(&ba); pthread_barrierattr_setpshared(&ba, 1); pthread_barrier_init(&sh->b, &ba, 2); pid_t p = fork(); if (!p) { pthread_mutex_lock(&sh->m); pthread_barrier_wait(&sh->b); usleep(2000); _exit(0); } pthread_barrier_wait(&sh->b); int r1 = pthread_mutex_lock(&sh->m), r2 = pthread_mutex_consistent(&sh->m), r3 = pthread_mutex_unlock(&sh->m), r4 = pthread_mutex_lock(&sh->m); waitpid(p, 0, 0); printf("robust %d %d %d %d\n", r1, r2, r3, r4); pthread_mutex_unlock(&sh->m);
  pthread_attr_t at; void *sp; size_t ss; pthread_getattr_np(pthread_self(), &at); pthread_attr_getstack(&at, &sp, &ss); printf("stack %d\n", (char *)&at > (char *)sp && (char *)&at < (char *)sp + ss); pthread_attr_init(&at); pthread_attr_setstacksize(&at, 70000); pthread_attr_setdetachstate(&at, 1); for (int i = 0; i < 300; i++) { pthread_t x; if (pthread_create(&x, &at, f_key, 0)) printf("detached %d\n", i); } fflush(stdout); pthread_create(&other, 0, idle, 0); pthread_exit(0);
}
void *f_print2(void *a) { char b[64]; for (long i = 0; i < n / 40; i++) { snprintf(b, 64, "%ld %.3f", i, i / 7.0); fprintf(a, "%s|\n", b); } return 0; }
void *busy(void *a) { while (!stop) { free(malloc(100)); free(malloc(40000)); } return a; }
int begun; void *brief(void *a) { if (a == (void *)1) pthread_detach(pthread_self()); __atomic_add_fetch(&begun, 1, 5); if (a == (void *)2) pthread_exit(0); return 0; }
