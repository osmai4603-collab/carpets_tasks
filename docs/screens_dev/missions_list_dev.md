# 🔧 تطوير قائمة المهام (MissionsListPage)

## مسار الملف
`lib/features/missions/presentation/pages/missions_list_page.dart`

## التبعيات
- **Bloc**: `MissionsBloc`
- **States**: `MissionsLoaded(List<MissionWithDonor>, MissionStatus? filter)`
- **Events**: `LoadMissionsEvent`, `FilterByStatusEvent(MissionStatus?)`, `DeleteMissionEvent(id)`
- **Use Cases**: `GetAllMissionsUseCase`

## هيكل الـ Widget
```
Scaffold
├── AppBar ("المهام")
├── drawer: AppDrawer
└── body: Column
    ├── _StatusFilterBar (شريط فلترة أفقي)
    │   └── SingleChildScrollView(horizontal)
    │       └── Row
    │           └── FilterChip × 9 (الكل + 8 حالات)
    └── Expanded
        └── BlocBuilder
            └── ListView.builder
                └── _MissionCard
                    ├── title: Text (عنوان المهمة)
                    ├── subtitle: Text (فاعل الخير)
                    ├── _StatusBadge (شارة الحالة الملونة)
                    ├── Row: Text("X مساجد") + LinearProgressIndicator
                    └── Text (التاريخ)
├── FAB → MissionFormPage
```

## ألوان شارات الحالة
```dart
Color getStatusColor(MissionStatus status) => switch (status) {
  surveying => Colors.blue,
  estimating => Colors.orange,
  pendingApproval => Colors.amber,
  approved => Colors.teal,
  purchasing => Colors.indigo,
  executing => Colors.deepOrange,
  settling => Colors.purple,
  completed => Colors.green,
};
```

## الملفات المطلوبة
```
lib/features/missions/presentation/
├── bloc/ (missions_bloc +events +states)
├── pages/
│   └── missions_list_page.dart
└── widgets/
    ├── mission_card.dart
    ├── status_badge.dart
    └── status_filter_bar.dart
```
