import 'package:equatable/equatable.dart';

class AppSettingsEntity extends Equatable {
  final String currency;
  final String theme; // 'light', 'dark', 'system'
  final bool notificationsEnabled;
  final bool isAutoLockEnabled;

  const AppSettingsEntity({
    required this.currency,
    required this.theme,
    required this.notificationsEnabled,
    required this.isAutoLockEnabled,
  });

  @override
  List<Object?> get props => [
        currency,
        theme,
        notificationsEnabled,
        isAutoLockEnabled,
      ];
}
