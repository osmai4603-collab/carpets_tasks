import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';

abstract class BackupRepository {
  Future<Either<Failure, String>> backupDatabase();
  Future<Either<Failure, void>> restoreDatabase(String filePath);
}
