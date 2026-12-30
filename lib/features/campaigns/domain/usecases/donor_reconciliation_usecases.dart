import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/donor_reconciliation_entity.dart';
import '../repositories/campaigns_repository.dart';

class GetLatestDonorReconciliationsUseCase {
  final CampaignsRepository repository;

  GetLatestDonorReconciliationsUseCase(this.repository);

  Future<Either<Failure, List<DonorReconciliationEntity>>> call() {
    return repository.getLatestDonorReconciliations();
  }
}

class MarkDonorReconciliationReviewedUseCase {
  final CampaignsRepository repository;

  MarkDonorReconciliationReviewedUseCase(this.repository);

  Future<Either<Failure, Unit>> call({required int id, required String note}) {
    return repository.markDonorReconciliationReviewed(id, note);
  }
}
