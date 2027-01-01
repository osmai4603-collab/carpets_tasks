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

  test('restores a v16 backup without changing historical financial data', () async {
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
    database.execute(
      "INSERT INTO workers (name, phone) VALUES ('Legacy worker', '222')",
    );
    final workerId = database.lastInsertRowId;
    database.execute(
      "INSERT INTO transporters (name, phone) "
      "VALUES ('Legacy transporter', '333')",
    );
    final transporterId = database.lastInsertRowId;
    database.execute(
      'INSERT INTO worker_transactions '
      '(worker_id, mission_id, type, amount, description) '
      "VALUES (?, ?, 'advance', 50, 'legacy advance')",
      [workerId, missionId],
    );
    final workerTransactionId = database.lastInsertRowId;
    database.execute(
      'INSERT INTO worker_transactions '
      '(worker_id, mission_id, type, amount, description, created_at, is_deleted) '
      "VALUES (?, ?, 'earning', 75, 'deleted legacy earning', "
      "'2025-01-02T03:04:05', 1)",
      [workerId, missionId],
    );
    final deletedWorkerTransactionId = database.lastInsertRowId;
    database.execute(
      'INSERT INTO transporter_transactions '
      '(transporter_id, mission_id, type, amount, description) '
      "VALUES (?, ?, 'payment', 30, 'legacy payment')",
      [transporterId, missionId],
    );
    final transporterTransactionId = database.lastInsertRowId;
    database.execute(
      'INSERT INTO transporter_transactions '
      '(transporter_id, mission_id, type, amount, description, created_at, is_deleted) '
      "VALUES (?, ?, 'advance', 15, 'deleted legacy advance', "
      "'2025-02-03T04:05:06', 1)",
      [transporterId, missionId],
    );
    final deletedTransporterTransactionId = database.lastInsertRowId;

    final stagedPath = '${scratch.path}/legacy-v16.db';
    final staged = sqlite3.open(stagedPath);
    await database.backup(staged).drain();
    staged.close();

    final legacyDatabase = sqlite3.open(stagedPath);
    legacyDatabase.execute('DROP TABLE donor_reconciliation_events');
    legacyDatabase.execute('DROP TABLE donor_reconciliations');
    legacyDatabase.execute('DROP TRIGGER trg_settlement_entries_no_update');
    legacyDatabase.execute('DROP TRIGGER trg_settlement_entries_no_delete');
    legacyDatabase.execute('DROP TRIGGER trg_settlement_allocations_no_update');
    legacyDatabase.execute('DROP TRIGGER trg_settlement_allocations_no_delete');
    legacyDatabase.execute('DROP TRIGGER trg_settlement_audit_no_update');
    legacyDatabase.execute('DROP TRIGGER trg_settlement_audit_no_delete');
    legacyDatabase.execute('DROP TABLE settlement_audit_events');
    legacyDatabase.execute('DROP TABLE settlement_history_reviews');
    legacyDatabase.execute('DROP TABLE settlement_allocation_events');
    legacyDatabase.execute('DROP TABLE settlement_entries');
    legacyDatabase.userVersion = 16;
    legacyDatabase.close();

    await sqliteService.replaceDatabaseAtomically(stagedPath);

    final restored = await sqliteService.database;
    expect(restored.userVersion, 23);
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
    expect(
      restored.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name IN ('settlement_entries', 'settlement_allocation_events', "
        "'settlement_audit_events')",
      ),
      hasLength(3),
    );
    expect(
      restored
          .select(
            'SELECT type, amount, description FROM worker_transactions '
            'WHERE id = ?',
            [workerTransactionId],
          )
          .single
          .values
          .toList(),
      ['advance', 50.0, 'legacy advance'],
    );
    expect(
      restored
          .select(
            'SELECT type, amount, description '
            'FROM transporter_transactions WHERE id = ?',
            [transporterTransactionId],
          )
          .single
          .values
          .toList(),
      ['payment', 30.0, 'legacy payment'],
    );
    expect(
      restored
          .select(
            'SELECT type, amount, description, created_at, is_deleted '
            'FROM worker_transactions WHERE id = ?',
            [deletedWorkerTransactionId],
          )
          .single
          .values
          .toList(),
      ['earning', 75.0, 'deleted legacy earning', '2025-01-02T03:04:05', 1],
    );
    expect(
      restored
          .select(
            'SELECT type, amount, description, created_at, is_deleted '
            'FROM transporter_transactions WHERE id = ?',
            [deletedTransporterTransactionId],
          )
          .single
          .values
          .toList(),
      ['advance', 15.0, 'deleted legacy advance', '2025-02-03T04:05:06', 1],
    );
    expect(restored.select('SELECT * FROM settlement_entries'), isEmpty);
    expect(
      restored.select('SELECT * FROM settlement_allocation_events'),
      isEmpty,
    );
  });
}
