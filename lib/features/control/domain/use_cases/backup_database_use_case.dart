import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/backup_repository.dart';

class BackupDatabaseUseCase {
  final BackupRepository _repository;

  const BackupDatabaseUseCase(this._repository);

  Future<Either<Failure, String>> call({required String password}) async {
    return await _repository.backupDatabase(password: password);
  }
}
