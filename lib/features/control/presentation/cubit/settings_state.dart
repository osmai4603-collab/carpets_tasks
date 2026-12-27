part of 'settings_cubit.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final AppSettingsEntity settings;

  const SettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SettingsUpdated extends SettingsState {
  final String message;

  const SettingsUpdated(this.message);

  @override
  List<Object?> get props => [message];
}

class BackupInProgress extends SettingsState {}

class BackupSuccess extends SettingsState {
  final String filePath;

  const BackupSuccess(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class RestoreInProgress extends SettingsState {}

class RestoreSuccess extends SettingsState {}
