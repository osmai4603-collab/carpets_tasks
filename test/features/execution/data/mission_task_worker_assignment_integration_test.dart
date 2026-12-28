import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/execution/data/datasources/execution_local_datasource_impl.dart';
import 'package:carpets_tasks/features/execution/data/models/mission_task_worker_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late ExecutionLocalDataSourceImpl dataSource;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.worker_assignment_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    await scratch.create();

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });

    sqliteService = SqliteService();
    await sqliteService.close();
    final db = await sqliteService.database;
    db.execute("INSERT INTO missions (id, title) VALUES (1, 'Mission')");
    db.execute(
      "INSERT INTO mosques (id, name, city, district, imam_name, imam_phone) "
      "VALUES (1, 'Mosque', 'Sanaa', 'Center', 'Imam', '123')",
    );
    db.execute(
      'INSERT INTO mission_tasks (id, mission_id, mosque_id) '
      'VALUES (1, 1, 1)',
    );
    db.execute(
      "INSERT INTO workers (id, name, phone) VALUES (1, 'Worker', '555')",
    );
    dataSource = ExecutionLocalDataSourceImpl(sqliteService: sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test(
    'AC-017 and AC-103 assignment supports assign, edit, remove, and duplicate',
    () async {
      final now = DateTime.utc(2026, 1, 1);
      final assignment = MissionTaskWorkerModel(
        id: 0,
        missionTaskId: 1,
        workerId: 1,
        assignedArea: 25,
        earnedAmount: 250,
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
      );

      final assigned = await dataSource.assignWorkerToTask(assignment);
      expect(assigned.id, isPositive);
      expect((await dataSource.getTaskWorkers(1)).single.assignedArea, 25);

      await expectLater(
        dataSource.assignWorkerToTask(assignment),
        throwsA(isA<StateError>()),
      );

      final updated = await dataSource.updateWorkerAssignment(
        assigned.copyWith(assignedArea: 30, earnedAmount: 300),
      );
      expect(updated.assignedArea, 30);
      expect((await dataSource.getTaskWorkers(1)).single.earnedAmount, 300);

      await dataSource.removeWorkerFromTask(assigned.id);
      expect(await dataSource.getTaskWorkers(1), isEmpty);

      final reassigned = await dataSource.assignWorkerToTask(
        assignment.copyWith(assignedArea: 40, earnedAmount: 400),
      );
      expect(reassigned.id, assigned.id);
      expect((await dataSource.getTaskWorkers(1)).single.assignedArea, 40);
    },
  );
}
