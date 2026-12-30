import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.donor_restore_test_${DateTime.now().microsecondsSinceEpoch}',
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
    await sqliteService.database;
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test(
    'restores a v16 backup and migrates without changing donor data',
    () async {
      final database = await sqliteService.database;
      database.execute(
        "INSERT INTO donors (name, phone) VALUES ('Legacy donor', '111')",
      );
      final insertedDonorId = database.lastInsertRowId;
      database.execute(
        "INSERT INTO missions (title, received_amount) "
        "VALUES ('Legacy campaign', 125)",
      );
      final missionId = database.lastInsertRowId;
      database.execute(
        'INSERT INTO mission_donors '
        '(mission_id, donor_id, contribution_amount) VALUES (?, ?, ?)',
        [missionId, insertedDonorId, 120],
      );

      final stagedPath = '${scratch.path}/legacy-v16.db';
      final staged = sqlite3.open(stagedPath);
      await database.backup(staged).drain();
      staged.close();

      final legacyDatabase = sqlite3.open(stagedPath);
      legacyDatabase.execute('DROP TABLE donor_reconciliation_events');
      legacyDatabase.execute('DROP TABLE donor_reconciliations');
      legacyDatabase.userVersion = 16;
      legacyDatabase.close();

      await sqliteService.replaceDatabaseAtomically(stagedPath);

      final restored = await sqliteService.database;
      expect(restored.userVersion, 17);
      expect(
        restored.select('SELECT received_amount FROM missions WHERE id = ?', [
          missionId,
        ]).single['received_amount'],
        125,
      );
      expect(
        restored.select(
          'SELECT contribution_amount FROM mission_donors '
          'WHERE mission_id = ? AND donor_id = ?',
          [missionId, insertedDonorId],
        ).single['contribution_amount'],
        120,
      );
      expect(
        restored.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name IN ('donor_reconciliations', 'donor_reconciliation_events')",
        ),
        hasLength(2),
      );
    },
  );
}
