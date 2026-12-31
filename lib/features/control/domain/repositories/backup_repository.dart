import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';

abstract class BackupRepository {
  Future<Either<Failure, String>> backupDatabase({required String password});
  Future<Either<Failure, void>> restoreDatabase(
    String filePath, {
    String? password,
  });
}
