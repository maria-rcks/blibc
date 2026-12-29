/* Compares each string function with the system's own on the same input: my_* is blibc, renamed by
   check/strings.sh. Blocks end at a page nobody may touch, so a read too far crashes. */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/mman.h>
#include <unistd.h>
#define F(r, n, ...) extern r my_##n(__VA_ARGS__);
F(int,strncasecmp,const char*,const char*,size_t) F(size_t,strlen,const char*) F(size_t,strnlen,const char*,size_t) F(void*,memchr,const void*,int,size_t) F(void*,memrchr,const void*,int,size_t)
F(char*,strchr,const char*,int) F(char*,strrchr,const char*,int) F(char*,strchrnul,const char*,int) F(void*,memcpy,void*,const void*,size_t)
F(void*,memmove,void*,const void*,size_t) F(void*,memset,void*,int,size_t) F(int,memcmp,const void*,const void*,size_t) F(int,strcmp,const char*,const char*)
F(int,strncmp,const char*,const char*,size_t) F(int,strcasecmp,const char*,const char*) F(size_t,strspn,const char*,const char*) F(size_t,strcspn,const char*,const char*)
F(char*,strpbrk,const char*,const char*) F(char*,strstr,const char*,const char*) F(void*,memmem,const void*,size_t,const void*,size_t) F(char*,strncpy,char*,const char*,size_t)
F(char*,stpcpy,char*,const char*) F(char*,strncat,char*,const char*,size_t) F(void*,memccpy,void*,const void*,int,size_t) F(char*,strcasestr,const char*,const char*)
F(size_t,strlcpy,char*,const char*,size_t) F(char*,strtok_r,char*,const char*,char**) F(char*,strsep,char**,const char*) F(char*,stpncpy,char*,const char*,size_t)
extern unsigned long my___blibc_test_cpu(unsigned long);
/* the forms that programs get by name, for each kind of processor: src/bound.blood */
#define FORMS(k) F(size_t,blc_strlen_##k,const char*) F(void*,blc_memchr_##k,const void*,int,size_t) F(char*,blc_strchr_##k,const char*,int) F(char*,blc_strchrnul_##k,const char*,int) \
  F(void*,blc_memcpy_##k,void*,const void*,size_t) F(void*,blc_memset_##k,void*,int,size_t) F(int,blc_memcmp_##k,const void*,const void*,size_t) F(int,blc_strcmp_##k,const char*,const char*) \
  F(int,blc_strncmp_##k,const char*,const char*,size_t) F(char*,blc_strcpy_##k,char*,const char*) F(char*,blc_stpcpy_##k,char*,const char*)
FORMS(v1) FORMS(v3) FORMS(v4)
#define TAKE(k) {my_blc_strlen_##k, my_blc_memchr_##k, my_blc_strchr_##k, my_blc_strchrnul_##k, my_blc_memcpy_##k, my_blc_memset_##k, my_blc_memcmp_##k, my_blc_strcmp_##k, my_blc_strncmp_##k, my_blc_strcpy_##k, my_blc_stpcpy_##k}
static const struct { size_t (*len)(const char *); void *(*mchr)(const void *, int, size_t); char *(*chr)(const char *, int), *(*nul)(const char *, int); void *(*cpy)(void *, const void *, size_t), *(*set)(void *, int, size_t);
  int (*mcmp)(const void *, const void *, size_t), (*cmp)(const char *, const char *), (*ncmp)(const char *, const char *, size_t); char *(*scpy)(char *, const char *), *(*stp)(char *, const char *); } form[] = {TAKE(v1), TAKE(v3), TAKE(v4)};
static unsigned long long s = 88172645463325252ull;
static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return n ? (s >> 11) % n : 0; }
static int sg(int x) { return (x > 0) - (x < 0); }
#define N 16384
static char *page(void) { char *p = mmap(0, N + 8192, 3, 34, -1, 0); mprotect(p, 4096, 0); mprotect(p + 4096 + N, 4096, 0); return p + 4096; }
#define CK(name, a, b) do { if ((a) != (b)) { printf("%s differs: round %ld mode %d\n", name, i, mode); return 1; } } while (0)
/* whether this processor can take a form, asked where the mode is one that takes it too */
static int taken(int form, int mode) { return form == 0 ? mode == 0 : form == 1 ? mode == 1 : mode == 3; }
/* Reads at the edges. A length of 0 comes with addresses that lead nowhere, as every empty slice of Rust does. And blocks of each length
   from 1 to 600 lie right before a page that nobody may touch, or right behind one, so a step too wide crashes. */
static int edges(int mode, char *A, char *B) {
  char *none[] = {(char *)1, 0, (char *)-1, (char *)(1ul << 63), A + N, A + N - 1, A - 1, A - 32, A}; long i = 0;
  for (int j = 0; j < 9; j++) for (int k = 0; k < 9; k++) { char *a = none[j], *b = none[k]; i = j * 10 + k;
    CK("memcmp of nothing", my_memcmp(a, b, 0), 0); CK("memchr of nothing", my_memchr(a, 'a', 0), 0); CK("memrchr of nothing", my_memrchr(a, 'a', 0), 0); CK("strnlen of nothing", my_strnlen(a, 0), 0);
    CK("strncmp of nothing", my_strncmp(a, b, 0), 0); CK("strncasecmp of nothing", my_strncasecmp(a, b, 0), 0); CK("memcpy of nothing", my_memcpy(a, b, 0), (void *)a); CK("memmove of nothing", my_memmove(a, b, 0), (void *)a);
    CK("memset of nothing", my_memset(a, 1, 0), (void *)a); CK("strncpy of nothing", my_strncpy(a, b, 0), a); CK("stpncpy of nothing", my_stpncpy(a, b, 0), a); CK("memccpy of nothing", my_memccpy(a, b, 1, 0), 0); CK("memmem in nothing", my_memmem(a, 0, "ab", 2), 0); for (int q = 0; q < 3; q++) if (taken(q, mode)) { CK("memcmp form", form[q].mcmp(a, b, 0), 0); CK("memchr form", form[q].mchr(a, 1, 0), 0); CK("strncmp form", form[q].ncmp(a, b, 0), 0); CK("memcpy form", form[q].cpy(a, b, 0), (void *)a); CK("memset form", form[q].set(a, 1, 0), (void *)a); } }
  /* Place the match and terminator in every order across the first two AVX2 vectors. */
  if (taken(1, mode)) for (i = 0; i < 64; i++) for (int j = 0; j < 64; j++) {
    char *p = A + N - 64;
    memset(p, 'x', 64);
    p[j] = (char)0xff;
    p[i] = 0;
    CK("strchr before zero", form[1].chr(p, -1), j < i ? p + j : NULL);
    CK("strchr low byte", form[1].chr(p, 0x1ff), j < i ? p + j : NULL);
    CK("strchr zero", form[1].chr(p, 256), p + i);
  }
  /* Check both ends of the overlapping AVX2 stores, including the 64-byte handoff. */
  if (taken(1, mode)) for (i = 63; i <= 257; i++) for (int offset = 0; offset < 64; offset++) {
    char *p = A + N - i - offset;
    int c = (i + offset) | 0x700;
    memset(p - 1, 0x5a, i + offset + 1);
    memset(B, 0x5a, i + offset + 1);
    memset(B + 1, c, i);
    CK("memset return", form[1].set(p, c, i), p);
    CK("memset range", memcmp(p - 1, B, i + offset + 1), 0);
    p = A + offset;
    memset(A, 0x5a, offset + i + 1);
    memset(B, 0x5a, offset + i + 1);
    memset(B + offset, -c, i);
    CK("memset start return", form[1].set(p, -c, i), p);
    CK("memset start range", memcmp(A, B, offset + i + 1), 0);
  }
  /* Exercise the AVX2 loop and the switch to rep stosb with and without ERMS. */
  if (mode == 1 || mode == 2) {
    static char got[32769 + 65], want[sizeof got];
    const int lengths[] = {2047, 2048, 2049, 32767, 32768, 32769};
    for (i = 0; i < (long)(sizeof lengths / sizeof lengths[0]); i++) for (int offset = 1; offset <= 64; offset++) {
      int n = lengths[i], c = -offset;
      memset(got, 0x5a, sizeof got);
      memset(want, 0x5a, sizeof want);
      memset(want + offset, c, n);
      CK("wide memset return", form[1].set(got + offset, c, n), got + offset);
      CK("wide memset range", memcmp(got, want, sizeof got), 0);
    }
  }
  /* A match in the loaded vector can still be outside the requested length. */
  for (i = 1; i <= 33; i++) for (int j = 0; j < 3; j++) {
    char *p = j == 0 ? A : j == 1 ? A + 13 : A + N - 34;
    memset(p, 0x80, 34);
    for (int q = 0; q < 3; q++) if (taken(q, mode)) {
      CK("memchr empty mask", form[q].mchr(p, -1, i), 0);
      p[i] = (char)0xff;
      CK("memchr past end", form[q].mchr(p, 0x1ff, i), 0);
      CK("memchr last byte", form[q].mchr(p, -1, i + 1), (void *)(p + i));
      p[0] = (char)0xff;
      CK("memchr first byte", form[q].mchr(p, -1, i), (void *)p);
    }
  }
  for (i = 1; i <= 600; i++) for (int j = 0; j < 4; j++) { size_t n = i; char *a = j & 1 ? A : A + N - n, *b = j & 2 ? B : B + N - n, x[8] = "xy";
    memset(a, 'a', n); memset(b, 'a', n);
    CK("memcmp", my_memcmp(a, b, n), 0); CK("memchr", my_memchr(a, 'z', n), 0); CK("memrchr", my_memrchr(a, 'z', n), 0); CK("strnlen", my_strnlen(a, n), n); CK("strncmp", my_strncmp(a, b, n), 0); CK("strncasecmp", my_strncasecmp(a, b, n), 0);
    CK("memmem", my_memmem(a, n, x, 2), 0); CK("memccpy", my_memccpy(b, a, 'z', n), 0); CK("memcpy", my_memcpy(b, a, n), (void *)b); CK("memmove", my_memmove(a, b, n), (void *)a); CK("strncpy", my_strncpy(b, a, n), b); CK("stpncpy", my_stpncpy(b, a, n), b + n); for (int q = 0; q < 3; q++) if (taken(q, mode)) { CK("memcmp form", form[q].mcmp(a, b, n), 0); CK("memchr form", form[q].mchr(a, 'z', n), 0); CK("strncmp form", form[q].ncmp(a, b, n), 0); CK("memcpy form", form[q].cpy(b, a, n), (void *)b); }
    b[n - 1] = 'b'; CK("memcmp", sg(my_memcmp(a, b, n)), -1); CK("memchr", my_memchr(b, 'b', n), (void *)(b + n - 1)); CK("memrchr", my_memrchr(b, 'b', n), (void *)(b + n - 1)); CK("strncmp", sg(my_strncmp(b, a, n)), 1); for (int q = 0; q < 3; q++) if (taken(q, mode)) { CK("memcmp form", sg(form[q].mcmp(a, b, n)), -1); CK("memchr form", form[q].mchr(b, 'b', n), (void *)(b + n - 1)); CK("strncmp form", sg(form[q].ncmp(b, a, n)), 1); }
    a[n - 1] = 0; my_memcpy(b, a, n); size_t l = n - 1;
    CK("strlen", my_strlen(a), l); CK("strnlen", my_strnlen(a, -1), l); CK("strchr", my_strchr(a, 'z'), 0); CK("strchr", my_strchr(a, 0), a + l); CK("strrchr", my_strrchr(a, 'z'), 0); CK("strchrnul", my_strchrnul(a, 'z'), a + l); CK("memchr", my_memchr(a, 0, -1), (void *)(a + l));
    CK("strcmp", my_strcmp(a, b), 0); CK("strncmp", my_strncmp(a, b, -1), 0); CK("strcasecmp", my_strcasecmp(a, b), 0); CK("strspn", my_strspn(a, "a"), l); CK("strcspn", my_strcspn(a, "xyz"), l); CK("strpbrk", my_strpbrk(a, "xyz"), 0); CK("strstr", my_strstr(a, x), 0); CK("strcasestr", my_strcasestr(a, x), 0);
    CK("stpcpy", my_stpcpy(b, a), b + l); CK("strlcpy", my_strlcpy(b, a, n), l); for (int q = 0; q < 3; q++) if (taken(q, mode)) { CK("strlen form", form[q].len(a), l); CK("strchr form", form[q].chr(a, 'z'), 0); CK("strchrnul form", form[q].nul(a, 'z'), a + l); CK("memchr form", form[q].mchr(a, 0, -1), (void *)(a + l)); CK("strcmp form", form[q].cmp(a, b), 0); CK("strncmp form", form[q].ncmp(a, b, -1), 0); CK("strcpy form", form[q].scpy(b, a), b); CK("stpcpy form", form[q].stp(b, a), b + l); CK("memset form", form[q].set(b, 'q', n), (void *)b); memcpy(b, a, n); }
    my_memset(a, 'q', n); CK("memset", a[0] == 'q' && a[n - 1] == 'q', 1); }
  /* Put the first zero in each vector, with earlier zeros before the string
     and later zeros in the same block. The last block ends at the guard. */
  if (taken(1, mode)) for (i = 0; i < 128; i++) {
    char *a = A + N - 512 + i;
    memset(a - 128, 0, 128);
    memset(a, 0xff, 384 - i);
    memset(A + N - 128, 0, 128);
    for (int k = 0; k < 128; k++) {
      CK("strlen first zero in block", form[1].len(a), (size_t)(384 - i + k));
      a[384 - i + k] = (char)0xff;
    }
  }
  /* two blocks, one of which ends at the edge while the other lies anywhere */
  for (i = 1; i <= 330; i++) for (int o = 0; o < 64; o++) for (int j = 0; j < 2; j++) { size_t n = i; char *a = A + N - n, *b = B + 4096 - n / 2 - o, *t = a; memset(a, 'a', n); memset(b, 'a', n); b[n] = 'c'; if (j) a = b, b = t;
    CK("memcmp", my_memcmp(a, b, n), 0); CK("strncmp", my_strncmp(a, b, n), 0); CK("strncasecmp", my_strncasecmp(a, b, n), 0); for (int q = 0; q < 3; q++) if (taken(q, mode)) { CK("memcmp form", form[q].mcmp(a, b, n), 0); CK("strncmp form", form[q].ncmp(a, b, n), 0); }
    a[n - 1] = b[n - 1] = 0; CK("strcmp", my_strcmp(a, b), 0); CK("strncmp", my_strncmp(a, b, -1), 0); for (int q = 0; q < 3; q++) if (taken(q, mode)) { CK("strcmp form", form[q].cmp(a, b), 0); CK("strncmp form", form[q].ncmp(a, b, -1), 0); } }
  /* Start near a page end, with zeros before the source that an aligned read must
     ignore. Guard the next page whenever the string fits, and always guard the destination. */
  if (taken(1, mode)) for (i = 0; i <= 224; i++) for (int left = 1; left <= 96; left++) {
    char *a = A + (i < left ? N : 4096) - left, *b = B + N - i - 1;
    memset(a - 32, 0, 32);
    for (int k = 0; k < i; k++) a[k] = k + 1;
    a[i] = 0;
    memset(b - 1, 0xff, i + 2);
    CK("strcpy tail", form[1].scpy(b, a), b);
    CK("strcpy bytes", memcmp(b, a, i + 1), 0); CK("strcpy prefix", (unsigned char)b[-1], 0xff);
    memset(b - 1, 0xff, i + 2);
    CK("stpcpy tail", form[1].stp(b, a), b + i);
    CK("stpcpy bytes", memcmp(b, a, i + 1), 0); CK("stpcpy prefix", (unsigned char)b[-1], 0xff);
  }
  printf("mode %d: edges equal\n", mode); return 0;
}
int main(int c, char **v) {
  long rounds = c > 1 ? atol(v[1]) : 200000; if (c > 2) s ^= strtoull(v[2], 0, 0) * 0x9e3779b97f4a7c15ull;
  char *A = page(), *B = page(), *C = page(), *D = page();
  for (int mode = 0; mode < 5; mode++) {
    if (!my___blibc_test_cpu(mode)) { printf("mode %d: not on this processor\n", mode); continue; }
    if (edges(mode, A, B)) return 1;
    for (long i = 0; i < rounds; i++) {
      unsigned max = rnd(20) == 0 ? 9000 : rnd(4) == 0 ? 600 : 70, n = rnd(max), alpha = 1 + rnd(rnd(3) ? 3 : 200);
      char *a = rnd(2) ? A + N - n - 1 : A + rnd(64), *b = rnd(2) ? B + N - n - 1 : B + rnd(64);
      for (unsigned k = 0; k < n; k++) a[k] = b[k] = 'a' + rnd(alpha);
      a[n] = b[n] = 0;
      if (n && rnd(2)) b[rnd(n)] ^= 1 + rnd(255);
      int ch = rnd(8) ? 'a' + rnd(alpha) : rnd(256); unsigned lim = rnd(n + 2);
      size_t la = strlen(a), lb = strlen(b);
      CK("strlen", my_strlen(a), la); CK("strlen", my_strlen(b), lb); CK("strnlen", my_strnlen(a, lim), strnlen(a, lim));
      CK("memchr", my_memchr(a, ch, n), memchr(a, ch, n)); CK("memrchr", my_memrchr(a, ch, n), memrchr(a, ch, n));
      CK("strchr", my_strchr(a, ch), strchr(a, ch)); CK("strrchr", my_strrchr(b, ch), strrchr(b, ch)); CK("strchrnul", my_strchrnul(a, ch), strchrnul(a, ch));
      CK("memcmp", sg(my_memcmp(a, b, n)), sg(memcmp(a, b, n))); CK("strcmp", sg(my_strcmp(a, b)), sg(strcmp(a, b)));
      CK("strncmp", sg(my_strncmp(a, b, lim)), sg(strncmp(a, b, lim))); CK("strcasecmp", sg(my_strcasecmp(a, b)), sg(strcasecmp(a, b)));
      char set[8]; int k = rnd(6); for (int q = 0; q < k; q++) set[q] = 'a' + rnd(alpha); set[k] = 0;
      CK("strspn", my_strspn(a, set), strspn(a, set)); CK("strcspn", my_strcspn(a, set), strcspn(a, set)); CK("strpbrk", my_strpbrk(a, set), strpbrk(a, set));
      unsigned m = rnd(rnd(2) ? 6 : 60); if (m > lb) m = lb; unsigned at = lb > m ? rnd(lb - m) : 0; char *x = D + N - m - 1; memcpy(x, b + at, m); x[m] = 0;
      CK("strstr", my_strstr(a, x), strstr(a, x)); CK("memmem", my_memmem(a, n, x, m), memmem(a, n, x, m)); if (n < 700) CK("strcasestr", my_strcasestr(a, x), strcasestr(a, x));
      /* copies, also onto themselves */
      unsigned o1 = rnd(3) ? rnd(200) : rnd(4000), o2 = rnd(3) ? rnd(200) : rnd(4000), len = rnd(max);
      for (int q = 0; q < 64; q++) { unsigned z = rnd(N); C[z] = rnd(256); } memcpy(D, C, N);
      memmove(C + o1, C + o2, len); CK("memmove", my_memmove(D + o1, D + o2, len), (void *)(D + o1)); CK("memmove", memcmp(C, D, N), 0);
      memset(C + o1, ch, len); my_memset(D + o1, ch, len); CK("memset", memcmp(C, D, N), 0);
      memcpy(C + o1, a, n); my_memcpy(D + o1, a, n); CK("memcpy", memcmp(C, D, N), 0);
      strncpy(C, a, len); my_strncpy(D, a, len); CK("strncpy", memcmp(C, D, N), 0); CK("stpcpy", my_stpcpy(D, a) - D, stpcpy(C, a) - C); CK("stpcpy", memcmp(C, D, N), 0);
      strncat(C, set, lim); my_strncat(D, set, lim); CK("strncat", memcmp(C, D, N), 0); CK("stpncpy", my_stpncpy(D, a, lim) - D, stpncpy(C, a, lim) - C); CK("stpncpy", memcmp(C, D, N), 0);
      char *p = memccpy(C, a, ch, n), *q = my_memccpy(D, a, ch, n); CK("memccpy", q ? q - D : -1, p ? p - C : -1); CK("memccpy", memcmp(C, D, N), 0);
      strcpy(C, a); strcpy(D, a); char *s1, *s2, *t1 = strtok_r(C, set, &s1), *t2 = my_strtok_r(D, set, &s2);
      for (int q2 = 0; q2 < 5; q2++) { CK("strtok_r", t2 ? t2 - D : -1, t1 ? t1 - C : -1); if (!t1) break; t1 = strtok_r(0, set, &s1); t2 = my_strtok_r(0, set, &s2); } CK("strtok_r", memcmp(C, D, N), 0);
    }
    printf("mode %d: %ld rounds equal\n", mode, rounds);
  }
  int forms = __builtin_cpu_supports("avx512vbmi2") ? 3 : __builtin_cpu_supports("avx2") ? 2 : 1;
  for (int mode = 0; mode < forms; mode++) {
    for (long i = 0; i < rounds * 2; i++) {
      /* the texts end at a page's end or lie across one, and begin anywhere */
      unsigned max = rnd(20) == 0 ? 9000 : rnd(4) == 0 ? 700 : rnd(2) ? 140 : 34, n = rnd(max), alpha = 1 + rnd(rnd(3) ? 3 : 200), z = 4096 * (1 + rnd(2));
      char *a = rnd(3) ? A + N - n - 1 : rnd(2) ? A + z - rnd(n + 2) : A + rnd(200), *b = rnd(3) ? B + N - n - 1 : rnd(2) ? B + z - rnd(n + 2) : B + rnd(200);
      if (a < A) a = A; if (b < B) b = B; if (a + n >= A + N) a = A + N - n - 1; if (b + n >= B + N) b = B + N - n - 1;
      /* what lies before the texts differs */
      for (int q = 1; q <= 64; q++) { if (a - q >= A) a[-q] = rnd(3); if (b - q >= B) b[-q] = rnd(3); }
      for (unsigned k = 0; k < n; k++) a[k] = b[k] = rnd(alpha) + 1;
      a[n] = b[n] = 0; if (n && rnd(2)) b[rnd(n)] ^= 1 + rnd(255);
      int ch = rnd(8) ? 1 + rnd(alpha) : rnd(256); unsigned lim = rnd(n + 2); size_t many = rnd(4) ? n + 1 : rnd(2) ? (size_t)-1 : (size_t)-1 - rnd(5000);
      CK("strlen", form[mode].len(b), strlen(b)); CK("strchr", form[mode].chr(b, ch), strchr(b, ch)); CK("strchrnul", form[mode].nul(b, ch), strchrnul(b, ch));
      CK("memchr", form[mode].mchr(a, ch, lim), memchr(a, ch, lim)); CK("memchr to the end", form[mode].mchr(a, 0, many), (void *)(a + n));
      CK("strcmp", sg(form[mode].cmp(a, b)), sg(strcmp(a, b))); CK("strcmp", sg(form[mode].cmp(b, a)), sg(strcmp(b, a))); CK("strncmp", sg(form[mode].ncmp(a, b, lim)), sg(strncmp(a, b, lim)));
      CK("memcmp", sg(form[mode].mcmp(a, b, n)), sg(memcmp(a, b, n))); CK("memcmp", sg(form[mode].mcmp(a, b, lim)), sg(memcmp(a, b, lim)));
      unsigned o1 = rnd(3) ? rnd(300) : rnd(4000), o2 = rnd(3) ? rnd(300) : rnd(4000), len = rnd(max);
      for (int q = 0; q < 64; q++) { unsigned y = rnd(N); C[y] = rnd(256); } memcpy(D, C, N);
      memmove(C + o1, C + o2, len); CK("memmove", form[mode].cpy(D + o1, D + o2, len), (void *)(D + o1)); CK("memmove", memcmp(C, D, N), 0);
      memset(C + o1, ch, len); CK("memset", form[mode].set(D + o1, ch | 0x700, len), (void *)(D + o1)); CK("memset", memcmp(C, D, N), 0);
      char *d1 = rnd(2) ? C + N - n - 1 : C + o1, *d2 = D + (d1 - C); memcpy(d1, a, n); CK("memcpy", form[mode].cpy(d2, a, n), (void *)d2); CK("memcpy", memcmp(C, D, N), 0);
      strcpy(d1, b); CK("strcpy", form[mode].scpy(d2, b), d2); CK("strcpy", memcmp(C, D, N), 0); strcpy(d1, a); CK("stpcpy", form[mode].stp(d2, a), d2 + strlen(a)); CK("stpcpy", memcmp(C, D, N), 0);
    }
    printf("form %d: %ld rounds equal\n", mode, rounds * 2);
  }
}
