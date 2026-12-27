import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/errors/exception.dart';

import '../../../../core/tables/cost_estimates_table.dart';
import '../../../../core/tables/donors_table.dart';
import '../../../../core/tables/mission_donors_table.dart';
import '../../../../core/tables/missions_table.dart';
import '../models/cost_estimate_model.dart';
import '../models/donor_model.dart';
import '../models/mission_donor_model.dart';
import '../models/mission_model.dart';
import 'campaigns_local_datasource.dart';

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
      return await sqliteService.insert(
        table: MissionDonorsTable().tableName,
        data: missionDonor.toJson(),
      );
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
}
