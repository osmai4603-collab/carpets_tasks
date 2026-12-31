abstract class BackupLocalDataSource {
  Future<String> backupDatabase({required String password});
  Future<void> restoreDatabase(String filePath, {String? password});
}
