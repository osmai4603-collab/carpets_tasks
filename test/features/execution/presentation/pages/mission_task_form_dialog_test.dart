import 'package:carpets_tasks/core/enums/mosque_task_status.dart';
import 'package:carpets_tasks/core/widgets/app_form_page.dart';
import 'package:carpets_tasks/features/execution/domain/entities/mission_task_entity.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/mission_tasks_page.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rejects negative mission-task quantities', (tester) async {
    MissionTaskEntity? submittedTask;
    await _openForm(
      tester,
      onSave: (task) {
        submittedTask = task;
      },
    );

    await tester.enterText(find.byType(TextFormField).first, '-1');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submittedTask, isNull);
    expect(find.byType(AppFormPage), findsOneWidget);
  });

  testWidgets('submits selected mosque and validated task fields', (
    tester,
  ) async {
    MissionTaskEntity? submittedTask;
    await _openForm(
      tester,
      onSave: (task) {
        submittedTask = task;
      },
    );

    await tester.enterText(find.byType(TextFormField).at(0), '12.5');
    await tester.enterText(find.byType(TextFormField).at(1), '8');
    await tester.enterText(find.byType(TextFormField).at(2), '3');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(AppFormPage), findsNothing);
    expect(submittedTask?.missionId, 7);
    expect(submittedTask?.mosqueId, 31);
    expect(submittedTask?.carpetArea, 12.5);
    expect(submittedTask?.insulationArea, 8);
    expect(submittedTask?.glueCount, 3);
    expect(submittedTask?.taskStatus, MissionTaskStatus.pending);
  });

  testWidgets('edit form retains task status and delivered quantities', (
    tester,
  ) async {
    final existing = _task();
    MissionTaskEntity? submittedTask;
    await _openForm(
      tester,
      task: existing,
      onSave: (task) {
        submittedTask = task;
      },
    );

    await tester.enterText(find.byType(TextFormField).at(0), '20');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submittedTask?.id, existing.id);
    expect(submittedTask?.carpetArea, 20);
    expect(submittedTask?.taskStatus, MissionTaskStatus.inProgress);
    expect(submittedTask?.deliveredCarpetArea, 4);
    expect(submittedTask?.deliveredInsulationArea, 2);
    expect(submittedTask?.deliveredGlueCount, 1);
  });
}

Future<void> _openForm(
  WidgetTester tester, {
  MissionTaskEntity? task,
  required ValueChanged<MissionTaskEntity> onSave,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await Navigator.of(context)
                  .push<MissionTaskEntity>(
                    MaterialPageRoute(
                      builder: (_) => MissionTaskFormPage(
                        missionId: 7,
                        mosques: [_mosque()],
                        task: task,
                      ),
                    ),
                  );
              if (result != null) onSave(result);
            },
            child: const Text('Open form'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open form'));
  await tester.pumpAndSettle();
}

MissionTaskEntity _task() {
  final now = DateTime.utc(2026, 1, 1);
  return MissionTaskEntity(
    id: 12,
    missionId: 7,
    mosqueId: 31,
    priority: 'normal',
    carpetArea: 10,
    insulationArea: 5,
    glueCount: 2,
    deliveredCarpetArea: 4,
    deliveredInsulationArea: 2,
    deliveredGlueCount: 1,
    taskNumber: 2,
    taskStatus: MissionTaskStatus.inProgress,
    createdAt: now,
    updatedAt: now,
    isDeleted: false,
  );
}

MosqueEntity _mosque() {
  final now = DateTime.utc(2026, 1, 1);
  return MosqueEntity(
    id: 31,
    name: 'Test Mosque',
    city: 'Sanaa',
    district: 'North',
    imamName: 'Ali',
    imamPhone: '12345',
    createdAt: now,
    updatedAt: now,
  );
}
