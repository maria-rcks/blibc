/* Every function row: nanoseconds a call, best of several batches. usage: func SET FILTER
   SET 1 is what we tune with. SET 2 has other sizes and texts, and is only for checking wins. */
#define _GNU_SOURCE
#include <errno.h>
#include <math.h>
#include <pthread.h>
#include <regex.h>
#include <semaphore.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e9 + t.tv_nsec; }
static volatile long sink; static int set = 1; static const char *filter = "";
#define HIDE(p) ({ __typeof__(p) q_ = (p); __asm__("" : "+r"(q_)); q_; })
/* repeats BODY for about 0.4 ms a batch, and keeps the best of nine */
#define ROW(name, ...) do { if (!strstr(name, filter)) break; long n_ = 1; double t_ = 0, best_ = 1e30; for (;;) { double b_ = now(); for (long i = 0; i < n_; i++) { __VA_ARGS__; } t_ = now() - b_; if (t_ > 100000 || n_ > 1 << 24) break; n_ *= t_ < 1000 ? 16 : 2; } n_ = n_ * 400000 / (t_ < 1 ? 1 : t_) + 1; for (int r_ = 0; r_ < 9; r_++) { double b_ = now(); for (long i = 0; i < n_; i++) { __VA_ARGS__; } t_ = (now() - b_) / n_; if (t_ < best_) best_ = t_; } printf("%s\t%.3f\n", name, best_); fflush(stdout); } while (0)
static char *A, *B; static const size_t s1[] = {1, 8, 16, 31, 64, 100, 256, 1000, 4096, 65536, 1 << 20, 16 << 20, 64 << 20}, s2[] = {3, 12, 23, 47, 80, 150, 400, 2500, 20000, 300000, 5 << 20, 30 << 20};
static void memory(void) {
  void *(*volatile cpy)(void *, const void *, size_t) = memcpy, *(*volatile mov)(void *, const void *, size_t) = memmove, *(*volatile sett)(void *, int, size_t) = memset; int (*volatile cmp)(const void *, const void *, size_t) = memcmp; size_t (*volatile len)(const char *) = strlen; char *(*volatile chr)(const char *, int) = strchr; void *(*volatile mchr)(const void *, int, size_t) = memchr; int (*volatile scmp)(const char *, const char *) = strcmp; char *(*volatile scpy)(char *, const char *) = strcpy;
  const size_t *s = set == 1 ? s1 : s2; int k = set == 1 ? 13 : 12; char nm[80];
  for (int a = 0; a < 2; a++) for (int i_ = 0; i_ < k; i_++) { size_t n = s[i_], o = a ? (set == 1 ? 13 : 5) : 0; char *d = A + 4096 + o, *f = B + 4096 + (a ? o * 3 : 0); const char *al = a ? "unaligned" : "aligned";
#define M(fn, ...) snprintf(nm, 80, "%s/%zu/%s", fn, n, al); ROW(nm, __VA_ARGS__)
    M("memcpy", cpy(d, f, n)); M("memmove", mov(d + (n < 64 ? 1 : 64), d, n)); M("memset", sett(d, 'x', n)); memset(A, 'x', 4096 + n + 200); memset(B, 'x', 4096 + n + 200); M("memcmp", sink = cmp(d, f, n)); M("memchr", sink = (long)mchr(d, 'y', n));
    char c = d[n], e = f[n]; d[n] = f[n] = 0; M("strlen", sink = len(d)); M("strchr", sink = (long)chr(d, 'y')); M("strcmp", sink = scmp(d, f)); M("strcpy", scpy(d, f)); d[n] = c; f[n] = e; }
  /* sizes as programs use them: mostly short, in no order */
  static unsigned char mix[4096]; unsigned r = set * 77; for (int i = 0; i < 4096; i++) { r = r * 1103515245 + 12345; unsigned v = r >> 16; mix[i] = v % 10 < 6 ? v / 10 % 32 : v % 10 < 9 ? v / 10 % 100 : v / 10 % 256; } ROW("memcpy/mixed", cpy(A + (i & 63), B + (i * 7 & 63), mix[i & 4095])); ROW("memset/mixed", sett(A + (i & 63), 0, mix[i & 4095]));
  static char words[1024][64]; for (int i = 0; i < 1024; i++) { int l = mix[i] & 31; memset(words[i], 'a', l); words[i][l] = 0; } ROW("strlen/mixed", sink = len(words[i & 1023])); ROW("strcmp/mixed", sink = scmp(words[i & 1023], words[i * 7 & 1023]));
  static char hay[70000]; const char *text = set == 1 ? "the quick brown fox jumps over the lazy dog while nobody looks at the needles in the hay. " : "In a hole in the ground there lived something that liked neither visitors nor the noise they make; "; for (size_t i = 0; i < sizeof hay - 100; i += strlen(text)) strcpy(hay + i, text); char *(*volatile sstr)(const char *, const char *) = strstr;
  static char sh[200]; strcpy(sh, text); sh[70] = 0; ROW("strstr/70/found", sink = (long)sstr(sh, set == 1 ? "lazy" : "ground")); ROW("strstr/64K/missing", sink = (long)sstr(hay, set == 1 ? "needless" : "visitorial")); static char bad[20000]; memset(bad, 'a', 19999); static char nb[200]; memset(nb, 'a', 199); nb[100] = 'b'; ROW("strstr/20K/hostile", sink = (long)sstr(bad, nb));
}
static int by_int(const void *x, const void *y) { int a = *(const int *)x, b = *(const int *)y; return (a > b) - (a < b); }
static int by_str(const void *x, const void *y) { return strcmp(*(char *const *)x, *(char *const *)y); }
static void numbers(void) {
  static char t[600], tx[256][40]; int k = set == 1 ? 7919 : 104729; double q = set == 1 ? 1.37 : 0.083;
  ROW("snprintf/%d", sink = snprintf(t, 100, "%d", (int)(i * k))); ROW("snprintf/%5u|%-8x", sink = snprintf(t, 100, "%5u|%-8x", (unsigned)i, (unsigned)(i * k))); ROW("snprintf/%s:%d: %s", sink = snprintf(t, 100, "%s:%d: %s\n", "file.c", (int)i & 1023, "a message")); ROW("snprintf/%.2f", sink = snprintf(t, 100, "%.2f", (i & 0xffff) * q)); ROW("snprintf/%g", sink = snprintf(t, 100, "%g", (i & 0xffff) * q)); ROW("snprintf/%.17g", sink = snprintf(t, 100, "%.17g", (i & 0xffff) * q)); ROW("snprintf/%e/big", sink = snprintf(t, 100, "%e", (i & 0xffff) * q * 1e200)); ROW("snprintf/%f/tiny", sink = snprintf(t, 100, "%.20f", (i & 0xffff) * q * 1e-200)); ROW("snprintf/%Lf", sink = snprintf(t, 100, "%Lf", (long double)(i & 0xffff) * q));
  for (int i = 0; i < 256; i++) snprintf(tx[i], 40, "%.*g", set == 1 ? 6 : 5, i * 12.345678901234567 * q + 0.1); ROW("strtod/short", sink = (long)strtod(tx[i & 255], 0)); for (int i = 0; i < 256; i++) snprintf(tx[i], 40, "%.17g", i * 12.345678901234567 * q + 0.1); ROW("strtod/17", sink = (long)strtod(tx[i & 255], 0)); for (int i = 0; i < 256; i++) snprintf(tx[i], 40, "%.17ge%d", 1 + i * q, i * 2 - 250); ROW("strtod/exponents", sink = (long)strtod(tx[i & 255], 0)); static char hard[] = "9007199254740993.00000000000000000000000000000000000000000000000000001"; ROW("strtod/halfway", sink = (long)strtod(hard, 0));
  for (int i = 0; i < 256; i++) snprintf(tx[i], 40, "%d", i * k * 31); ROW("strtol/10", sink = strtol(tx[i & 255], 0, 10)); for (int i = 0; i < 256; i++) snprintf(tx[i], 40, "0x%x", i * k * 31); ROW("strtoul/16", sink = strtoul(tx[i & 255], 0, 16)); int a; char w[40]; float f; ROW("sscanf/%d %s %f", sink = sscanf("42 word 2.5", "%d %s %f", &a, w, &f));
  static int v[100000], u[100000]; unsigned r = 5 * set; for (int i = 0; i < 100000; i++) v[i] = r = r * 1103515245 + 12345; int m = set == 1 ? 100000 : 30000; ROW("qsort/ints", memcpy(u, v, m * 4); qsort(u, m, 4, by_int)); ROW("qsort/100", memcpy(u, v + (i & 1023), 400); qsort(u, 100, 4, by_int)); ROW("qsort/sorted", qsort(u, 100, 4, by_int)); static char ss[5000][16], *p[5000], *z[5000]; for (int i = 0; i < 5000; i++) snprintf(p[i] = ss[i], 16, "%x", v[i]); ROW("qsort/strings", memcpy(z, p, sizeof p); qsort(z, 5000, 8, by_str));
  ROW("exp", sink = (long)exp((i & 4095) * 0.01 * q)); ROW("log", sink = (long)log((i & 4095) * q + 0.5)); ROW("pow", sink = (long)pow(1.0001 + q, (i & 1023) * 0.1)); ROW("sin", sink = (long)(100 * sin((i & 4095) * 0.01 * q))); ROW("sin/large", sink = (long)(100 * sin((i & 4095) * 1e9 * q))); ROW("atan2", sink = (long)(100 * atan2(i & 1023, q * 100)));
}
static void streams(void) {
  char t[600]; char name[64]; snprintf(name, 64, "/dev/shm/bench.%d", getpid()); FILE *f = fopen(name, "w"); const char *line = set == 1 ? "a line of text that is forty bytes long\n" : "short one, or not so\n"; if (!f) return; ROW("fputs/line", fputs(line, f); if (!(i & 0xffff)) rewind(f)); rewind(f); ROW("putc_unlocked", putc_unlocked('x', f); if (!(i & 0xfffff)) rewind(f)); fclose(f);
  f = fopen(name, "w"); for (int i = 0; i < 20000; i++) fputs(line, f); fclose(f); f = fopen(name, "r"); ROW("fgets/line", if (!fgets(t, 600, f)) rewind(f)); char *l = 0; size_t z = 0; rewind(f); ROW("getline", if (getline(&l, &z, f) < 0) rewind(f)); rewind(f); ROW("getc", if (getc(f) < 0) rewind(f)); static char b[65536]; rewind(f); ROW("fread/4K", if (fread(b, 1, 4096, f) < 4096) rewind(f)); fclose(f); remove(name); f = fopen("/dev/null", "w"); ROW("fprintf/%d %s", fprintf(f, "%d %s\n", (int)i & 1023, "word")); ROW("fwrite/100", fwrite(b, 1, 100, f)); fclose(f);
}
static void patterns(void) {
  static const char *pat[2][4] = {{"[0-9]+-[0-9]+", "(foo|bar)+baz$", "^[a-z]+@[a-z]+\\.(com|org)$", "needle"}, {"[A-F][0-9]{2,4}", "(one|two|three) of", "^#.*\\bend\\b", "missing"}}; static const char *txt[2] = {"the order 12345-678 of someone@example.org was sent to foobarfoobaz", "# item A1234, one of three, comes to an end here and there"}; char nm[40];
  static char big[20001]; for (int i = 0; i + 80 < 20000; i += strlen(txt[set - 1])) strcpy(big + i, txt[set - 1]);
  for (int k = 0; k < 4; k++) { regex_t r; regmatch_t m[3]; if (regcomp(&r, pat[set - 1][k], REG_EXTENDED)) continue; snprintf(nm, 40, "regexec/short/%d", k); ROW(nm, sink = regexec(&r, txt[set - 1], 3, m, 0)); snprintf(nm, 40, "regexec/20K/%d", k); ROW(nm, sink = regexec(&r, big, 0, 0, 0)); regfree(&r); } regex_t r; ROW("regcomp", regcomp(&r, pat[set - 1][2], REG_EXTENDED); regfree(&r));
}
/* what threads fight over has cache lines of its own: otherwise the linker's order decides the race */
#define LINE _Alignas(128)
static LINE struct { pthread_mutex_t m; long n; } hot = {PTHREAD_MUTEX_INITIALIZER}; static LINE pthread_cond_t c1 = PTHREAD_COND_INITIALIZER; static LINE pthread_cond_t c2 = PTHREAD_COND_INITIALIZER; static LINE int turn; static LINE int stop;
#define mu hot.m
#define shared_ hot.n
 static sem_t sa, sb;
static void *nothing(void *a) { return a; } static void *contend(void *a) { while (!__atomic_load_n(&stop, 0)) { pthread_mutex_lock(&mu); shared_++; pthread_mutex_unlock(&mu); } return 0; }
static void *pong(void *a) { pthread_mutex_lock(&mu); while (!stop) { while (turn != 1 && !stop) pthread_cond_wait(&c1, &mu); turn = 0; pthread_cond_signal(&c2); } pthread_mutex_unlock(&mu); return 0; } static void *spong(void *a) { for (;;) { sem_wait(&sa); if (stop) return 0; sem_post(&sb); } }
static void threads(void) {
  pthread_t t[16]; ROW("pthread_create+join", pthread_create(&t[0], 0, nothing, 0); pthread_join(t[0], 0)); ROW("mutex/alone", pthread_mutex_lock(&mu); shared_++; pthread_mutex_unlock(&mu)); pthread_rwlock_t rw = PTHREAD_RWLOCK_INITIALIZER; ROW("rwlock/read", pthread_rwlock_rdlock(&rw); pthread_rwlock_unlock(&rw)); sem_init(&sa, 0, 0); sem_init(&sb, 0, 0); ROW("sem/alone", sem_post(&sa); sem_wait(&sa));
  int nt[2][2] = {{4, 16}, {3, 8}}; for (int k = 0; k < 2; k++) { char nm[40]; snprintf(nm, 40, "mutex/contended/%s", k ? "many" : "few"); if (!strstr(nm, filter)) continue; int n = nt[set - 1][k]; double best = 1e30; for (int r = 0; r < 5; r++) { stop = 0; shared_ = 0; for (int i = 0; i < n; i++) pthread_create(&t[i], 0, contend, 0); double b = now(); usleep(20000); __atomic_store_n(&stop, 1, 0); double e = now(); for (int i = 0; i < n; i++) pthread_join(t[i], 0); double v = (e - b) / shared_; if (v < best) best = v; } printf("%s\t%.3f\n", nm, best); }
  stop = 0; turn = 0; pthread_create(&t[0], 0, pong, 0); ROW("cond/pingpong", pthread_mutex_lock(&mu); turn = 1; pthread_cond_signal(&c1); while (turn) pthread_cond_wait(&c2, &mu); pthread_mutex_unlock(&mu)); pthread_mutex_lock(&mu); stop = 1; pthread_cond_signal(&c1); pthread_mutex_unlock(&mu); pthread_join(t[0], 0); stop = 0; pthread_create(&t[0], 0, spong, 0); ROW("sem/pingpong", sem_post(&sa); sem_wait(&sb)); stop = 1; sem_post(&sa); pthread_join(t[0], 0);
}
static void rest(void) { time_t tt = 1700000000; struct tm tm; char b[100]; ROW("localtime_r", tt = 1700000000 + (i & 0xffff) * 997; localtime_r(&tt, &tm)); ROW("mktime", struct tm x = tm; x.tm_sec = i & 63; sink = mktime(&x)); ROW("strftime", sink = strftime(b, 100, "%Y-%m-%d %H:%M:%S", &tm)); struct timespec ts; ROW("clock_gettime", clock_gettime(CLOCK_REALTIME, &ts)); ROW("getenv/missing", sink = (long)getenv("NOT_THERE")); }
int main(int c, char **v) { if (c > 1) set = atoi(v[1]); if (c > 2) filter = v[2]; const char *g = c > 3 ? v[3] : "all"; A = malloc((64 << 20) + 16384); B = malloc((64 << 20) + 16384); A += 4096 - (unsigned long)A % 4096; B += 4096 - (unsigned long)B % 4096; memset(A, 'x', (64 << 20) + 8192); memset(B, 'x', (64 << 20) + 8192);
  if (*g == 'a' || *g == 'm') memory(); if (*g == 'a' || *g == 'n') numbers(); if (*g == 'a' || *g == 's') streams(); if (*g == 'a' || *g == 'p') patterns(); if (*g == 'a' || *g == 't') threads(); if (*g == 'a' || *g == 'r') rest(); return 0; }
