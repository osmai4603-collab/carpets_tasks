import 'package:carpets_tasks/app.dart';
import 'package:carpets_tasks/core/constants/app_prefs.dart';
import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/features/control/data/datasources/settings_local_data_source_impl.dart';
import 'package:carpets_tasks/features/control/data/models/app_settings_model.dart';
import 'package:carpets_tasks/features/control/domain/entities/app_settings_entity.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  test('approved YER and Arabic defaults are applied', () async {
    final controller = AppSettingsController();

    expect(controller.currency, 'YER');
    expect(controller.themeMode, ThemeMode.system);
    expect(controller.locale.languageCode, 'ar');
    expect(controller.isAutoLockEnabled, false);
  });

  test('live theme and locale changes update the app controller', () async {
    final controller = AppSettingsController();

    controller.apply(
      const AppSettingsEntity(
        currency: 'YER',
        theme: 'dark',
        locale: 'en',
        notificationsEnabled: true,
        isAutoLockEnabled: true,
        autoLockDurationMinutes: 15,
      ),
    );

    expect(controller.themeMode, ThemeMode.dark);
    expect(controller.locale.languageCode, 'en');
    expect(controller.currency, 'YER');
    expect(controller.isAutoLockEnabled, true);
    expect(controller.autoLockDurationMinutes, 15);
  });

  testWidgets('live changes update MaterialApp theme and localized UI', (
    tester,
  ) async {
    final controller = AppSettingsController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AnimatedBuilder(
        animation: controller,
        builder: (context, _) => MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: controller.themeMode,
          locale: controller.locale,
          localizationsDelegates: AppLocale.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          home: Builder(
            builder: (context) => Text(
              '${AppLocalizations.of(context).settingsTitle}|'
              '${Theme.of(context).brightness.name}',
            ),
          ),
        ),
      ),
    );

    expect(find.text('الإعدادات|light'), findsOneWidget);

    controller.apply(
      const AppSettingsEntity(
        currency: 'YER',
        theme: 'dark',
        locale: 'en',
        notificationsEnabled: true,
        isAutoLockEnabled: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings|dark'), findsOneWidget);
  });

  test('theme, locale, currency and lock settings survive restart', () async {
    final preferences = await SharedPreferences.getInstance();
    final settingsDataSource = SettingsLocalDataSourceImpl(preferences);
    await settingsDataSource.updateSettings(
      const AppSettingsModel(
        currency: 'YER',
        theme: 'dark',
        locale: 'en',
        notificationsEnabled: true,
        isAutoLockEnabled: true,
        autoLockDurationMinutes: 15,
      ),
    );
    await PrefsService.init();

    final restarted = AppSettingsController();

    expect(restarted.currency, 'YER');
    expect(restarted.themeMode, ThemeMode.dark);
    expect(restarted.locale.languageCode, 'en');
    expect(restarted.isAutoLockEnabled, true);
    expect(restarted.autoLockDurationMinutes, 15);
  });

  test(
    'legacy duration preference is retained when settings are first loaded',
    () async {
      await PrefsService.setInt(AppPrefs.autoLockDuration, 15);

      final controller = AppSettingsController();

      expect(controller.autoLockDurationMinutes, 15);
    },
  );
}
