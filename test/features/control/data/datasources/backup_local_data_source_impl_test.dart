import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/control/data/datasources/backup_local_data_source_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('backup creates a timestamped readable SQLite database', () async {
    final scratch = Directory(
      '${Directory.current.path}/.backup_test_${DateTime.now().millisecondsSinceEpoch}',
    );
    await scratch.create();
    final sourcePath = '${scratch.path}/carpets_tasks.db';
    final source = sqlite3.open(sourcePath);
    source.execute(
      'CREATE TABLE backup_test (id INTEGER PRIMARY KEY, value TEXT)',
    );
    source.execute("INSERT INTO backup_test(value) VALUES ('preserved')");
    source.close();

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });

    final sqliteService = SqliteService();
    await sqliteService.close();

    final dataSource = BackupLocalDataSourceImpl(sqliteService);
    final backupPath = await dataSource.backupDatabase();

    expect(backupPath, contains('carpets_backup_'));
    expect(backupPath, endsWith('.db'));
    expect(await File(backupPath).exists(), isTrue);

    final backup = sqlite3.open(backupPath, mode: OpenMode.readOnly);
    final integrity = backup.select('PRAGMA integrity_check');
    final rows = backup.select('SELECT value FROM backup_test');
    expect(integrity.first.values.first, 'ok');
    expect(rows.first.values.first, 'preserved');
    backup.close();
    await sqliteService.close();
    await scratch.delete(recursive: true);
  });
}
