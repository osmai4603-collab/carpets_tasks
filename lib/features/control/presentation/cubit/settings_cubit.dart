import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_settings_entity.dart';
import '../../domain/use_cases/backup_database_use_case.dart';
import '../../domain/use_cases/get_settings_use_case.dart';
import '../../domain/use_cases/restore_database_use_case.dart';
import '../../domain/use_cases/update_settings_use_case.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final GetSettingsUseCase _getSettingsUseCase;
  final UpdateSettingsUseCase _updateSettingsUseCase;
  final BackupDatabaseUseCase _backupDatabaseUseCase;
  final RestoreDatabaseUseCase _restoreDatabaseUseCase;

  SettingsCubit({
    required GetSettingsUseCase getSettingsUseCase,
    required UpdateSettingsUseCase updateSettingsUseCase,
    required BackupDatabaseUseCase backupDatabaseUseCase,
    required RestoreDatabaseUseCase restoreDatabaseUseCase,
  }) : _getSettingsUseCase = getSettingsUseCase,
       _updateSettingsUseCase = updateSettingsUseCase,
       _backupDatabaseUseCase = backupDatabaseUseCase,
       _restoreDatabaseUseCase = restoreDatabaseUseCase,
       super(SettingsInitial());

  Future<void> loadSettings() async {
    emit(SettingsLoading());
    final result = await _getSettingsUseCase();
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (settings) => emit(SettingsLoaded(settings)),
    );
  }

  Future<void> updateSettings(AppSettingsEntity settings) async {
    emit(SettingsLoading());
    final result = await _updateSettingsUseCase(settings);
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (_) => emit(SettingsLoaded(settings)),
    );
  }

  Future<void> backupDatabase({required String password}) async {
    emit(BackupInProgress());
    final result = await _backupDatabaseUseCase(password: password);
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (filePath) => emit(BackupSuccess(filePath)),
    );
  }

  Future<void> restoreDatabase(String filePath, {String? password}) async {
    emit(RestoreInProgress());
    final result = await _restoreDatabaseUseCase(filePath, password: password);
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (_) => emit(RestoreSuccess()),
    );
  }
}
