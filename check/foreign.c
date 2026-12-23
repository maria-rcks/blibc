// a malloc of its own that finds pointers of another
#define _GNU_SOURCE
#include <errno.h>
#include <stdatomic.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
static _Atomic(uintptr_t) at, end_, low; static atomic_flag l = ATOMIC_FLAG_INIT;
struct h { size_t n, tag; };
#define SPAN (64ull << 30)
static void *get(size_t a, size_t n) { while (atomic_flag_test_and_set(&l)); if (!at) { low = at = (uintptr_t)mmap(0, SPAN, 3, MAP_PRIVATE | MAP_ANON | MAP_NORESERVE, -1, 0); end_ = at + SPAN; } uintptr_t p = (at + sizeof(struct h) + a - 1) & -a; at = p + n; atomic_flag_clear(&l); struct h *h = (struct h *)p - 1; h->n = n; h->tag = 0x7a67; return (void *)p; }
static struct h *own(void *p, const char *w) { if ((uintptr_t)p < low || (uintptr_t)p >= end_ || ((struct h *)p)[-1].tag != 0x7a67) { write(2, "FOREIGN POINTER in ", 19); write(2, w, strlen(w)); write(2, "\n", 1); __builtin_trap(); } return (struct h *)p - 1; }
void *malloc(size_t n) { if (n > SPAN / 4) { errno = ENOMEM; return 0; } return get(16, n); }
void free(void *p) { if (p) own(p, "free")->tag = 0x7a67; }
void *calloc(size_t a, size_t b) { size_t n; if (__builtin_mul_overflow(a, b, &n)) { errno = ENOMEM; return 0; } return malloc(n); }
void *realloc(void *p, size_t n) { if (!p) return malloc(n); struct h *h = own(p, "realloc"); if (n <= h->n) return p; void *q = malloc(n); if (q) memcpy(q, p, h->n); return q; }
void *memalign(size_t a, size_t n) { return get(a < 16 ? 16 : a, n); } void *aligned_alloc(size_t a, size_t n) { return memalign(a, n); }
int posix_memalign(void **o, size_t a, size_t n) { *o = memalign(a, n); return 0; } size_t malloc_usable_size(void *p) { return p ? own(p, "size")->n : 0; }
