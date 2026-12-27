import 'package:carpets_tasks/features/control/domain/entities/app_settings_entity.dart';

class AppSettingsModel extends AppSettingsEntity {
  const AppSettingsModel({
    required super.currency,
    required super.theme,
    super.locale,
    required super.notificationsEnabled,
    required super.isAutoLockEnabled,
    super.autoLockDurationMinutes,
  });

  factory AppSettingsModel.fromJson(
    Map<String, dynamic> json, {
    int? fallbackAutoLockDurationMinutes,
  }) {
    final storedDuration = json['autoLockDurationMinutes'];
    final duration = storedDuration is int
        ? storedDuration
        : fallbackAutoLockDurationMinutes;

    return AppSettingsModel(
      currency: ((json['currency'] as String?) == 'SAR')
          ? 'YER'
          : (json['currency'] as String? ?? 'YER'),
      theme: json['theme'] as String? ?? 'system',
      locale: (json['locale'] as String?) == 'en' ? 'en' : 'ar',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      isAutoLockEnabled: json['isAutoLockEnabled'] as bool? ?? false,
      autoLockDurationMinutes: duration == 15 ? 15 : 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currency': currency,
      'theme': theme,
      'locale': locale,
      'notificationsEnabled': notificationsEnabled,
      'isAutoLockEnabled': isAutoLockEnabled,
      'autoLockDurationMinutes': autoLockDurationMinutes,
    };
  }
}
