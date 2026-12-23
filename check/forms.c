// strfromd and its relatives on random numbers and forms, nftw and ftw on a random tree, quick_exit, locales as
// libstdc++ reads them. usage: SEED ROUNDS FOLDER
#define _GNU_SOURCE
#define __STDC_WANT_IEC_60559_BFP_EXT__ 1
#include <ctype.h>
#include <errno.h>
#include <fcntl.h>
#include <ftw.h>
#include <langinfo.h>
#include <locale.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/uio.h>
#include <sys/wait.h>
#include <unistd.h>
#include <wctype.h>
__float128 strtof128(const char *, char **); int strfromf128(char *, size_t, const char *, __float128); // clang has another name for the type
static uint64_t s; static uint64_t rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static int pick(int n) { return (rnd() >> 33) % n; }
static char b[70000], line[5000][400]; static int lines, flags, answer;
static void form(char *f) { int p = pick(5) ? pick(45) : pick(400); if (pick(4)) sprintf(f, "%%.%d%c", p, "aAeEfFgG"[pick(8)]); else sprintf(f, pick(5) ? "%%%c" : "%%.%c", "aAeEfFgG"[pick(8)]); }
static int see(const char *p, const struct stat *st, int kind, struct FTW *w) {
  char d[300] = ""; if (flags & FTW_CHDIR) getcwd(d, sizeof d); char *last = strrchr(d, '/');
  snprintf(line[lines++], 400, "%s %d %d %d %ld %s", p, kind, w->base, w->level, kind == FTW_NS ? 0L : S_ISREG(st->st_mode) ? (long)st->st_size : -1L, last ? last + 1 : "");
  if (answer && lines == answer) return flags & FTW_ACTIONRETVAL ? answer % 3 + 1 : 77; return 0; }
static int see3(const char *p, const struct stat *st, int kind) { snprintf(line[lines++], 400, "%s %d", p, kind); return lines == answer ? 5 : 0; }
static int order(const void *a, const void *c) { return strcmp(a, c); }
static void tell(int r, int e) { printf("= %d %d, %d entries\n", r, r < 0 ? e : 0, lines); if (!answer) qsort(line, lines, sizeof *line, order); for (int i = 0; i < lines; i++) puts(line[i]); }
static void one(void) { fputs("one ", stdout); fflush(stdout); } static void two(void) { fputs("two ", stdout); fflush(stdout); } static void never(void) { puts("atexit"); }
int main(int c, char **v) {
  s = atoi(v[1]) * 7919 + 17; int n = atoi(v[2]); char f[32];
  for (int i = 0; i < n; i++) {
    union { uint64_t u; double d; } d = {rnd()}; union { uint32_t u; float f; } g = {rnd()}; union { uint64_t u[2]; __float128 q; long double l; } q = {{rnd(), rnd()}}, l = {{rnd() | 1ull << 63, rnd()}};
    if (pick(3) == 0) q.u[1] = (q.u[1] & 0x8000ffffffffffff) | (uint64_t)(16383 - 120 + pick(240)) << 48; if (pick(9) == 0) q.u[0] = 0; if (pick(9) == 0) q.u[1] &= 0xffff000000000000; if (pick(20) == 0) q.u[1] &= 0x8000ffffffffffff; if (pick(30) == 0) q.u[1] |= 0x7fff000000000000; if (pick(40) == 0) q.u[0] = q.u[1] = 0; if (pick(8) == 0) q.u[0] = ~0ull << pick(64);
    if (pick(3) == 0) d.u = (d.u & 0x800fffffffffffff) | (uint64_t)(1023 - 60 + pick(120)) << 52; if ((l.u[1] & 0x7fff) == 0) l.u[1]++;
    size_t z = pick(4) ? sizeof b : pick(40); memset(b, 'x', 60); int r;
    form(f); r = strfromf128(b, z, f, q.q); printf("q %s %016lx%016lx %d %s\n", f, q.u[1], q.u[0], r, z ? b : "-");
    form(f); r = strfromd(b, z, f, d.d); printf("d %s %d %s\n", f, r, z ? b : "-"); form(f); r = strfromf(b, z, f, g.f); printf("f %s %d %s\n", f, r, z ? b : "-");
    form(f); if ((f[strlen(f) - 1] | 32) != 'a') { r = strfroml(b, z, f, l.l); printf("l %s %d %s\n", f, r, z ? b : "-"); }
  }
  // text to _Float128: what strfromf128 wrote, random digits, halves between two numbers, and the edges
  for (int i = 0; i < n; i++) { union { uint64_t u[2]; __float128 q; } q = {{rnd(), rnd()}}; char *e; char t[12000]; int k = pick(6); errno = 0; if (k < 2) { form(f); if (k) q.u[1] = (q.u[1] & 0x8000ffffffffffff) | (uint64_t)(16383 - 120 + pick(240)) << 48; if (f[1] == '.' && atoi(f + 2) < 20) strcpy(f, "%.36e"); strfromf128(t, sizeof t, f, q.q); if (strlen(t) > 11000) continue; }
    else if (k == 2) { int m = 1 + pick(60), at = 0; for (int j = 0; j < m; j++) { t[at++] = '0' + pick(10); if (j == m / 2) t[at++] = '.'; } sprintf(t + at, "e%d", pick(2) ? pick(80) - 40 : pick(10400) - 5200); }
    else if (k == 3) { q.u[0] |= 1; if (pick(2)) q.u[1] &= 0x8001ffffffffffff; else q.u[1] = (q.u[1] & 0x8000ffffffffffff) | (uint64_t)(16383 + 112) << 48; strfromf128(t, sizeof t, "%.11600e", q.q); char *x = strchr(t, 'e'); long ex = atol(x + 1); *x = 0; int l = strlen(t); while (t[l - 1] == '0') l--; t[l] = 0; if (pick(2)) strcpy(t + l, "00000001"), l += 8; if (pick(3) == 0) t[l - 1] ^= 1; sprintf(t + l, "e%ld", ex); }
    else if (k == 4) { const char *edge[] = {"6.4751751194380251109244389582276465499569338034681009689884384319e-4966", "3.2375875597190125554622194791138232749784669017340504844942192e-4966", "3.23758755971901255546221947911382327497846690173405048449422e-4966", "1.18973149535723176508575932662800702e4932", "1.1897314953572317650857593266280070325e4932", "1.18973149535723176508575932662800702e4933", "0x1.ffffffffffffffffffffffffffff8p16383", "0x1.ffffffffffffffffffffffffffff7p16383", "0x.8p-16494", "0x.80001p-16494", "0x1p-16495", "infinity", "-nan(123)x", "+.e5", "0x", "0x.p3", "-0e99999", "1e-99999", "  -00.0012e3xyz", "9007199254740993", "0x123456789abcdef0123456789abcdef0123456789p-20", "."}; strcpy(t, edge[pick(22)]); }
    else { int at = sprintf(t, "%s0x", pick(2) ? "-" : ""); int m = 1 + pick(40); for (int j = 0; j < m; j++) { t[at++] = "0123456789abcdefABCDEF"[pick(22)]; if (j == m / 3) t[at++] = '.'; } sprintf(t + at, "p%d", pick(3) ? pick(40) : pick(33400) - 16700); }
    q.q = strtof128(t, &e); int why = errno; if (q.u[1] << 1 > 0xfffe000000000000) q.u[0] = q.u[1] = 0; printf("r %.70s %d: %016lx%016lx %d %d\n", t, (int)strlen(t), q.u[1], q.u[0], (int)(e - t), why); }
  chdir(v[3]); mkdir("t", 0755); char p[400], dirs[60][300] = {"t"}; int nd = 1;
  for (int i = 0; i < 60; i++) { char *at = dirs[pick(nd)]; if (strlen(at) > 200) continue; snprintf(p, sizeof p, "%s/%c%d", at, 'a' + pick(26), i); switch (pick(6)) {
    case 0: case 1: if (nd < 60 && !mkdir(p, 0755)) strcpy(dirs[nd++], p); break; case 2: symlink("nowhere", p); break; case 3: symlink(pick(2) ? ".." : ".", p); break; case 4: { char to[600]; getcwd(to, 200); strcat(strcat(to, "/"), dirs[pick(nd)]); symlink(to, p); break; }
    default: { int h = open(p, O_CREAT | O_WRONLY, 0644); write(h, p, pick(20)); close(h); } } }
  int all[] = {FTW_PHYS, FTW_PHYS | FTW_DEPTH, FTW_PHYS | FTW_CHDIR, FTW_PHYS | FTW_MOUNT, FTW_PHYS | FTW_DEPTH | FTW_CHDIR, FTW_PHYS | FTW_ACTIONRETVAL};
  for (int i = 0; i < 6; i++) for (answer = 0; answer < 40; answer += i == 5 || !answer ? 7 : 40) { lines = 0; flags = all[i]; errno = 0; int r = nftw(pick(2) ? "t" : "./t//", see, 1 + pick(20), flags); tell(r, errno); }
  // through links it depends on the order of the folder which way a folder is found, so only how much is compared
  answer = 0; lines = 0; flags = 0; int r = nftw("t", see, 9, 0), k = lines; lines = 0; int q = ftw("t", see3, 9); printf("links: %d %d, %d %d\n", r, k, q, lines);
  for (int i = 0; i < 5; i++) { const char *w[] = {"none", "", "t/none/x", "/dev/null", "t/dangling"}; if (i == 4) symlink("nowhere", "t/dangling"); lines = 0; flags = 0; errno = 0; int r = nftw(w[i], see, 5, 0); tell(r, errno); lines = 0; errno = 0; r = ftw(w[i], see3, 5); tell(r, errno); }
  errno = 0; printf("%d %d\n", nftw("t", see, 5, 64), errno); getcwd(p, sizeof p); puts(strrchr(p, '/'));
  const char *names[] = {"C", "C.UTF-8", "POSIX"}; for (int i = 0; i < 3; i++) { locale_t l = newlocale(LC_ALL_MASK, names[i], 0), m = duplocale(l); locale_t two[] = {l, m}; for (int j = 0; j < 2; j++) { locale_t x = two[j];
    unsigned h = 0; for (int ch = -128; ch < 256; ch++) h = h * 31 + x->__ctype_b[ch] * 7 + x->__ctype_toupper[ch] * 5 + x->__ctype_tolower[ch]; printf("%x %s %s %s %d\n", h, x->__names[0], x->__names[3], nl_langinfo_l(CODESET, x), towupper_l(0xe9, x) == 0xc9); } freelocale(m); freelocale(l); }
  locale_t plain = newlocale(LC_ALL_MASK, "C", 0); printf("%lld %llu %d %d\n", strtoll_l("-99x", 0, 10, plain), strtoull_l("0xff", 0, 16, plain), isascii(200), toascii(200));
  char from[] = "from here", to[20] = ""; struct iovec x = {to, 9}, y = {from, 9}; long got = process_vm_readv(getpid(), &x, 1, &y, 1, 0); printf("%ld %s\n", got, got < 0 ? "" : to); printf("%d %d\n", pkey_get(77), pkey_set(-1, 0));
  int key = pkey_alloc(0, 0); if (key >= 0) { char *m = mmap(0, 4096, 3, MAP_PRIVATE | MAP_ANON, -1, 0); int a = pkey_mprotect(m, 4096, 3, key), u = pkey_set(key, PKEY_DISABLE_WRITE); printf("%d %d %d %d ", a, u, pkey_get(key), *m); fflush(stdout); if (!fork()) { *m = 1; _exit(0); } int st; wait(&st); printf("%d\n", WTERMSIG(st)); pkey_set(key, 0); pkey_free(key); }
  fflush(stdout); atexit(never); at_quick_exit(one); for (int i = 0; i < 40; i++) at_quick_exit(i % 2 ? one : two); quick_exit(3);
}
