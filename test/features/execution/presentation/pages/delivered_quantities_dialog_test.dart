import 'package:carpets_tasks/core/enums/mosque_task_status.dart';
import 'package:carpets_tasks/features/execution/domain/entities/mission_task_entity.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/task_details_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('validates delivered quantities before saving', (tester) async {
    double? savedCarpet;
    int? savedGlue;
    await _openDialog(
      tester,
      onSave: (carpet, insulation, glue) async {
        savedCarpet = carpet;
        savedGlue = glue;
        return true;
      },
    );

    await tester.enterText(find.byType(TextFormField).first, '-1');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(savedCarpet, isNull);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '4.5');
    await tester.enterText(find.byType(TextFormField).at(1), '3');
    await tester.enterText(find.byType(TextFormField).at(2), '-1');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(savedCarpet, isNull);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(savedCarpet, 4.5);
    expect(savedGlue, 2);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('keeps dialog open when saving fails', (tester) async {
    await _openDialog(tester, onSave: (_, _, _) async => false);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
  });
}

Future<void> _openDialog(
  WidgetTester tester, {
  required Future<bool> Function(double carpet, double insulation, int glue)
  onSave,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) =>
                  DeliveredQuantitiesDialog(task: _task(), onSave: onSave),
            ),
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
    deliveredCarpetArea: 0,
    deliveredInsulationArea: 0,
    deliveredGlueCount: 0,
    taskNumber: 2,
    taskStatus: MissionTaskStatus.pending,
    createdAt: now,
    updatedAt: now,
    isDeleted: false,
  );
}
