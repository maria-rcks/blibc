#!/bin/bash
# bench/opponents.sh DIR: fetches what the table compares with, each in its newest release, into DIR:
# glibc, musl and LLVM's libc as Debian's unstable packages, mimalloc, jemalloc and gperftools' tcmalloc built
# from their releases, the allocator programs of mimalloc-bench, and the sources of the real programs. Nothing is installed.
# Needs a machine of its own with gcc, clang, cmake, ninja, autoconf and zstd. A part that is there is kept.
set -uo pipefail; mkdir -p "$1"; cd "$1"
get() { [ -d "$1" ] || { mkdir -p "$1.t" && curl -fsSL --max-time 90 "$2" | tar x"${3:-z}" -C "$1.t" --strip-components=1 && mv "$1.t" "$1"; } || echo "cannot fetch $1"; }
tag() { git ls-remote --tags --refs "https://github.com/$1" 2>/dev/null | sed 's:.*refs/tags/::' | grep -E "$2" | sort -V | tail -1; }
note() { mkdir -p versions; echo "$2" >"versions/$1"; }
mi=$(tag microsoft/mimalloc '^v[0-9.]+$'); je=$(tag jemalloc/jemalloc '^[0-9.]+$'); tc=$(tag gperftools/gperftools '^gperftools-[0-9.]+$'); lua=$(tag lua/lua '^v5[0-9.]+$'); zs=$(tag facebook/zstd '^v[0-9.]+$'); re=$(tag redis/redis '^[0-9.]+$')
( D=http://deb.debian.org/debian; mkdir -p deb; cd deb; [ -s P ] || curl -fsSL --max-time 60 $D/dists/sid/main/binary-amd64/Packages.xz | xz -d >P
  llvm=$(awk '$1=="Package:"&&$2~/^libllvmlibc-[0-9]+-dev$/{print $2}' P | sort -V | tail -1)
  for p in libc6 libc6-dev libgcc-s1 musl musl-dev $llvm; do n=${p/#libllvmlibc*/llvm}; set -- $(awk -v p="$p" '$1=="Package:"{n=$2} $1=="Version:"{v=$2} $1=="Filename:"&&n==p{print v, $2}' P | tail -1); echo "$1" >"$n.version"; [ -d "$n" ] || { curl -fsSL --max-time 90 "$D/$2" -o "$n.deb" && mkdir -p "$n" && dpkg -x "$n.deb" "$n"; } & done; wait
  cd ..; note glibc "$(cat deb/libc6.version)"; note musl "$(cat deb/musl.version)"; note llvm "$(cat deb/llvm.version)" ) &
( get mimalloc "https://github.com/microsoft/mimalloc/archive/refs/tags/$mi.tar.gz"; [ -f mimalloc/b/libmimalloc.a ] || { cmake -S mimalloc -B mimalloc/b -G Ninja -DCMAKE_BUILD_TYPE=Release -DMI_BUILD_TESTS=OFF && ninja -C mimalloc/b; } >/dev/null; note mimalloc "$mi" ) &
( get jemalloc "https://github.com/jemalloc/jemalloc/releases/download/$je/jemalloc-$je.tar.bz2" j; cd jemalloc && { [ -f lib/libjemalloc.a ] || { ./configure && make -j8; } >/dev/null 2>&1; }; cd ..; note jemalloc "$je" ) &
( get tcmalloc "https://github.com/gperftools/gperftools/releases/download/$tc/$tc.tar.gz"; cd tcmalloc && { [ -f .libs/libtcmalloc_minimal.a ] || { ./configure --enable-minimal --disable-debugalloc && make -j8; } >/dev/null 2>&1; }; cd ..; note tcmalloc "$tc" ) &
( [ -d mimalloc-bench ] || git clone -q --depth 1 https://github.com/daanx/mimalloc-bench ) &
( get lua "https://github.com/lua/lua/archive/refs/tags/$lua.tar.gz"; note lua "$lua" ) &
( get zstd "https://github.com/facebook/zstd/archive/refs/tags/$zs.tar.gz"; note zstd "$zs" ) &
( get redis "https://github.com/redis/redis/archive/refs/tags/$re.tar.gz"; note redis "$re" ) &
( y=$(curl -fsSL --max-time 30 https://www.sqlite.org/download.html | grep -oE '20[0-9]+/sqlite-autoconf-[0-9]+\.tar\.gz' | head -1); get sqlite "https://www.sqlite.org/$y"; note sqlite "$(basename "$y" .tar.gz)" ) &
( y=$(curl -fsSL --max-time 30 https://busybox.net/downloads/ | grep -oE 'busybox-1\.[0-9]+\.[0-9]+\.tar\.bz2' | sort -Vu | tail -1); get busybox "https://busybox.net/downloads/$y" j; note busybox "$(basename "$y" .tar.bz2)" ) &
wait; tail -n +1 versions/* | awk '/==>/{n=$2;next} NF{sub(".*/","",n); print n, $0}'
