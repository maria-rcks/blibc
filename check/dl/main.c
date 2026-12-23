/* What programs do with libraries at run time. check/dl.sh builds it on Debian, runs it on glibc and on blibc, and compares. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <link.h>
#include <pthread.h>
#include <sys/single_threaded.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
extern int needed_value(void); extern __thread int needed_tls; __thread int own_tls = 5; int shared_int = 1;
const char *base(const char *p) { const char *s = p ? strrchr(p, '/') : 0; return s ? s + 1 : p ? p : "(none)"; }
static int count(struct dl_phdr_info *i, size_t n, void *a) { ++*(int *)a; return 0; }
static int find(struct dl_phdr_info *i, size_t n, void *a) { if (strstr(i->dlpi_name, a)) { printf("iterate: %s, tls module %s, data %s\n", base(i->dlpi_name), i->dlpi_tls_modid ? "yes" : "no", i->dlpi_tls_data ? "there" : "none"); return 7; } return 0; }
static void *late; static void *alone(void *p) { return (void *)(long)__libc_single_threaded; } static void *work(void *p) { int *(*tls)(void) = dlsym(late, "late_tls_address"); int a = (*tls())++, b = (*tls())++; needed_tls += (long)p; own_tls++; dlopen("nothing.so", RTLD_NOW); char *e = dlerror(); return (void *)(long)(a * 1000 + b * 100 + needed_tls * 10 + own_tls + (e && strstr(e, "nothing") ? 0 : 1000000)); }
int main(int c, char **v) { setvbuf(stdout, 0, _IONBF, 0);
  printf("main: %d %d %d\n", needed_value(), needed_tls, shared_int);
  printf("null handle: %d\n", dlopen(0, RTLD_NOW) != 0); void *h = dlopen("libnosuch.so.9", RTLD_NOW); char *e = dlerror(); printf("missing: %d, %s\n", h != 0, e); printf("again: %s\n", dlerror() ? "still" : "none");
  h = dlopen("./broken.so", RTLD_NOW); e = dlerror(); printf("undefined name: %d, %s\n", h != 0, e ? strstr(e, "undefined") : "?"); h = dlopen("./text.so", RTLD_NOW); e = dlerror(); printf("no library: %d, %s\n", h != 0, e ? base(e) : "?");
  printf("not loaded: %d\n", dlopen("./late.so", RTLD_NOW | RTLD_NOLOAD) != 0); late = dlopen("./late.so", RTLD_LAZY); if (!late) { puts(dlerror()); return 1; }
  int (*f)(int) = dlsym(late, "late_add"); printf("late: %d, own name first: %d\n", f(4), ((int (*)(void))dlsym(late, "late_sees"))()); printf("local names stay local: %d\n", dlsym(RTLD_DEFAULT, "late_add") != 0); dlerror();
  printf("what it needs: %d\n", ((int (*)(void))dlsym(late, "deep_value"))()); int z = dlsym(late, "zzz") != 0; e = dlerror(); printf("no such name: %d, %s\n", z, e ? strstr(e, "undefined") : "?");
  printf("same handle: %d\n", dlopen("./late.so", RTLD_NOW | RTLD_GLOBAL) == late); printf("now global: %d\n", dlsym(RTLD_DEFAULT, "late_add") != 0); printf("next: %d\n", ((int (*)(void))dlsym(late, "late_next"))());
  Dl_info d; int k = dladdr((char *)f + 1, &d); printf("dladdr: %d %s %s %d\n", k, base(d.dli_fname), d.dli_sname, d.dli_saddr == (void *)f); struct link_map *m; k = dlinfo(late, RTLD_DI_LINKMAP, &m); printf("dlinfo: %d %s\n", k, base(m->l_name));
  int n = 0; dl_iterate_phdr(count, &n); printf("modules: %s\n", n >= 4 ? "enough" : "few"); printf("stopped with %d\n", dl_iterate_phdr(find, "late.so"));
  /* C++ leaves out atomic steps while this is 1 */
  void *one; int was = __libc_single_threaded; pthread_t t[8]; pthread_create(t, 0, alone, 0); pthread_join(t[0], &one); printf("one thread: %d, two: %d\n", was, (int)(long)one); for (long i = 0; i < 8; i++) pthread_create(&t[i], 0, work, (void *)i); for (int i = 0; i < 8; i++) { void *r; pthread_join(t[i], &r); printf("thread %d: %ld\n", i, (long)r); }
  for (int i = 0; i < 300; i++) { pthread_create(&t[0], 0, work, (void *)1); pthread_join(t[0], 0); } printf("fixed place: %d\n", ((int (*)(void))dlsym(dlopen("./fixed.so", RTLD_NOW), "fixed_value"))());
  void *x = dlopen("./throws.so", RTLD_NOW); if (x) printf("exception through libraries: %d\n", ((int (*)(int))dlsym(x, "catches"))(42)); else puts(dlerror());
  printf("version: %d %d\n", dlvsym(RTLD_DEFAULT, "memcpy", "GLIBC_2.2.5") != 0, dlvsym(RTLD_DEFAULT, "memcpy", "GLIBC_2.99") != 0); printf("close: %d\n", dlclose(late)); void *l = dlopen("libm.so.6", RTLD_NOW); printf("libm: %.3f\n", ((double (*)(double))dlsym(l, "cos"))(1)); fflush(stdout); return 3; }
