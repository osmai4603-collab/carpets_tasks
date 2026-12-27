# 🔧 تطوير شاشات المساجد (Mosques)

## 1. قائمة المساجد (MosquesListPage)
**المسار**: `lib/features/mosques/presentation/pages/mosques_list_page.dart`

### التبعيات
- **Bloc**: `MosquesBloc`
- **States**: `MosquesLoaded(list, priorityFilter?, statusFilter?)`
- **Events**: `LoadMosquesEvent(missionId)`, `FilterByPriorityEvent`, `FilterByStatusEvent`

### هيكل الـ Widget
```
Scaffold
├── AppBar ("مساجد: [اسم المهمة]")
└── body: Column
    ├── _PriorityFilterBar (الكل | مهم | غير مهم) → ChoiceChip
    ├── _StatusFilterBar (الكل | pending | inProgress | completed) → ChoiceChip
    └── Expanded → BlocBuilder → ListView.builder
        └── _MosqueCard
            ├── leading: CircleAvatar(taskNumber)
            ├── Row: اسم المسجد + شارة أولوية + شارة حالة
            ├── Text: المدينة / الحي
            ├── Text: إمام: الاسم - الهاتف
            └── Row: سجاد Xم² | عازل Xم² | شلك X جوال
├── FAB → MosqueFormPage(missionId)
```

---

## 2. نموذج المسجد (MosqueFormPage)
**المسار**: `lib/features/mosques/presentation/pages/mosque_form_page.dart`

### التبعيات
- **Bloc**: `MosqueFormBloc`
- **Events**: `SaveMosqueEvent`, `CaptureLocationEvent`
- **Use Cases**: `AddMosqueUseCase`, `UpdateMosqueUseCase`
- **حزمة**: `geolocator` (للـ GPS)

### هيكل الـ Widget
```
Form(key: _formKey)
└── SingleChildScrollView
    └── Column
        ├── _SectionTitle("بيانات المسجد")
        ├── TextFormField (اسم المسجد - مطلوب)
        ├── TextFormField (المدينة - مطلوب)
        ├── TextFormField (الحي - مطلوب)
        ├── TextFormField (القرية - اختياري)
        ├── _PrioritySelector (Radio: مهم / غير مهم)
        ├── Divider
        ├── _SectionTitle("بيانات الإمام")
        ├── TextFormField (اسم الإمام - مطلوب)
        ├── TextFormField (هاتف الإمام - مطلوب, phone)
        ├── Divider
        ├── _SectionTitle("الاحتياجات")
        ├── TextFormField (مساحة السجاد م² - مطلوب, numeric)
        ├── TextFormField (مساحة العازل م² - مطلوب, numeric)
        ├── TextFormField (عدد جوالين الشلك - مطلوب, int)
        ├── Divider
        ├── _SectionTitle("الموقع الجغرافي")
        ├── ElevatedButton.icon ("📍 التقاط الموقع الحالي")
        ├── Row
        │   ├── TextFormField (خط العرض)
        │   └── TextFormField (خط الطول)
        ├── Text("الإحداثيات للربط المستقبلي بالخرائط", style: caption)
        └── ElevatedButton ("حفظ")
```

### التقاط GPS
```dart
onPressed: () async {
  context.read<MosqueFormBloc>().add(CaptureLocationEvent());
  // في الـ Bloc:
  // final position = await Geolocator.getCurrentPosition();
  // emit(LocationCaptured(lat, lng));
}
```

---

## 3. تفاصيل مهمة المسجد (MosqueDetailPage)
**المسار**: `lib/features/mosques/presentation/pages/mosque_detail_page.dart`

### التبعيات
- **Bloc**: `MosqueDetailBloc`
- **States**: `MosqueDetailLoaded(mosque, workers, media)`
- **Events**: `LoadMosqueDetailEvent(id)`, `DeliverMaterialsEvent`, `AssignWorkerEvent`, `PayAdvanceEvent`, `ChangeTaskStatusEvent`, `AddMediaEvent`
- **Use Cases**: متعددة (من ميزات 05, 09, 10)

### هيكل الـ Widget
```
Scaffold
├── AppBar (اسم المسجد + PopupMenu[تعديل, حذف])
└── body: SingleChildScrollView
    └── Column
        ├── _HeaderBadges (Row: شارة رقم + شارة حالة + شارة أولوية)
        ├── _MosqueInfoSection (الاسم, المدينة/الحي, الإمام + أزرار اتصال/واتساب)
        ├── _MaterialsDeliverySection
        │   ├── DataTable (المادة | المطلوب | المسلّم)
        │   └── ElevatedButton ("تسليم مواد") → _DeliveryDialog
        ├── _WorkersSection
        │   ├── ListView → _AssignedWorkerTile (اسم + هاتف + مبلغ + زر سلفة)
        │   └── OutlinedButton ("تعيين مفرش") → _AssignWorkerDialog
        ├── MediaGalleryWidget(mosqueId) // من ميزة 10
        └── _ActionButton (زر كبير لتغيير الحالة)
```

### حوارات
- **_DeliveryDialog**: 3 حقول (سجاد م², عازل م², شلك جوالين)
- **_AssignWorkerDialog**: DropDown من قائمة المفرشين المتاحين
- **_AdvanceDialog**: حقل المبلغ + ملاحظة

### الملفات المطلوبة
```
lib/features/mosques/presentation/
├── bloc/
│   ├── mosques_bloc.dart (+events +states)
│   ├── mosque_form_bloc.dart (+events +states)
│   └── mosque_detail_bloc.dart (+events +states)
├── pages/
│   ├── mosques_list_page.dart
│   ├── mosque_form_page.dart
│   └── mosque_detail_page.dart
└── widgets/
    ├── mosque_card.dart
    ├── priority_badge.dart
    ├── task_status_badge.dart
    ├── materials_delivery_section.dart
    ├── delivery_dialog.dart
    ├── workers_section.dart
    ├── assign_worker_dialog.dart
    └── advance_dialog.dart
```
