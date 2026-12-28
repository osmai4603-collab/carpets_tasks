import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/features/control/presentation/widgets/restore_picker_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the restore action and hint in Arabic', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocale.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        home: Scaffold(body: RestorePickerWidget()),
      ),
    );

    expect(find.text('استعادة البيانات'), findsOneWidget);
    expect(find.text('اختر ملف نسخة احتياطية صالحاً'), findsOneWidget);
  });

  testWidgets('shows the restore action and hint in English', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocale.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        home: Scaffold(body: RestorePickerWidget()),
      ),
    );

    expect(find.text('Restore Data'), findsOneWidget);
    expect(find.text('Choose a valid backup file'), findsOneWidget);
  });
}
