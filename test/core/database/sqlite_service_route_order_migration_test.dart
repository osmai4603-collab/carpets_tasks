import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('mission task route-order migration', () {
    late Database db;

    setUp(() {
      db = sqlite3.openInMemory();
      db.userVersion = 13;
      db.execute('''
        CREATE TABLE missions (
          id INTEGER PRIMARY KEY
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
          task_number INTEGER,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
      db.execute('''
        INSERT INTO missions (id) VALUES (7), (8)
      ''');
      db.execute('''
        INSERT INTO mosques (id) VALUES (1), (2), (3), (4), (5), (6)
      ''');
    });

    tearDown(() {
      db.close();
    });

    test('normalizes v13 tasks per campaign without losing rows', () {
      db.execute('''
        INSERT INTO mission_tasks (id, mission_id, mosque_id, task_number, is_deleted)
        VALUES
          (101, 7, 1, 4, 0),
          (205, 7, 2, 4, 0),
          (309, 7, 3, NULL, 0),
          (410, 7, 4, 1, 1),
          (501, 8, 5, 9, 0),
          (502, 8, 6, NULL, 0)
      ''');

      SqliteService.migrateMissionTaskRouteOrder(db);

      final rows = db.select(
        'SELECT id, mission_id, task_number, is_deleted '
        'FROM mission_tasks ORDER BY id',
      );
      expect(rows.map((row) => row['id']).toList(), [
        101,
        205,
        309,
        410,
        501,
        502,
      ]);
      expect(
        rows
            .where((row) => row['mission_id'] == 7 && row['is_deleted'] == 0)
            .map((row) => row['task_number'])
            .toList(),
        [1, 2, 3],
      );
      expect(
        rows
            .where((row) => row['mission_id'] == 8)
            .map((row) => row['task_number'])
            .toList(),
        [1, 2],
      );
      expect(rows.firstWhere((row) => row['id'] == 410)['task_number'], 1);
      expect(db.userVersion, 13);
      expect(
        db.select(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'index' "
          "AND name = 'idx_mission_tasks_mission_task_number'",
        ),
        hasLength(1),
      );
    });

    test('rolls back all route changes for an invalid v13 fixture', () {
      db.execute('''
        INSERT INTO mission_tasks (id, mission_id, mosque_id, task_number)
        VALUES (101, 7, 1, 8), (205, 7, 999, 9)
      ''');

      expect(
        () => SqliteService.migrateMissionTaskRouteOrder(db),
        throwsA(isA<StateError>()),
      );

      expect(
        db
            .select('SELECT id, task_number FROM mission_tasks ORDER BY id')
            .map((row) => [row['id'], row['task_number']])
            .toList(),
        [
          [101, 8],
          [205, 9],
        ],
      );
      expect(
        db.select(
          "SELECT name FROM sqlite_master "
          "WHERE name IN ("
          "'idx_mission_tasks_mission_task_number', "
          "'trg_mission_tasks_append_route_number')",
        ),
        isEmpty,
      );
      expect(db.userVersion, 13);
    });
  });
}
