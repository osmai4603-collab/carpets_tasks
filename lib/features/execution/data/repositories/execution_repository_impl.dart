import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';

import '../../data/datasources/execution_local_datasource.dart';
import '../../data/models/media_model.dart';
import '../../data/models/mission_task_model.dart';
import '../../data/models/mission_task_worker_model.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/entities/mission_task_entity.dart';
import '../../domain/entities/mission_task_worker_entity.dart';
import '../../domain/repositories/execution_repository.dart';

class ExecutionRepositoryImpl implements ExecutionRepository {
  final ExecutionLocalDataSource localDataSource;

  ExecutionRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<MissionTaskEntity>>> getMissionTasks(
    int missionId, {
    int? limit = 20,
    int offset = 0,
  }) async {
    try {
      final tasks = await localDataSource.getMissionTasks(
        missionId,
        limit: limit,
        offset: offset,
      );
      return Right(tasks);
    } catch (e) {
      return Left(DatabaseFailure('Failed to load mission tasks: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> reorderMissionTasks(
    int missionId,
    List<int> orderedTaskIds,
  ) async {
    try {
      await localDataSource.reorderMissionTasks(missionId, orderedTaskIds);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to reorder mission tasks: $e'));
    }
  }

  @override
  Future<Either<Failure, MissionTaskEntity>> createMissionTask(
    MissionTaskEntity missionTask,
  ) async {
    try {
      final created = await localDataSource.createMissionTask(
        _toMissionTaskModel(missionTask),
      );
      return Right(created);
    } catch (e) {
      return Left(DatabaseFailure('Failed to create mission task: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateMissionTask(
    MissionTaskEntity missionTask,
  ) async {
    try {
      await localDataSource.updateMissionTask(_toMissionTaskModel(missionTask));
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update mission task: $e'));
    }
  }

  @override
  Future<Either<Failure, MissionTaskEntity>> getMissionTaskDetails(
    int taskId,
  ) async {
    try {
      final task = await localDataSource.getMissionTaskDetails(taskId);
      return Right(task);
    } catch (e) {
      return Left(DatabaseFailure('Failed to load mission task details: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateMissionTaskStatus(
    int taskId,
    String status,
  ) async {
    try {
      await localDataSource.updateMissionTaskStatus(taskId, status);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update task status: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateMissionTaskDeliveredQuantities(
    int taskId,
    double carpetArea,
    double insulationArea,
    int glueCount,
  ) async {
    try {
      await localDataSource.updateMissionTaskDeliveredQuantities(
        taskId,
        carpetArea,
        insulationArea,
        glueCount,
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update delivered quantities: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MissionTaskWorkerEntity>>> getTaskWorkers(
    int taskId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final workers = await localDataSource.getTaskWorkers(
        taskId,
        limit: limit,
        offset: offset,
      );
      return Right(workers);
    } catch (e) {
      return Left(DatabaseFailure('Failed to load task workers: $e'));
    }
  }

  @override
  Future<Either<Failure, MissionTaskWorkerEntity>> assignWorkerToTask(
    MissionTaskWorkerEntity worker,
  ) async {
    try {
      final workerModel = MissionTaskWorkerModel(
        id: worker.id,
        missionTaskId: worker.missionTaskId,
        workerId: worker.workerId,
        assignedArea: worker.assignedArea,
        earnedAmount: worker.earnedAmount,
        createdAt: worker.createdAt,
        updatedAt: worker.updatedAt,
        isDeleted: worker.isDeleted,
      );
      final assigned = await localDataSource.assignWorkerToTask(workerModel);
      return Right(assigned);
    } on StateError catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure('Failed to assign worker: $e'));
    }
  }

  @override
  Future<Either<Failure, MissionTaskWorkerEntity>> updateWorkerAssignment(
    MissionTaskWorkerEntity worker,
  ) async {
    try {
      final workerModel = MissionTaskWorkerModel(
        id: worker.id,
        missionTaskId: worker.missionTaskId,
        workerId: worker.workerId,
        assignedArea: worker.assignedArea,
        earnedAmount: worker.earnedAmount,
        createdAt: worker.createdAt,
        updatedAt: worker.updatedAt,
        isDeleted: worker.isDeleted,
      );
      final updated = await localDataSource.updateWorkerAssignment(workerModel);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update worker assignment: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> removeWorkerFromTask(int assignmentId) async {
    try {
      await localDataSource.removeWorkerFromTask(assignmentId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to remove worker from task: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaEntity>>> getMosqueMedia(
    int mosqueId, {
    int? missionTaskId,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final media = await localDataSource.getMosqueMedia(
        mosqueId,
        missionTaskId: missionTaskId,
        limit: limit,
        offset: offset,
      );
      return Right(media);
    } catch (e) {
      return Left(DatabaseFailure('Failed to load mosque media: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaEntity>> addMedia(MediaEntity media) async {
    try {
      final mediaModel = MediaModel(
        id: media.id,
        mosqueId: media.mosqueId,
        type: media.type,
        filePath: media.filePath,
        originalFilePath: media.originalFilePath,
        missionTaskId: media.missionTaskId,
        captureToken: media.captureToken,
        caption: media.caption,
        createdAt: media.createdAt,
        updatedAt: media.updatedAt,
        isDeleted: media.isDeleted,
      );
      final addedMedia = await localDataSource.addMedia(mediaModel);
      return Right(addedMedia);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add media: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMedia(int mediaId) async {
    try {
      await localDataSource.deleteMedia(mediaId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete media: $e'));
    }
  }

  MissionTaskModel _toMissionTaskModel(MissionTaskEntity task) {
    return MissionTaskModel(
      id: task.id,
      missionId: task.missionId,
      mosqueId: task.mosqueId,
      priority: task.priority,
      carpetArea: task.carpetArea,
      insulationArea: task.insulationArea,
      glueCount: task.glueCount,
      deliveredCarpetArea: task.deliveredCarpetArea,
      deliveredInsulationArea: task.deliveredInsulationArea,
      deliveredGlueCount: task.deliveredGlueCount,
      taskNumber: task.taskNumber,
      taskStatus: task.taskStatus,
      dueDate: task.dueDate,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      isDeleted: task.isDeleted,
    );
  }
}
