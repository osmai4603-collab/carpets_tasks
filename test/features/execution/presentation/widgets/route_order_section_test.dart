import 'package:carpets_tasks/features/execution/domain/entities/mission_task_entity.dart';
import 'package:carpets_tasks/features/execution/presentation/widgets/route_order_section.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/core/enums/mosque_task_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows visit numbers and emits the dragged order', (
    tester,
  ) async {
    List<int>? reorderedIds;
    final tasks = [_task(1), _task(2), _task(3)];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RouteOrderSection(
            tasks: tasks,
            itemBuilder: (context, task) => SizedBox(
              height: 72,
              child: Card(child: Center(child: Text('Task ${task.id}'))),
            ),
            onReorder: (ids) => reorderedIds = ids,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    final dragHandle = find.byType(ReorderableDragStartListener).last;
    final targetHandle = find.byType(ReorderableDragStartListener).first;
    final start = tester.getCenter(dragHandle);
    final end = tester.getCenter(targetHandle);
    await tester.dragFrom(start, end - start);
    await tester.pumpAndSettle();

    expect(reorderedIds, [3, 1, 2]);
  });
}

MissionTaskEntity _task(int id) {
  final now = DateTime.utc(2026, 1, 1);
  return MissionTaskEntity(
    id: id,
    missionId: 7,
    mosqueId: id,
    priority: 'normal',
    carpetArea: 0,
    insulationArea: 0,
    glueCount: 0,
    deliveredCarpetArea: 0,
    deliveredInsulationArea: 0,
    deliveredGlueCount: 0,
    taskNumber: id,
    taskStatus: MissionTaskStatus.pending,
    createdAt: now,
    updatedAt: now,
    isDeleted: false,
  );
}
