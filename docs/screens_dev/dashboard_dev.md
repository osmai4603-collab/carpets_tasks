# 🔧 تطوير لوحة التحكم (DashboardPage)

## مسار الملف
`lib/features/dashboard/presentation/pages/dashboard_page.dart`

## التبعيات
- **Bloc**: `DashboardBloc`
- **States**: `DashboardInitial`, `DashboardLoading`, `DashboardLoaded(stats)`, `DashboardError`
- **Events**: `LoadDashboardEvent`
- **Use Cases**: `GetDashboardStatsUseCase` (يجمع بيانات من عدة repositories)

## البيانات المطلوبة (DashboardStats Entity)
```dart
class DashboardStats {
  final int activeMissionsCount;
  final int totalMosques;
  final int completedMosques;
  final int inProgressMosques;
  final int pendingMosques;
  final double completionPercentage;
  final double totalBudget;
  final double totalSpent;
  final int unreadNotificationsCount;
  final List<ActivityLog> recentActivities; // آخر 5
}
```

## هيكل الـ Widget
```
Scaffold
├── AppBar
│   ├── leading: IconButton (فتح Drawer)
│   └── actions: [Badge + IconButton (إشعارات)]
├── drawer: AppDrawer()
└── body: BlocBuilder<DashboardBloc, DashboardState>
    └── RefreshIndicator
        └── ListView
            ├── _MissionsSummaryCard (عدد المهام + حالاتها)
            ├── _MosquesStatsCard (دائرة إنجاز CircularProgressIndicator)
            ├── _FinancialSummaryCard (ميزانية / مصروف)
            └── _RecentActivitiesList (آخر 5 أنشطة)
```

## منطق العمل
1. عند الدخول: `add(LoadDashboardEvent)`
2. الـ Bloc يستدعي `GetDashboardStatsUseCase` الذي يجمع من:
   - `MissionRepository.getActiveMissions()`
   - `MosqueRepository.getStatsByMission()`
   - `NotificationRepository.getUnreadCount()`
3. Pull-to-refresh لتحديث البيانات

## الملفات المطلوبة
```
lib/features/dashboard/
├── domain/
│   ├── entities/
│   │   └── dashboard_stats_entity.dart
│   └── usecases/
│       └── get_dashboard_stats_usecase.dart
└── presentation/
    ├── bloc/
    │   ├── dashboard_bloc.dart
    │   ├── dashboard_event.dart
    │   └── dashboard_state.dart
    ├── pages/
    │   └── dashboard_page.dart
    └── widgets/
        ├── missions_summary_card.dart
        ├── mosques_stats_card.dart
        ├── financial_summary_card.dart
        └── recent_activities_list.dart
```
