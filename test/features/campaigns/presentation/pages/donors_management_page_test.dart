import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/routing/app_router.dart';
import 'package:carpets_tasks/features/campaigns/campaigns_injection.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/donors_management_page.dart';
import 'package:carpets_tasks/init_dependencies.dart' as app_dependencies;
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.donor_page_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    await scratch.create();

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });

    await app_dependencies.sl.reset();
    sqliteService = SqliteService();
    app_dependencies.sl.registerLazySingleton<SqliteService>(
      () => sqliteService,
    );
    await initCampaignsDependencies();
  });

  tearDown(() async {
    await sqliteService.close();
    await app_dependencies.sl.reset();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  testWidgets('creates, edits and logically deletes donors through the UI', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DonorsManagementPage(),
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-donor-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('donor-name-field')),
      'Local donor',
    );
    final phoneField = find.descendant(
      of: find.byKey(const ValueKey('donor-phone-field')),
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Local donor'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('donor-name-field')),
      'Edited donor',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Edited donor'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('No donors have been added.'), findsOneWidget);
    final deletedDonors = await sqliteService.query(
      table: 'donors',
      includeDeleted: true,
    );
    expect(deletedDonors, hasLength(1));
    expect(deletedDonors.single['is_deleted'], 1);
  });

  testWidgets('localizes the donor workflow in Arabic', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DonorsManagementPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('إدارة فاعلي الخير'), findsOneWidget);
    expect(find.text('فاعلو الخير'), findsOneWidget);
    expect(find.text('مراجعة الفروقات'), findsOneWidget);
    expect(find.text('إضافة فاعل خير'), findsOneWidget);
  });
}
