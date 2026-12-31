import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/tables/notification_cycles_table.dart';
import 'package:carpets_tasks/features/control/data/services/notification_generation_service.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late _FakeNotificationGateway gateway;
  late NotificationGenerationService service;
  late AppLocalizations localization;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.notification_test_${DateTime.now().microsecondsSinceEpoch}',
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

    sqliteService = SqliteService();
    await sqliteService.close();
    final db = await sqliteService.database;
    db.execute('''
      INSERT INTO missions (
        id, title, status, start_date, end_date, updated_at
      ) VALUES
        (1, 'Stale campaign', 'executing', '2026-12-01', '2027-01-10',
          '2026-12-24T09:00:00'),
        (2, 'Overdue campaign', 'executing', '2026-12-01', '2026-12-30',
          '2026-12-30T09:00:00'),
        (3, 'Completed campaign', 'completed', '2026-12-01', '2026-12-01',
          '2026-12-01T09:00:00')
    ''');
    db.execute('''
      INSERT INTO mosques (
        id, name, city, district, imam_name, imam_phone
      ) VALUES (6, 'Central mosque', 'Sanaa', 'North', 'Imam', '111')
    ''');
    db.execute('''
      INSERT INTO mission_tasks (
        id, mission_id, mosque_id, task_number, task_status, due_date
      ) VALUES
        (101, 1, 6, 1, 'pending', '2026-12-30'),
        (102, 1, 6, 2, 'pending', '2026-12-31'),
        (103, 1, 6, 3, 'completed', '2026-12-30'),
        (104, 1, 6, 4, 'cancelled', '2026-12-30')
    ''');
    db.execute(
      "INSERT INTO workers (id, name, phone) VALUES (1, 'Worker One', '111')",
    );
    db.execute(
      "INSERT INTO transporters (id, name, phone) "
      "VALUES (1, 'Transporter One', '222')",
    );
    final workerObligationId = _insertEntry(
      db,
      partyType: 'worker',
      partyId: 1,
      kind: 'obligation',
      amount: 100,
      dueDate: '2026-12-30',
      idempotencyKey: 'worker-obligation',
    );
    final workerPaymentId = _insertEntry(
      db,
      partyType: 'worker',
      partyId: 1,
      kind: 'payment',
      amount: 40,
      idempotencyKey: 'worker-payment',
    );
    db.execute(
      '''
      INSERT INTO settlement_allocation_events (
        payment_entry_id, obligation_entry_id, amount, event_type, created_at
      ) VALUES (?, ?, 40, 'allocation', '2026-12-30')
    ''',
      [workerPaymentId, workerObligationId],
    );
    _insertEntry(
      db,
      partyType: 'worker',
      partyId: 1,
      kind: 'obligation',
      amount: 20,
      dueDate: '2026-12-30',
      idempotencyKey: 'worker-open-obligation',
    );
    final transporterObligationId = _insertEntry(
      db,
      partyType: 'transporter',
      partyId: 1,
      kind: 'obligation',
      amount: 80,
      dueDate: '2026-12-30',
      idempotencyKey: 'transporter-obligation',
    );
    final transporterPaymentId = _insertEntry(
      db,
      partyType: 'transporter',
      partyId: 1,
      kind: 'payment',
      amount: 80,
      idempotencyKey: 'transporter-payment',
    );
    db.execute(
      '''
      INSERT INTO settlement_allocation_events (
        payment_entry_id, obligation_entry_id, amount, event_type, created_at
      ) VALUES (?, ?, 80, 'allocation', '2026-12-30')
    ''',
      [transporterPaymentId, transporterObligationId],
    );

    gateway = _FakeNotificationGateway();
    service = NotificationGenerationService(
      sqliteService: sqliteService,
      gateway: gateway,
    );
    localization = await AppLocalizations.delegate.load(const Locale('en'));
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await scratch.exists()) {
      await scratch.delete(recursive: true);
    }
  });

  test('evaluates overdue causes and reconciles notification cycles', () async {
    final db = await sqliteService.database;
    final now = DateTime(2026, 12, 31, 10);

    await service.refresh(
      localization: localization,
      notificationsEnabled: true,
      requestPermission: true,
      now: now,
    );

    var cycles = db.select('''
      SELECT cycle.rule_key, cycle.entity_id, cycle.closed_at,
        cycle.android_schedule_status, cycle.android_delivery_status,
        notification.type, notification.body
      FROM ${NotificationCyclesTable().tableName} cycle
      JOIN notifications notification ON notification.id = cycle.notification_id
      ORDER BY cycle.id
    ''');
    expect(cycles, hasLength(5));
    expect(cycles.map((row) => row['rule_key']).toSet(), {
      'stalled_campaign',
      'overdue_campaign',
      'overdue_task',
      'unpaid_worker',
    });
    expect(
      cycles.where((row) => row['rule_key'] == 'overdue_task'),
      hasLength(1),
    );
    final workerBodies = cycles
        .where((row) => row['type'] == 'unpaid_worker')
        .map((row) => row['body'] as String);
    expect(workerBodies.any((body) => body.contains('60.00')), isTrue);
    expect(workerBodies.any((body) => body.contains('20.00')), isTrue);
    expect(cycles.every((row) => row['closed_at'] == null), isTrue);
    expect(
      cycles.every((row) => row['android_schedule_status'] == 'scheduled'),
      isTrue,
    );
    expect(
      cycles.every((row) => row['android_delivery_status'] == 'unverified'),
      isTrue,
    );
    expect(
      db
          .select('SELECT status FROM missions WHERE id IN (1, 2)')
          .map((row) => row['status'])
          .toSet(),
      {'executing'},
    );
    expect(
      db
          .select('SELECT task_status FROM mission_tasks ORDER BY id')
          .map((row) => row['task_status'])
          .toList(),
      ['pending', 'pending', 'completed', 'cancelled'],
    );
    expect(gateway.permissionRequestCount, 1);
    expect(gateway.scheduledIds, hasLength(5));

    await service.refresh(
      localization: localization,
      notificationsEnabled: true,
      now: now,
    );
    expect(db.select('SELECT id FROM notifications'), hasLength(5));
    expect(db.select('SELECT id FROM notification_cycles'), hasLength(5));
    expect(gateway.permissionRequestCount, 1);

    await service.refresh(
      localization: localization,
      notificationsEnabled: false,
      now: now,
    );
    cycles = db.select(
      'SELECT android_schedule_status FROM notification_cycles',
    );
    expect(
      cycles.every((row) => row['android_schedule_status'] == 'disabled'),
      isTrue,
    );
    expect(gateway.cancelledIds, hasLength(5));

    await service.refresh(
      localization: localization,
      notificationsEnabled: true,
      now: now,
    );
    db.execute("UPDATE missions SET status = 'completed' WHERE id IN (1, 2)");
    db.execute(
      "UPDATE mission_tasks SET task_status = 'completed' WHERE id = 101",
    );
    final paymentId = _insertEntry(
      db,
      partyType: 'worker',
      partyId: 1,
      kind: 'payment',
      amount: 60,
      idempotencyKey: 'worker-final-payment',
    );
    final obligationId =
        db
                .select(
                  "SELECT id FROM settlement_entries "
                  "WHERE idempotency_key = 'worker-obligation'",
                )
                .single['id']
            as int;
    db.execute(
      '''
      INSERT INTO settlement_allocation_events (
        payment_entry_id, obligation_entry_id, amount, event_type, created_at
      ) VALUES (?, ?, 60, 'allocation', '2026-12-31')
    ''',
      [paymentId, obligationId],
    );
    final reversedObligationId =
        db
                .select(
                  "SELECT id FROM settlement_entries "
                  "WHERE idempotency_key = 'worker-open-obligation'",
                )
                .single['id']
            as int;
    _insertEntry(
      db,
      partyType: 'worker',
      partyId: 1,
      kind: 'payment',
      amount: 20,
      idempotencyKey: 'worker-obligation-reversal',
      effect: -1,
      reversesEntryId: reversedObligationId,
    );

    await service.refresh(
      localization: localization,
      notificationsEnabled: true,
      now: now,
    );
    cycles = db.select('SELECT closed_at FROM notification_cycles');
    expect(cycles.every((row) => row['closed_at'] != null), isTrue);

    db.execute(
      "UPDATE missions SET status = 'executing', updated_at = '2026-12-31T10:00:00' "
      'WHERE id = 2',
    );
    await service.refresh(
      localization: localization,
      notificationsEnabled: true,
      now: now,
    );
    expect(db.select('SELECT id FROM notification_cycles'), hasLength(6));
    expect(
      db.select(
        "SELECT id FROM notification_cycles WHERE rule_key = 'overdue_campaign'",
      ),
      hasLength(2),
    );
  });

  test(
    'tracks settlement notification cycles per independent obligation',
    () async {
      final db = await sqliteService.database;
      final firstObligationId =
          db
                  .select(
                    "SELECT id FROM settlement_entries "
                    "WHERE idempotency_key = 'worker-obligation'",
                  )
                  .single['id']
              as int;
      final secondObligationId =
          db
                  .select(
                    "SELECT id FROM settlement_entries "
                    "WHERE idempotency_key = 'worker-open-obligation'",
                  )
                  .single['id']
              as int;

      await service.refresh(
        localization: localization,
        notificationsEnabled: true,
        now: DateTime(2026, 12, 31, 10),
      );

      var cycles = db.select(
        "SELECT entity_id, closed_at FROM notification_cycles "
        "WHERE rule_key = 'unpaid_worker' ORDER BY entity_id",
      );
      expect(cycles, hasLength(2));
      expect(cycles.every((row) => row['closed_at'] == null), isTrue);

      final paymentId = _insertEntry(
        db,
        partyType: 'worker',
        partyId: 1,
        kind: 'payment',
        amount: 60,
        idempotencyKey: 'worker-first-obligation-payment',
      );
      db.execute(
        '''
        INSERT INTO settlement_allocation_events (
          payment_entry_id, obligation_entry_id, amount, event_type, created_at
        ) VALUES (?, ?, 60, 'allocation', '2026-12-31')
      ''',
        [paymentId, firstObligationId],
      );

      await service.refresh(
        localization: localization,
        notificationsEnabled: true,
        now: DateTime(2026, 12, 31, 10),
      );
      cycles = db.select(
        "SELECT entity_id, closed_at FROM notification_cycles "
        "WHERE rule_key = 'unpaid_worker' ORDER BY entity_id",
      );
      expect(cycles, hasLength(2));
      expect(cycles.first['entity_id'], firstObligationId);
      expect(cycles.first['closed_at'], isNotNull);
      expect(cycles.last['entity_id'], secondObligationId);
      expect(cycles.last['closed_at'], isNull);

      final thirdObligationId = _insertEntry(
        db,
        partyType: 'worker',
        partyId: 1,
        kind: 'obligation',
        amount: 15,
        dueDate: '2026-12-30',
        idempotencyKey: 'worker-third-obligation',
      );
      await service.refresh(
        localization: localization,
        notificationsEnabled: true,
        now: DateTime(2026, 12, 31, 10),
      );
      cycles = db.select(
        "SELECT entity_id, closed_at FROM notification_cycles "
        "WHERE rule_key = 'unpaid_worker' ORDER BY entity_id",
      );
      expect(cycles, hasLength(3));
      expect(cycles.last['entity_id'], thirdObligationId);
      expect(cycles.last['closed_at'], isNull);
    },
  );

  test(
    'records Android delivery as observed after notification interaction',
    () async {
      final db = await sqliteService.database;
      await service.refresh(
        localization: localization,
        notificationsEnabled: true,
        now: DateTime(2026, 12, 31, 10),
      );

      final cycleId =
          db
                  .select('SELECT id FROM notification_cycles ORDER BY id')
                  .first['id']
              as int;
      await gateway.respond(cycleId.toString());

      expect(
        db.select(
          'SELECT android_delivery_status FROM notification_cycles '
          'WHERE id = ?',
          [cycleId],
        ).single['android_delivery_status'],
        'observed',
      );
      expect(
        db
            .select(
              'SELECT android_delivery_status FROM notification_cycles '
              'WHERE id != ?',
              [cycleId],
            )
            .every((row) => row['android_delivery_status'] == 'unverified'),
        isTrue,
      );

      await service.refresh(
        localization: localization,
        notificationsEnabled: true,
        now: DateTime(2026, 12, 31, 10),
      );
      expect(
        db.select(
          'SELECT android_delivery_status FROM notification_cycles '
          'WHERE id = ?',
          [cycleId],
        ).single['android_delivery_status'],
        'observed',
      );
    },
  );

  test('rejects invalid or missing notification cycle payloads', () async {
    final db = await sqliteService.database;
    await service.refresh(
      localization: localization,
      notificationsEnabled: true,
      now: DateTime(2026, 12, 31, 10),
    );

    await expectLater(gateway.respond('not-a-cycle-id'), throwsFormatException);
    await expectLater(gateway.respond('999999'), throwsStateError);
    expect(
      db
          .select('SELECT android_delivery_status FROM notification_cycles')
          .every((row) => row['android_delivery_status'] == 'unverified'),
      isTrue,
    );
  });

  test(
    'permission denial keeps internal cycles but skips Android schedules',
    () async {
      final db = await sqliteService.database;
      gateway.permissionGranted = false;

      await service.refresh(
        localization: localization,
        notificationsEnabled: true,
        requestPermission: true,
        now: DateTime(2026, 12, 31, 10),
      );

      final cycles = db.select('''
      SELECT cycle.android_schedule_status, cycle.android_delivery_status
      FROM notification_cycles cycle
    ''');
      expect(cycles, hasLength(5));
      expect(
        cycles.every(
          (row) => row['android_schedule_status'] == 'permission_denied',
        ),
        isTrue,
      );
      expect(
        cycles.every((row) => row['android_delivery_status'] == 'unverified'),
        isTrue,
      );
      expect(db.select('SELECT id FROM notifications'), hasLength(5));
      expect(gateway.scheduledIds, isEmpty);
      expect(gateway.permissionRequestCount, 1);
    },
  );

  test('does not request notification permission without open cycles', () async {
    await sqliteService.close();
    final emptyScratch = Directory(
      '${Directory.current.path}/.notification_empty_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    await emptyScratch.create();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return emptyScratch.path;
          }
          return null;
        });
    final emptySqliteService = SqliteService();
    final emptyService = NotificationGenerationService(
      sqliteService: emptySqliteService,
      gateway: gateway,
    );
    try {
      await emptyService.refresh(
        localization: localization,
        notificationsEnabled: true,
        requestPermission: true,
        now: DateTime(2026, 12, 31, 10),
      );
      expect(gateway.permissionRequestCount, 0);
    } finally {
      await emptySqliteService.close();
      await emptyScratch.delete(recursive: true);
    }
  });
}

int _insertEntry(
  Database db, {
  required String partyType,
  required int partyId,
  required String kind,
  required double amount,
  required String idempotencyKey,
  String? dueDate,
  int effect = 1,
  int? reversesEntryId,
}) {
  db.execute(
    '''
    INSERT INTO settlement_entries (
      party_type, party_id, mission_id, entry_kind, amount, effect,
      due_date, source, idempotency_key, reverses_entry_id, created_at
    ) VALUES (?, ?, 1, ?, ?, ?, ?, 'notification_test', ?, ?, '2026-12-30')
  ''',
    [
      partyType,
      partyId,
      kind,
      amount,
      effect,
      dueDate,
      idempotencyKey,
      reversesEntryId,
    ],
  );
  return db.lastInsertRowId;
}

class _FakeNotificationGateway implements LocalNotificationGateway {
  int permissionRequestCount = 0;
  bool permissionGranted = true;
  final List<int> scheduledIds = [];
  final List<int> cancelledIds = [];
  Future<void> Function(String payload)? notificationResponseHandler;

  @override
  bool get isSupported => true;

  @override
  void setNotificationResponseHandler(
    Future<void> Function(String payload) handler,
  ) {
    notificationResponseHandler = handler;
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> requestPermission() async {
    permissionRequestCount++;
    return permissionGranted;
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    required String payload,
  }) async {
    scheduledIds.add(id);
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  Future<void> respond(String payload) async {
    final handler = notificationResponseHandler;
    if (handler == null) {
      throw StateError('Notification response handler is not registered.');
    }
    await handler(payload);
  }
}
