import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/app_settings_entity.dart';

abstract class SettingsRepository {
  Future<Either<Failure, AppSettingsEntity>> getSettings();
  Future<Either<Failure, void>> updateSettings(AppSettingsEntity settings);
}
