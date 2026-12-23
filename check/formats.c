// wprintf and swprintf with random conversions, and printf with conversions, lengths and types of the program's own.
// usage: SEED ROUNDS FOLDER
#define _GNU_SOURCE
#include <errno.h>
#include <limits.h>
#include <locale.h>
#include <printf.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <wchar.h>
static uint64_t s; static unsigned rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull) >> 33; }
static int pick(int n) { return rnd() % n; }
typedef struct { double x, y; } Point;
static int bitQ, bitDD, typeP;
static int tell(FILE *f, const struct printf_info *i) { return fprintf(f, "{%c w%d p%d L%d h%d l%d #%d _%d -%d +%d '%d hh%d W%d u%x pad%c}", (int)i->spec, i->width, i->prec, i->is_long_double, i->is_short, i->is_long, i->alt, i->space, i->left, i->showsign, i->group, i->is_char, i->wide, i->user, (int)i->pad); }
static int point(FILE *f, const struct printf_info *i, const void *const *a) { const Point *p = *(const Point *const *)a[0]; int n = tell(f, i); return n + fprintf(f, "(%.*f, %.*f)", i->prec < 0 ? 2 : i->prec, p->x, i->prec < 0 ? 2 : i->prec, p->y); }
static int point_args(const struct printf_info *i, size_t n, int *t, int *z) { if (n > 0) t[0] = typeP, z[0] = sizeof(Point); return 1; }
static void point_va(void *m, va_list *ap) { *(Point *)m = va_arg(*ap, Point); }
static int two(FILE *f, const struct printf_info *i, const void *const *a) { int n = tell(f, i); return n + fprintf(f, "<%d|%s|%.3f|%.3Lf|%ld>", *(const int *)a[0], *(const char *const *)a[1], *(const double *)a[2], *(const long double *)a[3], *(const long *)a[4]); }
static int two_args(const struct printf_info *i, size_t n, int *t, int *z) { int k[] = {PA_INT, PA_STRING, PA_DOUBLE, PA_DOUBLE | PA_FLAG_LONG_DOUBLE, PA_INT | PA_FLAG_LONG}; for (int j = 0; j < 5 && j < n; j++) t[j] = k[j]; return 5; }
static int big(FILE *f, const struct printf_info *i, const void *const *a) { if (!(i->user & bitQ)) return -2; int n = tell(f, i); return n + fprintf(f, "Q%.4Lg", *(const long double *)a[0]); }
static int big_args(const struct printf_info *i, size_t n, int *t, int *z) { if (!(i->user & bitQ)) return -1; if (n) t[0] = PA_DOUBLE | PA_FLAG_LONG_DOUBLE; return 1; }
static void spec(char *f, const char *lengths[], int nl, const char *letters) { *f++ = '%'; for (int k = pick(3); k; k--) *f++ = "-+ #0'"[pick(5)]; if (pick(2)) f += sprintf(f, "%d", pick(30)); if (pick(2)) f += sprintf(f, ".%d", pick(12)); if (lengths) f += sprintf(f, "%s", lengths[pick(nl)]); *f++ = letters[pick(strlen(letters))]; *f = 0; }
static void widen(wchar_t *w, const char *c) { while ((*w++ = (unsigned char)*c++)); }
int main(int c, char **v) {
  chdir(v[3]); s = atoi(v[1]) * 7919 + 17; int n = atoi(v[2]); char f[200], g[300], b[4000]; wchar_t wf[300], w[4000]; setlocale(LC_ALL, atoi(v[1]) % 2 ? "C.UTF-8" : "C"); int utf = atoi(v[1]) % 2;
  const char *whole[] = {"", "h", "hh", "l", "ll", "z", "j", "t"}, *real[] = {"", "l"}, *Q[] = {"", "Q", "L", "l"}; FILE *out = tmpfile();
  for (int i = 0; i < n; i++) { long x = (long)((uint64_t)rnd() << 33 ^ rnd()) >> pick(64); double d = (rnd() - 1e9) / (1 + rnd() % 100000); size_t room = pick(5) ? 4000 : pick(40); int r, k = pick(8); wmemset(w, 'x', 50); errno = 0;
    if (k < 3) spec(f, whole, 8, "diouxX"); else if (k < 5) spec(f, real, 2, "aAeEfFgG"); else spec(f, real, 2, "sc"); if (k >= 5 && strchr(f, '#')) *strchr(f, '#') = '-'; snprintf(g, sizeof g, "a%s|%%%%", f); widen(wf, g); if (pick(2) && utf) wf[0] = 0x20ac;
    if (k < 3) r = swprintf(w, room, wf, x); else if (k < 5) r = swprintf(w, room, wf, d); else { int c0 = f[strlen(f) - 1] == 'c', l = f[strlen(f) - 2] == 'l'; const char *t[] = {"", "abc", "hello world", 0, utf ? "\xc3\xa9t\xc3\xa9 \xe2\x82\xac" : "xyz"}; const wchar_t *u[] = {L"", L"wide", L"a longer text", 0, utf ? L"\u20ac\u00e9" : L"w"}; int q = pick(5); if (c0) r = l ? swprintf(w, room, wf, (wint_t)(utf ? 0x20ac : 'q')) : swprintf(w, room, wf, 'a' + pick(26)); else r = l ? swprintf(w, room, wf, u[q]) : swprintf(w, room, wf, t[q]); }
    int e = errno; printf("%s %zu: %d %d", g, room, r, r < 0 ? e : 0); if (room) for (int j = 0; w[j] && j < 300; j++) if (w[j] > 126) printf("<%x>", w[j]); else putchar(w[j]); puts(""); }
  wchar_t z[100]; int at = 0; printf("%d ", swprintf(z, 100, L"%2$d %1$s %3$.2f%4$n", "one", 2, 3.0, &at)); printf("%ls %d %d\n", z, at, swprintf(z, 100, L"%*.*f|%-*d", 9, 2, 3.14159, -6, 42)); printf("%ls\n", z); errno = 2; swprintf(z, 100, L"%m %5lc", L'x'); printf("%ls\n", z);
  FILE *h = fopen("w", "w+"); int r = fwprintf(h, L"%ls %d %s\n", utf ? L"\u00e9" : L"e", 7, "seven"); printf("%d %d ", r, fwide(h, 0) > 0); rewind(h); while ((r = fgetwc(h)) != WEOF) printf("%x ", r); puts(""); fclose(h);
  // the program's own
  bitQ = register_printf_modifier(L"Q"); bitDD = register_printf_modifier(L"DD"); typeP = register_printf_type(point_va); printf("%d %d %d ", bitQ, bitDD, typeP); r = register_printf_modifier(L""); printf("%d\n", r);
  printf("%d %d %d\n", register_printf_specifier('P', point, point_args), register_printf_specifier('T', two, two_args), register_printf_specifier(300, two, two_args)); for (const char *q = "aAeEfFgG"; *q; q++) register_printf_specifier(*q, big, big_args);
  Point pt = {1.5, -2.25}; const char *own[] = {"", "h", "hh", "l", "ll", "z", "L", "j", "t", "DD", "Q"};
  for (int i = 0; i < n; i++) { size_t room = pick(5) ? 4000 : pick(60); int r; errno = 9; switch (pick(5)) {
      case 0: spec(f, own, 11, "P"); sprintf(g, "<%s> %%d", f); r = snprintf(b, room, g, pt, 5); break;
      case 1: spec(f, own, 11, "T"); sprintf(g, "%s %%s %%m", f); r = snprintf(b, room, g, 7, "str", 2.5, 3.5L, 1l << 40, "end"); break;
      case 2: spec(f, Q, 2, "aAeEfFgG"); sprintf(g, "%%d %s %%c", f); r = strchr(f, 'Q') ? snprintf(b, room, g, 1, 12345.678L, 'c') : snprintf(b, room, g, 1, 12345.678, 'c'); break;
      case 3: r = snprintf(b, room, strcpy(g, pick(2) ? "%*.*P|%-*d" : "%0*.*P|%+*d"), pick(20) - 10, pick(9) - 3, pt, 5, 42); break;
      default: spec(f, whole, 8, "diouxX"); sprintf(g, "x%s%%%%%%5s", f); r = snprintf(b, room, g, (long)rnd() << pick(30), "ab"); }
    printf("%s %zu: %d %s\n", g, room, r, room ? b : ""); }
  printf("%2$s %1$d\n", 4, "four"); fprintf(stdout, "%P %d\n", pt, 3); register_printf_specifier('P', 0, 0); char *as; r = asprintf(&as, "%T;", 1, "a", 1.0, 2.0L, 3l); printf("%d %s\n", r, as);
}
