; _Float128 between C, which passes it in a vector register, and Blood, which has two words. Complex ones are passed in memory.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
define { i64, i64 } @blp_quad_from_c(fp128 %x) alwaysinline nounwind {
  %b = bitcast fp128 %x to i128
  %lo = trunc i128 %b to i64
  %s = lshr i128 %b, 64
  %hi = trunc i128 %s to i64
  %a = insertvalue { i64, i64 } undef, i64 %lo, 0
  %r = insertvalue { i64, i64 } %a, i64 %hi, 1
  ret { i64, i64 } %r
}
define fp128 @blp_quad_to_c({ i64, i64 } %a) alwaysinline nounwind {
  %lo = extractvalue { i64, i64 } %a, 0
  %hi = extractvalue { i64, i64 } %a, 1
  %l = zext i64 %lo to i128
  %h = zext i64 %hi to i128
  %s = shl i128 %h, 64
  %b = or i128 %s, %l
  %r = bitcast i128 %b to fp128
  ret fp128 %r
}
declare void @blc_quad_abs_to(i64, i64)
define weak fp128 @cabsf128(ptr byval({ fp128, fp128 }) align 16 %z) nounwind {
  %v = alloca fp128, align 16
  %p = ptrtoint ptr %z to i64
  %q = ptrtoint ptr %v to i64
  call void @blc_quad_abs_to(i64 %p, i64 %q)
  %r = load fp128, ptr %v, align 16
  ret fp128 %r
}
declare void @blc_quad_exp_to(i64, i64)
define weak void @cexpf128(ptr sret({ fp128, fp128 }) align 16 %r, ptr byval({ fp128, fp128 }) align 16 %z) nounwind {
  %p = ptrtoint ptr %z to i64
  %q = ptrtoint ptr %r to i64
  call void @blc_quad_exp_to(i64 %p, i64 %q)
  ret void
}
declare void @blc_quad_csin_to(i64, i64)
define weak void @csinf128(ptr sret({ fp128, fp128 }) align 16 %r, ptr byval({ fp128, fp128 }) align 16 %z) nounwind {
  %p = ptrtoint ptr %z to i64
  %q = ptrtoint ptr %r to i64
  call void @blc_quad_csin_to(i64 %p, i64 %q)
  ret void
}
declare void @blc_quad_ccos_to(i64, i64)
define weak void @ccosf128(ptr sret({ fp128, fp128 }) align 16 %r, ptr byval({ fp128, fp128 }) align 16 %z) nounwind {
  %p = ptrtoint ptr %z to i64
  %q = ptrtoint ptr %r to i64
  call void @blc_quad_ccos_to(i64 %p, i64 %q)
  ret void
}
declare void @blc_quad_clog_to(i64, i64)
define weak void @clogf128(ptr sret({ fp128, fp128 }) align 16 %r, ptr byval({ fp128, fp128 }) align 16 %z) nounwind {
  %p = ptrtoint ptr %z to i64
  %q = ptrtoint ptr %r to i64
  call void @blc_quad_clog_to(i64 %p, i64 %q)
  ret void
}
declare void @blc_quad_csqrt_to(i64, i64)
define weak void @csqrtf128(ptr sret({ fp128, fp128 }) align 16 %r, ptr byval({ fp128, fp128 }) align 16 %z) nounwind {
  %p = ptrtoint ptr %z to i64
  %q = ptrtoint ptr %r to i64
  call void @blc_quad_csqrt_to(i64 %p, i64 %q)
  ret void
}
