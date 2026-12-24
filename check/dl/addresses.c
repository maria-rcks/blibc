/* One address for each function, whoever asks. The names here are chosen for the processor when they are bound, and a program at a fixed
   place has entries of its own that stand for them everywhere. With SECOND, the library that the program opens. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <link.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef SECOND
static int one(void) { return 1; } static int two(void) { return 2; }
static void *pick(void) { char b[200]; volatile size_t n = 199; memset(b, 'a', n); b[n] = 0; char d[200]; strcpy(d, b); return strlen(d) == 199 && !memcmp(b, d, n) ? (void *)one : (void *)two; }
int which(void) __attribute__((ifunc("pick"))); void *address(void) { return (void *)strlen; }
#else
static void *look(void *a) { for (int i = 0; i < 20000; i++) { size_t (*f)(const char *) = dlsym(RTLD_DEFAULT, "strlen"); if (f("four") != 4) abort(); } return 0; }
int main(void) { const char *n[] = {"strlen", "memchr", "strchr", "index", "strchrnul", "memcpy", "memmove", "memset", "memcmp", "bcmp", "strcmp", "strncmp", "strcpy", "stpcpy"}; void *here[] = {strlen, memchr, strchr, index, strchrnul, memcpy, memmove, memset, memcmp, bcmp, strcmp, strncmp, strcpy, stpcpy};
  void *h = dlopen("libc.so.6", RTLD_NOW), *m = dlopen("./second.so", RTLD_LAZY); if (!m) puts(dlerror());
  for (int i = 0; i < 14; i++) { void *a = dlsym(RTLD_DEFAULT, n[i]), *b = dlsym(h, n[i]), *c = dlsym(RTLD_NEXT, n[i]), *o = dlvsym(h, n[i], "GLIBC_2.2.5"); printf("%s: %s %s %s old %s\n", n[i], a == here[i] ? "same" : "OTHER", b == a ? "same" : "other", c == b ? "same" : "other", o ? "there" : "none"); }
  /* which places in the tables of each file became addresses */
  for (struct link_map *l = dlopen(0, RTLD_NOW); l; l = l->l_next) if (l->l_ld && !strstr(l->l_name, "vdso") && !strstr(l->l_name, "libc.so") && !strstr(l->l_name, "ld-linux")) { printf("moved:"); for (ElfW(Dyn) *d = l->l_ld; d->d_tag; d++) if (d->d_un.d_val >= l->l_addr && l->l_addr && d->d_tag != DT_DEBUG) printf(" %lx", (long)d->d_tag); puts(""); }
  void *(*old)(void *, const void *, size_t) = dlvsym(h, "memcpy", "GLIBC_2.2.5"); char x[20] = "0123456789"; old(x + 2, x, 8); puts(x);
  int (*w)(void) = dlsym(m, "which"); void *(*ad)(void) = dlsym(m, "address"); printf("resolver in an opened library: %d, its address of strlen %s\n", w(), ad() == (void *)strlen ? "same" : "OTHER");
  pthread_t t[8]; for (int i = 0; i < 8; i++) pthread_create(t + i, 0, look, 0); for (int i = 0; i < 8; i++) pthread_join(t[i], 0); puts("8 threads looked"); return 0; }
#endif
