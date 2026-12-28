/* Reading by format, options, shell patterns, wide characters, names and lists: random cases. */
#define _GNU_SOURCE
#include <errno.h>
#include <fnmatch.h>
#include <getopt.h>
#include <glob.h>
#include <grp.h>
#include <libgen.h>
#include <locale.h>
#include <mntent.h>
#include <pwd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>
#include <wchar.h>
#include <wctype.h>
#undef basename
extern char *basename(const char *);
static unsigned long long s; static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull >> 33) % n; }
static char *pick(char *b, const char *from, int n) { int l = strlen(from), k = rnd(n); for (int i = 0; i < k; i++) b[i] = from[rnd(l)]; b[k] = 0; return b; }
static char *words(char *b, const char **w, int nw, int n) { *b = 0; int k = rnd(n); while (k--) strcat(b, w[rnd(nw)]); return b; }
#define W(b, n, ...) words(b, (const char *[]){__VA_ARGS__}, sizeof((const char *[]){__VA_ARGS__}) / sizeof(char *), n)
static void suffixes(void) {
  printf("escaped members %d %d %d %d %d %d\n",
    fnmatch("[a-z\\0][é]?", "aé", 0), fnmatch("[\\0a-z][é]?", "0é", 0),
    fnmatch("[a-z\\0][é]?", "0\xc3x", 0), fnmatch("[a-z\\0][é]?", "0é\xff", 0),
    fnmatch("[0-9\\x][é]?", "Xé", FNM_CASEFOLD), fnmatch("[a-z\\0][é]?", "\\éx", FNM_NOESCAPE));
  printf("plus literals %d %d %d %d %d %d\n",
    fnmatch("[0-9+][é]?", "+\xc3x", 0), fnmatch("[+0-9][é]?", "1\xc3x", FNM_EXTMATCH),
    fnmatch("[0-9+][é]?", "+é\xff", 0), fnmatch("[é]?[+0-9]", "\xc3\xff+", 0),
    fnmatch("[!0-9+][é]?", "+\xc3x", 0), fnmatch("[0-9+][é]?", "+éx", 0));
  printf("letter literals %d %d %d %d %d %d\n",
    fnmatch("[0-9x][é]?", "x\xc3" "a", 0), fnmatch("[x0-9][é]?", "1\xc3" "a", 0),
    fnmatch("[0-9x][é]?", "xé\xff", 0), fnmatch("[é]?[x0-9]", "\xc3\xffx", 0),
    fnmatch("[a-fX][é]?", "x\xc3" "a", FNM_CASEFOLD), fnmatch("[0-9x][é]?", "xéa", 0));
  printf("digit literals %d %d %d %d %d %d\n",
    fnmatch("[a-z0][é]?", "0\xc3" "x", 0), fnmatch("[0a-z][é]?", "a\xc3" "x", 0),
    fnmatch("[a-z0][é]?", "0é\xff", 0), fnmatch("[é]?[0a-z]", "\xc3\xff" "0", 0),
    fnmatch("[a-z00-9][é]?", "1\xa9\xff", 0), fnmatch("[a-z0][é]?", "0éx", 0));
  printf("hyphen ranges %d %d %d %d %d %d\n",
    fnmatch("[a-z-][é]?", "-\xc3" "x", 0), fnmatch("[-a-z][é]?", "a\xc3" "x", 0),
    fnmatch("[a-z-][é]?", "aé\xff", 0), fnmatch("[!-a-z][é]?", "-\xc3" "x", 0),
    fnmatch("[é]?[-0-9]", "\xc3\xff-", 0), fnmatch("[-a-z][é]?", "-éx", 0));
  printf("dot ranges %d %d %d %d %d %d\n",
    fnmatch("[a-z.][é]?", ".\xc3" "x", 0), fnmatch("[a-z.][é]?", ".\xc3" "x", FNM_PERIOD),
    fnmatch("[._a-z][é]?", "_\xc3" "x", 0), fnmatch("[a-z.][é]?", "aé\xff", 0),
    fnmatch("[é]?[.0-9]", "\xc3\xff.", 0), fnmatch("[a-z.][é]?", ".éx", 0));
  printf("underscore ranges %d %d %d %d %d %d\n",
    fnmatch("[a-z_][é]?", "a\xc3" "x", 0), fnmatch("[a-z_][é]?", "_é\xff", 0),
    fnmatch("[_0-9][é]?", "_\xc3" "x", 0), fnmatch("[é]?[_0-9]", "\xc3\xff" "1", 0),
    fnmatch("[a-z_0-9][é]?", "1\xa9\xff", 0), fnmatch("[a-z_][é]?", "_éx", 0));
  printf("escaped bracket %d %d %d\n", fnmatch("[\\[:é]?", "é", 0),
    fnmatch("[\\[.é]?", "é", 0), fnmatch("[\\[=é]?", "é", 0));
  printf("escaped hyphen %d %d %d\n", fnmatch("[é\\-a]?", "é", 0),
    fnmatch("[é\\-a]?", "-a", 0), fnmatch("[é\\-a]?", "-a", FNM_NOESCAPE));
  const char *patterns[] = {"*.c", "a*.c", "**.c", "*.test.c", "*a*.c", "*.?", "*.[ch]", "*\\*", "*é",
    "[a]??", "??[a]", "[!a]?", "?[!a]", "\\[??", "??\\[",
    "[a]?", "[a]???", "???[a]", "\\[???", "???\\[",
    "é[a]??", "??[a]é", "[a]é??", "??é[a]", "é[!a]?", "?[!a]é", "é\\[??",
    "[[:alpha:]]??", "??[[:alpha:]]", "[x[:alpha:]]??", "[a]??[[:digit:]]", "[![:alpha:]]?",
    "[[:upper:]]??.o", "[[:lower:]]??.o", "é[[:alpha:]]??", "é[[:alpha:]]???",
    "[a]?\xff", "[a]??\xff", "[a-z]??\\\xff", "\xff[a]??", "é[a]\xff?", "é[a]\xff??",
    "[é]?", "?[é]", "[é]??", "??[é]", "[!é]?", "[aé]?", "[\\é]?", "[猫]??",
    "[-é]?", "[é-]?", "?[-é]", "?[é-]", "[!-é]?", "[^é-]?", "[é\\-]?",
    "[[é]?", "[é[]?", "?[[é]", "[![é]?", "[\\[é]?", "[!\\[é]?",
    "[a-z][é]?", "[é]?[a-z]", "[a-z]?[é]", "[!a-z][é]?", "[a-z][!é]?",
    "[A-Z][\\é]?", "[é]?[0-9]", "[a-z]/[é]?",
    "[a-z0-9][é]?", "[é]?[0-9a-z]", "[!a-z0-9][é]?", "[A-Za-z0-9][é]?",
    "[a-fx-z][é]?", "[a-z0-9]/[é]?",
    "[a-z0][é]?", "[0a-z][é]?", "[é]?[0a-z]", "[!a-z0][é]?", "[a-z0]/[é]?", 0};
  const char *names[] = {"", "c", ".c", ".a.c", "a.c", "a.c.c", "a.c~", "a.C", "a.c/x", "sub/a.c", "é.c", "café", "a*",
    "é", "aé", "éa", "[é", "é[", "a/\x80", "a\xff", "a\xff" "é", "é\xff" "a", "[\xff" "é", "é\xff[",
    "éaé", "éé", "aéé", "ééa", "é[é", "éaa", "aé1", "aé.o", "Aé.o", "aé/dir", "éa/file",
    "éa\xff" "é", "éaé\xff", "éa\xff" "é/dir",
    "aé\xff", "aé\xff/dir", "Aé\xff", "aé\\\xff", "\xff" "aé",
    "ê", "Ω", "猫", "\xc3" "a", "a\xa9", "é\xff", "-é", "é-", "-a", "a-", "-\xff", "\xff-",
    "[a", "a[", "\\a", "[\xff", "\xff[",
    "a/é", "é1", "a\xc3" "x", "\xc3\xff" "a", "é\xff" "z", "1é", "mé", "zé", 0};
  int flags[] = {0, FNM_PERIOD, FNM_NOESCAPE, FNM_PATHNAME, FNM_LEADING_DIR, FNM_CASEFOLD, FNM_EXTMATCH, FNM_EXTMATCH | FNM_LEADING_DIR};
  for (int p = 0; patterns[p]; p++) for (int n = 0; names[n]; n++) {
    printf("suffix {%s}{%s}", patterns[p], names[n]);
    for (size_t f = 0; f < sizeof flags / sizeof *flags; f++) printf(" %d", fnmatch(patterns[p], names[n], flags[f]));
    puts("");
  }
}
static void path_groups(void) {
  const char *patterns[] = {"@(/)", "@(src/*.c|lib/*.h)", "@(src/)*.c", "@(src/).*.c",
    "?(src/)one.c", "+(src/)one.c", "*(src/)one.c", "@(*)",
    "!(src)", "!(src\\/one.c)", "!(src/*.c)", "!(src/one.c|lib/a.h)", "!(*)",
    "!(src).c", "!(src/one).c", "!(src)/one.c", "!(src/*).c", "!(src)\\.c", "!(src)*", "!(src)?",
    "!(src)[ch]", "!(src)/*.c", "!(src)?one.c", "!(src)*.c", "src/*.c", "*.c",
    "!(b)??", "a/?", "a/??", "a/???", "a/????", 0};
  const char *names[] = {"/", "one.c", "src/one.c", "lib/a.h", "src/.one.c", "src/sub/one.c", "src/src/one.c",
    "a/é", "a/K", "a/🌼", "a/éé", "a/\x80", "a/\xe2\x82", "a/\xff" "é", 0};
  for (int p = 0; patterns[p]; p++) for (int n = 0; names[n]; n++) {
    int f = FNM_EXTMATCH | FNM_PATHNAME;
    printf("path {%s}{%s} %d %d\n", patterns[p], names[n], fnmatch(patterns[p], names[n], f), fnmatch(patterns[p], names[n], f | FNM_PERIOD));
  }
}
static void set_groups(void) {
  const char *patterns[] = {"@([a|b]|c)", "@([)]|x)", "@([(]|x)", "@(@([a|b]|c)|x)",
    "@([!|]|x)", "@([a|b]|x)/*", "@(src/@([a|b]|x).c|lib/*.h)", 0};
  const char *names[] = {"", "a", "|", "b", "c", "x", "(", ")", "[a", "b]", ".", "/",
    "a/x", "a/.hidden", "a/sub/x", "src/|.c", "src/b.c", "lib/x.h", 0};
  for (int p = 0; patterns[p]; p++) for (int n = 0; names[n]; n++) {
    int f = FNM_EXTMATCH;
    printf("set {%s}{%s} %d %d\n", patterns[p], names[n], fnmatch(patterns[p], names[n], f), fnmatch(patterns[p], names[n], f | FNM_PATHNAME | FNM_PERIOD));
  }
}
static void raw_groups(void) {
  const char *patterns[] = {"@(a\\|b)", "@(a\\)z", "@([\\]|b]|x)", "@(@(a\\|b)|x)",
    "@(a\\|b)/*", "!(a\\|b)", "!(a\\/x)", "a\\|b", "a\\)z", "[\\]", 0};
  const char *names[] = {"", "a\\", "b", "x", "a\\|b", "a\\z", "a)z", "\\", "b]", "]",
    "b/x", "b/.x", "b/x/y", "a\\/x", 0};
  for (int p = 0; patterns[p]; p++) for (int n = 0; names[n]; n++) {
    int f = FNM_EXTMATCH | FNM_NOESCAPE;
    printf("raw {%s}{%s} %d %d\n", patterns[p], names[n], fnmatch(patterns[p], names[n], f), fnmatch(patterns[p], names[n], f | FNM_PATHNAME | FNM_PERIOD));
  }
}
int main(int c, char **v) {
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]); char a[2000], b[2000], d[600]; dup2(1, 2); setvbuf(stdout, 0, _IOFBF, 65536); setvbuf(stderr, 0, _IONBF, 0);
  snprintf(d, 600, "%s/g", v[3]); mkdir(d, 0700); chdir(d); for (const char **f = (const char *[]){"a.c", "b.c", ".hid", "ab", "a b", "x[1]", "z{y}", "A.c", 0}; *f; f++) fclose(fopen(*f, "w")); mkdir("dir", 0700); mkdir("dir/sub", 0700); fclose(fopen("dir/a.c", "w")); fclose(fopen("dir/sub/k.c", "w")); symlink("dir", "lnk"); symlink("nowhere", "dead"); symlink("../dir/sub", "dir/up");
  suffixes();
  path_groups();
  set_groups();
  raw_groups();
  for (long i = 0; i < n; i++) {
    if (i == n / 2) { printf("%s\n", setlocale(LC_ALL, "C.UTF-8")); suffixes(); path_groups(); set_groups(); raw_groups(); }
    /* scanf */
    static const char *conv[] = {"%d", "%i", "%u", "%x", "%o", "%5d", "%3x", "%hd", "%hhd", "%ld", "%lld", "%*d", "%2i", "%s", "%4s", "%c", "%3c", "%[a-f]", "%5[^,]", "%[]x]", "%*[0-9]", "%n", "%%", " ", ",", "x", "%f", "%lf", "%6lf", "%Lf", "%p"}; char f[60] = ""; int nc = 1 + rnd(4), kinds[5]; for (int k = 0; k < nc; k++) { kinds[k] = rnd(31); strcat(f, conv[kinds[k]]); }
    W(a, 8, "12", "-7", "+", "0x", "0x1F", "0", "077", " ", "  ", "\t", "\n", ",", "abc", "def", "x", "]", "%", "1.5", "1e5", "-.25e-3", "inf", "nan", ".", "e", "99999999999", "18446744073709551616", "0b11", "(nil)", "8"); union { long long l; double d; long double L; char s[2000]; } o[5]; memset(o, 0, sizeof o); errno = 0; int r = sscanf(a, f, &o[0], &o[1], &o[2], &o[3], &o[4]); printf("%d {%s}{%s}", r, f, a); for (int k = 0; k < 5; k++) { printf(" "); for (int j = 0; j < 12; j++) printf("%02x", (unsigned char)o[k].s[j]); } puts("");
    /* options */
    char *av[9] = {"prog"}, store[8][20]; int ac = 1 + rnd(7); for (int k = 1; k < ac; k++) { static const char *w[] = {"-a", "-b", "-bval", "-ab", "-c", "-cx", "--", "-", "word", "other", "--alpha", "--al", "--beta=1", "--beta", "--bet", "--gamma", "--gam=2", "--delta=x", "--nope", "-z", "-abx", "--be", "-alpha", "-W"}; av[k] = strcpy(store[k], w[rnd(24)]); } av[ac] = 0; int flagv = 0, idx; struct option lo[] = {{"alpha", 0, 0, 'a'}, {"beta", 1, 0, 'b'}, {"gamma", 2, 0, 1000}, {"delta", 0, &flagv, 5}, {"bet2", 0, 0, 7}, {0}}; static const char *os[] = {"ab:c::", "+ab:c::", "-ab:c::", ":ab:c::", "abc"}; const char *op = os[rnd(5)]; int kind = atoi(v[1]) % 3; optind = 0; int q, guard = 0; printf("opt %s %d:", op, kind); while (guard++ < 20) { idx = -1; q = kind == 0 ? getopt(ac, av, op) : kind == 1 ? getopt_long(ac, av, op, lo, &idx) : getopt_long_only(ac, av, op, lo, &idx); if (q == -1) break; printf(" %d[%s]%d,%d", q, optarg ? optarg : "-", optind, q == '?' || q == ':' ? optopt : idx); fflush(stdout); } fflush(stdout); printf(" |%d", optind); for (int k = 1; k < ac; k++) printf(" %s", av[k]); puts("");
    /* patterns */
    W(a, 7, "*", "?", "[a-c]", "[!a]", "[^a-b]", "a", "b", "c", ".", "/", "\\*", "\\", "[", "]", "[[:alpha:]]", "[[:digit:]x]", "[]-a]", "\xc3\xa9", "[\xc3\xa0-\xc3\xaf]", "+(a|b)", "!(a)", "@(ab|c*)", "?(b)", "*(ab)", "A", "[--0]"); W(b, 7, "a", "b", "c", "ab", "/", ".", "*", "\\", "x", "[", "]", "1", "\xc3\xa9", "A", "-"); int fl = 0; for (int k = 0; k < 6; k++) if (!rnd(3)) fl |= 1 << k; if (strstr(a, "!(")) fl &= ~FNM_PATHNAME; /* there glibc lets !() take a slash at the end, and only there */ printf("fn {%s}{%s}%d=", a, b, fl); fflush(stdout); printf("%d\n", fnmatch(a, b, fl)); fflush(stdout);
    if (!rnd(6)) { W(a, 5, "*", "?", "[a-c]", "a", ".c", "*.c", "dir", "/", "*/", "lnk", "dead", "{a,b}", "{a.c,dir/*}", ".", "\\", "x[1]", "nofile", "..", "{", "}", ".*", "~"); glob_t g; memset(&g, 0, sizeof g); int gf = 0; for (int k = 0; k < 6; k++) if (!rnd(4)) gf |= (int[]){GLOB_MARK, GLOB_NOCHECK, GLOB_NOESCAPE, GLOB_PERIOD, GLOB_BRACE, GLOB_NOMAGIC}[k]; if (!strstr(a, "..") && !strstr(a, "//") && !strstr(a, "}}") && !((gf & GLOB_MARK) && strchr(a, '/')) && !strstr(a, "/{") && !strstr(a, "}/") && strcmp(a, "/") && !strstr(a, "\\/") && !((gf & (GLOB_NOCHECK | GLOB_NOMAGIC)) && strchr(a, '/'))) /* glibc drops slashes at the end */ { int e = glob(a, gf, 0, &g); printf("glob {%s}%x=%d", a, gf, e); if (!e) for (size_t k = 0; k < g.gl_pathc; k++) printf(" %s", g.gl_pathv[k]); puts(""); globfree(&g); } }
    pick(a, "ab01290.-", 9); pick(b, "ab01290.-", 9); int sv = strverscmp(a, b); printf("ver %s %s %d\n", a, b, (sv > 0) - (sv < 0));
    pick(a, "a/./", 12); strcpy(b, a); printf("%s: %s", a, dirname(a)); strcpy(a, b); printf(" %s %s\n", __xpg_basename(a), basename(b));
    if (!rnd(4)) { W(a, 6, "a.c", "dir", "/", "lnk", "..", ".", "sub", "up", "dead", "/tmp", "no"); char *rp = realpath(a, 0); printf("real %s %s %d\n", a, rp ? strrchr(rp, '/') : "none", rp ? 0 : errno); free(rp); }
    /* wide */
    W(a, 6, "a", "Z", "\xc3\xa9", "\xc3\x89", "\xe2\x82\xac", "\xf0\x9f\x98\x80", "\xff", "\xc3", "\xe2\x82", "\xed\xa0\x80", "\xe4\xb8\xad", "1", " ", "\xc0\x80"); wchar_t w[80]; mbstate_t ms = {0}; const char *mp = a; size_t wr = mbsrtowcs(w, &mp, 79, &ms); printf("wide %zd %zd %zu ", wr, mp ? mp - a : -1, mbstowcs(0, a, 0)); if (wr != -1) { for (size_t k = 0; k < wr; k++) printf("%x:%x:%x:%d:%d%d%d ", w[k], towupper(w[k]), towlower(w[k]), wcwidth(w[k]), !!iswalpha(w[k]), !!iswprint(w[k]), !!iswctype(w[k], wctype("punct"))); printf("%zu %d %ls|%.3ls|%lc", wcstombs(b, w, 2000), wcswidth(w, 80), w, w, w[0]); } puts("");
    wchar_t rc = rnd(rnd(2) ? 0x3000 : 0x20000); printf("%x %x %x %d %d\n", rc, towupper(rc), towlower(rc), wcwidth(rc), !!iswalnum(rc) * 1 + !!iswspace(rc) * 2 + !!iswupper(rc) * 4 + !!iswlower(rc) * 8 + !!iswcntrl(rc) * 16);
    /* dates */
    struct tm tm; memset(&tm, 0, sizeof tm); time_t t = rnd(2000000000); struct tm *g = gmtime(&t); static const char *tf[] = {"%Y-%m-%d %H:%M:%S", "%a, %d %b %Y %T %z", "%D %I:%M %p", "%j %Y", "%s", "%c", "%A %B %e %C%y", "%F%n%R"}; const char *tq = tf[rnd(8)]; strftime(a, 200, tq, g); if (!rnd(6)) a[rnd(strlen(a))] = 'x'; /* a year such as 201 has another weekday in glibc, and a wrong one */ if (strstr(a, " 201x") || strstr(a, " 20x")) continue; char *e = strptime(a, tq, &tm); printf("%s: %d %d-%d-%d %d:%d:%d %d %d\n", a, e ? (int)(e - a) : -1, e ? tm.tm_year : 0, e ? tm.tm_mon : 0, e ? tm.tm_mday : 0, e ? tm.tm_hour : 0, e ? tm.tm_min : 0, e ? tm.tm_sec : 0, e ? tm.tm_wday : 0, e ? tm.tm_yday : 0);
  }
  struct passwd *p; FILE *pf = fopen("/etc/passwd", "r"); while ((p = fgetpwent(pf))) printf("%s %d %d %s %s %s\n", p->pw_name, p->pw_uid, p->pw_gid, p->pw_gecos, p->pw_dir, p->pw_shell); fclose(pf); p = getpwnam("daemon"); printf("%d %s\n", p->pw_uid, getpwuid(0)->pw_name); printf("%d\n", getpwnam("nobodyhere") == 0); struct group *gr; pf = fopen("/etc/group", "r"); while ((gr = fgetgrent(pf))) { printf("%s %d", gr->gr_name, gr->gr_gid); for (char **m = gr->gr_mem; *m; m++) printf(" %s", *m); puts(""); } FILE *mf = setmntent("/proc/mounts", "r"); struct mntent *me; int mc = 0; while ((me = getmntent(mf))) mc++, printf("%s %s %s %d\n", me->mnt_dir, me->mnt_type, hasmntopt(me, "rw") ? "rw" : "ro", me->mnt_freq); endmntent(mf);
  char tn[] = "/tmp/abcXXXXXX"; int fd = mkstemp(tn); printf("%d %d\n", fd >= 0, strlen(tn) == 14 && strcmp(tn + 8, "XXXXXX") != 0); unlink(tn); FILE *tf = tmpfile(); fputs("5 x", tf); rewind(tf); int five; char x; printf("%d", fscanf(tf, "%d %c", &five, &x)); printf(" %d%c\n", five, x); puts(setlocale(LC_CTYPE, 0)); return 0;
}
