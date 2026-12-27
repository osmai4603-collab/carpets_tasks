final class MissionTaskWorkersTable {
  static const MissionTaskWorkersTable _instance = MissionTaskWorkersTable._internal();
  factory MissionTaskWorkersTable() => _instance;
  const MissionTaskWorkersTable._internal();

  final String tableName = 'mission_task_workers';

  final String id = 'id';
  final String missionTaskId = 'mission_task_id';
  final String workerId = 'worker_id';
  final String assignedArea = 'assigned_area';
  final String earnedAmount = 'earned_amount';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    missionTaskId,
    workerId,
    assignedArea,
    earnedAmount,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
