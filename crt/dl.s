# dlopen and dlsym look around from where they are called, so they pass their return address on. And the way back out of a
# dlopen that fails: attempt(function, argument, room) calls the function and answers 0, or 1 when throw(room) came between.
	.section .note.GNU-stack,"",@progbits
	.text
	.macro fn name
	.weak \name
	.type \name,@function
\name:
	endbr64
	.endm
	fn dlopen
	mov (%rsp), %rdx
	jmp dlopen_from
	fn dlmopen
	test %rdi, %rdi
	jnz 1f
	mov %rsi, %rdi
	mov %edx, %esi
	mov (%rsp), %rdx
	jmp dlopen_from
1:	xor %eax, %eax
	ret
	fn dlsym
	xor %edx, %edx
	mov (%rsp), %rcx
	jmp dlsym_from
	fn dlvsym
	mov (%rsp), %rcx
	jmp dlsym_from
	.globl __blibc_attempt
	.hidden __blibc_attempt
	.type __blibc_attempt,@function
__blibc_attempt:
	mov %rbx, (%rdx)
	mov %rbp, 8(%rdx)
	mov %r12, 16(%rdx)
	mov %r13, 24(%rdx)
	mov %r14, 32(%rdx)
	mov %r15, 40(%rdx)
	mov %rsp, 48(%rdx)
	mov %rdi, %rax
	mov %rsi, %rdi
	sub $8, %rsp
	call *%rax
	add $8, %rsp
	xor %eax, %eax
	ret
	.globl __blibc_throw
	.hidden __blibc_throw
	.type __blibc_throw,@function
__blibc_throw:
	mov (%rdi), %rbx
	mov 8(%rdi), %rbp
	mov 16(%rdi), %r12
	mov 24(%rdi), %r13
	mov 32(%rdi), %r14
	mov 40(%rdi), %r15
	mov 48(%rdi), %rsp
	mov $1, %eax
	ret
