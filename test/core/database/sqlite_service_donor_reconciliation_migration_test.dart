import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('donor reconciliation migration', () {
    late Database db;

    setUp(() {
      db = sqlite3.openInMemory();
      db.userVersion = 16;
      db.execute('''
        CREATE TABLE missions (
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          received_amount REAL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
      db.execute('''
        CREATE TABLE mission_donors (
          id INTEGER PRIMARY KEY,
          mission_id INTEGER NOT NULL,
          donor_id INTEGER NOT NULL,
          contribution_amount REAL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
      db.execute('''
        INSERT INTO missions (id, title, received_amount)
        VALUES (7, 'Historical campaign', 125)
      ''');
      db.execute('''
        INSERT INTO mission_donors
          (id, mission_id, donor_id, contribution_amount)
        VALUES (11, 7, 3, 120)
      ''');
    });

    tearDown(() {
      db.close();
    });

    test('adds audit tables without changing historical financial rows', () {
      SqliteService.migrateDonorReconciliations(db);

      expect(
        db
            .select('SELECT id, title, received_amount FROM missions')
            .map((row) => [row['id'], row['title'], row['received_amount']]),
        [
          [7, 'Historical campaign', 125],
        ],
      );
      expect(
        db
            .select(
              'SELECT id, mission_id, donor_id, contribution_amount '
              'FROM mission_donors',
            )
            .map(
              (row) => [
                row['id'],
                row['mission_id'],
                row['donor_id'],
                row['contribution_amount'],
              ],
            ),
        [
          [11, 7, 3, 120],
        ],
      );
      expect(
        db.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name IN ('donor_reconciliations', 'donor_reconciliation_events')",
        ),
        hasLength(2),
      );
      expect(db.userVersion, 16);
    });
  });
}
