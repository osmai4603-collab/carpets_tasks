import 'package:carpets_tasks/features/control/domain/entities/app_settings_entity.dart';

class AppSettingsModel extends AppSettingsEntity {
  const AppSettingsModel({
    required super.currency,
    required super.theme,
    required super.notificationsEnabled,
    required super.isAutoLockEnabled,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      currency: json['currency'] as String? ?? 'SAR',
      theme: json['theme'] as String? ?? 'system',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      isAutoLockEnabled: json['isAutoLockEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currency': currency,
      'theme': theme,
      'notificationsEnabled': notificationsEnabled,
      'isAutoLockEnabled': isAutoLockEnabled,
    };
  }
}
