/* Every byte of a small library, one at a time, with other values: the loader may refuse the file or take it, but never crash or hang.
   usage: LD_LIBRARY_PATH=w sweep START FOLDER LIBRARY SECOND WORKERS [all|first]. "first" stops at the first crash. Each file is opened by a path, by its name through
   LD_LIBRARY_PATH, and (with a few values) loaded at a program's start. What is asked of it afterwards reads all its tables again.
   The library's code is replaced by returns first: then whatever a damaged table leads to may run, and a crash is the loader's.
   A change that puts other bytes of the file where the code should be is left out, and counted: no loader can know code from
   anything else. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <elf.h>
#include <fcntl.h>
#include <link.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
extern char **environ;
static int each(struct dl_phdr_info *i, size_t n, void *a) { return 0; }
static void ask(const char *name, const char *second) {
  void *h = dlopen(name, RTLD_NOW | RTLD_GLOBAL); int no = 0; Dl_info d; char folder[8192];
  if (!h) { no = 1; if (!dlerror()) _exit(3); }
  else { void *a = dlsym(h, "ups"), *b = dlsym(h, "work"); dlsym(h, "own"); dlsym(h, "chosen"); dlvsym(h, "ups", "ONE"); dlsym(h, "nobody has this"); dlsym(RTLD_DEFAULT, "ups"); if (a) dladdr(a, &d); if (b) dladdr(b, &d); dlinfo(h, RTLD_DI_ORIGIN, folder); dlerror(); }
  /* the program goes on, and another library looks for its names in this one: it may be refused then, but only with a reason */
  dl_iterate_phdr(each, 0); if (!dlopen(second, RTLD_NOW) && (!h || !dlerror())) _exit(4); if (h) dlclose(h); exit(no); }
/* whether all that the file calls code is still a row of returns */
static int harmless(const unsigned char *b, size_t n) { const Elf64_Ehdr *e = (void *)b; if (e->e_phoff > n || e->e_phnum * sizeof(Elf64_Phdr) > n - e->e_phoff) return 1; const Elf64_Phdr *p = (void *)(b + e->e_phoff);
  for (int i = 0; i < e->e_phnum; i++) { Elf64_Phdr h; memcpy(&h, (char *)p + i * sizeof h, sizeof h); if (h.p_type != PT_LOAD || !(h.p_flags & PF_X) || h.p_offset > n || h.p_filesz > n - h.p_offset) continue; for (size_t k = 0; k < h.p_filesz; k++) if (b[h.p_offset + k] != 0xc3) return 0; }
  return 1; }
static void try(int way, char *self, char *other) { alarm(10); if (way < 2) ask(way ? "x.so" : "./w/x.so", other);
  int null = open("/dev/null", O_RDWR); dup2(null, 1); dup2(null, 2); char *args[] = {"start", 0}, *env[] = {"LD_PRELOAD=w/x.so", 0}; execve(self, args, env); _exit(9); }
/* Constructors that a number leads to the start of strlen in the C library, alone or added to the name of another function. How many
   of them the loader took. Which byte does that by chance is another one after each build */
static int aimed(unsigned char *good, size_t n, int g) {
  Elf64_Ehdr *e = (void *)good; Elf64_Phdr *p = (void *)(good + e->e_phoff); Elf64_Dyn *d = 0; size_t rela = 0, size = 0, list = 0, lists = 0; int taken = 0; for (int i = 0; i < e->e_phnum; i++) if (p[i].p_type == PT_DYNAMIC) d = (void *)(good + p[i].p_offset);
  for (; d && d->d_tag; d++) if (d->d_tag == DT_RELA) rela = d->d_un.d_ptr; else if (d->d_tag == DT_RELASZ) size = d->d_un.d_val; else if (d->d_tag == DT_INIT_ARRAY) list = d->d_un.d_ptr; else if (d->d_tag == DT_INIT_ARRAYSZ) lists = d->d_un.d_val;
  for (Elf64_Rela *r = (void *)(good + rela); rela && (char *)r < (char *)good + rela + size; r++) if (r->r_offset >= list && r->r_offset < list + lists) {
    int back[2], s, named = r->r_info != R_X86_64_RELATIVE; pipe(back); long far = 0, was = r->r_addend; pid_t k = fork();
    if (!k) { void *h = dlopen("./w/x.so", RTLD_NOW); struct link_map *m; if (!h || dlinfo(h, RTLD_DI_LINKMAP, &m)) _exit(1); far = (long)dlsym(RTLD_DEFAULT, "strlen") - (named ? (long)dlsym(RTLD_DEFAULT, "getppid") : (long)m->l_addr); write(back[1], &far, 8); _exit(0); }
    waitpid(k, &s, 0); close(back[1]); int got = read(back[0], &far, 8); close(back[0]); if (got != 8) { taken++; continue; }
    size_t at = (char *)&r->r_addend - (char *)good; pwrite(g, &far, 8, at); if (!(k = fork())) _exit(dlopen("./w/x.so", RTLD_NOW) ? 0 : 7); waitpid(k, &s, 0); pwrite(g, &was, 8, at); taken += !WIFEXITED(s) || WEXITSTATUS(s) != 7; }
  return taken; }
int main(int c, char **v) {
  int f = open(v[3], O_RDONLY), all = c > 6 && !strcmp(v[6], "all"), workers = atoi(v[5]); struct stat st; fstat(f, &st); size_t n = st.st_size; unsigned char *good = malloc(n), *what = calloc(1, n); if (read(f, good, n) != n) return 9;
  Elf64_Ehdr *e = (void *)good; Elf64_Phdr *p = (void *)(good + e->e_phoff); size_t bytes = 0; memset(what, 1, sizeof *e);
  for (int i = 0; i < e->e_phnum; i++) if (p[i].p_type == PT_LOAD) memset(what + p[i].p_offset, p[i].p_flags & PF_X ? 2 : 1, p[i].p_filesz);
  for (size_t i = 0; i < n; i++) if (what[i] == 2) good[i] = 0xc3; else if (what[i]) bytes++;
  char self[4096], other[4096]; if (!realpath(v[1], self) || !realpath(v[4], other)) return 9;
  int out[2]; pipe(out); int once = c > 6 && !strcmp(v[6], "first"); setpgid(0, 0); signal(SIGTERM, SIG_IGN);
  for (int w = 0; w < workers; w++) if (!fork()) {
    signal(SIGTERM, SIG_DFL);
    char dir[4096]; snprintf(dir, 4096, "%s/%d", v[2], w); mkdir(dir, 0755); if (chdir(dir)) _exit(9); mkdir("w", 0755); int g = open("w/x.so", O_RDWR | O_CREAT | O_TRUNC, 0755); if (write(g, good, n) != n) _exit(9);
    long count[4] = {0}, left = 0; size_t nth = 0;
    /* the unchanged file must be taken in every way, or the search says nothing */
    for (int way = 0; way < 3; way++) { pid_t k = fork(); if (!k) try(way, self, other); int s; waitpid(k, &s, 0); if (s) { char line[100]; write(out[1], line, snprintf(line, 100, "BAD the unchanged file, way %d, ends with %x\n", way, s)); _exit(9); } }
    if (!w && (count[3] = aimed(good, n, g))) { static const char no[] = "BAD a constructor that is strlen by number was not refused\n"; write(out[1], no, sizeof no - 1); }
    for (size_t i = 0; i < n; i++) if (what[i] == 1 && nth++ % workers == w) for (int x = 1; x < 256; x++) {
      unsigned char o = good[i], b = o ^ x; int few = x == 1 || x == 2 || x == 8 || x == 64 || x == 128 || x == 255 || !b || b == 255 || b == 127; if (!few && !all) continue;
      good[i] = b; int fine = harmless(good, n); good[i] = o; if (!fine) { left++; continue; } pwrite(g, &b, 1, i);
      for (int way = 0; way < (few ? 3 : 2); way++) { pid_t k = fork();
        if (!k) try(way, self, other);
        int s; waitpid(k, &s, 0); int bad = WIFSIGNALED(s) || (WEXITSTATUS(s) > 1 && !(way == 2 && WEXITSTATUS(s) == 127)); count[bad ? 3 : way == 2 ? 2 : !!WEXITSTATUS(s)]++;
        if (bad) { char line[200]; int m = snprintf(line, 200, "BAD offset %zu value %d %s: %s %d\n", i, b, way == 0 ? "by a path" : way == 1 ? "by its name" : "at the start", WIFSIGNALED(s) ? WTERMSIG(s) == SIGALRM ? "hangs" : "signal" : "code", WIFSIGNALED(s) ? WTERMSIG(s) : WEXITSTATUS(s)); write(out[1], line, m); } }
      pwrite(g, &o, 1, i); }
    char line[200]; int m = snprintf(line, 200, "+ %ld %ld %ld %ld %ld\n", count[0], count[1], count[2], count[3], left); write(out[1], line, m); _exit(0); }
  close(out[1]); FILE *in = fdopen(out[0], "r"); char line[300]; long s[5] = {0}, a[5], shown = 0; int ended = 0;
  while (fgets(line, 300, in)) if (sscanf(line, "+ %ld %ld %ld %ld %ld", a, a + 1, a + 2, a + 3, a + 4) == 5) { ended++; for (int i = 0; i < 5; i++) s[i] += a[i]; } else { if (shown++ < 40) fputs(line, stdout); if (once) { kill(0, SIGTERM); return 1; } }
  while (wait(0) > 0); printf("%s: %zu bytes; dlopen took %ld files and refused %ld, %ld at a start; %ld changes of what is code left out; %ld crashed\n", strrchr(v[3], '/') ? strrchr(v[3], '/') + 1 : v[3], bytes, s[0], s[1], s[2], s[4], s[3]); return s[3] || ended != workers || !s[0] || !s[1]; }
