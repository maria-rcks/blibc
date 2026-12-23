/* The libraries of check/dl/main.c, one for each -D. Two that don't need each other must not both speak at the end: glibc
   sorts them by a rule of its own, and blibc runs destructors in the exact reverse of the constructors, as the gABI says. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#ifdef DEEP
__attribute__((constructor)) static void up(void) { puts("deep up"); } __attribute__((destructor)) static void down(void) { puts("deep down"); } int deep_value(void) { return 11; } int who(void) { return 3; }
#endif
#ifdef NEEDED
int deep_value(void); __thread int needed_tls = 7; __attribute__((constructor)) static void up(void) { printf("needed up, deep is %d\n", deep_value()); } int needed_value(void) { return 40 + deep_value(); } int who(void) { return 1; }
#endif
#ifdef LATE
int deep_value(void); int who(void); static __thread int counter = 3; static __thread char big[5000] __attribute__((aligned(64))); __thread int late_zero; __attribute__((constructor)) static void up(int c, char **v, char **e) { printf("late up, %d argument\n", c); } __attribute__((destructor)) static void down(void) { puts("late down"); }
int late_add(int x) { return x + deep_value(); } int *late_tls_address(void) { big[4999]++; return ((unsigned long)big & 63) || late_zero ? 0 : &counter; } int late_sees(void) { return who(); } int late_next(void) { int (*f)(void) = dlsym(RTLD_NEXT, "who"); return f ? f() : -1; }
#endif
#ifdef FIXED
static __thread int fixed __attribute__((tls_model("initial-exec"))) = 77; int fixed_value(void) { return fixed++; }
#endif
#ifdef BROKEN
int nobody_has_this(void); int broken(void) { return nobody_has_this(); }
#endif
