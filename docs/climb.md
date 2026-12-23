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

