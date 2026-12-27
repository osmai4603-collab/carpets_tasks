# 🔧 تطوير شاشات الناقلين (Transporters)

## ملاحظة
شاشات الناقلين **مطابقة بنيوياً** لشاشات المفرشين مع اختلافات بسيطة:

| البند | المفرشون | الناقلون |
|-------|----------|---------|
| حقل إضافي | - | العنوان (اختياري) |
| أنواع المعاملات | سلفة / استحقاق | سلفة / دفعة |
| وصف السلفة | سلفة عمل | سلفة ديزل |
| المسار | `lib/features/workers/` | `lib/features/transporters/` |

---

## 1. TransportersListPage
**المسار**: `lib/features/transporters/presentation/pages/transporters_list_page.dart`
- **Bloc**: `TransportersBloc`
- بنية مطابقة لـ WorkersListPage
- البطاقة تعرض: اسم + هاتف + عنوان (إن وجد) + الرصيد

## 2. TransporterFormPage
**المسار**: `lib/features/transporters/presentation/pages/transporter_form_page.dart`
- **Bloc**: `TransporterFormBloc`
- 3 حقول: الاسم (مطلوب) + الهاتف (مطلوب) + العنوان (اختياري)

## 3. TransporterAccountPage
**المسار**: `lib/features/transporters/presentation/pages/transporter_account_page.dart`
- **Bloc**: `TransporterAccountBloc`
- بنية مطابقة لـ WorkerAccountPage
- الملخص: الأجرة الإجمالية | المدفوع | المتبقي

## الملفات المطلوبة
```
lib/features/transporters/presentation/
├── bloc/
│   ├── transporters_bloc.dart (+events +states)
│   ├── transporter_form_bloc.dart (+events +states)
│   └── transporter_account_bloc.dart (+events +states)
├── pages/
│   ├── transporters_list_page.dart
│   ├── transporter_form_page.dart
│   └── transporter_account_page.dart
└── widgets/
    ├── transporter_card.dart
    ├── transporter_balance_card.dart
    └── transporter_payment_dialog.dart
```
