import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/mission_donor_entity.dart';
import '../repositories/campaigns_repository.dart';

class GetMissionDonorsUseCase {
  final CampaignsRepository repository;

  GetMissionDonorsUseCase(this.repository);

  Future<Either<Failure, List<MissionDonorEntity>>> call(int missionId) {
    return repository.getMissionDonors(missionId);
  }
}

class AddMissionDonorUseCase {
  final CampaignsRepository repository;

  AddMissionDonorUseCase(this.repository);

  Future<Either<Failure, int>> call(MissionDonorEntity missionDonor) {
    return repository.addMissionDonor(missionDonor);
  }
}

class DeleteMissionDonorUseCase {
  final CampaignsRepository repository;

  DeleteMissionDonorUseCase(this.repository);

  Future<Either<Failure, Unit>> call(int id) {
    return repository.deleteMissionDonor(id);
  }
}
