// names that few programs call: account files, argz, base64, names in DNS messages, random with a state, spawning with
// descriptors closed, clone, and more, on random input. usage: SEED ROUNDS FOLDER
#define _GNU_SOURCE
#include <argz.h>
#include <arpa/inet.h>
#include <arpa/nameser.h>
#include <errno.h>
#include <fcntl.h>
#include <glob.h>
#include <grp.h>
#include <gshadow.h>
#include <locale.h>
#include <net/if.h>
#include <netdb.h>
#include <netinet/in.h>
#include <pthread.h>
#include <pwd.h>
#include <resolv.h>
#include <rpc/netdb.h>
#include <sched.h>
#include <shadow.h>
#include <spawn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/pidfd.h>
#include <sys/timeb.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include <utmpx.h>
#include <wchar.h>
#include <wctype.h>
static uint64_t s; static unsigned rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull) >> 33; }
static int pick(int n) { return rnd() % n; }
static char *word(char *b, const char *abc, int most) { int n = pick(most + 1), k = strlen(abc); for (int i = 0; i < n; i++) b[i] = abc[pick(k)]; b[n] = 0; return b; }
static void names(char **l) { if (!l) printf("none"); else for (; *l; l++) printf("[%s]", *l); }
static void az(int r, char *a, size_t n) { printf("%d %zu:", r, n); for (size_t i = 0; i < n; i++) putchar(a[i] ? a[i] : '|'); puts(""); }
static int child(void *p) { *(int *)p = 41 + (getppid() > 0); return 7; }
extern char **environ; int __b64_ntop(const unsigned char *, size_t, char *, size_t), __b64_pton(const char *, unsigned char *, size_t);
int main(int c, char **v) {
  s = atoi(v[1]) * 7919 + 17; int n = atoi(v[2]); char b[4000], t[12][300]; chdir(v[3]);
  for (int i = 0; i < n; i++) {
    // lines of accounts, whole and broken
    char line[800] = ""; for (int k = pick(11); k >= 0; k--) { char w[40]; strcat(line, pick(3) ? word(w, "0123456789", 6) : word(w, "ab-c, 1", 8)); if (k) strcat(line, ":"); } FILE *f = fopen("a", "w+");
    // (glibc repeats the last letter of a last line that begins with a blank and has no end)
    fprintf(f, "%s%s", line, pick(5) || *line == ' ' ? "\n" : ""); if (!pick(4)) fprintf(f, "%s", "#x:y:1:2:3:4:5:6:7\n\nroot:*:19000:0:99999:7:::\nlast:!:a,b:c,d\n");
    rewind(f); struct spwd *p; for (int k = 0; k < 4 && (p = fgetspent(f)); k++) { printf("s %s %s %ld %ld %ld %ld %ld %ld %lu\n", p->sp_namp, p->sp_pwdp, p->sp_lstchg, p->sp_min, p->sp_max, p->sp_warn, p->sp_inact, p->sp_expire, p->sp_flag); int r = putspent(p, stdout); printf(" %d\n", r); }
    rewind(f); struct sgrp *g; for (int k = 0; k < 4 && (g = fgetsgent(f)); k++) { printf("g %s %s ", g->sg_namp, g->sg_passwd); names(g->sg_adm); names(g->sg_mem); puts(""); int r = putsgent(g, stdout); printf(" %d\n", r); } fclose(f);
    struct passwd pw = {word(t[0], "abc", 5), pick(9) ? word(t[1], "x*", 3) : 0, rnd(), rnd(), pick(9) ? word(t[2], "A b:,\n", 9) : 0, word(t[3], pick(9) ? "/ab" : ":", 9), word(t[4], "/ab", 9)}; if (*t[0]) { if (!pick(9)) *t[0] = '+'; int r = putpwent(&pw, stdout); printf(" %d\n", r); char *m[] = {t[5], t[6], 0}; word(t[5], "ab", 4); word(t[6], pick(9) ? "cd" : ",", 4); struct group gr = {t[0], t[1], rnd(), pick(9) ? m : 0}; r = putgrent(&gr, stdout); printf(" %d\n", r); }
    // argz
    char *a = 0, *e = 0; size_t k = 0; int r = argz_create_sep(word(b, "ab:,", 20), pick(9) ? ':' : 0, &a, &k); az(r, a, k); for (int j = 0; j < 5; j++) { switch (pick(6)) { case 0: r = argz_add(&a, &k, word(b, "xy", 4)); break; case 1: r = argz_add_sep(&a, &k, word(b, "xy,", 9), ','); break; case 2: r = argz_append(&a, &k, "q\0r", 4); break; case 3: if (k) { e = a + pick(k); r = argz_insert(&a, &k, pick(4) ? e : 0, word(b, "z", 3)); } break; case 4: if (k && a) { e = 0; for (int h = pick(3); h >= 0; h--) { char *x = argz_next(a, k, e); if (x) e = x; } argz_delete(&a, &k, e); } break; default: printf("%zu ", argz_count(a, k)); } az(r, a, k); }
    char *l[200]; argz_extract(a, k, l); names(l); argz_stringify(a, k, ';'); az(0, a, k); free(a);
    // base64
    unsigned char raw[60], back[60]; int m = pick(50); for (int j = 0; j < m; j++) raw[j] = rnd(); r = __b64_ntop(raw, m, b, pick(9) ? 100 : pick(70)); printf("%d %s\n", r, r < 0 ? "" : b); if (r >= 0) { if (!pick(3) && r) b[pick(r)] = "= !A\n"[pick(5)]; memset(back, 0, 60); m = pick(9) ? 60 : pick(40); r = __b64_pton(b, back, m); printf("%d", r); for (int j = 0; j < r; j++) printf(" %d", back[j]); puts(""); }
    // names in a message
    unsigned char msg[600] = {0}; const unsigned char *list[6] = {msg, 0}; int at = 12; for (int j = 0; j < 8; j++) { word(b, pick(4) ? "ab" : "Ab.", 5); if (pick(5)) strcat(b, ".com"); if (pick(3)) strcat(b, pick(2) ? ".Example" : ".example"); r = dn_comp(b, msg + at, pick(9) ? 200 : pick(12), pick(9) ? list : 0, list + 6); printf("%s %d", b, r); if (r > 0) { char o[300]; int q = dn_expand(msg, msg + at + r, msg + at, o, 300); printf(" %d %s %d", q, o, dn_skipname(msg + at, msg + at + r)); at += r; } puts(""); }
    for (int j = 0; j < at; j++) printf("%02x", msg[j]); int z = 0; while (z < 6 && list[z]) z++; printf(" %d\n", z);
    // random with a state
    char st[256], st2[256]; struct random_data d = {0}; int32_t x; size_t sizes[] = {7, 8, 31, 32, 64, 128, 255, 256}; size_t size = sizes[pick(8)]; r = initstate_r(rnd(), st, size, &d); printf("%d", r); if (!r) { for (int j = 0; j < 40; j++) random_r(&d, &x), printf(" %d", x); srandom_r(rnd(), &d); random_r(&d, &x); printf(" %d", x); }  puts("");
    printf("%d %d\n", glob_pattern_p(word(b, "a*?[]\\", 6), pick(2)), glob_pattern_p(b, 0));
    wchar_t wa[20] = L"abc", wb[20]; for (int j = pick(9), q = wb[j] = 0; q < j; q++) wb[q] = 'a' + pick(26); size_t w1 = wcslcat(wa, wb, pick(12)), w2; printf("%zu %ls ", w1, wa); w2 = wcslcpy(wa, wb, 1 + pick(12)); printf("%zu %ls\n", w2, wa);
    locale_t u = newlocale(LC_ALL_MASK, pick(2) ? "C.UTF-8" : "C", 0); wint_t ch = pick(3) ? pick(0x3000) : pick(0x20000); printf("%x %d%d%d%d%d%d%d%d%d%d%d%d\n", ch, !!iswalnum_l(ch, u), !!iswalpha_l(ch, u), !!iswblank_l(ch, u), !!iswcntrl_l(ch, u), !!iswdigit_l(ch, u), !!iswgraph_l(ch, u), !!iswlower_l(ch, u), !!iswprint_l(ch, u), !!iswpunct_l(ch, u), !!iswspace_l(ch, u), !!iswupper_l(ch, u), !!iswxdigit_l(ch, u)); freelocale(u);
  }
  struct if_nameindex *q = if_nameindex(); for (int i = 0; q[i].if_index; i++) printf("%d %s\n", q[i].if_index, q[i].if_name); if_freenameindex(q);
  const char *rpc[] = {"nfs", "portmapper", "sunrpc", "nothing"}; for (int i = 0; i < 4; i++) { struct rpcent *r = getrpcbyname((char *)rpc[i]); if (r) { printf("%s %d ", r->r_name, r->r_number); names(r->r_aliases); struct rpcent *o = getrpcbynumber(r->r_number); printf("%s\n", o ? o->r_name : "-"); } else puts("-"); }
  struct netent *ne = getnetbyname("loopback"); printf("%s\n", ne ? ne->n_name : "-"); if (ne) { printf("%x\n", ne->n_net); ne = getnetbyaddr(ne->n_net, AF_INET); printf("%s\n", ne ? ne->n_name : "-"); }
  struct timespec ts; struct timeb tb; time_t now = time(0); printf("%d %d ", timespec_get(&ts, TIME_UTC), timespec_get(&ts, 9)); ftime(&tb); printf("%d %d %d\n", ts.tv_sec - now < 2, tb.time - now < 2, tb.timezone + tb.dstflag); printf("%s %d %d\n", cuserid(0), group_member(getgid()), group_member(4242));
  printf("%d ", pthread_getconcurrency()); printf("%d %d ", pthread_setconcurrency(5), pthread_setconcurrency(-5)); printf("%d\n", pthread_getconcurrency());
  fflush(stdout); posix_spawn_file_actions_t fa; posix_spawn_file_actions_init(&fa); posix_spawn_file_actions_addclosefrom_np(&fa, 3); for (int i = 0; i < 9; i++) dup(1); char *args[] = {"sh", "-c", "ls /proc/self/fd | wc -l; exit 4", 0}; int pd, st; int r = pidfd_spawnp(&pd, "sh", &fa, 0, args, environ); siginfo_t si; pid_t kid = pidfd_getpid(pd); waitid(P_PIDFD, pd, &si, WEXITED); printf("%d %d %d %d", r, kid > 0, si.si_pid == kid, si.si_status); r = pidfd_getpid(pd); printf(" %d %s\n", r, strerror(errno)); r = pidfd_getpid(1); printf("%d %s ", r, strerror(errno)); r = pidfd_getpid(99); printf("%d %s\n", r, strerror(errno));
  char *stack = mmap(0, 65536, 3, MAP_PRIVATE | MAP_ANON, -1, 0); int shared = 0; pid_t id = clone(child, stack + 65536, CLONE_VM | SIGCHLD, &shared); waitpid(id, &st, 0); printf("%d %d %d ", shared, WEXITSTATUS(st), WIFEXITED(st)); errno = 0; r = clone(0, stack, 0, 0); printf("%d %d\n", r, errno);
}
