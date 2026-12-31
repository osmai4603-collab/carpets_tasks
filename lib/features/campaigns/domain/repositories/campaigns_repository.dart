import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/cost_estimate_entity.dart';
import '../entities/cost_estimate_quantities.dart';
import '../entities/donor_entity.dart';
import '../entities/donor_reconciliation_entity.dart';
import '../entities/mission_donor_entity.dart';
import '../entities/mission_entity.dart';

abstract class CampaignsRepository {
  // Missions
  Future<Either<Failure, List<MissionEntity>>> getMissions();
  Future<Either<Failure, MissionEntity>> getMissionById(int id);
  Future<Either<Failure, int>> addMission(MissionEntity mission);
  Future<Either<Failure, Unit>> updateMission(MissionEntity mission);
  Future<Either<Failure, Unit>> deleteMission(int id);

  // Cost Estimates
  Future<Either<Failure, CostEstimateEntity?>> getCostEstimateByMissionId(
    int missionId,
  );
  Future<Either<Failure, CostEstimateQuantities>> getCostEstimateQuantities(
    int missionId,
  );
  Future<Either<Failure, int>> addCostEstimate(CostEstimateEntity costEstimate);
  Future<Either<Failure, Unit>> updateCostEstimate(
    CostEstimateEntity costEstimate,
  );

  // Donors
  Future<Either<Failure, List<DonorEntity>>> getDonors();
  Future<Either<Failure, int>> addDonor(DonorEntity donor);
  Future<Either<Failure, Unit>> updateDonor(DonorEntity donor);
  Future<Either<Failure, Unit>> deleteDonor(int id);

  // Mission Donors
  Future<Either<Failure, List<MissionDonorEntity>>> getMissionDonors(
    int missionId,
  );
  Future<Either<Failure, int>> addMissionDonor(MissionDonorEntity missionDonor);
  Future<Either<Failure, Unit>> deleteMissionDonor(int id);

  // Donor reconciliation
  Future<Either<Failure, List<DonorReconciliationEntity>>>
  getLatestDonorReconciliations();
  Future<Either<Failure, Unit>> markDonorReconciliationReviewed(
    int id,
    String note,
  );
}
