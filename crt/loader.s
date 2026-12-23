# The first instructions of libc.so.6 when the kernel starts it as a program's loader. They put the distance the
# file was moved into its own pointers, as rcrt1.s does, and then the loader runs as ordinary code. It answers with
# the program's first instruction, which finds the stack as the kernel left it, and in %rdx what to run at the end.
	.section .note.GNU-stack,"",@progbits
	.text
	.globl __blibc_loader
	.hidden __blibc_loader
	.type __blibc_loader,@function
	.hidden _DYNAMIC
	.hidden __ehdr_start
	.hidden __blibc_loader_start
	.hidden __blibc_loader_end
__blibc_loader:
	endbr64
	xor %ebp, %ebp
	mov %rsp, %r12
	and $-16, %rsp
	lea __ehdr_start(%rip), %rbx
	lea _DYNAMIC(%rip), %rax
	xor %ecx, %ecx
	xor %esi, %esi
	xor %r8d, %r8d
	xor %r10d, %r10d
1:	mov (%rax), %rdx
	mov 8(%rax), %rdi
	add $16, %rax
	cmp $7, %rdx
	cmove %rdi, %rsi
	cmp $8, %rdx
	cmove %rdi, %rcx
	cmp $36, %rdx
	cmove %rdi, %r8
	cmp $35, %rdx
	cmove %rdi, %r10
	test %rdx, %rdx
	jnz 1b
	add %rbx, %rsi
	add %rsi, %rcx
2:	cmp %rcx, %rsi
	jae 4f
	cmpl $8, 8(%rsi)
	jne 3f
	mov (%rsi), %rdi
	mov 16(%rsi), %rax
	add %rbx, %rax
	mov %rax, (%rbx,%rdi)
3:	add $24, %rsi
	jmp 2b
4:	add %rbx, %r8
	add %r8, %r10
5:	cmp %r10, %r8
	jae 9f
	mov (%r8), %rax
	add $8, %r8
	test $1, %al
	jnz 6f
	lea (%rbx,%rax), %rdi
	add %rbx, (%rdi)
	add $8, %rdi
	jmp 5b
6:	mov %rdi, %rdx
7:	shr %rax
	jz 8f
	test $1, %al
	jz 10f
	add %rbx, (%rdx)
10:	add $8, %rdx
	jmp 7b
8:	add $504, %rdi
	jmp 5b
9:	mov %r12, %rdi
	mov %rbx, %rsi
	lea _DYNAMIC(%rip), %rdx
	call __blibc_loader_start
	mov %rax, %r11
	mov %r12, %rsp
	lea __blibc_loader_end(%rip), %rdx
	xor %ebx, %ebx
	xor %ecx, %ecx
	xor %esi, %esi
	xor %edi, %edi
	xor %r8d, %r8d
	xor %r9d, %r9d
	xor %r10d, %r10d
	xor %r12d, %r12d
	jmp *%r11
	.size __blibc_loader, .-__blibc_loader

# A thread-local variable's place by descriptor, when the place is fixed: every register but %rax is the caller's.
	.globl __blibc_tls_fixed
	.hidden __blibc_tls_fixed
	.type __blibc_tls_fixed,@function
__blibc_tls_fixed:
	endbr64
	mov 8(%rax), %rax
	ret
	.size __blibc_tls_fixed, .-__blibc_tls_fixed

# Where a call goes whose function wasn't found when the file was bound. The psABI's table of calls has pushed the
# module's record and the number of the relocation: the loader says what is missing, and ends.
	.globl __blibc_late
	.hidden __blibc_late
	.hidden __blibc_loader_late
	.type __blibc_late,@function
__blibc_late:
	endbr64
	pop %rdi
	pop %rsi
	and $-16, %rsp
	call __blibc_loader_late
	hlt
	.size __blibc_late, .-__blibc_late

# backtrace of the shared library. A static program gets crt/backtrace.ll instead
	.globl backtrace
	.type backtrace,@function
backtrace:
	endbr64
	jmp backtrace_late
	.size backtrace, .-backtrace
