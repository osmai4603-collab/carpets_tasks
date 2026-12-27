import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/repositories/hr_repository.dart';
import 'package:fpdart/fpdart.dart';

class WorkerParams extends Params {
  final WorkerEntity worker;
  const WorkerParams({required this.worker});

  @override
  List<Object?> get props => [worker];
}

class GetWorkersUseCase extends UseCase<List<WorkerEntity>, NoParams> {
  final HrRepository _repository;
  const GetWorkersUseCase(this._repository);

  @override
  Future<Either<Failure, List<WorkerEntity>>> call({required NoParams params}) {
    return _repository.getWorkers();
  }
}

class AddWorkerUseCase extends UseCase<int, WorkerParams> {
  final HrRepository _repository;
  const AddWorkerUseCase(this._repository);

  @override
  Future<Either<Failure, int>> call({required WorkerParams params}) {
    return _repository.addWorker(params.worker);
  }
}

class UpdateWorkerUseCase extends UseCase<void, WorkerParams> {
  final HrRepository _repository;
  const UpdateWorkerUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call({required WorkerParams params}) {
    return _repository.updateWorker(params.worker);
  }
}

class DeleteWorkerUseCase extends UseCase<void, IdParams> {
  final HrRepository _repository;
  const DeleteWorkerUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call({required IdParams params}) {
    return _repository.deleteWorker(params.id);
  }
}
