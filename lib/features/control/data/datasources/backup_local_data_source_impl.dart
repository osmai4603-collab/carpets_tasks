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
    final now = DateTime.now();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final timestamp =
        '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)}_'
        '${twoDigits(now.hour)}-${twoDigits(now.minute)}-${twoDigits(now.second)}';
    final backupPath = join(
      directory.path,
      'carpets_backup_${timestamp}_${now.millisecondsSinceEpoch}.db',
    );

    final source = await _sqliteService.database;
    final destination = sqlite3.open(backupPath);
    try {
      await source.backup(destination).drain();
    } catch (_) {
      final partialBackup = File(backupPath);
      if (await partialBackup.exists()) {
        await partialBackup.delete();
      }
      rethrow;
    } finally {
      destination.close();
    }

    final verification = sqlite3.open(backupPath, mode: OpenMode.readOnly);
    try {
      final result = verification.select('PRAGMA integrity_check');
      if (result.isEmpty ||
          result.first.values.first?.toString().toLowerCase() != 'ok') {
        throw Exception('SQLite integrity check failed');
      }
    } catch (_) {
      await File(backupPath).delete();
      rethrow;
    } finally {
      verification.close();
    }

    return backupPath;
  }

  @override
  Future<void> restoreDatabase(String filePath) async {
    final backupFile = File(filePath);
    if (!await backupFile.exists()) {
      throw Exception('Backup file not found');
    }

    // Close existing connection to safely restore
    await _sqliteService.close();

    final dbPath = await _sqliteService.getDatabasePath();

    // Copy the backup to the original location
    await backupFile.copy(dbPath);

    // Re-initialize the database connection
    await _sqliteService.database;
  }
}
