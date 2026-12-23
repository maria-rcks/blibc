# The first instruction of a program: glibc's own crt1.o works too, and calls the same function.
	.section .note.GNU-stack,"",@progbits
	.text
	.globl _start
	.type _start,@function
_start:
	endbr64
	xor %ebp, %ebp
	mov %rdx, %r9
	mov (%rsp), %rsi
	lea 8(%rsp), %rdx
	and $-16, %rsp
	push %rax
	push %rsp
	xor %r8d, %r8d
	xor %ecx, %ecx
	lea main(%rip), %rdi
	call __libc_start_main
	hlt
	.size _start, .-_start
