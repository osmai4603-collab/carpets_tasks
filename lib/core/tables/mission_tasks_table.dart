final class MissionTasksTable {
  static const MissionTasksTable _instance = MissionTasksTable._internal();
  factory MissionTasksTable() => _instance;
  const MissionTasksTable._internal();

  final String tableName = 'mission_tasks';

  final String id = 'id';
  final String missionId = 'mission_id';
  final String mosqueId = 'mosque_id';
  final String priority = 'priority';
  final String carpetArea = 'carpet_area';
  final String insulationArea = 'insulation_area';
  final String glueCount = 'glue_count';
  final String deliveredCarpetArea = 'delivered_carpet_area';
  final String deliveredInsulationArea = 'delivered_insulation_area';
  final String deliveredGlueCount = 'delivered_glue_count';
  final String taskNumber = 'task_number';

  /// حالات مهمة المسجد المتاحة (MissionTaskStatus):
  /// - `pending`: قيد الانتظار
  /// - `inProgress`: قيد العمل/التنفيذ
  /// - `completed`: مكتملة
  final String taskStatus = 'task_status';
  final String dueDate = 'due_date';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    missionId,
    mosqueId,
    priority,
    carpetArea,
    insulationArea,
    glueCount,
    deliveredCarpetArea,
    deliveredInsulationArea,
    deliveredGlueCount,
    taskNumber,
    taskStatus,
    dueDate,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
