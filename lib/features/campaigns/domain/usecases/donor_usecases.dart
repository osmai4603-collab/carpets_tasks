import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/donor_entity.dart';
import '../repositories/campaigns_repository.dart';

class GetDonorsUseCase {
  final CampaignsRepository repository;

  GetDonorsUseCase(this.repository);

  Future<Either<Failure, List<DonorEntity>>> call(NoParams params) {
    return repository.getDonors();
  }
}

class AddDonorUseCase {
  final CampaignsRepository repository;

  AddDonorUseCase(this.repository);

  Future<Either<Failure, int>> call(DonorEntity donor) {
    return repository.addDonor(donor);
  }
}

class UpdateDonorUseCase {
  final CampaignsRepository repository;

  UpdateDonorUseCase(this.repository);

  Future<Either<Failure, Unit>> call(DonorEntity donor) {
    return repository.updateDonor(donor);
  }
}

class DeleteDonorUseCase {
  final CampaignsRepository repository;

  DeleteDonorUseCase(this.repository);

  Future<Either<Failure, Unit>> call(int id) {
    return repository.deleteDonor(id);
  }
}
