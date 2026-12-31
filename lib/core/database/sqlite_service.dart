import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:carpets_tasks/core/tables/donors_table.dart';
import 'package:carpets_tasks/core/tables/workers_table.dart';
import 'package:carpets_tasks/core/tables/transporters_table.dart';
import 'package:carpets_tasks/core/tables/worker_transactions_table.dart';
import 'package:carpets_tasks/core/tables/transporter_transactions_table.dart';
import 'package:carpets_tasks/core/tables/missions_table.dart';
import 'package:carpets_tasks/core/tables/mosques_table.dart';
import 'package:carpets_tasks/core/tables/mission_task_workers_table.dart';
import 'package:carpets_tasks/core/tables/cost_estimates_table.dart';
import 'package:carpets_tasks/core/tables/purchases_table.dart';
import 'package:carpets_tasks/core/tables/media_table.dart';
import 'package:carpets_tasks/core/tables/notifications_table.dart';
import 'package:carpets_tasks/core/tables/mission_tasks_table.dart';
import 'package:carpets_tasks/core/tables/mission_donors_table.dart';
import 'package:carpets_tasks/core/tables/donor_reconciliations_table.dart';

final class SqliteService {
  static SqliteService? _instance;
  static SqliteService get instance => _instance ??= const SqliteService._();
  const SqliteService._();
  factory SqliteService() => instance;

  static Database? _database;
  static const int _version = 18;
  static const int _minimumSupportedVersion = 16;
  static const String _dbName = 'carpets_tasks.db';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<String> getDatabasePath() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    return join(dbFolder.path, _dbName);
  }

  Future<void> close() async {
    if (_database != null) {
      _database!.close();
      _database = null;
    }
  }

  Future<void> validateDatabaseFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException('Database file not found', path);
    }

    Database? candidate;
    Database? expectedSchema;
    try {
      candidate = sqlite3.open(path, mode: OpenMode.readOnly);
      final integrity = candidate.select('PRAGMA integrity_check');
      if (integrity.isEmpty ||
          integrity.first.values.first?.toString().toLowerCase() != 'ok') {
        throw FormatException('SQLite integrity check failed');
      }
      final candidateVersion = candidate.userVersion;
      if (candidateVersion < _minimumSupportedVersion ||
          candidateVersion > _version) {
        throw FormatException(
          'Unsupported database version $candidateVersion; expected '
          '$_minimumSupportedVersion through $_version',
        );
      }

      expectedSchema = sqlite3.openInMemory();
      _onCreate(expectedSchema);
      if (candidateVersion < 17) {
        expectedSchema.execute(
          'DROP TABLE IF EXISTS '
          '${DonorReconciliationsTable().eventsTableName}',
        );
        expectedSchema.execute(
          'DROP TABLE IF EXISTS ${DonorReconciliationsTable().tableName}',
        );
      }
      if (candidateVersion < _version) {
        expectedSchema.execute('DROP TABLE IF EXISTS settlement_audit_events');
        expectedSchema.execute(
          'DROP TABLE IF EXISTS settlement_history_reviews',
        );
        expectedSchema.execute(
          'DROP TABLE IF EXISTS settlement_allocation_events',
        );
        expectedSchema.execute('DROP TABLE IF EXISTS settlement_entries');
      }
      final expectedTables = expectedSchema
          .select(
            "SELECT name FROM sqlite_master "
            "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          )
          .map((row) => row['name'] as String);

      for (final table in expectedTables) {
        final expectedColumns = expectedSchema.select(
          'PRAGMA table_info("$table")',
        );
        final actualColumns = {
          for (final column in candidate.select('PRAGMA table_info("$table")'))
            column['name'] as String: column,
        };
        for (final expectedColumn in expectedColumns) {
          final columnName = expectedColumn['name'] as String;
          final actualColumn = actualColumns[columnName];
          if (actualColumn == null ||
              actualColumn['type'].toString().toUpperCase() !=
                  expectedColumn['type'].toString().toUpperCase() ||
              actualColumn['notnull'] != expectedColumn['notnull'] ||
              actualColumn['pk'] != expectedColumn['pk']) {
            throw FormatException(
              'Database schema is incompatible: missing or invalid '
              '$table.$columnName',
            );
          }
        }
      }
    } on FormatException {
      rethrow;
    } on FileSystemException {
      rethrow;
    } catch (error) {
      throw FormatException('Invalid SQLite database: $error');
    } finally {
      candidate?.close();
      expectedSchema?.close();
    }
  }

  Future<void> replaceDatabaseAtomically(
    String stagedPath, {
    Future<void> Function(Database database)? verifyReplacement,
  }) async {
    await validateDatabaseFile(stagedPath);

    final databasePath = await getDatabasePath();
    final rollbackPath =
        '$databasePath.rollback_${DateTime.now().microsecondsSinceEpoch}';
    final sidecars = ['-wal', '-shm', '-journal'];
    final movedSidecars = <String>[];
    var originalMoved = false;
    var replacementInstalled = false;

    await close();
    try {
      final original = File(databasePath);
      if (!await original.exists()) {
        throw FileSystemException(
          'Current database file not found',
          databasePath,
        );
      }
      await original.rename(rollbackPath);
      originalMoved = true;

      for (final suffix in sidecars) {
        final sidecarPath = '$databasePath$suffix';
        final sidecar = File(sidecarPath);
        if (await sidecar.exists()) {
          await sidecar.rename('$rollbackPath$suffix');
          movedSidecars.add(suffix);
        }
      }

      await File(stagedPath).rename(databasePath);
      replacementInstalled = true;
      final restoredDatabase = await database;
      await verifyReplacement?.call(restoredDatabase);
      await validateDatabaseFile(databasePath);
    } catch (error) {
      Object? rollbackError;
      try {
        await close();
        final current = File(databasePath);
        if (replacementInstalled) {
          if (await current.exists()) {
            await current.delete();
          }
          for (final suffix in sidecars) {
            final sidecar = File('$databasePath$suffix');
            if (await sidecar.exists()) {
              await sidecar.delete();
            }
          }
        }

        if (originalMoved) {
          await File(rollbackPath).rename(databasePath);
          for (final suffix in movedSidecars) {
            await File('$rollbackPath$suffix').rename('$databasePath$suffix');
          }
          await database;
          await validateDatabaseFile(databasePath);
        }
      } catch (error) {
        rollbackError = error;
      }

      if (rollbackError != null) {
        throw StateError(
          'Database restore failed ($error); rollback failed ($rollbackError). '
          'The original database is retained at $rollbackPath.',
        );
      }
      rethrow;
    }

    for (final suffix in movedSidecars) {
      final sidecar = File('$rollbackPath$suffix');
      if (await sidecar.exists()) {
        try {
          await sidecar.delete();
        } catch (_) {}
      }
    }
    final rollback = File(rollbackPath);
    if (await rollback.exists()) {
      try {
        await rollback.delete();
      } catch (_) {}
    }
  }

  Future<Database> _initDb() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final path = join(dbFolder.path, _dbName);

    debugPrint('DATABASE PATH: $path');

    final db = sqlite3.open(path);

    // تفعيل المفاتيح الخارجية لضمان التكامل المرجعي.
    db.execute('PRAGMA foreign_keys = ON');

    final currentVersion = db.userVersion;

    try {
      if (currentVersion == 0) {
        _onCreate(db);
        db.userVersion = _version;
      } else if (currentVersion < _version) {
        _onUpgrade(db, currentVersion, _version);
        db.userVersion = _version;
      }
    } catch (_) {
      db.close();
      rethrow;
    }

    return db;
  }

  /// إنشاء جميع الجداول بترتيب الاعتمادية الصحيح.
  void _onCreate(Database db) {
    _createDonorsTable(db);
    _createWorkersTable(db);
    _createTransportersTable(db);
    _createMissionsTable(db);
    _createWorkerTransactionsTable(db);
    _createTransporterTransactionsTable(db);
    _createMosquesTable(db);
    _createMissionTasksTable(db);
    _createMissionTaskWorkersTable(db);
    _createCostEstimatesTable(db);
    _createPurchasesTable(db);
    _createMediaTable(db);
    _createNotificationsTable(db);
    _createMissionDonorsTable(db);
    _createDonorReconciliationTables(db);
    _createFinancialSettlementTables(db);
    _createIndexes(db);
    _createMissionTaskRouteOrderObjects(db);
  }

  void _createDonorsTable(Database db) {
    final table = DonorsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.name} TEXT NOT NULL,
        ${table.phone} TEXT NOT NULL,
        ${table.notes} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  void _createWorkersTable(Database db) {
    final table = WorkersTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.name} TEXT NOT NULL,
        ${table.phone} TEXT NOT NULL,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  void _createWorkerTransactionsTable(Database db) {
    final table = WorkerTransactionsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.workerId} INTEGER NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.type} TEXT NOT NULL CHECK(${table.type} IN ('advance', 'earning')),
        ${table.amount} REAL NOT NULL CHECK(${table.amount} > 0),
        ${table.description} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.workerId}) REFERENCES ${WorkersTable().tableName}(${WorkersTable().id}) ON DELETE CASCADE,
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createTransportersTable(Database db) {
    final table = TransportersTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.name} TEXT NOT NULL,
        ${table.phone} TEXT NOT NULL,
        ${table.type} TEXT,
        ${table.routes} TEXT,
        ${table.address} TEXT,
        ${table.notes} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  void _createTransporterTransactionsTable(Database db) {
    final table = TransporterTransactionsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.transporterId} INTEGER NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.type} TEXT NOT NULL CHECK(${table.type} IN ('advance', 'payment')),
        ${table.amount} REAL NOT NULL CHECK(${table.amount} > 0),
        ${table.description} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.transporterId}) REFERENCES ${TransportersTable().tableName}(${TransportersTable().id}) ON DELETE CASCADE,
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createMissionsTable(Database db) {
    _createMissionsTableNamed(db, MissionsTable().tableName);
  }

  static void _createMissionsTableNamed(Database db, String tableName) {
    final table = MissionsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.title} TEXT NOT NULL,
        ${table.description} TEXT,
        ${table.status} TEXT NOT NULL DEFAULT 'pendingApproval' CHECK(${table.status} IN ('surveying', 'estimating', 'pendingApproval', 'approved', 'purchasing', 'executing', 'settling', 'completed', 'canceled')),
        ${table.installationPricePerMeter} REAL NOT NULL DEFAULT 0 CHECK(${table.installationPricePerMeter} >= 0),
        ${table.totalBudget} REAL CHECK(${table.totalBudget} >= 0),
        ${table.receivedAmount} REAL CHECK(${table.receivedAmount} >= 0),
        ${table.startDate} TEXT,
        ${table.endDate} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  void _createMissionDonorsTable(Database db) {
    final table = MissionDonorsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.donorId} INTEGER NOT NULL,
        ${table.contributionAmount} REAL CHECK(${table.contributionAmount} >= 0),
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        UNIQUE(${table.missionId}, ${table.donorId}),
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE,
        FOREIGN KEY (${table.donorId}) REFERENCES ${DonorsTable().tableName}(${DonorsTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  static void _createDonorReconciliationTables(Database db) {
    final table = DonorReconciliationsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.missionTitle} TEXT NOT NULL,
        ${table.missionDonorsAmount} REAL NOT NULL CHECK(${table.missionDonorsAmount} >= 0),
        ${table.receivedAmount} REAL CHECK(${table.receivedAmount} >= 0),
        ${table.referenceSource} TEXT NOT NULL,
        ${table.comparisonSource} TEXT NOT NULL,
        ${table.status} TEXT NOT NULL CHECK(${table.status} IN ('matched', 'pending', 'reviewed')),
        ${table.reviewNote} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.eventsTableName} (
        ${table.eventId} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.reconciliationId} INTEGER NOT NULL,
        ${table.eventType} TEXT NOT NULL CHECK(${table.eventType} IN ('snapshot_created', 'reviewed')),
        ${table.previousStatus} TEXT,
        ${table.newStatus} TEXT NOT NULL,
        ${table.eventNote} TEXT,
        ${table.eventCreatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        FOREIGN KEY (${table.reconciliationId}) REFERENCES ${table.tableName}(${table.id}) ON DELETE CASCADE
      )
    ''');
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_donor_reconciliations_mission_id '
      'ON ${table.tableName}(${table.missionId}, ${table.id})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_donor_reconciliation_events_record_id '
      'ON ${table.eventsTableName}(${table.reconciliationId}, ${table.eventId})',
    );
  }

  static void _createFinancialSettlementTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS settlement_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        party_type TEXT NOT NULL CHECK(party_type IN ('worker', 'transporter')),
        party_id INTEGER NOT NULL CHECK(party_id > 0),
        mission_id INTEGER NOT NULL,
        entry_kind TEXT NOT NULL CHECK(entry_kind IN ('obligation', 'payment')),
        amount REAL NOT NULL CHECK(amount > 0),
        effect INTEGER NOT NULL DEFAULT 1 CHECK(effect IN (-1, 1)),
        due_date TEXT,
        source TEXT NOT NULL,
        note TEXT,
        idempotency_key TEXT NOT NULL UNIQUE,
        reverses_entry_id INTEGER UNIQUE,
        created_at TEXT NOT NULL,
        FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE RESTRICT,
        FOREIGN KEY (reverses_entry_id) REFERENCES settlement_entries(id)
          ON DELETE RESTRICT,
        CHECK(entry_kind != 'obligation' OR due_date IS NOT NULL)
      )
    ''');
    db.execute('''
      CREATE INDEX IF NOT EXISTS idx_settlement_entries_account
      ON settlement_entries(party_type, party_id, mission_id, entry_kind)
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS settlement_allocation_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        payment_entry_id INTEGER NOT NULL,
        obligation_entry_id INTEGER NOT NULL,
        amount REAL NOT NULL CHECK(amount > 0),
        event_type TEXT NOT NULL CHECK(event_type IN ('allocation', 'reversal')),
        reverses_event_id INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (payment_entry_id) REFERENCES settlement_entries(id)
          ON DELETE RESTRICT,
        FOREIGN KEY (obligation_entry_id) REFERENCES settlement_entries(id)
          ON DELETE RESTRICT,
        FOREIGN KEY (reverses_event_id)
          REFERENCES settlement_allocation_events(id) ON DELETE RESTRICT,
        CHECK(
          (event_type = 'allocation' AND reverses_event_id IS NULL) OR
          (event_type = 'reversal' AND reverses_event_id IS NOT NULL)
        )
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS settlement_history_reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        source_table TEXT NOT NULL CHECK(
          source_table IN ('worker_transactions', 'transporter_transactions')
        ),
        source_record_id INTEGER NOT NULL CHECK(source_record_id > 0),
        party_type TEXT NOT NULL CHECK(party_type IN ('worker', 'transporter')),
        party_id INTEGER NOT NULL CHECK(party_id > 0),
        mission_id INTEGER NOT NULL,
        source_reference TEXT NOT NULL,
        review_note TEXT NOT NULL,
        reviewed_at TEXT NOT NULL,
        UNIQUE(source_table, source_record_id)
      )
    ''');
    db.execute('''
      CREATE INDEX IF NOT EXISTS idx_settlement_allocations_account
      ON settlement_allocation_events(payment_entry_id, obligation_entry_id)
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS settlement_audit_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        event_type TEXT NOT NULL,
        entry_id INTEGER,
        allocation_event_id INTEGER,
        history_review_id INTEGER,
        source TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (entry_id) REFERENCES settlement_entries(id)
          ON DELETE RESTRICT,
        FOREIGN KEY (allocation_event_id)
          REFERENCES settlement_allocation_events(id) ON DELETE RESTRICT,
        FOREIGN KEY (history_review_id)
          REFERENCES settlement_history_reviews(id) ON DELETE RESTRICT
      )
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_entries_no_update
      BEFORE UPDATE ON settlement_entries
      BEGIN
        SELECT RAISE(ABORT, 'Settlement entries are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_entries_no_delete
      BEFORE DELETE ON settlement_entries
      BEGIN
        SELECT RAISE(ABORT, 'Settlement entries are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_allocations_no_update
      BEFORE UPDATE ON settlement_allocation_events
      BEGIN
        SELECT RAISE(ABORT, 'Settlement allocation events are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_allocations_no_delete
      BEFORE DELETE ON settlement_allocation_events
      BEGIN
        SELECT RAISE(ABORT, 'Settlement allocation events are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_audit_no_update
      BEFORE UPDATE ON settlement_audit_events
      BEGIN
        SELECT RAISE(ABORT, 'Settlement audit events are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_audit_no_delete
      BEFORE DELETE ON settlement_audit_events
      BEGIN
        SELECT RAISE(ABORT, 'Settlement audit events are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_history_reviews_no_update
      BEFORE UPDATE ON settlement_history_reviews
      BEGIN
        SELECT RAISE(ABORT, 'Historical settlement reviews are append-only');
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_settlement_history_reviews_no_delete
      BEFORE DELETE ON settlement_history_reviews
      BEGIN
        SELECT RAISE(ABORT, 'Historical settlement reviews are append-only');
      END
    ''');
  }

  static void migrateFinancialSettlement(Database db) {
    db.execute('BEGIN IMMEDIATE');
    try {
      _createFinancialSettlementTables(db);
      if (db.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw StateError(
          'Financial settlement migration found foreign-key violations',
        );
      }
      db.execute('COMMIT');
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          StateError(
            'Financial settlement migration failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  void _createMosquesTable(Database db) {
    final table = MosquesTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.name} TEXT NOT NULL,
        ${table.city} TEXT NOT NULL,
        ${table.district} TEXT NOT NULL,
        ${table.village} TEXT,
        ${table.latitude} REAL,
        ${table.longitude} REAL,
        ${table.imamName} TEXT NOT NULL,
        ${table.imamPhone} TEXT NOT NULL,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  void _createMissionTasksTable(Database db) {
    final table = MissionTasksTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.mosqueId} INTEGER NOT NULL,
        ${table.priority} TEXT NOT NULL DEFAULT 'normal' CHECK(${table.priority} IN ('important', 'normal')),
        ${table.carpetArea} REAL NOT NULL DEFAULT 0 CHECK(${table.carpetArea} >= 0),
        ${table.insulationArea} REAL NOT NULL DEFAULT 0 CHECK(${table.insulationArea} >= 0),
        ${table.glueCount} INTEGER NOT NULL DEFAULT 0 CHECK(${table.glueCount} >= 0),
        ${table.deliveredCarpetArea} REAL DEFAULT 0 CHECK(${table.deliveredCarpetArea} >= 0),
        ${table.deliveredInsulationArea} REAL DEFAULT 0 CHECK(${table.deliveredInsulationArea} >= 0),
        ${table.deliveredGlueCount} INTEGER DEFAULT 0 CHECK(${table.deliveredGlueCount} >= 0),
        ${table.taskNumber} INTEGER,
        ${table.taskStatus} TEXT NOT NULL DEFAULT 'pending' CHECK(${table.taskStatus} IN ('pending', 'inProgress', 'completed')),
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE,
        FOREIGN KEY (${table.mosqueId}) REFERENCES ${MosquesTable().tableName}(${MosquesTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createMissionTaskWorkersTable(Database db) {
    final table = MissionTaskWorkersTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionTaskId} INTEGER NOT NULL,
        ${table.workerId} INTEGER NOT NULL,
        ${table.assignedArea} REAL CHECK(${table.assignedArea} >= 0),
        ${table.earnedAmount} REAL CHECK(${table.earnedAmount} >= 0),
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        UNIQUE(${table.missionTaskId}, ${table.workerId}),
        FOREIGN KEY (${table.missionTaskId}) REFERENCES ${MissionTasksTable().tableName}(${MissionTasksTable().id}) ON DELETE CASCADE,
        FOREIGN KEY (${table.workerId}) REFERENCES ${WorkersTable().tableName}(${WorkersTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createCostEstimatesTable(Database db) {
    final table = CostEstimatesTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionId} INTEGER NOT NULL UNIQUE,
        ${table.carpetPricePerMeter} REAL NOT NULL DEFAULT 0 CHECK(${table.carpetPricePerMeter} >= 0),
        ${table.insulationPricePerMeter} REAL NOT NULL DEFAULT 0 CHECK(${table.insulationPricePerMeter} >= 0),
        ${table.gluePricePerUnit} REAL NOT NULL DEFAULT 0 CHECK(${table.gluePricePerUnit} >= 0),
        ${table.installationPricePerMeter} REAL NOT NULL DEFAULT 0 CHECK(${table.installationPricePerMeter} >= 0),
        ${table.transportCost} REAL NOT NULL DEFAULT 0 CHECK(${table.transportCost} >= 0),
        ${table.workerTransportCost} REAL NOT NULL DEFAULT 0 CHECK(${table.workerTransportCost} >= 0),
        ${table.notes} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createPurchasesTable(Database db) {
    final table = PurchasesTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.materialType} TEXT NOT NULL CHECK(${table.materialType} IN ('carpet', 'insulation', 'glue')),
        ${table.quantity} REAL NOT NULL CHECK(${table.quantity} > 0),
        ${table.unitPrice} REAL NOT NULL CHECK(${table.unitPrice} >= 0),
        ${table.totalPrice} REAL NOT NULL CHECK(${table.totalPrice} >= 0),
        ${table.supplierName} TEXT,
        ${table.notes} TEXT,
        ${table.purchaseDate} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.missionId}) REFERENCES ${MissionsTable().tableName}(${MissionsTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createMediaTable(Database db) {
    final table = MediaTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.mosqueId} INTEGER NOT NULL,
        ${table.type} TEXT NOT NULL CHECK(${table.type} IN ('image', 'video')),
        ${table.filePath} TEXT NOT NULL,
        ${table.caption} TEXT,
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.mosqueId}) REFERENCES ${MosquesTable().tableName}(${MosquesTable().id}) ON DELETE CASCADE
      )
    ''');
  }

  void _createNotificationsTable(Database db) {
    final table = NotificationsTable();
    db.execute('''
      CREATE TABLE IF NOT EXISTS ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.type} TEXT NOT NULL,
        ${table.title} TEXT NOT NULL,
        ${table.body} TEXT NOT NULL,
        ${table.relatedId} INTEGER,
        ${table.relatedType} TEXT,
        ${table.isRead} INTEGER NOT NULL DEFAULT 0 CHECK(${table.isRead} IN (0, 1)),
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  void _createIndexes(Database db) {
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mission_donors_mission_id ON ${MissionDonorsTable().tableName}(${MissionDonorsTable().missionId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mission_donors_donor_id ON ${MissionDonorsTable().tableName}(${MissionDonorsTable().donorId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mission_tasks_mission_id ON ${MissionTasksTable().tableName}(${MissionTasksTable().missionId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mission_tasks_mosque_id ON ${MissionTasksTable().tableName}(${MissionTasksTable().mosqueId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mission_task_workers_task_id ON ${MissionTaskWorkersTable().tableName}(${MissionTaskWorkersTable().missionTaskId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mission_task_workers_worker_id ON ${MissionTaskWorkersTable().tableName}(${MissionTaskWorkersTable().workerId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_media_mosque_id ON ${MediaTable().tableName}(${MediaTable().mosqueId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_cost_estimates_mission_id ON ${CostEstimatesTable().tableName}(${CostEstimatesTable().missionId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_purchases_mission_id ON ${PurchasesTable().tableName}(${PurchasesTable().missionId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_worker_transactions_worker_id ON ${WorkerTransactionsTable().tableName}(${WorkerTransactionsTable().workerId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_worker_transactions_mission_id ON ${WorkerTransactionsTable().tableName}(${WorkerTransactionsTable().missionId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_transporter_transactions_transporter_id ON ${TransporterTransactionsTable().tableName}(${TransporterTransactionsTable().transporterId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_transporter_transactions_mission_id ON ${TransporterTransactionsTable().tableName}(${TransporterTransactionsTable().missionId})',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON ${NotificationsTable().tableName}(${NotificationsTable().isRead})',
    );
  }

  void _safeAddColumn(
    Database db,
    String tableName,
    String columnName,
    String columnDef,
  ) {
    try {
      db.execute('ALTER TABLE $tableName ADD COLUMN $columnName $columnDef');
    } catch (e) {
      debugPrint('Column $columnName might already exist in $tableName: $e');
    }
  }

  /// ترقية قاعدة البيانات بين الإصدارات.
  void _onUpgrade(Database db, int oldVersion, int newVersion) {
    if (oldVersion < 2) {
      _createMissionsTable(db);
    }
    if (oldVersion < 3) {
      db.execute('DROP TABLE IF EXISTS missions');
      _createMissionsTable(db);
    }
    if (oldVersion < 4) {
      _createMosquesTable(db);
      _createMissionTaskWorkersTable(db);
    }
    if (oldVersion < 5) {
      _createCostEstimatesTable(db);
    }
    if (oldVersion < 6) {
      _createPurchasesTable(db);
    }
    if (oldVersion < 7) {
      _createMediaTable(db);
    }
    if (oldVersion < 8) {
      _createNotificationsTable(db);
    }
    if (oldVersion < 9) {
      db.execute('DROP TABLE IF EXISTS missions');
      _createMissionsTable(db);
    }
    if (oldVersion < 10) {
      // 1. Add notes to transporters
      _safeAddColumn(db, 'transporters', 'notes', 'TEXT');

      // 2. Add standard audit columns to all tables
      final auditTables = [
        'donors',
        'workers',
        'transporters',
        'missions',
        'mosques',
        'mosque_workers',
        'cost_estimates',
        'purchases',
        'media',
        'notifications',
        'worker_transactions',
        'transporter_transactions',
      ];

      for (final table in auditTables) {
        _safeAddColumn(
          db,
          table,
          'updated_at',
          "TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime'))",
        );
        _safeAddColumn(db, table, 'is_deleted', 'INTEGER NOT NULL DEFAULT 0');
      }

      // Add created_at where missing
      _safeAddColumn(
        db,
        'mosque_workers',
        'created_at',
        "TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime'))",
      );
      _safeAddColumn(
        db,
        'cost_estimates',
        'created_at',
        "TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime'))",
      );
      _safeAddColumn(
        db,
        'purchases',
        'created_at',
        "TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime'))",
      );

      // Add related_type to notifications
      _safeAddColumn(db, 'notifications', 'related_type', 'TEXT');

      // 3. Fix status discrepancy in missions
      try {
        db.execute(
          "UPDATE missions SET status = 'pendingApproval' WHERE status = 'surveying'",
        );
      } catch (e) {
        debugPrint('Failed to update missions status: $e');
      }

      // 4. Create all indexes
      try {
        _createIndexes(db);
      } catch (e) {
        debugPrint('Failed to create indexes during upgrade: $e');
      }
    }
    if (oldVersion < 11) {
      // 1. إنشاء جدول mission_tasks الجديد
      _createMissionTasksTable(db);

      // 2. نقل البيانات من جدول mosques إلى mission_tasks
      try {
        db.execute('''
          INSERT INTO ${MissionTasksTable().tableName}
            (${MissionTasksTable().missionId}, ${MissionTasksTable().mosqueId},
             ${MissionTasksTable().priority}, ${MissionTasksTable().carpetArea},
             ${MissionTasksTable().insulationArea}, ${MissionTasksTable().glueCount},
             ${MissionTasksTable().deliveredCarpetArea}, ${MissionTasksTable().deliveredInsulationArea},
             ${MissionTasksTable().deliveredGlueCount}, ${MissionTasksTable().taskNumber},
             ${MissionTasksTable().taskStatus}, ${MissionTasksTable().createdAt},
             ${MissionTasksTable().updatedAt}, ${MissionTasksTable().isDeleted})
          SELECT mission_id, id, priority, carpet_area, insulation_area, glue_count,
                 delivered_carpet_area, delivered_insulation_area, delivered_glue_count,
                 task_number, task_status, created_at, updated_at, is_deleted
          FROM mosques
        ''');
      } catch (e) {
        debugPrint('Failed to migrate data to mission_tasks: $e');
      }

      // 3. إعادة بناء جدول mosques بدون أعمدة المهمة
      try {
        db.execute('ALTER TABLE mosques RENAME TO mosques_old');
        _createMosquesTable(db);
        db.execute('''
          INSERT INTO mosques (id, name, city, district, village, latitude, longitude,
                               imam_name, imam_phone, created_at, updated_at, is_deleted)
          SELECT id, name, city, district, village, latitude, longitude,
                 imam_name, imam_phone, created_at, updated_at, is_deleted
          FROM mosques_old
        ''');
        db.execute('DROP TABLE mosques_old');
      } catch (e) {
        debugPrint('Failed to rebuild mosques table: $e');
      }

      // 4. إنشاء الفهارس الجديدة
      try {
        db.execute(
          'CREATE INDEX IF NOT EXISTS idx_mission_tasks_mission_id ON ${MissionTasksTable().tableName}(${MissionTasksTable().missionId})',
        );
        db.execute(
          'CREATE INDEX IF NOT EXISTS idx_mission_tasks_mosque_id ON ${MissionTasksTable().tableName}(${MissionTasksTable().mosqueId})',
        );
      } catch (e) {
        debugPrint('Failed to create mission_tasks indexes: $e');
      }

      // 5. حذف الفهرس القديم
      try {
        db.execute('DROP INDEX IF EXISTS idx_mosques_mission_id');
      } catch (e) {
        debugPrint('Failed to drop old index: $e');
      }
    }

    if (oldVersion < 12) {
      // 1. إنشاء جدول mission_donors الجديد
      _createMissionDonorsTable(db);

      // 2. نقل العلاقات القديمة من missions إلى mission_donors
      try {
        // نستخدم received_amount كمساهمة مبدئية لفاعل الخير في هذه المهمة
        db.execute('''
          INSERT INTO ${MissionDonorsTable().tableName}
            (${MissionDonorsTable().missionId}, ${MissionDonorsTable().donorId},
             ${MissionDonorsTable().contributionAmount}, ${MissionDonorsTable().createdAt},
             ${MissionDonorsTable().updatedAt}, ${MissionDonorsTable().isDeleted})
          SELECT id, donor_id, received_amount, created_at, updated_at, is_deleted
          FROM missions
          WHERE donor_id IS NOT NULL
        ''');
      } catch (e) {
        debugPrint('Failed to migrate data to mission_donors: $e');
      }

      // 3. إعادة بناء جدول missions بدون عمود donor_id المباشر
      try {
        db.execute('ALTER TABLE missions RENAME TO missions_old');
        _createMissionsTable(db);
        db.execute('''
          INSERT INTO missions (id, title, description, status, installation_price_per_meter,
                                total_budget, received_amount, start_date, end_date,
                                created_at, updated_at, is_deleted)
          SELECT id, title, description, status, installation_price_per_meter,
                 total_budget, received_amount, start_date, end_date,
                 created_at, updated_at, is_deleted
          FROM missions_old
        ''');
        db.execute('DROP TABLE missions_old');
      } catch (e) {
        debugPrint('Failed to rebuild missions table: $e');
      }

      // 4. إنشاء الفهارس لجدول mission_donors وحذف الفهرس القديم
      try {
        db.execute(
          'CREATE INDEX IF NOT EXISTS idx_mission_donors_mission_id ON ${MissionDonorsTable().tableName}(${MissionDonorsTable().missionId})',
        );
        db.execute(
          'CREATE INDEX IF NOT EXISTS idx_mission_donors_donor_id ON ${MissionDonorsTable().tableName}(${MissionDonorsTable().donorId})',
        );
        db.execute('DROP INDEX IF EXISTS idx_missions_donor_id');
      } catch (e) {
        debugPrint('Failed to update indexes for mission_donors: $e');
      }
    }

    if (oldVersion < 13) {
      // 1. إنشاء جدول mission_task_workers الجديد
      _createMissionTaskWorkersTable(db);

      // 2. نقل البيانات من mosque_workers القديم إلى mission_task_workers
      try {
        db.execute('''
          INSERT INTO ${MissionTaskWorkersTable().tableName}
            (${MissionTaskWorkersTable().missionTaskId}, ${MissionTaskWorkersTable().workerId},
             ${MissionTaskWorkersTable().assignedArea}, ${MissionTaskWorkersTable().earnedAmount},
             ${MissionTaskWorkersTable().createdAt}, ${MissionTaskWorkersTable().updatedAt},
             ${MissionTaskWorkersTable().isDeleted})
          SELECT mt.id, mw.worker_id, mw.assigned_area, mw.earned_amount,
                 mw.created_at, mw.updated_at, mw.is_deleted
          FROM mosque_workers mw
          JOIN mission_tasks mt ON mt.mosque_id = mw.mosque_id
        ''');
      } catch (e) {
        debugPrint('Failed to migrate data to mission_task_workers: $e');
      }

      // 3. حذف جدول mosque_workers القديم
      try {
        db.execute('DROP TABLE IF EXISTS mosque_workers');
      } catch (e) {
        debugPrint('Failed to drop old mosque_workers table: $e');
      }

      // 4. إنشاء الفهارس لجدول mission_task_workers وحذف الفهارس القديمة
      try {
        db.execute(
          'CREATE INDEX IF NOT EXISTS idx_mission_task_workers_task_id ON ${MissionTaskWorkersTable().tableName}(${MissionTaskWorkersTable().missionTaskId})',
        );
        db.execute(
          'CREATE INDEX IF NOT EXISTS idx_mission_task_workers_worker_id ON ${MissionTaskWorkersTable().tableName}(${MissionTaskWorkersTable().workerId})',
        );
        db.execute('DROP INDEX IF EXISTS idx_mosque_workers_mosque_id');
        db.execute('DROP INDEX IF EXISTS idx_mosque_workers_worker_id');
      } catch (e) {
        debugPrint('Failed to update indexes for mission_task_workers: $e');
      }
    }

    if (oldVersion < 14) {
      migratePurchaseMaterialTypes(db);
    }
    if (oldVersion < 15) {
      migrateMissionStatusWorkflow(db);
    }
    if (oldVersion < 16) {
      migrateMissionTaskRouteOrder(db);
    }
    if (oldVersion < 17) {
      migrateDonorReconciliations(db);
    }
    if (oldVersion < 18) {
      migrateFinancialSettlement(db);
    }
  }

  static void migrateDonorReconciliations(Database db) {
    db.execute('BEGIN IMMEDIATE');
    try {
      _createDonorReconciliationTables(db);
      db.execute('COMMIT');
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          StateError(
            'Donor reconciliation migration failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Normalizes visit numbers and installs route-order maintenance from v15 onward.
  static void migrateMissionTaskRouteOrder(Database db) {
    final tableExists = db.select(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'mission_tasks'",
    );
    if (tableExists.isEmpty) {
      throw StateError('Route-order migration requires mission_tasks');
    }

    db.execute('BEGIN IMMEDIATE');
    try {
      final originalCount =
          db
                  .select('SELECT COUNT(*) AS count FROM mission_tasks')
                  .first['count']
              as int;
      final columns = db
          .select('PRAGMA table_info(mission_tasks)')
          .map((row) => row['name'] as String)
          .toSet();
      const requiredColumns = {'id', 'mission_id', 'task_number', 'is_deleted'};
      final missingColumns = requiredColumns.difference(columns);
      if (missingColumns.isNotEmpty) {
        throw StateError(
          'Route-order migration is missing columns: '
          '${missingColumns.join(', ')}',
        );
      }

      final activeTasks = db.select('''
        SELECT id, mission_id
        FROM mission_tasks
        WHERE is_deleted = 0
        ORDER BY mission_id,
          CASE WHEN task_number IS NULL THEN 1 ELSE 0 END,
          task_number,
          id
      ''');
      var previousMissionId = -1;
      var nextTaskNumber = 0;
      final updateTaskNumber = db.prepare(
        'UPDATE mission_tasks SET task_number = ? WHERE id = ?',
      );
      try {
        for (final task in activeTasks) {
          final missionId = task['mission_id'] as int;
          if (missionId != previousMissionId) {
            previousMissionId = missionId;
            nextTaskNumber = 0;
          }
          nextTaskNumber++;
          updateTaskNumber.execute([nextTaskNumber, task['id']]);
        }
      } finally {
        updateTaskNumber.close();
      }

      _createMissionTaskRouteOrderObjects(db);

      final migratedCount =
          db
                  .select('SELECT COUNT(*) AS count FROM mission_tasks')
                  .first['count']
              as int;
      if (migratedCount != originalCount) {
        throw StateError('Route-order migration changed the task count');
      }
      final invalidSequences = db.select('''
        SELECT mission_id
        FROM mission_tasks
        WHERE is_deleted = 0
        GROUP BY mission_id
        HAVING MIN(task_number) != 1 OR MAX(task_number) != COUNT(*)
      ''');
      if (invalidSequences.isNotEmpty) {
        throw StateError('Route-order migration produced an invalid sequence');
      }
      if (db.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw StateError('Route-order migration found foreign-key violations');
      }

      db.execute('COMMIT');
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          StateError(
            'Route-order migration failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  static void _createMissionTaskRouteOrderObjects(Database db) {
    db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS idx_mission_tasks_mission_task_number
      ON mission_tasks(mission_id, task_number)
      WHERE is_deleted = 0
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_mission_tasks_append_route_number
      AFTER INSERT ON mission_tasks
      WHEN NEW.is_deleted = 0
      BEGIN
        UPDATE mission_tasks
        SET task_number = COALESCE(
          (SELECT MAX(task_number) FROM mission_tasks
           WHERE mission_id = NEW.mission_id
             AND is_deleted = 0
             AND id != NEW.id),
          0
        ) + 1
        WHERE id = NEW.id;
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_mission_tasks_compact_route_on_delete
      AFTER DELETE ON mission_tasks
      WHEN OLD.is_deleted = 0 AND OLD.task_number IS NOT NULL
      BEGIN
        UPDATE mission_tasks
        SET task_number = -task_number
        WHERE mission_id = OLD.mission_id
          AND is_deleted = 0
          AND task_number > OLD.task_number;
        UPDATE mission_tasks
        SET task_number = -task_number - 1
        WHERE mission_id = OLD.mission_id
          AND is_deleted = 0
          AND task_number < 0;
      END
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_mission_tasks_compact_route_on_soft_delete
      AFTER UPDATE OF is_deleted ON mission_tasks
      WHEN OLD.is_deleted = 0
        AND NEW.is_deleted != 0
        AND NEW.task_number IS NOT NULL
      BEGIN
        UPDATE mission_tasks
        SET task_number = -task_number
        WHERE mission_id = NEW.mission_id
          AND is_deleted = 0
          AND task_number > NEW.task_number;
        UPDATE mission_tasks
        SET task_number = -task_number - 1
        WHERE mission_id = NEW.mission_id
          AND is_deleted = 0
          AND task_number < 0;
      END
    ''');
  }

  /// Rebuilds missions with the approved workflow states while retaining all
  /// existing rows, including the legacy `canceled` state.
  static void migrateMissionStatusWorkflow(Database db) {
    final foreignKeysEnabled =
        db.select('PRAGMA foreign_keys').first.values.first == 1;
    if (foreignKeysEnabled) {
      db.execute('PRAGMA foreign_keys = OFF');
    }

    db.execute('BEGIN IMMEDIATE');
    try {
      final table = MissionsTable();
      const replacementTable = 'missions_v15';
      db.execute('DROP TABLE IF EXISTS $replacementTable');
      _createMissionsTableNamed(db, replacementTable);
      db.execute('''
        INSERT INTO $replacementTable (
          ${table.id}, ${table.title}, ${table.description}, ${table.status},
          ${table.installationPricePerMeter}, ${table.totalBudget},
          ${table.receivedAmount}, ${table.startDate}, ${table.endDate},
          ${table.createdAt}, ${table.updatedAt}, ${table.isDeleted}
        )
        SELECT
          ${table.id}, ${table.title}, ${table.description}, ${table.status},
          ${table.installationPricePerMeter}, ${table.totalBudget},
          ${table.receivedAmount}, ${table.startDate}, ${table.endDate},
          ${table.createdAt}, ${table.updatedAt}, ${table.isDeleted}
        FROM ${table.tableName}
      ''');
      db.execute('DROP TABLE ${table.tableName}');
      db.execute('ALTER TABLE $replacementTable RENAME TO ${table.tableName}');
      db.execute('COMMIT');
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          StateError(
            'Mission status migration failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      if (foreignKeysEnabled) {
        db.execute('PRAGMA foreign_keys = ON');
      }
    }
  }

  /// Migrates v13 purchase material values without coercing unknown legacy values.
  /// The original rows are retained in a backup table and the database version
  /// remains unchanged if this operation aborts.
  static void migratePurchaseMaterialTypes(Database db) {
    db.execute('BEGIN IMMEDIATE');
    try {
      db.execute('''
        CREATE TABLE IF NOT EXISTS purchases_v13_backup AS
        SELECT * FROM purchases
      ''');
      db.execute('''
        CREATE TABLE IF NOT EXISTS purchases_material_type_migration (
          legacy_value TEXT NOT NULL,
          canonical_value TEXT NOT NULL,
          PRIMARY KEY (legacy_value)
        )
      ''');

      final unknown = db.select(
        "SELECT DISTINCT material_type FROM purchases "
        "WHERE material_type NOT IN ('carpet', 'سجاد', 'insulation', 'عازل', 'glue', 'غراء') "
        "ORDER BY material_type",
      );
      if (unknown.isNotEmpty) {
        final values = unknown
            .map((row) => row['material_type']?.toString() ?? '<NULL>')
            .join(', ');
        throw StateError(
          'Purchase material migration aborted; unmapped v13 values: $values',
        );
      }

      db.execute(
        "INSERT OR REPLACE INTO purchases_material_type_migration "
        "(legacy_value, canonical_value) VALUES "
        "('carpet', 'carpet'), ('سجاد', 'carpet'), "
        "('insulation', 'insulation'), ('عازل', 'insulation'), "
        "('glue', 'glue'), ('غراء', 'glue')",
      );

      db.execute('ALTER TABLE purchases RENAME TO purchases_v13_migration');
      _createPurchasesTableFromDatabase(db);

      db.execute('''
        INSERT INTO purchases (
          id, mission_id, material_type, quantity, unit_price, total_price,
          supplier_name, notes, purchase_date, created_at, updated_at, is_deleted
        )
        SELECT
          id, mission_id,
          CASE material_type
            WHEN 'سجاد' THEN 'carpet'
            WHEN 'عازل' THEN 'insulation'
            WHEN 'غراء' THEN 'glue'
            ELSE material_type
          END,
          quantity, unit_price, total_price, supplier_name, notes,
          purchase_date, created_at, updated_at, is_deleted
        FROM purchases_v13_migration
      ''');

      db.execute('DROP TABLE purchases_v13_migration');
      db.execute(
        'CREATE INDEX IF NOT EXISTS idx_purchases_mission_id '
        'ON purchases(mission_id)',
      );
      db.execute('COMMIT');
    } catch (_) {
      try {
        db.execute('ROLLBACK');
      } catch (_) {}
      rethrow;
    }
  }

  static void _createPurchasesTableFromDatabase(Database db) {
    final table = PurchasesTable();
    db.execute('''
      CREATE TABLE ${table.tableName} (
        ${table.id} INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        ${table.missionId} INTEGER NOT NULL,
        ${table.materialType} TEXT NOT NULL CHECK(${table.materialType} IN ('carpet', 'insulation', 'glue')),
        ${table.quantity} REAL NOT NULL CHECK(${table.quantity} > 0),
        ${table.unitPrice} REAL NOT NULL CHECK(${table.unitPrice} >= 0),
        ${table.totalPrice} REAL NOT NULL CHECK(${table.totalPrice} >= 0),
        ${table.supplierName} TEXT,
        ${table.notes} TEXT,
        ${table.purchaseDate} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.createdAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.updatedAt} TEXT NOT NULL DEFAULT (DATETIME('now', 'localtime')),
        ${table.isDeleted} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${table.missionId}) REFERENCES missions(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> insert({
    required String table,
    required Map<String, dynamic> data,
  }) async {
    final db = await database;
    final columns = data.keys.join(', ');
    final placeholders = List.filled(data.length, '?').join(', ');
    final stmt = db.prepare(
      'INSERT INTO $table ($columns) VALUES ($placeholders)',
    );
    stmt.execute(data.values.toList());
    final lastInsertId = db.lastInsertRowId;
    stmt.close();
    return lastInsertId;
  }

  Future<void> insertAll({
    required String table,
    required List<Map<String, dynamic>> dataList,
  }) async {
    if (dataList.isEmpty) return;
    final db = await database;
    final columns = dataList.first.keys.join(', ');
    final placeholders = List.filled(dataList.first.length, '?').join(', ');
    final stmt = db.prepare(
      'INSERT INTO $table ($columns) VALUES ($placeholders)',
    );

    for (final data in dataList) {
      stmt.execute(data.values.toList());
    }
    stmt.close();
  }

  Future<void> update({
    required String table,
    required Map<String, dynamic> data,
    required Map<String, dynamic> where,
  }) async {
    final db = await database;

    // تحديث تلقائي لحقل updated_at
    final mutableData = Map<String, dynamic>.from(data);
    if (!mutableData.containsKey('updated_at')) {
      mutableData['updated_at'] = DateTime.now().toLocal().toString();
    }

    final setClause = mutableData.keys.map((k) => '$k = ?').join(', ');
    final whereClause = where.keys.map((k) => '$k = ?').join(' AND ');
    final stmt = db.prepare('UPDATE $table SET $setClause WHERE $whereClause');
    stmt.execute([...mutableData.values, ...where.values]);
    stmt.close();
  }

  Future<void> deleteById({required String table, required int id}) async {
    final db = await database;
    final stmt = db.prepare('DELETE FROM $table WHERE id = ?');
    stmt.execute([id]);
    stmt.close();
  }

  Future<void> deleteWhere({
    required String table,
    required Map<String, dynamic> where,
  }) async {
    final db = await database;
    if (where.isEmpty) {
      db.execute('DELETE FROM $table');
      return;
    }
    final whereClause = where.keys.map((k) => '$k = ?').join(' AND ');
    final stmt = db.prepare('DELETE FROM $table WHERE $whereClause');
    stmt.execute(where.values.toList());
    stmt.close();
  }

  Future<ResultSet> query({
    required String table,
    Map<String, dynamic>? where,
    String? orderBy,
    bool includeDeleted = false,
  }) async {
    final db = await database;
    String sql = 'SELECT * FROM $table';
    List<dynamic> params = [];

    final conditions = <String>[];

    if (where != null && where.isNotEmpty) {
      for (final entry in where.entries) {
        conditions.add('${entry.key} = ?');
        params.add(entry.value);
      }
    }

    if (!includeDeleted) {
      conditions.add('is_deleted = 0');
    }

    if (conditions.isNotEmpty) {
      sql += ' WHERE ${conditions.join(' AND ')}';
    }

    if (orderBy != null) {
      sql += ' ORDER BY $orderBy';
    }

    return db.select(sql, params);
  }
}
