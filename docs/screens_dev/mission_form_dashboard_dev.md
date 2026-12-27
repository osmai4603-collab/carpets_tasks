# 🔧 تطوير نموذج المهمة + لوحة التفاصيل

## 1. نموذج المهمة (MissionFormPage)
**المسار**: `lib/features/missions/presentation/pages/mission_form_page.dart`

### التبعيات
- **Bloc**: `MissionFormBloc`
- **Events**: `LoadDonorsForPickerEvent`, `SaveMissionEvent(MissionEntity)`
- **Use Cases**: `AddMissionUseCase`, `UpdateMissionUseCase`, `GetAllDonorsUseCase`

### هيكل الـ Widget
```
Form(key: _formKey)
└── SingleChildScrollView
    └── Column
        ├── TextFormField (العنوان - مطلوب)
        ├── TextFormField (الوصف - اختياري, maxLines: 3)
        ├── DropdownButtonFormField<DonorEntity> (فاعل الخير - مطلوب)
        ├── TextFormField (سعر متر التفريش - مطلوب, numeric)
        ├── DropdownButtonFormField<String> (العملة: YER/SAR/USD)
        ├── TextFormField (المبلغ الإجمالي - اختياري, numeric)
        ├── TextFormField (المبلغ المستلم - اختياري, numeric)
        ├── _DatePickerField (تاريخ البدء)
        └── ElevatedButton ("حفظ")
```

---

## 2. لوحة تفاصيل المهمة (MissionDashboardPage)
**المسار**: `lib/features/missions/presentation/pages/mission_dashboard_page.dart`

### التبعيات
- **Bloc**: `MissionDashboardBloc`
- **States**: `MissionDashboardLoaded(mission, donor, mosqueStats, financialSummary)`
- **Events**: `LoadMissionDashboardEvent(id)`, `UpdateMissionStatusEvent(id, newStatus)`
- **Use Cases**: `GetMissionByIdUseCase`, `GetMosqueStatsByMissionUseCase`, `UpdateMissionStatusUseCase`

### هيكل الـ Widget
```
Scaffold
├── AppBar (عنوان المهمة + PopupMenuButton[تعديل, تغيير حالة, حذف])
└── body: SingleChildScrollView
    └── Column
        ├── _StatusBadge (كبيرة, ملونة, وسط الشاشة)
        ├── _DonorCard (اسم + هاتف + أزرار اتصال/واتساب)
        ├── _MosquesStatsCard
        │   ├── Row: 3 أعداد ملونة (pending/inProgress/completed)
        │   ├── Row: إجمالي سجاد م² | عازل م² | شلك جوال
        │   └── CircularPercentIndicator (نسبة الإنجاز)
        ├── _FinancialCard (الميزانية | المستلم | المصروف | المتبقي)
        └── _QuickNavGrid (شبكة 2×3)
            ├── _NavButton("المساجد", icon, → MosquesListPage)
            ├── _NavButton("التكاليف", icon, → CostEstimateFormPage)
            ├── _NavButton("المشتريات", icon, → PurchasesListPage)
            ├── _NavButton("خارطة الطريق", icon, → RoutePlanningPage)
            ├── _NavButton("التنفيذ", icon, → ExecutionBoardPage)
            └── _NavButton("التقارير", icon, → ReportsMenuPage)
```

### تغيير الحالة
```dart
showDialog → SimpleDialog
└── RadioListTile × 8 (حالات MissionStatus)
→ add(UpdateMissionStatusEvent(id, selectedStatus))
```

### الملفات المطلوبة
```
lib/features/missions/presentation/
├── bloc/
│   ├── mission_form_bloc.dart (+events +states)
│   └── mission_dashboard_bloc.dart (+events +states)
├── pages/
│   ├── mission_form_page.dart
│   └── mission_dashboard_page.dart
└── widgets/
    ├── donor_card.dart
    ├── mosques_stats_card.dart
    ├── financial_card.dart
    ├── quick_nav_grid.dart
    └── status_change_dialog.dart
```
