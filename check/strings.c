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
F(size_t,strlen,const char*) F(size_t,strnlen,const char*,size_t) F(void*,memchr,const void*,int,size_t) F(void*,memrchr,const void*,int,size_t)
F(char*,strchr,const char*,int) F(char*,strrchr,const char*,int) F(char*,strchrnul,const char*,int) F(void*,memcpy,void*,const void*,size_t)
F(void*,memmove,void*,const void*,size_t) F(void*,memset,void*,int,size_t) F(int,memcmp,const void*,const void*,size_t) F(int,strcmp,const char*,const char*)
F(int,strncmp,const char*,const char*,size_t) F(int,strcasecmp,const char*,const char*) F(size_t,strspn,const char*,const char*) F(size_t,strcspn,const char*,const char*)
F(char*,strpbrk,const char*,const char*) F(char*,strstr,const char*,const char*) F(void*,memmem,const void*,size_t,const void*,size_t) F(char*,strncpy,char*,const char*,size_t)
F(char*,stpcpy,char*,const char*) F(char*,strncat,char*,const char*,size_t) F(void*,memccpy,void*,const void*,int,size_t) F(char*,strcasestr,const char*,const char*)
F(size_t,strlcpy,char*,const char*,size_t) F(char*,strtok_r,char*,const char*,char**) F(char*,strsep,char**,const char*) F(char*,stpncpy,char*,const char*,size_t)
extern unsigned long my___blibc_test_cpu(unsigned long);
static unsigned long long s = 88172645463325252ull;
static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return n ? (s >> 11) % n : 0; }
static int sg(int x) { return (x > 0) - (x < 0); }
#define N 16384
static char *page(void) { char *p = mmap(0, N + 8192, 3, 34, -1, 0); mprotect(p, 4096, 0); mprotect(p + 4096 + N, 4096, 0); return p + 4096; }
#define CK(name, a, b) do { if ((a) != (b)) { printf("%s differs: round %ld mode %d\n", name, i, mode); return 1; } } while (0)
int main(int c, char **v) {
  long rounds = c > 1 ? atol(v[1]) : 200000; if (c > 2) s ^= strtoull(v[2], 0, 0) * 0x9e3779b97f4a7c15ull;
  char *A = page(), *B = page(), *C = page(), *D = page();
  for (int mode = 0; mode < 3; mode++) {
    if (!my___blibc_test_cpu(mode)) { printf("mode %d: not on this processor\n", mode); continue; }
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
}
