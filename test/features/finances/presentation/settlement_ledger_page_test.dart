import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/routing/app_router.dart';
import 'package:carpets_tasks/features/finances/data/datasources/settlement_ledger_data_source.dart';
import 'package:carpets_tasks/features/finances/presentation/pages/settlement_ledger_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp(
      'settlement_ledger_page_test_',
    );
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });
    sqliteService = SqliteService();
    await sqliteService.close();
    final db = await sqliteService.database;
    db.execute("INSERT INTO missions (id, title) VALUES (7, 'Campaign A')");
    db.execute(
      "INSERT INTO workers (id, name, phone) VALUES (3, 'Worker A', '111')",
    );
    db.execute(
      "INSERT INTO worker_transactions "
      "(worker_id, mission_id, type, amount, description) "
      "VALUES (3, 7, 'earning', 50, 'legacy earning')",
    );
    await GetIt.instance.reset();
    GetIt.instance.registerSingleton(SettlementLedgerDataSource(sqliteService));
  });

  tearDown(() async {
    await GetIt.instance.reset();
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  testWidgets('records a dated obligation through the campaign ledger', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettlementLedgerPage(missionId: 7, campaignName: 'Campaign A'),
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settlement ledger'), findsOneWidget);
    expect(
      find.textContaining('Historical transactions are unchanged'),
      findsOneWidget,
    );
    final historyTile = find.text('Historical transaction review');
    final ledgerScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.drag(ledgerScrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(historyTile);
    await tester.pumpAndSettle();
    await tester.drag(ledgerScrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    final recordReviewButton = find.text('Record review');
    await tester.tap(recordReviewButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'legacy work order 3',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Kept historical type; no due date inferred.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reviewed:'), findsOneWidget);
    var db = await sqliteService.database;
    expect(
      db.select('SELECT * FROM settlement_entries'),
      isEmpty,
      reason: 'A historical review must not import or reinterpret the source.',
    );
    expect(
      db.select('SELECT reviewed_at FROM settlement_history_reviews'),
      hasLength(1),
    );
    expect(
      db
          .select('SELECT type, amount FROM worker_transactions')
          .single
          .values
          .toList(),
      ['earning', 50.0],
    );

    await tester.drag(ledgerScrollable, const Offset(0, 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add ledger entry'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '100');
    await tester.enterText(fields.at(1), 'work-order-17');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Earning'), findsOneWidget);
    expect(find.textContaining('YER'), findsWidgets);
    expect(tester.takeException(), isNull);
    db = await sqliteService.database;
    final ledgerEntry = db
        .select(
          'SELECT entry_kind, amount, due_date, source FROM settlement_entries',
        )
        .single;
    expect(ledgerEntry['entry_kind'], 'obligation');
    expect(ledgerEntry['amount'], 100);
    expect(ledgerEntry['due_date'], isA<String>());
    expect(ledgerEntry['source'], 'work-order-17');
  });
}
