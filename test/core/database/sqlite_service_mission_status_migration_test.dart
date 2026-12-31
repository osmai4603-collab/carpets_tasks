import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';
import 'package:carpets_tasks/features/campaigns/data/models/mission_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('mission status migration', () {
    late Database db;

    setUp(() {
      db = sqlite3.openInMemory();
      db.execute('PRAGMA foreign_keys = ON');
      db.execute('CREATE TABLE currencies (code TEXT PRIMARY KEY)');
      db.execute("INSERT INTO currencies (code) VALUES ('YER')");
      db.execute('''
        CREATE TABLE missions (
          id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
          title TEXT NOT NULL,
          description TEXT,
          status TEXT NOT NULL DEFAULT 'pendingApproval'
            CHECK(status IN ('pendingApproval', 'approved', 'purchasing',
              'executing', 'settling', 'completed', 'canceled')),
          installation_price_per_meter REAL NOT NULL DEFAULT 0
            CHECK(installation_price_per_meter >= 0),
          total_budget REAL CHECK(total_budget >= 0),
          received_amount REAL CHECK(received_amount >= 0),
          start_date TEXT,
          end_date TEXT,
          created_at TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
          updated_at TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
      db.execute('''
        CREATE TABLE mission_records (
          id INTEGER PRIMARY KEY,
          mission_id INTEGER NOT NULL REFERENCES missions(id) ON DELETE CASCADE
        )
      ''');
    });

    tearDown(() {
      db.close();
    });

    test(
      'preserves existing rows, foreign keys and stores every workflow state',
      () {
        const legacyStatuses = [
          'pendingApproval',
          'approved',
          'purchasing',
          'executing',
          'settling',
          'completed',
          'canceled',
        ];
        for (final status in legacyStatuses) {
          db.execute('INSERT INTO missions (title, status) VALUES (?, ?)', [
            'Campaign $status',
            status,
          ]);
        }
        db.execute(
          'INSERT INTO mission_records (id, mission_id) VALUES (1, 1)',
        );

        SqliteService.migrateMissionStatusWorkflow(db);

        expect(db.select('PRAGMA foreign_keys').first.values.first, 1);
        expect(db.select('PRAGMA foreign_key_check'), isEmpty);
        expect(
          db
              .select('SELECT id, status FROM missions ORDER BY id')
              .map((row) => row['status'])
              .toList(),
          legacyStatuses,
        );
        expect(
          db
              .select('SELECT mission_id FROM mission_records')
              .single['mission_id'],
          1,
        );

        for (final status in MissionStatusEnum.values) {
          db.execute('INSERT INTO missions (title, status) VALUES (?, ?)', [
            'New campaign ${status.name}',
            status.name,
          ]);
        }

        final persistedStatuses = db
            .select('SELECT * FROM missions WHERE id > 7 ORDER BY id')
            .map(
              (row) =>
                  MissionModel.fromJson(Map<String, dynamic>.from(row)).status,
            )
            .map((status) => status.name)
            .toList();
        expect(
          persistedStatuses,
          MissionStatusEnum.values.map((status) => status.name).toList(),
        );
        expect(MissionStatusEnum.approvedWorkflowValues, hasLength(8));
        expect(MissionStatusEnum.values, hasLength(9));
      },
    );

    test('rejects statuses outside the supported workflow', () {
      SqliteService.migrateMissionStatusWorkflow(db);

      expect(
        () => db.execute(
          "INSERT INTO missions (title, status) VALUES ('Invalid', 'unknown')",
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
