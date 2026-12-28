import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/mission_task_worker_entity.dart';
import '../repositories/execution_repository.dart';

class GetTaskWorkersUseCase {
  final ExecutionRepository repository;

  GetTaskWorkersUseCase(this.repository);

  Future<Either<Failure, List<MissionTaskWorkerEntity>>> call(
    GetTaskWorkersParams params,
  ) {
    return repository.getTaskWorkers(
      params.taskId,
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetTaskWorkersParams extends Equatable {
  final int taskId;
  final int limit;
  final int offset;

  const GetTaskWorkersParams({
    required this.taskId,
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [taskId, limit, offset];
}

class AssignWorkerToTaskUseCase {
  final ExecutionRepository repository;

  AssignWorkerToTaskUseCase(this.repository);

  Future<Either<Failure, MissionTaskWorkerEntity>> call(
    MissionTaskWorkerEntity worker,
  ) {
    return repository.assignWorkerToTask(worker);
  }
}

class UpdateWorkerAssignmentUseCase {
  final ExecutionRepository repository;

  UpdateWorkerAssignmentUseCase(this.repository);

  Future<Either<Failure, MissionTaskWorkerEntity>> call(
    MissionTaskWorkerEntity worker,
  ) {
    return repository.updateWorkerAssignment(worker);
  }
}

class RemoveWorkerFromTaskUseCase {
  final ExecutionRepository repository;

  RemoveWorkerFromTaskUseCase(this.repository);

  Future<Either<Failure, void>> call(int assignmentId) {
    return repository.removeWorkerFromTask(assignmentId);
  }
}
