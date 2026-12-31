import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/errors/exception.dart';

import '../../../../core/tables/cost_estimates_table.dart';
import '../../../../core/tables/donors_table.dart';
import '../../../../core/tables/donor_reconciliations_table.dart';
import '../../../../core/tables/mission_donors_table.dart';
import '../../../../core/tables/missions_table.dart';
import '../models/cost_estimate_model.dart';
import '../models/donor_model.dart';
import '../models/donor_reconciliation_model.dart';
import '../models/mission_donor_model.dart';
import '../models/mission_model.dart';
import 'campaigns_local_datasource.dart';
import '../../domain/entities/cost_estimate_quantities.dart';

class CampaignsLocalDataSourceImpl implements CampaignsLocalDataSource {
  final SqliteService sqliteService;

  CampaignsLocalDataSourceImpl({required this.sqliteService});

  // Missions
  @override
  Future<List<MissionModel>> getMissions() async {
    try {
      final table = MissionsTable();
      final maps = await sqliteService.query(
        table: table.tableName,
        orderBy: '${table.createdAt} DESC',
      );
      return maps.map((map) => MissionModel.fromJson(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get missions: $e');
    }
  }

  @override
  Future<MissionModel> getMissionById(int id) async {
    try {
      final table = MissionsTable();
      final maps = await sqliteService.query(
        table: table.tableName,
        where: {table.id: id},
      );
      if (maps.isNotEmpty) {
        return MissionModel.fromJson(maps.first);
      } else {
        throw DatabaseException('Mission not found');
      }
    } catch (e) {
      if (e is DatabaseException) rethrow;
      throw DatabaseException('Failed to get mission: $e');
    }
  }

  @override
  Future<int> addMission(MissionModel mission) async {
    try {
      return await sqliteService.insert(
        table: MissionsTable().tableName,
        data: mission.toJson(),
      );
    } catch (e) {
      throw DatabaseException('Failed to add mission: $e');
    }
  }

  @override
  Future<void> updateMission(MissionModel mission) async {
    try {
      final table = MissionsTable();
      await sqliteService.update(
        table: table.tableName,
        data: mission.toJson(),
        where: {table.id: mission.id},
      );
    } catch (e) {
      throw DatabaseException('Failed to update mission: $e');
    }
  }

  @override
  Future<void> deleteMission(int id) async {
    try {
      final table = MissionsTable();
      await sqliteService.update(
        table: table.tableName,
        data: {
          table.isDeleted: 1,
          table.updatedAt: DateTime.now().toIso8601String(),
        },
        where: {table.id: id},
      );
    } catch (e) {
      throw DatabaseException('Failed to delete mission: $e');
    }
  }

  // Cost Estimates
  @override
  Future<CostEstimateModel?> getCostEstimateByMissionId(int missionId) async {
    try {
      final table = CostEstimatesTable();
      final maps = await sqliteService.query(
        table: table.tableName,
        where: {table.missionId: missionId},
      );
      if (maps.isNotEmpty) {
        return CostEstimateModel.fromJson(maps.first);
      }
      return null;
    } catch (e) {
      throw DatabaseException('Failed to get cost estimate: $e');
    }
  }

  @override
  Future<CostEstimateQuantities> getCostEstimateQuantities(
    int missionId,
  ) async {
    try {
      final db = await sqliteService.database;
      final tasks = db
          .select(
            '''
        SELECT
          COALESCE(SUM(carpet_area), 0) AS carpet_area,
          COALESCE(SUM(insulation_area), 0) AS insulation_area,
          COALESCE(SUM(glue_count), 0) AS glue_count
        FROM mission_tasks
        WHERE mission_id = ? AND is_deleted = 0
        ''',
            [missionId],
          )
          .first;
      return CostEstimateQuantities(
        carpetArea: (tasks['carpet_area'] as num).toDouble(),
        insulationArea: (tasks['insulation_area'] as num).toDouble(),
        glueCount: (tasks['glue_count'] as num).toInt(),
      );
    } catch (e) {
      throw DatabaseException('Failed to get cost estimate quantities: $e');
    }
  }

  @override
  Future<int> addCostEstimate(CostEstimateModel costEstimate) async {
    try {
      return await sqliteService.insert(
        table: CostEstimatesTable().tableName,
        data: costEstimate.toJson(),
      );
    } catch (e) {
      throw DatabaseException('Failed to add cost estimate: $e');
    }
  }

  @override
  Future<void> updateCostEstimate(CostEstimateModel costEstimate) async {
    try {
      final table = CostEstimatesTable();
      await sqliteService.update(
        table: table.tableName,
        data: costEstimate.toJson(),
        where: {table.id: costEstimate.id},
      );
    } catch (e) {
      throw DatabaseException('Failed to update cost estimate: $e');
    }
  }

  // Donors
  @override
  Future<List<DonorModel>> getDonors() async {
    try {
      final table = DonorsTable();
      final maps = await sqliteService.query(
        table: table.tableName,
        orderBy: '${table.name} ASC',
      );
      return maps.map((map) => DonorModel.fromJson(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get donors: $e');
    }
  }

  @override
  Future<int> addDonor(DonorModel donor) async {
    try {
      return await sqliteService.insert(
        table: DonorsTable().tableName,
        data: donor.toJson(),
      );
    } catch (e) {
      throw DatabaseException('Failed to add donor: $e');
    }
  }

  @override
  Future<void> updateDonor(DonorModel donor) async {
    try {
      final table = DonorsTable();
      await sqliteService.update(
        table: table.tableName,
        data: donor.toJson(),
        where: {table.id: donor.id},
      );
    } catch (e) {
      throw DatabaseException('Failed to update donor: $e');
    }
  }

  @override
  Future<void> deleteDonor(int id) async {
    try {
      final table = DonorsTable();
      await sqliteService.update(
        table: table.tableName,
        data: {
          table.isDeleted: 1,
          table.updatedAt: DateTime.now().toIso8601String(),
        },
        where: {table.id: id},
      );
    } catch (e) {
      throw DatabaseException('Failed to delete donor: $e');
    }
  }

  // Mission Donors
  @override
  Future<List<MissionDonorModel>> getMissionDonors(int missionId) async {
    try {
      final table = MissionDonorsTable();
      final maps = await sqliteService.query(
        table: table.tableName,
        where: {table.missionId: missionId},
        orderBy: '${table.createdAt} DESC',
      );
      return maps.map((map) => MissionDonorModel.fromJson(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get mission donors: $e');
    }
  }

  @override
  Future<int> addMissionDonor(MissionDonorModel missionDonor) async {
    try {
      final table = MissionDonorsTable();
      final existing = await sqliteService.query(
        table: table.tableName,
        where: {
          table.missionId: missionDonor.missionId,
          table.donorId: missionDonor.donorId,
        },
        includeDeleted: true,
      );
      if (existing.isEmpty) {
        return await sqliteService.insert(
          table: table.tableName,
          data: missionDonor.toJson(),
        );
      }

      final existingId = existing.first[table.id] as int;
      await sqliteService.update(
        table: table.tableName,
        data: {
          table.contributionAmount: missionDonor.contributionAmount,
          table.currencyCode: missionDonor.currencyCode,
          table.isDeleted: 0,
          table.updatedAt: DateTime.now().toIso8601String(),
        },
        where: {table.id: existingId},
      );
      return existingId;
    } catch (e) {
      throw DatabaseException('Failed to add mission donor: $e');
    }
  }

  @override
  Future<void> deleteMissionDonor(int id) async {
    try {
      final table = MissionDonorsTable();
      await sqliteService.update(
        table: table.tableName,
        data: {
          table.isDeleted: 1,
          table.updatedAt: DateTime.now().toIso8601String(),
        },
        where: {table.id: id},
      );
    } catch (e) {
      throw DatabaseException('Failed to delete mission donor: $e');
    }
  }

  @override
  Future<List<DonorReconciliationModel>> getLatestDonorReconciliations() async {
    try {
      final db = await sqliteService.database;
      final table = DonorReconciliationsTable();
      db.execute('BEGIN IMMEDIATE');
      try {
        final missions = db.select('''
            SELECT m.id, m.title, m.received_amount, m.currency_code,
              COALESCE(md.currency_code, m.currency_code) AS contribution_currency,
              COALESCE(SUM(md.contribution_amount), 0) AS mission_donors_amount
            FROM missions m
            LEFT JOIN mission_donors md
              ON md.mission_id = m.id AND md.is_deleted = 0
            WHERE m.is_deleted = 0
            GROUP BY m.id, COALESCE(md.currency_code, m.currency_code)
            ORDER BY m.title COLLATE NOCASE, contribution_currency
          ''');
        final latestByMission = db.prepare('''
            SELECT id, mission_title, mission_donors_amount, received_amount
            FROM ${table.tableName}
            WHERE ${table.missionId} = ? AND ${table.currencyCode} = ?
            ORDER BY ${table.id} DESC
            LIMIT 1
          ''');
        final insertSnapshot = db.prepare('''
            INSERT INTO ${table.tableName} (
              ${table.missionId}, ${table.missionTitle},
              ${table.missionDonorsAmount}, ${table.receivedAmount},
              ${table.currencyCode},
              ${table.referenceSource}, ${table.comparisonSource}, ${table.status},
              ${table.reviewNote}, ${table.createdAt}, ${table.updatedAt}
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL, ?, ?)
          ''');
        final insertEvent = db.prepare('''
            INSERT INTO ${table.eventsTableName} (
              ${table.reconciliationId}, ${table.eventType},
              ${table.previousStatus}, ${table.newStatus}, ${table.eventNote},
              ${table.eventCreatedAt}
            ) VALUES (?, 'snapshot_created', NULL, ?, NULL, ?)
          ''');
        try {
          for (final mission in missions) {
            final missionId = mission['id'] as int;
            final missionTitle = mission['title'] as String;
            final contributionCurrency =
                mission['contribution_currency'] as String;
            final missionCurrency = mission['currency_code'] as String;
            final referenceAmount = (mission['mission_donors_amount'] as num)
                .toDouble();
            final receivedAmount = contributionCurrency == missionCurrency
                ? (mission['received_amount'] as num?)?.toDouble()
                : null;
            final previousRows = latestByMission.select([
              missionId,
              contributionCurrency,
            ]);
            final previous = previousRows.isEmpty ? null : previousRows.first;
            if (previous != null &&
                _sameNullableAmount(
                  (previous['mission_donors_amount'] as num).toDouble(),
                  referenceAmount,
                ) &&
                _sameNullableAmount(
                  (previous['received_amount'] as num?)?.toDouble(),
                  receivedAmount,
                )) {
              continue;
            }

            final status = _amountsMatch(referenceAmount, receivedAmount)
                ? 'matched'
                : 'pending';
            final now = DateTime.now().toIso8601String();
            insertSnapshot.execute([
              missionId,
              missionTitle,
              referenceAmount,
              receivedAmount,
              contributionCurrency,
              'mission_donors.contribution_amount',
              contributionCurrency == missionCurrency
                  ? 'missions.received_amount'
                  : 'no matching campaign received amount',
              status,
              now,
              now,
            ]);
            insertEvent.execute([db.lastInsertRowId, status, now]);
          }
        } finally {
          latestByMission.close();
          insertSnapshot.close();
          insertEvent.close();
        }
        db.execute('COMMIT');
      } catch (error, stackTrace) {
        try {
          db.execute('ROLLBACK');
        } catch (rollbackError) {
          Error.throwWithStackTrace(
            DatabaseException(
              'Donor reconciliation failed ($error); '
              'rollback failed ($rollbackError).',
            ),
            stackTrace,
          );
        }
        Error.throwWithStackTrace(error, stackTrace);
      }

      final rows = db.select('''
          SELECT reconciliation.*
          FROM ${table.tableName} reconciliation
          JOIN (
            SELECT ${table.missionId}, MAX(${table.id}) AS latest_id
            FROM ${table.tableName}
            GROUP BY ${table.missionId}, ${table.currencyCode}
          ) latest ON latest.latest_id = reconciliation.${table.id}
          JOIN missions ON missions.id = reconciliation.${table.missionId}
          WHERE missions.is_deleted = 0
          ORDER BY reconciliation.${table.missionTitle} COLLATE NOCASE
        ''');
      return rows
          .map(
            (row) => DonorReconciliationModel.fromJson(
              Map<String, Object?>.from(row),
            ),
          )
          .toList();
    } catch (e) {
      if (e is DatabaseException) rethrow;
      throw DatabaseException('Failed to reconcile donor contributions: $e');
    }
  }

  @override
  Future<void> markDonorReconciliationReviewed(int id, String note) async {
    final trimmedNote = note.trim();
    if (trimmedNote.isEmpty) {
      throw DatabaseException('A review note is required');
    }

    try {
      final db = await sqliteService.database;
      final table = DonorReconciliationsTable();
      db.execute('BEGIN IMMEDIATE');
      try {
        final records = db.select(
          'SELECT ${table.status} FROM ${table.tableName} WHERE ${table.id} = ?',
          [id],
        );
        if (records.isEmpty) {
          throw DatabaseException('Donor reconciliation record not found');
        }
        final previousStatus = records.first[table.status] as String;
        if (previousStatus != 'pending') {
          throw DatabaseException(
            'Only pending donor reconciliations can be reviewed',
          );
        }
        final now = DateTime.now().toIso8601String();
        final updateRecord = db.prepare('''
            UPDATE ${table.tableName}
            SET ${table.status} = 'reviewed',
                ${table.reviewNote} = ?,
                ${table.updatedAt} = ?
            WHERE ${table.id} = ?
          ''');
        final insertEvent = db.prepare('''
            INSERT INTO ${table.eventsTableName} (
              ${table.reconciliationId}, ${table.eventType},
              ${table.previousStatus}, ${table.newStatus}, ${table.eventNote},
              ${table.eventCreatedAt}
            ) VALUES (?, 'reviewed', ?, 'reviewed', ?, ?)
          ''');
        try {
          updateRecord.execute([trimmedNote, now, id]);
          insertEvent.execute([id, previousStatus, trimmedNote, now]);
        } finally {
          updateRecord.close();
          insertEvent.close();
        }
        db.execute('COMMIT');
      } catch (error, stackTrace) {
        try {
          db.execute('ROLLBACK');
        } catch (rollbackError) {
          Error.throwWithStackTrace(
            DatabaseException(
              'Marking donor reconciliation reviewed failed ($error); '
              'rollback failed ($rollbackError).',
            ),
            stackTrace,
          );
        }
        Error.throwWithStackTrace(error, stackTrace);
      }
    } catch (e) {
      if (e is DatabaseException) rethrow;
      throw DatabaseException(
        'Failed to mark donor reconciliation reviewed: $e',
      );
    }
  }

  bool _amountsMatch(double referenceAmount, double? receivedAmount) =>
      receivedAmount != null &&
      (referenceAmount - receivedAmount).abs() <= 0.000001;

  bool _sameNullableAmount(double? first, double? second) => first == null
      ? second == null
      : second != null && (first - second).abs() <= 0.000001;
}
