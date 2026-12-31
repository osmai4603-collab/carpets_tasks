import '../../data/models/cost_estimate_model.dart';
import '../../data/models/donor_model.dart';
import '../../data/models/donor_reconciliation_model.dart';
import '../../data/models/mission_donor_model.dart';
import '../../data/models/mission_model.dart';
import '../../domain/entities/cost_estimate_quantities.dart';

abstract class CampaignsLocalDataSource {
  // Missions
  Future<List<MissionModel>> getMissions();
  Future<MissionModel> getMissionById(int id);
  Future<int> addMission(MissionModel mission);
  Future<void> updateMission(MissionModel mission);
  Future<void> deleteMission(int id);

  // Cost Estimates
  Future<CostEstimateModel?> getCostEstimateByMissionId(int missionId);
  Future<CostEstimateQuantities> getCostEstimateQuantities(int missionId);
  Future<int> addCostEstimate(CostEstimateModel costEstimate);
  Future<void> updateCostEstimate(CostEstimateModel costEstimate);

  // Donors
  Future<List<DonorModel>> getDonors();
  Future<int> addDonor(DonorModel donor);
  Future<void> updateDonor(DonorModel donor);
  Future<void> deleteDonor(int id);

  // Mission Donors
  Future<List<MissionDonorModel>> getMissionDonors(int missionId);
  Future<int> addMissionDonor(MissionDonorModel missionDonor);
  Future<void> deleteMissionDonor(int id);

  // Donor reconciliation
  Future<List<DonorReconciliationModel>> getLatestDonorReconciliations();
  Future<void> markDonorReconciliationReviewed(int id, String note);
}
