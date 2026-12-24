#!/bin/bash
# Builds out/lib/{libc.a,crt1.o,crti.o,crtn.o} and the empty archives programs also ask for.
# Needs blood 0.0.22, and clang, lld, llvm-link and opt of one version, 18 or newer.
#   KEEP=1 leaves the intermediate files in out/w
#   TEXT=blood takes the eleven text functions of src/bound.blood in place of crt/text.s: a library without that assembly
#   QUICK=1 is for tests in between, in half the time. Its code is a little different, so nothing may be measured with it
set -euo pipefail
cd "$(dirname "$0")/.."
bin=${LLVM:-$(ls -d /usr/lib/llvm-*/bin | sort -V | tail -1)}
w=out/w lib=out/lib
rm -rf "$w" "$lib"; mkdir -p "$w/pkg" "$w/bare" "$w/bc" "$lib"
cp package.blood src/*.blood "$w/pkg/"
# nothing but the word that nobody needs an executable stack: without it GNU's linkers give the program one
echo '.section .note.GNU-stack,"",@progbits' >"$w/empty.s"
text=crt/text.s; if [ "${TEXT:-}" = blood ]; then text=$w/empty.s; else rm "$w/pkg/bound.blood"; fi
python3 build/roots.py "$w"/pkg/*.blood >"$w/pkg/main.blood"
(cd "$w/pkg" && BLOOD_CPU=generic blood build main --emit ir -o ../ir) || { echo "blood refused it" >&2; exit 1; }
python3 build/bare.py "$w/ir" "$w/bare" symbols.txt,symbols-math.txt prim/*.ll
ls "$w"/bare/*.ll prim/*.ll | xargs -P"$(nproc)" -I{} sh -c '"$1/llvm-as" "$2" -o "$3/$(basename "$2").bc"' _ "$bin" {} "$w/bc"
"$bin/llvm-link" -S "$w"/bc/*.bc -o "$w/linked.ll"
python3 build/twice.py "$w/linked.ll" >"$w/all.ll"; "$bin/llvm-as" "$w/all.ll" -o "$w/all.bc"
# what isn't a public name is private from here on, and falls away if nothing uses it
sed -nE 's/^@([A-Za-z0-9_]+) = weak .*/\1/p; s/^define weak .*@([A-Za-z0-9_]+)\(.*/\1/p' prim/*.ll >>"$w/bare/public"
"$bin/opt" -internalize-public-api-file="$w/bare/public" -vectorize-slp=false -passes='internalize,globaldce,default<O2>,globaldce' "$w/all.bc" -o "$w/libc.bc"
cc="$bin/clang -c -O2 -fno-slp-vectorize -march=x86-64 -fPIC -ffunction-sections -fdata-sections -Wno-override-module"
if [ -z "${QUICK:-}" ]; then $cc "$w/libc.bc" -o "$w/libc.o"; else
  # clang optimizes everything a second time, which a quick build leaves out, and makes the machine code in parts, side by side
  "$bin/llvm-split" -j "$(nproc)" -o "$w/part" "$w/libc.bc"; ls "$w"/part* | xargs -P"$(nproc)" -I{} $cc -Xclang -disable-llvm-passes -x ir {} -o {}.o
  "$bin/ld.lld" -r -o "$w/libc.o" "$w"/part*.o
fi
# the names that lead to a form for this processor, and what they are called inside
"$bin/llvm-objcopy" $(sed 's/.*/--redefine-sym &=inner_& --redefine-sym chosen_&=&/' "$w/bare/chosen") "$w/libc.o"
"$bin/clang" -c crt/arch.s -o "$w/arch.o"; "$bin/clang" -c crt/context.s -o "$w/context.o"; "$bin/clang" -c crt/dl.s -o "$w/dl.o"; "$bin/clang" -c "$text" -o "$w/text.o"
"$bin/clang" -c crt/crt1.s -o "$lib/crt1.o"
cp "$lib/crt1.o" "$lib/Scrt1.o"
"$bin/clang" -c crt/rcrt1.s -o "$lib/rcrt1.o"
"$bin/clang" -c "$w/empty.s" -o "$lib/crti.o"; cp "$lib/crti.o" "$lib/crtn.o"
"$bin/clang" -c -O2 -fPIC -Wno-override-module crt/backtrace.ll -o "$w/backtrace.o"
"$bin/llvm-ar" rcs "$lib/libc.a" "$w/libc.o" "$w/arch.o" "$w/text.o" "$w/backtrace.o" "$w/context.o" "$w/dl.o"
for l in m pthread dl rt util resolv crypt; do "$bin/llvm-ar" rcs "$lib/lib$l.a"; done
# the shared library, which is its own loader. Two more names lead to it: src/loader.blood has the rest
"$bin/clang" -c crt/loader.s -o "$w/loader.o"
nm --defined-only "$w/libc.o" "$w/arch.o" "$w/context.o" "$w/dl.o" "$w/loader.o" | awk 'NF==3{print $3}' | sort -u >"$w/names"; python3 build/share.py versions.txt "$w/names" >"$w/versions.map"
nm "$w/libc.o" | python3 build/order.py src/loader.blood src/dl.blood >"$w/order"
for o in libc arch context; do python3 build/older.py "$bin/llvm-readelf" "$bin/llvm-objcopy" versions.txt "$w/$o.o" "$w/$o.so.o"; done
"$bin/ld.lld" -shared --symbol-ordering-file="$w/order" --no-warn-symbol-ordering -soname libc.so.6 -e __blibc_loader -z now -z relro -z separate-code --hash-style=gnu --pack-dyn-relocs=relr --version-script="$w/versions.map" --undefined-version -o "$lib/libc.so.6" "$w/loader.o" "$w/libc.so.o" "$w/arch.so.o" "$w/context.so.o" "$w/dl.o" "$w/text.o"
# nothing may be missing but what the linker or the program supplies
export LC_ALL=C    # sort and comm must agree on an order, whatever the user has set
nm -u "$w/libc.o" "$w/arch.o" "$w/dl.o" "$w/text.o" | awk '$1=="U"{print $2}' | sort -u >"$w/u"; nm --defined-only "$w/libc.o" "$w/arch.o" "$w/dl.o" "$w/text.o" | awk 'NF==3{print $3}' | sort -u >"$w/d"
missing=$(comm -23 "$w/u" "$w/d" | grep -vxE '__(preinit|init|fini)_array_(start|end)|__rela_iplt_(start|end)|_init|_fini|_GLOBAL_OFFSET_TABLE_' || true)
[ -z "$missing" ] || { echo "missing: $missing" >&2; exit 1; }
# the wide registers belong to the _v3 and _v4 functions alone
# these ask v4() themselves, and take their first look without a jump
guarded='strcmp|strncmp|memcmp|bcmp|memset|strlen|memchr|strcpy|stpcpy|__stpcpy|strchr|strchrnul|__strchrnul|index'
wide=$("$bin/llvm-objdump" -d --no-show-raw-insn "$w/libc.o" | awk '/^[0-9a-f]+ <.*>:$/{f=$2} /[yz]mm|\tv[a-z]+ /{print f}' | sort -u | grep -v '_v[34]' | grep -vE "[<.](blc_|c_|inner_)?($guarded)[$>]" || true)
[ -z "$wide" ] || { echo "AVX in functions for every processor: $wide" >&2; exit 1; }
size -t "$w/libc.o" "$w/text.o" | tail -1 | awk '{print $1" bytes of code, "$2+$3" of data"}'
[ -n "${KEEP:-}" ] || rm -rf "$w/bc" "$w/all.bc" "$w/all.ll" "$w/linked.ll"
