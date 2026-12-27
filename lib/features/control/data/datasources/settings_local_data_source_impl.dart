import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings_model.dart';
import 'settings_local_data_source.dart';

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences _sharedPreferences;
  static const String _settingsKey = 'app_settings';

  SettingsLocalDataSourceImpl(this._sharedPreferences);

  @override
  Future<AppSettingsModel> getSettings() async {
    final settingsString = _sharedPreferences.getString(_settingsKey);
    if (settingsString != null) {
      final Map<String, dynamic> json = jsonDecode(settingsString);
      return AppSettingsModel.fromJson(json);
    } else {
      // Return default settings
      return const AppSettingsModel(
        currency: 'SAR',
        theme: 'system',
        notificationsEnabled: true,
        isAutoLockEnabled: false,
      );
    }
  }

  @override
  Future<void> updateSettings(AppSettingsModel settings) async {
    final settingsString = jsonEncode(settings.toJson());
    await _sharedPreferences.setString(_settingsKey, settingsString);
  }
}
