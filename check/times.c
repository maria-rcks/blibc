/* Dates and zones: every conversion there and back, over all of history the zone files know. */
#define _GNU_SOURCE
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
static unsigned long long s;
static unsigned long long r64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s * 0x2545f4914f6cdd1dull; }
static unsigned rnd(unsigned n) { return (r64() >> 33) % n; }
static const char *zones[] = {"UTC", "Europe/Berlin", "America/New_York", "Asia/Kolkata", "Australia/Lord_Howe", "America/Sao_Paulo", "Africa/Casablanca", "Pacific/Apia", "Asia/Tehran", "Europe/Dublin", "EST5EDT", "CET-1CEST,M3.5.0,M10.5.0/3", "<-03>3", "<+1030>-10:30<+11>-11,M10.1.0,M4.1.0", "NZST-12NZDT,M9.5.0,M4.1.0/3", "XXX3", "JST-9", ":America/St_Johns", "No/Where", "", "AAA-1BBB,J60/2,J300/2", "AAA5BBB,59/0,299", "America/Santiago", "Asia/Gaza", "Antarctica/Troll"};
static void show(struct tm *t) { printf("%d-%d-%d %d:%d:%d %d %d %d %ld %s", t->tm_year, t->tm_mon, t->tm_mday, t->tm_hour, t->tm_min, t->tm_sec, t->tm_wday, t->tm_yday, t->tm_isdst, t->tm_gmtoff, t->tm_zone); }
int main(int c, char **v) {
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]); char b[600];
  for (long i = 0; i < n; i++) {
    const char *z = zones[rnd(sizeof zones / sizeof *zones)]; setenv("TZ", z, 1); if (!rnd(40)) unsetenv("TZ"), z = "-"; printf("%s ", z);
    time_t t = rnd(4) ? (time_t)(r64() % 4294967296ull) - (rnd(2) ? 2147483648ll : 0) : rnd(4) ? (time_t)(r64() % 40000000000ull) - 5000000000ll : (time_t)(r64() >> rnd(20)); if (t > 200000000000ll || t < -200000000000ll) setenv("TZ", z = "UTC", 1); /* glibc loses summer time in far years, and takes a rule's dates from 1970 in earlier ones */ if (strchr(z, ',') && t < 40000000) t = 40000000 - t; struct tm g, l; memset(&g, 0, sizeof g); memset(&l, 0, sizeof l);
    errno = 0; int ok = gmtime_r(&t, &g) != 0; printf("%lld %d %d ", (long long)t, ok, ok ? 0 : errno); if (!ok) { puts(""); continue; } show(&g); printf(" | "); struct tm *lp = localtime(&t); if (!lp) { puts("none"); continue; } l = *lp; show(&l);
    printf(" | %lld ", (long long)timegm(&g)); struct tm m = l; time_t back = mktime(&m); printf("%lld ", (long long)back);
    m = l; m.tm_mon += (int)rnd(50) - 25; m.tm_mday += (int)rnd(80) - 40; m.tm_hour += (int)rnd(60) - 30; m.tm_sec += (int)rnd(5000) - 2500; m.tm_isdst = -1; if (l.tm_year > 80 && l.tm_year < 130) { back = mktime(&m); printf("%lld ", (long long)back); show(&m); }
    static const char *fs[] = {"%a %A %b %B %c", "%C %d %D %e %F %g %G", "%H %I %j %k %l %m %M", "%p %P %r %R %S %T %u %U %V %w %W", "%x %X %y %Y %z %Z %%%n%t", "%_d|%-d|%05d|%^a|%#Z|%10Y|%_5H|%-I|%010F|%12A|%^B|%Ey|%Od|%+|%z|%5%|%3n|%s"};
    const char *f = fs[rnd(6)]; if (l.tm_year < -1899 || l.tm_year > 8000) f = "%d %H"; if (strstr(f, "%s") && (l.tm_year < 80 || l.tm_year > 130)) f = "%F"; size_t k = strftime(b, rnd(5) ? sizeof b : 1 + rnd(40), f, &l); printf(" | %zu %s | %s", k, k ? b : "", l.tm_year > -900 && l.tm_year < 8000 ? asctime_r(&l, b) : "\n");
  }
  for (unsigned i = 0; i < sizeof zones / sizeof *zones; i++) { setenv("TZ", zones[i], 1); tzset(); printf("%s: %s %s %ld %d\n", zones[i], tzname[0], tzname[1], timezone, daylight); }
  struct timespec a, d = {0, 20000000}; struct timespec e; clock_gettime(CLOCK_MONOTONIC, &a); nanosleep(&d, 0); clock_gettime(CLOCK_MONOTONIC, &e); long us = (e.tv_sec - a.tv_sec) * 1000000 + (e.tv_nsec - a.tv_nsec) / 1000; printf("%d %d\n", us >= 20000 && us < 2000000, llabs((long long)time(0) - 1790000000ll) < 100000000);
}
