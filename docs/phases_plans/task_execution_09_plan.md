# ⚡ خطة الميزة 09: تنفيذ مهام المساجد (Task Execution)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [task_execution_09_tasks.md](../phases_plans_tasks/task_execution_09_tasks.md)


## الهدف
تنفيذ العمل الميداني: تسليم المواد، تعيين المفرشين، تتبع الحالة، حساب الأجور.

## العمليات الأساسية

### 1. تسليم المواد
- تسجيل الكميات المسلمة فعلياً لكل مسجد (سجاد، عازل، شلك)
- تحديث حقول delivered_* في جدول mosques

### 2. تعيين المفرشين
- تعيين مفرش أو أكثر لكل مسجد (جدول mosque_workers)
- إمكانية إزالة تعيين

### 3. دفع سلف
- دفع سلفة لمفرش (تُسجل في worker_transactions كـ advance)
- تُخصم من رصيد المفرش

### 4. تغيير حالة المهمة
- pending → inProgress: عند بدء التفريش
- inProgress → completed: عند الإنجاز

### 5. حساب الأجور عند الإنجاز
```
أجرة المسجد = deliveredCarpetArea × installationPricePerMeter (من المهمة)
أجرة كل مفرش = أجرة المسجد ÷ عدد المفرشين المعينين
```
- تُسجل كـ earning في worker_transactions

## الطبقات المطلوبة
- **Use Cases**: DeliverMaterials, AssignWorker, PayAdvance, CompleteMosqueTask, CalculateWorkerEarnings
- **Bloc**: `TaskExecutionBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`)
  1. `ExecutionDashboardPage` - لوحة التنفيذ (قائمة المساجد بالترتيب مع الحالات)
  2. `MosqueTaskPage` - تفاصيل مهمة مسجد (تسليم + تعيين + حالة)

> [!NOTE]
> هذه الميزة تعتمد على كيانات المساجد (05) والمفرشين (02) والمهام (04). لا تحتاج جداول جديدة.
