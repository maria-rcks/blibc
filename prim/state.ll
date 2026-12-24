; Blood has no variables that outlive a call. These are the library's: one zeroed block that
; src/state.blood lays out, and the variables C programs name themselves.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; In this order, what the smallest program touches lies on two pages: these variables and the first half of
; the block on one, and the first thread's block on the other. Each page costs a fault when a program starts.
@blc_environ = internal global ptr null, align 4096
@blc_progname = internal global ptr null, align 8
@blc_progfull = internal global ptr null, align 8
@blc_stdin = internal global [256 x i8] zeroinitializer, align 16
@blc_stdout = internal global [256 x i8] zeroinitializer, align 16
@blc_stderr = internal global [256 x i8] zeroinitializer, align 16
@blc_g = internal global [8192 x i8] zeroinitializer, align 1024
; the first thread's block, when the program's thread-local variables are few
@blc_first = internal global [16576 x i8] zeroinitializer, align 4096
define i64 @blp_g() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_g to i64) }

define i64 @blp_first_block() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_first to i64) }

@environ = weak alias ptr, ptr @blc_environ
@__environ = weak alias ptr, ptr @blc_environ
@_environ = weak alias ptr, ptr @blc_environ
define i64 @blp_environ() alwaysinline nounwind { ret i64 ptrtoint (ptr @environ to i64) }

@blc_empty = internal constant [1 x i8] zeroinitializer
@__progname = weak alias ptr, ptr @blc_progname
@program_invocation_short_name = weak alias ptr, ptr @blc_progname
@__progname_full = weak alias ptr, ptr @blc_progfull
@program_invocation_name = weak alias ptr, ptr @blc_progfull
define i64 @blp_progname() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_progname to i64) }
define i64 @blp_progfull() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_progfull to i64) }

; struct _IO_FILE is 216 bytes, and programs may name the three objects as well as the pointers.
; 256 bytes each: the last 40 are ours.
@_IO_2_1_stdin_ = weak alias [256 x i8], ptr @blc_stdin
@_IO_2_1_stdout_ = weak alias [256 x i8], ptr @blc_stdout
@_IO_2_1_stderr_ = weak alias [256 x i8], ptr @blc_stderr
@stdin = weak global ptr @blc_stdin, align 8
@stdout = weak global ptr @blc_stdout, align 8
@stderr = weak global ptr @blc_stderr, align 8
define i64 @blp_stdin() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_stdin to i64) }
define i64 @blp_stdout() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_stdout to i64) }
define i64 @blp_stderr() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_stderr to i64) }
define i64 @blp_vstdin() alwaysinline nounwind { ret i64 ptrtoint (ptr @stdin to i64) }
define i64 @blp_vstdout() alwaysinline nounwind { ret i64 ptrtoint (ptr @stdout to i64) }
define i64 @blp_vstderr() alwaysinline nounwind { ret i64 ptrtoint (ptr @stderr to i64) }
@blc_stdbuf = internal global [2 x [16384 x i8]] zeroinitializer, align 4096
define i64 @blp_std_buf(i32 %i) alwaysinline nounwind {
  %p = getelementptr [16384 x i8], ptr @blc_stdbuf, i32 %i
  %r = ptrtoint ptr %p to i64
  ret i64 %r
}

declare i32 @blc_form_loop(i64, i64, i64)
define i64 @blp_form_loop() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_form_loop to i64) }
declare void @blc_spawn_child(i64)
define i64 @blp_spawn_child() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_spawn_child to i64) }

declare void @blc_thread_entry(i64)
declare void @blc_on_cancel(i32, i64, i64)
declare void @blc_heap_rest(i64)
declare void @blc_heap_end()
declare void @blc_run_dtors()
define i64 @blp_run_dtors_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_run_dtors to i64) }
declare void @blc_cancel_now()
define i64 @blp_cancel_now_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_cancel_now to i64) }
declare i64 @blc_call_quietly(i64)
define i64 @blp_call_quietly_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_call_quietly to i64) }
define i64 @blp_heap_rest_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_heap_rest to i64) }
define i64 @blp_heap_end_at() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_heap_end to i64) }
declare void @blc_on_ids(i32)
define i64 @blp_thread_entry() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_thread_entry to i64) }
define i64 @blp_on_cancel() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_on_cancel to i64) }
; setlocale's answer for mixed locales, short day and month names, struct lconv
@blc_locale_text = internal global [1024 x i8] zeroinitializer, align 8
define i64 @blp_locale_text() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_locale_text to i64) }
declare i32 @blc_glob_order(i64, i64)
define i64 @blp_glob_order() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_glob_order to i64) }
; answers that functions like getpwnam and getmntent own, and where the system log is
; its parts are listed in check/block.py
@blc_records = internal global [10432 x i8] zeroinitializer, align 64
define i64 @blp_records() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_records to i64) }
@error_message_count = weak global i32 0, align 4
; programs that change the language of their messages count it up, for the catalogs to be looked at anew
@_nl_msg_cat_cntr = weak global i32 0, align 4
; glibc's own tools name the domain of their messages by this text
@_libc_intl_domainname = weak constant [5 x i8] c"libc\00", align 1
@error_print_progname = weak global ptr null, align 8
@error_one_per_line = weak global i32 0, align 4
define i64 @blp_error_count() alwaysinline nounwind { ret i64 ptrtoint (ptr @error_message_count to i64) }
; answers that getservbyname and gethostbyname own
@blc_net_room = internal global [4096 x i8] zeroinitializer, align 64
define i64 @blp_net_room() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_net_room to i64) }
@in6addr_any = weak constant [16 x i8] zeroinitializer, align 4
@in6addr_loopback = weak constant [16 x i8] c"\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\01", align 4
declare i64 @blc_notice_thread(i64)
define i64 @blp_notice_thread() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_notice_thread to i64) }
declare i64 @blc_queue_thread(i64)
define i64 @blp_queue_thread() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_queue_thread to i64) }
declare i64 @blc_timer_thread(i64)
define i64 @blp_timer_thread() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_timer_thread to i64) }
declare i64 @blc_aio_thread(i64)
define i64 @blp_aio_thread() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_aio_thread to i64) }
declare i64 @blc_mem_read(i64, i64, i64)
define i64 @blp_mem_read() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_mem_read to i64) }
declare i64 @blc_mem_write(i64, i64, i64)
define i64 @blp_mem_write() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_mem_write to i64) }
declare i32 @blc_mem_seek(i64, i64, i32)
define i64 @blp_mem_seek() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_mem_seek to i64) }
declare i32 @blc_mem_close(i64)
define i64 @blp_mem_close() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_mem_close to i64) }
declare void @blc_once_undo(i64)
define i64 @blp_once_undo() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_once_undo to i64) }
define i64 @blp_on_ids() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_on_ids to i64) }

; 1024 thread keys: how often each was made (odd while in use) and its destructor
@blc_keys = internal global [1024 x [2 x i64]] zeroinitializer, align 64
define i64 @blp_keys() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_keys to i64) }

; tzname, timezone, daylight, in one piece
@blc_zone = internal global { ptr, ptr, i64, i32 } { ptr @blc_utc, ptr @blc_utc, i64 0, i32 0 }, align 8
@blc_utc = internal constant [4 x i8] c"UTC\00"
@tzname = weak alias ptr, ptr @blc_zone
@__tzname = weak alias ptr, ptr @blc_zone
@timezone = weak alias i64, getelementptr ({ ptr, ptr, i64, i32 }, ptr @blc_zone, i32 0, i32 2)
@__timezone = weak alias i64, getelementptr ({ ptr, ptr, i64, i32 }, ptr @blc_zone, i32 0, i32 2)
@daylight = weak alias i32, getelementptr ({ ptr, ptr, i64, i32 }, ptr @blc_zone, i32 0, i32 3)
@__daylight = weak alias i32, getelementptr ({ ptr, ptr, i64, i32 }, ptr @blc_zone, i32 0, i32 3)
define i64 @blp_zone_vars() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_zone to i64) }

@optarg = weak global ptr null, align 8
@optind = weak global i32 1, align 4
@opterr = weak global i32 1, align 4
@optopt = weak global i32 63, align 4
define i64 @blp_optarg() alwaysinline nounwind { ret i64 ptrtoint (ptr @optarg to i64) }
define i64 @blp_optind() alwaysinline nounwind { ret i64 ptrtoint (ptr @optind to i64) }
define i64 @blp_opterr() alwaysinline nounwind { ret i64 ptrtoint (ptr @opterr to i64) }
define i64 @blp_optopt() alwaysinline nounwind { ret i64 ptrtoint (ptr @optopt to i64) }

; the linker sets these in a static program
@__init_array_start = external hidden global [0 x ptr]
@__init_array_end = external hidden global [0 x ptr]
@__fini_array_start = external hidden global [0 x ptr]
@__fini_array_end = external hidden global [0 x ptr]
@__preinit_array_start = external hidden global [0 x ptr]
@__preinit_array_end = external hidden global [0 x ptr]
@__rela_iplt_start = extern_weak hidden global [0 x ptr]
@__rela_iplt_end = extern_weak hidden global [0 x ptr]
; the old kind of start and end: a crti.o may bring its own
define weak hidden void @_init() nounwind { ret void }
define weak hidden void @_fini() nounwind { ret void }
define i64 @blp_array(i32 %which) alwaysinline nounwind {
  switch i32 %which, label %none [ i32 0, label %a0 i32 1, label %a1 i32 2, label %a2 i32 3, label %a3 i32 4, label %a4 i32 5, label %a5 i32 6, label %a6 i32 7, label %a7 i32 8, label %a8 i32 9, label %a9 ]
none:
  ret i64 0
a0:
  ret i64 ptrtoint (ptr @__preinit_array_start to i64)
a1:
  ret i64 ptrtoint (ptr @__preinit_array_end to i64)
a2:
  ret i64 ptrtoint (ptr @__init_array_start to i64)
a3:
  ret i64 ptrtoint (ptr @__init_array_end to i64)
a4:
  ret i64 ptrtoint (ptr @__fini_array_start to i64)
a5:
  ret i64 ptrtoint (ptr @__fini_array_end to i64)
a6:
  ret i64 ptrtoint (ptr @__rela_iplt_start to i64)
a7:
  ret i64 ptrtoint (ptr @__rela_iplt_end to i64)
a8:
  ret i64 ptrtoint (ptr @_init to i64)
a9:
  ret i64 ptrtoint (ptr @_fini to i64)
}

; the class of a block of up to 1024 bytes, by its size in steps of 16
@blc_small_class = internal constant [65 x i8] c"\00\00\01\02\03\04\05\06\07\08\08\09\09\0A\0A\0B\0B\0C\0C\0C\0C\0D\0D\0D\0D\0E\0E\0E\0E\0F\0F\0F\0F\10\10\10\10\10\10\10\10\11\11\11\11\11\11\11\11\12\12\12\12\12\12\12\12\13\13\13\13\13\13\13\13", align 64
define i64 @blp_small_class() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_small_class to i64) }

; what a program sets for argp
@argp_program_version = weak global ptr null, align 8
@argp_program_version_hook = weak global ptr null, align 8
@argp_program_bug_address = weak global ptr null, align 8
@argp_err_exit_status = weak global i32 64, align 4
define i64 @blp_argp_version() alwaysinline nounwind { ret i64 ptrtoint (ptr @argp_program_version to i64) }
define i64 @blp_argp_hook() alwaysinline nounwind { ret i64 ptrtoint (ptr @argp_program_version_hook to i64) }
define i64 @blp_argp_bugs() alwaysinline nounwind { ret i64 ptrtoint (ptr @argp_program_bug_address to i64) }
define i64 @blp_argp_status() alwaysinline nounwind { ret i64 ptrtoint (ptr @argp_err_exit_status to i64) }
; the end of the kernel's old kind of heap, for programs that watch it
@__curbrk = weak global ptr null, align 8
define i64 @blp_curbrk() alwaysinline nounwind { ret i64 ptrtoint (ptr @__curbrk to i64) }
; restartable sequences: this library registers none, and a size of 0 says so
@__rseq_offset = weak constant i64 0, align 8
@__rseq_size = weak constant i32 0, align 4
@__rseq_flags = weak constant i32 0, align 4
declare i64 @blc_gai_thread(i64)
define i64 @blp_gai_thread() alwaysinline nounwind { ret i64 ptrtoint (ptr @blc_gai_thread to i64) }
; What a static program does early if it can start threads. The linker keeps this section only together with pthread_create, by the
; !associated mark (SHF_LINK_ORDER), so the start finds an empty one in every other program, and its size and system calls stay as they are.
declare void @blc_early()
declare i32 @blc_pthread_create(i64, i64, i64, i64)
@blc_early_entry = hidden constant ptr @blc_early, section "blc_early_list", align 8, !associated !{ptr @blc_pthread_create}
@llvm.compiler.used = appending global [1 x ptr] [ptr @blc_early_entry], section "llvm.metadata"
@__start_blc_early_list = extern_weak hidden global ptr
@__stop_blc_early_list = extern_weak hidden global ptr
define i64 @blp_early_from() alwaysinline nounwind { ret i64 ptrtoint (ptr @__start_blc_early_list to i64) }
define i64 @blp_early_to() alwaysinline nounwind { ret i64 ptrtoint (ptr @__stop_blc_early_list to i64) }
