; What Blood 0.0.19 has no words for, as functions that always inline: raw loads and stores,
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

attributes #0 = { alwaysinline nounwind }
attributes #1 = { alwaysinline nounwind noreturn }
attributes #2 = { alwaysinline nounwind "target-features"="+avx,+avx2,+fma,+bmi,+bmi2,+lzcnt,+popcnt" }
