import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('media storage migration preserves rows and adds capture columns', () {
    final database = sqlite3.openInMemory();
    addTearDown(database.close);
    database.execute('CREATE TABLE mission_tasks (id INTEGER PRIMARY KEY)');
    database.execute('''
      CREATE TABLE media (
        id INTEGER PRIMARY KEY,
        mosque_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        file_path TEXT NOT NULL,
        caption TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL DEFAULT '',
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
    database.execute(
      "INSERT INTO media (id, mosque_id, type, file_path) "
      "VALUES (1, 4, 'image', '/app/media/original.jpg')",
    );

    SqliteService.migrateMediaStorage(database);

    final columns = {
      for (final row in database.select('PRAGMA table_info("media")'))
        row['name'] as String,
    };
    expect(columns, containsAll(['original_file_path', 'mission_task_id']));
    expect(columns, contains('capture_token'));
    expect(
      database
          .select('SELECT file_path FROM media WHERE id = 1')
          .single['file_path'],
      '/app/media/original.jpg',
    );

    database.execute(
      "INSERT INTO media (mosque_id, type, file_path, capture_token) "
      "VALUES (4, 'image', '/app/media/one.jpg', 'capture_token')",
    );
    expect(
      () => database.execute(
        "INSERT INTO media (mosque_id, type, file_path, capture_token) "
        "VALUES (4, 'image', '/app/media/two.jpg', 'capture_token')",
      ),
      throwsA(isA<SqliteException>()),
    );
  });
}
