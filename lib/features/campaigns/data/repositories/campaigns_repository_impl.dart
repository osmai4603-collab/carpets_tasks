import 'package:carpets_tasks/core/errors/exception.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/cost_estimate_entity.dart';
import '../../domain/entities/cost_estimate_quantities.dart';
import '../../domain/entities/donor_entity.dart';
import '../../domain/entities/donor_reconciliation_entity.dart';
import '../../domain/entities/mission_donor_entity.dart';
import '../../domain/entities/mission_entity.dart';
import '../../domain/repositories/campaigns_repository.dart';
import '../datasources/campaigns_local_datasource.dart';
import '../models/cost_estimate_model.dart';
import '../models/donor_model.dart';
import '../models/mission_donor_model.dart';
import '../models/mission_model.dart';

class CampaignsRepositoryImpl implements CampaignsRepository {
  final CampaignsLocalDataSource localDataSource;

  CampaignsRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<MissionEntity>>> getMissions() async {
    try {
      final missions = await localDataSource.getMissions();
      return Right(missions);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, MissionEntity>> getMissionById(int id) async {
    try {
      final mission = await localDataSource.getMissionById(id);
      return Right(mission);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addMission(MissionEntity mission) async {
    try {
      final id = await localDataSource.addMission(
        MissionModel.fromEntity(mission),
      );
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateMission(MissionEntity mission) async {
    try {
      await localDataSource.updateMission(MissionModel.fromEntity(mission));
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteMission(int id) async {
    try {
      await localDataSource.deleteMission(id);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, CostEstimateEntity?>> getCostEstimateByMissionId(
    int missionId,
  ) async {
    try {
      final costEstimate = await localDataSource.getCostEstimateByMissionId(
        missionId,
      );
      return Right(costEstimate);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, CostEstimateQuantities>> getCostEstimateQuantities(
    int missionId,
  ) async {
    try {
      final quantities = await localDataSource.getCostEstimateQuantities(
        missionId,
      );
      return Right(quantities);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addCostEstimate(
    CostEstimateEntity costEstimate,
  ) async {
    try {
      final id = await localDataSource.addCostEstimate(
        CostEstimateModel.fromEntity(costEstimate),
      );
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateCostEstimate(
    CostEstimateEntity costEstimate,
  ) async {
    try {
      await localDataSource.updateCostEstimate(
        CostEstimateModel.fromEntity(costEstimate),
      );
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<DonorEntity>>> getDonors() async {
    try {
      final donors = await localDataSource.getDonors();
      return Right(donors);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addDonor(DonorEntity donor) async {
    try {
      final id = await localDataSource.addDonor(DonorModel.fromEntity(donor));
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateDonor(DonorEntity donor) async {
    try {
      await localDataSource.updateDonor(DonorModel.fromEntity(donor));
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteDonor(int id) async {
    try {
      await localDataSource.deleteDonor(id);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<MissionDonorEntity>>> getMissionDonors(
    int missionId,
  ) async {
    try {
      final missionDonors = await localDataSource.getMissionDonors(missionId);
      return Right(missionDonors);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addMissionDonor(
    MissionDonorEntity missionDonor,
  ) async {
    try {
      final id = await localDataSource.addMissionDonor(
        MissionDonorModel.fromEntity(missionDonor),
      );
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteMissionDonor(int id) async {
    try {
      await localDataSource.deleteMissionDonor(id);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<DonorReconciliationEntity>>>
  getLatestDonorReconciliations() async {
    try {
      final reconciliations = await localDataSource
          .getLatestDonorReconciliations();
      return Right(reconciliations);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> markDonorReconciliationReviewed(
    int id,
    String note,
  ) async {
    try {
      await localDataSource.markDonorReconciliationReviewed(id, note);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(LocalDatabaseFailure(e.message));
    }
  }
}
