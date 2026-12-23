/* Runs a static program on a processor that seems to lack something. usage: hide none|avx512|avx2 [-look] PROGRAM ARGS...
   PROGRAM.cpuid holds the addresses of the program's cpuid instructions (bench/build.sh writes it). Each becomes a stop, where
   this program answers in the processor's place, with the flags taken out. So it is hidden from every library by the same
   means, whatever settings it has. avx2 takes away AVX-512 as well, and AVX, FMA, BMI, LZCNT and MOVBE.
   -look: stops the program every 4 ms, goes through 400 instructions one by one, and prints which kinds ran in the whole run
   instead of what the program prints. The first byte of an instruction tells: 62 is AVX-512, C4 and C5 are AVX or BMI. Ends
   with 3 if something ran that was hidden. */
#include <cpuid.h>
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ptrace.h>
#include <sys/time.h>
#include <sys/user.h>
#include <sys/wait.h>
#include <unistd.h>
static int level; static unsigned long at[64], old[64]; static int n;
static void answer(struct user_regs_struct *r) {
  unsigned leaf = r->rax, sub = r->rcx, a, b, c, d; __cpuid_count(leaf, sub, a, b, c, d);
  if (level && leaf == 7 && sub == 0) { b &= ~(1u << 16 | 1u << 17 | 1u << 21 | 1u << 26 | 1u << 27 | 1u << 28 | 1u << 30 | 1u << 31); c &= ~(1u << 1 | 1u << 6 | 1u << 11 | 1u << 12 | 1u << 14); d &= ~(1u << 2 | 1u << 3 | 1u << 8 | 1u << 23); }
  if (level && leaf == 7 && sub == 1) a &= ~(1u << 5);
  if (level && leaf == 7 && sub == 1 && level > 1) a &= ~(1u << 4 | 1u << 23);
  if (level > 1 && leaf == 7 && sub == 0) b &= ~(1u << 3 | 1u << 5 | 1u << 8), c &= ~(1u << 9 | 1u << 10);
  if (level > 1 && leaf == 1) c &= ~(1u << 12 | 1u << 22 | 1u << 28 | 1u << 29);
  if (level > 1 && leaf == 0x80000001) c &= ~(1u << 5 | 1u << 11 | 1u << 16);
  r->rax = a; r->rbx = b; r->rcx = c; r->rdx = d;
}
static volatile int due; static pid_t p; static void tick(int s) { due = 1; kill(p, SIGSTOP); }
int main(int c, char **v) {
  int look = 0, s; if (c < 3) return 2;
  level = !strcmp(v[1], "avx512") ? 1 : !strcmp(v[1], "avx2") ? 2 : 0; v += 2; if (!strcmp(*v, "-look")) { look = 1; v++; }
  char f[4096]; snprintf(f, sizeof f, "%s.cpuid", *v); FILE *l = fopen(f, "r"); if (!l) { fprintf(stderr, "hide: no %s\n", f); return 2; }
  while (n < 64 && fscanf(l, "%lx", &at[n]) == 1) n++; fclose(l);
  p = fork(); if (!p) { ptrace(PTRACE_TRACEME, 0, 0, 0); if (look) freopen("/dev/null", "w", stdout); execv(*v, v); _exit(127); }
  waitpid(p, &s, 0); if (!WIFSTOPPED(s)) return 2; ptrace(PTRACE_SETOPTIONS, p, 0, PTRACE_O_EXITKILL);
  for (int i = 0; i < n; i++) {
    errno = 0; old[i] = ptrace(PTRACE_PEEKTEXT, p, at[i], 0);
    if (errno || (old[i] & 0xffff) != 0xa20f) { fprintf(stderr, "hide: no cpuid at %lx\n", at[i]); return 2; }
    ptrace(PTRACE_POKETEXT, p, at[i], (old[i] & ~0xfful) | 0xcc);
  }
  if (look) { struct itimerval e = {{0, 4000}, {0, 4000}}; struct sigaction a = {.sa_handler = tick, .sa_flags = SA_RESTART}; sigaction(SIGALRM, &a, 0); setitimer(ITIMER_REAL, &e, 0); }
  long evex = 0, vex = 0, all = 0; struct user_regs_struct r; int give = 0, steps = 0;
  for (;;) {
    ptrace(steps ? PTRACE_SINGLESTEP : PTRACE_CONT, p, 0, give); give = 0; while (waitpid(p, &s, 0) < 0 && errno == EINTR) ;
    if (WIFEXITED(s)) { if (!look) return WEXITSTATUS(s); break; }
    if (WIFSIGNALED(s)) { fprintf(stderr, "hide: ended by signal %d\n", WTERMSIG(s)); return 128 + WTERMSIG(s); }
    int sig = WSTOPSIG(s); if (sig == SIGSTOP && due) { due = 0; if (!steps) steps = 400; } else if (sig != SIGTRAP) { give = sig; continue; }
    ptrace(PTRACE_GETREGS, p, 0, &r); int i = 0; while (i < n && r.rip != at[i] + 1) i++;
    if (i < n) { answer(&r); r.rip = at[i] + 2; ptrace(PTRACE_SETREGS, p, 0, &r); }
    if (steps) { steps--; all++; unsigned char k = ptrace(PTRACE_PEEKTEXT, p, r.rip, 0); evex += k == 0x62; vex += k == 0xc4 || k == 0xc5; }
  }
  printf("%s (%ld of %ld instructions AVX-512, %ld AVX or BMI)\n", evex ? "AVX-512" : vex ? "AVX2" : "neither", evex, all, vex);
  return (level && evex) || (level > 1 && vex) ? 3 : 0;
}
