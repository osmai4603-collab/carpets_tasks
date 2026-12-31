import '../../../../core/database/sqlite_service.dart';
import '../../../../core/enums/mosque_task_status.dart';
import '../../../../core/tables/media_table.dart';
import '../../../../core/tables/missions_table.dart';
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
    int? limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = MissionTasksTable();
    final pagination = limit == null ? 'LIMIT -1 OFFSET ?' : 'LIMIT ? OFFSET ?';
    final parameters = limit == null
        ? [missionId, offset]
        : [missionId, limit, offset];
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.taskNumber}, ${table.id} $pagination',
      parameters,
    );
    return result.map((json) => MissionTaskModel.fromJson(json)).toList();
  }

  @override
  Future<void> reorderMissionTasks(
    int missionId,
    List<int> orderedTaskIds,
  ) async {
    final db = await _sqliteService.database;
    db.execute('BEGIN IMMEDIATE');
    try {
      final table = MissionTasksTable();
      final activeTasks = db.select(
        'SELECT ${table.id} FROM ${table.tableName} '
        'WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0 '
        'ORDER BY ${table.taskNumber}, ${table.id}',
        [missionId],
      );
      final activeTaskIds = activeTasks
          .map((row) => row[table.id] as int)
          .toList();
      if (orderedTaskIds.length != activeTaskIds.length ||
          orderedTaskIds.toSet().length != orderedTaskIds.length ||
          !orderedTaskIds.toSet().containsAll(activeTaskIds)) {
        throw ArgumentError(
          'Reorder must include every active task in the campaign exactly once',
        );
      }

      db.execute(
        'UPDATE ${table.tableName} SET ${table.taskNumber} = -${table.taskNumber} '
        'WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0',
        [missionId],
      );
      final updateTaskNumber = db.prepare(
        'UPDATE ${table.tableName} SET ${table.taskNumber} = ? '
        'WHERE ${table.id} = ? AND ${table.missionId} = ? '
        'AND ${table.isDeleted} = 0',
      );
      try {
        for (var index = 0; index < orderedTaskIds.length; index++) {
          updateTaskNumber.execute([
            index + 1,
            orderedTaskIds[index],
            missionId,
          ]);
        }
      } finally {
        updateTaskNumber.close();
      }
      db.execute('COMMIT');
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          StateError(
            'Mission task reorder failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  @override
  Future<MissionTaskModel> createMissionTask(
    MissionTaskModel missionTask,
  ) async {
    _validateMissionTask(missionTask);
    await _validateMissionTaskDueDate(missionTask);
    final table = MissionTasksTable();
    final values = missionTask.toJson()..remove(table.id);
    final id = await _sqliteService.insert(
      table: table.tableName,
      data: values,
    );
    final db = await _sqliteService.database;
    final insertedTask = db.select(
      'SELECT ${table.taskNumber} FROM ${table.tableName} '
      'WHERE ${table.id} = ?',
      [id],
    );
    if (insertedTask.isEmpty) {
      throw StateError('Inserted mission task could not be reloaded');
    }
    return missionTask.copyWith(
      id: id,
      taskNumber: insertedTask.single[table.taskNumber] as int,
    );
  }

  @override
  Future<void> updateMissionTask(MissionTaskModel missionTask) async {
    _validateMissionTask(missionTask);
    await _validateMissionTaskDueDate(missionTask);
    final db = await _sqliteService.database;
    final table = MissionTasksTable();
    final existingTask = db.select(
      'SELECT ${table.id} FROM ${table.tableName} '
      'WHERE ${table.id} = ? AND ${table.missionId} = ? '
      'AND ${table.isDeleted} = 0',
      [missionTask.id, missionTask.missionId],
    );
    if (existingTask.isEmpty) {
      throw StateError('Mission task not found in this campaign');
    }

    db.execute(
      'UPDATE ${table.tableName} SET '
      '${table.mosqueId} = ?, ${table.priority} = ?, '
      '${table.carpetArea} = ?, ${table.insulationArea} = ?, '
      '${table.glueCount} = ?, ${table.dueDate} = ?, ${table.updatedAt} = ? '
      'WHERE ${table.id} = ? AND ${table.missionId} = ? '
      'AND ${table.isDeleted} = 0',
      [
        missionTask.mosqueId,
        missionTask.priority,
        missionTask.carpetArea,
        missionTask.insulationArea,
        missionTask.glueCount,
        missionTask.toJson()[table.dueDate],
        missionTask.updatedAt.toIso8601String(),
        missionTask.id,
        missionTask.missionId,
      ],
    );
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
    if (!MissionTaskStatus.values.any(
      (taskStatus) => taskStatus.name == status,
    )) {
      throw ArgumentError.value(
        status,
        'status',
        'Unknown mission task status',
      );
    }

    final db = await _sqliteService.database;
    final table = MissionTasksTable();
    final existingTask = db.select(
      'SELECT ${table.id}, ${table.taskStatus} FROM ${table.tableName} '
      'WHERE ${table.id} = ? AND ${table.isDeleted} = 0',
      [taskId],
    );
    if (existingTask.isEmpty) {
      throw StateError('Mission task not found');
    }
    final tableRow = existingTask.first;
    final currentStatus = MissionTaskStatus.fromName(
      tableRow[table.taskStatus] as String,
    );
    final nextStatus = MissionTaskStatus.fromName(status);
    if (!currentStatus.canTransitionTo(nextStatus)) {
      throw ArgumentError.value(
        status,
        'status',
        'Invalid mission task status transition',
      );
    }

    db.execute(
      'UPDATE ${table.tableName} SET ${table.taskStatus} = ?, '
      '${table.updatedAt} = ? WHERE ${table.id} = ? AND ${table.isDeleted} = 0',
      [status, DateTime.now().toIso8601String(), taskId],
    );
  }

  @override
  Future<void> updateMissionTaskDeliveredQuantities(
    int taskId,
    double carpetArea,
    double insulationArea,
    int glueCount,
  ) async {
    _validateQuantities(
      carpetArea: carpetArea,
      insulationArea: insulationArea,
      glueCount: glueCount,
      prefix: 'delivered',
    );

    final db = await _sqliteService.database;
    final table = MissionTasksTable();
    final existingTask = db.select(
      'SELECT ${table.id}, ${table.carpetArea}, ${table.insulationArea}, '
      '${table.glueCount} FROM ${table.tableName} '
      'WHERE ${table.id} = ? AND ${table.isDeleted} = 0',
      [taskId],
    );
    if (existingTask.isEmpty) {
      throw StateError('Mission task not found');
    }
    final tableRow = existingTask.first;
    final plannedCarpetArea = (tableRow[table.carpetArea] as num).toDouble();
    final plannedInsulationArea = (tableRow[table.insulationArea] as num)
        .toDouble();
    final plannedGlueCount = tableRow[table.glueCount] as int;
    if (carpetArea > plannedCarpetArea ||
        insulationArea > plannedInsulationArea ||
        glueCount > plannedGlueCount) {
      throw ArgumentError(
        'Delivered quantities cannot exceed planned quantities',
      );
    }

    db.execute(
      'UPDATE ${table.tableName} SET ${table.deliveredCarpetArea} = ?, '
      '${table.deliveredInsulationArea} = ?, ${table.deliveredGlueCount} = ?, '
      '${table.updatedAt} = ? WHERE ${table.id} = ? AND ${table.isDeleted} = 0',
      [
        carpetArea,
        insulationArea,
        glueCount,
        DateTime.now().toIso8601String(),
        taskId,
      ],
    );
  }

  void _validateMissionTask(MissionTaskModel task) {
    _validateQuantities(
      carpetArea: task.carpetArea,
      insulationArea: task.insulationArea,
      glueCount: task.glueCount,
      prefix: 'required',
    );
    _validateQuantities(
      carpetArea: task.deliveredCarpetArea,
      insulationArea: task.deliveredInsulationArea,
      glueCount: task.deliveredGlueCount,
      prefix: 'delivered',
    );
    if (task.deliveredCarpetArea > task.carpetArea ||
        task.deliveredInsulationArea > task.insulationArea ||
        task.deliveredGlueCount > task.glueCount) {
      throw ArgumentError(
        'Delivered quantities cannot exceed planned quantities',
      );
    }

    if (task.priority != 'normal' && task.priority != 'important') {
      throw ArgumentError.value(
        task.priority,
        'priority',
        'Unknown mission task priority',
      );
    }
    if (!MissionTaskStatus.values.any(
      (status) => status.name == task.taskStatus.name,
    )) {
      throw ArgumentError.value(
        task.taskStatus,
        'taskStatus',
        'Unknown mission task status',
      );
    }
  }

  Future<void> _validateMissionTaskDueDate(MissionTaskModel task) async {
    final dueDate = task.dueDate;
    if (dueDate == null) return;

    final db = await _sqliteService.database;
    final missionTable = MissionsTable();
    final missions = db.select(
      'SELECT ${missionTable.startDate}, ${missionTable.endDate} '
      'FROM ${missionTable.tableName} WHERE ${missionTable.id} = ?',
      [task.missionId],
    );
    if (missions.isEmpty) {
      throw StateError('Mission not found for task due-date validation');
    }

    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final mission = missions.single;
    final startValue = mission[missionTable.startDate] as String?;
    if (startValue != null && dueDay.isBefore(_dateOnly(startValue))) {
      throw ArgumentError(
        'Task due date cannot be before the campaign start date',
      );
    }
    final endValue = mission[missionTable.endDate] as String?;
    if (endValue != null && dueDay.isAfter(_dateOnly(endValue))) {
      throw ArgumentError(
        'Task due date cannot be after the campaign end date',
      );
    }
  }

  DateTime _dateOnly(String value) {
    final parsed = DateTime.parse(value);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  void _validateQuantities({
    required double carpetArea,
    required double insulationArea,
    required int glueCount,
    required String prefix,
  }) {
    if (!carpetArea.isFinite || carpetArea < 0) {
      throw ArgumentError.value(
        carpetArea,
        '${prefix}CarpetArea',
        'Must be a finite non-negative number',
      );
    }
    if (!insulationArea.isFinite || insulationArea < 0) {
      throw ArgumentError.value(
        insulationArea,
        '${prefix}InsulationArea',
        'Must be a finite non-negative number',
      );
    }
    if (glueCount < 0) {
      throw ArgumentError.value(
        glueCount,
        '${prefix}GlueCount',
        'Must be a non-negative integer',
      );
    }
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
    if (workerModel.assignedArea <= 0) {
      throw ArgumentError('مساحة التخصيص يجب أن تكون أكبر من صفر');
    }
    if (workerModel.earnedAmount < 0) {
      throw ArgumentError('الأجر المتوقع لا يمكن أن يكون بالسالب');
    }

    final table = MissionTaskWorkersTable();
    final db = await _sqliteService.database;
    final activeDuplicate = db.select(
      'SELECT ${table.id} FROM ${table.tableName} '
      'WHERE ${table.missionTaskId} = ? AND ${table.workerId} = ? '
      'AND ${table.isDeleted} = 0',
      [workerModel.missionTaskId, workerModel.workerId],
    );
    if (activeDuplicate.isNotEmpty) {
      throw StateError('هذا العامل معيّن بالفعل لهذه المهمة');
    }

    final deletedAssignment = db.select(
      'SELECT ${table.id} FROM ${table.tableName} '
      'WHERE ${table.missionTaskId} = ? AND ${table.workerId} = ? '
      'AND ${table.isDeleted} = 1',
      [workerModel.missionTaskId, workerModel.workerId],
    );
    if (deletedAssignment.isNotEmpty) {
      final assignmentId = deletedAssignment.first[table.id] as int;
      await _sqliteService.update(
        table: table.tableName,
        data: {
          table.assignedArea: workerModel.assignedArea,
          table.earnedAmount: workerModel.earnedAmount,
          table.updatedAt: DateTime.now().toIso8601String(),
          table.isDeleted: 0,
        },
        where: {table.id: assignmentId},
      );
      return workerModel.copyWith(id: assignmentId);
    }

    final map = workerModel.toJson();
    map.remove('id'); // Remove id to let DB auto-generate

    final id = await _sqliteService.insert(table: table.tableName, data: map);
    return workerModel.copyWith(id: id);
  }

  @override
  Future<MissionTaskWorkerModel> updateWorkerAssignment(
    MissionTaskWorkerModel workerModel,
  ) async {
    if (workerModel.assignedArea <= 0) {
      throw ArgumentError('مساحة التخصيص يجب أن تكون أكبر من صفر');
    }
    if (workerModel.earnedAmount < 0) {
      throw ArgumentError('الأجر المتوقع لا يمكن أن يكون بالسالب');
    }

    final table = MissionTaskWorkersTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.assignedArea: workerModel.assignedArea,
        table.earnedAmount: workerModel.earnedAmount,
        table.updatedAt: DateTime.now().toIso8601String(),
      },
      where: {table.id: workerModel.id},
    );
    return workerModel;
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
    int? missionTaskId,
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = MediaTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.mosqueId} = ? '
      'AND ${table.isDeleted} = 0 AND (? IS NULL OR '
      '${table.missionTaskId} IS NULL OR ${table.missionTaskId} = ?) '
      'ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [mosqueId, missionTaskId, missionTaskId, limit, offset],
    );
    return result.map((json) => MediaModel.fromJson(json)).toList();
  }

  @override
  Future<MediaModel> addMedia(MediaModel mediaModel) async {
    final table = MediaTable();
    if (mediaModel.captureToken != null) {
      final db = await _sqliteService.database;
      final existing = db.select(
        'SELECT * FROM ${table.tableName} '
        'WHERE ${table.captureToken} = ?',
        [mediaModel.captureToken],
      );
      if (existing.isNotEmpty) {
        return MediaModel.fromJson(existing.single);
      }
    }
    final map = mediaModel.toJson();
    map.remove('id');

    final id = await _sqliteService.insert(table: table.tableName, data: map);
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
