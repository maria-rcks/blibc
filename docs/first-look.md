# Finding the first zero bit takes an instruction too many

A comparison of two texts looks at 32 bytes at once and gets a mask with a one for each byte that is equal. What it wants is the place of the first zero, or to go on if there is none. LLVM 19 makes one or two instructions more of that than it needs, and in a function that takes six cycles this is one of them. Found in blibc with Blood 0.0.22, which goes through LLVM. Nobody was told of it yet.

## The smallest case

```c
unsigned m = ~mask(a, b);      // a one where the texts differ or end
if (m) return difference_at(__builtin_ctz(m));
return rest(a, b);
```

With `clang -O2 -mavx2 -mbmi`, and with AVX-512:

```
vpmovmskb %ymm0, %eax          kortestq %k0, %k0
cmp    $-1, %eax               jb     rest
je     rest                    kmovq  %k0, %rax
not    %eax                    not    %rax
tzcnt  %eax, %ecx              tzcnt  %rax, %rcx
```

`m + 1` has its lowest one where `~m` has it, because adding one turns every trailing one into a zero and stops at the first zero. It is 0 exactly when `~m` is, and it sets the flag for that itself:

```
vpmovmskb %ymm0, %eax          kmovq  %k0, %rax
inc    %eax                    inc    %rax
je     rest                    je     rest
tzcnt  %eax, %ecx              tzcnt  %rax, %rcx
```

So where only the trailing zeros of `~m` and whether it is 0 are asked for, `m + 1` will do. In the second column `kortest` is one more: the mask is needed in a general register anyway, on the way that is nearly always taken.

A whole function that compares `PATH=/usr/bin` with `PATH=/usr/lib`, called 100,000 times, the best of 400 rounds, AMD EPYC 9005, nanoseconds a call:

| | as LLVM makes it | with `inc` |
|---|--:|--:|
| AVX2 | 1.39 | 1.17 |
| AVX-512 | 1.39 | 1.17 to 1.23 |

One of three runs of the program had the two AVX2 forms the other way round, at another clock speed.

## The second thing

Functions with several looks one after another have as many ways out, each four instructions long. LLVM merges their ends, which is right for size, and then the frequent way out has a jump that it wouldn't need. Without merging, the whole library got 3.5% larger, so that isn't the answer either: only the first look is worth its own way out.

## What blibc does

`crt/text.s` has the eleven text functions that programs call most, with their first looks written out. `src/bound.blood` has the same in Blood, for a build with `TEXT=blood`. The rows with and without are in [DESIGN.md](../DESIGN.md).
