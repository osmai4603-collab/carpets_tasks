import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/repositories/hr_repository.dart';
import 'package:fpdart/fpdart.dart';

class MosqueParams extends Params {
  final MosqueEntity mosque;
  const MosqueParams({required this.mosque});

  @override
  List<Object?> get props => [mosque];
}

class GetMosquesUseCase extends UseCase<List<MosqueEntity>, NoParams> {
  final HrRepository _repository;
  const GetMosquesUseCase(this._repository);

  @override
  Future<Either<Failure, List<MosqueEntity>>> call({required NoParams params}) {
    return _repository.getMosques();
  }
}

class AddMosqueUseCase extends UseCase<int, MosqueParams> {
  final HrRepository _repository;
  const AddMosqueUseCase(this._repository);

  @override
  Future<Either<Failure, int>> call({required MosqueParams params}) {
    return _repository.addMosque(params.mosque);
  }
}

class UpdateMosqueUseCase extends UseCase<void, MosqueParams> {
  final HrRepository _repository;
  const UpdateMosqueUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call({required MosqueParams params}) {
    return _repository.updateMosque(params.mosque);
  }
}

class DeleteMosqueUseCase extends UseCase<void, IdParams> {
  final HrRepository _repository;
  const DeleteMosqueUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call({required IdParams params}) {
    return _repository.deleteMosque(params.id);
  }
}

class GetMosquePersonnelUseCase
    extends UseCase<List<MosquePersonnelEntity>, IdParams> {
  final HrRepository _repository;
  const GetMosquePersonnelUseCase(this._repository);

  @override
  Future<Either<Failure, List<MosquePersonnelEntity>>> call({
    required IdParams params,
  }) {
    return _repository.getMosquePersonnel(params.id);
  }
}

class SaveMosqueWithPersonnelParams extends Params {
  final MosqueEntity mosque;
  final List<MosquePersonnelEntity> personnel;

  const SaveMosqueWithPersonnelParams({
    required this.mosque,
    required this.personnel,
  });

  @override
  List<Object?> get props => [mosque, personnel];
}

class SaveMosqueWithPersonnelUseCase
    extends UseCase<int, SaveMosqueWithPersonnelParams> {
  final HrRepository _repository;
  const SaveMosqueWithPersonnelUseCase(this._repository);

  @override
  Future<Either<Failure, int>> call({
    required SaveMosqueWithPersonnelParams params,
  }) {
    return _repository.saveMosqueWithPersonnel(params.mosque, params.personnel);
  }
}
