import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('mission task notification migration', () {
    late Database db;

    setUp(() {
      db = sqlite3.openInMemory();
      db.execute('PRAGMA foreign_keys = ON');
      db.userVersion = 19;
      db.execute('''
        CREATE TABLE missions (
          id INTEGER PRIMARY KEY,
          start_date TEXT,
          end_date TEXT
        )
      ''');
      db.execute('''
        CREATE TABLE mosques (
          id INTEGER PRIMARY KEY
        )
      ''');
      db.execute('''
        CREATE TABLE mission_tasks (
          id INTEGER PRIMARY KEY,
          mission_id INTEGER NOT NULL REFERENCES missions(id),
          mosque_id INTEGER NOT NULL REFERENCES mosques(id),
          priority TEXT NOT NULL DEFAULT 'normal',
          carpet_area REAL NOT NULL DEFAULT 0,
          insulation_area REAL NOT NULL DEFAULT 0,
          glue_count INTEGER NOT NULL DEFAULT 0,
          delivered_carpet_area REAL NOT NULL DEFAULT 0,
          delivered_insulation_area REAL NOT NULL DEFAULT 0,
          delivered_glue_count INTEGER NOT NULL DEFAULT 0,
          task_number INTEGER,
          task_status TEXT NOT NULL DEFAULT 'pending'
            CHECK(task_status IN ('pending', 'inProgress', 'completed')),
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
      db.execute('''
        CREATE TABLE mission_task_workers (
          id INTEGER PRIMARY KEY,
          mission_task_id INTEGER NOT NULL REFERENCES mission_tasks(id)
        )
      ''');
      db.execute('''
        CREATE TABLE media (
          id INTEGER PRIMARY KEY,
          mission_task_id INTEGER REFERENCES mission_tasks(id)
        )
      ''');
      db.execute('CREATE TABLE notifications (id INTEGER PRIMARY KEY)');
      db.execute(
        "INSERT INTO missions (id, start_date, end_date) "
        "VALUES (7, '2026-12-01', '2026-12-31')",
      );
      db.execute('INSERT INTO mosques (id) VALUES (6)');
      db.execute('''
        INSERT INTO mission_tasks (
          id, mission_id, mosque_id, task_number, task_status,
          created_at, updated_at
        ) VALUES (101, 7, 6, 1, 'pending', '2026-12-01', '2026-12-01')
      ''');
      db.execute(
        'INSERT INTO mission_task_workers (id, mission_task_id) VALUES (1, 101)',
      );
      db.execute('INSERT INTO media (id, mission_task_id) VALUES (2, 101)');
    });

    tearDown(() {
      db.close();
    });

    test('preserves task relations and installs date and cycle rules', () {
      SqliteService.migrateMissionTaskNotifications(db);

      expect(
        db
            .select(
              'SELECT id, mission_id, mosque_id, task_number, task_status, due_date '
              'FROM mission_tasks',
            )
            .single,
        {
          'id': 101,
          'mission_id': 7,
          'mosque_id': 6,
          'task_number': 1,
          'task_status': 'pending',
          'due_date': null,
        },
      );
      expect(
        db
            .select('SELECT mission_task_id FROM mission_task_workers')
            .single['mission_task_id'],
        101,
      );
      expect(
        db
            .select('SELECT mission_task_id FROM media')
            .single['mission_task_id'],
        101,
      );
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      expect(db.select('PRAGMA foreign_keys').single.values.single, 1);
      expect(
        db.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'notification_cycles'",
        ),
        hasLength(1),
      );

      db.execute(
        "UPDATE mission_tasks SET due_date = '2026-12-31' WHERE id = 101",
      );
      SqliteService.migrateMissionTaskNotifications(db);
      expect(
        db
            .select('SELECT due_date FROM mission_tasks WHERE id = 101')
            .single['due_date'],
        '2026-12-31',
      );
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);

      db.execute('''
        INSERT INTO mission_tasks (
          mission_id, mosque_id, task_status, due_date, created_at, updated_at
        ) VALUES (7, 6, 'cancelled', '2026-12-01', '2026-12-01', '2026-12-01')
      ''');
      db.execute('''
        INSERT INTO mission_tasks (
          mission_id, mosque_id, due_date, created_at, updated_at
        ) VALUES (7, 6, '2026-12-31', '2026-12-01', '2026-12-01')
      ''');
      expect(
        () => db.execute('''
          INSERT INTO mission_tasks (
            mission_id, mosque_id, due_date, created_at, updated_at
          ) VALUES (7, 6, '2026-11-30', '2026-12-01', '2026-12-01')
        '''),
        throwsA(isA<SqliteException>()),
      );
      expect(
        () => db.execute(
          "UPDATE missions SET end_date = '2026-12-30' WHERE id = 7",
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
