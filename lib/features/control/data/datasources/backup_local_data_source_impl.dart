import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import '../../../../core/database/sqlite_service.dart';
import 'backup_local_data_source.dart';

class BackupLocalDataSourceImpl implements BackupLocalDataSource {
  final SqliteService _sqliteService;

  BackupLocalDataSourceImpl(this._sqliteService);

  @override
  Future<String> backupDatabase() async {
    final dbPath = await _sqliteService.getDatabasePath();
    final dbFile = File(dbPath);
    if (!await dbFile.exists()) {
      throw Exception('Database file not found');
    }

    final directory = await getApplicationDocumentsDirectory();
    final source = await _sqliteService.database;
    return _writeBackup(source, directory.path, 'carpets_backup');
  }

  @override
  Future<void> restoreDatabase(String filePath) async {
    final backupFile = File(filePath);
    if (!await backupFile.exists()) {
      throw Exception('Backup file not found');
    }

    await _sqliteService.validateDatabaseFile(filePath);

    final currentDatabase = await _sqliteService.database;
    final databasePath = await _sqliteService.getDatabasePath();
    final databaseDirectory = dirname(databasePath);
    final safetyBackupPath = await _writeBackup(
      currentDatabase,
      databaseDirectory,
      'carpets_safety',
    );

    final stagedPath =
        '$databasePath.restore_${DateTime.now().microsecondsSinceEpoch}';
    try {
      await _stageDatabase(filePath, stagedPath);
      await _sqliteService.validateDatabaseFile(stagedPath);
      await _sqliteService.replaceDatabaseAtomically(stagedPath);
    } catch (error) {
      throw StateError(
        'Restore failed; the safety backup is retained at '
        '$safetyBackupPath. $error',
      );
    } finally {
      final stagedFile = File(stagedPath);
      if (await stagedFile.exists()) {
        try {
          await stagedFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _stageDatabase(String sourcePath, String stagedPath) async {
    Database? source;
    Database? destination;
    try {
      source = sqlite3.open(sourcePath, mode: OpenMode.readOnly);
      destination = sqlite3.open(stagedPath);
      await source.backup(destination).drain();
    } finally {
      destination?.dispose();
      source?.dispose();
    }
  }

  Future<String> _writeBackup(
    Database source,
    String directoryPath,
    String prefix,
  ) async {
    final now = DateTime.now();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final timestamp =
        '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)}_'
        '${twoDigits(now.hour)}-${twoDigits(now.minute)}-${twoDigits(now.second)}';
    final backupPath = join(
      directoryPath,
      '${prefix}_${timestamp}_${now.microsecondsSinceEpoch}.db',
    );

    final destination = sqlite3.open(backupPath);
    try {
      try {
        await source.backup(destination).drain();
      } finally {
        destination.dispose();
      }
    } catch (_) {
      final partialBackup = File(backupPath);
      if (await partialBackup.exists()) {
        await partialBackup.delete();
      }
      rethrow;
    }

    try {
      await _sqliteService.validateDatabaseFile(backupPath);
    } catch (_) {
      final partialBackup = File(backupPath);
      if (await partialBackup.exists()) {
        await partialBackup.delete();
      }
      rethrow;
    }
    return backupPath;
  }
}
