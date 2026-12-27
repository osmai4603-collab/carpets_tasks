import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/control/data/datasources/statistics_local_data_source_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.statistics_test_${DateTime.now().microsecondsSinceEpoch}',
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
  });

  tearDown(() async {
    await sqliteService.close();
    await scratch.delete(recursive: true);
  });

  test('counts only persisted statuses and excludes soft-deleted rows', () async {
    final db = await sqliteService.database;
    db.execute(
      "INSERT INTO missions (id, title, total_budget) "
      "VALUES (1, 'Active campaign', 1000)",
    );
    db.execute(
      "INSERT INTO missions (id, title, total_budget, is_deleted) "
      "VALUES (2, 'Deleted campaign', 5000, 1)",
    );
    db.execute(
      "INSERT INTO mosques (id, name, city, district, imam_name, imam_phone) "
      "VALUES (1, 'Mosque', 'City', 'District', 'Imam', '123')",
    );
    db.execute('''
      INSERT INTO mission_tasks (mission_id, mosque_id, task_status, is_deleted)
      VALUES
        (1, 1, 'completed', 0),
        (1, 1, 'pending', 0),
        (1, 1, 'inProgress', 0),
        (1, 1, 'inProgress', 1)
    ''');
    db.execute('''
      INSERT INTO purchases (
        mission_id, material_type, quantity, unit_price, total_price
      ) VALUES (1, 'carpet', 2, 60, 120)
    ''');

    final statistics = await StatisticsLocalDataSourceImpl(
      sqliteService,
    ).getExecutiveStatistics();

    expect(statistics.campaignsCount, 1);
    expect(statistics.completedTasksCount, 1);
    expect(statistics.pendingTasksCount, 1);
    expect(statistics.inProgressTasksCount, 1);
    expect(statistics.totalBudget, 1000);
    expect(statistics.totalExpenses, 120);
    expect(statistics.remainingBudget, 880);
  });

  test('returns zero task counts when the database has no tasks', () async {
    final statistics = await StatisticsLocalDataSourceImpl(
      sqliteService,
    ).getExecutiveStatistics();

    expect(statistics.completedTasksCount, 0);
    expect(statistics.pendingTasksCount, 0);
    expect(statistics.inProgressTasksCount, 0);
  });
}
