import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/tables/mosque_personnel_table.dart';
import 'package:carpets_tasks/core/tables/mosques_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('migrates legacy imam data for every supported database version', () {
    for (var version = 16; version <= 22; version++) {
      final db = sqlite3.openInMemory();
      try {
        db.execute('PRAGMA foreign_keys = ON');
        db.userVersion = version;
        _createLegacyMosques(db);
        db.execute('''
          INSERT INTO ${MosquesTable().tableName}
            (${MosquesTable().id}, ${MosquesTable().imamName},
             ${MosquesTable().imamPhone})
          VALUES (1, '  Legacy imam  ', ' 12345 '), (2, '  ', '')
        ''');

        SqliteService.migrateMosquePersonnel(db);

        final personnelTable = MosquePersonnelTable();
        final personnel = db.select(
          'SELECT * FROM ${personnelTable.tableName}',
        );
        expect(personnel, hasLength(1), reason: 'version $version');
        expect(personnel.single[personnelTable.mosqueId], 1);
        expect(personnel.single[personnelTable.role], 'imam');
        expect(personnel.single[personnelTable.name], 'Legacy imam');
        expect(personnel.single[personnelTable.phone], '12345');
        expect(db.userVersion, version);

        SqliteService.migrateMosquePersonnel(db);
        expect(
          db.select('SELECT * FROM ${personnelTable.tableName}'),
          hasLength(1),
          reason: 'migration should be idempotent for version $version',
        );
      } finally {
        db.close();
      }
    }
  });
}

void _createLegacyMosques(Database db) {
  final table = MosquesTable();
  db.execute('''
    CREATE TABLE ${table.tableName} (
      ${table.id} INTEGER PRIMARY KEY,
      ${table.imamName} TEXT,
      ${table.imamPhone} TEXT,
      ${table.createdAt} TEXT NOT NULL DEFAULT '2026-01-01',
      ${table.updatedAt} TEXT NOT NULL DEFAULT '2026-01-01',
      ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
    )
  ''');
}
