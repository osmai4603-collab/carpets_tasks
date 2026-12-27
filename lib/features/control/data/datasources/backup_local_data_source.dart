abstract class BackupLocalDataSource {
  Future<String> backupDatabase();
  Future<void> restoreDatabase(String filePath);
}
