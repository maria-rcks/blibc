# getcontext and its relatives. A member of libc.a of its own, so that only programs that call them contain them.
# Written from the kernel's ucontext_t and the x86-64 psABI.
	.section .note.GNU-stack,"",@progbits
	.text
	.macro fn name
	.weak \name
	.type \name,@function
\name:
	endbr64
	.endm

# Saved contexts, in the kernel's own layout of a ucontext_t: the registers from byte 40 on, the pointer to the state
# of floating point at 224, the mask of signals at 296, that state at 424.
	fn getcontext
	mov %rbx, 128(%rdi)
	mov %rbp, 120(%rdi)
	mov %r12, 72(%rdi)
	mov %r13, 80(%rdi)
	mov %r14, 88(%rdi)
	mov %r15, 96(%rdi)
	movq $0, 144(%rdi)
	mov (%rsp), %rax
	mov %rax, 168(%rdi)
	lea 8(%rsp), %rax
	mov %rax, 160(%rdi)
	lea 424(%rdi), %rax
	mov %rax, 224(%rdi)
	fnstenv (%rax)
	fldenv (%rax)
	stmxcsr 24(%rax)
	lea 296(%rdi), %rdx
	xor %edi, %edi
	xor %esi, %esi
	mov $8, %r10d
	mov $14, %eax
	syscall
	xor %eax, %eax
	ret

	fn setcontext
	mov %rdi, %r8
	lea 296(%rdi), %rsi
	mov $2, %edi
	xor %edx, %edx
	mov $8, %r10d
	mov $14, %eax
	syscall
	mov %r8, %rdx
4:	mov 224(%rdx), %rax
	fldenv (%rax)
	ldmxcsr 24(%rax)
	mov 160(%rdx), %rsp
	mov 128(%rdx), %rbx
	mov 120(%rdx), %rbp
	mov 72(%rdx), %r12
	mov 80(%rdx), %r13
	mov 88(%rdx), %r14
	mov 96(%rdx), %r15
	mov 168(%rdx), %r11
	mov 104(%rdx), %rdi
	mov 112(%rdx), %rsi
	mov 152(%rdx), %rcx
	mov 40(%rdx), %r8
	mov 48(%rdx), %r9
	mov 136(%rdx), %rdx
	xor %eax, %eax
	jmp *%r11

	fn swapcontext
	mov %rbx, 128(%rdi)
	mov %rbp, 120(%rdi)
	mov %r12, 72(%rdi)
	mov %r13, 80(%rdi)
	mov %r14, 88(%rdi)
	mov %r15, 96(%rdi)
	movq $0, 144(%rdi)
	mov (%rsp), %rax
	mov %rax, 168(%rdi)
	lea 8(%rsp), %rax
	mov %rax, 160(%rdi)
	lea 424(%rdi), %rax
	mov %rax, 224(%rdi)
	fnstenv (%rax)
	fldenv (%rax)
	stmxcsr 24(%rax)
	mov %rsi, %r8
	lea 296(%rdi), %rdx
	lea 296(%rsi), %rsi
	mov $2, %edi
	mov $8, %r10d
	mov $14, %eax
	syscall
	mov %r8, %rdx
	jmp 4b

# makecontext(context, function, count, arguments...): six in registers, the rest on the new stack, and under it
# where to go when the function returns
	fn makecontext
	push %rbx
	mov %rdi, %rbx
	mov 16(%rdi), %rax
	add 32(%rdi), %rax
	movslq %edx, %r11
	lea -6(%r11), %r10
	test %r10, %r10
	jg 1f
	xor %r10d, %r10d
1:	lea 1(%r10), %rdi
	shl $3, %rdi
	sub %rdi, %rax
	and $-16, %rax
	sub $8, %rax
	mov %rsi, 168(%rbx)
	mov %rax, 160(%rbx)
	lea context_over(%rip), %rdi
	mov %rdi, (%rax)
	mov 8(%rbx), %rdi
	mov %rdi, 128(%rbx)
	mov %rcx, 104(%rbx)
	mov %r8, 112(%rbx)
	mov %r9, 136(%rbx)
	mov 16(%rsp), %rdi
	mov %rdi, 152(%rbx)
	mov 24(%rsp), %rdi
	mov %rdi, 40(%rbx)
	mov 32(%rsp), %rdi
	mov %rdi, 48(%rbx)
	xor %edi, %edi
2:	cmp %r10, %rdi
	jge 3f
	mov 40(%rsp,%rdi,8), %rsi
	mov %rsi, 8(%rax,%rdi,8)
	inc %rdi
	jmp 2b
3:	pop %rbx
	ret
context_over:
	mov %rbx, %rdi
	and $-16, %rsp
	test %rdi, %rdi
	jz 1f
	call setcontext
1:	xor %edi, %edi
	call exit
	hlt
