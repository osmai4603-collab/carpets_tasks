import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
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
    final backupPath = join(directory.path, 'carpets_backup_${DateTime.now().millisecondsSinceEpoch}.db');
    await dbFile.copy(backupPath);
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