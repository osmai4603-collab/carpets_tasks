import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/features/auth/presentation/pages/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  testWidgets('first-run setup blocks the child until a password is saved', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: AppLocale.en,
        localizationsDelegates: AppLocale.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        home: const AuthGate(child: Text('dashboard')),
      ),
    );

    expect(find.text('Set app password'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);

    await tester.enterText(find.byType(TextField).at(0), 'secure password');
    await tester.enterText(find.byType(TextField).at(1), 'secure password');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();

    expect(find.text('dashboard'), findsOneWidget);
  });
}
