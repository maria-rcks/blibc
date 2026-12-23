/* Random work on streams: writes, reads, seeks, pushed-back bytes, every kind of buffer. */
#define _GNU_SOURCE
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
static unsigned long long s;
static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s * 0x2545f4914f6cdd1dull >> 33) % n; }
static unsigned sum(const char *p, size_t n) { unsigned h = 5381; while (n--) h = h * 33 + (unsigned char)*p++; return h; }
int main(int c, char **v) {
  s = strtoull(v[1], 0, 10) * 0x9e3779b97f4a7c15ull + 1; long n = atol(v[2]); char name[256]; snprintf(name, sizeof name, "%s/f%s", v[3], v[1]);
  static char b[70000], buf[9000]; static const char *modes[] = {"w+", "r+", "a+", "r", "a", "w", "re", "r+b"};
  FILE *f = fopen(name, "w"); fputs("one\ntwo\n\nfour", f); printf("%d\n", fclose(f)); printf("%d %d\n", fopen("/nonexistent/x", "r") == 0, errno); printf("%d %d\n", fopen(name, "q") == 0, errno);
  for (long i = 0; i < n; i++) {
    const char *m = modes[rnd(8)]; f = fopen(name, m); if (!f) { printf("open %s: %m\n", m); return 1; } printf("%s ", m);
    if (!rnd(3)) { int k = rnd(3); printf("buf%d %d ", k, setvbuf(f, rnd(2) ? buf : 0, k, 1 + rnd(9000))); }
    int ops = rnd(30), last = 0;
    while (ops--) {
      int o = rnd(14); size_t k = rnd(rnd(6) ? 200 : 40000);
      int w = o < 5, r = o >= 5 && o < 10; if ((w && last == 2) || (r && last == 1)) printf("s%d ", fseek(f, 0, SEEK_CUR)); if (w) last = 1; if (r) last = 2;
      switch (o) {
        case 0: for (size_t j = 0; j < k; j++) b[j] = rnd(12) ? 'a' + rnd(26) : '\n'; printf("w%zu ", fwrite(b, 1, k, f)); break;
        case 1: printf("p%d ", fputc(rnd(256), f)); break;
        case 2: printf("P%d ", fputs("some text\n", f) < 0); break;
        case 3: printf("f%d ", fprintf(f, "%d %s %.3f\n", rnd(1000), "mid", rnd(1000) / 7.0)); break;
        case 4: printf("u%d ", putc_unlocked('0' + rnd(10), f)); break;
        case 5: { size_t g = fread(b, 1, k, f); printf("r%zu:%x ", g, sum(b, g)); break; }
        case 6: { int ch = fgetc(f); printf("g%d ", ch); if (ch != EOF && rnd(2)) printf("U%d ", ungetc(ch, f)); break; }
        case 7: { char *g = fgets(b, 1 + rnd(300), f); printf("G%x ", g ? sum(b, strlen(b)) : 0); break; }
        case 8: { char *l = 0; size_t z = 0; ssize_t g = getline(&l, &z, f); printf("L%zd:%x ", g, g > 0 ? sum(l, g) : 0); free(l); break; }
        case 9: printf("c%d ", getc_unlocked(f)); break;
        case 10: { int wh = rnd(3); long off = wh == 0 ? (long)rnd(5000) : (long)rnd(400) - 200; int q = fseek(f, off, wh); printf("S%d@%ld ", q, ftell(f)); last = 0; break; }
        case 11: printf("t%ld ", ftell(f)); break;
        case 12: if (last != 2) printf("F%d ", fflush(f)); break;
        case 13: printf("e%d%d ", !!feof(f), !!ferror(f)); if (rnd(2)) clearerr(f); break;
      }
    }
    int q = fclose(f); struct stat st; stat(name, &st); printf("c%d %lld", q, (long long)st.st_size);
    f = fopen(name, "r"); size_t t = 0, g; unsigned h = 0; while ((g = fread(b, 1, sizeof b, f)) > 0) t += g, h = h * 31 + sum(b, g); printf(" %zu:%x\n", t, h); fclose(f); if (t > 200000) truncate(name, 100);
  }
  char *mp; size_t ms; f = open_memstream(&mp, &ms); for (int i = 0; i < 500; i++) fprintf(f, "%d,", i); fflush(f); printf("%zu %x ", ms, sum(mp, ms)); fputs("end", f); fclose(f); printf("%zu %x\n", ms, sum(mp, ms)); free(mp);
  char *as; int al = asprintf(&as, "%0300d %s", 7, "tail"); printf("%d %x\n", al, sum(as, al)); free(as);
  setenv("A_B", "1", 1); setenv("A_B", "2", 0); printf("%s ", getenv("A_B")); putenv("A_B=3"); printf("%s ", getenv("A_B")); unsetenv("A_B"); printf("%d %d %d\n", getenv("A_B") == 0, setenv("x=y", "", 1), errno);
  fprintf(stderr, "to stderr %d\n", 1); unlink(name); return 0;
}
