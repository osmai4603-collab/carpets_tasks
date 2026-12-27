import 'package:equatable/equatable.dart';

class AppSettingsEntity extends Equatable {
  final String currency;
  final String theme; // 'light', 'dark', 'system'
  final String locale; // 'ar', 'en'
  final bool notificationsEnabled;
  final bool isAutoLockEnabled;
  final int autoLockDurationMinutes;

  const AppSettingsEntity({
    required this.currency,
    required this.theme,
    this.locale = 'ar',
    required this.notificationsEnabled,
    required this.isAutoLockEnabled,
    this.autoLockDurationMinutes = 5,
  });

  @override
  List<Object?> get props => [
    currency,
    theme,
    locale,
    notificationsEnabled,
    isAutoLockEnabled,
    autoLockDurationMinutes,
  ];
}
