import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../../../core/database/sqlite_service.dart';
import '../../../../core/tables/notification_cycles_table.dart';
import '../../../../core/tables/notifications_table.dart';
import '../../../../l10n/app_localizations.dart';

class NotificationGenerationService {
  static const double _balanceEpsilon = 0.000001;

  final SqliteService _sqliteService;
  final LocalNotificationGateway _gateway;
  final int inactivityThresholdDays;

  NotificationGenerationService({
    required SqliteService sqliteService,
    required LocalNotificationGateway gateway,
    this.inactivityThresholdDays = 7,
  }) : _sqliteService = sqliteService,
       _gateway = gateway {
    if (inactivityThresholdDays < 1) {
      throw ArgumentError.value(
        inactivityThresholdDays,
        'inactivityThresholdDays',
        'Must be at least one day',
      );
    }
    _gateway.setNotificationResponseHandler(_markAndroidDeliveryObserved);
  }

  Future<void> initialize() => _gateway.initialize();

  Future<void> refresh({
    required AppLocalizations localization,
    required bool notificationsEnabled,
    bool requestPermission = false,
    DateTime? now,
  }) async {
    final currentTime = (now ?? DateTime.now()).toLocal();
    final db = await _sqliteService.database;
    final candidates = _evaluateCandidates(
      db: db,
      localization: localization,
      today: _calendarDate(currentTime),
    );
    final reconciliation = await _reconcile(candidates, currentTime);
    final errors = <Object>[];

    if (!_gateway.isSupported) {
      await _setScheduleStatus(reconciliation.openCycles, 'unsupported');
      return;
    }

    if (!notificationsEnabled) {
      await _cancelCycles(reconciliation.openCycles, 'disabled', errors);
      await _cancelCycles(reconciliation.closedCycles, 'cancelled', errors);
      _throwSchedulingErrors(errors);
      return;
    }

    await _cancelCycles(reconciliation.closedCycles, 'cancelled', errors);
    if (reconciliation.openCycles.isEmpty) {
      _throwSchedulingErrors(errors);
      return;
    }

    final permissionGranted = requestPermission
        ? await _gateway.requestPermission()
        : await _gateway.hasPermission();
    if (!permissionGranted) {
      await _cancelCycles(
        reconciliation.openCycles,
        'permission_denied',
        errors,
      );
      await _cancelCycles(reconciliation.closedCycles, 'cancelled', errors);
      _throwSchedulingErrors(errors);
      return;
    }

    for (final cycle in reconciliation.openCycles) {
      try {
        await _gateway.scheduleDaily(
          id: cycle.androidScheduleId,
          title: cycle.title,
          body: cycle.body,
          channelName: localization.localNotificationChannelName,
          channelDescription: localization.localNotificationChannelDescription,
          payload: cycle.id.toString(),
        );
        await _setScheduleStatus([cycle], 'scheduled');
      } catch (error) {
        await _setScheduleStatus([cycle], 'failed', error: error.toString());
        errors.add(error);
      }
    }
    _throwSchedulingErrors(errors);
  }

  Future<void> _markAndroidDeliveryObserved(String payload) async {
    final cycleId = int.tryParse(payload);
    if (cycleId == null || cycleId < 1) {
      throw FormatException('Invalid notification cycle payload: $payload');
    }

    final db = await _sqliteService.database;
    final table = NotificationCyclesTable();
    final cycle = db.select(
      'SELECT ${table.id} FROM ${table.tableName} WHERE ${table.id} = ?',
      [cycleId],
    );
    if (cycle.isEmpty) {
      throw StateError('Notification cycle $cycleId no longer exists.');
    }
    db.execute(
      'UPDATE ${table.tableName} SET ${table.androidDeliveryStatus} = ? '
      'WHERE ${table.id} = ?',
      ['observed', cycleId],
    );
  }

  List<_NotificationCandidate> _evaluateCandidates({
    required Database db,
    required AppLocalizations localization,
    required DateTime today,
  }) {
    final candidates = <_NotificationCandidate>[];
    final missions = db.select('''
      SELECT id, title, status, end_date, updated_at
      FROM missions
      WHERE is_deleted = 0
    ''');

    for (final mission in missions) {
      final missionId = mission['id'] as int;
      final title = mission['title'] as String;
      final status = mission['status'] as String;
      final isClosed =
          status == 'completed' ||
          status == 'canceled' ||
          status == 'cancelled';
      final endDate = mission['end_date'] as String?;
      if (!isClosed && endDate != null && _parseDate(endDate).isBefore(today)) {
        candidates.add(
          _NotificationCandidate(
            ruleKey: 'overdue_campaign',
            entityType: 'mission',
            entityId: missionId,
            type: 'overdue_campaign',
            title: localization.notificationTypeOverdueCampaign,
            body: localization.overdueCampaignNotificationBody(title),
            relatedId: missionId,
            relatedType: 'mission',
          ),
        );
      }

      final updatedAt = DateTime.parse(mission['updated_at'] as String);
      final inactiveThrough = _calendarDate(
        updatedAt,
      ).add(Duration(days: inactivityThresholdDays));
      if (!isClosed && !today.isBefore(inactiveThrough)) {
        candidates.add(
          _NotificationCandidate(
            ruleKey: 'stalled_campaign',
            entityType: 'mission',
            entityId: missionId,
            type: 'stalled_mission',
            title: localization.notificationTypeStalledMission,
            body: localization.stalledCampaignNotificationBody(
              title,
              inactivityThresholdDays,
            ),
            relatedId: missionId,
            relatedType: 'mission',
          ),
        );
      }
    }

    final tasks = db.select('''
      SELECT task.id, task.task_number, task.task_status, task.due_date,
        mission.title AS mission_title, mosque.name AS mosque_name
      FROM mission_tasks task
      JOIN missions mission ON mission.id = task.mission_id
      JOIN mosques mosque ON mosque.id = task.mosque_id
      WHERE task.is_deleted = 0
        AND mission.is_deleted = 0
        AND task.due_date IS NOT NULL
        AND task.task_status NOT IN ('completed', 'cancelled')
    ''');
    for (final task in tasks) {
      final dueDate = _parseDate(task['due_date'] as String);
      if (!dueDate.isBefore(today)) continue;

      final taskId = task['id'] as int;
      final taskNumber = task['task_number'] as int;
      final missionTitle = task['mission_title'] as String;
      final mosqueName = task['mosque_name'] as String;
      candidates.add(
        _NotificationCandidate(
          ruleKey: 'overdue_task',
          entityType: 'mission_task',
          entityId: taskId,
          type: 'overdue_task',
          title: localization.notificationTypeOverdueTask,
          body: localization.overdueTaskNotificationBody(
            taskNumber,
            mosqueName,
            missionTitle,
          ),
          relatedId: taskId,
          relatedType: 'missionTask',
        ),
      );
    }

    final obligations = db.select('''
      SELECT entry.id, entry.party_type, entry.party_id, entry.mission_id,
        entry.amount, entry.due_date, mission.title AS mission_title,
        CASE entry.party_type
          WHEN 'worker' THEN worker.name
          ELSE transporter.name
        END AS party_name,
        COALESCE((
          SELECT SUM(CASE allocation.event_type
            WHEN 'allocation' THEN allocation.amount
            ELSE -allocation.amount
          END)
          FROM settlement_allocation_events allocation
          JOIN settlement_entries payment
            ON payment.id = allocation.payment_entry_id
          WHERE allocation.obligation_entry_id = entry.id
            AND payment.party_type = entry.party_type
            AND payment.party_id = entry.party_id
            AND payment.mission_id = entry.mission_id
        ), 0) AS allocated_amount
      FROM settlement_entries entry
      JOIN missions mission ON mission.id = entry.mission_id
      LEFT JOIN settlement_entries reversal
        ON reversal.reverses_entry_id = entry.id
      LEFT JOIN workers worker
        ON entry.party_type = 'worker' AND worker.id = entry.party_id
      LEFT JOIN transporters transporter
        ON entry.party_type = 'transporter'
        AND transporter.id = entry.party_id
      WHERE entry.entry_kind = 'obligation'
        AND entry.effect = 1
        AND reversal.id IS NULL
        AND mission.is_deleted = 0
    ''');
    for (final entry in obligations) {
      final dueDate = _parseDate(entry['due_date'] as String);
      final remaining =
          (entry['amount'] as num).toDouble() -
          (entry['allocated_amount'] as num).toDouble();
      if (!dueDate.isBefore(today) || remaining <= _balanceEpsilon) {
        continue;
      }
      if (remaining < -_balanceEpsilon) {
        throw StateError(
          'Settlement obligation ${entry['id']} is over-allocated.',
        );
      }

      final partyType = entry['party_type'] as String;
      final partyName = entry['party_name'] as String? ?? '';
      final missionTitle = entry['mission_title'] as String;
      final amount = remaining.toStringAsFixed(2);
      final isWorker = partyType == 'worker';
      final notificationType = isWorker
          ? 'unpaid_worker'
          : 'unpaid_transporter';
      candidates.add(
        _NotificationCandidate(
          ruleKey: notificationType,
          entityType: '${partyType}_obligation',
          entityId: entry['id'] as int,
          type: notificationType,
          title: isWorker
              ? localization.notificationTypeUnpaidWorker
              : localization.notificationTypeUnpaidTransporter,
          body: isWorker
              ? localization.overdueWorkerSettlementNotificationBody(
                  partyName,
                  missionTitle,
                  amount,
                )
              : localization.overdueTransporterSettlementNotificationBody(
                  partyName,
                  missionTitle,
                  amount,
                ),
          relatedId: entry['party_id'] as int,
          relatedType: isWorker ? 'worker' : 'transporter',
        ),
      );
    }

    return candidates;
  }

  Future<_Reconciliation> _reconcile(
    List<_NotificationCandidate> candidates,
    DateTime now,
  ) async {
    final db = await _sqliteService.database;
    final notificationsTable = NotificationsTable();
    final cyclesTable = NotificationCyclesTable();
    final candidateByKey = {
      for (final candidate in candidates) candidate.key: candidate,
    };
    if (candidateByKey.length != candidates.length) {
      throw StateError('Notification evaluation produced duplicate causes.');
    }

    db.execute('BEGIN IMMEDIATE');
    try {
      final activeRows = db.select('''
        SELECT cycle.${cyclesTable.id}, cycle.${cyclesTable.ruleKey},
          cycle.${cyclesTable.entityType}, cycle.${cyclesTable.entityId},
          cycle.${cyclesTable.androidScheduleId},
          notification.${notificationsTable.id} AS notification_id,
          notification.${notificationsTable.title},
          notification.${notificationsTable.body}
        FROM ${cyclesTable.tableName} cycle
        JOIN ${notificationsTable.tableName} notification
          ON notification.${notificationsTable.id} =
            cycle.${cyclesTable.notificationId}
        WHERE cycle.${cyclesTable.closedAt} IS NULL
      ''');
      final closedCycles = <_NotificationCycle>[];

      for (final row in activeRows) {
        final key = _cycleKey(
          row[cyclesTable.ruleKey] as String,
          row[cyclesTable.entityType] as String,
          row[cyclesTable.entityId] as int,
        );
        final candidate = candidateByKey.remove(key);
        final cycle = _NotificationCycle(
          id: row[cyclesTable.id] as int,
          androidScheduleId: row[cyclesTable.androidScheduleId] as int,
          title: row[notificationsTable.title] as String,
          body: row[notificationsTable.body] as String,
        );
        if (candidate == null) {
          db.execute(
            'UPDATE ${cyclesTable.tableName} '
            'SET ${cyclesTable.closedAt} = ? '
            'WHERE ${cyclesTable.id} = ?',
            [now.toIso8601String(), cycle.id],
          );
          closedCycles.add(cycle);
          continue;
        }
        db.execute(
          'UPDATE ${notificationsTable.tableName} SET '
          '${notificationsTable.type} = ?, '
          '${notificationsTable.title} = ?, '
          '${notificationsTable.body} = ?, '
          '${notificationsTable.relatedId} = ?, '
          '${notificationsTable.relatedType} = ?, '
          '${notificationsTable.updatedAt} = ? '
          'WHERE ${notificationsTable.id} = ?',
          [
            candidate.type,
            candidate.title,
            candidate.body,
            candidate.relatedId,
            candidate.relatedType,
            now.toIso8601String(),
            row['notification_id'],
          ],
        );
      }

      for (final candidate in candidateByKey.values) {
        db.execute(
          'INSERT INTO ${notificationsTable.tableName} ('
          '${notificationsTable.type}, ${notificationsTable.title}, '
          '${notificationsTable.body}, ${notificationsTable.relatedId}, '
          '${notificationsTable.relatedType}, ${notificationsTable.createdAt}, '
          '${notificationsTable.updatedAt}) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [
            candidate.type,
            candidate.title,
            candidate.body,
            candidate.relatedId,
            candidate.relatedType,
            now.toIso8601String(),
            now.toIso8601String(),
          ],
        );
        final notificationId = db.lastInsertRowId;
        db.execute(
          'INSERT INTO ${cyclesTable.tableName} ('
          '${cyclesTable.ruleKey}, ${cyclesTable.entityType}, '
          '${cyclesTable.entityId}, ${cyclesTable.notificationId}, '
          '${cyclesTable.openedAt}, ${cyclesTable.androidScheduleId}) '
          'VALUES (?, ?, ?, ?, ?, ?)',
          [
            candidate.ruleKey,
            candidate.entityType,
            candidate.entityId,
            notificationId,
            now.toIso8601String(),
            notificationId,
          ],
        );
      }

      final openRows = db.select('''
        SELECT cycle.${cyclesTable.id}, cycle.${cyclesTable.androidScheduleId},
          notification.${notificationsTable.title},
          notification.${notificationsTable.body}
        FROM ${cyclesTable.tableName} cycle
        JOIN ${notificationsTable.tableName} notification
          ON notification.${notificationsTable.id} =
            cycle.${cyclesTable.notificationId}
        WHERE cycle.${cyclesTable.closedAt} IS NULL
        ORDER BY cycle.${cyclesTable.id}
      ''');
      db.execute('COMMIT');
      return _Reconciliation(
        openCycles: openRows
            .map(
              (row) => _NotificationCycle(
                id: row[cyclesTable.id] as int,
                androidScheduleId: row[cyclesTable.androidScheduleId] as int,
                title: row[notificationsTable.title] as String,
                body: row[notificationsTable.body] as String,
              ),
            )
            .toList(),
        closedCycles: closedCycles,
      );
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          StateError(
            'Notification cycle reconciliation failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> _cancelCycles(
    List<_NotificationCycle> cycles,
    String status,
    List<Object> errors,
  ) async {
    for (final cycle in cycles) {
      try {
        await _gateway.cancel(cycle.androidScheduleId);
        await _setScheduleStatus([cycle], status);
      } catch (error) {
        await _setScheduleStatus(
          [cycle],
          status == 'cancelled' ? 'cancel_failed' : 'failed',
          error: error.toString(),
        );
        errors.add(error);
      }
    }
  }

  Future<void> _setScheduleStatus(
    List<_NotificationCycle> cycles,
    String status, {
    String? error,
  }) async {
    if (cycles.isEmpty) return;
    final db = await _sqliteService.database;
    final table = NotificationCyclesTable();
    final update = db.prepare(
      'UPDATE ${table.tableName} SET ${table.androidScheduleStatus} = ?, '
      '${table.androidScheduledAt} = ?, ${table.androidError} = ? '
      'WHERE ${table.id} = ?',
    );
    try {
      for (final cycle in cycles) {
        update.execute([
          status,
          status == 'scheduled'
              ? DateTime.now().toLocal().toIso8601String()
              : null,
          error,
          cycle.id,
        ]);
      }
    } finally {
      update.close();
    }
  }

  void _throwSchedulingErrors(List<Object> errors) {
    if (errors.isNotEmpty) {
      throw NotificationSchedulingException(errors);
    }
  }

  DateTime _parseDate(String value) {
    final parsed = DateTime.parse(value);
    return _calendarDate(parsed);
  }

  DateTime _calendarDate(DateTime value) {
    final local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  String _cycleKey(String ruleKey, String entityType, int entityId) =>
      '$ruleKey\u001f$entityType\u001f$entityId';
}

abstract interface class LocalNotificationGateway {
  bool get isSupported;

  void setNotificationResponseHandler(
    Future<void> Function(String payload) handler,
  );
  Future<void> initialize();
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    required String payload,
  });
  Future<void> cancel(int id);
}

class FlutterLocalNotificationGateway implements LocalNotificationGateway {
  static const _timeZoneChannel = MethodChannel(
    'com.osm.carpets_tasks/notifications',
  );
  static const _channelId = 'carpets_tasks_local_reminders';

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;
  Future<void> Function(String payload)? _notificationResponseHandler;

  FlutterLocalNotificationGateway({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void setNotificationResponseHandler(
    Future<void> Function(String payload) handler,
  ) {
    _notificationResponseHandler = handler;
  }

  @override
  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    if (!isSupported) return;
    if (_notificationResponseHandler == null) {
      throw StateError('A notification response handler must be registered.');
    }
    timezone_data.initializeTimeZones();
    await _updateLocalTimeZone();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        unawaited(_handleNotificationResponse(response.payload));
      },
    );
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      await _handleNotificationResponse(
        launchDetails?.notificationResponse?.payload,
      );
    }
  }

  Future<void> _handleNotificationResponse(String? payload) async {
    if (payload == null) return;
    try {
      await _notificationResponseHandler!(payload);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'local notification response',
          context: ErrorDescription(
            'while recording a notification interaction',
          ),
        ),
      );
    }
  }

  @override
  Future<bool> hasPermission() async {
    if (!isSupported) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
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
    if (!isSupported) return;
    await _updateLocalTimeZone();
    final now = timezone.TZDateTime.now(timezone.local);
    var firstReminder = timezone.TZDateTime(
      timezone.local,
      now.year,
      now.month,
      now.day,
      9,
    );
    if (!firstReminder.isAfter(now)) {
      firstReminder = timezone.TZDateTime(
        timezone.local,
        now.year,
        now.month,
        now.day + 1,
        9,
      );
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      firstReminder,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id);

  Future<void> _updateLocalTimeZone() async {
    final timeZoneName = await _timeZoneChannel.invokeMethod<String>(
      'getLocalTimeZone',
    );
    if (timeZoneName == null || timeZoneName.isEmpty) {
      throw StateError('Android did not provide the local time zone.');
    }
    timezone.setLocalLocation(timezone.getLocation(timeZoneName));
  }
}

class NotificationSchedulingException implements Exception {
  final List<Object> errors;

  const NotificationSchedulingException(this.errors);

  @override
  String toString() =>
      'One or more Android notification operations failed: '
      '${errors.join('; ')}';
}

class _NotificationCandidate {
  final String ruleKey;
  final String entityType;
  final int entityId;
  final String type;
  final String title;
  final String body;
  final int relatedId;
  final String relatedType;

  const _NotificationCandidate({
    required this.ruleKey,
    required this.entityType,
    required this.entityId,
    required this.type,
    required this.title,
    required this.body,
    required this.relatedId,
    required this.relatedType,
  });

  String get key => '$ruleKey\u001f$entityType\u001f$entityId';
}

class _NotificationCycle {
  final int id;
  final int androidScheduleId;
  final String title;
  final String body;

  const _NotificationCycle({
    required this.id,
    required this.androidScheduleId,
    required this.title,
    required this.body,
  });
}

class _Reconciliation {
  final List<_NotificationCycle> openCycles;
  final List<_NotificationCycle> closedCycles;

  const _Reconciliation({required this.openCycles, required this.closedCycles});
}
