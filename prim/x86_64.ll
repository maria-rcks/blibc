; What Blood 0.0.22 has no words for, as functions that always inline: raw loads and stores,
; system calls, the thread pointer, atomics, calls through a pointer, and vector compares.
; Every pointer is an i64. A name that ends in _v3 may use AVX2 and BMI2: only _v3 code calls it.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i8 @blp_ld8(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load i8, ptr %q, align 1
  ret i8 %v
}
define void @blp_st8(i64 %p, i8 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store i8 %v, ptr %q, align 1
  ret void
}
define i16 @blp_ld16(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load i16, ptr %q, align 1
  ret i16 %v
}
define void @blp_st16(i64 %p, i16 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store i16 %v, ptr %q, align 1
  ret void
}
define i32 @blp_ld32(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load i32, ptr %q, align 1
  ret i32 %v
}
define void @blp_st32(i64 %p, i32 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store i32 %v, ptr %q, align 1
  ret void
}
define i64 @blp_ld64(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load i64, ptr %q, align 1
  ret i64 %v
}
define void @blp_st64(i64 %p, i64 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store i64 %v, ptr %q, align 1
  ret void
}
define i64 @blp_sys0(i64 %n) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},~{rcx},~{r11},~{memory}"(i64 %n)
  ret i64 %r
}
define i64 @blp_sys1(i64 %n, i64 %a0) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},~{rcx},~{r11},~{memory}"(i64 %n, i64 %a0)
  ret i64 %r
}
define i64 @blp_sys2(i64 %n, i64 %a0, i64 %a1) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},~{rcx},~{r11},~{memory}"(i64 %n, i64 %a0, i64 %a1)
  ret i64 %r
}
define i64 @blp_sys3(i64 %n, i64 %a0, i64 %a1, i64 %a2) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},~{rcx},~{r11},~{memory}"(i64 %n, i64 %a0, i64 %a1, i64 %a2)
  ret i64 %r
}
define i64 @blp_sys4(i64 %n, i64 %a0, i64 %a1, i64 %a2, i64 %a3) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},{r10},~{rcx},~{r11},~{memory}"(i64 %n, i64 %a0, i64 %a1, i64 %a2, i64 %a3)
  ret i64 %r
}
define i64 @blp_sys5(i64 %n, i64 %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},{r10},{r8},~{rcx},~{r11},~{memory}"(i64 %n, i64 %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4)
  ret i64 %r
}
define i64 @blp_sys6(i64 %n, i64 %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4, i64 %a5) #0 {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},{r10},{r8},{r9},~{rcx},~{r11},~{memory}"(i64 %n, i64 %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4, i64 %a5)
  ret i64 %r
}

; the thread pointer, and one word of the thread's block by its offset
define i64 @blp_tp() #0 {
  %r = load i64, ptr addrspace(257) null, align 8
  ret i64 %r
}
define void @blp_set_fs(i64 %p) #0 {
  call void asm sideeffect "wrfsbase $0", "r,~{memory}"(i64 %p)
  ret void
}
define void @blp_say(ptr %p, i64 %n) #0 {
  %a = ptrtoint ptr %p to i64
  %r = call i64 @blp_sys3(i64 1, i64 2, i64 %a, i64 %n)
  ret void
}
define i64 @blp_never() #0 {
  ret i64 0
}
; the same value, as one the optimizer knows nothing about
define i64 @blp_same(i64 %v) #0 {
  %r = call i64 asm "", "=r,0"(i64 %v)
  ret i64 %r
}
; no instruction, but the compiler lays out the code so that the way past here is the one with a jump
define void @blp_rarely() #0 {
  call void asm sideeffect "", ""() cold
  ret void
}
define void @blp_barrier() #0 {
  call void asm sideeffect "", "~{memory}"()
  ret void
}
define void @blp_pause() #0 {
  call void asm sideeffect "pause", ""()
  ret void
}
define void @blp_trap() #0 {
  call void asm sideeffect "hlt", ""()
  ret void
}
define i64 @blp_addr(ptr %p, i64 %n) #0 {
  %r = ptrtoint ptr %p to i64
  ret i64 %r
}

define i32 @blp_ald32(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load atomic i32, ptr %q seq_cst, align 4
  ret i32 %v
}
define void @blp_ast32(i64 %p, i32 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store atomic i32 %v, ptr %q release, align 4
  ret void
}
define i32 @blp_xchg32(i64 %p, i32 %v) #0 {
  %q = inttoptr i64 %p to ptr
  %r = atomicrmw xchg ptr %q, i32 %v seq_cst
  ret i32 %r
}
define i32 @blp_add32(i64 %p, i32 %v) #0 {
  %q = inttoptr i64 %p to ptr
  %r = atomicrmw add ptr %q, i32 %v seq_cst
  ret i32 %r
}
; the value found: equal to %o when the swap happened
define i32 @blp_cas32(i64 %p, i32 %o, i32 %n) #0 {
  %q = inttoptr i64 %p to ptr
  %x = cmpxchg ptr %q, i32 %o, i32 %n seq_cst seq_cst
  %r = extractvalue { i32, i1 } %x, 0
  ret i32 %r
}
define i64 @blp_ald64(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load atomic i64, ptr %q seq_cst, align 8
  ret i64 %v
}
define void @blp_ast64(i64 %p, i64 %v) #0 {
  %q = inttoptr i64 %p to ptr
  store atomic i64 %v, ptr %q release, align 8
  ret void
}
define i64 @blp_xchg64(i64 %p, i64 %v) #0 {
  %q = inttoptr i64 %p to ptr
  %r = atomicrmw xchg ptr %q, i64 %v seq_cst
  ret i64 %r
}
define i64 @blp_add64(i64 %p, i64 %v) #0 {
  %q = inttoptr i64 %p to ptr
  %r = atomicrmw add ptr %q, i64 %v seq_cst
  ret i64 %r
}
; the value found: equal to %o when the swap happened
define i64 @blp_cas64(i64 %p, i64 %o, i64 %n) #0 {
  %q = inttoptr i64 %p to ptr
  %x = cmpxchg ptr %q, i64 %o, i64 %n seq_cst seq_cst
  %r = extractvalue { i64, i1 } %x, 0
  ret i64 %r
}
define i64 @blp_call0(i64 %f) #0 {
  %q = inttoptr i64 %f to ptr
  %r = call i64 %q()
  ret i64 %r
}
define i64 @blp_call1(i64 %f, i64 %a0) #0 {
  %q = inttoptr i64 %f to ptr
  %r = call i64 %q(i64 %a0)
  ret i64 %r
}
define i64 @blp_call2(i64 %f, i64 %a0, i64 %a1) #0 {
  %q = inttoptr i64 %f to ptr
  %r = call i64 %q(i64 %a0, i64 %a1)
  ret i64 %r
}
define i64 @blp_call3(i64 %f, i64 %a0, i64 %a1, i64 %a2) #0 {
  %q = inttoptr i64 %f to ptr
  %r = call i64 %q(i64 %a0, i64 %a1, i64 %a2)
  ret i64 %r
}
define i64 @blp_call4(i64 %f, i64 %a0, i64 %a1, i64 %a2, i64 %a3) #0 {
  %q = inttoptr i64 %f to ptr
  %r = call i64 %q(i64 %a0, i64 %a1, i64 %a2, i64 %a3)
  ret i64 %r
}

; cpuid: eax | ebx << 32, then ecx | edx << 32
define i64 @blp_cpuid_ab(i32 %l, i32 %s) #0 {
  %r = call { i32, i32, i32, i32 } asm sideeffect "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 %l, i32 %s)
  %a = extractvalue { i32, i32, i32, i32 } %r, 0
  %b = extractvalue { i32, i32, i32, i32 } %r, 1
  %a64 = zext i32 %a to i64
  %b64 = zext i32 %b to i64
  %bs = shl i64 %b64, 32
  %o = or i64 %bs, %a64
  ret i64 %o
}
define i64 @blp_cpuid_cd(i32 %l, i32 %s) #0 {
  %r = call { i32, i32, i32, i32 } asm sideeffect "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 %l, i32 %s)
  %a = extractvalue { i32, i32, i32, i32 } %r, 2
  %b = extractvalue { i32, i32, i32, i32 } %r, 3
  %a64 = zext i32 %a to i64
  %b64 = zext i32 %b to i64
  %bs = shl i64 %b64, 32
  %o = or i64 %bs, %a64
  ret i64 %o
}
define i32 @blp_xgetbv() #0 {
  %r = call { i32, i32 } asm sideeffect "xgetbv", "={ax},={dx},{cx}"(i32 0)
  %a = extractvalue { i32, i32 } %r, 0
  ret i32 %a
}
define void @blp_movsb(i64 %d, i64 %s, i64 %n) #0 {
  %r = call { i64, i64, i64 } asm sideeffect "rep movsb", "={di},={si},={cx},{di},{si},{cx},~{memory}"(i64 %d, i64 %s, i64 %n)
  ret void
}
define void @blp_stosb(i64 %d, i8 %c, i64 %n) #0 {
  %r = call { i64, i64 } asm sideeffect "rep stosb", "={di},={cx},{di},{al},{cx},~{memory}"(i64 %d, i8 %c, i64 %n)
  ret void
}
; vectors: a mask has one bit for each byte, bit 0 for the byte at the lowest address

define i32 @blp_eq16(i64 %p, i8 %c) #0 {
  %ap = inttoptr i64 %p to ptr
  %a = load <16 x i8>, ptr %ap, align 1
  %s0 = insertelement <16 x i8> poison, i8 %c, i32 0
  %s = shufflevector <16 x i8> %s0, <16 x i8> poison, <16 x i32> zeroinitializer
  %m = icmp eq <16 x i8> %a, %s
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
; bytes equal to %c or zero
define i32 @blp_eqz16(i64 %p, i8 %c) #0 {
  %ap = inttoptr i64 %p to ptr
  %a = load <16 x i8>, ptr %ap, align 1
  %s0 = insertelement <16 x i8> poison, i8 %c, i32 0
  %s = shufflevector <16 x i8> %s0, <16 x i8> poison, <16 x i32> zeroinitializer
  %x = xor <16 x i8> %a, %s
  %u = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %a, <16 x i8> %x)
  %m = icmp eq <16 x i8> %u, zeroinitializer
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
define i32 @blp_ne16(i64 %p, i64 %q) #0 {
  %ap = inttoptr i64 %p to ptr
  %a = load <16 x i8>, ptr %ap, align 1
  %dp = inttoptr i64 %q to ptr
  %d = load <16 x i8>, ptr %dp, align 1
  %m = icmp ne <16 x i8> %a, %d
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
; bytes that differ, or are zero in %p
define i32 @blp_nez16(i64 %p, i64 %q) #0 {
  %ap = inttoptr i64 %p to ptr
  %a = load <16 x i8>, ptr %ap, align 1
  %dp = inttoptr i64 %q to ptr
  %d = load <16 x i8>, ptr %dp, align 1
  %e = icmp eq <16 x i8> %a, %d
  %k = select <16 x i1> %e, <16 x i8> %a, <16 x i8> zeroinitializer
  %m = icmp eq <16 x i8> %k, zeroinitializer
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
define void @blp_cp16(i64 %d, i64 %s) #0 {
  %ap = inttoptr i64 %s to ptr
  %a = load <16 x i8>, ptr %ap, align 1
  %dp = inttoptr i64 %d to ptr
  store <16 x i8> %a, ptr %dp, align 1
  ret void
}
; both ends of a block, read before either is written, so the two may overlap
define void @blp_cpe16(i64 %d, i64 %s, i64 %n) #0 {
  %o = sub i64 %n, 16
  %s2 = add i64 %s, %o
  %d2 = add i64 %d, %o
  %ap = inttoptr i64 %s to ptr
  %a = load <16 x i8>, ptr %ap, align 1
  %bp = inttoptr i64 %s2 to ptr
  %b = load <16 x i8>, ptr %bp, align 1
  %dp = inttoptr i64 %d to ptr
  %dq = inttoptr i64 %d2 to ptr
  store <16 x i8> %a, ptr %dp, align 1
  store <16 x i8> %b, ptr %dq, align 1
  ret void
}
; four vectors, all read before the first is written
define void @blp_cp64(i64 %d, i64 %s) #0 {
  %sp = inttoptr i64 %s to ptr
  %dp = inttoptr i64 %d to ptr
  %v = load <64 x i8>, ptr %sp, align 1
  store <64 x i8> %v, ptr %dp, align 1
  ret void
}
define void @blp_set16(i64 %d, i8 %c) #0 {
  %s0 = insertelement <16 x i8> poison, i8 %c, i32 0
  %s = shufflevector <16 x i8> %s0, <16 x i8> poison, <16 x i32> zeroinitializer
  %dp = inttoptr i64 %d to ptr
  store <16 x i8> %s, ptr %dp, align 1
  ret void
}
declare <16 x i8> @llvm.umin.v16i8(<16 x i8>, <16 x i8>)
define i32 @blp_eq32_v3(i64 %p, i8 %c) #2 {
  %ap = inttoptr i64 %p to ptr
  %a = load <32 x i8>, ptr %ap, align 1
  %s0 = insertelement <32 x i8> poison, i8 %c, i32 0
  %s = shufflevector <32 x i8> %s0, <32 x i8> poison, <32 x i32> zeroinitializer
  %m = icmp eq <32 x i8> %a, %s
  %b = bitcast <32 x i1> %m to i32
  ret i32 %b
}
; bytes equal to %c or zero
define i32 @blp_eqz32_v3(i64 %p, i8 %c) #2 {
  %ap = inttoptr i64 %p to ptr
  %a = load <32 x i8>, ptr %ap, align 1
  %s0 = insertelement <32 x i8> poison, i8 %c, i32 0
  %s = shufflevector <32 x i8> %s0, <32 x i8> poison, <32 x i32> zeroinitializer
  %x = xor <32 x i8> %a, %s
  %u = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %a, <32 x i8> %x)
  %m = icmp eq <32 x i8> %u, zeroinitializer
  %b = bitcast <32 x i1> %m to i32
  ret i32 %b
}
define i32 @blp_ne32_v3(i64 %p, i64 %q) #2 {
  %ap = inttoptr i64 %p to ptr
  %a = load <32 x i8>, ptr %ap, align 1
  %dp = inttoptr i64 %q to ptr
  %d = load <32 x i8>, ptr %dp, align 1
  %m = icmp ne <32 x i8> %a, %d
  %b = bitcast <32 x i1> %m to i32
  ret i32 %b
}
; bytes that differ, or are zero in %p
define i32 @blp_nez32_v3(i64 %p, i64 %q) #2 {
  %ap = inttoptr i64 %p to ptr
  %a = load <32 x i8>, ptr %ap, align 1
  %dp = inttoptr i64 %q to ptr
  %d = load <32 x i8>, ptr %dp, align 1
  %e = icmp eq <32 x i8> %a, %d
  %k = select <32 x i1> %e, <32 x i8> %a, <32 x i8> zeroinitializer
  %m = icmp eq <32 x i8> %k, zeroinitializer
  %b = bitcast <32 x i1> %m to i32
  ret i32 %b
}
define void @blp_cp32_v3(i64 %d, i64 %s) #2 {
  %ap = inttoptr i64 %s to ptr
  %a = load <32 x i8>, ptr %ap, align 1
  %dp = inttoptr i64 %d to ptr
  store <32 x i8> %a, ptr %dp, align 1
  ret void
}
; both ends of a block, read before either is written, so the two may overlap
define void @blp_cpe32_v3(i64 %d, i64 %s, i64 %n) #2 {
  %o = sub i64 %n, 32
  %s2 = add i64 %s, %o
  %d2 = add i64 %d, %o
  %ap = inttoptr i64 %s to ptr
  %a = load <32 x i8>, ptr %ap, align 1
  %bp = inttoptr i64 %s2 to ptr
  %b = load <32 x i8>, ptr %bp, align 1
  %dp = inttoptr i64 %d to ptr
  %dq = inttoptr i64 %d2 to ptr
  store <32 x i8> %a, ptr %dp, align 1
  store <32 x i8> %b, ptr %dq, align 1
  ret void
}
; four vectors, all read before the first is written
define void @blp_cp128_v3(i64 %d, i64 %s) #2 {
  %sp = inttoptr i64 %s to ptr
  %dp = inttoptr i64 %d to ptr
  %v = load <128 x i8>, ptr %sp, align 1
  store <128 x i8> %v, ptr %dp, align 1
  ret void
}
define void @blp_set32_v3(i64 %d, i8 %c) #2 {
  %s0 = insertelement <32 x i8> poison, i8 %c, i32 0
  %s = shufflevector <32 x i8> %s0, <32 x i8> poison, <32 x i32> zeroinitializer
  %dp = inttoptr i64 %d to ptr
  store <32 x i8> %s, ptr %dp, align 1
  ret void
}
declare <32 x i8> @llvm.umin.v32i8(<32 x i8>, <32 x i8>)

; whole vectors cross as a struct of bytes (16 of them in two registers, as the ABI says), which the optimizer turns back into a register
%V16 = type { [16 x i8] }
define { i64, i64 } @blp_ldv16(i64 %p) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load { i64, i64 }, ptr %q, align 1
  ret { i64, i64 } %v
}
define void @blp_stv16(i64 %p, ptr %i) #0 {
  %q = inttoptr i64 %p to ptr
  %v = load <16 x i8>, ptr %i, align 1
  store <16 x i8> %v, ptr %q, align 1
  ret void
}
%V32 = type { [32 x i8] }
define void @blp_ldv32_v3(ptr sret(%V32) %o, i64 %p) #2 {
  %q = inttoptr i64 %p to ptr
  %v = load <32 x i8>, ptr %q, align 1
  store <32 x i8> %v, ptr %o, align 1
  ret void
}
define void @blp_stv32_v3(i64 %p, ptr %i) #2 {
  %q = inttoptr i64 %p to ptr
  %v = load <32 x i8>, ptr %i, align 1
  store <32 x i8> %v, ptr %q, align 1
  ret void
}

; over 128 bytes: whether any is equal to %c, or any differs; the bits only say yes or no
define i32 @blp_any128_v3(i64 %p, i8 %c) #2 {
  %s0 = insertelement <32 x i8> poison, i8 %c, i32 0
  %s = shufflevector <32 x i8> %s0, <32 x i8> poison, <32 x i32> zeroinitializer
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <32 x i8>, ptr %v0p, align 1
  %m0 = icmp eq <32 x i8> %v0, %s
  %v1a = add i64 %p, 32
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <32 x i8>, ptr %v1p, align 1
  %m1 = icmp eq <32 x i8> %v1, %s
  %v2a = add i64 %p, 64
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <32 x i8>, ptr %v2p, align 1
  %m2 = icmp eq <32 x i8> %v2, %s
  %v3a = add i64 %p, 96
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <32 x i8>, ptr %v3p, align 1
  %m3 = icmp eq <32 x i8> %v3, %s
  %o1 = or <32 x i1> %m0, %m1
  %o2 = or <32 x i1> %m2, %m3
  %o = or <32 x i1> %o1, %o2
  %b = bitcast <32 x i1> %o to i32
  ret i32 %b
}
define i32 @blp_diff128_v3(i64 %p, i64 %q) #2 {
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <32 x i8>, ptr %v0p, align 1
  %w0a = add i64 %q, 0
  %w0p = inttoptr i64 %w0a to ptr
  %w0 = load <32 x i8>, ptr %w0p, align 1
  %m0 = icmp ne <32 x i8> %v0, %w0
  %v1a = add i64 %p, 32
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <32 x i8>, ptr %v1p, align 1
  %w1a = add i64 %q, 32
  %w1p = inttoptr i64 %w1a to ptr
  %w1 = load <32 x i8>, ptr %w1p, align 1
  %m1 = icmp ne <32 x i8> %v1, %w1
  %v2a = add i64 %p, 64
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <32 x i8>, ptr %v2p, align 1
  %w2a = add i64 %q, 64
  %w2p = inttoptr i64 %w2a to ptr
  %w2 = load <32 x i8>, ptr %w2p, align 1
  %m2 = icmp ne <32 x i8> %v2, %w2
  %v3a = add i64 %p, 96
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <32 x i8>, ptr %v3p, align 1
  %w3a = add i64 %q, 96
  %w3p = inttoptr i64 %w3a to ptr
  %w3 = load <32 x i8>, ptr %w3p, align 1
  %m3 = icmp ne <32 x i8> %v3, %w3
  %o1 = or <32 x i1> %m0, %m1
  %o2 = or <32 x i1> %m2, %m3
  %o = or <32 x i1> %o1, %o2
  %b = bitcast <32 x i1> %o to i32
  ret i32 %b
}
define i32 @blp_diffz128_v3(i64 %p, i64 %q) #2 {
  ; the same, or a zero in %p
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <32 x i8>, ptr %v0p, align 1
  %w0a = add i64 %q, 0
  %w0p = inttoptr i64 %w0a to ptr
  %w0 = load <32 x i8>, ptr %w0p, align 1
  %e0 = icmp eq <32 x i8> %v0, %w0
  %k0 = select <32 x i1> %e0, <32 x i8> %v0, <32 x i8> zeroinitializer
  %m0 = icmp eq <32 x i8> %k0, zeroinitializer
  %v1a = add i64 %p, 32
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <32 x i8>, ptr %v1p, align 1
  %w1a = add i64 %q, 32
  %w1p = inttoptr i64 %w1a to ptr
  %w1 = load <32 x i8>, ptr %w1p, align 1
  %e1 = icmp eq <32 x i8> %v1, %w1
  %k1 = select <32 x i1> %e1, <32 x i8> %v1, <32 x i8> zeroinitializer
  %m1 = icmp eq <32 x i8> %k1, zeroinitializer
  %v2a = add i64 %p, 64
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <32 x i8>, ptr %v2p, align 1
  %w2a = add i64 %q, 64
  %w2p = inttoptr i64 %w2a to ptr
  %w2 = load <32 x i8>, ptr %w2p, align 1
  %e2 = icmp eq <32 x i8> %v2, %w2
  %k2 = select <32 x i1> %e2, <32 x i8> %v2, <32 x i8> zeroinitializer
  %m2 = icmp eq <32 x i8> %k2, zeroinitializer
  %v3a = add i64 %p, 96
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <32 x i8>, ptr %v3p, align 1
  %w3a = add i64 %q, 96
  %w3p = inttoptr i64 %w3a to ptr
  %w3 = load <32 x i8>, ptr %w3p, align 1
  %e3 = icmp eq <32 x i8> %v3, %w3
  %k3 = select <32 x i1> %e3, <32 x i8> %v3, <32 x i8> zeroinitializer
  %m3 = icmp eq <32 x i8> %k3, zeroinitializer
  %o1 = or <32 x i1> %m0, %m1
  %o2 = or <32 x i1> %m2, %m3
  %o = or <32 x i1> %o1, %o2
  %b = bitcast <32 x i1> %o to i32
  ret i32 %b
}

; 64 bytes at once: whether one is %c; is %c or zero; differs; differs or is zero
define i32 @blp_any64(i64 %p, i8 %c) #0 {
  %s0 = insertelement <16 x i8> poison, i8 %c, i32 0
  %s = shufflevector <16 x i8> %s0, <16 x i8> poison, <16 x i32> zeroinitializer
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <16 x i8>, ptr %v0p, align 1
  %x0 = xor <16 x i8> %v0, %s
  %r0 = add <16 x i8> %x0, zeroinitializer
  %v1a = add i64 %p, 16
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <16 x i8>, ptr %v1p, align 1
  %x1 = xor <16 x i8> %v1, %s
  %r1 = add <16 x i8> %x1, zeroinitializer
  %v2a = add i64 %p, 32
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <16 x i8>, ptr %v2p, align 1
  %x2 = xor <16 x i8> %v2, %s
  %r2 = add <16 x i8> %x2, zeroinitializer
  %v3a = add i64 %p, 48
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <16 x i8>, ptr %v3p, align 1
  %x3 = xor <16 x i8> %v3, %s
  %r3 = add <16 x i8> %x3, zeroinitializer
  %u1 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r0, <16 x i8> %r1)
  %u2 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r2, <16 x i8> %r3)
  %u = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %u1, <16 x i8> %u2)
  %m = icmp eq <16 x i8> %u, zeroinitializer
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
define i32 @blp_anyz64(i64 %p, i8 %c) #0 {
  %s0 = insertelement <16 x i8> poison, i8 %c, i32 0
  %s = shufflevector <16 x i8> %s0, <16 x i8> poison, <16 x i32> zeroinitializer
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <16 x i8>, ptr %v0p, align 1
  %x0 = xor <16 x i8> %v0, %s
  %r0 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %v0, <16 x i8> %x0)
  %v1a = add i64 %p, 16
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <16 x i8>, ptr %v1p, align 1
  %x1 = xor <16 x i8> %v1, %s
  %r1 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %v1, <16 x i8> %x1)
  %v2a = add i64 %p, 32
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <16 x i8>, ptr %v2p, align 1
  %x2 = xor <16 x i8> %v2, %s
  %r2 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %v2, <16 x i8> %x2)
  %v3a = add i64 %p, 48
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <16 x i8>, ptr %v3p, align 1
  %x3 = xor <16 x i8> %v3, %s
  %r3 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %v3, <16 x i8> %x3)
  %u1 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r0, <16 x i8> %r1)
  %u2 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r2, <16 x i8> %r3)
  %u = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %u1, <16 x i8> %u2)
  %m = icmp eq <16 x i8> %u, zeroinitializer
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
define i32 @blp_diff64(i64 %p, i64 %q) #0 {
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <16 x i8>, ptr %v0p, align 1
  %w0a = add i64 %q, 0
  %w0p = inttoptr i64 %w0a to ptr
  %w0 = load <16 x i8>, ptr %w0p, align 1
  %e0 = icmp eq <16 x i8> %v0, %w0
  %r0 = sext <16 x i1> %e0 to <16 x i8>
  %v1a = add i64 %p, 16
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <16 x i8>, ptr %v1p, align 1
  %w1a = add i64 %q, 16
  %w1p = inttoptr i64 %w1a to ptr
  %w1 = load <16 x i8>, ptr %w1p, align 1
  %e1 = icmp eq <16 x i8> %v1, %w1
  %r1 = sext <16 x i1> %e1 to <16 x i8>
  %v2a = add i64 %p, 32
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <16 x i8>, ptr %v2p, align 1
  %w2a = add i64 %q, 32
  %w2p = inttoptr i64 %w2a to ptr
  %w2 = load <16 x i8>, ptr %w2p, align 1
  %e2 = icmp eq <16 x i8> %v2, %w2
  %r2 = sext <16 x i1> %e2 to <16 x i8>
  %v3a = add i64 %p, 48
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <16 x i8>, ptr %v3p, align 1
  %w3a = add i64 %q, 48
  %w3p = inttoptr i64 %w3a to ptr
  %w3 = load <16 x i8>, ptr %w3p, align 1
  %e3 = icmp eq <16 x i8> %v3, %w3
  %r3 = sext <16 x i1> %e3 to <16 x i8>
  %u1 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r0, <16 x i8> %r1)
  %u2 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r2, <16 x i8> %r3)
  %u = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %u1, <16 x i8> %u2)
  %m = icmp eq <16 x i8> %u, zeroinitializer
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
define i32 @blp_diffz64(i64 %p, i64 %q) #0 {
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <16 x i8>, ptr %v0p, align 1
  %w0a = add i64 %q, 0
  %w0p = inttoptr i64 %w0a to ptr
  %w0 = load <16 x i8>, ptr %w0p, align 1
  %e0 = icmp eq <16 x i8> %v0, %w0
  %r0 = select <16 x i1> %e0, <16 x i8> %v0, <16 x i8> zeroinitializer
  %v1a = add i64 %p, 16
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <16 x i8>, ptr %v1p, align 1
  %w1a = add i64 %q, 16
  %w1p = inttoptr i64 %w1a to ptr
  %w1 = load <16 x i8>, ptr %w1p, align 1
  %e1 = icmp eq <16 x i8> %v1, %w1
  %r1 = select <16 x i1> %e1, <16 x i8> %v1, <16 x i8> zeroinitializer
  %v2a = add i64 %p, 32
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <16 x i8>, ptr %v2p, align 1
  %w2a = add i64 %q, 32
  %w2p = inttoptr i64 %w2a to ptr
  %w2 = load <16 x i8>, ptr %w2p, align 1
  %e2 = icmp eq <16 x i8> %v2, %w2
  %r2 = select <16 x i1> %e2, <16 x i8> %v2, <16 x i8> zeroinitializer
  %v3a = add i64 %p, 48
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <16 x i8>, ptr %v3p, align 1
  %w3a = add i64 %q, 48
  %w3p = inttoptr i64 %w3a to ptr
  %w3 = load <16 x i8>, ptr %w3p, align 1
  %e3 = icmp eq <16 x i8> %v3, %w3
  %r3 = select <16 x i1> %e3, <16 x i8> %v3, <16 x i8> zeroinitializer
  %u1 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r0, <16 x i8> %r1)
  %u2 = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %r2, <16 x i8> %r3)
  %u = call <16 x i8> @llvm.umin.v16i8(<16 x i8> %u1, <16 x i8> %u2)
  %m = icmp eq <16 x i8> %u, zeroinitializer
  %b = bitcast <16 x i1> %m to i16
  %z = zext i16 %b to i32
  ret i32 %z
}
define i32 @blp_anyz128_v3(i64 %p, i8 %c) #2 {
  %s0 = insertelement <32 x i8> poison, i8 %c, i32 0
  %s = shufflevector <32 x i8> %s0, <32 x i8> poison, <32 x i32> zeroinitializer
  %v0a = add i64 %p, 0
  %v0p = inttoptr i64 %v0a to ptr
  %v0 = load <32 x i8>, ptr %v0p, align 1
  %x0 = xor <32 x i8> %v0, %s
  %r0 = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %v0, <32 x i8> %x0)
  %v1a = add i64 %p, 32
  %v1p = inttoptr i64 %v1a to ptr
  %v1 = load <32 x i8>, ptr %v1p, align 1
  %x1 = xor <32 x i8> %v1, %s
  %r1 = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %v1, <32 x i8> %x1)
  %v2a = add i64 %p, 64
  %v2p = inttoptr i64 %v2a to ptr
  %v2 = load <32 x i8>, ptr %v2p, align 1
  %x2 = xor <32 x i8> %v2, %s
  %r2 = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %v2, <32 x i8> %x2)
  %v3a = add i64 %p, 96
  %v3p = inttoptr i64 %v3a to ptr
  %v3 = load <32 x i8>, ptr %v3p, align 1
  %x3 = xor <32 x i8> %v3, %s
  %r3 = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %v3, <32 x i8> %x3)
  %u1 = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %r0, <32 x i8> %r1)
  %u2 = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %r2, <32 x i8> %r3)
  %u = call <32 x i8> @llvm.umin.v32i8(<32 x i8> %u1, <32 x i8> %u2)
  %m = icmp eq <32 x i8> %u, zeroinitializer
  %b = bitcast <32 x i1> %m to i32
  ret i32 %b
}

; AVX-512, 64 bytes at a time. In machine code because it must stay in registers 16 to 31: only those
; need no clearing before code that uses the older ones, and nothing in LLVM's IR can ask for them.
; Equal to %c; equal to it or zero; different; different or zero in %p. One bit for each byte.
define i64 @blp_eq64_v4(i64 %p, i32 %c) #0 {
  %r = call i64 asm sideeffect "vpbroadcastb $2, %zmm16; vpcmpeqb ($1), %zmm16, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{k1},~{memory},~{flags}"(i64 %p, i32 %c)
  ret i64 %r
}
define i64 @blp_eqz64_v4(i64 %p, i32 %c) #0 {
  %r = call i64 asm sideeffect "vpbroadcastb $2, %zmm16; vmovdqu64 ($1), %zmm17; vpxorq %zmm17, %zmm16, %zmm16; vpminub %zmm17, %zmm16, %zmm16; vptestnmb %zmm16, %zmm16, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{xmm17},~{k1},~{memory},~{flags}"(i64 %p, i32 %c)
  ret i64 %r
}
define i64 @blp_ne64_v4(i64 %p, i64 %q) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($1), %zmm16; vpcmpneqb ($2), %zmm16, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{k1},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i64 %r
}
; up to 64 bytes in one step, without a branch on how many. Bytes outside aren't touched
define void @blp_setm64_v4(i64 %d, i32 %c, i64 %n) #0 {
  call void asm sideeffect "vpbroadcastb $1, %zmm16; bzhiq $2, $3, %rax; kmovq %rax, %k1; vmovdqu8 %zmm16, ($0) {%k1}", "r,r,r,r,~{rax},~{xmm16},~{k1},~{memory},~{flags}"(i64 %d, i32 %c, i64 %n, i64 -1)
  ret void
}
define i64 @blp_nem64_v4(i64 %p, i64 %q, i64 %n) #0 {
  %r = call i64 asm sideeffect "bzhiq $3, $4, $0; kmovq $0, %k1; vmovdqu8 ($1), %zmm16 {%k1} {z}; vpcmpneqb ($2), %zmm16, %k2 {%k1}; kmovq %k2, $0", "=&r,r,r,r,r,~{xmm16},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i64 %q, i64 %n, i64 -1)
  ret i64 %r
}
; copies 64 bytes, or up to the first zero, and answers where zeros are
define i64 @blp_cpz64_v4(i64 %d, i64 %s) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($2), %zmm16; vptestnmb %zmm16, %zmm16, %k1; kmovq %k1, $0; blsmskq $0, %rax; kmovq %rax, %k2; vmovdqu8 %zmm16, ($1) {%k2}", "=&r,r,r,~{rax},~{xmm16},~{k1},~{k2},~{memory},~{flags}"(i64 %d, i64 %s)
  ret i64 %r
}
; the first look of a comparison takes 32 bytes: with 64, one of the two would nearly always be across two cache lines
define i64 @blp_nez32_v4(i64 %p, i64 %q) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($1), %ymm16; vptestmb %ymm16, %ymm16, %k1; vpcmpeqb ($2), %ymm16, %k2 {%k1}; kmovd %k2, ${0:k}; incl ${0:k}", "=r,r,r,~{xmm16},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i64 %r
}
; first looks with AVX2, for functions that every processor has and that have asked v3(): one block of machine code each, that
; leaves the upper halves of the registers clear
define i64 @blp_eq64_if_v3(i64 %p, i32 %c) #0 {
  %r = call i64 asm sideeffect "vmovd $2, %xmm0; vpbroadcastb %xmm0, %ymm0; vpcmpeqb 32($1), %ymm0, %ymm1; vpcmpeqb ($1), %ymm0, %ymm0; vpmovmskb %ymm1, %eax; vpmovmskb %ymm0, ${0:k}; vzeroupper; shlq $$32, %rax; orq %rax, $0", "=&r,r,r,~{rax},~{xmm0},~{xmm1},~{xmm2},~{xmm3},~{xmm4},~{xmm5},~{xmm6},~{xmm7},~{xmm8},~{xmm9},~{xmm10},~{xmm11},~{xmm12},~{xmm13},~{xmm14},~{xmm15},~{memory},~{flags}"(i64 %p, i32 %c)
  ret i64 %r
}
define i32 @blp_zero32_if_v3(i64 %p) #0 {
  %r = call i32 asm sideeffect "vpxor %xmm0, %xmm0, %xmm0; vpcmpeqb ($1), %ymm0, %ymm0; vpmovmskb %ymm0, $0; vzeroupper", "=r,r,~{xmm0},~{xmm1},~{xmm2},~{xmm3},~{xmm4},~{xmm5},~{xmm6},~{xmm7},~{xmm8},~{xmm9},~{xmm10},~{xmm11},~{xmm12},~{xmm13},~{xmm14},~{xmm15},~{memory},~{flags}"(i64 %p)
  ret i32 %r
}
define i32 @blp_eqz32_if_v3(i64 %p, i32 %c) #0 {
  %r = call i32 asm sideeffect "vmovd $2, %xmm0; vpbroadcastb %xmm0, %ymm0; vmovdqu ($1), %ymm1; vpxor %ymm1, %ymm0, %ymm0; vpminub %ymm1, %ymm0, %ymm0; vpxor %xmm1, %xmm1, %xmm1; vpcmpeqb %ymm1, %ymm0, %ymm0; vpmovmskb %ymm0, $0; vzeroupper", "=r,r,r,~{xmm0},~{xmm1},~{xmm2},~{xmm3},~{xmm4},~{xmm5},~{xmm6},~{xmm7},~{xmm8},~{xmm9},~{xmm10},~{xmm11},~{xmm12},~{xmm13},~{xmm14},~{xmm15},~{memory},~{flags}"(i64 %p, i32 %c)
  ret i32 %r
}
; which of the first n of 32 bytes differ
define i32 @blp_ne32_if_v3(i64 %p, i64 %q, i64 %n) #0 {
  %r = call i32 asm sideeffect "vmovdqu ($1), %ymm0; vpcmpeqb ($2), %ymm0, %ymm0; vpmovmskb %ymm0, $0; vzeroupper; notl $0; bzhil ${3:k}, $0, $0", "=&r,r,r,r,~{xmm0},~{xmm1},~{xmm2},~{xmm3},~{xmm4},~{xmm5},~{xmm6},~{xmm7},~{xmm8},~{xmm9},~{xmm10},~{xmm11},~{xmm12},~{xmm13},~{xmm14},~{xmm15},~{memory},~{flags}"(i64 %p, i64 %q, i64 %n)
  ret i32 %r
}
; 0 when all 32 are equal and not zero
define i32 @blp_nez32_if_v3(i64 %p, i64 %q) #0 {
  %r = call i32 asm sideeffect "vmovdqu ($1), %ymm0; vpcmpeqb ($2), %ymm0, %ymm1; vpminub %ymm1, %ymm0, %ymm0; vpxor %xmm1, %xmm1, %xmm1; vpcmpeqb %ymm1, %ymm0, %ymm0; vpmovmskb %ymm0, $0; vzeroupper", "=r,r,r,~{xmm0},~{xmm1},~{xmm2},~{xmm3},~{xmm4},~{xmm5},~{xmm6},~{xmm7},~{xmm8},~{xmm9},~{xmm10},~{xmm11},~{xmm12},~{xmm13},~{xmm14},~{xmm15},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i32 %r
}
define i64 @blp_nem32_v4(i64 %p, i64 %q, i64 %n) #0 {
  %r = call i64 asm sideeffect "bzhil ${3:k}, $4, ${0:k}; kmovd ${0:k}, %k1; vmovdqu8 ($1), %ymm16 {%k1} {z}; vpcmpneqb ($2), %ymm16, %k2 {%k1}; kmovd %k2, ${0:k}", "=&r,r,r,r,r,~{xmm16},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i64 %q, i64 %n, i32 -1)
  ret i64 %r
}
define i64 @blp_ne32_v4(i64 %p, i64 %q) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($1), %ymm16; vpcmpneqb ($2), %ymm16, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{k1},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i64 %r
}
define i64 @blp_nez64_v4(i64 %p, i64 %q) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($1), %zmm16; vpxorq ($2), %zmm16, %zmm17; vptestmb %zmm16, %zmm16, %k1; vptestnmb %zmm17, %zmm17, %k2 {%k1}; knotq %k2, %k2; kmovq %k2, $0", "=r,r,r,~{xmm16},~{xmm17},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i64 %r
}
; the first %n bytes only, up to 64: nothing past them is read
; 256 bytes at once: whether there is any
define i64 @blp_any256_v4(i64 %p, i32 %c) #0 {
  %r = call i64 asm sideeffect "vpbroadcastb $2, %zmm20; vmovdqu64 ($1), %zmm16; vmovdqu64 64($1), %zmm17; vmovdqu64 128($1), %zmm18; vmovdqu64 192($1), %zmm19; vpxorq %zmm20, %zmm16, %zmm21; vpxorq %zmm20, %zmm17, %zmm22; vpxorq %zmm20, %zmm18, %zmm23; vpxorq %zmm20, %zmm19, %zmm24; vpminub %zmm22, %zmm21, %zmm21; vpminub %zmm23, %zmm21, %zmm21; vpminub %zmm24, %zmm21, %zmm21; vptestnmb %zmm21, %zmm21, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{xmm17},~{xmm18},~{xmm19},~{xmm20},~{xmm21},~{xmm22},~{xmm23},~{xmm24},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i32 %c)
  ret i64 %r
}
define i64 @blp_anyz256_v4(i64 %p, i32 %c) #0 {
  %r = call i64 asm sideeffect "vpbroadcastb $2, %zmm20; vmovdqu64 ($1), %zmm16; vmovdqu64 64($1), %zmm17; vmovdqu64 128($1), %zmm18; vmovdqu64 192($1), %zmm19; vpxorq %zmm20, %zmm16, %zmm21; vpxorq %zmm20, %zmm17, %zmm22; vpxorq %zmm20, %zmm18, %zmm23; vpxorq %zmm20, %zmm19, %zmm24; vpminub %zmm22, %zmm21, %zmm21; vpminub %zmm23, %zmm21, %zmm21; vpminub %zmm24, %zmm21, %zmm21; vpminub %zmm16, %zmm21, %zmm21; vpminub %zmm17, %zmm21, %zmm21; vpminub %zmm18, %zmm21, %zmm21; vpminub %zmm19, %zmm21, %zmm21; vptestnmb %zmm21, %zmm21, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{xmm17},~{xmm18},~{xmm19},~{xmm20},~{xmm21},~{xmm22},~{xmm23},~{xmm24},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i32 %c)
  ret i64 %r
}
define i64 @blp_diff256_v4(i64 %p, i64 %q) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($1), %zmm16; vmovdqu64 64($1), %zmm17; vmovdqu64 128($1), %zmm18; vmovdqu64 192($1), %zmm19; vpxorq ($2), %zmm16, %zmm21; vpxorq 64($2), %zmm17, %zmm22; vpxorq 128($2), %zmm18, %zmm23; vpxorq 192($2), %zmm19, %zmm24; vporq %zmm22, %zmm21, %zmm21; vporq %zmm23, %zmm21, %zmm21; vporq %zmm24, %zmm21, %zmm21; vptestmb %zmm21, %zmm21, %k2; kmovq %k2, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{xmm17},~{xmm18},~{xmm19},~{xmm20},~{xmm21},~{xmm22},~{xmm23},~{xmm24},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i64 %r
}
define i64 @blp_diffz256_v4(i64 %p, i64 %q) #0 {
  %r = call i64 asm sideeffect "vmovdqu64 ($1), %zmm16; vmovdqu64 64($1), %zmm17; vmovdqu64 128($1), %zmm18; vmovdqu64 192($1), %zmm19; vpxorq ($2), %zmm16, %zmm21; vpxorq 64($2), %zmm17, %zmm22; vpxorq 128($2), %zmm18, %zmm23; vpxorq 192($2), %zmm19, %zmm24; vpminub %zmm17, %zmm16, %zmm16; vpminub %zmm18, %zmm16, %zmm16; vpminub %zmm19, %zmm16, %zmm16; vptestnmb %zmm16, %zmm16, %k1; vporq %zmm22, %zmm21, %zmm21; vporq %zmm23, %zmm21, %zmm21; vporq %zmm24, %zmm21, %zmm21; vptestmb %zmm21, %zmm21, %k2; korq %k1, %k2, %k1; kmovq %k1, $0", "=r,r,r,~{xmm16},~{xmm17},~{xmm18},~{xmm19},~{xmm20},~{xmm21},~{xmm22},~{xmm23},~{xmm24},~{k1},~{k2},~{memory},~{flags}"(i64 %p, i64 %q)
  ret i64 %r
}
; copies: 64 to 128 bytes, then 128 to 256; all is read before anything is written. Fills of the same sizes
define void @blp_cpe64_v4(i64 %d, i64 %s, i64 %n) #0 {
  call void asm sideeffect "vmovdqu64 ($1), %zmm16; vmovdqu64 -64($1,$2), %zmm17; vmovdqu64 %zmm16, ($0); vmovdqu64 %zmm17, -64($0,$2)", "r,r,r,~{xmm16},~{xmm17},~{memory},~{flags}"(i64 %d, i64 %s, i64 %n)
  ret void
}
define void @blp_cpe128_v4(i64 %d, i64 %s, i64 %n) #0 {
  call void asm sideeffect "vmovdqu64 ($1), %zmm16; vmovdqu64 64($1), %zmm17; vmovdqu64 -128($1,$2), %zmm18; vmovdqu64 -64($1,$2), %zmm19; vmovdqu64 %zmm16, ($0); vmovdqu64 %zmm17, 64($0); vmovdqu64 %zmm18, -128($0,$2); vmovdqu64 %zmm19, -64($0,$2)", "r,r,r,~{xmm16},~{xmm17},~{xmm18},~{xmm19},~{memory},~{flags}"(i64 %d, i64 %s, i64 %n)
  ret void
}
define void @blp_sete64_v4(i64 %d, i32 %c, i64 %n) #0 {
  call void asm sideeffect "vpbroadcastb $1, %zmm16; vmovdqu64 %zmm16, ($0); vmovdqu64 %zmm16, -64($0,$2)", "r,r,r,~{xmm16},~{memory},~{flags}"(i64 %d, i32 %c, i64 %n)
  ret void
}
define void @blp_sete128_v4(i64 %d, i32 %c, i64 %n) #0 {
  call void asm sideeffect "vpbroadcastb $1, %zmm16; vmovdqu64 %zmm16, ($0); vmovdqu64 %zmm16, 64($0); vmovdqu64 %zmm16, -128($0,$2); vmovdqu64 %zmm16, -64($0,$2)", "r,r,r,~{xmm16},~{memory},~{flags}"(i64 %d, i32 %c, i64 %n)
  ret void
}

attributes #0 = { alwaysinline nounwind }
attributes #1 = { alwaysinline nounwind noreturn }
attributes #2 = { alwaysinline nounwind "target-features"="+avx,+avx2,+fma,+bmi,+bmi2,+lzcnt,+popcnt" }

; to a whole number by the rounding the program has set: Blood's conversion always cuts
declare i64 @llvm.x86.sse2.cvtsd2si64(<2 x double>)
define i64 @blp_toint(double %x) alwaysinline nounwind {
  %v = insertelement <2 x double> undef, double %x, i32 0
  %r = call i64 @llvm.x86.sse2.cvtsd2si64(<2 x double> %v)
  ret i64 %r
}

; the rights of this thread's 16 memory keys
define i32 @blp_pkru() alwaysinline nounwind {
  %r = call { i32, i32 } asm sideeffect ".byte 0x0f, 0x01, 0xee", "={eax},={edx},{ecx}"(i32 0)
  %v = extractvalue { i32, i32 } %r, 0
  ret i32 %v
}
define void @blp_set_pkru(i32 %v) alwaysinline nounwind {
  call void asm sideeffect ".byte 0x0f, 0x01, 0xef", "{eax},{ecx},{edx},~{memory}"(i32 %v, i32 0, i32 0)
  ret void
}

; round to a whole number as the program has set it, without the flag for inexact
declare double @llvm.nearbyint.f64(double)
define double @blp_nearby(double %x) alwaysinline nounwind {
  %r = call double @llvm.nearbyint.f64(double %x)
  ret double %r
}

; Conversions into a register that is cleared first. The plain instruction keeps the register's upper half, so it waits for whoever
; wrote that last: often the same function in the call before, and then no two calls overlap. LLVM breaks such a chain inside a
; function, but not where one begins.
define double @blp_from32(float %x) alwaysinline nounwind {
  %r = call double asm "xorps $0, $0\0A\09cvtss2sd $1, $0", "=&x,x"(float %x)
  ret double %r
}
define double @blp_fromint(i64 %n) alwaysinline nounwind {
  %r = call double asm "xorps $0, $0\0A\09cvtsi2sdq $1, $0", "=&x,r"(i64 %n)
  ret double %r
}
