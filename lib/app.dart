import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:carpets_tasks/core/theme/app_theme.dart';
import 'package:carpets_tasks/core/routing/app_route_keys.dart';
import 'package:carpets_tasks/core/routing/app_router.dart';
import 'package:carpets_tasks/core/currency/currency_info.dart';
import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/constants/app_prefs.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/features/auth/presentation/pages/auth_gate.dart';
import 'package:carpets_tasks/features/control/domain/entities/app_settings_entity.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/dashboard_page.dart';
import 'package:carpets_tasks/features/control/data/services/notification_generation_service.dart';
import 'package:carpets_tasks/init_dependencies.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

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
        final savedCurrency = json['currency'] as String? ?? 'YER';
        currency = supportedCurrencies.any((item) => item.code == savedCurrency)
            ? savedCurrency
            : 'YER';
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
    currency = supportedCurrencies.any((item) => item.code == settings.currency)
        ? settings.currency
        : 'YER';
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

class _CarpetsAppState extends State<CarpetsApp> with WidgetsBindingObserver {
  late final AppSettingsController _settings;
  Timer? _dailyRefreshTimer;
  bool? _lastNotificationsEnabled;

  @override
  void initState() {
    super.initState();
    _settings = AppSettingsController();
    _lastNotificationsEnabled = _settings.notificationsEnabled;
    _settings.addListener(_onSettingsChanged);
    WidgetsBinding.instance.addObserver(this);
    _scheduleDailyRefresh();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_refreshNotifications(requestPermission: true));
      }
    });
  }

  @override
  void dispose() {
    _dailyRefreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_onSettingsChanged);
    _settings.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshNotifications());
      _scheduleDailyRefresh();
    }
  }

  void _onSettingsChanged() {
    final shouldRequestPermission =
        _settings.notificationsEnabled && _lastNotificationsEnabled == false;
    unawaited(
      _refreshNotifications(requestPermission: shouldRequestPermission),
    );
  }

  Future<void> _refreshNotifications({bool requestPermission = false}) async {
    _lastNotificationsEnabled = _settings.notificationsEnabled;
    try {
      final localization = await AppLocalizations.delegate.load(
        _settings.locale,
      );
      await sl<NotificationGenerationService>().refresh(
        localization: localization,
        notificationsEnabled: _settings.notificationsEnabled,
        requestPermission: requestPermission && _settings.notificationsEnabled,
      );
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'local notification generation',
          context: ErrorDescription('while refreshing local reminders'),
        ),
      );
    }
  }

  void _scheduleDailyRefresh() {
    _dailyRefreshTimer?.cancel();
    final now = DateTime.now();
    var nextRefresh = DateTime(now.year, now.month, now.day, 9);
    if (!nextRefresh.isAfter(now)) {
      nextRefresh = nextRefresh.add(const Duration(days: 1));
    }
    _dailyRefreshTimer = Timer(nextRefresh.difference(now), () {
      unawaited(_refreshNotifications());
      _scheduleDailyRefresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        return AppSettingsScope(
          controller: _settings,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _settings.themeMode,
            localizationsDelegates: AppLocale.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            locale: _settings.locale,
            initialRoute: AppRouteKeys.root,
            routes: {
              AppRouteKeys.root: (_) => AuthGate(
                settingsListenable: _settings,
                child: const DashboardPage(),
              ),
            },
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        );
      },
    );
  }
}
