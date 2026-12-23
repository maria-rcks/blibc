; Blood can't declare a function with `...`. These take the arguments and hand over a va_list; and
; `long double` results, which it has no type for, are loaded here.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
%va = type { i32, i32, ptr, ptr }
declare void @llvm.va_start(ptr)
declare i32 @blc_vprintf(i64, i64)
define weak i32 @printf(i64 %a0, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vprintf(i64 %a0, i64 %v)
  ret i32 %r
}
declare i32 @blc_vfprintf(i64, i64, i64)
define weak i32 @fprintf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vfprintf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc_vdprintf(i32, i64, i64)
define weak i32 @dprintf(i32 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vdprintf(i32 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc_vsprintf(i64, i64, i64)
define weak i32 @sprintf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vsprintf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc_vsnprintf(i64, i64, i64, i64)
define weak i32 @snprintf(i64 %a0, i64 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vsnprintf(i64 %a0, i64 %a1, i64 %a2, i64 %v)
  ret i32 %r
}
declare i32 @blc_vasprintf(i64, i64, i64)
define weak i32 @asprintf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vasprintf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc___vprintf_chk(i32, i64, i64)
define weak i32 @__printf_chk(i32 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vprintf_chk(i32 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc___vfprintf_chk(i64, i32, i64, i64)
define weak i32 @__fprintf_chk(i64 %a0, i32 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vfprintf_chk(i64 %a0, i32 %a1, i64 %a2, i64 %v)
  ret i32 %r
}
declare i32 @blc___vdprintf_chk(i32, i32, i64, i64)
define weak i32 @__dprintf_chk(i32 %a0, i32 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vdprintf_chk(i32 %a0, i32 %a1, i64 %a2, i64 %v)
  ret i32 %r
}
declare i32 @blc___vsprintf_chk(i64, i32, i64, i64, i64)
define weak i32 @__sprintf_chk(i64 %a0, i32 %a1, i64 %a2, i64 %a3, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vsprintf_chk(i64 %a0, i32 %a1, i64 %a2, i64 %a3, i64 %v)
  ret i32 %r
}
declare i32 @blc___vsnprintf_chk(i64, i64, i32, i64, i64, i64)
define weak i32 @__snprintf_chk(i64 %a0, i64 %a1, i32 %a2, i64 %a3, i64 %a4, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vsnprintf_chk(i64 %a0, i64 %a1, i32 %a2, i64 %a3, i64 %a4, i64 %v)
  ret i32 %r
}
declare i32 @blc___vasprintf_chk(i64, i32, i64, i64)
define weak i32 @__asprintf_chk(i64 %a0, i32 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vasprintf_chk(i64 %a0, i32 %a1, i64 %a2, i64 %v)
  ret i32 %r
}
declare void @blc_strtold_to(i64, i64, i64)
define weak x86_fp80 @strtold(i64 %s, i64 %e) nounwind {
  %b = alloca x86_fp80, align 16
  %v = ptrtoint ptr %b to i64
  call void @blc_strtold_to(i64 %s, i64 %e, i64 %v)
  %r = load x86_fp80, ptr %b, align 16
  ret x86_fp80 %r
}
