# 🔧 تطوير نموذج المفرش + كشف الحساب

## 1. نموذج المفرش (WorkerFormPage)
**المسار**: `lib/features/workers/presentation/pages/worker_form_page.dart`

- مطابق لـ DonorFormPage مع حقلين فقط (الاسم + الهاتف)
- **Bloc**: `WorkerFormBloc` (SaveWorkerEvent → Success/Error)
- **Use Cases**: `AddWorkerUseCase`, `UpdateWorkerUseCase`

---

## 2. كشف حساب المفرش (WorkerAccountPage)
**المسار**: `lib/features/workers/presentation/pages/worker_account_page.dart`

### التبعيات
- **Bloc**: `WorkerAccountBloc`
- **States**: `WorkerAccountLoaded(worker, transactions, summary, selectedMissionId?)`
- **Events**: `LoadWorkerAccountEvent(id)`, `FilterByMissionEvent(missionId?)`, `AddPaymentEvent(amount, note)`
- **Use Cases**: `GetWorkerTransactionsUseCase`, `GetWorkerBalanceUseCase`, `AddWorkerTransactionUseCase`

### هيكل الـ Widget
```
Scaffold
├── AppBar
│   ├── title: Text (اسم المفرش)
│   └── actions: [تعديل, اتصال, واتساب, مشاركة PDF]
└── body: Column
    ├── _BalanceSummaryCard
    │   ├── _BalanceItem("المستحق", earned, Colors.green)
    │   ├── _BalanceItem("المسحوب", advanced, Colors.red)
    │   └── _BalanceItem("المتبقي", balance, Colors.blue) // كبير
    ├── DropdownButton<int?> (فلتر المهمة)
    └── Expanded
        └── ListView.builder
            └── _TransactionTile
                ├── leading: Icon (سلفة=أحمر, استحقاق=أخضر)
                ├── title: Text (المبلغ)
                ├── subtitle: Text (الوصف + اسم المهمة)
                └── trailing: Text (التاريخ)
├── FAB → _showPaymentDialog()
```

### حوار تسجيل دفعة
```dart
showDialog → AlertDialog
├── TextFormField (المبلغ)
├── TextFormField (ملاحظة)
├── DropdownButton (المهمة)
└── Actions: [إلغاء, تسجيل]
→ add(AddPaymentEvent(type: advance, amount, missionId, note))
```

### تصدير PDF
- يستخدم `WorkerStatementPdfGenerator`
- يشمل: بيانات المفرش + الملخص + جدول المعاملات

### الملفات المطلوبة
```
lib/features/workers/presentation/
├── bloc/
│   ├── worker_account_bloc.dart
│   ├── worker_account_event.dart
│   └── worker_account_state.dart
├── pages/
│   ├── worker_form_page.dart
│   └── worker_account_page.dart
└── widgets/
    ├── balance_summary_card.dart
    ├── transaction_tile.dart
    └── payment_dialog.dart
```
