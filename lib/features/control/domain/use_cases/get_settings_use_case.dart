import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/app_settings_entity.dart';
import '../repositories/settings_repository.dart';

class GetSettingsUseCase {
  final SettingsRepository _repository;

  const GetSettingsUseCase(this._repository);

  Future<Either<Failure, AppSettingsEntity>> call() async {
    return await _repository.getSettings();
  }
}
