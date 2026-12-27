import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/control/data/datasources/backup_local_data_source_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory scratch;
  late SqliteService sqliteService;
  late BackupLocalDataSourceImpl dataSource;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.restore_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    await scratch.create();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });

    sqliteService = SqliteService();
    await sqliteService.close();
    final database = await sqliteService.database;
    database.execute(
      'CREATE TABLE restore_probe (id INTEGER PRIMARY KEY, value TEXT NOT NULL)',
    );
    database.execute(
      "INSERT INTO restore_probe(id, value) VALUES (1, 'original')",
    );
    dataSource = BackupLocalDataSourceImpl(sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await scratch.exists()) {
      await scratch.delete(recursive: true);
    }
  });

  Future<String> makeDatabaseCopy(String filename) async {
    final source = await sqliteService.database;
    final targetPath = path.join(scratch.path, filename);
    final target = sqlite3.open(targetPath);
    await source.backup(target).drain();
    target.dispose();
    return targetPath;
  }

  test(
    'restores a compatible database and retains a recoverable safety copy',
    () async {
      final pickedPath = await makeDatabaseCopy('picked.db');
      final picked = sqlite3.open(pickedPath);
      picked.execute(
        "UPDATE restore_probe SET value = 'restored' WHERE id = 1",
      );
      picked.dispose();

      await dataSource.restoreDatabase(pickedPath);

      final restored = await sqliteService.database;
      expect(
        restored.select('SELECT value FROM restore_probe').first['value'],
        'restored',
      );
      final safetyCopies = scratch
          .listSync()
          .whereType<File>()
          .where(
            (file) => path.basename(file.path).startsWith('carpets_safety_'),
          )
          .toList();
      expect(safetyCopies, hasLength(1));

      final safetyDatabase = sqlite3.open(
        safetyCopies.single.path,
        mode: OpenMode.readOnly,
      );
      expect(
        safetyDatabase.select('SELECT value FROM restore_probe').first['value'],
        'original',
      );
      safetyDatabase.dispose();

      await dataSource.restoreDatabase(safetyCopies.single.path);
      expect(
        (await sqliteService.database)
            .select('SELECT value FROM restore_probe')
            .first['value'],
        'original',
      );
    },
  );

  test('rejects a corrupt file without changing the active database', () async {
    final corruptPath = path.join(scratch.path, 'corrupt.db');
    await File(corruptPath).writeAsString('not a SQLite database');

    await expectLater(
      dataSource.restoreDatabase(corruptPath),
      throwsA(isA<FormatException>()),
    );
    expect(
      (await sqliteService.database)
          .select('SELECT value FROM restore_probe')
          .first['value'],
      'original',
    );
    expect(
      scratch.listSync().whereType<File>().where(
        (file) => path.basename(file.path).startsWith('carpets_safety_'),
      ),
      isEmpty,
    );
  });

  test(
    'rejects an incompatible database without changing active data',
    () async {
      final incompatiblePath = path.join(scratch.path, 'incompatible.db');
      final incompatible = sqlite3.open(incompatiblePath);
      incompatible.execute('CREATE TABLE unrelated (id INTEGER PRIMARY KEY)');
      incompatible.userVersion = 14;
      incompatible.dispose();

      await expectLater(
        dataSource.restoreDatabase(incompatiblePath),
        throwsA(isA<FormatException>()),
      );
      expect(
        (await sqliteService.database)
            .select('SELECT value FROM restore_probe')
            .first['value'],
        'original',
      );
    },
  );

  test('rejects an unavailable file without changing active data', () async {
    final missingPath = path.join(scratch.path, 'missing.db');

    await expectLater(
      dataSource.restoreDatabase(missingPath),
      throwsA(isA<Exception>()),
    );
    expect(
      (await sqliteService.database)
          .select('SELECT value FROM restore_probe')
          .first['value'],
      'original',
    );
  });

  test(
    'rolls the active database back if reopened replacement fails',
    () async {
      final stagedPath = await makeDatabaseCopy('staged.db');
      final staged = sqlite3.open(stagedPath);
      staged.execute(
        "UPDATE restore_probe SET value = 'replacement' WHERE id = 1",
      );
      staged.dispose();

      await expectLater(
        sqliteService.replaceDatabaseAtomically(
          stagedPath,
          verifyReplacement: (_) async {
            throw StateError('simulated reopen verification failure');
          },
        ),
        throwsA(isA<StateError>()),
      );

      final restoredOriginal = await sqliteService.database;
      expect(
        restoredOriginal
            .select('SELECT value FROM restore_probe')
            .first['value'],
        'original',
      );
      expect(
        await File(await sqliteService.getDatabasePath()).exists(),
        isTrue,
      );
    },
  );
}
