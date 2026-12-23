# Code and data from others

blibc's own code was written from standards, public headers and observed behavior. This is what it took from elsewhere.

**musl** (https://musl.libc.org), MIT license, Copyright © 2005-2020 Rich Felker, et al. Its mathematics is translated here, by hand or by a script that copies the constants:

| File | From musl |
|---|---|
| `src/math.blood` | `exp`, `log`, `pow`, `sin`, `cos` with the reduction of their arguments, `atan`. `atan2` and the functions in half turns are built on them |
| `src/reals.blood` | `log2`, `log10`, `tan`, and the approximations of `asin` and `acos` |
| `src/pairs.blood` | `exp2`, and the cores of `exp` and `pow` once more, with their results in two parts. What is built on them is ours |
| `src/gamma.blood` | the approximations of `erf`, `erfc` and `lgamma`, and `j0`, `j1`, `jn`, `y0`, `y1`, `yn` |
| `src/floats.blood` | `expf`, `exp2f`, `logf`, `log2f`, `powf`, `sinf`, `cosf`, `tanf` |
| `src/exponents.blood` | `cbrt` |
| `src/wides.blood` | the approximations of `erfl` and `erfcl`. The rest of the file is ours |
| `prim/mathdata.ll` | their tables |

Three sets of authors stand behind those files:

- `exp`, `exp2`, `log`, `log2`, `pow`, their forms for `float`, and their tables: Copyright (c) 2018, Arm Limited. MIT license.
- the approximations of `erfl` and `erfcl`, by way of OpenBSD: Copyright (c) 2008 Stephen L. Moshier. Permission to use, copy, modify, and distribute this software for any purpose with or without fee is hereby granted, provided that the above copyright notice and this permission notice appear in all copies. The software is provided "as is" and the author disclaims all warranties with regard to this software including all implied warranties of merchantability and fitness. In no event shall the author be liable for any special, direct, indirect, or consequential damages or any damages whatsoever resulting from loss of use, data or profits, whether in an action of contract, negligence or other tortious action, arising out of or in connection with the use or performance of this software.
- the others and the digits of 2/π, from FreeBSD's msun: Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved. Developed at SunPro, a Sun Microsystems, Inc. business. Permission to use, copy, modify, and distribute this software is freely granted, provided that this notice is preserved.

The MIT license:

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

`prim/unicode.ll` holds what glibc's functions answered about each character. `src/texts.blood` holds the messages they returned.

The loader, `src/loader.blood`, is our own, from the ELF gABI, the x86-64 psABI and U. Drepper's "ELF Handling For Thread-Local Storage". That loader and library are one file is an idea of musl's. `versions.txt` holds the version of each public name of glibc, read from the symbol tables of Debian's `libc6`.

Algorithms, written here in our own words:

- Dates to days and back, in `src/time.blood`: Howard Hinnant, "chrono-Compatible Low-Level Date Algorithms" (https://howardhinnant.github.io/date_algorithms.html), public domain.
- `random`, `rand` and their seeding, in `src/search.blood`: Peter Selinger, "The GLIBC random number generator", 2007 (https://www.mathstat.dal.ca/~selinger/random/), which describes the numbers in formulas. The kinds of tables for `initstate`, their sizes and the word in front of each are those of FreeBSD's `random.c`: Copyright (c) 1983, 1993 The Regents of the University of California. All rights reserved. Its license follows below.
- Reading decimal numbers, in `src/parse.blood` and `build/numberdata.py`: Daniel Lemire, "Number Parsing at a Gigabyte per Second", 2021 (https://arxiv.org/abs/2101.11408), with Michael Eisel's method, and William Clinger, "How to Read Floating Point Numbers Accurately", 1990.
- Complex numbers, in `src/complex.blood`: T. E. Hull, T. F. Fairgrieve and P. T. P. Tang, "Implementing the complex arcsine and arccosine functions using exception handling", ACM TOMS 23(3), 1997, and W. Kahan, "Branch Cuts for Complex Elementary Functions", 1987. The methods are theirs, the code is ours. Special values are those of Annex G of the C standard.
- Sums and products in two parts, in `src/pairs.blood`: T. J. Dekker, "A floating-point technique for extending the available precision" (1971), and D. E. Knuth, "The Art of Computer Programming", volume 2.
- Fused multiply-add without the instruction, in `src/exponents.blood`: S. Boldo and G. Melquiond, "Emulation of a FMA and Correctly Rounded Sums: Proved Algorithms Using Rounding to Odd", IEEE Transactions on Computers 57 (2008).
- Stirling's series for the gamma function, in `src/gamma.blood`.
- The last mixing step of MurmurHash3, in `rand_r`: Austin Appleby, public domain.

The license of FreeBSD's `random.c` (BSD, 3 clauses):

> Redistribution and use in source and binary forms, with or without
> modification, are permitted provided that the following conditions
> are met:
> 1. Redistributions of source code must retain the above copyright
> notice, this list of conditions and the following disclaimer.
> 2. Redistributions in binary form must reproduce the above copyright
> notice, this list of conditions and the following disclaimer in the
> documentation and/or other materials provided with the distribution.
> 3. Neither the name of the University nor the names of its contributors
> may be used to endorse or promote products derived from this software
> without specific prior written permission.
>
> THIS SOFTWARE IS PROVIDED BY THE REGENTS AND CONTRIBUTORS ``AS IS'' AND
> ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
> IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
> ARE DISCLAIMED.  IN NO EVENT SHALL THE REGENTS OR CONTRIBUTORS BE LIABLE
> FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
> DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
> OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
> HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
> LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
> OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
> SUCH DAMAGE.
