/* One question about the loader's protections for each argument. Exit code 0: it held. check/defend.sh runs it. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <link.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <ucontext.h>
#include <unistd.h>
extern char **environ;
static int writable(void *p) { pid_t c = fork(); if (!c) { signal(SIGSEGV, SIG_DFL); *(volatile char *)p = *(volatile char *)p; _exit(0); } int s; waitpid(c, &s, 0); return !WIFSIGNALED(s); }
static int open_ones; static int relro(struct dl_phdr_info *i, size_t n, void *a) { for (int k = 0; k < i->dlpi_phnum; k++) if (i->dlpi_phdr[k].p_type == PT_GNU_RELRO) { char *p = (char *)i->dlpi_addr + i->dlpi_phdr[k].p_vaddr; size_t z = i->dlpi_phdr[k].p_memsz; char *end = (char *)((unsigned long)(p + z) & -4096ul); char *from = (char *)((unsigned long)p & -4096ul); if (end > from && writable(p < end ? p : from)) { printf("writable after the start: %s\n", *i->dlpi_name ? i->dlpi_name : "the program"); open_ones++; } } return 0; }
/* where a crash was. The damaged libraries have no code but returns, so wherever it was, it is the loader's fault */
static unsigned long from, to; static int own(struct dl_phdr_info *i, size_t n, void *a) { unsigned long at = (unsigned long)&dlopen; for (int k = 0; k < i->dlpi_phnum; k++) if (i->dlpi_phdr[k].p_type == PT_LOAD && at - i->dlpi_addr - i->dlpi_phdr[k].p_vaddr < i->dlpi_phdr[k].p_memsz) { from = i->dlpi_addr; to = from + i->dlpi_phdr[k].p_vaddr + i->dlpi_phdr[k].p_memsz; } return 0; }
static void crashed(int s, siginfo_t *i, void *u) { unsigned long pc = ((ucontext_t *)u)->uc_mcontext.gregs[REG_RIP]; char b[80]; int in = pc >= from && pc < to, n = snprintf(b, 80, in ? "signal %d at %lx of the C library\n" : "signal %d at %lx, outside of the C library\n", s, in ? pc - from : pc); write(2, b, n); _exit(100); }
static void *twice(void *n) { return dlopen(n, RTLD_NOW); }
int main(int c, char **v) {
  if (!strcmp(v[1], "relro")) { if (c > 2 && !dlopen(v[2], RTLD_NOW)) { puts(dlerror()); return 1; } dl_iterate_phdr(relro, 0); return open_ones != 0; }
  if (!strcmp(v[1], "maps")) { FILE *f = fopen("/proc/self/maps", "r"); char b[512]; int bad = 0; while (fgets(b, 512, f)) if (strstr(b, "wx")) bad = 1, fputs(b, stdout); return bad; }
  if (!strcmp(v[1], "refuse")) { void *h = dlopen(v[2], RTLD_NOW); char *e = dlerror(); printf("%s\n", h ? "it was loaded" : e ? e : "?"); return h != 0; }
  if (!strcmp(v[1], "words")) { unsigned long a, b; __asm__("mov %%fs:0x28, %0; mov %%fs:0x30, %1" : "=r"(a), "=r"(b)); struct link_map *m; dlinfo(dlopen("libm.so.6", RTLD_NOW), RTLD_DI_LINKMAP, &m); printf("%lx %lx %lx %lx\n", a, b, (long)m->l_addr, (long)&main); return !a || !b || (a & 255); }
  if (!strcmp(v[1], "once")) { pthread_t t[16]; for (int i = 0; i < 16; i++) pthread_create(&t[i], 0, twice, v[2]); void *r, *first = 0; for (int i = 0; i < 16; i++) { pthread_join(t[i], &r); if (!r || (first && r != first)) return 1; first = r; } int *n = dlsym(first, "ups"); return !n || *n != 1; }
  if (!strcmp(v[1], "load")) { dl_iterate_phdr(own, 0); struct sigaction a = {.sa_sigaction = crashed, .sa_flags = SA_SIGINFO | SA_NODEFER | SA_ONSTACK}; static char alt[65536]; stack_t st = {alt, 0, sizeof alt}; sigaltstack(&st, 0); sigaction(SIGSEGV, &a, 0); sigaction(SIGBUS, &a, 0); sigaction(SIGILL, &a, 0); sigaction(SIGFPE, &a, 0); sigaction(SIGABRT, &a, 0); sigaction(SIGTRAP, &a, 0); for (int i = 2; i < c; i++) { void *h = dlopen(v[i], RTLD_NOW); if (h) dlsym(h, "ups"); } return 0; }
  if (!strcmp(v[1], "base")) { struct link_map *m; void *h = dlopen(v[2], RTLD_NOW); if (!h || dlinfo(h, RTLD_DI_LINKMAP, &m)) return 1; printf("%lx\n", (long)m->l_addr); return 0; }
  if (!strcmp(v[1], "env")) { for (char **e = environ; *e; e++) puts(*e); return 0; }
  return 9; }
