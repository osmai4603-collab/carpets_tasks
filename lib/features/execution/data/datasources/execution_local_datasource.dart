import '../models/media_model.dart';
import '../models/mission_task_model.dart';
import '../models/mission_task_worker_model.dart';

abstract class ExecutionLocalDataSource {
  // Mission Tasks
  Future<List<MissionTaskModel>> getMissionTasks(
    int missionId, {
    int? limit = 20,
    int offset = 0,
  });
  Future<void> reorderMissionTasks(int missionId, List<int> orderedTaskIds);
  Future<MissionTaskModel> createMissionTask(MissionTaskModel missionTask);
  Future<void> updateMissionTask(MissionTaskModel missionTask);
  Future<MissionTaskModel> getMissionTaskDetails(int taskId);
  Future<void> updateMissionTaskStatus(int taskId, String status);
  Future<void> updateMissionTaskDeliveredQuantities(
    int taskId,
    double carpetArea,
    double insulationArea,
    int glueCount,
  );

  // Workers
  Future<List<MissionTaskWorkerModel>> getTaskWorkers(
    int taskId, {
    int limit = 20,
    int offset = 0,
  });
  Future<MissionTaskWorkerModel> assignWorkerToTask(
    MissionTaskWorkerModel workerModel,
  );
  Future<MissionTaskWorkerModel> updateWorkerAssignment(
    MissionTaskWorkerModel workerModel,
  );
  Future<void> removeWorkerFromTask(int assignmentId);

  // Media
  Future<List<MediaModel>> getMosqueMedia(
    int mosqueId, {
    int? missionTaskId,
    int limit = 20,
    int offset = 0,
  });
  Future<MediaModel> addMedia(MediaModel mediaModel);
  Future<void> deleteMedia(int mediaId);
}
