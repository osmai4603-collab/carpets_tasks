import '../../../core/constants/app_prefs.dart';
import '../../../core/utils/prefs_service.dart';
import 'local_password_verifier.dart';

class AuthLocalService {
  const AuthLocalService();

  bool get isConfigured => hasPassword;

  bool get hasPassword {
    final record = PrefsService.appPassword;
    if (record == null) {
      return false;
    }
    // A JSON record is needed; legacy/plaintext values are never accepted.
    return record.trim().startsWith('{');
  }

  Future<bool> setupPassword(String password) async {
    if (password.isEmpty || hasPassword) {
      return false;
    }
    final saved = await PrefsService.setAppPasswordVerifier(
      LocalPasswordVerifier.create(password),
    );
    if (!saved) {
      return false;
    }
    await PrefsService.setBool(AppPrefs.isFirstRun, false);
    return true;
  }

  bool verifyPassword(String password) {
    final record = PrefsService.appPassword;
    return record != null &&
        LocalPasswordVerifier.verify(password, record);
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (newPassword.isEmpty || !verifyPassword(oldPassword)) {
      return false;
    }

    final record = LocalPasswordVerifier.create(newPassword);
    final saved = await PrefsService.setAppPasswordVerifier(record);
    if (!saved) {
      return false;
    }
    await PrefsService.setBool(AppPrefs.isFirstRun, false);
    return true;
  }

  /// Local reset intentionally removes only the app-lock verifier.
  /// It never clears the SQLite database or backup/restore state.
  Future<void> resetPassword() async {
    await PrefsService.remove(AppPrefs.appPassword);
    await PrefsService.setBool(AppPrefs.isFirstRun, true);
  }
}
