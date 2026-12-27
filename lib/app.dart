import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:carpets_tasks/core/theme/app_theme.dart';
import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/constants/app_prefs.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/features/auth/presentation/pages/auth_gate.dart';
import 'package:carpets_tasks/features/control/domain/entities/app_settings_entity.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/dashboard_page.dart';

class AppSettingsController extends ChangeNotifier {
  AppSettingsController() {
    load();
  }

  ThemeMode themeMode = ThemeMode.system;
  Locale locale = AppLocale.defaultLocale;
  String currency = 'YER';
  bool notificationsEnabled = true;
  bool isAutoLockEnabled = false;
  int autoLockDurationMinutes = 5;

  void load() {
    final raw = PrefsService.getString('app_settings');
    if (raw != null) {
      try {
        final json = jsonDecode(raw);
        if (json is! Map<String, dynamic>) {
          throw const FormatException('App settings must be a JSON object');
        }
        currency = (json['currency'] as String?) == 'SAR'
            ? 'YER'
            : (json['currency'] as String? ?? 'YER');
        themeMode = _themeModeFromString(json['theme'] as String?);
        locale = (json['locale'] as String?) == 'en'
            ? AppLocale.en
            : AppLocale.ar;
        notificationsEnabled = json['notificationsEnabled'] as bool? ?? true;
        isAutoLockEnabled = json['isAutoLockEnabled'] as bool? ?? false;
        autoLockDurationMinutes = _autoLockDurationFrom(
          json['autoLockDurationMinutes'] as int? ??
              PrefsService.getInt(AppPrefs.autoLockDuration),
        );
        return;
      } on FormatException catch (error, stackTrace) {
        _reportSettingsLoadError(error, stackTrace);
      } on TypeError catch (error, stackTrace) {
        _reportSettingsLoadError(error, stackTrace);
      }
    }
    autoLockDurationMinutes = _autoLockDurationFrom(
      PrefsService.getInt(AppPrefs.autoLockDuration),
    );
  }

  int _autoLockDurationFrom(int? minutes) => minutes == 15 ? 15 : 5;

  void _reportSettingsLoadError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'app settings',
        context: ErrorDescription('while loading persisted settings'),
      ),
    );
  }

  ThemeMode _themeModeFromString(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void apply(AppSettingsEntity settings) {
    currency = settings.currency == 'SAR' ? 'YER' : settings.currency;
    themeMode = _themeModeFromString(settings.theme);
    locale = settings.locale == 'en' ? AppLocale.en : AppLocale.ar;
    notificationsEnabled = settings.notificationsEnabled;
    isAutoLockEnabled = settings.isAutoLockEnabled;
    autoLockDurationMinutes = _autoLockDurationFrom(
      settings.autoLockDurationMinutes,
    );
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettingsController> {
  const AppSettingsScope({
    super.key,
    required AppSettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppSettingsController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(scope != null, 'AppSettingsScope is required above SettingsPage');
    return scope!.notifier!;
  }
}

class CarpetsApp extends StatefulWidget {
  const CarpetsApp({super.key});

  @override
  State<CarpetsApp> createState() => _CarpetsAppState();
}

class _CarpetsAppState extends State<CarpetsApp> {
  late final AppSettingsController _settings;

  @override
  void initState() {
    super.initState();
    _settings = AppSettingsController();
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        return AppSettingsScope(
          controller: _settings,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'إدارة سجاد المساجد',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _settings.themeMode,
            localizationsDelegates: AppLocale.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            locale: _settings.locale,
            home: AuthGate(
              settingsListenable: _settings,
              child: const DashboardPage(),
            ),
          ),
        );
      },
    );
  }
}
