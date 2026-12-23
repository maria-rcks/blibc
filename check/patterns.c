/* Regular expressions, basic and extended, against random texts: verdict, match and every group. */
#include <locale.h>
#include <regex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long long s; static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull >> 33) % n; }
static const char *ea_(int i) { const char *ea[] = {"a", "b", "c", "a", "b", ".", "[ab]", "[^a]", "[a-c]", "[[:alpha:]]", "\\w", "\\W", "\\b", "\\<", "\\>", "^", "$", "x", " ", "\n", "\\.", "\xc3\xa9", getenv("RANGES") ? "[\xc3\xa0-\xc3\xaf]" : "[\xc3\xa9x]", "ab", "A", "\\s"}; return ea[i]; }
static const char *eq[] = {"*", "+", "?", "{2}", "{1,2}", "{0,1}", "{2,}", "{,2}", "*", "+"}, *bq[] = {"*", "\\+", "\\?", "\\{2\\}", "\\{1,2\\}", "\\{0,1\\}", "\\{2,\\}", "*", "*", "\\{0\\}"};
static char *gen(char *p, int ext, int depth) { int n = 1 + rnd(4); while (n--) { int k = rnd(12); if (k < 2 && depth < 3) { p = stpcpy(p, ext ? "(" : "\\("); p = gen(p, ext, depth + 1); if (!rnd(3)) { p = stpcpy(p, ext ? "|" : "\\|"); p = gen(p, ext, depth + 1); } p = stpcpy(p, ext ? ")" : "\\)"); } else if (k == 2 && !rnd(6)) p = stpcpy(p, "\\1"); else p = stpcpy(p, ea_(rnd(26))); if (!rnd(3)) p = stpcpy(p, ext ? eq[rnd(10)] : bq[rnd(10)]); } return p; }
static const char *show(const char *p) { static char b[4][5000]; static int k; char *o = b[k++ & 3], *r = o; for (; *p; p++) if (*p == '\n') *o++ = '~'; else *o++ = *p; *o = 0; return r; }
int main(int c, char **v) {
  long n = atol(v[2]); char p[4000], t[300], e[200]; static const char *ta[] = {"a", "b", "c", "a", "b", "ab", " ", "x", ".", "\n", "\xc3\xa9", "A", "_"}; static const char *junk[] = {"(", ")", "[", "]", "{", "}", "\\", "*", "+", "?", "|", "a", "b", "\\(", "\\)", "\\{", "\\}", "1", ",", "[[:", ":]", "^", "$", "[a", "-", "\\2", "."};
  for (long i = 0; i < n; i++) {
    s = (strtoull(v[1], 0, 10) * 1000003 + i) * 0x9e3779b97f4a7c15ull + 1; for (int k = 0; k < 9; k++) rnd(2);
    if (i == n / 2) setlocale(LC_ALL, "en_US.UTF-8");
    int ext = rnd(2), fl = (ext ? REG_EXTENDED : 0) | (rnd(5) ? 0 : REG_ICASE) | (rnd(5) ? 0 : REG_NEWLINE), bad = !rnd(6); if (bad) { *p = 0; int k = rnd(6); while (k--) strcat(p, junk[rnd(27)]); } else gen(p, ext, 0);
    regex_t r; int q = regcomp(&r, p, fl); regerror(q, &r, e, sizeof e); printf("%s%d{%s}=%s", bad ? "junk" : "re", fl, show(p), q ? e : ""); if (q) { puts(""); continue; } printf("%zu", r.re_nsub);
    for (int k = 0; k < 4; k++) { *t = 0; int l = rnd(9); while (l--) { int q = rnd(13); if (q == 9 && !(fl & REG_NEWLINE) && (strchr(p, '^') || strchr(p, '$'))) q = 0; strcat(t, ta[q]); } /* glibc's ^ and $ sometimes hold at a line's end without REG_NEWLINE */ regmatch_t m[6]; memset(m, 7, sizeof m); int ef = rnd(6) ? 0 : rnd(4); int x = regexec(&r, t, 6, m, ef); printf(" {%s}%d:%d", show(t), ef, x); if (!x) for (int g = 0; g < 6 && (g == 0 || getenv("GROUPS_TOO")); g++) printf(" %d-%d", m[g].rm_so, m[g].rm_eo); } puts(""); regfree(&r);
  }
}
