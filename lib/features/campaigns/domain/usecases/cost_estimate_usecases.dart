import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/cost_estimate_entity.dart';
import '../entities/cost_estimate_quantities.dart';
import '../repositories/campaigns_repository.dart';

class GetCostEstimateUseCase {
  final CampaignsRepository repository;

  GetCostEstimateUseCase(this.repository);

  Future<Either<Failure, CostEstimateEntity?>> call(int missionId) {
    return repository.getCostEstimateByMissionId(missionId);
  }
}

class GetCostEstimateQuantitiesUseCase {
  final CampaignsRepository repository;

  GetCostEstimateQuantitiesUseCase(this.repository);

  Future<Either<Failure, CostEstimateQuantities>> call(int missionId) {
    return repository.getCostEstimateQuantities(missionId);
  }
}

class AddCostEstimateUseCase {
  final CampaignsRepository repository;

  AddCostEstimateUseCase(this.repository);

  Future<Either<Failure, int>> call(CostEstimateEntity costEstimate) {
    return repository.addCostEstimate(costEstimate);
  }
}

class UpdateCostEstimateUseCase {
  final CampaignsRepository repository;

  UpdateCostEstimateUseCase(this.repository);

  Future<Either<Failure, Unit>> call(CostEstimateEntity costEstimate) {
    return repository.updateCostEstimate(costEstimate);
  }
}
