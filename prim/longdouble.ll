; long double. Blood has no type for it, so it travels as two integers: the 64 bits of its fraction, and
; its sign and exponent. The optimizer sees through the pair, and what remains is the x87 instruction.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
define internal x86_fp80 @wide_in({ i64, i64 } %a) alwaysinline nounwind {
  %m = extractvalue { i64, i64 } %a, 0
  %e = extractvalue { i64, i64 } %a, 1
  %m8 = zext i64 %m to i80
  %e6 = trunc i64 %e to i16
  %e8 = zext i16 %e6 to i80
  %u = shl i80 %e8, 64
  %b = or i80 %u, %m8
  %r = bitcast i80 %b to x86_fp80
  ret x86_fp80 %r
}
define internal { i64, i64 } @wide_out(x86_fp80 %x) alwaysinline nounwind {
  %b = bitcast x86_fp80 %x to i80
  %m = trunc i80 %b to i64
  %h = lshr i80 %b, 64
  %e = trunc i80 %h to i64
  %r0 = insertvalue { i64, i64 } undef, i64 %m, 0
  %r1 = insertvalue { i64, i64 } %r0, i64 %e, 1
  ret { i64, i64 } %r1
}
; the same two for bare.py, which writes the C side of each function
define { i64, i64 } @blp_wide_from_c(x86_fp80 %x) alwaysinline nounwind {
  %r = call { i64, i64 } @wide_out(x86_fp80 %x)
  ret { i64, i64 } %r
}
define x86_fp80 @blp_wide_to_c({ i64, i64 } %a) alwaysinline nounwind {
  %r = call x86_fp80 @wide_in({ i64, i64 } %a)
  ret x86_fp80 %r
}

define { i64, i64 } @blp_w_add({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = fadd x86_fp80 %x0, %x1
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_sub({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = fsub x86_fp80 %x0, %x1
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_mul({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = fmul x86_fp80 %x0, %x1
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_div({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = fdiv x86_fp80 %x0, %x1
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_sqrt({ i64, i64 } %a0) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %r = call x86_fp80 asm "fsqrt", "={st},0,~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define i32 @blp_w_lt({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %c = fcmp olt x86_fp80 %x0, %x1
  %r = zext i1 %c to i32
  ret i32 %r
}
define i32 @blp_w_le({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %c = fcmp ole x86_fp80 %x0, %x1
  %r = zext i1 %c to i32
  ret i32 %r
}
define i32 @blp_w_eq({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %c = fcmp oeq x86_fp80 %x0, %x1
  %r = zext i1 %c to i32
  ret i32 %r
}
define { i64, i64 } @blp_w_of(double %a0) alwaysinline nounwind {
  %r = fpext double %a0 to x86_fp80
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_off(float %a0) alwaysinline nounwind {
  %r = fpext float %a0 to x86_fp80
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define double @blp_w_to({ i64, i64 } %a0) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %r = fptrunc x86_fp80 %x0 to double
  ret double %r
}
define float @blp_w_tof({ i64, i64 } %a0) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %r = fptrunc x86_fp80 %x0 to float
  ret float %r
}
define { i64, i64 } @blp_w_ofint(i64 %a0) alwaysinline nounwind {
  %r = sitofp i64 %a0 to x86_fp80
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define i64 @blp_w_toint({ i64, i64 } %a0) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %p = alloca i64, align 8
  call void asm sideeffect "fistpll $0", "=*m,{st},~{st},~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i64) %p, x86_fp80 %x0)
  %r = load i64, ptr %p, align 8
  ret i64 %r
}
define { i64, i64 } @blp_w_rint({ i64, i64 } %a0) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %r = call x86_fp80 asm sideeffect "frndint", "={st},0,~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_f2xm1({ i64, i64 } %a0) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %r = call x86_fp80 asm sideeffect "f2xm1", "={st},0,~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_yl2x({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = call x86_fp80 asm sideeffect "fyl2x", "={st},0,{st(1)},~{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0, x86_fp80 %x1)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_yl2xp1({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = call x86_fp80 asm sideeffect "fyl2xp1", "={st},0,{st(1)},~{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0, x86_fp80 %x1)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_patan({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = call x86_fp80 asm sideeffect "fpatan", "={st},0,{st(1)},~{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0, x86_fp80 %x1)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
define { i64, i64 } @blp_w_scale({ i64, i64 } %a0, { i64, i64 } %a1) alwaysinline nounwind {
  %x0 = call x86_fp80 @wide_in({ i64, i64 } %a0)
  %x1 = call x86_fp80 @wide_in({ i64, i64 } %a1)
  %r = call x86_fp80 asm sideeffect "fscale", "={st},0,{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x0, x86_fp80 %x1)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
; whether this is the form of a function for processors with fused multiply-add: build/twice.py answers it
declare i32 @blp_fused()
; hides a value from the optimizer, so that arithmetic with it happens when the program runs: it rounds as the
; program has set, and leaves the marks that fetestexcept reads
define double @blp_hide(double %x) alwaysinline nounwind {
  %r = call double asm sideeffect "", "=x,0,~{dirflag},~{fpsr},~{flags}"(double %x)
  ret double %r
}
define { i64, i64 } @blp_w_hide({ i64, i64 } %a) alwaysinline nounwind {
  %m = extractvalue { i64, i64 } %a, 0
  %r = call i64 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i64 %m)
  %s = insertvalue { i64, i64 } %a, i64 %r, 0
  ret { i64, i64 } %s
}
define void @blp_use(double %x) alwaysinline nounwind {
  call void asm sideeffect "", "x,~{dirflag},~{fpsr},~{flags}"(double %x)
  ret void
}
define void @blp_usef(float %x) alwaysinline nounwind {
  call void asm sideeffect "", "x,~{dirflag},~{fpsr},~{flags}"(float %x)
  ret void
}
define void @blp_w_use({ i64, i64 } %a) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  call void asm sideeffect "fstp %st(0)", "{st},~{st},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x)
  ret void
}
; the two control words of floating point: SSE's and the x87's
define i32 @blp_mxcsr() alwaysinline nounwind {
  %p = alloca i32, align 8
  call void asm sideeffect "stmxcsr $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %p)
  %r = load i32, ptr %p, align 8
  ret i32 %r
}
define void @blp_set_mxcsr(i32 %v) alwaysinline nounwind {
  %p = alloca i32, align 8
  store i32 %v, ptr %p, align 8
  call void asm sideeffect "ldmxcsr $0", "*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %p)
  ret void
}
define i16 @blp_x87cw() alwaysinline nounwind {
  %p = alloca i16, align 8
  call void asm sideeffect "fnstcw $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %p)
  %r = load i16, ptr %p, align 8
  ret i16 %r
}
define void @blp_set_x87cw(i16 %v) alwaysinline nounwind {
  %p = alloca i16, align 8
  store i16 %v, ptr %p, align 8
  call void asm sideeffect "fldcw $0", "*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %p)
  ret void
}
define i16 @blp_x87sw() alwaysinline nounwind {
  %p = alloca i16, align 8
  call void asm sideeffect "fnstsw $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %p)
  %r = load i16, ptr %p, align 8
  ret i16 %r
}
define void @blp_x87clear() alwaysinline nounwind {
  call void asm sideeffect "fnclex", "~{dirflag},~{fpsr},~{flags}"()
  ret void
}
define void @blp_x87env(i64 %a) alwaysinline nounwind {
  %p = inttoptr i64 %a to ptr
  call void asm sideeffect "fnstenv ($0)", "r,~{memory},~{dirflag},~{fpsr},~{flags}"(ptr %p)
  ret void
}
define void @blp_set_x87env(i64 %a) alwaysinline nounwind {
  %p = inttoptr i64 %a to ptr
  call void asm sideeffect "fldenv ($0)", "r,~{memory},~{dirflag},~{fpsr},~{flags}"(ptr %p)
  ret void
}
define void @blp_x87wait() alwaysinline nounwind {
  call void asm sideeffect "fwait", "~{dirflag},~{fpsr},~{flags}"()
  ret void
}
; remainders: the x87 takes up to 63 bits of the quotient off at a time, and says when it is done
define { i64, i64 } @blp_w_rest({ i64, i64 } %a, { i64, i64 } %b) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  %y = call x86_fp80 @wide_in({ i64, i64 } %b)
  %r = call x86_fp80 asm sideeffect "1: fprem; fnstsw %ax; testb $$4, %ah; jnz 1b", "={st},0,{st(1)},~{ax},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x, x86_fp80 %y)
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
; the same to the nearest quotient, whose last three bits go to an i32
define { i64, i64 } @blp_w_nearest_rest({ i64, i64 } %a, { i64, i64 } %b, i64 %q) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  %y = call x86_fp80 @wide_in({ i64, i64 } %b)
  %p = call { x86_fp80, i32 } asm sideeffect "1: fprem1; fnstsw %ax; testb $$4, %ah; jnz 1b", "={st},={ax},0,{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x, x86_fp80 %y)
  %r = extractvalue { x86_fp80, i32 } %p, 0
  %w = extractvalue { x86_fp80, i32 } %p, 1
  ; C0, C3 and C1 are the quotient's bits 2, 1 and 0
  %b2 = lshr i32 %w, 6
  %b2m = and i32 %b2, 4
  %b1 = lshr i32 %w, 13
  %b1m = and i32 %b1, 2
  %b0 = lshr i32 %w, 9
  %b0m = and i32 %b0, 1
  %o1 = or i32 %b2m, %b1m
  %o2 = or i32 %o1, %b0m
  %t = inttoptr i64 %q to ptr
  store i32 %o2, ptr %t, align 4
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  ret { i64, i64 } %s
}
; the sign lgamma found
@blc_signgam = internal global i32 0, align 4
@signgam = weak alias i32, ptr @blc_signgam
@__signgam = weak alias i32, ptr @blc_signgam
define i64 @blp_signgam() alwaysinline nounwind { ret i64 ptrtoint (ptr @signgam to i64) }
; one operation rounded to odd: toward zero, and the last bit set if anything was cut off. Rounding that once
; more, to a smaller type, gives what a single rounding would have. The flags so far move to the caller's word
define { i64, i64 } @blp_w_odd_add({ i64, i64 } %a, { i64, i64 } %b, i64 %flags) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  %y = call x86_fp80 @wide_in({ i64, i64 } %b)
  %old = alloca i16, align 8
  %cut = alloca i16, align 8
  call void asm sideeffect "fnstcw $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %old)
  %o = load i16, ptr %old, align 8
  %c = or i16 %o, 3135
  store i16 %c, ptr %cut, align 8
  %p = call { x86_fp80, i32, i32 } asm sideeffect "fnstsw %ax; movzwl %ax, %ecx; fnclex; fldcw $5; faddp %st, %st(1); fnstsw %ax; fldcw $6; fnclex", "={st},={ax},={cx},0,{st(1)},*m,*m,~{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x, x86_fp80 %y, ptr elementtype(i16) %cut, ptr elementtype(i16) %old)
  %r = extractvalue { x86_fp80, i32, i32 } %p, 0
  %w = extractvalue { x86_fp80, i32, i32 } %p, 1
  %before = extractvalue { x86_fp80, i32, i32 } %p, 2
  %t = inttoptr i64 %flags to ptr
  %now = and i32 %w, 5
  %all = or i32 %before, %now
  store i32 %all, ptr %t, align 4
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  %m = extractvalue { i64, i64 } %s, 0
  %lost = lshr i32 %w, 5
  %lost1 = and i32 %lost, 1
  %lost8 = zext i32 %lost1 to i64
  %m1 = or i64 %m, %lost8
  %z = insertvalue { i64, i64 } %s, i64 %m1, 0
  ret { i64, i64 } %z
}
define { i64, i64 } @blp_w_odd_mul({ i64, i64 } %a, { i64, i64 } %b, i64 %flags) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  %y = call x86_fp80 @wide_in({ i64, i64 } %b)
  %old = alloca i16, align 8
  %cut = alloca i16, align 8
  call void asm sideeffect "fnstcw $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %old)
  %o = load i16, ptr %old, align 8
  %c = or i16 %o, 3135
  store i16 %c, ptr %cut, align 8
  %p = call { x86_fp80, i32, i32 } asm sideeffect "fnstsw %ax; movzwl %ax, %ecx; fnclex; fldcw $5; fmulp %st, %st(1); fnstsw %ax; fldcw $6; fnclex", "={st},={ax},={cx},0,{st(1)},*m,*m,~{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x, x86_fp80 %y, ptr elementtype(i16) %cut, ptr elementtype(i16) %old)
  %r = extractvalue { x86_fp80, i32, i32 } %p, 0
  %w = extractvalue { x86_fp80, i32, i32 } %p, 1
  %before = extractvalue { x86_fp80, i32, i32 } %p, 2
  %t = inttoptr i64 %flags to ptr
  %now = and i32 %w, 5
  %all = or i32 %before, %now
  store i32 %all, ptr %t, align 4
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  %m = extractvalue { i64, i64 } %s, 0
  %lost = lshr i32 %w, 5
  %lost1 = and i32 %lost, 1
  %lost8 = zext i32 %lost1 to i64
  %m1 = or i64 %m, %lost8
  %z = insertvalue { i64, i64 } %s, i64 %m1, 0
  ret { i64, i64 } %z
}
define { i64, i64 } @blp_w_odd_div({ i64, i64 } %a, { i64, i64 } %b, i64 %flags) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  %y = call x86_fp80 @wide_in({ i64, i64 } %b)
  %old = alloca i16, align 8
  %cut = alloca i16, align 8
  call void asm sideeffect "fnstcw $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %old)
  %o = load i16, ptr %old, align 8
  %c = or i16 %o, 3135
  store i16 %c, ptr %cut, align 8
  %p = call { x86_fp80, i32, i32 } asm sideeffect "fnstsw %ax; movzwl %ax, %ecx; fnclex; fldcw $5; fdivp %st, %st(1); fnstsw %ax; fldcw $6; fnclex", "={st},={ax},={cx},0,{st(1)},*m,*m,~{st(1)},~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x, x86_fp80 %y, ptr elementtype(i16) %cut, ptr elementtype(i16) %old)
  %r = extractvalue { x86_fp80, i32, i32 } %p, 0
  %w = extractvalue { x86_fp80, i32, i32 } %p, 1
  %before = extractvalue { x86_fp80, i32, i32 } %p, 2
  %t = inttoptr i64 %flags to ptr
  %now = and i32 %w, 5
  %all = or i32 %before, %now
  store i32 %all, ptr %t, align 4
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  %m = extractvalue { i64, i64 } %s, 0
  %lost = lshr i32 %w, 5
  %lost1 = and i32 %lost, 1
  %lost8 = zext i32 %lost1 to i64
  %m1 = or i64 %m, %lost8
  %z = insertvalue { i64, i64 } %s, i64 %m1, 0
  ret { i64, i64 } %z
}
define { i64, i64 } @blp_w_odd_sqrt({ i64, i64 } %a, i64 %flags) alwaysinline nounwind {
  %x = call x86_fp80 @wide_in({ i64, i64 } %a)
  %old = alloca i16, align 8
  %cut = alloca i16, align 8
  call void asm sideeffect "fnstcw $0", "=*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i16) %old)
  %o = load i16, ptr %old, align 8
  %c = or i16 %o, 3135
  store i16 %c, ptr %cut, align 8
  %p = call { x86_fp80, i32, i32 } asm sideeffect "fnstsw %ax; movzwl %ax, %ecx; fnclex; fldcw $4; fsqrt; fnstsw %ax; fldcw $5; fnclex", "={st},={ax},={cx},0,*m,*m,~{dirflag},~{fpsr},~{flags}"(x86_fp80 %x, ptr elementtype(i16) %cut, ptr elementtype(i16) %old)
  %r = extractvalue { x86_fp80, i32, i32 } %p, 0
  %w = extractvalue { x86_fp80, i32, i32 } %p, 1
  %before = extractvalue { x86_fp80, i32, i32 } %p, 2
  %t = inttoptr i64 %flags to ptr
  %now = and i32 %w, 5
  %all = or i32 %before, %now
  store i32 %all, ptr %t, align 4
  %s = call { i64, i64 } @wide_out(x86_fp80 %r)
  %m = extractvalue { i64, i64 } %s, 0
  %lost = lshr i32 %w, 5
  %lost1 = and i32 %lost, 1
  %lost8 = zext i32 %lost1 to i64
  %m1 = or i64 %m, %lost8
  %z = insertvalue { i64, i64 } %s, i64 %m1, 0
  ret { i64, i64 } %z
}
