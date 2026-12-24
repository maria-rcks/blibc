/* Addresses as text, interfaces, services, and names from /etc/hosts and from a server that answers as
   check/dns.py wants. Run by check/net.sh in a private network and mount space. */
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <arpa/nameser.h>
#include <errno.h>
#include <ifaddrs.h>
#include <net/if.h>
#include <netdb.h>
#include <netinet/ether.h>
#include <resolv.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long long s; static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull >> 33) % n; }
static void show(struct addrinfo *a) { char h[300], p[40]; for (; a; a = a->ai_next) { int e = getnameinfo(a->ai_addr, a->ai_addrlen, h, 300, p, 40, NI_NUMERICHOST | NI_NUMERICSERV); printf(" [%d %d %d %s %s %s]", a->ai_family, a->ai_socktype, a->ai_protocol, e ? "?" : h, p, a->ai_canonname ? a->ai_canonname : "-"); } puts(""); }
static void ask(const char *n, const char *sv, int fam, int type, int fl) { struct addrinfo h = {0}, *r = 0; h.ai_family = fam; h.ai_socktype = type; h.ai_flags = fl; int e = getaddrinfo(n, sv, &h, &r); printf("%s %s %d %d %x: %d", n ? n : "-", sv ? sv : "-", fam, type, fl, e); if (e) printf(" %s\n", gai_strerror(e)); else show(r), freeaddrinfo(r); fflush(stdout); }
int main(int c, char **v) {
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]); char t[200], o[100]; static const char *w[] = {"0", "1", "255", "256", "10", "0x7f", "017", ".", ".", ".", ":", ":", "::", "a", "ffff", "12345", "fe80", " ", "x", "1.2.3.4", "0000", "00"};
  for (long i = 0; i < n; i++) { *t = 0; int k = rnd(14); while (k--) strcat(t, w[rnd(22)]); unsigned char a[16]; memset(a, 7, 16); int r4 = inet_pton(AF_INET, t, a); printf("{%s} %d %x ", t, r4, *(int *)a); memset(a, 7, 16); int r6 = inet_pton(AF_INET6, t, a); printf("%d", r6); if (r6) printf(" %s", inet_ntop(AF_INET6, a, o, 100)); struct in_addr q = {0}; int ra = inet_aton(t, &q); printf(" %d %x %x\n", ra, q.s_addr, inet_addr(t)); for (k = 0; k < 16; k += 2) { int z = rnd(3); a[k] = z ? 0 : rnd(256); a[k + 1] = z == 1 ? 0 : z == 2 ? rnd(2) * 255 : rnd(256); } printf("%s %s\n", inet_ntop(AF_INET6, a, o, 100), inet_ntoa(*(struct in_addr *)a)); char e[40]; struct ether_addr *ea = ether_aton_r("1:2:aB:0:ff:10", (void *)a); printf("%s\n", ea ? ether_ntoa_r(ea, e) : "none"); }
  if (c < 5) return 0;
  struct ifaddrs *l, *p; printf("%d\n", getifaddrs(&l)); for (p = l; p; p = p->ifa_next) if (p->ifa_addr && p->ifa_addr->sa_family != AF_PACKET) { char h[100], m[100]; getnameinfo(p->ifa_addr, p->ifa_addr->sa_family == AF_INET ? 16 : 28, h, 100, 0, 0, NI_NUMERICHOST); getnameinfo(p->ifa_netmask, p->ifa_addr->sa_family == AF_INET ? 16 : 28, m, 100, 0, 0, NI_NUMERICHOST); printf("%s %s %s %x\n", p->ifa_name, h, m, p->ifa_flags); } freeifaddrs(l); printf("%d %s %d\n", if_nametoindex("lo"), if_indextoname(1, t), if_nametoindex("nope"));
  struct servent *se = getservbyname("domain", "udp"); printf("%s %d %s\n", se->s_name, ntohs(se->s_port), se->s_proto); se = getservbyport(htons(22), "tcp"); printf("%s\n", se->s_name); se = getservbyname("www", 0); printf("%s %s\n", se ? se->s_name : "none", se && se->s_aliases[0] ? se->s_aliases[0] : "-"); printf("%d %s\n", getprotobyname("tcp")->p_proto, getprotobynumber(17)->p_name);
  static const char *names[] = {"one.test", "both.test", "alias.test", "short", "big.test", "none.test", "trunc.test", "loop.test", "badptr.test", "host1", "host2", "1.2.3.4", "::1", "fe80::1%lo", "localhost", "wrongid.test", "only4.test", "a.b.c.only4.test", "only4.test.", "evil.test", "UPPER.test", "0x7f.1", ""};
  for (int i = 0; i < 23; i++) for (int f = 0; f < 3; f++) ask(names[i], i % 2 ? "80" : 0, f == 0 ? 0 : f == 1 ? AF_INET : AF_INET6, SOCK_STREAM, i % 3 ? AI_CANONNAME : 0);
  ask(0, "http", 0, SOCK_STREAM, 0); ask(0, "80", AF_INET, 0, AI_PASSIVE); ask("1.2.3.4", "domain", 0, 0, 0); ask("one.test", 0, 0, SOCK_STREAM, AI_NUMERICHOST); ask("1.1.1.1", "nosuchservice", 0, SOCK_STREAM, 0); ask("1.1.1.1", "http", 0, SOCK_STREAM, AI_NUMERICSERV); ask(0, 0, 0, 0, 0); ask("only4.test", 0, AF_INET6, SOCK_STREAM, AI_V4MAPPED);
  struct hostent *h = gethostbyname("alias.test"); printf("%s", h ? h->h_name : "none"); if (h) for (char **a = h->h_addr_list; *a; a++) printf(" %s", inet_ntoa(*(struct in_addr *)*a)); h = gethostbyname("none.test"); printf(" %d %d\n", h == 0, h_errno); struct in_addr ia = {inet_addr("10.9.8.7")}; h = gethostbyaddr(&ia, 4, AF_INET); printf("%s\n", h ? h->h_name : "none"); ia.s_addr = inet_addr("10.0.0.1"); h = gethostbyaddr(&ia, 4, AF_INET); printf("%s\n", h ? h->h_name : "none");
  unsigned char ans[4096]; int an = res_query("both.test", ns_c_in, ns_t_a, ans, 4096); ns_msg nm; printf("%d %d", an > 0, ns_initparse(ans, an, &nm)); for (int i = 0; i < ns_msg_count(nm, ns_s_an); i++) { ns_rr rr; ns_parserr(&nm, ns_s_an, i, &rr); printf(" %s %d %d", ns_rr_name(rr), ns_rr_type(rr), ns_rr_rdlen(rr)); } puts("");
  /* questions of any length: those over 512 bytes go over TCP. Behind the question stands what no server asks about */
  static unsigned char q[70000], big[70000]; static const int len[] = {0, 100, 500, 512, 513, 530, 531, 532, 533, 600, 1000, 1231, 1232, 1233, 4000, 30000, 65000}, room[] = {512, 4096, 65536};
  for (int k = 0; k < 3; k++) for (int i = 0; i < 17; i++) for (int j = 0; j < 3; j++) { memset(q, 0, sizeof q); int m = res_mkquery(ns_o_query, k == 0 ? "one.test" : k == 1 ? "trunc.test" : "wide.test", ns_c_in, ns_t_a, 0, 0, 0, q, sizeof q); if (m < len[i]) m = len[i]; memset(big, 7, sizeof big); int r = res_send(q, m, big, room[j]); int past = 0; for (int x = room[j]; x < 70000; x++) past += big[x] != 7; printf("send %d %d %d: %d %d %d\n", k, m, room[j], r > 12, r > 12 ? big[3] & 15 : -1, past); if (k < 2) printf("%d\n", r); fflush(stdout); }
  ask("other.test", 0, AF_INET, SOCK_STREAM, 0); int r = res_query("other.test", ns_c_in, ns_t_a, ans, 4096); printf("other %d\n", r > 0 ? ans[r - 1] : r); r = res_query("wide.test", ns_c_in, ns_t_a, big, 65536); printf("wide %d\n", r > 0);
}
