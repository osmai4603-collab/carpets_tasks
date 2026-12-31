import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/worker_transaction_type_enum.dart';
import 'package:carpets_tasks/features/finances/data/datasources/finances_local_datasource_impl.dart';
import 'package:carpets_tasks/features/finances/data/datasources/settlement_ledger_data_source.dart';
import 'package:carpets_tasks/features/finances/data/models/transporter_transaction_model.dart';
import 'package:carpets_tasks/features/finances/data/models/worker_transaction_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late SettlementLedgerDataSource dataSource;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('settlement_ledger_test_');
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
    db.execute(
      "INSERT INTO missions (id, title, total_budget) VALUES (7, 'Campaign A', 1000)",
    );
    db.execute(
      "INSERT INTO missions (id, title, total_budget) VALUES (8, 'Campaign B', 1000)",
    );
    db.execute(
      "INSERT INTO workers (id, name, phone) VALUES (3, 'Worker A', '111')",
    );
    db.execute(
      "INSERT INTO workers (id, name, phone) VALUES (4, 'Worker B', '222')",
    );
    db.execute(
      "INSERT INTO transporters (id, name, phone) VALUES (5, 'Transporter A', '333')",
    );
    dataSource = SettlementLedgerDataSource(sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test(
    'allocates prior payments by FIFO and keeps excess unallocated',
    () async {
      final paymentId = await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 100,
        idempotencyKey: 'worker-payment-1',
        source: 'cash-record-1',
      );
      final laterDueId = await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'obligation',
        amount: 60,
        dueDate: DateTime(2026, 2, 1),
        idempotencyKey: 'worker-obligation-1',
        source: 'work-order-1',
      );

      expect(
        (await dataSource.getAccount(
          partyType: 'worker',
          partyId: 3,
          missionId: 7,
        )).unallocated,
        closeTo(40, 0.000001),
      );

      final earlierDueId = await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'obligation',
        amount: 70,
        dueDate: DateTime(2026, 1, 1),
        idempotencyKey: 'worker-obligation-2',
        source: 'work-order-2',
      );
      final db = await sqliteService.database;
      final allocations = db.select(
        '''
      SELECT payment_entry_id, obligation_entry_id,
        SUM(CASE WHEN event_type = 'allocation' THEN amount ELSE -amount END)
          AS amount
      FROM settlement_allocation_events
      WHERE payment_entry_id = ?
      GROUP BY payment_entry_id, obligation_entry_id
      ''',
        [paymentId],
      );
      final current = {
        for (final row in allocations)
          row['obligation_entry_id']: (row['amount'] as num).toDouble(),
      };
      expect(current[earlierDueId], closeTo(70, 0.000001));
      expect(current[laterDueId], closeTo(30, 0.000001));
      expect(
        (await dataSource.getAccount(
          partyType: 'worker',
          partyId: 3,
          missionId: 7,
        )).unallocated,
        closeTo(0, 0.000001),
      );
    },
  );

  test('is idempotent and rejects reuse of a key with changed data', () async {
    final first = await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 25,
      idempotencyKey: 'same-request',
      source: 'receipt-1',
    );
    final retry = await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 25,
      idempotencyKey: 'same-request',
      source: 'receipt-1',
    );
    expect(retry, first);
    await expectLater(
      dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 35,
        idempotencyKey: 'same-request',
        source: 'receipt-1',
      ),
      throwsA(isA<StateError>()),
    );
    final rows = (await sqliteService.database).select(
      'SELECT * FROM settlement_entries',
    );
    expect(rows, hasLength(1));
  });

  test('serializes concurrent retries of the same idempotent request', () async {
    final results = await Future.wait(
      List.generate(
        8,
        (_) => dataSource.addEntry(
          partyType: 'worker',
          partyId: 3,
          missionId: 7,
          entryKind: 'payment',
          amount: 45,
          idempotencyKey: 'concurrent-payment-retry',
          source: 'receipt-concurrent',
        ),
      ),
    );

    expect(results.toSet(), hasLength(1));
    final db = await sqliteService.database;
    expect(
      db.select(
        "SELECT id FROM settlement_entries "
        "WHERE idempotency_key = 'concurrent-payment-retry'",
      ),
      hasLength(1),
    );
    expect(
      db.select(
        "SELECT id FROM settlement_audit_events WHERE event_type = 'entry_created'",
      ),
      hasLength(1),
    );
  });

  test(
    'concurrent requests from independent isolates share one idempotent entry',
    () async {
      final databasePath = await sqliteService.getDatabasePath();
      final replies = ReceivePort();
      final ready = Completer<void>();
      final finished = Completer<void>();
      final controlPorts = <SendPort>[];
      final entryIds = <int>[];
      final errors = <String>[];
      final subscription = replies.listen((message) {
        if (message is! Map) return;
        if (message['type'] == 'ready') {
          controlPorts.add(message['control'] as SendPort);
          if (controlPorts.length == 2 && !ready.isCompleted) ready.complete();
        } else if (message['type'] == 'result') {
          entryIds.add(message['id'] as int);
          if (entryIds.length == 2 && !finished.isCompleted) {
            finished.complete();
          }
        } else if (message['type'] == 'error') {
          errors.add(message['message'] as String);
          if (!finished.isCompleted) {
            finished.completeError(StateError(errors.join('; ')));
          }
        }
      });

      final isolates = <Isolate>[];
      try {
        for (var index = 0; index < 2; index++) {
          isolates.add(
            await Isolate.spawn(_concurrentLedgerWriter, {
              'databasePath': databasePath,
              'replyPort': replies.sendPort,
              'requestNumber': index,
            }),
          );
        }
        await ready.future.timeout(const Duration(seconds: 10));
        for (final control in controlPorts) {
          control.send('start');
        }
        await finished.future.timeout(const Duration(seconds: 10));

        expect(errors, isEmpty);
        expect(entryIds.toSet(), hasLength(1));
        final db = await sqliteService.database;
        expect(
          db.select(
            "SELECT id FROM settlement_entries "
            "WHERE idempotency_key = 'cross-isolate-payment'",
          ),
          hasLength(1),
        );
        expect(
          db.select(
            "SELECT id FROM settlement_audit_events "
            "WHERE event_type = 'entry_created'",
          ),
          hasLength(1),
        );
      } finally {
        for (final isolate in isolates) {
          isolate.kill(priority: Isolate.immediate);
        }
        await subscription.cancel();
        replies.close();
      }
    },
  );

  test('rejects a competing SQLite writer cleanly and allows retry', () async {
    final db = await sqliteService.database;
    final competingService = SqliteService();
    addTearDown(competingService.close);
    final competingDb = await competingService.database;
    competingDb.execute('PRAGMA busy_timeout = 0');
    final competingDataSource = SettlementLedgerDataSource(competingService);

    db.execute('BEGIN IMMEDIATE');
    await expectLater(
      competingDataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 45,
        idempotencyKey: 'competing-writer-payment',
        source: 'receipt-writer',
      ),
      throwsA(isA<SqliteException>()),
    );
    expect(db.select('SELECT * FROM settlement_entries'), isEmpty);
    db.execute('ROLLBACK');

    final id = await competingDataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 45,
      idempotencyKey: 'competing-writer-payment',
      source: 'receipt-writer',
    );
    expect(id, greaterThan(0));
    expect(
      db.select(
        "SELECT id FROM settlement_entries "
        "WHERE idempotency_key = 'competing-writer-payment'",
      ),
      hasLength(1),
    );
  });

  test(
    'allocates multiple payments FIFO for workers and transporters',
    () async {
      for (final account in [
        (partyType: 'worker', partyId: 3),
        (partyType: 'transporter', partyId: 5),
      ]) {
        final prefix = account.partyType;
        final firstPayment = await dataSource.addEntry(
          partyType: account.partyType,
          partyId: account.partyId,
          missionId: 7,
          entryKind: 'payment',
          amount: 40,
          idempotencyKey: '$prefix-multi-payment-1',
          source: '$prefix-receipt-1',
        );
        final secondPayment = await dataSource.addEntry(
          partyType: account.partyType,
          partyId: account.partyId,
          missionId: 7,
          entryKind: 'payment',
          amount: 50,
          idempotencyKey: '$prefix-multi-payment-2',
          source: '$prefix-receipt-2',
        );
        final firstObligation = await dataSource.addEntry(
          partyType: account.partyType,
          partyId: account.partyId,
          missionId: 7,
          entryKind: 'obligation',
          amount: 60,
          dueDate: DateTime(2026, 1, 1),
          idempotencyKey: '$prefix-multi-obligation-1',
          source: '$prefix-order-1',
        );
        final secondObligation = await dataSource.addEntry(
          partyType: account.partyType,
          partyId: account.partyId,
          missionId: 7,
          entryKind: 'obligation',
          amount: 20,
          dueDate: DateTime(2026, 2, 1),
          idempotencyKey: '$prefix-multi-obligation-2',
          source: '$prefix-order-2',
        );
        final db = await sqliteService.database;
        final allocations = db.select(
          '''
        SELECT payment_entry_id, obligation_entry_id,
          SUM(CASE WHEN event_type = 'allocation' THEN amount ELSE -amount END)
            AS amount
        FROM settlement_allocation_events
        WHERE payment_entry_id IN (?, ?)
        GROUP BY payment_entry_id, obligation_entry_id
        ''',
          [firstPayment, secondPayment],
        );
        final allocated = {
          for (final row in allocations)
            (row['payment_entry_id'] as int, row['obligation_entry_id'] as int):
                (row['amount'] as num).toDouble(),
        };

        expect(
          allocated[(firstPayment, firstObligation)],
          closeTo(40, 0.000001),
        );
        expect(
          allocated[(secondPayment, firstObligation)],
          closeTo(20, 0.000001),
        );
        expect(
          allocated[(secondPayment, secondObligation)],
          closeTo(20, 0.000001),
        );
        final balance = await dataSource.getAccount(
          partyType: account.partyType,
          partyId: account.partyId,
          missionId: 7,
        );
        expect(balance.due, closeTo(80, 0.000001));
        expect(balance.paid, closeTo(80, 0.000001));
        expect(balance.remaining, closeTo(0, 0.000001));
        expect(balance.unallocated, closeTo(10, 0.000001));
      }
    },
  );

  test('rolls back a failed ledger write and permits a clean retry', () async {
    final db = await sqliteService.database;
    db.execute('''
      CREATE TRIGGER reject_settlement_entry_audit
      BEFORE INSERT ON settlement_audit_events
      WHEN NEW.event_type = 'entry_created'
      BEGIN
        SELECT RAISE(ABORT, 'injected audit failure');
      END
    ''');

    final request = dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 45,
      idempotencyKey: 'retry-after-rollback',
      source: 'receipt-rollback',
    );
    await expectLater(request, throwsA(isA<SqliteException>()));
    expect(db.select('SELECT * FROM settlement_entries'), isEmpty);
    expect(db.select('SELECT * FROM settlement_allocation_events'), isEmpty);
    expect(db.select('SELECT * FROM settlement_audit_events'), isEmpty);

    db.execute('DROP TRIGGER reject_settlement_entry_audit');
    final retry = await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 45,
      idempotencyKey: 'retry-after-rollback',
      source: 'receipt-rollback',
    );
    expect(retry, greaterThan(0));
    expect(db.select('SELECT * FROM settlement_entries'), hasLength(1));
    expect(db.select('SELECT * FROM settlement_audit_events'), hasLength(1));
  });

  test('rolls back a failure after an allocation event is inserted', () async {
    final obligationId = await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'obligation',
      amount: 30,
      dueDate: DateTime(2026, 1, 1),
      idempotencyKey: 'allocation-rollback-obligation',
      source: 'allocation-rollback-order',
    );
    final db = await sqliteService.database;
    db.execute('''
      CREATE TRIGGER reject_allocation_audit
      BEFORE INSERT ON settlement_audit_events
      WHEN NEW.event_type = 'allocation_created'
      BEGIN
        SELECT RAISE(ABORT, 'injected allocation audit failure');
      END
    ''');

    await expectLater(
      dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 50,
        idempotencyKey: 'allocation-rollback-payment',
        source: 'allocation-rollback-receipt',
      ),
      throwsA(isA<SqliteException>()),
    );
    expect(
      db.select('SELECT id FROM settlement_entries'),
      hasLength(1),
      reason: 'The failed payment entry must be rolled back.',
    );
    expect(
      db.select('SELECT * FROM settlement_allocation_events'),
      isEmpty,
      reason: 'The inserted allocation must be rolled back with its audit.',
    );
    expect(db.select('SELECT * FROM settlement_audit_events'), hasLength(1));
    expect(
      db.select('SELECT id FROM settlement_entries WHERE id = ?', [
        obligationId,
      ]),
      hasLength(1),
    );

    db.execute('DROP TRIGGER reject_allocation_audit');
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 50,
      idempotencyKey: 'allocation-rollback-payment',
      source: 'allocation-rollback-receipt',
    );
    expect(db.select('SELECT * FROM settlement_allocation_events'), isNotEmpty);
  });

  test(
    'reconciles account totals against independently queried allocations',
    () async {
      final paymentId = await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 110,
        idempotencyKey: 'reconciliation-payment',
        source: 'reconciliation-receipt',
      );
      final obligationIds = <int>[];
      for (final obligation in [
        (amount: 70.0, dueDate: DateTime(2026, 1, 1)),
        (amount: 60.0, dueDate: DateTime(2026, 2, 1)),
      ]) {
        obligationIds.add(
          await dataSource.addEntry(
            partyType: 'worker',
            partyId: 3,
            missionId: 7,
            entryKind: 'obligation',
            amount: obligation.amount,
            dueDate: obligation.dueDate,
            idempotencyKey: 'reconciliation-${obligationIds.length}',
            source: 'reconciliation-order',
          ),
        );
      }

      final db = await sqliteService.database;
      final raw = db
          .select(
            '''
      SELECT
        (SELECT COALESCE(SUM(amount), 0) FROM settlement_entries
          WHERE party_type = 'worker' AND party_id = 3 AND mission_id = 7
            AND entry_kind = 'obligation' AND effect = 1) AS due,
        (SELECT COALESCE(SUM(CASE WHEN event_type = 'allocation'
          THEN amount ELSE -amount END), 0)
          FROM settlement_allocation_events
          WHERE payment_entry_id = ?) AS allocated,
        (SELECT amount FROM settlement_entries WHERE id = ?) AS payment
      ''',
            [paymentId, paymentId],
          )
          .single;
      final allocationByObligation = db.select(
        '''
      SELECT obligation_entry_id,
        SUM(CASE WHEN event_type = 'allocation' THEN amount ELSE -amount END)
          AS allocated
      FROM settlement_allocation_events
      WHERE payment_entry_id = ?
      GROUP BY obligation_entry_id
      ''',
        [paymentId],
      );
      final allocatedById = {
        for (final row in allocationByObligation)
          row['obligation_entry_id']: (row['allocated'] as num).toDouble(),
      };
      expect(allocatedById[obligationIds[0]], closeTo(70, 0.000001));
      expect(allocatedById[obligationIds[1]], closeTo(40, 0.000001));
      expect(
        (raw['allocated'] as num).toDouble(),
        lessThanOrEqualTo(raw['payment']),
      );

      final account = await dataSource.getAccount(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      );
      expect(account.due, closeTo((raw['due'] as num).toDouble(), 0.000001));
      expect(
        account.paid,
        closeTo((raw['allocated'] as num).toDouble(), 0.000001),
      );
      expect(account.remaining, closeTo(20, 0.000001));
      expect(account.unallocated, closeTo(0, 0.000001));
      expect(
        allocatedById.values.fold<double>(0, (total, value) => total + value),
        closeTo(account.paid, 0.000001),
      );
    },
  );

  test(
    'reverses without deleting history and reallocates remaining payments',
    () async {
      await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 100,
        idempotencyKey: 'payment-before-obligation',
        source: 'receipt',
      );
      final reversedObligation = await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'obligation',
        amount: 70,
        dueDate: DateTime(2026, 1, 1),
        idempotencyKey: 'obligation-to-reverse',
        source: 'work-order',
      );
      await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'obligation',
        amount: 60,
        dueDate: DateTime(2026, 2, 1),
        idempotencyKey: 'remaining-obligation',
        source: 'work-order-2',
      );

      await dataSource.reverseEntry(
        entryId: reversedObligation,
        idempotencyKey: 'reverse-obligation',
        source: 'manual_correction',
        reason: 'Wrong work amount',
      );
      final account = await dataSource.getAccount(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      );
      expect(account.due, closeTo(60, 0.000001));
      expect(account.paid, closeTo(60, 0.000001));
      expect(account.remaining, closeTo(0, 0.000001));
      expect(account.unallocated, closeTo(40, 0.000001));

      final entries = await dataSource.getEntries(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      );
      expect(entries, hasLength(4));
      expect(
        entries.where((entry) => entry.reversesEntryId == reversedObligation),
        hasLength(1),
      );
      final db = await sqliteService.database;
      expect(db.select('SELECT id FROM settlement_audit_events'), isNotEmpty);
      expect(
        () => db.execute('DELETE FROM settlement_entries WHERE id = ?', [
          reversedObligation,
        ]),
        throwsA(isA<SqliteException>()),
      );
    },
  );

  test('payment reversal restores the obligation balance', () async {
    final obligationId = await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'obligation',
      amount: 30,
      dueDate: DateTime(2026, 1, 1),
      idempotencyKey: 'payment-reversal-obligation',
      source: 'work-order',
    );
    final paymentId = await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 50,
      idempotencyKey: 'payment-to-reverse',
      source: 'receipt',
    );
    expect(
      (await dataSource.getAccount(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      )).unallocated,
      closeTo(20, 0.000001),
    );

    await dataSource.reverseEntry(
      entryId: paymentId,
      idempotencyKey: 'reverse-payment',
      source: 'manual_correction',
      reason: 'Duplicate receipt',
    );
    await dataSource.reverseEntry(
      entryId: paymentId,
      idempotencyKey: 'reverse-payment',
      source: 'manual_correction',
      reason: 'Duplicate receipt',
    );
    final account = await dataSource.getAccount(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
    );
    expect(account.due, closeTo(30, 0.000001));
    expect(account.paid, closeTo(0, 0.000001));
    expect(account.remaining, closeTo(30, 0.000001));
    expect(account.unallocated, closeTo(0, 0.000001));
    expect(
      (await dataSource.getEntries(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      )).where((entry) => entry.reversesEntryId == paymentId),
      hasLength(1),
    );
    expect(obligationId, greaterThan(0));
    final db = await sqliteService.database;
    expect(
      db.select(
        "SELECT id FROM settlement_entries WHERE idempotency_key = 'reverse-payment'",
      ),
      hasLength(1),
    );
    expect(
      db.select(
        "SELECT id FROM settlement_audit_events WHERE event_type = 'entry_reversed'",
      ),
      hasLength(1),
    );
  });

  test(
    'reconciles both account types and leaves legacy balances untouched',
    () async {
      final db = await sqliteService.database;
      db.execute('UPDATE missions SET received_amount = 777 WHERE id = 7');
      db.execute('''
      INSERT INTO worker_transactions
        (worker_id, mission_id, type, amount, description)
      VALUES (3, 7, 'advance', 25, 'historical worker advance')
    ''');
      db.execute('''
      INSERT INTO transporter_transactions
        (transporter_id, mission_id, type, amount, description)
      VALUES (5, 7, 'payment', 35, 'historical transporter payment')
    ''');

      await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'obligation',
        amount: 80,
        dueDate: DateTime(2026, 1, 1),
        idempotencyKey: 'worker-reconciliation-obligation',
        source: 'worker-order',
      );
      await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 60,
        idempotencyKey: 'worker-reconciliation-payment',
        source: 'worker-receipt',
      );
      await dataSource.addEntry(
        partyType: 'transporter',
        partyId: 5,
        missionId: 7,
        entryKind: 'obligation',
        amount: 100,
        dueDate: DateTime(2026, 1, 1),
        idempotencyKey: 'transporter-reconciliation-obligation',
        source: 'transport-order',
      );
      final transporterPaymentId = await dataSource.addEntry(
        partyType: 'transporter',
        partyId: 5,
        missionId: 7,
        entryKind: 'payment',
        amount: 120,
        idempotencyKey: 'transporter-reconciliation-payment',
        source: 'transporter-receipt',
      );
      await dataSource.reverseEntry(
        entryId: transporterPaymentId,
        idempotencyKey: 'transporter-reconciliation-reversal',
        source: 'manual_correction',
        reason: 'Duplicate transport receipt',
      );

      for (final account in [
        (partyType: 'worker', partyId: 3),
        (partyType: 'transporter', partyId: 5),
      ]) {
        final raw = db
            .select(
              '''
            SELECT
              (SELECT COALESCE(SUM(e.amount), 0)
                FROM settlement_entries e
                WHERE e.party_type = ? AND e.party_id = ? AND e.mission_id = 7
                  AND e.effect = 1 AND e.entry_kind = 'obligation'
                  AND NOT EXISTS (
                    SELECT 1 FROM settlement_entries r
                    WHERE r.reverses_entry_id = e.id
                  )) AS due,
              (SELECT COALESCE(SUM(e.amount), 0)
                FROM settlement_entries e
                WHERE e.party_type = ? AND e.party_id = ? AND e.mission_id = 7
                  AND e.effect = 1 AND e.entry_kind = 'payment'
                  AND NOT EXISTS (
                    SELECT 1 FROM settlement_entries r
                    WHERE r.reverses_entry_id = e.id
                  )) AS payments,
              (SELECT COALESCE(SUM(CASE WHEN a.event_type = 'allocation'
                  THEN a.amount ELSE -a.amount END), 0)
                FROM settlement_allocation_events a
                JOIN settlement_entries p ON p.id = a.payment_entry_id
                WHERE p.party_type = ? AND p.party_id = ? AND p.mission_id = 7)
                AS allocated
            ''',
              [
                account.partyType,
                account.partyId,
                account.partyType,
                account.partyId,
                account.partyType,
                account.partyId,
              ],
            )
            .single;
        final independentlyDue = (raw['due'] as num).toDouble();
        final independentlyPaid = (raw['allocated'] as num).toDouble();
        final independentlyUnallocated =
            (raw['payments'] as num).toDouble() - independentlyPaid;
        final balance = await dataSource.getAccount(
          partyType: account.partyType,
          partyId: account.partyId,
          missionId: 7,
        );

        expect(balance.due, closeTo(independentlyDue, 0.000001));
        expect(balance.paid, closeTo(independentlyPaid, 0.000001));
        expect(
          balance.remaining,
          closeTo(independentlyDue - independentlyPaid, 0.000001),
        );
        expect(
          balance.unallocated,
          closeTo(independentlyUnallocated, 0.000001),
        );
      }

      expect(
        db
            .select('SELECT received_amount FROM missions WHERE id = 7')
            .single['received_amount'],
        777,
      );
      expect(
        db
            .select('SELECT type, amount, description FROM worker_transactions')
            .single
            .values
            .toList(),
        ['advance', 25.0, 'historical worker advance'],
      );
      expect(
        db
            .select(
              'SELECT type, amount, description FROM transporter_transactions',
            )
            .single
            .values
            .toList(),
        ['payment', 35.0, 'historical transporter payment'],
      );
    },
  );

  test('due dates are overdue only after the due date has passed', () async {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'obligation',
      amount: 40,
      dueDate: yesterday,
      idempotencyKey: 'past-due-obligation',
      source: 'work-order-past',
    );
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'obligation',
      amount: 60,
      dueDate: today,
      idempotencyKey: 'due-today-obligation',
      source: 'work-order-today',
    );
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 20,
      idempotencyKey: 'partial-payment',
      source: 'receipt',
    );

    final account = await dataSource.getAccount(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
    );
    expect(account.overdue, closeTo(20, 0.000001));
    expect(account.remaining, closeTo(80, 0.000001));
  });

  test('allocations never cross party or campaign boundaries', () async {
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 7,
      entryKind: 'payment',
      amount: 100,
      idempotencyKey: 'worker-payment',
      source: 'receipt',
    );
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 4,
      missionId: 7,
      entryKind: 'obligation',
      amount: 40,
      dueDate: DateTime(2026, 1, 1),
      idempotencyKey: 'other-worker-obligation',
      source: 'order',
    );
    await dataSource.addEntry(
      partyType: 'worker',
      partyId: 3,
      missionId: 8,
      entryKind: 'obligation',
      amount: 30,
      dueDate: DateTime(2026, 1, 1),
      idempotencyKey: 'other-campaign-obligation',
      source: 'order',
    );
    await dataSource.addEntry(
      partyType: 'transporter',
      partyId: 5,
      missionId: 7,
      entryKind: 'payment',
      amount: 25,
      idempotencyKey: 'transporter-payment',
      source: 'transport-receipt',
    );
    await dataSource.addEntry(
      partyType: 'transporter',
      partyId: 5,
      missionId: 7,
      entryKind: 'obligation',
      amount: 20,
      dueDate: DateTime(2026, 1, 1),
      idempotencyKey: 'transporter-obligation',
      source: 'transport-contract',
    );
    expect(
      (await dataSource.getAccount(
        partyType: 'transporter',
        partyId: 5,
        missionId: 7,
      )).unallocated,
      closeTo(5, 0.000001),
    );
    expect(
      (await dataSource.getAccount(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      )).unallocated,
      closeTo(100, 0.000001),
    );
  });

  test('requires a due date for new obligations', () async {
    await expectLater(
      dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'obligation',
        amount: 10,
        idempotencyKey: 'obligation-without-date',
        source: 'work-order',
      ),
      throwsArgumentError,
    );
    final rows = (await sqliteService.database).select(
      'SELECT * FROM settlement_entries',
    );
    expect(rows, isEmpty);
  });

  test(
    'historical review is audited without importing or altering old records',
    () async {
      final db = await sqliteService.database;
      db.execute('''
      INSERT INTO worker_transactions
        (worker_id, mission_id, type, amount, description, is_deleted)
      VALUES (3, 7, 'earning', 75, 'legacy earning', 0)
    ''');
      final recordId = db.lastInsertRowId;
      db.execute('''
      INSERT INTO worker_transactions
        (worker_id, mission_id, type, amount, description, is_deleted)
      VALUES (3, 7, 'advance', 20, 'soft-deleted advance', 1)
    ''');
      final records = await dataSource.getHistoricalRecords(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      );
      expect(records, hasLength(2));
      final record = records.singleWhere(
        (item) => item.sourceRecordId == recordId,
      );

      await dataSource.recordHistoricalReview(
        record: record,
        sourceReference: 'paper ledger page 4',
        reviewNote: 'Keep historical earning; no due date is known.',
      );
      await dataSource.recordHistoricalReview(
        record: record,
        sourceReference: 'paper ledger page 4',
        reviewNote: 'Keep historical earning; no due date is known.',
      );
      await expectLater(
        dataSource.recordHistoricalReview(
          record: record,
          sourceReference: 'changed source',
          reviewNote: 'Different review',
        ),
        throwsA(isA<StateError>()),
      );

      final reviewed = (await dataSource.getHistoricalRecords(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
      )).singleWhere((item) => item.sourceRecordId == recordId);
      expect(reviewed.reviewedAt, isNotNull);
      expect(reviewed.sourceReference, 'paper ledger page 4');
      expect(
        (await dataSource.getHistoricalRecords(
          partyType: 'worker',
          partyId: 3,
          missionId: 7,
        )).singleWhere((item) => item.sourceRecordId != recordId).isDeleted,
        isTrue,
      );
      expect(
        db
            .select(
              'SELECT type, amount FROM worker_transactions WHERE id = ?',
              [recordId],
            )
            .single
            .values
            .toList(),
        ['earning', 75.0],
      );
      expect(db.select('SELECT * FROM settlement_entries'), isEmpty);
      expect(
        db
            .select('SELECT event_type FROM settlement_audit_events')
            .single['event_type'],
        'historical_review_recorded',
      );
    },
  );

  test(
    'upgrades v17 without reinterpreting existing advance or payment rows',
    () async {
      final databasePath = await sqliteService.getDatabasePath();
      await sqliteService.close();
      final legacy = sqlite3.open(databasePath);
      legacy.execute('''
      INSERT INTO worker_transactions
        (worker_id, mission_id, type, amount, description)
      VALUES (3, 7, 'advance', 125, 'legacy advance')
    ''');
      legacy.execute('''
      INSERT INTO transporter_transactions
        (transporter_id, mission_id, type, amount, description)
      VALUES (5, 7, 'payment', 90, 'legacy payment')
    ''');
      legacy.execute('DROP TRIGGER trg_settlement_entries_no_update');
      legacy.execute('DROP TRIGGER trg_settlement_entries_no_delete');
      legacy.execute('DROP TRIGGER trg_settlement_allocations_no_update');
      legacy.execute('DROP TRIGGER trg_settlement_allocations_no_delete');
      legacy.execute('DROP TRIGGER trg_settlement_audit_no_update');
      legacy.execute('DROP TRIGGER trg_settlement_audit_no_delete');
      legacy.execute('DROP TABLE settlement_audit_events');
      legacy.execute('DROP TABLE settlement_history_reviews');
      legacy.execute('DROP TABLE settlement_allocation_events');
      legacy.execute('DROP TABLE settlement_entries');
      legacy.userVersion = 17;
      legacy.close();

      final upgraded = await sqliteService.database;
      expect(upgraded.userVersion, 22);
      expect(
        upgraded
            .select('SELECT type, amount, description FROM worker_transactions')
            .single
            .values
            .toList(),
        ['advance', 125.0, 'legacy advance'],
      );
      expect(
        upgraded
            .select(
              'SELECT type, amount, description FROM transporter_transactions',
            )
            .single
            .values
            .toList(),
        ['payment', 90.0, 'legacy payment'],
      );
      expect(upgraded.select('SELECT * FROM settlement_entries'), isEmpty);
      expect(
        upgraded.select('SELECT * FROM settlement_allocation_events'),
        isEmpty,
      );
      expect(
        upgraded.select('SELECT * FROM settlement_history_reviews'),
        isEmpty,
      );
    },
  );

  test(
    'legacy transaction write APIs cannot mutate financial history',
    () async {
      final db = await sqliteService.database;
      db.execute('''
      INSERT INTO worker_transactions
        (worker_id, mission_id, type, amount, description)
      VALUES (3, 7, 'advance', 50, 'historical')
    ''');
      final workerTransactionId = db.lastInsertRowId;
      db.execute('''
      INSERT INTO transporter_transactions
        (transporter_id, mission_id, type, amount, description)
      VALUES (5, 7, 'payment', 30, 'historical')
    ''');
      final transporterTransactionId = db.lastInsertRowId;
      final legacyDataSource = FinancesLocalDataSourceImpl(
        sqliteService: sqliteService,
      );
      final worker = WorkerTransactionModel(
        id: workerTransactionId,
        workerId: 3,
        missionId: 7,
        type: WorkerTransactionTypeEnum.advance,
        amount: 999,
      );
      final transporter = TransporterTransactionModel(
        id: transporterTransactionId,
        transporterId: 5,
        missionId: 7,
        type: 'payment',
        amount: 999,
      );

      await expectLater(
        legacyDataSource.addWorkerTransaction(worker),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        legacyDataSource.updateWorkerTransaction(worker),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        legacyDataSource.deleteWorkerTransaction(workerTransactionId),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        legacyDataSource.addTransporterTransaction(transporter),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        legacyDataSource.updateTransporterTransaction(transporter),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        legacyDataSource.deleteTransporterTransaction(transporterTransactionId),
        throwsA(isA<StateError>()),
      );

      expect(
        db.select('SELECT amount FROM worker_transactions').single['amount'],
        50,
      );
      expect(
        db
            .select('SELECT amount FROM transporter_transactions')
            .single['amount'],
        30,
      );
    },
  );
}

void _concurrentLedgerWriter(Map<String, Object?> request) async {
  final database = sqlite3.open(request['databasePath'] as String);
  database.execute('PRAGMA busy_timeout = 5000');
  final dataSource = SettlementLedgerDataSource(
    SqliteService(),
    databaseProvider: () async => database,
  );
  final control = ReceivePort();
  final reply = request['replyPort'] as SendPort;
  reply.send({'type': 'ready', 'control': control.sendPort});

  await for (final message in control) {
    if (message != 'start') continue;
    try {
      final id = await dataSource.addEntry(
        partyType: 'worker',
        partyId: 3,
        missionId: 7,
        entryKind: 'payment',
        amount: 45,
        idempotencyKey: 'cross-isolate-payment',
        source: 'receipt-cross-isolate',
      );
      reply.send({'type': 'result', 'id': id});
    } catch (error) {
      reply.send({'type': 'error', 'message': error.toString()});
    } finally {
      control.close();
      database.close();
    }
    break;
  }
}
