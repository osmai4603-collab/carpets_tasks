import '../../domain/entities/mission_task_worker_entity.dart';

class MissionTaskWorkerModel extends MissionTaskWorkerEntity {
  const MissionTaskWorkerModel({
    required super.id,
    required super.missionTaskId,
    required super.workerId,
    required super.assignedArea,
    required super.earnedAmount,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory MissionTaskWorkerModel.fromJson(Map<String, dynamic> json) {
    return MissionTaskWorkerModel(
      id: json['id'] as int,
      missionTaskId: json['mission_task_id'] as int,
      workerId: json['worker_id'] as int,
      assignedArea: (json['assigned_area'] as num).toDouble(),
      earnedAmount: (json['earned_amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDeleted: (json['is_deleted'] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mission_task_id': missionTaskId,
      'worker_id': workerId,
      'assigned_area': assignedArea,
      'earned_amount': earnedAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  MissionTaskWorkerModel copyWith({
    int? id,
    int? missionTaskId,
    int? workerId,
    double? assignedArea,
    double? earnedAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MissionTaskWorkerModel(
      id: id ?? this.id,
      missionTaskId: missionTaskId ?? this.missionTaskId,
      workerId: workerId ?? this.workerId,
      assignedArea: assignedArea ?? this.assignedArea,
      earnedAmount: earnedAmount ?? this.earnedAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
