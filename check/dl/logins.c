/* Who is logged in: every record that login, logout, logwtmp, pututline and their kind write, byte by byte, with the files there and
   without them. Run as root in a container: it empties /var/run/utmp and /var/log/wtmp. */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <sys/wait.h>
#include <unistd.h>
#include <pty.h>
#include <utmp.h>
#include <utmpx.h>
static int none; static int e_(int e) { return none ? e : 0; }
static void dump(const char *f) { struct utmp u; int fd = open(f, O_RDONLY); if (fd < 0) { printf("  %s: none\n", f); return; } while (read(fd, &u, sizeof u) == sizeof u) { printf("  %s: type %d pid %s line <%.32s> id <%.4s> user <%.32s> host <%.256s> exit %d %d session %d time %s usec %s addr %x %x rest", f + 9, u.ut_type, u.ut_pid == getpid() ? "me" : u.ut_pid ? "other" : "0", u.ut_line, u.ut_id, u.ut_user, u.ut_host, u.ut_exit.e_termination, u.ut_exit.e_exit, u.ut_session, u.ut_tv.tv_sec > 1700000000 ? "now" : u.ut_tv.tv_sec ? "set" : "0", u.ut_tv.tv_usec ? "set" : "0", u.ut_addr_v6[0], u.ut_addr_v6[3]); unsigned n = 0; for (int i = 0; i < 20; i++) n += (unsigned char)u.__glibc_reserved[i]; for (int i = strnlen(u.ut_line, 32); i < 32; i++) n += (unsigned char)u.ut_line[i]; for (int i = strnlen(u.ut_host, 256); i < 256; i++) n += (unsigned char)u.ut_host[i]; for (int i = strnlen(u.ut_user, 32); i < 32; i++) n += (unsigned char)u.ut_user[i]; printf(" %u\n", n); } off_t z = lseek(fd, 0, SEEK_END); printf("  %s: %ld bytes\n", f, (long)z); close(fd); }
static void both(const char *w) { printf("%s\n", w); dump("/var/run/utmp"); dump("/var/log/wtmp"); fflush(stdout); }
/* calls in any order, with what each gave and what the file then held in one line for each round: a program may also change the record it was given */
static unsigned long long s; static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s >> 11) % n; }
static void any(int rounds) {
  for (int k = 0; k < rounds; k++) { s = k * 0x9e3779b97f4a7c15ull + 5; close(open("/tmp/logins", O_CREAT | O_TRUNC | O_RDWR, 0644)); utmpxname("/tmp/logins"); setutxent(); struct utmpx *had = 0; printf("any %d:", k);
    for (int i = 0; i < 40; i++) { struct utmpx u, *e = 0; memset(&u, 0, sizeof u); u.ut_type = rnd(4) ? 7 + rnd(2) : rnd(10); if (rnd(5)) u.ut_id[0] = 'a' + rnd(3); u.ut_line[0] = 'x' + rnd(3); u.ut_pid = i; int o = rnd(9), w = rnd(6); if (had && !w) memset(had, 0, sizeof *had); if (had && w == 1) { had->ut_id[0] = 'a' + rnd(3); had->ut_type = 7 + rnd(2); }
      errno = 0; if (o < 4) e = pututxline(o == 3 && had ? had : &u); else if (o == 4) e = getutxent(); else if (o == 5) e = getutxid(&u); else if (o == 6) e = getutxline(&u); else { setutxent(); if (o == 8) while (getutxent()); } int er = o < 7 && !e ? errno : 0; if (e && o > 3) had = e; if (!rnd(60)) endutxent(); if (!rnd(50)) { static char zero[384]; int f = open("/tmp/logins", O_WRONLY | O_APPEND); write(f, zero, 1 + rnd(383)); close(f); }
      printf(" %d=", o); if (e) printf("%d/%d", e->ut_type, e->ut_pid); else printf("e%d", er); struct utmpx r; int f = open("/tmp/logins", O_RDONLY); unsigned h = 0; while (read(f, &r, sizeof r) == sizeof r) h = h * 31 + r.ut_pid * 7 + r.ut_type + 1; close(f); printf(",%x", h); }
    puts(""); endutxent(); } }
int main(int c, char **v) { none = c > 1 && !strcmp(v[1], "none"); unlink("/var/run/utmp"); unlink("/var/log/wtmp"); if (!none) { close(open("/var/run/utmp", O_CREAT | O_RDWR, 0664)); close(open("/var/log/wtmp", O_CREAT | O_RDWR, 0664)); }
  struct utmp u; memset(&u, 0, sizeof u); strcpy(u.ut_user, "maja"); strcpy(u.ut_host, "somewhere.test"); u.ut_time = 5; u.ut_addr_v6[0] = 0x0100007f; strcpy(u.ut_id, "zz"); strcpy(u.ut_line, "wrong"); u.ut_type = DEAD_PROCESS; u.ut_pid = 77; u.ut_session = 9;
  logwtmp("pts/7", "maja", "host.test"); printf("errno %d\n", e_(errno)); both("logwtmp"); logwtmp("pts/7", "", ""); both("logwtmp empty");
  char l[400]; memset(l, 'L', 399); l[399] = 0; logwtmp(l, l, l); both("logwtmp long");
  int n = open("/dev/null", O_RDWR), o, e;
  int m, s; char name[64]; openpty(&m, &s, name, 0, 0); dup2(s, 0); errno = 0; login(&u); printf("login: errno %d\n", e_(errno)); both("login"); strcpy(u.ut_user, "otto"); login(&u); both("login again"); u.ut_id[0] = 'y'; login(&u); both("login other id");
  dup2(n, 0); fflush(stdout); o = dup(1); dup2(s, 1); login(&u); dup2(o, 1); both("login tty on 1");
  char *line = name + 5; errno = 0; int r = logout(line); printf("logout %d errno %d\n", r, e_(errno)); both("logout"); errno = 0; r = logout(line); printf("logout again %d errno %d\n", r, r ? 0 : errno); errno = 0; r = logout("nowhere"); printf("logout nowhere %d errno %d\n", r, errno);
  u.ut_type = USER_PROCESS; strcpy(u.ut_id, "q1"); strcpy(u.ut_line, "pts/3"); setutent(); printf("pututline %d\n", pututline(&u) != 0); strcpy(u.ut_line, "pts/4"); pututline(&u); endutent(); both("pututline same id"); memset(u.ut_id, 0, 4); pututline(&u); pututline(&u); both("no id"); u.ut_type = BOOT_TIME; pututline(&u); strcpy(u.ut_user, "reboot"); pututline(&u); both("boot"); u.ut_type = EMPTY; errno = 0; printf("empty %d errno %d\n", pututline(&u) != 0, errno); endutent();
  /* what the current record is after it was written over */
  strcpy(u.ut_id, "r1"); u.ut_type = USER_PROCESS; strcpy(u.ut_line, "pts/8"); setutent(); pututline(&u); setutent(); strcpy(u.ut_id, "r1"); strcpy(u.ut_line, "pts/9"); pututline(&u); memset(u.ut_id, 0, 4); strcpy(u.ut_line, "pts/8"); pututline(&u); strcpy(u.ut_id, "r1"); strcpy(u.ut_line, "pts/7"); pututline(&u); endutent(); both("written over");
  setutent(); int k = 0; while (getutent()) k++; printf("records %d\n", k); strcpy(u.ut_line, "pts/4"); setutent(); printf("getutline %d\n", getutline(&u) != 0); struct utmp r1, *rp; setutent(); printf("getutent_r %d %d\n", getutent_r(&r1, &rp), rp == &r1); u.ut_type = USER_PROCESS; setutent(); printf("getutid_r %d\n", getutid_r(&u, &r1, &rp)); setutent(); printf("getutline_r %d\n", getutline_r(&u, &r1, &rp));
  /* a record cut short at the end */ endutent(); int f = open("/var/run/utmp", O_WRONLY | O_APPEND); write(f, "abc", 3); close(f); f = open("/var/log/wtmp", O_WRONLY | O_APPEND); write(f, "abc", 3); close(f); u.ut_id[0] = 'w'; pututline(&u); updwtmp("/var/log/wtmp", &u); both("cut short"); updwtmp("/nowhere/x", &u);
  /* eight at once: no record may get lost, or lie in another */
  endutent(); fflush(stdout); if (!none) { truncate("/var/run/utmp", 0); truncate("/var/log/wtmp", 0); for (int p = 0; p < 8; p++) if (!fork()) { for (int i = 0; i < 40; i++) { char q[8]; sprintf(q, "%c%02d", 'a' + p, i % 20); strcpy(u.ut_id, q); u.ut_type = USER_PROCESS; setutent(); pututline(&u); logwtmp(q, "maja", "x"); } _exit(0); } while (wait(0) > 0); int n1 = 0, n2 = 0, odd = 0; struct utmp w; int f = open("/var/run/utmp", O_RDONLY); while (read(f, &w, sizeof w) == sizeof w) { n1++; odd += w.ut_type != 7 || w.ut_id[0] < 'a' || w.ut_id[0] > 'h'; } close(f); f = open("/var/log/wtmp", O_RDONLY); while (read(f, &w, sizeof w) == sizeof w) { n2++; odd += w.ut_type != 7 || strcmp(w.ut_user, "maja"); } printf("eight at once: %d sessions, %d logins, %d odd\n", n1, n2, odd); }
  if (!none) any(150);
  puts("end"); return 0; }
