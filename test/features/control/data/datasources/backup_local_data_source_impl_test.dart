import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/control/data/datasources/backup_local_data_source_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  const password = 'secure-test-passphrase-2027';
  late Directory scratch;
  late Directory mediaDirectory;
  late SqliteService sqliteService;
  late BackupLocalDataSourceImpl dataSource;
  late String originalPath;
  late String derivativePath;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('backup_archive_test_');
    mediaDirectory = Directory(path.join(scratch.path, 'media'));
    await mediaDirectory.create(recursive: true);
    originalPath = path.join(mediaDirectory.path, 'original.jpg');
    derivativePath = path.join(mediaDirectory.path, 'watermarked.png');
    await File(originalPath).writeAsBytes([1, 2, 3, 4]);
    await File(derivativePath).writeAsBytes([5, 6, 7, 8]);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory' ||
              call.method == 'getTemporaryDirectory') {
            return scratch.path;
          }
          return null;
        });

    sqliteService = SqliteService();
    await sqliteService.close();
    final database = await sqliteService.database;
    database.execute(
      'CREATE TABLE backup_test (id INTEGER PRIMARY KEY, value TEXT NOT NULL)',
    );
    database.execute(
      "INSERT INTO backup_test(id, value) VALUES (1, 'preserved')",
    );
    database.execute('''
      INSERT INTO mosques (id, name, city, district, imam_name, imam_phone)
      VALUES (1, 'Mosque', 'City', 'District', 'Imam', '123')
    ''');
    database.execute(
      '''
      INSERT INTO media (id, mosque_id, type, file_path, original_file_path, caption)
      VALUES (11, 1, 'image', ?, ?, 'test')
      ''',
      [derivativePath, originalPath],
    );
    dataSource = BackupLocalDataSourceImpl(sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await scratch.exists()) await scratch.delete(recursive: true);
  });

  test(
    'exports and restores an encrypted DB and media ZIP with manifest',
    () async {
      final backupPath = await dataSource.backupDatabase(password: password);
      expect(backupPath, endsWith('.zip'));
      expect(await File(backupPath).exists(), isTrue);

      final archive = ZipDecoder().decodeBytes(
        await File(backupPath).readAsBytes(),
        password: password,
        verify: true,
      );
      final names = archive.files.map((entry) => entry.name).toSet();
      expect(names, contains('manifest.json'));
      expect(names, contains('database/carpets_tasks.db'));
      expect(names.where((name) => name.startsWith('media/')), hasLength(2));
      final manifestEntry = archive.files.singleWhere(
        (entry) => entry.name == 'manifest.json',
      );
      final manifest = jsonDecode(utf8.decode(manifestEntry.content)) as Map;
      expect(manifest['version'], 1);
      expect(manifest['mediaReferences'], hasLength(2));

      final database = await sqliteService.database;
      database.execute("UPDATE backup_test SET value = 'changed' WHERE id = 1");
      await File(originalPath).writeAsBytes([9, 9, 9]);
      await File(derivativePath).writeAsBytes([8, 8, 8]);

      await dataSource.restoreDatabase(backupPath, password: password);

      final restored = await sqliteService.database;
      expect(
        restored.select('SELECT value FROM backup_test').single['value'],
        'preserved',
      );
      final restoredMedia = restored
          .select(
            'SELECT file_path, original_file_path FROM media WHERE id = 11',
          )
          .single;
      final restoredDerivative = File(restoredMedia['file_path'] as String);
      final restoredOriginal = File(
        restoredMedia['original_file_path'] as String,
      );
      expect(await restoredDerivative.readAsBytes(), [5, 6, 7, 8]);
      expect(await restoredOriginal.readAsBytes(), [1, 2, 3, 4]);

      final safetyArchives = scratch
          .listSync()
          .whereType<File>()
          .where(
            (file) => path.basename(file.path).startsWith('carpets_safety_'),
          )
          .toList();
      expect(safetyArchives, hasLength(1));
      expect(safetyArchives.single.path, endsWith('.zip'));
    },
  );

  test('rejects a wrong password without changing active data', () async {
    final backupPath = await dataSource.backupDatabase(password: password);
    final database = await sqliteService.database;
    database.execute("UPDATE backup_test SET value = 'current' WHERE id = 1");

    await expectLater(
      dataSource.restoreDatabase(
        backupPath,
        password: 'wrong-password-for-test',
      ),
      throwsA(isA<FormatException>()),
    );
    expect(
      (await sqliteService.database)
          .select('SELECT value FROM backup_test')
          .single['value'],
      'current',
    );
    expect(
      scratch.listSync().whereType<File>().where(
        (file) => path.basename(file.path).startsWith('carpets_safety_'),
      ),
      isEmpty,
    );
  });

  test('rejects a corrupt archive without changing active data', () async {
    final backupPath = await dataSource.backupDatabase(password: password);
    final database = await sqliteService.database;
    database.execute("UPDATE backup_test SET value = 'current' WHERE id = 1");
    await File(backupPath).writeAsBytes([0, 1, 2, 3], flush: true);

    await expectLater(
      dataSource.restoreDatabase(backupPath, password: password),
      throwsA(isA<FormatException>()),
    );
    expect(
      (await sqliteService.database)
          .select('SELECT value FROM backup_test')
          .single['value'],
      'current',
    );
    expect(await File(originalPath).readAsBytes(), [1, 2, 3, 4]);
    expect(await File(derivativePath).readAsBytes(), [5, 6, 7, 8]);
  });

  test(
    'rolls back database and media when restored media references fail validation',
    () async {
      final backupPath = await dataSource.backupDatabase(password: password);
      final sourceArchive = ZipDecoder().decodeBytes(
        await File(backupPath).readAsBytes(),
        password: password,
        verify: true,
      );
      final archiveContents = <String, List<int>>{};
      for (final entry in sourceArchive.files) {
        if (entry.name == 'manifest.json') {
          final manifest =
              jsonDecode(utf8.decode(entry.content)) as Map<String, dynamic>;
          final references = manifest['mediaReferences'] as List<dynamic>;
          final invalidReference = Map<String, dynamic>.from(
            references.first as Map,
          )..['mediaId'] = 999;
          references[0] = invalidReference;
          archiveContents[entry.name] = utf8.encode(jsonEncode(manifest));
        } else {
          archiveContents[entry.name] = List<int>.from(entry.content);
        }
      }

      final invalidArchivePath = path.join(scratch.path, 'invalid_refs.zip');
      final encoder = ZipFileEncoder(password: password);
      encoder.create(invalidArchivePath);
      var index = 0;
      for (final entry in archiveContents.entries) {
        final stagedEntry = File(
          path.join(scratch.path, 'archive_entry_${index++}.bin'),
        );
        await stagedEntry.writeAsBytes(entry.value, flush: true);
        await encoder.addFile(stagedEntry, entry.key);
      }
      await encoder.close();

      final database = await sqliteService.database;
      database.execute("UPDATE backup_test SET value = 'current' WHERE id = 1");
      await File(originalPath).writeAsBytes([9, 9, 9], flush: true);
      await File(derivativePath).writeAsBytes([8, 8, 8], flush: true);

      await expectLater(
        dataSource.restoreDatabase(invalidArchivePath, password: password),
        throwsA(isA<Exception>()),
      );

      final restored = await sqliteService.database;
      expect(
        restored.select('SELECT value FROM backup_test').single['value'],
        'current',
      );
      expect(await File(originalPath).readAsBytes(), [9, 9, 9]);
      expect(await File(derivativePath).readAsBytes(), [8, 8, 8]);
    },
  );

  test('rejects a password shorter than 12 characters', () async {
    await expectLater(
      dataSource.backupDatabase(password: 'short'),
      throwsA(isA<FormatException>()),
    );
  });
}
