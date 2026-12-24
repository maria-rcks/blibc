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
declare i32 @blc_vsscanf(i64, i64, i64)
declare i32 @blc___isoc23_vsscanf(i64, i64, i64)
define weak i32 @sscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vsscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc99_sscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vsscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc23_sscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___isoc23_vsscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc_vfscanf(i64, i64, i64)
declare i32 @blc___isoc23_vfscanf(i64, i64, i64)
define weak i32 @fscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vfscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc99_fscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vfscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc23_fscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___isoc23_vfscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc_vscanf(i64, i64)
declare i32 @blc___isoc23_vscanf(i64, i64)
define weak i32 @scanf(i64 %a0, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vscanf(i64 %a0, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc99_scanf(i64 %a0, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vscanf(i64 %a0, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc23_scanf(i64 %a0, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___isoc23_vscanf(i64 %a0, i64 %v)
  ret i32 %r
}
declare i32 @blc_execl_all(i32, i64, i64, i64)
declare void @blc_vsyslog(i32, i64, i64)
declare void @blc_verr_all(i32, i32, i32, i64, i64)
declare void @blc_verror_all(i32, i32, i64, i32, i64, i64)
declare i64 @blc___errno_location()
define weak i32 @execl(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_execl_all(i32 0, i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @execle(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_execl_all(i32 1, i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @execlp(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_execl_all(i32 2, i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak void @syslog(i32 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_vsyslog(i32 %a0, i64 %a1, i64 %v)
  ret void
}
define weak void @__syslog_chk(i32 %a0, i32 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_vsyslog(i32 %a0, i64 %a2, i64 %v)
  ret void
}
define internal i32 @blc_errno_now() nounwind {
  %a = call i64 @blc___errno_location()
  %p = inttoptr i64 %a to ptr
  %e = load i32, ptr %p, align 4
  ret i32 %e
}
define weak void @err(i32 %c, i64 %f, ...) nounwind {
  %e = call i32 @blc_errno_now()
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verr_all(i32 %c, i32 1, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @verr(i32 %c, i64 %f, i64 %v) nounwind {
  %e = call i32 @blc_errno_now()
  call void @blc_verr_all(i32 %c, i32 1, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @errx(i32 %c, i64 %f, ...) nounwind {
  %e = call i32 @blc_errno_now()
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verr_all(i32 %c, i32 0, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @verrx(i32 %c, i64 %f, i64 %v) nounwind {
  %e = call i32 @blc_errno_now()
  call void @blc_verr_all(i32 %c, i32 0, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @warn(i64 %f, ...) nounwind {
  %e = call i32 @blc_errno_now()
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verr_all(i32 -1, i32 1, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @vwarn(i64 %f, i64 %v) nounwind {
  %e = call i32 @blc_errno_now()
  call void @blc_verr_all(i32 -1, i32 1, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @warnx(i64 %f, ...) nounwind {
  %e = call i32 @blc_errno_now()
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verr_all(i32 -1, i32 0, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @vwarnx(i64 %f, i64 %v) nounwind {
  %e = call i32 @blc_errno_now()
  call void @blc_verr_all(i32 -1, i32 0, i32 %e, i64 %f, i64 %v)
  ret void
}
define weak void @errc(i32 %c, i32 %n, i64 %f, ...) nounwind {
  %e = call i32 @blc_errno_now()
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verr_all(i32 %c, i32 1, i32 %n, i64 %f, i64 %v)
  ret void
}
define weak void @verrc(i32 %c, i32 %n, i64 %f, i64 %v) nounwind {
  %e = call i32 @blc_errno_now()
  call void @blc_verr_all(i32 %c, i32 1, i32 %n, i64 %f, i64 %v)
  ret void
}
define weak void @warnc(i32 %n, i64 %f, ...) nounwind {
  %e = call i32 @blc_errno_now()
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verr_all(i32 -1, i32 1, i32 %n, i64 %f, i64 %v)
  ret void
}
define weak void @vwarnc(i32 %n, i64 %f, i64 %v) nounwind {
  %e = call i32 @blc_errno_now()
  call void @blc_verr_all(i32 -1, i32 1, i32 %n, i64 %f, i64 %v)
  ret void
}
define weak void @error(i32 %c, i32 %n, i64 %f, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verror_all(i32 %c, i32 %n, i64 0, i32 0, i64 %f, i64 %v)
  ret void
}
define weak void @error_at_line(i32 %c, i32 %n, i64 %file, i32 %line, i64 %f, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_verror_all(i32 %c, i32 %n, i64 %file, i32 %line, i64 %f, i64 %v)
  ret void
}
declare i32 @blc_obstack_vprintf(i64, i64, i64)
define weak i32 @obstack_printf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_obstack_vprintf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__obstack_printf_chk(i64 %a0, i32 %how, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_obstack_vprintf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
; the allocator keeps no such counts: mallinfo answers zeros, which is what it says for a heap nobody has used
define weak void @mallinfo2(ptr sret([10 x i64]) %o) nounwind {
  store [10 x i64] zeroinitializer, ptr %o, align 8
  ret void
}
define weak void @mallinfo(ptr sret([10 x i32]) %o) nounwind {
  store [10 x i32] zeroinitializer, ptr %o, align 4
  ret void
}
; _Float128 comes in one register of the vector unit
declare i32 @blc_strfrom128(i64, i64, i64, i64, i64)
define weak i32 @strfromf128(i64 %to, i64 %size, i64 %form, fp128 %x) nounwind {
  %b = bitcast fp128 %x to i128
  %lo = trunc i128 %b to i64
  %h = lshr i128 %b, 64
  %hi = trunc i128 %h to i64
  %r = call i32 @blc_strfrom128(i64 %to, i64 %size, i64 %form, i64 %lo, i64 %hi)
  ret i32 %r
}
declare i32 @blc_vfwprintf(i64, i64, i64)
define weak i32 @fwprintf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vfwprintf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc_vwprintf(i64, i64)
define weak i32 @wprintf(i64 %a0, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vwprintf(i64 %a0, i64 %v)
  ret i32 %r
}
declare i32 @blc_vswprintf(i64, i64, i64, i64)
define weak i32 @swprintf(i64 %a0, i64 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vswprintf(i64 %a0, i64 %a1, i64 %a2, i64 %v)
  ret i32 %r
}
declare i32 @blc___vfwprintf_chk(i64, i32, i64, i64)
define weak i32 @__fwprintf_chk(i64 %a0, i32 %a1, i64 %a2, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vfwprintf_chk(i64 %a0, i32 %a1, i64 %a2, i64 %v)
  ret i32 %r
}
declare i32 @blc___vwprintf_chk(i32, i64, i64)
define weak i32 @__wprintf_chk(i32 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vwprintf_chk(i32 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare i32 @blc___vswprintf_chk(i64, i64, i32, i64, i64, i64)
define weak i32 @__swprintf_chk(i64 %a0, i64 %a1, i32 %a2, i64 %a3, i64 %a4, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___vswprintf_chk(i64 %a0, i64 %a1, i32 %a2, i64 %a3, i64 %a4, i64 %v)
  ret i32 %r
}
declare void @blc_argp_verror(i64, i64, i64)
define weak void @argp_error(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_argp_verror(i64 %a0, i64 %a1, i64 %v)
  ret void
}
declare void @blc_argp_vfailure(i64, i32, i32, i64, i64)
define weak void @argp_failure(i64 %a0, i32 %a1, i32 %a2, i64 %a3, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  call void @blc_argp_vfailure(i64 %a0, i32 %a1, i32 %a2, i64 %a3, i64 %v)
  ret void
}
declare void @blc_strtof128_to(i64, i64, i64)
define weak fp128 @strtof128(i64 %s, i64 %e) nounwind {
  %p = alloca [2 x i64], align 16
  %v = ptrtoint ptr %p to i64
  call void @blc_strtof128_to(i64 %s, i64 %e, i64 %v)
  %r = load fp128, ptr %p, align 16
  ret fp128 %r
}
@strtof128_l = weak alias fp128 (i64, i64), ptr @strtof128
@__strtof128_internal = weak alias fp128 (i64, i64), ptr @strtof128
declare i32 @blc_vswscanf(i64, i64, i64)
declare i32 @blc___isoc23_vswscanf(i64, i64, i64)
define weak i32 @swscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vswscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc99_swscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc_vswscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
define weak i32 @__isoc23_swscanf(i64 %a0, i64 %a1, ...) nounwind {
  %l = alloca %va, align 8
  call void @llvm.va_start(ptr %l)
  %v = ptrtoint ptr %l to i64
  %r = call i32 @blc___isoc23_vswscanf(i64 %a0, i64 %a1, i64 %v)
  ret i32 %r
}
declare void @blc_wcstold_to(i64, i64, i64)
define weak x86_fp80 @wcstold(i64 %s, i64 %e) nounwind {
  %b = alloca x86_fp80, align 16
  %v = ptrtoint ptr %b to i64
  call void @blc_wcstold_to(i64 %s, i64 %e, i64 %v)
  %r = load x86_fp80, ptr %b, align 16
  ret x86_fp80 %r
}
