# 🔧 تطوير تفاصيل فاعل الخير (DonorDetailsPage)

## مسار الملف
`lib/features/donors/presentation/pages/donor_details_page.dart`

## التبعيات
- **Bloc**: `DonorDetailsBloc`
- **States**: `DonorDetailsLoading`, `DonorDetailsLoaded(donor, missions)`, `DonorDetailsError`
- **Events**: `LoadDonorDetailsEvent(int id)`, `DeleteDonorEvent(int id)`
- **Use Cases**: `GetDonorByIdUseCase`, `GetMissionsByDonorUseCase`, `DeleteDonorUseCase`

## هيكل الـ Widget
```
BlocProvider<DonorDetailsBloc>
└── Scaffold
    ├── AppBar
    │   ├── title: Text (اسم فاعل الخير)
    │   └── actions: [IconButton(تعديل), PopupMenu(حذف)]
    └── body: BlocBuilder
        └── SingleChildScrollView
            └── Column
                ├── _DonorInfoCard
                │   ├── Text (الاسم)
                │   ├── Text (الهاتف)
                │   ├── Text (الملاحظات)
                │   └── Row
                │       ├── ElevatedButton.icon (📞 اتصال)
                │       └── ElevatedButton.icon (💬 واتساب)
                ├── SizedBox
                ├── Text ("المهام المرتبطة")
                └── missions.isEmpty
                    ? EmptyStateWidget("لا توجد مهام")
                    : ListView.builder
                        └── _MissionCard (العنوان, الحالة, التاريخ)
```

## منطق العمل
1. اتصال: `url_launcher` → `tel:${donor.phone}`
2. واتساب: `url_launcher` → `https://wa.me/${donor.phone}`
3. تعديل: `Navigator.push(DonorFormPage(donor: donor))` → عند العودة `add(LoadDonorDetailsEvent)`
4. حذف: ConfirmDialog → إذا لا مهام مرتبطة → حذف → `Navigator.pop`
5. ضغط مهمة: `Navigator.push(MissionDashboardPage(missionId))`

## الملفات المطلوبة
```
lib/features/donors/presentation/
├── bloc/
│   ├── donor_details_bloc.dart
│   ├── donor_details_event.dart
│   └── donor_details_state.dart
├── pages/
│   └── donor_details_page.dart
└── widgets/
    ├── donor_info_card.dart
    └── donor_mission_card.dart
```
