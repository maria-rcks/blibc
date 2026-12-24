# The functions for texts and memory that programs call by name, in three forms: for every processor (_v1), with AVX2 (_v3) and
# with AVX-512 (_v4). A program's start or its loader binds the name to one of them (build/bare.py, CHOSEN).
#
# They are machine code because of their first few instructions. Nearly all calls end within 32 bytes, in five to eight cycles, and
# one instruction or jump too much is a tenth of that. src/string.blood has the same functions in Blood, which the library itself
# calls, and check/strings.c holds both against the system's.
#
# All of them: a first look at 16, 32 or 64 bytes from the start, if they lie on one page. A read may go past a text's end, but never onto
# the next page. Then looks at multiples of that size, and then four at once. AVX2 leaves by vzeroupper; AVX-512 uses the registers
# from 16 on, which need no clearing.
	.section .note.GNU-stack,"",@progbits
# from these sizes on, copies and fills go to blc_memcpy_far and blc_memset_far in src/levels.blood, which use the processor's own string
# instructions. Below, the loops here are faster
	.set COPY_PLAIN, 2048
	.set COPY_WIDE, 40960
	.set FILL_PLAIN, 16384
	.set FILL_WIDE, 1 << 20

	.macro fn name
	.section .text.\name,"ax",@progbits
	.globl \name
	.hidden \name
	.type \name,@function
	.p2align 6
\name:
	.endm
	.macro end name
	.size \name, .-\name
	.endm
	.macro out3
	vzeroupper
	ret
	.endm
# tzcnt, which processors without it take for bsf: the same, as long as a bit is set
	.macro first from, to
	rep bsf \from, \to
	.endm

# ------------------------------------------------------------------ strlen

	fn blc_strlen_v1
	mov %edi, %eax
	pxor %xmm0, %xmm0
	and $0xfff, %eax
	cmp $0xff0, %eax
	ja 5f
	movdqu (%rdi), %xmm1
	pcmpeqb %xmm0, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	je 1f
	first %eax, %eax
	ret
5:	mov %rdi, %rdx
	mov %edi, %ecx
	and $-16, %rdx
	movdqa (%rdx), %xmm1
	pcmpeqb %xmm0, %xmm1
	pmovmskb %xmm1, %eax
	and $15, %ecx
	shr %cl, %eax
	test %eax, %eax
	je 1f
	first %eax, %eax
	ret
	.p2align 4
1:	mov %rdi, %rdx
	or $15, %rdx
	# as long as nothing is found, the result of a look is the zero for the next one
	.irp i, 1, 17, 33, 49, 65, 81, 97
	pcmpeqb \i(%rdx), %xmm0
	pmovmskb %xmm0, %eax
	test %eax, %eax
	jne 10\i\()f
	.endr
	pcmpeqb 113(%rdx), %xmm0
	pmovmskb %xmm0, %eax
	test %eax, %eax
	jne 10113f
	add $129, %rdx
	and $-128, %rdx
	.p2align 5
2:	movdqa (%rdx), %xmm1
	movdqa 32(%rdx), %xmm2
	pminub 16(%rdx), %xmm1
	pminub 48(%rdx), %xmm2
	pminub 64(%rdx), %xmm1
	pminub 80(%rdx), %xmm2
	pminub 96(%rdx), %xmm1
	pminub 112(%rdx), %xmm2
	pminub %xmm2, %xmm1
	pcmpeqb %xmm0, %xmm1
	pmovmskb %xmm1, %eax
	sub $-128, %rdx
	test %eax, %eax
	je 2b
	sub $129, %rdx
	.irp i, 1, 17, 33, 49, 65, 81, 97
	pcmpeqb \i(%rdx), %xmm0
	pmovmskb %xmm0, %eax
	test %eax, %eax
	jne 10\i\()f
	.endr
	pcmpeqb 113(%rdx), %xmm0
	pmovmskb %xmm0, %eax
	.irp i, 113, 1, 17, 33, 49, 65, 81, 97
10\i:	sub %rdi, %rdx
	first %eax, %eax
	lea \i(%rdx,%rax), %rax
	ret
	.endr
	end blc_strlen_v1

	fn blc_strlen_v3
	mov %edi, %eax
	vpxor %xmm0, %xmm0, %xmm0
	and $0xfff, %eax
	cmp $0xfe0, %eax
	ja 5f
	vpcmpeqb (%rdi), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	je 1f
	tzcnt %eax, %eax
	out3
5:	mov %rdi, %rdx
	and $-32, %rdx
	vpcmpeqb (%rdx), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	shrx %edi, %eax, %eax
	test %eax, %eax
	je 1f
	tzcnt %eax, %eax
	out3
	.p2align 4
1:	mov %rdi, %rdx
	or $31, %rdx
	.irp i, 1, 33, 65, 97
	vpcmpeqb \i(%rdx), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	jne 10\i\()f
	.endr
	add $129, %rdx
	and $-128, %rdx
	.p2align 5
2:	vmovdqa (%rdx), %ymm1
	vmovdqa 64(%rdx), %ymm2
	vpminub 32(%rdx), %ymm1, %ymm1
	vpminub 96(%rdx), %ymm2, %ymm2
	vpminub %ymm2, %ymm1, %ymm1
	vpcmpeqb %ymm0, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	sub $-128, %rdx
	test %eax, %eax
	je 2b
	sub $129, %rdx
	.irp i, 1, 33, 65
	vpcmpeqb \i(%rdx), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	jne 10\i\()f
	.endr
	vpcmpeqb 97(%rdx), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	jmp 1097f
	.irp i, 1, 33, 65, 97
10\i:	sub %rdi, %rdx
	tzcnt %eax, %eax
	lea \i(%rdx,%rax), %rax
	out3
	.endr
	end blc_strlen_v3

	fn blc_strlen_v4
	mov %edi, %eax
	vpxorq %xmm16, %xmm16, %xmm16
	and $0xfff, %eax
	cmp $0xfc0, %eax
	ja 5f
	vpcmpeqb (%rdi), %zmm16, %k0
	kmovq %k0, %rax
	test %rax, %rax
	je 1f
	tzcnt %rax, %rax
	ret
5:	mov %rdi, %rdx
	and $-64, %rdx
	vpcmpeqb (%rdx), %zmm16, %k0
	kmovq %k0, %rax
	shrx %rdi, %rax, %rax
	test %rax, %rax
	je 1f
	tzcnt %rax, %rax
	ret
	.p2align 4
1:	mov %rdi, %rdx
	or $63, %rdx
	.irp i, 1, 65, 129, 193
	vpcmpeqb \i(%rdx), %zmm16, %k0
	kmovq %k0, %rax
	test %rax, %rax
	jne 10\i\()f
	.endr
	add $257, %rdx
	and $-256, %rdx
	.p2align 5
2:	vmovdqa64 (%rdx), %zmm17
	vmovdqa64 128(%rdx), %zmm18
	vpminub 64(%rdx), %zmm17, %zmm17
	vpminub 192(%rdx), %zmm18, %zmm18
	vpminub %zmm18, %zmm17, %zmm17
	vptestnmb %zmm17, %zmm17, %k0
	add $256, %rdx
	kortestq %k0, %k0
	je 2b
	sub $257, %rdx
	.irp i, 1, 65, 129
	vpcmpeqb \i(%rdx), %zmm16, %k0
	kmovq %k0, %rax
	test %rax, %rax
	jne 10\i\()f
	.endr
	vpcmpeqb 193(%rdx), %zmm16, %k0
	kmovq %k0, %rax
	jmp 10193f
	.irp i, 1, 65, 129, 193
10\i:	sub %rdi, %rdx
	tzcnt %rax, %rax
	lea \i(%rdx,%rax), %rax
	ret
	.endr
	end blc_strlen_v4

# ------------------------------------------------------------------ memchr

	fn blc_memchr_v1
	test %rdx, %rdx
	je 9f
	movd %esi, %xmm0
	mov %edi, %eax
	punpcklbw %xmm0, %xmm0
	and $0xfff, %eax
	pshuflw $0, %xmm0, %xmm0
	punpcklqdq %xmm0, %xmm0
	cmp $0xff0, %eax
	ja 5f
	movdqu (%rdi), %xmm1
	pcmpeqb %xmm0, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	je 1f
4:	first %eax, %eax
	cmp %rax, %rdx
	jbe 9f
	add %rdi, %rax
	ret
9:	xor %eax, %eax
	ret
1:	cmp $16, %rdx
	jbe 9b
	jmp 6f
5:	mov %rdi, %r8
	mov %edi, %ecx
	and $-16, %r8
	and $15, %ecx
	movdqa (%r8), %xmm1
	pcmpeqb %xmm0, %xmm1
	pmovmskb %xmm1, %eax
	shr %cl, %eax
	test %eax, %eax
	jne 4b
	mov $16, %eax
	sub %ecx, %eax
	cmp %rax, %rdx
	jbe 0f
	# from here on %r8 is a multiple of 16, and %rdx how many bytes there are from it
6:	mov %rdi, %r8
	or $15, %r8
	add $1, %r8
	add %rdi, %rdx
	sub %r8, %rdx
	.p2align 4
3:	.irp i, 0, 16, 32, 48
	movdqa \i(%r8), %xmm1
	pcmpeqb %xmm0, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	jne 10\i\()f
	cmp $\i+16, %rdx
	jbe 0f
	.endr
	# on at a multiple of 64, and of 128 after four more looks
	lea 64(%r8), %r9
	and $-64, %r9
	add %r8, %rdx
	sub %r9, %rdx
	mov %r9, %r8
	test $64, %r9b
	jne 3b
	.p2align 5
2:	movdqa (%r9), %xmm1
	movdqa 16(%r9), %xmm2
	movdqa 32(%r9), %xmm3
	movdqa 48(%r9), %xmm4
	pcmpeqb %xmm0, %xmm1
	pcmpeqb %xmm0, %xmm2
	pcmpeqb %xmm0, %xmm3
	pcmpeqb %xmm0, %xmm4
	movdqa 64(%r9), %xmm5
	movdqa 80(%r9), %xmm6
	por %xmm2, %xmm1
	por %xmm4, %xmm3
	movdqa 96(%r9), %xmm7
	movdqa 112(%r9), %xmm2
	pcmpeqb %xmm0, %xmm5
	pcmpeqb %xmm0, %xmm6
	pcmpeqb %xmm0, %xmm7
	pcmpeqb %xmm0, %xmm2
	por %xmm5, %xmm1
	por %xmm6, %xmm3
	por %xmm7, %xmm1
	por %xmm2, %xmm3
	por %xmm3, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	jne 7f
	sub $-128, %r9
	sub $128, %rdx
	ja 2b
0:	xor %eax, %eax
	ret
7:	mov %r9, %r8
	jmp 3b
	.irp i, 0, 16, 32, 48
10\i:	first %eax, %eax
	.if \i
	add $\i, %eax
	.endif
	cmp %rax, %rdx
	jbe 0b
	add %r8, %rax
	ret
	.endr
	end blc_memchr_v1

	fn blc_memchr_v3
	test %rdx, %rdx
	je 9f
	vmovd %esi, %xmm0
	mov %edi, %eax
	vpbroadcastb %xmm0, %ymm0
	and $0xfff, %eax
	cmp $0xfe0, %eax
	ja 5f
	vpcmpeqb (%rdi), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	je 1f
4:	tzcnt %eax, %eax
	vzeroupper
	cmp %rax, %rdx
	jbe 9f
	add %rdi, %rax
	ret
9:	xor %eax, %eax
	ret
1:	cmp $32, %rdx
	jbe 0f
	jmp 6f
0:	xor %eax, %eax
	out3
5:	mov %rdi, %r8
	mov %edi, %ecx
	and $-32, %r8
	and $31, %ecx
	vpcmpeqb (%r8), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	shrx %ecx, %eax, %eax
	test %eax, %eax
	jne 4b
	mov $32, %eax
	sub %ecx, %eax
	cmp %rax, %rdx
	jbe 0b
6:	mov %rdi, %r8
	or $31, %r8
	add $1, %r8
	add %rdi, %rdx
	sub %r8, %rdx
	.p2align 4
3:	.irp i, 0, 32, 64, 96
	vpcmpeqb \i(%r8), %ymm0, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	jne 10\i\()f
	cmp $\i+32, %rdx
	jbe 0b
	.endr
	lea 128(%r8), %r9
	and $-128, %r9
	add %r8, %rdx
	sub %r9, %rdx
	.p2align 5
2:	vpcmpeqb (%r9), %ymm0, %ymm1
	vpcmpeqb 32(%r9), %ymm0, %ymm2
	vpcmpeqb 64(%r9), %ymm0, %ymm3
	vpcmpeqb 96(%r9), %ymm0, %ymm4
	vpor %ymm2, %ymm1, %ymm1
	vpor %ymm4, %ymm3, %ymm3
	vpor %ymm3, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	jne 7f
	sub $-128, %r9
	sub $128, %rdx
	ja 2b
	jmp 0b
7:	mov %r9, %r8
	jmp 3b
	.irp i, 0, 32, 64, 96
10\i:	tzcnt %eax, %eax
	.if \i
	add $\i, %eax
	.endif
	vzeroupper
	cmp %rax, %rdx
	jbe 9b
	add %r8, %rax
	ret
	.endr
	end blc_memchr_v3

	fn blc_memchr_v4
	test %rdx, %rdx
	je 9f
	vpbroadcastb %esi, %zmm16
	mov %edi, %eax
	and $0xfff, %eax
	cmp $0xfc0, %eax
	ja 5f
	vpcmpeqb (%rdi), %zmm16, %k0
	kmovq %k0, %rax
	test %rax, %rax
	je 1f
4:	tzcnt %rax, %rax
	cmp %rax, %rdx
	jbe 9f
	add %rdi, %rax
	ret
9:	xor %eax, %eax
	ret
5:	mov %rdi, %r8
	and $-64, %r8
	vpcmpeqb (%r8), %zmm16, %k0
	kmovq %k0, %rax
	shrx %rdi, %rax, %rax
	test %rax, %rax
	jne 4b
	mov %edi, %ecx
	or $-64, %ecx
	neg %ecx
	cmp %rcx, %rdx
	jbe 9b
	jmp 6f
1:	cmp $64, %rdx
	jbe 9b
	# on at the next multiple of 64; %rdx is how many bytes there are from it
6:	mov %rdi, %r8
	or $63, %r8
	add $1, %r8
	add %rdi, %rdx
	sub %r8, %rdx
	.p2align 4
3:	.irp i, 0, 64, 128, 192
	vpcmpeqb \i(%r8), %zmm16, %k0
	kmovq %k0, %rax
	test %rax, %rax
	jne 10\i\()f
	cmp $\i+64, %rdx
	jbe 9b
	.endr
	lea 256(%r8), %r9
	and $-256, %r9
	add %r8, %rdx
	sub %r9, %rdx
	.p2align 5
2:	vpxorq (%r9), %zmm16, %zmm17
	vpxorq 64(%r9), %zmm16, %zmm18
	vpxorq 128(%r9), %zmm16, %zmm19
	vpxorq 192(%r9), %zmm16, %zmm20
	vpminub %zmm18, %zmm17, %zmm17
	vpminub %zmm20, %zmm19, %zmm19
	vpminub %zmm19, %zmm17, %zmm17
	vptestnmb %zmm17, %zmm17, %k0
	kortestq %k0, %k0
	jne 7f
	add $256, %r9
	sub $256, %rdx
	ja 2b
	xor %eax, %eax
	ret
7:	mov %r9, %r8
	jmp 3b
	.irp i, 0, 64, 128, 192
10\i:	tzcnt %rax, %rax
	.if \i
	add $\i, %eax
	.endif
	cmp %rax, %rdx
	jbe 9b
	add %r8, %rax
	ret
	.endr
	end blc_memchr_v4

# ------------------------------------------------------------------ strchr and strchrnul

# the place is in %rax: strchr answers 0 when it is the text's end and not the byte
	.macro place only
	.if \only
	xor %ecx, %ecx
	cmp %sil, (%rax)
	cmovne %rcx, %rax
	.endif
	.endm

	.macro seek1 name, only
	fn \name
	movd %esi, %xmm0
	mov %edi, %eax
	punpcklbw %xmm0, %xmm0
	and $0xfff, %eax
	pshuflw $0, %xmm0, %xmm0
	pxor %xmm5, %xmm5
	punpcklqdq %xmm0, %xmm0
	cmp $0xff0, %eax
	ja 5f
	movdqu (%rdi), %xmm1
	movdqa %xmm1, %xmm2
	pcmpeqb %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm2
	por %xmm2, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	je 1f
4:	first %eax, %eax
	add %rdi, %rax
	place \only
	ret
5:	mov %rdi, %rdx
	mov %edi, %ecx
	and $-16, %rdx
	movdqa (%rdx), %xmm1
	movdqa %xmm1, %xmm2
	pcmpeqb %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm2
	por %xmm2, %xmm1
	pmovmskb %xmm1, %eax
	and $15, %ecx
	shr %cl, %eax
	test %eax, %eax
	jne 4b
1:	or $15, %rdi
	.irp i, 1, 17, 33, 49
	movdqa \i(%rdi), %xmm1
	movdqa %xmm1, %xmm2
	pcmpeqb %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm2
	por %xmm2, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	jne .L\name\()_\i
	.endr
	add $65, %rdi
	and $-64, %rdi
	.p2align 5
2:	movdqa (%rdi), %xmm1
	movdqa 16(%rdi), %xmm2
	movdqa 32(%rdi), %xmm3
	movdqa 48(%rdi), %xmm4
	movdqa %xmm1, %xmm6
	movdqa %xmm2, %xmm7
	pminub %xmm3, %xmm6
	pminub %xmm4, %xmm7
	pcmpeqb %xmm0, %xmm1
	pcmpeqb %xmm0, %xmm2
	pcmpeqb %xmm0, %xmm3
	pcmpeqb %xmm0, %xmm4
	pminub %xmm7, %xmm6
	por %xmm2, %xmm1
	por %xmm4, %xmm3
	pcmpeqb %xmm5, %xmm6
	por %xmm3, %xmm1
	por %xmm6, %xmm1
	pmovmskb %xmm1, %eax
	add $64, %rdi
	test %eax, %eax
	je 2b
	sub $65, %rdi
	.irp i, 1, 17, 33, 49
	movdqa \i(%rdi), %xmm1
	movdqa %xmm1, %xmm2
	pcmpeqb %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm2
	por %xmm2, %xmm1
	pmovmskb %xmm1, %eax
	test %eax, %eax
	jne .L\name\()_\i
	.endr
	.irp i, 1, 17, 33, 49
.L\name\()_\i:	first %eax, %eax
	lea \i(%rdi,%rax), %rax
	place \only
	ret
	.endr
	end \name
	.endm
	seek1 blc_strchr_v1, 1
	seek1 blc_strchrnul_v1, 0

	.macro seek3 name, only
	fn \name
	vmovd %esi, %xmm0
	mov %edi, %eax
	vpbroadcastb %xmm0, %ymm0
	and $0xfff, %eax
	vpxor %xmm5, %xmm5, %xmm5
	cmp $0xfe0, %eax
	ja 5f
	vpcmpeqb (%rdi), %ymm0, %ymm1
	vpcmpeqb (%rdi), %ymm5, %ymm2
	vpor %ymm2, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	je 1f
4:	tzcnt %eax, %eax
	add %rdi, %rax
	place \only
	out3
5:	mov %rdi, %rdx
	and $-32, %rdx
	vpcmpeqb (%rdx), %ymm0, %ymm1
	vpcmpeqb (%rdx), %ymm5, %ymm2
	vpor %ymm2, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	shrx %edi, %eax, %eax
	test %eax, %eax
	jne 4b
1:	or $31, %rdi
	.irp i, 1, 33, 65, 97
	vpcmpeqb \i(%rdi), %ymm0, %ymm1
	vpcmpeqb \i(%rdi), %ymm5, %ymm2
	vpor %ymm2, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	jne .L\name\()_\i
	.endr
	add $129, %rdi
	and $-128, %rdi
	.p2align 5
2:	vmovdqa (%rdi), %ymm1
	vmovdqa 32(%rdi), %ymm2
	vpcmpeqb %ymm0, %ymm1, %ymm6
	vpcmpeqb %ymm0, %ymm2, %ymm7
	vpcmpeqb 64(%rdi), %ymm0, %ymm8
	vpcmpeqb 96(%rdi), %ymm0, %ymm9
	vpminub 64(%rdi), %ymm1, %ymm1
	vpminub 96(%rdi), %ymm2, %ymm2
	vpor %ymm6, %ymm7, %ymm6
	vpor %ymm8, %ymm9, %ymm8
	vpminub %ymm1, %ymm2, %ymm1
	vpor %ymm6, %ymm8, %ymm6
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpor %ymm1, %ymm6, %ymm1
	vpmovmskb %ymm1, %eax
	sub $-128, %rdi
	test %eax, %eax
	je 2b
	sub $129, %rdi
	.irp i, 1, 33, 65, 97
	vpcmpeqb \i(%rdi), %ymm0, %ymm1
	vpcmpeqb \i(%rdi), %ymm5, %ymm2
	vpor %ymm2, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	test %eax, %eax
	jne .L\name\()_\i
	.endr
	.irp i, 1, 33, 65, 97
.L\name\()_\i:	tzcnt %eax, %eax
	lea \i(%rdi,%rax), %rax
	place \only
	out3
	.endr
	end \name
	.endm
	seek3 blc_strchr_v3, 1
	seek3 blc_strchrnul_v3, 0

# a byte that is %c or zero: the smaller of the byte and its difference from %c is zero
	.macro seek4 name, only
	fn \name
	mov %edi, %eax
	vpbroadcastb %esi, %zmm16
	and $0xfff, %eax
	cmp $0xfc0, %eax
	ja 5f
	vmovdqu64 (%rdi), %zmm17
	vpxorq %zmm17, %zmm16, %zmm18
	vpminub %zmm17, %zmm18, %zmm18
	vptestnmb %zmm18, %zmm18, %k0
	kmovq %k0, %rax
	test %rax, %rax
	je 1f
4:	tzcnt %rax, %rax
	add %rdi, %rax
	place \only
	ret
5:	mov %rdi, %rdx
	and $-64, %rdx
	vmovdqa64 (%rdx), %zmm17
	vpxorq %zmm17, %zmm16, %zmm18
	vpminub %zmm17, %zmm18, %zmm18
	vptestnmb %zmm18, %zmm18, %k0
	kmovq %k0, %rax
	shrx %rdi, %rax, %rax
	test %rax, %rax
	jne 4b
1:	or $63, %rdi
	.irp i, 1, 65, 129, 193
	vmovdqa64 \i(%rdi), %zmm17
	vpxorq %zmm17, %zmm16, %zmm18
	vpminub %zmm17, %zmm18, %zmm18
	vptestnmb %zmm18, %zmm18, %k0
	kmovq %k0, %rax
	test %rax, %rax
	jne .L\name\()_\i
	.endr
	add $257, %rdi
	and $-256, %rdi
	.p2align 5
2:	vmovdqa64 (%rdi), %zmm17
	vmovdqa64 64(%rdi), %zmm19
	vmovdqa64 128(%rdi), %zmm21
	vmovdqa64 192(%rdi), %zmm23
	vpxorq %zmm17, %zmm16, %zmm18
	vpxorq %zmm19, %zmm16, %zmm20
	vpxorq %zmm21, %zmm16, %zmm22
	vpxorq %zmm23, %zmm16, %zmm24
	vpminub %zmm17, %zmm19, %zmm17
	vpminub %zmm21, %zmm23, %zmm21
	vpminub %zmm18, %zmm20, %zmm18
	vpminub %zmm22, %zmm24, %zmm22
	vpminub %zmm17, %zmm21, %zmm17
	vpminub %zmm18, %zmm22, %zmm18
	vpminub %zmm17, %zmm18, %zmm17
	vptestnmb %zmm17, %zmm17, %k0
	add $256, %rdi
	kortestq %k0, %k0
	je 2b
	sub $257, %rdi
	.irp i, 1, 65, 129, 193
	vmovdqa64 \i(%rdi), %zmm17
	vpxorq %zmm17, %zmm16, %zmm18
	vpminub %zmm17, %zmm18, %zmm18
	vptestnmb %zmm18, %zmm18, %k0
	kmovq %k0, %rax
	test %rax, %rax
	jne .L\name\()_\i
	.endr
	.irp i, 1, 65, 129, 193
.L\name\()_\i:	tzcnt %rax, %rax
	lea \i(%rdi,%rax), %rax
	place \only
	ret
	.endr
	end \name
	.endm
	seek4 blc_strchr_v4, 1
	seek4 blc_strchrnul_v4, 0

# ------------------------------------------------------------------ strcmp

# equal bytes that are not zero count as equal. The smaller of a byte and "is the same" (255 or 0) is zero where the texts end or differ
	fn blc_strcmp_v1
	mov %edi, %eax
	or %esi, %eax
	pxor %xmm5, %xmm5
	and $0xfff, %eax
	cmp $0xfc0, %eax
	ja 5f
	movdqu (%rdi), %xmm0
	movdqu (%rsi), %xmm1
	pcmpeqb %xmm0, %xmm1
	pminub %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	je 1f
	first %ecx, %ecx
	movzbl (%rdi,%rcx), %eax
	movzbl (%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.p2align 4
1:	.irp i, 16, 32, 48
	movdqu \i(%rdi), %xmm0
	movdqu \i(%rsi), %xmm1
	pcmpeqb %xmm0, %xmm1
	pminub %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	jne 10\i\()f
	.endr
	# %rdi goes on at a multiple of 16. What was seen before is seen again
	sub %rdi, %rsi
	lea 64(%rdi), %rdi
	jmp 6f
	.irp i, 16, 32, 48
10\i:	first %ecx, %ecx
	movzbl \i(%rdi,%rcx), %eax
	movzbl \i(%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.endr
	# near the end of a page: one look, or byte by byte to a multiple of 16
5:	cmp $0xff0, %eax
	ja 5f
	movdqu (%rdi), %xmm0
	movdqu (%rsi), %xmm1
	pcmpeqb %xmm0, %xmm1
	pminub %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	sub %rdi, %rsi
	test %ecx, %ecx
	jne 9f
	add $16, %rdi
	jmp 6f
5:	sub %rdi, %rsi
7:	movzbl (%rdi), %eax
	movzbl (%rdi,%rsi), %edx
	cmp %edx, %eax
	jne 8f
	test %eax, %eax
	je 8f
	add $1, %rdi
	test $15, %edi
	jne 7b
	jmp 4f
8:	sub %edx, %eax
	ret
6:	and $-16, %rdi
	# %rsi is how far the second text is from the first. How many times 64 bytes fit before one of them comes to a page's end?
4:	lea (%rdi,%rsi), %rdx
	mov %edi, %ecx
	and $0xfff, %edx
	and $0xfff, %ecx
	cmp %ecx, %edx
	cmovb %ecx, %edx
	mov $0x1000, %ecx
	sub %edx, %ecx
	shr $6, %ecx
	je 3f
	.p2align 5
2:	movdqu (%rdi,%rsi), %xmm0
	movdqu 16(%rdi,%rsi), %xmm1
	movdqu 32(%rdi,%rsi), %xmm2
	movdqu 48(%rdi,%rsi), %xmm3
	pcmpeqb (%rdi), %xmm0
	pcmpeqb 16(%rdi), %xmm1
	pcmpeqb 32(%rdi), %xmm2
	pcmpeqb 48(%rdi), %xmm3
	pminub (%rdi), %xmm0
	pminub 16(%rdi), %xmm1
	pminub 32(%rdi), %xmm2
	pminub 48(%rdi), %xmm3
	pminub %xmm1, %xmm0
	pminub %xmm3, %xmm2
	pminub %xmm2, %xmm0
	pcmpeqb %xmm5, %xmm0
	pmovmskb %xmm0, %eax
	test %eax, %eax
	jne 0f
	add $64, %rdi
	sub $1, %ecx
	jne 2b
	jmp 4b
	# one step of 16. If the second text goes over the end of a page in it, first the 16 bytes up to that end: what lies before the
	# step falls out of the result, and the next page is only read when the text is known to go on
3:	lea (%rdi,%rsi), %rdx
	and $0xfff, %edx
	sub $0xff0, %edx
	jbe 1f
	sub %rdx, %rdi
	movdqu (%rdi), %xmm0
	movdqu (%rdi,%rsi), %xmm1
	add %rdx, %rdi
	pcmpeqb %xmm0, %xmm1
	pminub %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %eax
	mov %edx, %ecx
	shr %cl, %eax
	mov %eax, %ecx
	test %eax, %eax
	jne 9f
1:	movdqu (%rdi,%rsi), %xmm1
	pcmpeqb (%rdi), %xmm1
	pminub (%rdi), %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	jne 9f
	add $16, %rdi
	jmp 4b
0:	movdqu (%rdi,%rsi), %xmm1
	pcmpeqb (%rdi), %xmm1
	pminub (%rdi), %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	jne 9f
	add $16, %rdi
	jmp 0b
9:	first %ecx, %ecx
	add %rdi, %rcx
	movzbl (%rcx), %eax
	movzbl (%rcx,%rsi), %edx
	sub %edx, %eax
	ret
	end blc_strcmp_v1

	fn blc_strcmp_v3
	mov %edi, %eax
	or %esi, %eax
	vpxor %xmm5, %xmm5, %xmm5
	and $0xfff, %eax
	cmp $0xf80, %eax
	ja 5f
	vmovdqu (%rdi), %ymm0
	vpcmpeqb (%rsi), %ymm0, %ymm1
	vpminub %ymm0, %ymm1, %ymm1
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	je 1f
	tzcnt %ecx, %ecx
	vzeroupper
	movzbl (%rdi,%rcx), %eax
	movzbl (%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.p2align 4
1:	.irp i, 32, 64, 96
	vmovdqu \i(%rdi), %ymm0
	vpcmpeqb \i(%rsi), %ymm0, %ymm1
	vpminub %ymm0, %ymm1, %ymm1
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	jne 10\i\()f
	.endr
	sub %rdi, %rsi
	sub $-128, %rdi
	and $-32, %rdi
	jmp 4f
	.irp i, 32, 64, 96
10\i:	tzcnt %ecx, %ecx
	vzeroupper
	movzbl \i(%rdi,%rcx), %eax
	movzbl \i(%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.endr
5:	cmp $0xfe0, %eax
	ja 5f
	vmovdqu (%rdi), %ymm0
	vpcmpeqb (%rsi), %ymm0, %ymm1
	vpminub %ymm0, %ymm1, %ymm1
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpmovmskb %ymm1, %ecx
	sub %rdi, %rsi
	test %ecx, %ecx
	jne 9f
	add $32, %rdi
	and $-32, %rdi
	jmp 4f
5:	sub %rdi, %rsi
7:	movzbl (%rdi), %eax
	movzbl (%rdi,%rsi), %edx
	cmp %edx, %eax
	jne 8f
	test %eax, %eax
	je 8f
	add $1, %rdi
	test $31, %edi
	jne 7b
	jmp 4f
8:	sub %edx, %eax
	ret
4:	lea (%rdi,%rsi), %rdx
	mov %edi, %ecx
	and $0xfff, %edx
	and $0xfff, %ecx
	cmp %ecx, %edx
	cmovb %ecx, %edx
	mov $0x1000, %ecx
	sub %edx, %ecx
	shr $7, %ecx
	je 3f
	.p2align 5
2:	vmovdqa (%rdi), %ymm0
	vmovdqa 32(%rdi), %ymm1
	vmovdqa 64(%rdi), %ymm2
	vmovdqa 96(%rdi), %ymm3
	vpcmpeqb (%rdi,%rsi), %ymm0, %ymm6
	vpcmpeqb 32(%rdi,%rsi), %ymm1, %ymm7
	vpcmpeqb 64(%rdi,%rsi), %ymm2, %ymm8
	vpcmpeqb 96(%rdi,%rsi), %ymm3, %ymm9
	vpminub %ymm0, %ymm6, %ymm0
	vpminub %ymm1, %ymm7, %ymm1
	vpminub %ymm2, %ymm8, %ymm2
	vpminub %ymm3, %ymm9, %ymm3
	vpminub %ymm1, %ymm0, %ymm0
	vpminub %ymm3, %ymm2, %ymm2
	vpminub %ymm2, %ymm0, %ymm0
	vpcmpeqb %ymm5, %ymm0, %ymm0
	vpmovmskb %ymm0, %eax
	test %eax, %eax
	jne 6f
	sub $-128, %rdi
	sub $1, %ecx
	jne 2b
	jmp 4b
	# the end is in these 128 bytes
6:	vmovdqa (%rdi), %ymm0
	vpcmpeqb (%rdi,%rsi), %ymm0, %ymm1
	vpminub %ymm0, %ymm1, %ymm1
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	jne 9f
	add $32, %rdi
	jmp 6b
3:	lea (%rdi,%rsi), %rdx
	and $0xfff, %edx
	sub $0xfe0, %edx
	jbe 0f
	sub %rdx, %rdi
	vmovdqu (%rdi), %ymm0
	vpcmpeqb (%rdi,%rsi), %ymm0, %ymm1
	add %rdx, %rdi
	vpminub %ymm0, %ymm1, %ymm1
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpmovmskb %ymm1, %ecx
	shrx %edx, %ecx, %ecx
	test %ecx, %ecx
	jne 9f
0:	vmovdqa (%rdi), %ymm0
	vpcmpeqb (%rdi,%rsi), %ymm0, %ymm1
	vpminub %ymm0, %ymm1, %ymm1
	vpcmpeqb %ymm5, %ymm1, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	jne 9f
	add $32, %rdi
	jmp 4b
9:	tzcnt %ecx, %ecx
	vzeroupper
	add %rdi, %rcx
	movzbl (%rcx), %eax
	movzbl (%rcx,%rsi), %edx
	sub %edx, %eax
	ret
	end blc_strcmp_v3

	fn blc_strcmp_v4
	mov %edi, %eax
	or %esi, %eax
	and $0xfff, %eax
	cmp $0xf00, %eax
	ja 5f
	vmovdqu64 (%rdi), %ymm16
	vptestmb %ymm16, %ymm16, %k1
	vpcmpeqb (%rsi), %ymm16, %k0{%k1}
	kmovd %k0, %ecx
	add $1, %ecx
	je 1f
	tzcnt %ecx, %ecx
	movzbl (%rdi,%rcx), %eax
	movzbl (%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.p2align 4
1:	.irp i, 32, 96, 160
	vmovdqu64 \i(%rdi), %zmm16
	vptestmb %zmm16, %zmm16, %k1
	vpcmpeqb \i(%rsi), %zmm16, %k0{%k1}
	kmovq %k0, %rcx
	add $1, %rcx
	jne 10\i\()f
	.endr
	# four more looks before blocks of 256, as far as both texts stay on their pages
	sub %rdi, %rsi
	add $224, %rdi
	and $-64, %rdi
	lea (%rdi,%rsi), %rdx
	mov %edi, %ecx
	and $0xfff, %edx
	and $0xfff, %ecx
	cmp $0xf00, %edx
	ja 4f
	cmp $0xf00, %ecx
	ja 4f
	.irp i, 0, 64, 128, 192
	vmovdqa64 \i(%rdi), %zmm16
	vptestmb %zmm16, %zmm16, %k1
	vpcmpeqb \i(%rdi,%rsi), %zmm16, %k0{%k1}
	kmovq %k0, %rcx
	add $1, %rcx
	jne 20\i\()f
	.endr
	add $256, %rdi
	jmp 4f
	.irp i, 0, 64, 128, 192
20\i:	tzcnt %rcx, %rcx
	lea \i(%rdi,%rcx), %rcx
	movzbl (%rcx), %eax
	movzbl (%rcx,%rsi), %edx
	sub %edx, %eax
	ret
	.endr
	.irp i, 32, 96, 160
10\i:	tzcnt %rcx, %rcx
	movzbl \i(%rdi,%rcx), %eax
	movzbl \i(%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.endr
	# near the end of a page: a first look at 32 bytes if they lie on it
5:	cmp $0xfe0, %eax
	ja 5f
	vmovdqu64 (%rdi), %ymm16
	vptestmb %ymm16, %ymm16, %k1
	vpcmpeqb (%rsi), %ymm16, %k0{%k1}
	kmovd %k0, %ecx
	add $1, %ecx
	je 6f
	tzcnt %ecx, %ecx
	movzbl (%rdi,%rcx), %eax
	movzbl (%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	# on in steps of 32 to a multiple of 64, as far as both lie on their pages
6:	sub %rdi, %rsi
	add $32, %rdi
	and $-32, %rdi
	test $32, %edi
	je 4f
	lea (%rdi,%rsi), %rdx
	and $0xfff, %edx
	cmp $0xfe0, %edx
	ja 7f
	vmovdqa64 (%rdi), %ymm16
	vptestmb %ymm16, %ymm16, %k1
	vpcmpeqb (%rdi,%rsi), %ymm16, %k0{%k1}
	kmovd %k0, %ecx
	add $1, %ecx
	jne 9f
	add $32, %rdi
	jmp 4f
5:	sub %rdi, %rsi
7:	movzbl (%rdi), %eax
	movzbl (%rdi,%rsi), %edx
	cmp %edx, %eax
	jne 8f
	test %eax, %eax
	je 8f
	add $1, %rdi
	test $63, %edi
	jne 7b
	jmp 4f
8:	sub %edx, %eax
	ret
4:	lea (%rdi,%rsi), %rdx
	mov %edi, %ecx
	and $0xfff, %edx
	and $0xfff, %ecx
	cmp %ecx, %edx
	cmovb %ecx, %edx
	mov $0x1000, %ecx
	sub %edx, %ecx
	shr $8, %ecx
	je 3f
	.p2align 5
2:	vmovdqa64 (%rdi), %zmm16
	vmovdqa64 64(%rdi), %zmm17
	vmovdqa64 128(%rdi), %zmm18
	vmovdqa64 192(%rdi), %zmm19
	vpxorq (%rdi,%rsi), %zmm16, %zmm20
	vpxorq 64(%rdi,%rsi), %zmm17, %zmm21
	vpminub %zmm17, %zmm16, %zmm16
	vpternlogq $0xf6, 128(%rdi,%rsi), %zmm18, %zmm20
	vpminub %zmm19, %zmm18, %zmm18
	vpternlogq $0xf6, 192(%rdi,%rsi), %zmm19, %zmm21
	vpminub %zmm18, %zmm16, %zmm16
	vporq %zmm21, %zmm20, %zmm20
	vptestmb %zmm16, %zmm16, %k1
	vptestnmb %zmm20, %zmm20, %k0{%k1}
	kortestq %k0, %k0
	jnc 2f
	add $256, %rdi
	sub $1, %ecx
	jne 2b
	jmp 4b
	# the end is in these 256 bytes
2:	vmovdqa64 (%rdi), %zmm16
	vptestmb %zmm16, %zmm16, %k1
	vpcmpeqb (%rdi,%rsi), %zmm16, %k0{%k1}
	kmovq %k0, %rcx
	add $1, %rcx
	jne 9f
	add $64, %rdi
	jmp 2b
3:	lea (%rdi,%rsi), %rdx
	and $0xfff, %edx
	sub $0xfc0, %edx
	jbe 0f
	sub %rdx, %rdi
	vmovdqu64 (%rdi), %zmm16
	vptestmb %zmm16, %zmm16, %k1
	vpcmpeqb (%rdi,%rsi), %zmm16, %k0{%k1}
	add %rdx, %rdi
	kmovq %k0, %rcx
	not %rcx
	shrx %rdx, %rcx, %rcx
	test %rcx, %rcx
	jne 9f
0:	vmovdqa64 (%rdi), %zmm16
	vptestmb %zmm16, %zmm16, %k1
	vpcmpeqb (%rdi,%rsi), %zmm16, %k0{%k1}
	kmovq %k0, %rcx
	add $1, %rcx
	jne 9f
	add $64, %rdi
	jmp 4b
9:	tzcnt %rcx, %rcx
	add %rdi, %rcx
	movzbl (%rcx), %eax
	movzbl (%rcx,%rsi), %edx
	sub %edx, %eax
	ret
	end blc_strcmp_v4

# ------------------------------------------------------------------ memcmp

# the difference of the byte at %rcx from both
	.macro differ off=0
	movzbl \off(%rdi,%rcx), %eax
	movzbl \off(%rsi,%rcx), %edx
	sub %edx, %eax
	ret
	.endm

# up to 16 bytes, by their number
	.macro compare_few
	cmp $8, %edx
	jae 88f
	cmp $4, %edx
	jae 84f
	cmp $1, %edx
	jb 80f
	je 81f
	movzwl (%rdi), %eax
	movzwl (%rsi), %ecx
	bswap %eax
	bswap %ecx
	movzbl -1(%rdi,%rdx), %r8d
	movzbl -1(%rsi,%rdx), %r9d
	shr $1, %eax
	shr $1, %ecx
	or %r8d, %eax
	or %r9d, %ecx
	sub %ecx, %eax
	ret
80:	xor %eax, %eax
	ret
81:	movzbl (%rdi), %eax
	movzbl (%rsi), %ecx
	sub %ecx, %eax
	ret
84:	mov (%rdi), %eax
	mov (%rsi), %ecx
	mov -4(%rdi,%rdx), %r8d
	mov -4(%rsi,%rdx), %r9d
	shl $32, %r8
	shl $32, %r9
	or %r8, %rax
	or %r9, %rcx
	sub %rcx, %rax
	jne 86f
	ret
88:	mov (%rdi), %rax
	mov (%rsi), %rcx
	cmp %rcx, %rax
	jne 87f
	mov -8(%rdi,%rdx), %rax
	mov -8(%rsi,%rdx), %rcx
	sub %rcx, %rax
	jne 86f
	ret
86:	add %rcx, %rax
87:	bswap %rax
	bswap %rcx
	cmp %rcx, %rax
	sbb %eax, %eax
	or $1, %eax
	ret
	.endm

	fn blc_memcmp_v1
	cmp $16, %rdx
	ja 1f
	compare_few
	.p2align 4
1:	cmp $32, %rdx
	ja 2f
	movdqu (%rdi), %xmm0
	movdqu (%rsi), %xmm1
	movdqu -16(%rdi,%rdx), %xmm2
	movdqu -16(%rsi,%rdx), %xmm3
	pcmpeqb %xmm1, %xmm0
	pcmpeqb %xmm3, %xmm2
	pand %xmm0, %xmm2
	pmovmskb %xmm2, %eax
	sub $0xffff, %eax
	jne 7f
	ret
2:	cmp $64, %rdx
	ja 3f
	movdqu (%rdi), %xmm0
	movdqu (%rsi), %xmm1
	movdqu 16(%rdi), %xmm2
	movdqu 16(%rsi), %xmm3
	pcmpeqb %xmm1, %xmm0
	pcmpeqb %xmm3, %xmm2
	movdqu -32(%rdi,%rdx), %xmm4
	movdqu -32(%rsi,%rdx), %xmm5
	movdqu -16(%rdi,%rdx), %xmm6
	movdqu -16(%rsi,%rdx), %xmm7
	pcmpeqb %xmm5, %xmm4
	pcmpeqb %xmm7, %xmm6
	pand %xmm0, %xmm2
	pand %xmm4, %xmm6
	pand %xmm2, %xmm6
	pmovmskb %xmm6, %eax
	sub $0xffff, %eax
	jne 7f
	ret
	# the first 64, then on at a multiple of 16 of the first block
3:	mov %rdx, %r9
	xor %r8d, %r8d
	.p2align 5
4:	movdqu (%rdi,%r8), %xmm0
	movdqu 16(%rdi,%r8), %xmm1
	movdqu 32(%rdi,%r8), %xmm2
	movdqu 48(%rdi,%r8), %xmm3
	movdqu (%rsi,%r8), %xmm4
	movdqu 16(%rsi,%r8), %xmm5
	movdqu 32(%rsi,%r8), %xmm6
	movdqu 48(%rsi,%r8), %xmm7
	pcmpeqb %xmm4, %xmm0
	pcmpeqb %xmm5, %xmm1
	pcmpeqb %xmm6, %xmm2
	pcmpeqb %xmm7, %xmm3
	pand %xmm1, %xmm0
	pand %xmm3, %xmm2
	pand %xmm2, %xmm0
	pmovmskb %xmm0, %eax
	sub $0xffff, %eax
	jne 6f
	add $64, %r8
	sub $64, %r9
	cmp $64, %r9
	ja 4b
	# the last 1 to 64 bytes, together with some before them
	cmp $1, %r9
	jl 5f
	lea -64(%rdx), %r8
	mov $64, %r9d
	jmp 4b
5:	xor %eax, %eax
	ret
6:	add %r8, %rdi
	add %r8, %rsi
	mov $64, %edx
	# there is a difference: where?
7:	xor %r8d, %r8d
8:	movdqu (%rdi,%r8), %xmm0
	movdqu (%rsi,%r8), %xmm1
	pcmpeqb %xmm1, %xmm0
	pmovmskb %xmm0, %ecx
	sub $0xffff, %ecx
	jne 9f
	add $16, %r8
	lea 16(%r8), %rax
	cmp %rdx, %rax
	jbe 8b
	lea -16(%rdx), %r8
	jmp 8b
9:	neg %ecx
	first %ecx, %ecx
	add %r8, %rcx
	differ
	end blc_memcmp_v1

	fn blc_memcmp_v3
	cmp $32, %rdx
	ja 1f
	mov %edi, %eax
	or %esi, %eax
	and $0xfff, %eax
	cmp $0xfe0, %eax
	ja 5f
	vmovdqu (%rdi), %ymm0
	vpcmpeqb (%rsi), %ymm0, %ymm0
	vpmovmskb %ymm0, %eax
	vzeroupper
	not %eax
	bzhi %edx, %eax, %eax
	jne 6f
	ret
6:	tzcnt %eax, %ecx
	differ
5:	cmp $16, %edx
	ja 4f
	compare_few
4:	vmovdqu (%rdi), %xmm0
	vpcmpeqb (%rsi), %xmm0, %xmm0
	vpmovmskb %xmm0, %ecx
	sub $0xffff, %ecx
	jne 3f
	lea -16(%rdi,%rdx), %rdi
	lea -16(%rsi,%rdx), %rsi
	vmovdqu (%rdi), %xmm0
	vpcmpeqb (%rsi), %xmm0, %xmm0
	vpmovmskb %xmm0, %ecx
	sub $0xffff, %ecx
	jne 3f
	xor %eax, %eax
	ret
3:	neg %ecx
	tzcnt %ecx, %ecx
	differ
	.p2align 4
1:	cmp $64, %rdx
	ja 2f
	vmovdqu (%rdi), %ymm0
	vmovdqu -32(%rdi,%rdx), %ymm1
	vpcmpeqb (%rsi), %ymm0, %ymm0
	vpcmpeqb -32(%rsi,%rdx), %ymm1, %ymm1
	vpand %ymm0, %ymm1, %ymm1
	vpmovmskb %ymm1, %eax
	add $1, %eax
	jne 7f
	out3
2:	cmp $128, %rdx
	ja 3f
	vmovdqu (%rdi), %ymm0
	vmovdqu 32(%rdi), %ymm1
	vmovdqu -64(%rdi,%rdx), %ymm2
	vmovdqu -32(%rdi,%rdx), %ymm3
	vpcmpeqb (%rsi), %ymm0, %ymm0
	vpcmpeqb 32(%rsi), %ymm1, %ymm1
	vpcmpeqb -64(%rsi,%rdx), %ymm2, %ymm2
	vpcmpeqb -32(%rsi,%rdx), %ymm3, %ymm3
	vpand %ymm0, %ymm1, %ymm1
	vpand %ymm2, %ymm3, %ymm3
	vpand %ymm1, %ymm3, %ymm3
	vpmovmskb %ymm3, %eax
	add $1, %eax
	jne 7f
	out3
3:	vmovdqu (%rdi), %ymm0
	vmovdqu 32(%rdi), %ymm1
	vmovdqu 64(%rdi), %ymm2
	vmovdqu 96(%rdi), %ymm3
	vpcmpeqb (%rsi), %ymm0, %ymm0
	vpcmpeqb 32(%rsi), %ymm1, %ymm1
	vpcmpeqb 64(%rsi), %ymm2, %ymm2
	vpcmpeqb 96(%rsi), %ymm3, %ymm3
	vpand %ymm0, %ymm1, %ymm1
	vpand %ymm2, %ymm3, %ymm3
	vpand %ymm1, %ymm3, %ymm3
	vpmovmskb %ymm3, %eax
	add $1, %eax
	jne 7f
	# %r8: how far it is known. The first block at a multiple of 32 from here on
	mov %edi, %eax
	and $31, %eax
	mov $128, %r8d
	sub %rax, %r8
	lea -128(%rdx), %r9
	cmp %r9, %r8
	jae 5f
	.p2align 5
4:	vmovdqa (%rdi,%r8), %ymm0
	vmovdqa 32(%rdi,%r8), %ymm1
	vmovdqa 64(%rdi,%r8), %ymm2
	vmovdqa 96(%rdi,%r8), %ymm3
	vpcmpeqb (%rsi,%r8), %ymm0, %ymm0
	vpcmpeqb 32(%rsi,%r8), %ymm1, %ymm1
	vpcmpeqb 64(%rsi,%r8), %ymm2, %ymm2
	vpcmpeqb 96(%rsi,%r8), %ymm3, %ymm3
	vpand %ymm0, %ymm1, %ymm1
	vpand %ymm2, %ymm3, %ymm3
	vpand %ymm1, %ymm3, %ymm3
	vpmovmskb %ymm3, %eax
	add $1, %eax
	jne 6f
	sub $-128, %r8
	cmp %r9, %r8
	jb 4b
5:	mov %r9, %r8
	vmovdqu (%rdi,%r8), %ymm0
	vmovdqu 32(%rdi,%r8), %ymm1
	vmovdqu 64(%rdi,%r8), %ymm2
	vmovdqu 96(%rdi,%r8), %ymm3
	vpcmpeqb (%rsi,%r8), %ymm0, %ymm0
	vpcmpeqb 32(%rsi,%r8), %ymm1, %ymm1
	vpcmpeqb 64(%rsi,%r8), %ymm2, %ymm2
	vpcmpeqb 96(%rsi,%r8), %ymm3, %ymm3
	vpand %ymm0, %ymm1, %ymm1
	vpand %ymm2, %ymm3, %ymm3
	vpand %ymm1, %ymm3, %ymm3
	vpmovmskb %ymm3, %eax
	add $1, %eax
	jne 6f
	out3
6:	add %r8, %rdi
	add %r8, %rsi
	mov $128, %edx
7:	xor %r8d, %r8d
8:	vmovdqu (%rdi,%r8), %ymm0
	vpcmpeqb (%rsi,%r8), %ymm0, %ymm0
	vpmovmskb %ymm0, %ecx
	add $1, %ecx
	jne 9f
	add $32, %r8
	lea 32(%r8), %rax
	cmp %rdx, %rax
	jbe 8b
	lea -32(%rdx), %r8
	jmp 8b
9:	vzeroupper
	tzcnt %ecx, %ecx
	add %r8, %rcx
	differ
	end blc_memcmp_v3

	fn blc_memcmp_v4
	cmp $32, %rdx
	ja 1f
	mov $-1, %eax
	bzhi %edx, %eax, %eax
	kmovd %eax, %k1
	vmovdqu8 (%rdi), %ymm16{%k1}{z}
	vpcmpneqb (%rsi), %ymm16, %k0{%k1}
	kmovd %k0, %eax
	test %eax, %eax
	jne 6f
	ret
6:	tzcnt %eax, %ecx
	differ
	.p2align 4
1:	cmp $64, %rdx
	ja 2f
	vmovdqu64 (%rdi), %ymm16
	vmovdqu64 -32(%rdi,%rdx), %ymm17
	vpxorq (%rsi), %ymm16, %ymm16
	vpternlogq $0xf6, -32(%rsi,%rdx), %ymm17, %ymm16
	xor %eax, %eax
	vptestmb %ymm16, %ymm16, %k0
	kortestd %k0, %k0
	jne 7f
	ret
2:	cmp $128, %rdx
	ja 3f
	vmovdqu64 (%rdi), %zmm16
	vmovdqu64 -64(%rdi,%rdx), %zmm17
	vpxorq (%rsi), %zmm16, %zmm16
	vpternlogq $0xf6, -64(%rsi,%rdx), %zmm17, %zmm16
	xor %eax, %eax
	vptestmb %zmm16, %zmm16, %k0
	kortestq %k0, %k0
	jne 7f
	ret
3:	cmp $256, %rdx
	ja 3f
	vmovdqu64 (%rdi), %zmm16
	vmovdqu64 64(%rdi), %zmm17
	vmovdqu64 -128(%rdi,%rdx), %zmm18
	vmovdqu64 -64(%rdi,%rdx), %zmm19
	vpxorq (%rsi), %zmm16, %zmm16
	vpxorq -128(%rsi,%rdx), %zmm18, %zmm18
	vpternlogq $0xf6, 64(%rsi), %zmm17, %zmm16
	vpternlogq $0xf6, -64(%rsi,%rdx), %zmm19, %zmm18
	xor %eax, %eax
	vporq %zmm18, %zmm16, %zmm16
	vptestmb %zmm16, %zmm16, %k0
	kortestq %k0, %k0
	jne 7f
	ret
3:	vmovdqu64 (%rdi), %zmm16
	xor %r8d, %r8d
	vpcmpneqb (%rsi), %zmm16, %k0
	kortestq %k0, %k0
	jne 7f
	mov %edi, %eax
	and $63, %eax
	mov $64, %r8d
	sub %rax, %r8
	lea -256(%rdx), %r9
	cmp %r9, %r8
	jae 5f
	.p2align 5
4:	vmovdqa64 (%rdi,%r8), %zmm16
	vmovdqa64 64(%rdi,%r8), %zmm17
	vmovdqa64 128(%rdi,%r8), %zmm18
	vmovdqa64 192(%rdi,%r8), %zmm19
	vpxorq (%rsi,%r8), %zmm16, %zmm16
	vpxorq 128(%rsi,%r8), %zmm18, %zmm18
	vpternlogq $0xf6, 64(%rsi,%r8), %zmm17, %zmm16
	vpternlogq $0xf6, 192(%rsi,%r8), %zmm19, %zmm18
	vporq %zmm18, %zmm16, %zmm16
	vptestmb %zmm16, %zmm16, %k0
	kortestq %k0, %k0
	jne 6f
	add $256, %r8
	cmp %r9, %r8
	jb 4b
5:	mov %r9, %r8
	vmovdqu64 (%rdi,%r8), %zmm16
	vmovdqu64 64(%rdi,%r8), %zmm17
	vmovdqu64 128(%rdi,%r8), %zmm18
	vmovdqu64 192(%rdi,%r8), %zmm19
	vpxorq (%rsi,%r8), %zmm16, %zmm16
	vpxorq 128(%rsi,%r8), %zmm18, %zmm18
	vpternlogq $0xf6, 64(%rsi,%r8), %zmm17, %zmm16
	vpternlogq $0xf6, 192(%rsi,%r8), %zmm19, %zmm18
	xor %eax, %eax
	vporq %zmm18, %zmm16, %zmm16
	vptestmb %zmm16, %zmm16, %k0
	kortestq %k0, %k0
	jne 6f
	ret
6:	add %r8, %rdi
	add %r8, %rsi
	mov $256, %edx
7:	xor %r8d, %r8d
8:	vmovdqu64 (%rdi,%r8), %ymm16
	vpcmpneqb (%rsi,%r8), %ymm16, %k0
	kmovd %k0, %ecx
	test %ecx, %ecx
	jne 9f
	add $32, %r8
	lea 32(%r8), %rax
	cmp %rdx, %rax
	jbe 8b
	lea -32(%rdx), %r8
	jmp 8b
9:	tzcnt %ecx, %ecx
	add %r8, %rcx
	differ
	end blc_memcmp_v4

# ------------------------------------------------------------------ memcpy, which is memmove

# up to 16 bytes; all is read before anything is written. %rax is the answer
	.macro copy_few
	cmp $8, %edx
	jae 88f
	cmp $4, %edx
	jae 84f
	cmp $1, %edx
	jbe 81f
	# single bytes: a block that moves by one byte reads what it wrote just before, and two bytes at once would wait for that
	movzbl (%rsi), %ecx
	movzbl 1(%rsi), %r8d
	movzbl -1(%rsi,%rdx), %r9d
	mov %cl, (%rdi)
	mov %r8b, 1(%rdi)
	mov %r9b, -1(%rdi,%rdx)
	ret
81:	jne 80f
	movzbl (%rsi), %ecx
	mov %cl, (%rdi)
80:	ret
84:	mov (%rsi), %ecx
	mov -4(%rsi,%rdx), %r8d
	mov %ecx, (%rdi)
	mov %r8d, -4(%rdi,%rdx)
	ret
88:	mov (%rsi), %rcx
	mov -8(%rsi,%rdx), %r8
	mov %rcx, (%rdi)
	mov %r8, -8(%rdi,%rdx)
	ret
	.endm

	fn blc_memcpy_v1
	mov %rdi, %rax
	cmp $16, %rdx
	ja 1f
	copy_few
	.p2align 4
1:	movups (%rsi), %xmm0
	movups -16(%rsi,%rdx), %xmm1
	cmp $32, %rdx
	ja 2f
	movups %xmm0, (%rdi)
	movups %xmm1, -16(%rdi,%rdx)
	ret
2:	movups 16(%rsi), %xmm2
	movups -32(%rsi,%rdx), %xmm3
	cmp $64, %rdx
	ja 3f
	movups %xmm0, (%rdi)
	movups %xmm2, 16(%rdi)
	movups %xmm3, -32(%rdi,%rdx)
	movups %xmm1, -16(%rdi,%rdx)
	ret
3:	movups 32(%rsi), %xmm4
	movups 48(%rsi), %xmm5
	movups -64(%rsi,%rdx), %xmm6
	movups -48(%rsi,%rdx), %xmm7
	cmp $128, %rdx
	ja 4f
	movups %xmm0, (%rdi)
	movups %xmm2, 16(%rdi)
	movups %xmm4, 32(%rdi)
	movups %xmm5, 48(%rdi)
	movups %xmm6, -64(%rdi,%rdx)
	movups %xmm7, -48(%rdi,%rdx)
	movups %xmm3, -32(%rdi,%rdx)
	movups %xmm1, -16(%rdi,%rdx)
	ret
4:	cmp $COPY_PLAIN, %rdx
	jae blc_memcpy_far
	mov %rdi, %rcx
	sub %rsi, %rcx
	cmp %rdx, %rcx
	jb 6f
	# from the start: the last 64 bytes are in registers 6, 7, 3 and 1, the first 16 in 0
	mov %rdi, %rcx
	lea -64(%rdi,%rdx), %r8
	and $-16, %rdi
	sub %rcx, %rsi
	add $16, %rdi
	.p2align 5
5:	movups (%rdi,%rsi), %xmm2
	movups 16(%rdi,%rsi), %xmm4
	movups 32(%rdi,%rsi), %xmm5
	movups 48(%rdi,%rsi), %xmm8
	movaps %xmm2, (%rdi)
	movaps %xmm4, 16(%rdi)
	movaps %xmm5, 32(%rdi)
	movaps %xmm8, 48(%rdi)
	add $64, %rdi
	cmp %r8, %rdi
	jb 5b
	movups %xmm6, (%r8)
	movups %xmm7, 16(%r8)
	movups %xmm3, 32(%r8)
	movups %xmm1, 48(%r8)
	movups %xmm0, (%rcx)
	ret
	# from the end: the first 64 bytes are in 0, 2, 4 and 5, the last 16 in 1
6:	test %rcx, %rcx
	je 8f
	lea (%rdi,%rdx), %rcx
	mov %rcx, %r9
	lea 64(%rdi), %r8
	and $-16, %rcx
	sub %rdi, %rsi
	.p2align 5
7:	movups -16(%rcx,%rsi), %xmm3
	movups -32(%rcx,%rsi), %xmm6
	movups -48(%rcx,%rsi), %xmm7
	movups -64(%rcx,%rsi), %xmm8
	movaps %xmm3, -16(%rcx)
	movaps %xmm6, -32(%rcx)
	movaps %xmm7, -48(%rcx)
	movaps %xmm8, -64(%rcx)
	sub $64, %rcx
	cmp %r8, %rcx
	ja 7b
	movups %xmm0, (%rdi)
	movups %xmm2, 16(%rdi)
	movups %xmm4, 32(%rdi)
	movups %xmm5, 48(%rdi)
	movups %xmm1, -16(%r9)
8:	ret
	end blc_memcpy_v1

	fn blc_memcpy_v3
	mov %rdi, %rax
	cmp $16, %rdx
	jbe 9f
	cmp $32, %rdx
	ja 2f
	vmovups (%rsi), %xmm0
	vmovups -16(%rsi,%rdx), %xmm1
	vmovups %xmm0, (%rdi)
	vmovups %xmm1, -16(%rdi,%rdx)
	ret
2:	vmovups (%rsi), %ymm0
	vmovups -32(%rsi,%rdx), %ymm1
	cmp $64, %rdx
	jbe 3f
	vmovups 32(%rsi), %ymm2
	vmovups -64(%rsi,%rdx), %ymm3
	cmp $128, %rdx
	ja 4f
	vmovups %ymm2, 32(%rdi)
	vmovups %ymm3, -64(%rdi,%rdx)
3:	vmovups %ymm0, (%rdi)
	vmovups %ymm1, -32(%rdi,%rdx)
	out3
	.p2align 4
9:	copy_few
	.p2align 4
4:	vmovups 64(%rsi), %ymm4
	vmovups 96(%rsi), %ymm5
	vmovups -128(%rsi,%rdx), %ymm6
	vmovups -96(%rsi,%rdx), %ymm7
	cmp $256, %rdx
	ja 4f
	vmovups %ymm0, (%rdi)
	vmovups %ymm2, 32(%rdi)
	vmovups %ymm4, 64(%rdi)
	vmovups %ymm5, 96(%rdi)
	vmovups %ymm6, -128(%rdi,%rdx)
	vmovups %ymm7, -96(%rdi,%rdx)
	vmovups %ymm3, -64(%rdi,%rdx)
	vmovups %ymm1, -32(%rdi,%rdx)
	out3
4:	cmp $COPY_WIDE, %rdx
	jae 9f
	mov %rdi, %rcx
	sub %rsi, %rcx
	cmp %rdx, %rcx
	jb 6f
	mov %rdi, %rcx
	lea -128(%rdi,%rdx), %r8
	and $-32, %rdi
	sub %rcx, %rsi
	add $32, %rdi
	.p2align 5
5:	vmovups (%rdi,%rsi), %ymm2
	vmovups 32(%rdi,%rsi), %ymm4
	vmovups 64(%rdi,%rsi), %ymm5
	vmovups 96(%rdi,%rsi), %ymm8
	vmovaps %ymm2, (%rdi)
	vmovaps %ymm4, 32(%rdi)
	vmovaps %ymm5, 64(%rdi)
	vmovaps %ymm8, 96(%rdi)
	sub $-128, %rdi
	cmp %r8, %rdi
	jb 5b
	vmovups %ymm6, (%r8)
	vmovups %ymm7, 32(%r8)
	vmovups %ymm3, 64(%r8)
	vmovups %ymm1, 96(%r8)
	vmovups %ymm0, (%rcx)
	out3
6:	test %rcx, %rcx
	je 8f
	lea (%rdi,%rdx), %rcx
	mov %rcx, %r9
	lea 128(%rdi), %r8
	and $-32, %rcx
	sub %rdi, %rsi
	.p2align 5
7:	vmovups -32(%rcx,%rsi), %ymm3
	vmovups -64(%rcx,%rsi), %ymm6
	vmovups -96(%rcx,%rsi), %ymm7
	vmovups -128(%rcx,%rsi), %ymm8
	vmovaps %ymm3, -32(%rcx)
	vmovaps %ymm6, -64(%rcx)
	vmovaps %ymm7, -96(%rcx)
	vmovaps %ymm8, -128(%rcx)
	add $-128, %rcx
	cmp %r8, %rcx
	ja 7b
	vmovups %ymm0, (%rdi)
	vmovups %ymm2, 32(%rdi)
	vmovups %ymm4, 64(%rdi)
	vmovups %ymm5, 96(%rdi)
	vmovups %ymm1, -32(%r9)
8:	out3
9:	vzeroupper
	jmp blc_memcpy_far
	end blc_memcpy_v3

	fn blc_memcpy_v4
	mov %rdi, %rax
	cmp $16, %rdx
	jbe 9f
	cmp $32, %rdx
	ja 2f
	vmovdqu (%rsi), %xmm0
	vmovdqu -16(%rsi,%rdx), %xmm1
	vmovdqu %xmm0, (%rdi)
	vmovdqu %xmm1, -16(%rdi,%rdx)
	ret
	# up to 128 registers of 32 bytes, which are faster here than half as many of 64: fewer writes go over a cache line
2:	vmovdqu64 (%rsi), %ymm16
	vmovdqu64 -32(%rsi,%rdx), %ymm17
	cmp $64, %rdx
	jbe 3f
	vmovdqu64 32(%rsi), %ymm18
	vmovdqu64 -64(%rsi,%rdx), %ymm19
	cmp $128, %rdx
	ja 4f
	vmovdqu64 %ymm18, 32(%rdi)
	vmovdqu64 %ymm19, -64(%rdi,%rdx)
3:	vmovdqu64 %ymm16, (%rdi)
	vmovdqu64 %ymm17, -32(%rdi,%rdx)
	ret
	.p2align 4
9:	copy_few
	.p2align 4
4:	vmovdqu64 (%rsi), %zmm16
	vmovdqu64 64(%rsi), %zmm18
	vmovdqu64 -128(%rsi,%rdx), %zmm19
	vmovdqu64 -64(%rsi,%rdx), %zmm17
	cmp $256, %rdx
	ja 4f
	vmovdqu64 %zmm16, (%rdi)
	vmovdqu64 %zmm18, 64(%rdi)
	vmovdqu64 %zmm19, -128(%rdi,%rdx)
	vmovdqu64 %zmm17, -64(%rdi,%rdx)
	ret
4:	vmovdqu64 128(%rsi), %zmm20
	vmovdqu64 192(%rsi), %zmm21
	vmovdqu64 -256(%rsi,%rdx), %zmm22
	vmovdqu64 -192(%rsi,%rdx), %zmm23
	cmp $512, %rdx
	ja 4f
	vmovdqu64 %zmm16, (%rdi)
	vmovdqu64 %zmm18, 64(%rdi)
	vmovdqu64 %zmm20, 128(%rdi)
	vmovdqu64 %zmm21, 192(%rdi)
	vmovdqu64 %zmm22, -256(%rdi,%rdx)
	vmovdqu64 %zmm23, -192(%rdi,%rdx)
	vmovdqu64 %zmm19, -128(%rdi,%rdx)
	vmovdqu64 %zmm17, -64(%rdi,%rdx)
	ret
4:	cmp $COPY_WIDE, %rdx
	jae blc_memcpy_far
	mov %rdi, %rcx
	sub %rsi, %rcx
	cmp %rdx, %rcx
	jb 6f
	mov %rdi, %rcx
	lea -256(%rdi,%rdx), %r8
	and $-64, %rdi
	sub %rcx, %rsi
	add $64, %rdi
	.p2align 5
5:	vmovdqu64 (%rdi,%rsi), %zmm18
	vmovdqu64 64(%rdi,%rsi), %zmm20
	vmovdqu64 128(%rdi,%rsi), %zmm21
	vmovdqu64 192(%rdi,%rsi), %zmm24
	vmovdqa64 %zmm18, (%rdi)
	vmovdqa64 %zmm20, 64(%rdi)
	vmovdqa64 %zmm21, 128(%rdi)
	vmovdqa64 %zmm24, 192(%rdi)
	add $256, %rdi
	cmp %r8, %rdi
	jb 5b
	vmovdqu64 %zmm22, (%r8)
	vmovdqu64 %zmm23, 64(%r8)
	vmovdqu64 %zmm19, 128(%r8)
	vmovdqu64 %zmm17, 192(%r8)
	vmovdqu64 %zmm16, (%rcx)
	ret
6:	test %rcx, %rcx
	je 8f
	lea (%rdi,%rdx), %rcx
	mov %rcx, %r9
	lea 256(%rdi), %r8
	and $-64, %rcx
	sub %rdi, %rsi
	.p2align 5
7:	vmovdqu64 -64(%rcx,%rsi), %zmm19
	vmovdqu64 -128(%rcx,%rsi), %zmm22
	vmovdqu64 -192(%rcx,%rsi), %zmm23
	vmovdqu64 -256(%rcx,%rsi), %zmm24
	vmovdqa64 %zmm19, -64(%rcx)
	vmovdqa64 %zmm22, -128(%rcx)
	vmovdqa64 %zmm23, -192(%rcx)
	vmovdqa64 %zmm24, -256(%rcx)
	sub $256, %rcx
	cmp %r8, %rcx
	ja 7b
	vmovdqu64 %zmm16, (%rdi)
	vmovdqu64 %zmm18, 64(%rdi)
	vmovdqu64 %zmm20, 128(%rdi)
	vmovdqu64 %zmm21, 192(%rdi)
	vmovdqu64 %zmm17, -64(%r9)
8:	ret
	end blc_memcpy_v4

# ------------------------------------------------------------------ memset

# fewer than 16 bytes: %rcx has the byte eight times, %rax is the answer
	.macro fill_few
	cmp $8, %edx
	jae 88f
	cmp $4, %edx
	jae 84f
	cmp $1, %edx
	jbe 81f
	mov %cx, (%rdi)
	mov %cx, -2(%rdi,%rdx)
	ret
81:	jne 80f
	mov %cl, (%rdi)
80:	ret
84:	mov %ecx, (%rdi)
	mov %ecx, -4(%rdi,%rdx)
	ret
88:	mov %rcx, (%rdi)
	mov %rcx, -8(%rdi,%rdx)
	ret
	.endm

	fn blc_memset_v1
	movd %esi, %xmm0
	mov %rdi, %rax
	punpcklbw %xmm0, %xmm0
	pshuflw $0, %xmm0, %xmm0
	punpcklqdq %xmm0, %xmm0
	cmp $16, %rdx
	jae 1f
	movq %xmm0, %rcx
	fill_few
	.p2align 4
1:	movups %xmm0, (%rdi)
	movups %xmm0, -16(%rdi,%rdx)
	cmp $32, %rdx
	ja 2f
	ret
2:	movups %xmm0, 16(%rdi)
	movups %xmm0, -32(%rdi,%rdx)
	cmp $64, %rdx
	ja 3f
	ret
3:	movups %xmm0, 32(%rdi)
	movups %xmm0, 48(%rdi)
	movups %xmm0, -64(%rdi,%rdx)
	movups %xmm0, -48(%rdi,%rdx)
	cmp $128, %rdx
	ja 4f
	ret
4:	cmp $FILL_PLAIN, %rdx
	jae blc_memset_far
	lea -64(%rdi,%rdx), %r8
	add $64, %rdi
	and $-16, %rdi
	.p2align 5
5:	movaps %xmm0, (%rdi)
	movaps %xmm0, 16(%rdi)
	movaps %xmm0, 32(%rdi)
	movaps %xmm0, 48(%rdi)
	add $64, %rdi
	cmp %r8, %rdi
	jb 5b
	ret
	end blc_memset_v1

	fn blc_memset_v3
	vmovd %esi, %xmm0
	mov %rdi, %rax
	vpbroadcastb %xmm0, %xmm0
	cmp $16, %rdx
	jb 8f
	cmp $32, %rdx
	ja 2f
	vmovups %xmm0, (%rdi)
	vmovups %xmm0, -16(%rdi,%rdx)
	ret
2:	vpbroadcastb %xmm0, %ymm0
	vmovups %ymm0, (%rdi)
	vmovups %ymm0, -32(%rdi,%rdx)
	cmp $64, %rdx
	jbe 3f
	vmovups %ymm0, 32(%rdi)
	vmovups %ymm0, -64(%rdi,%rdx)
	cmp $128, %rdx
	ja 4f
3:	out3
	.p2align 4
8:	vmovq %xmm0, %rcx
	fill_few
	.p2align 4
4:	vmovups %ymm0, 64(%rdi)
	vmovups %ymm0, 96(%rdi)
	vmovups %ymm0, -128(%rdi,%rdx)
	vmovups %ymm0, -96(%rdi,%rdx)
	cmp $256, %rdx
	ja 4f
	out3
4:	cmp $FILL_WIDE, %rdx
	jae 9f
	lea -128(%rdi,%rdx), %r8
	sub $-128, %rdi
	and $-32, %rdi
	.p2align 5
5:	vmovaps %ymm0, (%rdi)
	vmovaps %ymm0, 32(%rdi)
	vmovaps %ymm0, 64(%rdi)
	vmovaps %ymm0, 96(%rdi)
	sub $-128, %rdi
	cmp %r8, %rdi
	jb 5b
	out3
9:	vzeroupper
	jmp blc_memset_far
	end blc_memset_v3

	fn blc_memset_v4
	vpbroadcastb %esi, %zmm16
	mov %rdi, %rax
	cmp $64, %rdx
	ja 1f
	mov $-1, %rcx
	bzhi %rdx, %rcx, %rcx
	kmovq %rcx, %k1
	vmovdqu8 %zmm16, (%rdi){%k1}
	ret
	.p2align 4
1:	vmovdqu64 %zmm16, (%rdi)
	vmovdqu64 %zmm16, -64(%rdi,%rdx)
	cmp $128, %rdx
	ja 2f
	ret
2:	vmovdqu64 %zmm16, 64(%rdi)
	vmovdqu64 %zmm16, -128(%rdi,%rdx)
	cmp $256, %rdx
	ja 3f
	ret
3:	cmp $FILL_WIDE, %rdx
	jae blc_memset_far
	lea -128(%rdi,%rdx), %r8
	sub $-128, %rdi
	and $-64, %rdi
	.p2align 5
4:	vmovdqa64 %zmm16, (%rdi)
	vmovdqa64 %zmm16, 64(%rdi)
	sub $-128, %rdi
	cmp %r8, %rdi
	jb 4b
	ret
	end blc_memset_v4

# ------------------------------------------------------------------ strcpy and stpcpy

# the text ends at %rsi + %rcx, %rcx up to 15 or 31: copies it, with its zero
	.macro finish wide, to_end
	.if \to_end
	lea (%rdi,%rcx), %rax
	.else
	mov %rdi, %rax
	.endif
	.if \wide
	cmp $15, %ecx
	jae 88f
	.endif
	cmp $7, %ecx
	jae 87f
	cmp $3, %ecx
	jae 83f
	test %ecx, %ecx
	je 80f
	movzwl (%rsi), %edx
	movzwl -1(%rsi,%rcx), %r8d
	mov %dx, (%rdi)
	mov %r8w, -1(%rdi,%rcx)
	ret
80:	movb $0, (%rdi)
	ret
83:	mov (%rsi), %edx
	mov -3(%rsi,%rcx), %r8d
	mov %edx, (%rdi)
	mov %r8d, -3(%rdi,%rcx)
	ret
87:	mov (%rsi), %rdx
	mov -7(%rsi,%rcx), %r8
	mov %rdx, (%rdi)
	mov %r8, -7(%rdi,%rcx)
	ret
	.if \wide == 3
88:	vmovdqu (%rsi), %xmm0
	vmovdqu -15(%rsi,%rcx), %xmm1
	vmovdqu %xmm0, (%rdi)
	vmovdqu %xmm1, -15(%rdi,%rcx)
	ret
	.endif
	.endm

	.macro strcpy1 name, to_end
	fn \name
	mov %esi, %eax
	pxor %xmm5, %xmm5
	and $0xfff, %eax
	cmp $0xff0, %eax
	ja 5f
	movdqu (%rsi), %xmm0
	movdqa %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	je 1f
	first %ecx, %ecx
4:	finish 0, \to_end
	# over the end of a page: is there a zero before it?
5:	mov %rsi, %rdx
	mov %esi, %ecx
	and $-16, %rdx
	movdqa (%rdx), %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %eax
	and $15, %ecx
	shr %cl, %eax
	first %eax, %ecx
	test %eax, %eax
	jne 4b
	movdqu (%rsi), %xmm0
	movdqa %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	je 1f
	first %ecx, %ecx
	jmp 4b
	# 16 are copied. From here on the source is at a multiple of 16, and %rdx is how far the copy is from it
1:	movdqu %xmm0, (%rdi)
	mov %rdi, %rdx
	sub %rsi, %rdx
	.if \to_end == 0
	mov %rdi, %rax
	.endif
	or $15, %rsi
	add $1, %rsi
6:	.irp i, 0, 16, 32, 48
	movdqa \i(%rsi), %xmm0
	movdqa %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	jne .L\name\()_\i
	movdqu %xmm0, \i(%rsi,%rdx)
	.endr
	add $64, %rsi
	test $48, %esi
	je 2f
7:	movdqa (%rsi), %xmm0
	movdqa %xmm0, %xmm1
	pcmpeqb %xmm5, %xmm1
	pmovmskb %xmm1, %ecx
	test %ecx, %ecx
	jne .L\name\()_0
	movdqu %xmm0, (%rsi,%rdx)
	add $16, %rsi
	test $48, %esi
	jne 7b
	.p2align 5
2:	movdqa (%rsi), %xmm0
	movdqa 16(%rsi), %xmm1
	movdqa 32(%rsi), %xmm2
	movdqa 48(%rsi), %xmm3
	movdqa %xmm0, %xmm4
	movdqa %xmm2, %xmm6
	pminub %xmm1, %xmm4
	pminub %xmm3, %xmm6
	pminub %xmm6, %xmm4
	pcmpeqb %xmm5, %xmm4
	pmovmskb %xmm4, %ecx
	test %ecx, %ecx
	jne 6b
	movdqu %xmm0, (%rsi,%rdx)
	movdqu %xmm1, 16(%rsi,%rdx)
	movdqu %xmm2, 32(%rsi,%rdx)
	movdqu %xmm3, 48(%rsi,%rdx)
	add $64, %rsi
	jmp 2b
	.irp i, 0, 16, 32, 48
.L\name\()_\i:
	first %ecx, %ecx
	lea \i(%rsi,%rcx), %rsi
	movdqu -15(%rsi), %xmm0
	movdqu %xmm0, -15(%rsi,%rdx)
	.if \to_end
	lea (%rsi,%rdx), %rax
	.endif
	ret
	.endr
	end \name
	.endm
	strcpy1 blc_strcpy_v1, 0
	strcpy1 blc_stpcpy_v1, 1

	.macro strcpy3 name, to_end
	fn \name
	mov %esi, %eax
	vpxor %xmm5, %xmm5, %xmm5
	and $0xfff, %eax
	cmp $0xfe0, %eax
	ja 5f
	vmovdqu (%rsi), %ymm0
	vpcmpeqb %ymm5, %ymm0, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	je 1f
	tzcnt %ecx, %ecx
4:	vzeroupper
	finish 3, \to_end
5:	mov %rsi, %rdx
	and $-32, %rdx
	vpcmpeqb (%rdx), %ymm5, %ymm1
	vpmovmskb %ymm1, %eax
	shrx %esi, %eax, %eax
	tzcnt %eax, %ecx
	jnc 4b
	vmovdqu (%rsi), %ymm0
	vpcmpeqb %ymm5, %ymm0, %ymm1
	vpmovmskb %ymm1, %ecx
	tzcnt %ecx, %ecx
	jnc 4b
1:	vmovdqu %ymm0, (%rdi)
	mov %rdi, %rdx
	sub %rsi, %rdx
	.if \to_end == 0
	mov %rdi, %rax
	.endif
	or $31, %rsi
	add $1, %rsi
6:	.irp i, 0, 32, 64, 96
	vmovdqa \i(%rsi), %ymm0
	vpcmpeqb %ymm5, %ymm0, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	jne .L\name\()_\i
	vmovdqu %ymm0, \i(%rsi,%rdx)
	.endr
	sub $-128, %rsi
	test $96, %esi
	jne 7f
	.p2align 5
2:	vmovdqa (%rsi), %ymm0
	vmovdqa 32(%rsi), %ymm1
	vmovdqa 64(%rsi), %ymm2
	vmovdqa 96(%rsi), %ymm3
	vpminub %ymm0, %ymm1, %ymm4
	vpminub %ymm2, %ymm3, %ymm6
	vpminub %ymm4, %ymm6, %ymm4
	vpcmpeqb %ymm5, %ymm4, %ymm4
	vpmovmskb %ymm4, %ecx
	test %ecx, %ecx
	jne 6b
	vmovdqu %ymm0, (%rsi,%rdx)
	vmovdqu %ymm1, 32(%rsi,%rdx)
	vmovdqu %ymm2, 64(%rsi,%rdx)
	vmovdqu %ymm3, 96(%rsi,%rdx)
	sub $-128, %rsi
	jmp 2b
	# single steps up to a multiple of 128
7:	vmovdqa (%rsi), %ymm0
	vpcmpeqb %ymm5, %ymm0, %ymm1
	vpmovmskb %ymm1, %ecx
	test %ecx, %ecx
	jne .L\name\()_0
	vmovdqu %ymm0, (%rsi,%rdx)
	add $32, %rsi
	test $96, %esi
	jne 7b
	jmp 2b
	.irp i, 0, 32, 64, 96
.L\name\()_\i:
	tzcnt %ecx, %ecx
	lea \i(%rsi,%rcx), %rsi
	vmovdqu -31(%rsi), %ymm0
	vmovdqu %ymm0, -31(%rsi,%rdx)
	.if \to_end
	lea (%rsi,%rdx), %rax
	.endif
	out3
	.endr
	end \name
	.endm
	strcpy3 blc_strcpy_v3, 0
	strcpy3 blc_stpcpy_v3, 1

# with a mask the last bytes need no choice by their number
	.macro strcpy4 name, to_end
	fn \name
	mov %esi, %eax
	and $0xfff, %eax
	cmp $0xfc0, %eax
	ja 5f
	vmovdqu64 (%rsi), %zmm16
	vptestnmb %zmm16, %zmm16, %k0
	kmovq %k0, %rcx
	test %rcx, %rcx
	je 1f
4:	blsmsk %rcx, %rdx
	kmovq %rdx, %k1
	vmovdqu8 (%rsi), %zmm16{%k1}{z}
	vmovdqu8 %zmm16, (%rdi){%k1}
	.if \to_end
	tzcnt %rcx, %rax
	add %rdi, %rax
	.else
	mov %rdi, %rax
	.endif
	ret
5:	mov %rsi, %rdx
	and $-64, %rdx
	vmovdqa64 (%rdx), %zmm16
	vptestnmb %zmm16, %zmm16, %k0
	kmovq %k0, %rcx
	shrx %rsi, %rcx, %rcx
	test %rcx, %rcx
	jne 4b
	vmovdqu64 (%rsi), %zmm16
	vptestnmb %zmm16, %zmm16, %k0
	kmovq %k0, %rcx
	test %rcx, %rcx
	jne 4b
1:	vmovdqu64 %zmm16, (%rdi)
	mov %rdi, %rdx
	sub %rsi, %rdx
	.if \to_end == 0
	mov %rdi, %rax
	.endif
	or $63, %rsi
	add $1, %rsi
	.p2align 4
6:	.irp i, 0, 64, 128, 192
	vmovdqa64 \i(%rsi), %zmm16
	vptestnmb %zmm16, %zmm16, %k0
	kmovq %k0, %rcx
	test %rcx, %rcx
	jne .L\name\()_\i
	vmovdqu64 %zmm16, \i(%rsi,%rdx)
	.endr
	add $256, %rsi
	test $192, %esi
	je 3f
7:	vmovdqa64 (%rsi), %zmm16
	vptestnmb %zmm16, %zmm16, %k0
	kmovq %k0, %rcx
	test %rcx, %rcx
	jne .L\name\()_0
	vmovdqu64 %zmm16, (%rsi,%rdx)
	add $64, %rsi
	test $192, %esi
	jne 7b
	.p2align 5
3:	vmovdqa64 (%rsi), %zmm16
	vmovdqa64 64(%rsi), %zmm17
	vmovdqa64 128(%rsi), %zmm18
	vmovdqa64 192(%rsi), %zmm19
	vpminub %zmm16, %zmm17, %zmm20
	vpminub %zmm18, %zmm19, %zmm21
	vpminub %zmm20, %zmm21, %zmm20
	vptestnmb %zmm20, %zmm20, %k0
	kortestq %k0, %k0
	jne 6b
	vmovdqu64 %zmm16, (%rsi,%rdx)
	vmovdqu64 %zmm17, 64(%rsi,%rdx)
	vmovdqu64 %zmm18, 128(%rsi,%rdx)
	vmovdqu64 %zmm19, 192(%rsi,%rdx)
	add $256, %rsi
	jmp 3b
	.irp i, 0, 64, 128, 192
.L\name\()_\i:
	blsmsk %rcx, %r8
	kmovq %r8, %k1
	vmovdqu8 %zmm16, \i(%rsi,%rdx){%k1}
	.if \to_end
	tzcnt %rcx, %rcx
	lea \i(%rsi,%rcx), %rax
	add %rdx, %rax
	.endif
	ret
	.endr
	end \name
	.endm
	strcpy4 blc_strcpy_v4, 0
	strcpy4 blc_stpcpy_v4, 1
