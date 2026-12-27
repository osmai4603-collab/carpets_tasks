import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_prefs.dart';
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
      final settings = AppSettingsModel.fromJson(
        json,
        fallbackAutoLockDurationMinutes: _sharedPreferences.getInt(
          AppPrefs.autoLockDuration,
        ),
      );
      await _saveAutoLockDuration(settings.autoLockDurationMinutes);
      return settings;
    } else {
      final settings = AppSettingsModel(
        currency: 'YER',
        theme: 'system',
        locale: 'ar',
        notificationsEnabled: true,
        isAutoLockEnabled: false,
        autoLockDurationMinutes:
            _sharedPreferences.getInt(AppPrefs.autoLockDuration) == 15 ? 15 : 5,
      );
      await _saveAutoLockDuration(settings.autoLockDurationMinutes);
      return settings;
    }
  }

  @override
  Future<void> updateSettings(AppSettingsModel settings) async {
    final duration = settings.autoLockDurationMinutes == 15 ? 15 : 5;
    final settingsString = jsonEncode({
      ...settings.toJson(),
      'autoLockDurationMinutes': duration,
    });
    if (!await _sharedPreferences.setString(_settingsKey, settingsString)) {
      throw StateError('Failed to persist app settings');
    }
    await _saveAutoLockDuration(duration);
  }

  Future<void> _saveAutoLockDuration(int minutes) async {
    if (!await _sharedPreferences.setInt(AppPrefs.autoLockDuration, minutes)) {
      throw StateError('Failed to persist auto-lock duration');
    }
  }
}
