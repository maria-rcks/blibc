/* Three small libraries, whose tables check/defend/sweep.c changes byte by byte. What they take from others must
   be harmless with any arguments, because a changed byte can make a constructor of it. Then one that asks for their names, and a
   program that only starts. These two have no start-up code of gcc's, which calls names that a damaged
   library may offer */
extern int getppid(void);
#ifdef START
extern void exit(int); void _start(void) { __asm__("and $-16, %rsp"); exit(0); }
#elif defined SECOND
extern int ups __attribute__((weak)); extern int work(void) __attribute__((weak)); void *asked[] = {&ups, work};
#else
int ups = 1; const char *const table[] = {"a", "b"}; void *list[] = {getppid, &ups}; int work(void) { return ups + getppid(); }
__attribute__((constructor)) static void first(void) { ups++; } __attribute__((destructor)) static void last(void) { ups--; }
#ifdef MORE
/* a constructor by name that another library has: allowed */
__attribute__((section(".init_array"), used)) static void *named = getppid;
__thread int own = 5; __thread int zero; int both(void) { return own + zero; } static int one(void) { return 1; } static void *choose(void) { return one; } int chosen(void) __attribute__((ifunc("choose")));
/* the older forms of a thread-local variable's address: words that the loader fills in */
__asm__(".pushsection .text\nlea own@tlsgd(%rip), %rdi\nmov zero@gottpoff(%rip), %rax\n.popsection\n"); extern const int away __attribute__((weak)); const int *maybe(void) { return &away; }
#endif
#endif
