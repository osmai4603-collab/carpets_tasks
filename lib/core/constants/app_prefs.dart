sealed class AppPrefs {
  const AppPrefs._();

  // Stores a JSON-encoded, versioned PBKDF2-SHA256 verifier. It never stores
  // the password or a reversible credential.
  static const String appPassword = 'app_password';
  static const String isFirstRun = 'is_first_run';
  static const String themeMode = 'theme_mode';
  static const String autoLockDuration = 'auto_lock_duration';
  static const String locale = 'locale';
  static const String defaultCurrency = 'default_currency';
}
