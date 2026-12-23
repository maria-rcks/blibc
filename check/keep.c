/* Functions that keep their answer, or a state, in the library's own memory. They are called in random order, with answers as long
   as they can be, and after each call every other one's last answer and state must still be what it was: a function that
   writes more than its part, or into another's, shows here. Arguments: seed, rounds, folder. */
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <errno.h>
#include <glob.h>
#include <grp.h>
#include <gshadow.h>
#include <langinfo.h>
#include <limits.h>
#include <locale.h>
#include <mntent.h>
#include <netdb.h>
#include <netinet/ether.h>
#include <pwd.h>
#include <rpc/netdb.h>
#include <search.h>
#include <shadow.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <wchar.h>
static unsigned long s; static unsigned rnd(unsigned n) { s = s * 6364136223846793005ul + 1442695040888963407ul; return (s >> 33) % n; }
static char out[2][40][9000]; static int have[40]; static void *kept[40]; static char mnt[300]; static FILE *mf, *pf;
static int whole(void) { unsigned k = rnd(6); return k == 0 ? INT_MIN : k == 1 ? INT_MAX : k == 2 ? (int)rnd(2000) - 1000 : (int)rnd(60); }
static int num(int i) { return rnd(3) ? i : whole(); }
static struct tm any(void) { struct tm t = {num(rnd(60)), num(rnd(60)), num(rnd(24)), num(rnd(28) + 1), num(rnd(12)), num(rnd(200)), num(rnd(7))}; return t; }
static char *list(char *o, char **l) { for (; l && *l; l++) o += sprintf(o, ",%s", *l); return o; }
static char *word(char *b, int most) { int n = 1 + rnd(most); for (int i = 0; i < n; i++) b[i] = 'a' + rnd(26); b[n] = 0; return b; }
/* the answer of function f, as text, from what it points at now */
static void show(int f, char *o) {
  void *p = kept[f]; *o = 0; if (!p) { strcpy(o, "none"); return; }
  switch (f) {
  case 0: { struct tm *t = p; sprintf(o, "%d %d %d %d %d %d %d %d", t->tm_sec, t->tm_min, t->tm_hour, t->tm_mday, t->tm_mon, t->tm_year, t->tm_wday, t->tm_yday); break; }
  case 7: { struct passwd *w = p; sprintf(o, "%s %s %u %u %s %s", w->pw_name, w->pw_passwd, w->pw_uid, w->pw_gid, w->pw_dir, w->pw_shell); break; }
  case 8: { struct group *g = p; list(o + sprintf(o, "%s %u", g->gr_name, g->gr_gid), g->gr_mem); break; }
  case 9: { struct mntent *m = p; sprintf(o, "%s|%s|%s|%s|%d %d", m->mnt_fsname, m->mnt_dir, m->mnt_type, m->mnt_opts, m->mnt_freq, m->mnt_passno); break; }
  case 10: { struct servent *e = p; list(o + sprintf(o, "%s %d %s", e->s_name, ntohs(e->s_port), e->s_proto), e->s_aliases); break; }
  case 11: { struct protoent *e = p; sprintf(o, "%s %d", e->p_name, e->p_proto); break; }
  case 12: { struct hostent *e = p; list(o + sprintf(o, "%s %d %d %s", e->h_name, e->h_addrtype, e->h_length, inet_ntop(e->h_addrtype, e->h_addr_list[0], (char[60]){0}, 60)), e->h_aliases); break; }
  case 13: { struct ether_addr *e = p; for (int i = 0; i < 6; i++) o += sprintf(o, "%02x", e->ether_addr_octet[i]); break; }
  case 15: { struct lconv *l = p; sprintf(o, "%s|%s|%s|%s|%d %d", l->decimal_point, l->thousands_sep, l->currency_symbol, l->negative_sign, l->int_frac_digits, l->int_n_sign_posn); break; }
  case 26: { struct spwd *w = p; sprintf(o, "%s %s %ld %ld %ld %lu", w->sp_namp, w->sp_pwdp, w->sp_lstchg, w->sp_max, w->sp_expire, w->sp_flag); break; }
  case 27: { struct sgrp *g = p; o = list(o + sprintf(o, "%s %s", g->sg_namp, g->sg_passwd), g->sg_adm); list(o + sprintf(o, ";"), g->sg_mem); break; }
  case 28: { struct netent *e = p; list(o + sprintf(o, "%s %d %x", e->n_name, e->n_addrtype, e->n_net), e->n_aliases); break; }
  case 29: { struct rpcent *e = p; list(o + sprintf(o, "%s %d", e->r_name, e->r_number), e->r_aliases); break; }
  default: strcpy(o, p);
  }
}
int main(int c, char **v) {
  s = atol(v[1]) * 2654435761u + 1; chdir(v[3]); setlocale(LC_ALL, "C.UTF-8");
  FILE *w = fopen("mounts", "w"); for (int i = 0; i < 40; i++) { int k = i % 4 == 0 ? 3000 : 1 + rnd(200); fprintf(w, "dev%d /m%d ext4 ", i, i); while (k--) fputc('a' + rnd(26), w); fprintf(w, " %d %d\n", rnd(3), rnd(3)); } fclose(w);
  mf = setmntent("mounts", "r"); hcreate(200); static char names[200][8]; for (int i = 0; i < 100; i++) { sprintf(names[i], "k%d", i); hsearch((ENTRY){names[i], (void *)(long)(i + 1)}, ENTER); }
  /* the states that must go on as if nobody else were there: each has a twin in the program's own memory */
  char own[128]; struct random_data rd = {0}; initstate_r(77, own, 128, &rd); srandom(77); unsigned short dd[3] = {0x330e, 99, 0}; srand48(99); char toks[] = "a,b;c d,e", *tk = strtok(toks, ",; "); int tn = 0; const char *tw[] = {"a", "b", "c", "d", "e"};
  for (int r = atoi(v[2]) * 200; r--;) {
    int f = rnd(32); errno = 0;
    switch (f) {
    case 0: { time_t t = (long)rnd(INT_MAX) * (rnd(4) ? 1 : 1000); kept[0] = rnd(2) ? gmtime(&t) : localtime(&t); break; }
    case 1: { struct tm t = any(); kept[1] = asctime(&t); break; }
    case 2: kept[2] = strerror(rnd(2) ? INT_MIN + (int)rnd(9) : 5000 + rnd(9)); break;
    case 3: kept[3] = strsignal(rnd(2) ? INT_MIN + (int)rnd(9) : (int)rnd(80)); break;
    case 4: kept[4] = inet_ntoa((struct in_addr){rnd(2) ? 0xffffffff : rnd(INT_MAX)}); break;
    case 5: { struct ether_addr e; for (int i = 0; i < 6; i++) e.ether_addr_octet[i] = rnd(2) ? 0xff : rnd(256); kept[5] = ether_ntoa(&e); break; }
    case 6: kept[6] = nl_langinfo(rnd(2) ? ABDAY_1 + rnd(7) : ABMON_1 + rnd(12)); break;
    case 7: kept[7] = rnd(2) ? getpwnam(rnd(2) ? "root" : "daemon") : getpwuid(rnd(3)); break;
    case 8: kept[8] = rnd(2) ? getgrnam(rnd(2) ? "root" : "sudo") : getgrgid(rnd(5)); break;
    case 9: kept[9] = getmntent(mf); if (!kept[9]) rewind(mf); break;
    case 10: kept[10] = rnd(2) ? getservbyname(rnd(2) ? "domain" : "http", rnd(2) ? "tcp" : 0) : getservbyport(htons(rnd(2) ? 22 : 53), "tcp"); break;
    case 11: kept[11] = rnd(2) ? getprotobyname("tcp") : getprotobynumber(rnd(2) ? 17 : 1); break;
    case 12: kept[12] = gethostbyname(rnd(2) ? "127.0.0.1" : "255.255.255.255"); break;
    case 13: { char b[20]; sprintf(b, "%x:%x:%x:%x:%x:%x", rnd(256), rnd(256), rnd(256), rnd(256), rnd(256), rnd(256)); kept[13] = ether_aton(b); break; }
    case 14: { setlocale(LC_ALL, "C.UTF-8"); setlocale(rnd(2) ? LC_TIME : LC_COLLATE, "C"); kept[14] = setlocale(LC_ALL, 0); break; }
    case 15: kept[15] = localeconv(); if ((long)kept[15] % 8) printf("localeconv: not aligned\n"); break;
    case 16: { struct tm t = any(); char b[96]; memset(b, '#', 95); b[95] = 0; char *p = asctime_r(&t, b); for (int i = 26; i < 95; i++) if (b[i] != '#') { printf("asctime_r writes past 26\n"); break; } printf("asctime_r %s %d\n", p ? p : "none", p ? 0 : errno); break; }
    case 17: { int32_t a; random_r(&rd, &a); long b = random(); if (a != b) printf("random: another state\n"); break; }
    case 18: { double a = erand48(dd); if (a != drand48()) printf("drand48: another state\n"); break; }
    case 19: { int i = rnd(120); char k[8]; sprintf(k, "k%d", i); ENTRY *e = hsearch((ENTRY){k, 0}, FIND); if ((e ? (long)e->data : 0) != (i < 100 ? i + 1 : 0)) printf("hsearch: wrong for %s\n", k); break; }
    case 20: if (tk) { if (strcmp(tk, tw[tn++])) printf("strtok: wrong\n"); tk = strtok(0, ",; "); } break;
    case 21: { char b[L_tmpnam + 40]; memset(b, '#', sizeof b); char *p = tmpnam(rnd(2) ? b : 0); printf("tmpnam %d\n", p && strlen(p) < L_tmpnam); break; }
    case 22: { wchar_t a; char *u = "\xc3\xa9"; int x = mbrtowc(&a, u, 1, 0), y = mbrlen("a", 1, 0); wchar_t q[4]; const char *z = "bc"; int n = mbsrtowcs(q, &z, 4, 0); x += mbrtowc(&a, u + 1, 1, 0); printf("states %d %d %d %d\n", x, y, n, (int)a); break; }
    case 23: { struct tm t = any(); time_t big = (time_t)1 << (rnd(2) ? 60 : 40); char b[96]; memset(b, '#', 96); char *p = ctime_r(&big, b); printf("ctime_r %s %d %d\n", p ? p : "none", p ? 0 : errno, b[26] == '#'); break; }
    case 24: printf("asctime 0 %d %d\n", asctime(0) == 0, errno); break;
    case 25: { struct passwd *p; setpwent(); for (int i = rnd(5) + 1; i--;) p = getpwent(); kept[7] = p; endpwent(); f = 7; break; }
    case 26: { char a[501], b[301], l[900]; sprintf(l, "%s:%s:%d:0:99999:7::%d:%d", word(a, 500), word(b, 300), rnd(20000), rnd(9999), rnd(99)); kept[26] = sgetspent(l); break; }
    case 27: { char a[301], b[101], l[1500], m[41]; int k = sprintf(l, "%s:%s:", word(a, 300), word(b, 100)); for (int i = rnd(12); i--;) k += sprintf(l + k, "%s%s", word(m, 40), i ? "," : ""); k += sprintf(l + k, ":"); for (int i = rnd(12); i--;) k += sprintf(l + k, "%s%s", word(m, 40), i ? "," : ""); kept[27] = sgetsgent(l); break; }
    case 28: kept[28] = rnd(2) ? getnetbyname(rnd(3) ? "loopback" : "nothing") : getnetbyaddr(rnd(2) ? 127u << 24 : 169u << 24 | 254u << 16, AF_INET); break;
    case 29: kept[29] = rnd(2) ? getrpcbyname(rnd(3) ? "nfs" : "portmapper") : getrpcbynumber(rnd(2) ? 100000 : 100005); break;
    case 30: kept[30] = cuserid(0); break;
    /* these look a user up for themselves, and must leave the program's entry alone. What "~" and getlogin answer
       without HOME and a terminal differs from machine to machine, so it isn't compared */
    case 31: { char *h = getenv("HOME"), old[300]; if (h) strcpy(old, h); if (rnd(2)) unsetenv("HOME"); glob_t g; int root = rnd(2), r = glob(root ? "~root/" : "~", GLOB_TILDE | GLOB_NOCHECK, 0, &g); if (root) printf("glob %d %s\n", r, r ? "" : g.gl_pathv[0]); if (!r) globfree(&g); if (h) setenv("HOME", old, 1); char b[99]; getlogin_r(b, 99); break; }
    }
    for (int i = 0; i < 31; i++) { if (i > 15 && i < 26) continue; if (i == f) { show(i, out[0][i]); have[i] = 1; printf("%d %s\n", i, out[0][i]); } else if (have[i]) { show(i, out[1][i]); if (strcmp(out[0][i], out[1][i])) { printf("after %d the answer of %d changed: %.80s | %.80s\n", f, i, out[0][i], out[1][i]); strcpy(out[0][i], out[1][i]); } } }
  }
}
