import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _localDataSource;

  SettingsRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, AppSettingsEntity>> getSettings() async {
    try {
      final settings = await _localDataSource.getSettings();
      return Right(settings);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء جلب الإعدادات: \$e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateSettings(
    AppSettingsEntity settings,
  ) async {
    try {
      final model = AppSettingsModel(
        currency: settings.currency,
        theme: settings.theme,
        locale: settings.locale,
        notificationsEnabled: settings.notificationsEnabled,
        isAutoLockEnabled: settings.isAutoLockEnabled,
        autoLockDurationMinutes: settings.autoLockDurationMinutes,
      );
      await _localDataSource.updateSettings(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء حفظ الإعدادات: \$e'));
    }
  }
}
