import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/app_settings_entity.dart';
import '../repositories/settings_repository.dart';

class UpdateSettingsUseCase {
  final SettingsRepository _repository;

  const UpdateSettingsUseCase(this._repository);

  Future<Either<Failure, void>> call(AppSettingsEntity settings) async {
    return await _repository.updateSettings(settings);
  }
}
