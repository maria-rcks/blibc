/* What must stop a program, and what must be there before it starts. Each case runs in its own process. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
void *volatile keep; static const struct { int (*f)(const char *); } fixed = {puts}; static __thread _Alignas(256) char wide[300]; static __thread int seven = 7;
static __attribute__((noinline, stack_protect)) void smash(int n) { char b[16]; memset((char *volatile)b, 'x', n); keep = b; }
extern void *__memcpy_chk(void *, const void *, size_t, size_t); extern int __sprintf_chk(char *, int, size_t, const char *, ...);
static void run(int k) {
  char *volatile p, *volatile q; char b[64];
  switch (k) {
    case 0: smash(80); break;
    case 1: p = malloc(40); free(p); free(p); break;
    case 2: p = malloc(40); free(p + 16); break;
    case 3: free(b); break;
    case 4: { static char *m[2000]; for (int i = 0; i < 2000; i++) m[i] = malloc(40); for (int i = 0; i < 2000; i++) free(m[i]); for (int i = 0; i < 2000; i++) *(uintptr_t *)m[i] ^= 0x7fff0000; for (int i = 0; i < 2000; i++) malloc(40); break; } /* links that were written over */
    case 5: __memcpy_chk(b, "0123456789", 10, 8); break;
    case 6: __sprintf_chk(b, 1, 4, "%s", "too long"); break;
    case 7: p = malloc(300000); free(p); free(p); break;
    case 10: p = malloc(40); free(p + 48); break;
    case 11: p = malloc(300000); free(p + 32); break;
    case 9: { uintptr_t *volatile w = (uintptr_t *)&fixed; *w = 0; break; } /* a constant with an address in it, written to after the start */
    case 8: p = malloc(40); q = malloc(40); free(p); free(q); free(p); break;
  }
}
static const char *what[] = {"stack overwritten", "freed twice", "freed in the middle", "freed from the stack", "free list overwritten", "copy too long", "text too long", "big block freed twice", "freed twice, later", "constant overwritten", "a block that nobody has had", "freed in the middle of a big block"};
/* the table of the functions that the start chose for this processor: nothing may write there any more */
extern const struct { uintptr_t at, info, from; } __rela_iplt_start[] __attribute__((weak, visibility("hidden"))), __rela_iplt_end[] __attribute__((weak, visibility("hidden")));
static int chosen_fixed(void) { int n = 0, open_ = 0; for (long i = 0; __rela_iplt_start + i < __rela_iplt_end; i++) { FILE *f = fopen("/proc/self/maps", "r"); char l[600]; unsigned long a, b; char r[8]; n++; while (fgets(l, 600, f)) if (sscanf(l, "%lx-%lx %7s", &a, &b, r) == 3 && __rela_iplt_start[i].at >= a && __rela_iplt_start[i].at < b) open_ += r[1] == 'w'; fclose(f); }
  if (n) printf("chosen functions: %s\n", open_ ? "CAN BE CHANGED" : "read-only"); return open_ != 0; }
int main(int c, char **v) {
  int bad = c > 1 ? 0 : chosen_fixed(); uintptr_t canary, guard; __asm__("mov %%fs:0x28,%0" : "=r"(canary)); __asm__("mov %%fs:0x30,%0" : "=r"(guard));
  if (c > 1 && !strcmp(v[1], "words")) { printf("%lx %lx\n", canary, guard); return 0; }
  if (c > 2 && !strcmp(v[1], "late")) { /* under BLIBC_CHECK_HEAP=1: a write after free, found when the program ends, or soon after */
    size_t z = atol(v[2]); char *volatile p = malloc(z), *volatile q = malloc(z); memset(p, 1, z); free(p); if (c > 3) p[z / 2] = 7; for (int i = 0; c > 4 && i < 20000; i++) free(malloc(z)); free(q); return 0; }
  if (c > 1 && !strcmp(v[1], "heap")) { printf("%p %p\n", malloc(100), malloc(100000)); return 0; }
  if (c > 1) { printf("%s %s %d %s\n", getenv("SECRET") ? "set" : "unset", secure_getenv("SECRET") ? "given" : "withheld", fcntl(2, F_GETFD) >= 0, getenv("LD_PRELOAD") || getenv("LD_X") || getenv("TMPDIR") ? "dangerous ones kept" : "dangerous ones gone"); return 0; }
  for (int k = 0; k < 12; k++) { fflush(0); pid_t p = fork(); if (!p) { close(2); run(k); _exit(0); } int st; waitpid(p, &st, 0); int ok = WIFSIGNALED(st) && WTERMSIG(st) == (k == 9 ? SIGSEGV : SIGABRT); printf("%s: %s\n", what[k], ok ? "stopped" : "NOT STOPPED"); bad |= !ok; }
  /* a block written to after it was freed must not lead malloc astray */
  { char *p = malloc(40), *q = malloc(40); free(q); free(p); *(uintptr_t *)p ^= 0x7fff0000; *(uintptr_t *)q = 1; char *m[4]; int fine = 1; for (int i = 0; i < 4; i++) { m[i] = malloc(40); memset(m[i], i, 40); for (int j = 0; j < i; j++) fine &= m[j] != m[i] && m[j][39] == j; } printf("written after free: %s\n", fine ? "harmless" : "HARM"); bad |= !fine; }
  int ok = canary && !(canary & 255) && guard; printf("random words: %s\n", ok ? "set" : "MISSING"); bad |= !ok; ok = (uintptr_t)wide % 256 == 0 && seven == 7 && !wide[299]; printf("thread-local alignment: %s\n", ok ? "right" : "WRONG"); return bad | !ok;
}
