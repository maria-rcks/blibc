# on Debian: the program, and libraries of which each breaks one rule
cd /t; g="gcc -O1 -w"; echo 'int usleep(unsigned); int ups; __attribute__((constructor)) static void up(void) { usleep(20000); __atomic_add_fetch(&ups, 1, 5); }' >once.c
echo 'extern int puts(const char *); int ups = 1; const char *const table[] = {"a", "b"}; void *f[] = {puts, &ups}; int g(void) { return ups; }' >good.c
$g -rdynamic probe.c -o probe -Wl,-z,relro; $g -shared -fPIC once.c -o once.so; $g -shared -fPIC good.c -o good.so -Wl,-z,relro,-z,now
$g -shared -fPIC good.c -o stack.so -Wl,-z,execstack; $g -shared -fno-pic -mcmodel=large good.c -o textrel.so -Wl,-z,notext
echo '#include <unistd.h>
__attribute__((constructor)) static void up(void) { write(1, "loaded: " NAME "\n", sizeof NAME + 8); }' >say.c; mkdir -p evil; $g -shared -fPIC -DNAME='"evil"' say.c -o evil/libpick.so; $g -shared -fPIC -DNAME='"system"' say.c -o libpick.so; $g -shared -fPIC -DNAME='"preload"' say.c -o libpre.so
echo '#include <stdio.h>
extern char **environ; int main(void) { for (char **e = environ; *e; e++) puts(*e); }' >show.c; $g show.c -o show; $g show.c -o picks -L. -Wl,--no-as-needed -lpick; $g show.c -o origin -L. -Wl,--no-as-needed -lpick -Wl,-rpath,'$ORIGIN/evil'
