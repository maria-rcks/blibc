# on Debian: the program, and libraries of which each breaks one rule
cd /t; g="gcc -O1 -w"; echo 'int usleep(unsigned); int ups; __attribute__((constructor)) static void up(void) { usleep(20000); __atomic_add_fetch(&ups, 1, 5); }' >once.c
echo 'extern int rand(void); int ups = 1; const char *const table[] = {"a", "b"}; void *f[] = {rand, &ups}; int g(void) { return ups; }' >good.c
$g -rdynamic probe.c -o probe -Wl,-z,relro; $g -shared -fPIC once.c -o once.so; $g -shared -fPIC good.c -o good.so -Wl,-z,relro,-z,now
$g -shared -fPIC good.c -o stack.so -Wl,-z,execstack; $g -shared -fno-pic -mcmodel=large good.c -o textrel.so -Wl,-z,notext
echo '#include <unistd.h>
__attribute__((constructor)) static void up(void) { write(1, "loaded: " NAME "\n", sizeof NAME + 8); }' >say.c; mkdir -p evil; $g -shared -fPIC -DNAME='"evil"' say.c -o evil/libpick.so; $g -shared -fPIC -DNAME='"system"' say.c -o libpick.so; $g -shared -fPIC -DNAME='"preload"' say.c -o libpre.so
echo '#include <stdio.h>
extern char **environ; int main(void) { for (char **e = environ; *e; e++) puts(*e); }' >show.c; $g show.c -o show; $g show.c -o picks -L. -Wl,--no-as-needed -lpick; $g show.c -o origin -L. -Wl,--no-as-needed -lpick -Wl,-rpath,'$ORIGIN/evil'
# for the search byte by byte: with every kind of table, of relocation and of hash between them
gcc -O1 -w sweep.c -o sweep; $g -nostartfiles -shared -fPIC -DSECOND small.c -o second.so; $g -nostartfiles -DSTART small.c -o start; echo 'ONE { global: ups; work; list; local: *; }; TWO { global: own; chosen; both; maybe; table; } ONE;' >small.map
$g -shared -fPIC small.c -o small1.so; $g -shared -fPIC -mtls-dialect=gnu2 -DMORE small.c -o small2.so -Wl,--hash-style=sysv,-z,lazy,-soname,small2.so.1,-rpath,'$ORIGIN/none',--version-script,small.map
$g -shared -fPIC -mtls-dialect=gnu2 -DMORE small.c -o small3.so -Wl,--hash-style=gnu,-z,now,-z,pack-relative-relocs,-Bsymbolic,--disable-new-dtags,-rpath,'$ORIGIN/none',--version-script,small.map
