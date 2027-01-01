import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/localization/app_localization_messages.dart';
import 'package:carpets_tasks/core/theme/app_theme.dart';
import 'package:carpets_tasks/core/widgets/app_form_page.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/dashboard_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Cubit message keys resolve to the active locale', () async {
    for (final locale in [AppLocale.ar, AppLocale.en]) {
      final localization = await AppLocalizations.delegate.load(locale);

      expect(
        localization.localizeMessage('workerAssignedSuccessBody'),
        localization.workerAssignedSuccessBody,
      );
      expect(
        localization.localizeMessage('missionTaskValuesInvalidError'),
        localization.missionTaskValuesInvalidError,
      );
      expect(
        localization.localizeMessage('Unexpected repository failure'),
        'Unexpected repository failure',
      );
    }
  });

  testWidgets('locale controls app direction while numeric fields stay LTR', (
    tester,
  ) async {
    final locale = ValueNotifier(AppLocale.ar);
    final phoneController = TextEditingController();
    final numberController = TextEditingController();
    addTearDown(locale.dispose);
    addTearDown(phoneController.dispose);
    addTearDown(numberController.dispose);

    await tester.pumpWidget(
      ValueListenableBuilder(
        valueListenable: locale,
        builder: (context, currentLocale, _) => MaterialApp(
          locale: currentLocale,
          localizationsDelegates: AppLocale.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  Text(
                    Directionality.of(context).name,
                    key: const Key('app-direction'),
                  ),
                  AppPhoneFormField(
                    controller: phoneController,
                    label: 'Phone',
                  ),
                  AppNumericFormField(
                    controller: numberController,
                    label: 'Reference',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('rtl'), findsOneWidget);
    _expectEditableFieldsUseLtr(tester);

    locale.value = AppLocale.en;
    await tester.pumpAndSettle();

    expect(find.text('ltr'), findsOneWidget);
    _expectEditableFieldsUseLtr(tester);
  });

  testWidgets('dashboard navigation adapts in Arabic and English', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final locale in [AppLocale.ar, AppLocale.en]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocale.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: DashboardNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsOneWidget);
      final localization = AppLocalizations.of(
        tester.element(find.byType(NavigationBar)),
      );
      final resourceLabel = localization.resourcesTabLabel;
      expect(find.text(resourceLabel), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(resourceLabel)), findsOneWidget);
      final navigationLabels = [
        localization.dashboardTitle,
        localization.missionsTitle,
        localization.mosquesTitle,
        localization.resourcesTabLabel,
        localization.notificationsTitle,
      ];
      for (final label in navigationLabels) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: label);
      }
      expect(
        tester.getSize(find.byType(NavigationBar)).height,
        greaterThan(60),
      );
    }
    semantics.dispose();
  });
}

void _expectEditableFieldsUseLtr(WidgetTester tester) {
  final editableFields = tester
      .widgetList<EditableText>(find.byType(EditableText))
      .toList();
  expect(editableFields, hasLength(2));
  expect(
    editableFields.every((field) => field.textDirection == TextDirection.ltr),
    isTrue,
  );
}
