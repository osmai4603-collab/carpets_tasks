import 'dart:convert';

import 'package:carpets_tasks/core/constants/app_prefs.dart';
import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/features/auth/data/auth_local_service.dart';
import 'package:carpets_tasks/features/auth/presentation/pages/auth_gate.dart';
import 'package:carpets_tasks/features/control/data/datasources/settings_local_data_source_impl.dart';
import 'package:carpets_tasks/features/control/data/models/app_settings_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  Future<void> configureAppLock({required bool enabled}) async {
    await const AuthLocalService().setupPassword('secure password');
    await PrefsService.setString(
      'app_settings',
      jsonEncode({'isAutoLockEnabled': enabled}),
    );
  }

  Future<void> unlock(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, 'secure password');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
  }

  Future<void> backgroundAndResume(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets('launch requires unlock even when automatic lock is disabled', (
    tester,
  ) async {
    await configureAppLock(enabled: false);
    await tester.pumpWidget(
      _localizedApp(home: const AuthGate(child: Text('dashboard'))),
    );

    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);

    await unlock(tester);
    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('enabled automatic lock locks after the idle timeout', (
    tester,
  ) async {
    await configureAppLock(enabled: true);
    await tester.pumpWidget(
      _localizedApp(
        home: const AuthGate(
          idleTimeout: Duration(seconds: 10),
          child: Text('dashboard'),
        ),
      ),
    );
    await unlock(tester);

    await tester.pump(const Duration(seconds: 10));

    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets('automatic lock uses the configured duration preference', (
    tester,
  ) async {
    await configureAppLock(enabled: true);
    await PrefsService.setInt(AppPrefs.autoLockDuration, 1);
    await tester.pumpWidget(
      _localizedApp(home: const AuthGate(child: Text('dashboard'))),
    );
    await unlock(tester);

    await tester.pump(const Duration(seconds: 59));
    expect(find.text('dashboard'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets('settings-selected 15-minute duration controls idle lock', (
    tester,
  ) async {
    await configureAppLock(enabled: true);
    final preferences = await SharedPreferences.getInstance();
    final settingsDataSource = SettingsLocalDataSourceImpl(preferences);
    await settingsDataSource.updateSettings(
      const AppSettingsModel(
        currency: 'YER',
        theme: 'system',
        notificationsEnabled: true,
        isAutoLockEnabled: true,
        autoLockDurationMinutes: 15,
      ),
    );
    await tester.pumpWidget(
      _localizedApp(home: const AuthGate(child: Text('dashboard'))),
    );
    await unlock(tester);

    await tester.pump(const Duration(minutes: 14));
    expect(find.text('dashboard'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));

    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets('live duration changes restart the idle timeout', (tester) async {
    await configureAppLock(enabled: true);
    await PrefsService.setInt(AppPrefs.autoLockDuration, 5);
    final settingsListenable = ValueNotifier<int>(5);
    addTearDown(settingsListenable.dispose);
    await tester.pumpWidget(
      _localizedApp(
        home: AuthGate(
          settingsListenable: settingsListenable,
          child: const Text('dashboard'),
        ),
      ),
    );
    await unlock(tester);
    await tester.pump(const Duration(minutes: 4));

    await PrefsService.setInt(AppPrefs.autoLockDuration, 15);
    settingsListenable.value = 15;
    await tester.pump();
    await tester.pump(const Duration(minutes: 14));
    expect(find.text('dashboard'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));

    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets('enabled automatic lock locks on background and resume', (
    tester,
  ) async {
    await configureAppLock(enabled: true);
    await tester.pumpWidget(
      _localizedApp(home: const AuthGate(child: Text('dashboard'))),
    );
    await unlock(tester);

    await backgroundAndResume(tester);

    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets(
    'disabled automatic lock stays unlocked through idle and resume',
    (tester) async {
      await configureAppLock(enabled: false);
      await tester.pumpWidget(
        _localizedApp(
          home: const AuthGate(
            idleTimeout: Duration(seconds: 1),
            child: Text('dashboard'),
          ),
        ),
      );
      await unlock(tester);

      await tester.pump(const Duration(seconds: 5));
      await backgroundAndResume(tester);

      expect(find.text('dashboard'), findsOneWidget);
      expect(find.text('App lock'), findsNothing);
    },
  );

  testWidgets(
    'repeated lock and unlock transitions still require the password',
    (tester) async {
      await configureAppLock(enabled: true);
      await tester.pumpWidget(
        _localizedApp(home: const AuthGate(child: Text('dashboard'))),
      );
      await unlock(tester);
      await backgroundAndResume(tester);

      await tester.enterText(find.byType(TextField).first, 'wrong password');
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('dashboard'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'secure password');
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('dashboard'), findsOneWidget);

      await backgroundAndResume(tester);
      expect(find.text('App lock'), findsOneWidget);
      expect(find.text('dashboard'), findsNothing);
    },
  );
}

Widget _localizedApp({required Widget home}) => MaterialApp(
  locale: AppLocale.en,
  localizationsDelegates: AppLocale.localizationsDelegates,
  supportedLocales: AppLocale.supportedLocales,
  home: home,
);
