/* Counts what a program asks of its C library. Loaded with LD_PRELOAD, it stands in front of the functions below, and
   at the end adds a line for each to the file in CALLS_OUT: function, size class, calls. The size is what the work grows
   with: bytes, or for a comparison how far the two are equal. bench/calls.sh uses it. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#define LIST(X) X(memcpy) X(memmove) X(memset) X(memcmp) X(memchr) X(memrchr) X(memmem) X(strlen) X(strnlen) X(strcmp) X(strncmp) X(strcasecmp) X(strncasecmp) X(strcpy) X(strncpy) X(stpcpy) X(strcat) X(strchr) X(strchrnul) X(strrchr) X(strstr) X(strspn) X(strcspn) X(strdup) X(strtol) X(strtoul) X(strtod) X(malloc) X(calloc) X(realloc) X(free) X(getenv) X(pthread_mutex_lock) X(pthread_mutex_unlock) X(pthread_mutex_trylock) X(pthread_cond_signal) X(pthread_cond_broadcast) X(pthread_rwlock_rdlock) X(pthread_rwlock_wrlock) X(pthread_rwlock_unlock) X(pthread_getspecific) X(pthread_once) X(clock_gettime) X(time) X(localtime_r) X(strftime) X(qsort) X(fwrite) X(fputs) X(fputc) X(putc) X(getc) X(fgets) X(fread) X(fflush) X(snprintf) X(vsnprintf) X(fprintf) X(vfprintf) X(__vsnprintf_chk) X(__snprintf_chk) X(__fprintf_chk) X(__memcpy_chk) X(read) X(write) X(floor) X(pow) X(exp) X(log) X(sin) X(cos) X(fmod)
enum {
#define X(n) I_##n,
LIST(X)
#undef X
COUNT };
static const char *name[] = {
#define X(n) #n,
LIST(X)
#undef X
};
static long hits[COUNT][32]; static const int top[] = {0, 1, 8, 16, 31, 64, 100, 256, 1000, 4096, 65536, 1 << 20}; /* the table's sizes: a call counts for the next one up */
static inline void hit(int f, size_t z) { int k = 0; while (k < 11 && z > top[k]) k++; __atomic_fetch_add(&hits[f][k], 1, __ATOMIC_RELAXED); }
/* CALLS_TRACE: a folder for the calls themselves, 16384 in a row from the 2000th on: size asked, size that counted,
   and where in their 64 bytes the two operands start. bench/replay.c does them again */
#define TRACES 10
struct call { unsigned n, at; unsigned char a, b; unsigned short pad; }; static struct call trace[TRACES][16384]; static long traced[TRACES];
enum { T_memcpy, T_memmove, T_memset, T_memcmp, T_memchr, T_strlen, T_strcmp, T_strncmp, T_strcpy, T_strchr }; static const char *tname[] = {"memcpy", "memmove", "memset", "memcmp", "memchr", "strlen", "strcmp", "strncmp", "strcpy", "strchr"};
static inline void note(int t, size_t n, size_t at, const void *a, const void *b) { long i = __atomic_fetch_add(&traced[t], 1, __ATOMIC_RELAXED) - 2000; if (i >= 0 && i < 16384) trace[t][i] = (struct call){n, at, (long)a & 63, (long)b & 63}; }
static void *real[COUNT]; static void *find(int f) { if (!real[f]) real[f] = dlsym(RTLD_NEXT, name[f]); return real[f]; }
#define REAL(n) ((__typeof__(&n))find(I_##n))
/* CALLS_ONLY: a word that the command must have; what other programs it starts do is left out */
static int mine(void) { const char *w = getenv("CALLS_ONLY"); if (!w) return 1; char b[4096]; int fd = open("/proc/self/cmdline", O_RDONLY), n = read(fd, b, sizeof b); close(fd); return n > 0 && memmem(b, n, w, strlen(w)); }
__attribute__((destructor)) static void out(void) { const char *p = getenv("CALLS_OUT"); if (!p || !mine()) return; int fd = open(p, O_WRONLY | O_CREAT | O_APPEND, 0666); if (fd < 0) return; static char b[COUNT * 200]; int n = 0; for (int f = 0; f < COUNT; f++) for (int k = 0; k < 12; k++) if (hits[f][k]) n += sprintf(b + n, "%s\t%d\t%ld\n", name[f], top[k], hits[f][k]); if (n) write(fd, b, n); close(fd);
  const char *q = getenv("CALLS_TRACE"); if (q) for (int t = 0; t < TRACES; t++) if (traced[t] >= 2000 + 16384) { char f[300]; snprintf(f, 300, "%s.%s", q, tname[t]); if ((fd = open(f, O_WRONLY | O_CREAT | O_EXCL, 0666)) >= 0) { write(fd, trace[t], sizeof trace[t]); close(fd); } } }
extern __typeof__(memcpy) __libc_memcpy; extern void *__libc_malloc(size_t), *__libc_calloc(size_t, size_t), *__libc_realloc(void *, size_t); extern void __libc_free(void *);
/* these are needed before dlsym can answer, so they do the work themselves, bytes at a time: only the counts matter */
void *memcpy(void *d, const void *s, size_t n) { hit(I_memcpy, n); note(T_memcpy, n, n, d, s); void *r = d; __asm__ volatile("rep movsb" : "+D"(d), "+S"(s), "+c"(n)::"memory"); return r; }
void *memset(void *d, int c, size_t n) { hit(I_memset, n); note(T_memset, n, n, d, 0); void *r = d; __asm__ volatile("rep stosb" : "+D"(d), "+c"(n) : "a"(c) : "memory"); return r; }
void *memmove(void *d, const void *s, size_t n) { hit(I_memmove, n); note(T_memmove, n, n, d, s); char *a = d; const char *b = s; if (a <= b || a >= b + n) __asm__ volatile("rep movsb" : "+D"(a), "+S"(b), "+c"(n)::"memory"); else while (n) { n--; ((volatile char *)a)[n] = b[n]; } return d; }
int memcmp(const void *a, const void *b, size_t n) { const volatile unsigned char *x = a, *y = b; for (size_t i = 0; i < n; i++) if (x[i] != y[i]) { hit(I_memcmp, i + 1); note(T_memcmp, n, i, a, b); return x[i] - y[i]; } hit(I_memcmp, n); note(T_memcmp, n, n, a, b); return 0; }
size_t strlen(const char *s) { const volatile char *p = s; while (*p) p++; hit(I_strlen, p - s); note(T_strlen, p - s, p - s, s, 0); return p - s; }
int strcmp(const char *a, const char *b) { const volatile unsigned char *x = (void *)a, *y = (void *)b; size_t i = 0; while (x[i] && x[i] == y[i]) i++; hit(I_strcmp, i + 1); note(T_strcmp, x[i] == y[i], i, a, b); return x[i] - y[i]; }
int strncmp(const char *a, const char *b, size_t n) { const volatile unsigned char *x = (void *)a, *y = (void *)b; size_t i = 0; while (i < n && x[i] && x[i] == y[i]) i++; hit(I_strncmp, i + 1); note(T_strncmp, n > 4096 ? 4096 : n, i, a, b); return i == n ? 0 : x[i] - y[i]; }
void *malloc(size_t n) { hit(I_malloc, n); return __libc_malloc(n); } void *calloc(size_t a, size_t b) { hit(I_calloc, a * b); return __libc_calloc(a, b); }
void *realloc(void *p, size_t n) { hit(I_realloc, n); return __libc_realloc(p, n); } void free(void *p) { hit(I_free, 0); __libc_free(p); }
void *memchr(const void *s, int c, size_t n) { void *r = REAL(memchr)(s, c, n); hit(I_memchr, r ? (char *)r - (char *)s : n); note(T_memchr, n > 1 << 20 ? 1 << 20 : n, r ? (char *)r - (char *)s : n, s, r); return r; }
void *memrchr(const void *s, int c, size_t n) { hit(I_memrchr, n); return REAL(memrchr)(s, c, n); }
void *memmem(const void *h, size_t n, const void *x, size_t m) { hit(I_memmem, n); return REAL(memmem)(h, n, x, m); }
#define S1(r, n, sz, args, ...) r n args { hit(I_##n, sz); return REAL(n)(__VA_ARGS__); }
S1(size_t, strnlen, m, (const char *s, size_t m), s, m) S1(int, strcasecmp, 0, (const char *a, const char *b), a, b) S1(int, strncasecmp, n, (const char *a, const char *b, size_t n), a, b, n)
char *strcpy(char *d, const char *s) { size_t i = 0; do ((volatile char *)d)[i] = s[i]; while (s[i++]); hit(I_strcpy, i); note(T_strcpy, i - 1, i - 1, d, s); return d; } char *stpcpy(char *d, const char *s) { size_t i = 0; do ((volatile char *)d)[i] = s[i]; while (s[i++]); hit(I_stpcpy, i); return d + i - 1; }
S1(char *, strncpy, n, (char *d, const char *s, size_t n), d, s, n) S1(char *, strcat, 0, (char *d, const char *s), d, s)
char *strchr(const char *s, int c) { const volatile char *p = s; while (*p && *p != (char)c) p++; hit(I_strchr, p - s); note(T_strchr, *p == (char)c, p - s, s, 0); return *p == (char)c ? (char *)p : 0; }
char *strchrnul(const char *s, int c) { const volatile char *p = s; while (*p && *p != (char)c) p++; hit(I_strchrnul, p - s); return (char *)p; }
char *strrchr(const char *s, int c) { const volatile char *p = s, *r = 0; do if (*p == (char)c) r = p; while (*p++); hit(I_strrchr, p - s - 1); return (char *)r; }
S1(char *, strstr, 0, (const char *h, const char *x), h, x) S1(size_t, strspn, 0, (const char *a, const char *b), a, b) S1(size_t, strcspn, 0, (const char *a, const char *b), a, b) S1(char *, strdup, 0, (const char *s), s)
S1(long, strtol, 0, (const char *s, char **e, int b), s, e, b) S1(unsigned long, strtoul, 0, (const char *s, char **e, int b), s, e, b) S1(double, strtod, 0, (const char *s, char **e), s, e) S1(char *, getenv, 0, (const char *n), n)
S1(int, pthread_mutex_lock, 0, (pthread_mutex_t * m), m) S1(int, pthread_mutex_unlock, 0, (pthread_mutex_t * m), m) S1(int, pthread_mutex_trylock, 0, (pthread_mutex_t * m), m) S1(int, pthread_rwlock_rdlock, 0, (pthread_rwlock_t * m), m) S1(int, pthread_rwlock_wrlock, 0, (pthread_rwlock_t * m), m) S1(int, pthread_rwlock_unlock, 0, (pthread_rwlock_t * m), m)
S1(int, pthread_cond_signal, 0, (pthread_cond_t * m), m) S1(int, pthread_cond_broadcast, 0, (pthread_cond_t * m), m) S1(void *, pthread_getspecific, 0, (pthread_key_t k), k) S1(int, pthread_once, 0, (pthread_once_t * o, void (*f)(void)), o, f)
S1(int, clock_gettime, 0, (clockid_t c, struct timespec *t), c, t) S1(time_t, time, 0, (time_t * t), t) S1(struct tm *, localtime_r, 0, (const time_t *t, struct tm *m), t, m) S1(size_t, strftime, 0, (char *p, size_t n, const char *f, const struct tm *t), p, n, f, t)
S1(void, qsort, n * z, (void *p, size_t n, size_t z, int (*f)(const void *, const void *)), p, n, z, f)
S1(size_t, fwrite, z * n, (const void *p, size_t z, size_t n, FILE *f), p, z, n, f) S1(int, fputs, 0, (const char *s, FILE *f), s, f) S1(int, fputc, 0, (int c, FILE *f), c, f) S1(int, putc, 0, (int c, FILE *f), c, f) S1(int, getc, 0, (FILE * f), f) S1(char *, fgets, n, (char *s, int n, FILE *f), s, n, f) S1(size_t, fread, z * n, (void *p, size_t z, size_t n, FILE *f), p, z, n, f) S1(int, fflush, 0, (FILE * f), f)
S1(int, vsnprintf, n, (char *p, size_t n, const char *f, va_list a), p, n, f, a) S1(int, vfprintf, 0, (FILE * o, const char *f, va_list a), o, f, a)
int snprintf(char *p, size_t n, const char *f, ...) { va_list a; va_start(a, f); hit(I_snprintf, 0); int r = REAL(vsnprintf)(p, n, f, a); va_end(a); return r; } int fprintf(FILE *o, const char *f, ...) { va_list a; va_start(a, f); hit(I_fprintf, 0); int r = REAL(vfprintf)(o, f, a); va_end(a); return r; }
int __snprintf_chk(char *p, size_t n, int k, size_t z, const char *f, ...) { va_list a; va_start(a, f); hit(I___snprintf_chk, 0); int r = REAL(vsnprintf)(p, n, f, a); va_end(a); return r; } int __vsnprintf_chk(char *p, size_t n, int k, size_t z, const char *f, va_list a) { hit(I___vsnprintf_chk, 0); return REAL(vsnprintf)(p, n, f, a); } int __fprintf_chk(FILE *o, int k, const char *f, ...) { va_list a; va_start(a, f); hit(I___fprintf_chk, 0); int r = REAL(vfprintf)(o, f, a); va_end(a); return r; }
void *__memcpy_chk(void *d, const void *s, size_t n, size_t z) { hit(I___memcpy_chk, n); return REAL(memmove)(d, s, n); }
S1(ssize_t, read, n, (int f, void *p, size_t n), f, p, n) S1(ssize_t, write, n, (int f, const void *p, size_t n), f, p, n) S1(double, floor, 0, (double x), x) S1(double, pow, 0, (double x, double y), x, y) S1(double, exp, 0, (double x), x) S1(double, log, 0, (double x), x) S1(double, sin, 0, (double x), x) S1(double, cos, 0, (double x), x) S1(double, fmod, 0, (double x, double y), x, y)
