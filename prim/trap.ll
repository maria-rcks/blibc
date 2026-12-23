; What Blood calls when a check fails. The library stops the program: its state can't be trusted.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
@m = private constant [28 x i8] c"blibc: internal check failed"
@nl = private constant [1 x i8] c"\0A"
define internal void @stop(ptr %site) cold noreturn noinline nounwind {
  %1 = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},~{rcx},~{r11},~{memory}"(i64 1, i64 2, ptr @m, i64 28)
  %2 = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},~{rcx},~{r11},~{memory}"(i64 1, i64 2, ptr @nl, i64 1)
  call void @abort()
  unreachable
}
declare void @abort()
define hidden void @__blood_blame(ptr %party, ptr %fn, i32 %e) cold nounwind { ret void }
define hidden void @__blood_trap_integer_overflow(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_division_by_zero(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_shift_out_of_bounds(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_bounds_check(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_requires_violation(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_ensures_violation(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_assertion_failed(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_utf8_boundary(ptr %s) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_bounds(ptr %s, i64 %i, i64 %n) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
define hidden void @__blood_trap_overflow_among(ptr %s, i32 %n) cold noreturn noinline nounwind {
  call void @stop(ptr %s)
  unreachable
}
