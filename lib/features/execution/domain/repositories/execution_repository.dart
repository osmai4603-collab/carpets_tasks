import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/media_entity.dart';
import '../entities/mission_task_entity.dart';
import '../entities/mission_task_worker_entity.dart';

abstract class ExecutionRepository {
  // Mission Tasks
  Future<Either<Failure, List<MissionTaskEntity>>> getMissionTasks(
    int missionId, {
    int? limit = 20,
    int offset = 0,
  });
  Future<Either<Failure, void>> reorderMissionTasks(
    int missionId,
    List<int> orderedTaskIds,
  );
  Future<Either<Failure, MissionTaskEntity>> createMissionTask(
    MissionTaskEntity missionTask,
  );
  Future<Either<Failure, void>> updateMissionTask(
    MissionTaskEntity missionTask,
  );
  Future<Either<Failure, MissionTaskEntity>> getMissionTaskDetails(int taskId);
  Future<Either<Failure, void>> updateMissionTaskStatus(
    int taskId,
    String status,
  );
  Future<Either<Failure, void>> updateMissionTaskDeliveredQuantities(
    int taskId,
    double carpetArea,
    double insulationArea,
    int glueCount,
  );

  // Workers
  Future<Either<Failure, List<MissionTaskWorkerEntity>>> getTaskWorkers(
    int taskId, {
    int limit = 20,
    int offset = 0,
  });
  Future<Either<Failure, MissionTaskWorkerEntity>> assignWorkerToTask(
    MissionTaskWorkerEntity worker,
  );
  Future<Either<Failure, MissionTaskWorkerEntity>> updateWorkerAssignment(
    MissionTaskWorkerEntity worker,
  );
  Future<Either<Failure, void>> removeWorkerFromTask(int assignmentId);

  // Media
  Future<Either<Failure, List<MediaEntity>>> getMosqueMedia(
    int mosqueId, {
    int? missionTaskId,
    int limit = 20,
    int offset = 0,
  });
  Future<Either<Failure, MediaEntity>> addMedia(MediaEntity media);
  Future<Either<Failure, void>> deleteMedia(int mediaId);
}
