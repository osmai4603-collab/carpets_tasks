import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/backup_repository.dart';

class RestoreDatabaseUseCase {
  final BackupRepository _repository;

  const RestoreDatabaseUseCase(this._repository);

  Future<Either<Failure, void>> call(
    String filePath, {
    String? password,
  }) async {
    return await _repository.restoreDatabase(filePath, password: password);
  }
}
