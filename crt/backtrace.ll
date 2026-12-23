; backtrace(list, size): the compiler's unwinder (libgcc_eh or libunwind) walks the stack. A member of
; libc.a of its own, because only programs that call it need the unwinder: blibc links without one.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
declare i32 @_Unwind_Backtrace(ptr, ptr)
declare i64 @_Unwind_GetIP(ptr)
%walk = type { ptr, i32, i32 }
define internal i32 @step(ptr %frame, ptr %w) nounwind {
  %np = getelementptr %walk, ptr %w, i32 0, i32 1
  %mp = getelementptr %walk, ptr %w, i32 0, i32 2
  %n = load i32, ptr %np
  %most = load i32, ptr %mp
  ; the first frame is backtrace itself
  %ours = icmp slt i32 %n, 0
  br i1 %ours, label %next, label %look
look:
  %full = icmp sge i32 %n, %most
  br i1 %full, label %stop, label %keep
keep:
  %list = load ptr, ptr %w
  %ip = call i64 @_Unwind_GetIP(ptr %frame)
  %at = getelementptr i64, ptr %list, i32 %n
  store i64 %ip, ptr %at
  br label %next
next:
  %n1 = add i32 %n, 1
  store i32 %n1, ptr %np
  ret i32 0
stop:
  ret i32 5
}
define weak i32 @backtrace(ptr %list, i32 %most) nounwind uwtable {
  %w = alloca %walk
  store ptr %list, ptr %w
  %np = getelementptr %walk, ptr %w, i32 0, i32 1
  store i32 -1, ptr %np
  %mp = getelementptr %walk, ptr %w, i32 0, i32 2
  store i32 %most, ptr %mp
  %r = call i32 @_Unwind_Backtrace(ptr @step, ptr %w)
  %n = load i32, ptr %np
  %none = icmp slt i32 %n, 0
  %k = select i1 %none, i32 0, i32 %n
  ret i32 %k
}
