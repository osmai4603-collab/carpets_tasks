import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/mission_task_entity.dart';
import '../repositories/execution_repository.dart';

class GetMissionTasksUseCase {
  final ExecutionRepository repository;

  GetMissionTasksUseCase(this.repository);

  Future<Either<Failure, List<MissionTaskEntity>>> call(
    GetMissionTasksParams params,
  ) {
    return repository.getMissionTasks(
      params.missionId,
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class ReorderMissionTasksUseCase {
  final ExecutionRepository repository;

  ReorderMissionTasksUseCase(this.repository);

  Future<Either<Failure, void>> call(ReorderMissionTasksParams params) {
    return repository.reorderMissionTasks(
      params.missionId,
      params.orderedTaskIds,
    );
  }
}

class CreateMissionTaskUseCase {
  final ExecutionRepository repository;

  CreateMissionTaskUseCase(this.repository);

  Future<Either<Failure, MissionTaskEntity>> call(MissionTaskEntity task) {
    return repository.createMissionTask(task);
  }
}

class UpdateMissionTaskUseCase {
  final ExecutionRepository repository;

  UpdateMissionTaskUseCase(this.repository);

  Future<Either<Failure, void>> call(MissionTaskEntity task) {
    return repository.updateMissionTask(task);
  }
}

class ReorderMissionTasksParams extends Equatable {
  final int missionId;
  final List<int> orderedTaskIds;

  const ReorderMissionTasksParams({
    required this.missionId,
    required this.orderedTaskIds,
  });

  @override
  List<Object?> get props => [missionId, orderedTaskIds];
}

class GetMissionTasksParams extends Equatable {
  final int missionId;
  final int? limit;
  final int offset;

  const GetMissionTasksParams({
    required this.missionId,
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [missionId, limit, offset];
}

class GetMissionTaskDetailsUseCase {
  final ExecutionRepository repository;

  GetMissionTaskDetailsUseCase(this.repository);

  Future<Either<Failure, MissionTaskEntity>> call(int taskId) {
    return repository.getMissionTaskDetails(taskId);
  }
}

class UpdateMissionTaskStatusUseCase {
  final ExecutionRepository repository;

  UpdateMissionTaskStatusUseCase(this.repository);

  Future<Either<Failure, void>> call(UpdateMissionTaskStatusParams params) {
    return repository.updateMissionTaskStatus(params.taskId, params.status);
  }
}

class UpdateMissionTaskStatusParams extends Equatable {
  final int taskId;
  final String status;

  const UpdateMissionTaskStatusParams({
    required this.taskId,
    required this.status,
  });

  @override
  List<Object?> get props => [taskId, status];
}

class UpdateMissionTaskDeliveredQuantitiesUseCase {
  final ExecutionRepository repository;

  UpdateMissionTaskDeliveredQuantitiesUseCase(this.repository);

  Future<Either<Failure, void>> call(
    UpdateMissionTaskDeliveredQuantitiesParams params,
  ) {
    return repository.updateMissionTaskDeliveredQuantities(
      params.taskId,
      params.carpetArea,
      params.insulationArea,
      params.glueCount,
    );
  }
}

class UpdateMissionTaskDeliveredQuantitiesParams extends Equatable {
  final int taskId;
  final double carpetArea;
  final double insulationArea;
  final int glueCount;

  const UpdateMissionTaskDeliveredQuantitiesParams({
    required this.taskId,
    required this.carpetArea,
    required this.insulationArea,
    required this.glueCount,
  });

  @override
  List<Object?> get props => [taskId, carpetArea, insulationArea, glueCount];
}
