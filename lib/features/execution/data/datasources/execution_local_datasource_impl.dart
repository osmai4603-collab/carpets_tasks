import '../../../../core/database/sqlite_service.dart';
import '../../../../core/tables/media_table.dart';
import '../../../../core/tables/mission_task_workers_table.dart';
import '../../../../core/tables/mission_tasks_table.dart';
import '../models/media_model.dart';
import '../models/mission_task_model.dart';
import '../models/mission_task_worker_model.dart';
import 'execution_local_datasource.dart';

class ExecutionLocalDataSourceImpl implements ExecutionLocalDataSource {
  final SqliteService _sqliteService;

  ExecutionLocalDataSourceImpl({required SqliteService sqliteService})
      : _sqliteService = sqliteService;

  @override
  Future<List<MissionTaskModel>> getMissionTasks(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = MissionTasksTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [missionId, limit, offset],
    );
    return result.map((json) => MissionTaskModel.fromJson(json)).toList();
  }

  @override
  Future<MissionTaskModel> getMissionTaskDetails(int taskId) async {
    final db = await _sqliteService.database;
    final table = MissionTasksTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.id} = ? AND ${table.isDeleted} = 0 LIMIT 1',
      [taskId],
    );
    if (result.isNotEmpty) {
      return MissionTaskModel.fromJson(result.first);
    } else {
      throw Exception('Mission task not found');
    }
  }

  @override
  Future<void> updateMissionTaskStatus(int taskId, String status) async {
    final table = MissionTasksTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.taskStatus: status,
        table.updatedAt: DateTime.now().toLocal().toString(),
      },
      where: {table.id: taskId},
    );
  }

  @override
  Future<void> updateMissionTaskDeliveredQuantities(
    int taskId,
    double carpetArea,
    double insulationArea,
    int glueCount,
  ) async {
    final table = MissionTasksTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.deliveredCarpetArea: carpetArea,
        table.deliveredInsulationArea: insulationArea,
        table.deliveredGlueCount: glueCount,
        table.updatedAt: DateTime.now().toLocal().toString(),
      },
      where: {table.id: taskId},
    );
  }

  @override
  Future<List<MissionTaskWorkerModel>> getTaskWorkers(
    int taskId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = MissionTaskWorkersTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.missionTaskId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [taskId, limit, offset],
    );
    return result.map((json) => MissionTaskWorkerModel.fromJson(json)).toList();
  }

  @override
  Future<MissionTaskWorkerModel> assignWorkerToTask(
    MissionTaskWorkerModel workerModel,
  ) async {
    final table = MissionTaskWorkersTable();
    final map = workerModel.toJson();
    map.remove('id'); // Remove id to let DB auto-generate

    final id = await _sqliteService.insert(
      table: table.tableName,
      data: map,
    );
    return workerModel.copyWith(id: id);
  }

  @override
  Future<void> removeWorkerFromTask(int assignmentId) async {
    final table = MissionTaskWorkersTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isDeleted: 1,
        table.updatedAt: DateTime.now().toLocal().toString(),
      },
      where: {table.id: assignmentId},
    );
  }

  @override
  Future<List<MediaModel>> getMosqueMedia(
    int mosqueId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = MediaTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.mosqueId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [mosqueId, limit, offset],
    );
    return result.map((json) => MediaModel.fromJson(json)).toList();
  }

  @override
  Future<MediaModel> addMedia(MediaModel mediaModel) async {
    final table = MediaTable();
    final map = mediaModel.toJson();
    map.remove('id');

    final id = await _sqliteService.insert(
      table: table.tableName,
      data: map,
    );
    return mediaModel.copyWith(id: id);
  }

  @override
  Future<void> deleteMedia(int mediaId) async {
    final table = MediaTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isDeleted: 1,
        table.updatedAt: DateTime.now().toLocal().toString(),
      },
      where: {table.id: mediaId},
    );
  }
}
