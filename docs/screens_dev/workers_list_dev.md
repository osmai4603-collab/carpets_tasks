# 🔧 تطوير قائمة المفرشين (WorkersListPage)

## مسار الملف
`lib/features/workers/presentation/pages/workers_list_page.dart`

## التبعيات
- **Bloc**: `WorkersBloc`
- **States**: `WorkersLoaded(List<WorkerWithBalance>)`
- **Events**: `LoadWorkersEvent`, `SearchWorkersEvent(query)`, `DeleteWorkerEvent(id)`
- **Use Cases**: `GetAllWorkersUseCase`, `GetWorkerBalanceUseCase`, `DeleteWorkerUseCase`

## البيانات
```dart
class WorkerWithBalance {
  final WorkerEntity worker;
  final double totalEarned;   // إجمالي المستحق
  final double totalAdvanced; // إجمالي المسحوب
  final double balance;       // المتبقي
  final int mosquesCount;     // عدد المساجد المفروشة
}
```

## هيكل الـ Widget
- مطابق لـ DonorsListPage مع اختلاف البطاقة:
```
_WorkerCard
└── Card
    └── ListTile
        ├── leading: CircleAvatar
        ├── title: Text (الاسم)
        ├── subtitle: Text (الهاتف + "X مساجد")
        └── trailing: Column
            ├── Text (المتبقي) // ملون: أخضر موجب، أحمر سالب
            └── Text ("ر.ي") // العملة
```

## منطق العمل
- ضغط بطاقة → `Navigator.push(WorkerAccountPage(worker))`
- FAB → `Navigator.push(WorkerFormPage())`

## الملفات المطلوبة
```
lib/features/workers/presentation/
├── bloc/ (workers_bloc, events, states)
├── pages/
│   └── workers_list_page.dart
└── widgets/
    ├── worker_card.dart
    └── workers_empty_state.dart
```
