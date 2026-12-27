# 🔧 تطوير خارطة الطريق + لوحة التنفيذ

## 1. خارطة الطريق (RoutePlanningPage)
**المسار**: `lib/features/route_planning/presentation/pages/route_planning_page.dart`

- **Bloc**: `RoutePlanningBloc`
- **Events**: `LoadRouteEvent(missionId)`, `ReorderMosqueEvent(old, new)`, `SaveRouteEvent`
- Widget: `ReorderableListView.builder` مع `_RouteMosqueTile`
- كل عنصر: رقم ترتيب + اسم المسجد + المدينة + شارة أولوية + شارة حالة + drag handle
- عند الحفظ: تحديث `taskNumber` لكل مسجد

## 2. لوحة التنفيذ (ExecutionBoardPage)
**المسار**: `lib/features/task_execution/presentation/pages/execution_board_page.dart`

- **Bloc**: `ExecutionBoardBloc`
- Widget: `DefaultTabController(3)` مع `TabBar` + `TabBarView`
- 3 أقسام: غير مفرش (رمادي) | قيد التفريش (برتقالي) | تم (أخضر)
- شريط تقدم أعلى: `LinearProgressIndicator(completed/total)`
- كل بطاقة: رقم المهمة + اسم المسجد + المواد المسلمة + المفرشين
- ضغط → MosqueDetailPage

## الملفات
```
lib/features/route_planning/presentation/
├── bloc/ (route_planning_bloc +events +states)
├── pages/route_planning_page.dart
└── widgets/route_mosque_tile.dart

lib/features/task_execution/presentation/
├── bloc/ (execution_board_bloc +events +states)
├── pages/execution_board_page.dart
└── widgets/ (progress_summary, mosque_task_tile)
```
