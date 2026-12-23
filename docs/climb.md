# The climb

blibc against the best of glibc, musl, LLVM's libc, mimalloc, jemalloc and tcmalloc, one change at a time. A change stays only if its row wins by more than the noise, no other row loses by more, and every check passes. `docs/table.md` holds every row.

## The start

| | |
|---|---|
| Commit | ee80683, 2026-12-23 |
| Machine | virtual, AMD EPYC, 16 processors, Linux 6.8, always this size |
| Rows won | 184 of 878, against the best opponent in each row |
| Held-back inputs (`SET 2`) | 162 of 821 won |

Two runs of the same code, five rounds each. How far a row's ratio moved between them:

| Rows | Half of them under | Nine in ten under |
|---|---|---|
| strings | 7.7% | 33% |
| numbers | 16% | 50% |
| threads | 30% | 44% |
| heap | 2.4% | 17% |
| programs that allocate | 2.8% | 36% |
| real programs | 0.6% | 12% |
| sizes | 0 | 0 |

So a single run proves little for strings and numbers. A step there compares the old and the new library in turn, many times.

## Steps

Nanoseconds an operation, all threads together, old and new in turn, middle of 5.

1. **A short stack of free blocks for each thread and size, in front of the slabs.** Most of the time went into the slab's list: a chain of loads through the blocks, and one atomic step for each block another thread owns. With 1, 4 and 16 threads: 1,000 live blocks 15.9 → 10.5, 3.6 → 2.4, 1.2 → 0.8. Freed by others 20.1 → 16.5, 38 → 14, 20.2 → 6.3. One block 12.2 → 10.7, 3.6 → 2.7, 0.97 → 0.74. Growing 177 → 123, 34 → 26, 10.4 → 8.4. The held-back inputs gained too. Big blocks and real programs moved within the noise.
