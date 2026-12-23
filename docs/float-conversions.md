# A conversion that waits for the call before

A small function of an `f32` that computes in `f64` can be four times slower than it has to be, when it is built for every x86-64 processor (`BLOOD_CPU=generic`). Blood's default build, with AVX2, doesn't have the problem. Found in blibc with Blood 0.0.20; nobody was told of it yet.

## The smallest case

```blood
@inline(never) fn curve(x: f32) -> f32 {
    let d = x.to_f64()
    let q = 1.0 / (d + 3.0)
    let z = q * q
    let w = z * z
    let r = (q + q * z * (((0.3333 + z * 0.2111) + w * (0.1444 + z * 0.1033)) + (w * w) * (0.0811 + z * 0.0622))).to_f32()
    r + x
}
```

Called 60 million times with eight arguments in turn, results collected with `^` in an integer. Nanoseconds a call, the best of five runs, AMD EPYC (family 26):

| | ns |
|---|--:|
| `x.to_f64()`, `BLOOD_CPU=generic` | 10.2 |
| the same `f64` put together from the bits of `x`, `BLOOD_CPU=generic` | 3.1 |
| `x.to_f64()`, default build | 2.3 |

## Why

The function begins with `cvtss2sd %xmm0,%xmm2` and ends with `addsd %xmm1,%xmm2`. `cvtss2sd` writes the lower half of `%xmm2` and keeps the upper one, so it needs the old `%xmm2`, and that is the last result of the call before. No two calls can overlap, though nothing in the program says so. With AVX, `vcvtss2sd %xmm0,%xmm0,%xmm2` takes the upper half from the argument instead.

LLVM knows this and puts an `xorps` before such a conversion, but only when it sees another write to the register shortly before, in the same function. At a function's start it sees none. `cvtsi2sd`, from an integer, is alike.

It takes three things together: a build without AVX, an argument that is still needed after the conversion (or else it is converted in its own register), and a function whose last steps write the same register again. Of 36 small functions tried, four were four times slower and most others up to 1.4 times, which also counts what AVX saves otherwise. A loop that adds the results up as `f32` hides it, because that sum is a chain of its own.

## What it did in blibc

One linked program, and a copy in which only the clearing instruction was overwritten with a no-op of the same length. Nanoseconds a call:

| | not cleared | cleared |
|---|--:|--:|
| `atanf` | 14.1 | 5.8 |
| `atan2f` | 12.6 | 6.2 |
| `acoshf` | 10.4 | 4.6 |
| `atanhf` | 6.8 | 5.0 |
| `expf` | 4.0 | 2.4 |

`sinf`, `tanf`, `powf`, `logf` and others didn't change.

## The way around it

blibc converts with `Raw.from32` and `Raw.fromint` (`prim/x86_64.ll`): `xorps` and the conversion in one piece of inline assembly. In plain Blood a normal `f32` can be widened through its bits, as in the table above, which costs a few integer steps.

A compiler could always put the `xorps` before a conversion whose register has no known writer in the function. It has three bytes, and current processors do it without a unit.
