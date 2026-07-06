; ModuleID = 'LLVMDialectModule'
source_filename = "LLVMDialectModule"

@_arc_mod_name_buzzer_test = internal constant [12 x i8] c"buzzer_test\00"
@arcRuntimeModel_buzzer_test = global { i64, i64, ptr, ptr } { i64 1, i64 32, ptr @_arc_mod_name_buzzer_test, ptr null }

declare noalias noundef nonnull align 16 ptr @arcRuntimeIR_allocInstance(ptr, ptr)

declare void @arcRuntimeIR_deleteInstance(ptr)

declare void @arcRuntimeIR_onEval(ptr noalias nofree captures(none))

declare void @arcRuntimeIR_onInitialized(ptr noalias nofree captures(none))

declare void @exit(i32)

define void @buzzer_test_main() {
  %1 = call ptr @arcRuntimeIR_allocInstance(ptr @arcRuntimeModel_buzzer_test, ptr null)
  call void @arcRuntimeIR_onInitialized(ptr %1)
  %2 = getelementptr i8, ptr %1, i32 16
  %3 = load i64, ptr %2, align 4
  br label %4

4:                                                ; preds = %7, %0
  %5 = phi i64 [ %9, %7 ], [ %3, %0 ]
  %6 = icmp ne i64 %5, -1
  br i1 %6, label %7, label %10

7:                                                ; preds = %4
  %8 = phi i64 [ %5, %4 ]
  store i64 %8, ptr %1, align 4
  call void @arcRuntimeIR_onEval(ptr %1)
  call void @buzzer_test_eval(ptr %1)
  %9 = load i64, ptr %2, align 4
  br label %4

10:                                               ; preds = %4
  call void @arcRuntimeIR_deleteInstance(ptr %1)
  ret void
}

define void @buzzer_test_eval(ptr %0) {
  %2 = getelementptr i8, ptr %0, i32 16
  store i64 -1, ptr %2, align 4
  %3 = getelementptr i8, ptr %0, i32 24
  %4 = load i1, ptr %3, align 1
  %5 = getelementptr i8, ptr %0, i32 25
  store i1 %4, ptr %5, align 1
  %6 = load i1, ptr %3, align 1
  %7 = getelementptr i8, ptr %0, i32 28
  %8 = load i1, ptr %7, align 1
  store i1 %6, ptr %7, align 1
  %9 = getelementptr i8, ptr %0, i32 26
  %10 = load i15, ptr %9, align 2
  %11 = zext i15 %10 to i32
  %12 = icmp ult i32 %11, 24999
  %13 = xor i1 %8, %6
  %14 = and i1 %13, %6
  br i1 %14, label %15, label %20

15:                                               ; preds = %1
  %16 = getelementptr i8, ptr %0, i32 29
  %17 = load i1, ptr %16, align 1
  %18 = xor i1 %12, %17
  %19 = xor i1 %18, true
  store i1 %19, ptr %16, align 1
  br label %20

20:                                               ; preds = %15, %1
  %21 = getelementptr i8, ptr %0, i32 29
  %22 = load i1, ptr %21, align 1
  %23 = getelementptr i8, ptr %0, i32 30
  store i1 %22, ptr %23, align 1
  br i1 %14, label %24, label %28

24:                                               ; preds = %20
  %25 = load i15, ptr %9, align 2
  %26 = add i15 %25, 1
  %27 = select i1 %12, i15 %26, i15 0
  store i15 %27, ptr %9, align 2
  br label %28

28:                                               ; preds = %24, %20
  %29 = load i1, ptr %21, align 1
  %30 = getelementptr i8, ptr %0, i32 31
  store i1 %29, ptr %30, align 1
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
