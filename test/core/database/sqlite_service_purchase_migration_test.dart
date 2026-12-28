import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('purchase material migration', () {
    late Database db;

    setUp(() {
      db = sqlite3.openInMemory();
      db.execute('PRAGMA foreign_keys = ON');
      db.execute('''
        CREATE TABLE missions (
          id INTEGER PRIMARY KEY,
          title TEXT
        )
      ''');
      db.execute("INSERT INTO missions (id, title) VALUES (7, 'Mission')");
      db.execute('''
        CREATE TABLE purchases (
          id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
          mission_id INTEGER NOT NULL,
          material_type TEXT NOT NULL,
          quantity REAL NOT NULL,
          unit_price REAL NOT NULL,
          total_price REAL NOT NULL,
          supplier_name TEXT,
          notes TEXT,
          purchase_date TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
    });

    tearDown(() {
      db.close();
    });

    test('maps representative v13 rows and preserves count values and IDs', () {
      db.execute('''
        INSERT INTO purchases (
          id, mission_id, material_type, quantity, unit_price, total_price,
          supplier_name, notes, purchase_date, created_at, updated_at, is_deleted
        ) VALUES
          (101, 7, 'سجاد', 2.5, 10.0, 25.0, 'A', 'n1', '2026-01-01', '2026-01-01', '2026-01-02', 0),
          (205, 7, 'عازل', 3.0, 20.0, 60.0, 'B', 'n2', '2026-01-02', '2026-01-02', '2026-01-03', 0),
          (309, 7, 'glue', 4.0, 5.0, 20.0, 'C', 'n3', '2026-01-03', '2026-01-03', '2026-01-04', 1)
      ''');

      SqliteService.migratePurchaseMaterialTypes(db);

      final migrated = db.select('SELECT * FROM purchases ORDER BY id');
      expect(migrated.map((row) => row['id']).toList(), [101, 205, 309]);
      expect(migrated.map((row) => row['material_type']).toList(), [
        'carpet',
        'insulation',
        'glue',
      ]);
      expect(migrated.map((row) => row['quantity']).toList(), [2.5, 3.0, 4.0]);
      expect(migrated.map((row) => row['total_price']).toList(), [
        25.0,
        60.0,
        20.0,
      ]);

      final backup = db.select(
        'SELECT id, material_type FROM purchases_v13_backup ORDER BY id',
      );
      expect(backup.map((row) => row['id']).toList(), [101, 205, 309]);
      expect(backup.map((row) => row['material_type']).toList(), [
        'سجاد',
        'عازل',
        'glue',
      ]);

      final mapping = db.select(
        'SELECT legacy_value, canonical_value '
        'FROM purchases_material_type_migration '
        'ORDER BY legacy_value',
      );
      expect(mapping, isNotEmpty);
    });

    test('unknown value aborts migration and retains v13 rows', () {
      db.execute('''
        INSERT INTO purchases (
          id, mission_id, material_type, quantity, unit_price, total_price,
          supplier_name, notes, purchase_date, created_at, updated_at, is_deleted
        ) VALUES
          (42, 7, 'سجاد', 1.0, 8.0, 8.0, NULL, NULL,
           '2026-02-01', '2026-02-01', '2026-02-01', 0),
          (43, 7, 'legacy-unknown', 2.0, 9.0, 18.0, NULL, NULL,
           '2026-02-02', '2026-02-02', '2026-02-02', 0)
      ''');

      expect(
        () => SqliteService.migratePurchaseMaterialTypes(db),
        throwsA(isA<StateError>()),
      );

      final retained = db.select(
        'SELECT id, material_type, quantity, unit_price, total_price '
        'FROM purchases ORDER BY id',
      );
      expect(retained.length, 2);
      expect(retained.map((row) => row['id']).toList(), [42, 43]);
      expect(retained[1]['material_type'], 'legacy-unknown');
      expect(retained[1]['quantity'], 2.0);
      expect(retained[1]['total_price'], 18.0);
    });
  });
}
