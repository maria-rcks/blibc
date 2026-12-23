/* The letter tables through glibc's own macros, and a failed assertion. */
#include <assert.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
extern char *__progname;
int main(int c, char **v) {
  __progname = "letters";
  for (int i = -128; i < 256; i++) printf("%d %x %d %d\n", i, (*__ctype_b_loc())[i], (*__ctype_tolower_loc())[i], (*__ctype_toupper_loc())[i]);
  for (int i = 0; i < 256; i++) printf("%d%d%d%d%d%d%d%d%d%d%d%d %c", !!isalpha(i), !!isdigit(i), !!isalnum(i), !!isxdigit(i), !!isspace(i), !!isupper(i), !!islower(i), !!isprint(i), !!isgraph(i), !!isblank(i), !!iscntrl(i), !!ispunct(i), i > 32 && i < 127 ? toupper(i) : '.');
  for (int i = 0; i < 256; i++) printf("%d%d%d%d%d%d%d%d%d%d%d%d %d %d\n", !!(isalpha)(i), !!(isdigit)(i), !!(isalnum)(i), !!(isxdigit)(i), !!(isspace)(i), !!(isupper)(i), !!(islower)(i), !!(isprint)(i), !!(isgraph)(i), !!(isblank)(i), !!(iscntrl)(i), !!(ispunct)(i), (toupper)(i), (tolower)(i));
  fflush(stdout); assert(atoi(v[1]) > 1000 && "too small"); return 0;
}
