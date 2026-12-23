# The first instructions of a static program that can move (-static-pie): crt1.s, after it has put
# the distance it was moved into its own pointers. Nothing else can run before that. The two tables
# are those of the ELF gABI: DT_RELA (7, 8) of R_X86_64_RELATIVE, and the packed DT_RELR (36, 35).
	.section .note.GNU-stack,"",@progbits
	.text
	.globl _start
	.type _start,@function
	.hidden _DYNAMIC
	.hidden __ehdr_start
_start:
	endbr64
	xor %ebp, %ebp
	mov %rdx, %r9
	mov %rsp, %r12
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
9:	mov (%r12), %rsi
	lea 8(%r12), %rdx
	and $-16, %rsp
	push %rax
	push %rsp
	xor %r8d, %r8d
	xor %ecx, %ecx
	lea main(%rip), %rdi
	call __libc_start_main
	hlt
	.size _start, .-_start
