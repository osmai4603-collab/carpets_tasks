import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/mission_entity.dart';
import '../repositories/campaigns_repository.dart';

class GetMissionsUseCase {
  final CampaignsRepository repository;

  GetMissionsUseCase(this.repository);

  Future<Either<Failure, List<MissionEntity>>> call(NoParams params) {
    return repository.getMissions();
  }
}

class GetMissionByIdUseCase {
  final CampaignsRepository repository;

  GetMissionByIdUseCase(this.repository);

  Future<Either<Failure, MissionEntity>> call(int id) {
    return repository.getMissionById(id);
  }
}

class AddMissionUseCase {
  final CampaignsRepository repository;

  AddMissionUseCase(this.repository);

  Future<Either<Failure, int>> call(MissionEntity mission) {
    return repository.addMission(mission);
  }
}

class UpdateMissionUseCase {
  final CampaignsRepository repository;

  UpdateMissionUseCase(this.repository);

  Future<Either<Failure, Unit>> call(MissionEntity mission) {
    return repository.updateMission(mission);
  }
}

class DeleteMissionUseCase {
  final CampaignsRepository repository;

  DeleteMissionUseCase(this.repository);

  Future<Either<Failure, Unit>> call(int id) {
    return repository.deleteMission(id);
  }
}
