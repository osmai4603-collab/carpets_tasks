import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/repositories/backup_repository.dart';
import '../datasources/backup_local_data_source.dart';

class BackupRepositoryImpl implements BackupRepository {
  final BackupLocalDataSource _localDataSource;

  BackupRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, String>> backupDatabase() async {
    try {
      final path = await _localDataSource.backupDatabase();
      return Right(path);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء أخذ النسخة الاحتياطية: \$e'));
    }
  }

  @override
  Future<Either<Failure, void>> restoreDatabase(String filePath) async {
    try {
      await _localDataSource.restoreDatabase(filePath);
      return const Right(null);
    } catch (e) {
      return Left(
        DatabaseFailure('حدث خطأ أثناء استعادة النسخة الاحتياطية: \$e'),
      );
    }
  }
}
