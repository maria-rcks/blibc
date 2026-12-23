; What the loader has no words for in Blood: its own room, and the variables debuggers read.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
; the first thread's block at the top, and the libraries' thread-local variables growing down from it. It takes no
; memory until it is touched
@blc_tls_reserve = internal global [1081344 x i8] zeroinitializer, align 4096
define i64 @blp_tls_reserve() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_tls_reserve to i64) }
; two pages for paths and headers, for whoever holds the loader, and a row of memory for what stays
@blc_loader_pages = internal global [8192 x i8] zeroinitializer, align 4096
define i64 @blp_loader_pages() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_loader_pages to i64) }
@blc_loader_row = internal global [131072 x i8] zeroinitializer, align 64
define i64 @blp_loader_row() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_loader_row to i64) }
@_r_debug = weak global [5 x i64] zeroinitializer, align 8
define i64 @blp_r_debug() alwaysinline nounwind { ret i64 ptrtoint (ptr @_r_debug to i64) }
@__libc_stack_end = weak global i64 0, align 8
define i64 @blp_stack_end() alwaysinline nounwind { ret i64 ptrtoint (ptr @__libc_stack_end to i64) }
@__libc_single_threaded = weak global i8 1, align 1
define i64 @blp_single_threaded() alwaysinline nounwind { ret i64 ptrtoint (ptr @__libc_single_threaded to i64) }
@__libc_enable_secure = weak global i32 0, align 4
declare extern_weak hidden void @__blibc_tls_fixed()
define i64 @blp_tls_fixed() alwaysinline nounwind { ret i64 ptrtoint (ptr @__blibc_tls_fixed to i64) }
declare extern_weak hidden void @__blibc_late()
define i64 @blp_late() alwaysinline nounwind { ret i64 ptrtoint (ptr @__blibc_late to i64) }
@obstack_alloc_failed_handler = weak global i64 0, align 8
@obstack_exit_failure = weak global i32 1, align 4
define i64 @blp_obstack_failed() alwaysinline nounwind { ret i64 ptrtoint (ptr @obstack_alloc_failed_handler to i64) }
; for src/start.blood, which must not name them
declare void @blc_start_loaded(i64, i64, i64, i64)
define i64 @blp_start_loaded_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_start_loaded to i64) }
declare void @blc_place_images(i64)
define i64 @blp_place_images_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_place_images to i64) }
; src/lists.blood: an open file and the last answer for each of four lists, and for a password
@blc_lists = internal global [10240 x i8] zeroinitializer, align 64
define i64 @blp_lists() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_lists to i64) }
declare void @blc_open_job(i64)
define i64 @blp_open_job_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_open_job to i64) }
declare void @blc_thread_leaves(i64)
define i64 @blp_thread_leaves_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_thread_leaves to i64) }
declare i32 @blc_backtrace_step(i64, i64)
define i64 @blp_backtrace_step_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_backtrace_step to i64) }
@re_syntax_options = weak global i64 0, align 8
define i64 @blp_re_syntax() alwaysinline nounwind { ret i64 ptrtoint (ptr @re_syntax_options to i64) }
