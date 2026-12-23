# What can only be said in machine code: jumps out of a call, a new thread's first steps, and the
# return from a signal handler. Written from the x86-64 psABI and the kernel's man pages.
	.section .note.GNU-stack,"",@progbits
	.text
	.macro fn name
	.weak \name
	.type \name,@function
\name:
	endbr64
	.endm

# jmp_buf: rbx rbp r12 r13 r14 r15 rsp rip, then int "mask saved", then the mask at 72. The saved
# rbp, rsp and rip are mixed with the thread's random word at %fs:0x30.
	fn _setjmp
	xor %esi, %esi
	jmp 1f
	fn setjmp
	mov $1, %esi
	jmp 1f
	fn __sigsetjmp
	nop
	.weak sigsetjmp
	.set sigsetjmp, __sigsetjmp
1:	mov %rbx, (%rdi)
	mov %rbp, %rax
	xor %fs:0x30, %rax
	rol $17, %rax
	mov %rax, 8(%rdi)
	mov %r12, 16(%rdi)
	mov %r13, 24(%rdi)
	mov %r14, 32(%rdi)
	mov %r15, 40(%rdi)
	lea 8(%rsp), %rax
	xor %fs:0x30, %rax
	rol $17, %rax
	mov %rax, 48(%rdi)
	mov (%rsp), %rax
	xor %fs:0x30, %rax
	rol $17, %rax
	mov %rax, 56(%rdi)
	mov %esi, 64(%rdi)
	test %esi, %esi
	jz 2f
	lea 72(%rdi), %rdx	# rt_sigprocmask(SIG_BLOCK, 0, &mask, 8)
	xor %edi, %edi
	xor %esi, %esi
	mov $8, %r10d
	mov $14, %eax
	syscall
2:	xor %eax, %eax
	ret

	fn longjmp
	jmp 3f
	fn _longjmp
	jmp 3f
	fn siglongjmp
	jmp 3f
	fn __longjmp_chk
3:	mov %rdi, %r8
	mov %esi, %r9d
	cmpl $0, 64(%r8)
	je 4f
	mov $2, %edi		# rt_sigprocmask(SIG_SETMASK, &mask, 0, 8)
	lea 72(%r8), %rsi
	xor %edx, %edx
	mov $8, %r10d
	mov $14, %eax
	syscall
4:	mov %r9d, %eax
	cmp $1, %eax
	adc $0, %eax
	mov (%r8), %rbx
	mov 16(%r8), %r12
	mov 24(%r8), %r13
	mov 32(%r8), %r14
	mov 40(%r8), %r15
	mov 56(%r8), %rcx
	mov 48(%r8), %rdx
	mov 8(%r8), %rbp
	ror $17, %rcx
	xor %fs:0x30, %rcx
	ror $17, %rdx
	xor %fs:0x30, %rdx
	ror $17, %rbp
	xor %fs:0x30, %rbp
	mov %rdx, %rsp
	jmp *%rcx

	.globl blp_restore_rt
	.hidden blp_restore_rt
	.type blp_restore_rt,@function
blp_restore_rt:
	mov $15, %eax
	syscall

# long blp_clone(flags, stack, ptid, ctid, tls, fn, arg on the stack): fn(arg) runs in the child
	.globl blp_clone
	.hidden blp_clone
	.type blp_clone,@function
blp_clone:
	mov 8(%rsp), %rax
	and $-16, %rsi
	sub $16, %rsi
	mov %rax, (%rsi)
	mov %r9, 8(%rsi)
	mov %rcx, %r10
	mov $56, %eax
	syscall
	test %eax, %eax
	jnz 5f
	xor %ebp, %ebp
	pop %rdi
	pop %rax
	call *%rax
	hlt
5:	ret

# void blp_unmap_exit(base, size): a detached thread frees the stack it stands on
	.globl blp_unmap_exit
	.hidden blp_unmap_exit
	.type blp_unmap_exit,@function
blp_unmap_exit:
	mov $11, %eax
	syscall
	xor %edi, %edi
	mov $60, %eax
	syscall
	hlt

	fn vfork
	pop %rdx
	mov $58, %eax
	syscall
	push %rdx
	cmp $-4095, %rax
	jae 6f
	ret
6:	mov %rax, %rdi
	jmp vfork_failed

	.globl blp_restore_rt_addr
	.hidden blp_restore_rt_addr
blp_restore_rt_addr:
	lea blp_restore_rt(%rip), %rax
	ret

# long blp_cancel_call(flag, n, a, b, c, d, e, f): a system call that a cancelled thread doesn't enter.
# The handler for the cancelling signal looks where the thread was: from `begin` up to and with the
# `syscall` instruction it moves it to `stop`. After that instruction the call has had its effect,
# and its result counts.
	.globl blp_cancel_call
	.hidden blp_cancel_call
	.type blp_cancel_call,@function
blp_cancel_call:
cp_begin:
	cmpl $0, (%rdi)
	jnz cp_stop
	mov %rsi, %rax
	mov %rdx, %rdi
	mov %rcx, %rsi
	mov %r8, %rdx
	mov %r9, %r10
	mov 8(%rsp), %r8
	mov 16(%rsp), %r9
	syscall
cp_end:
	ret
cp_stop:
	mov $0x8000000000000001, %rax
	ret
	.globl blp_cancel_window
	.hidden blp_cancel_window
	.type blp_cancel_window,@function
blp_cancel_window:
	lea cp_begin(%rip), %rax
	test %edi, %edi
	jz 7f
	lea cp_end(%rip), %rax
	cmp $1, %edi
	je 7f
	lea cp_stop(%rip), %rax
7:	ret
