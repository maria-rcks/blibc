/* Linked into a check, this makes the library use its forms for processors without AVX2. */
extern unsigned long __blibc_test_cpu(unsigned long);
__attribute__((constructor(101))) static void plain(void) { __blibc_test_cpu(0); }
