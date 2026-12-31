import '../../../../core/enums/mosque_task_status.dart';
import '../../domain/entities/mission_task_entity.dart';

class MissionTaskModel extends MissionTaskEntity {
  const MissionTaskModel({
    required super.id,
    required super.missionId,
    required super.mosqueId,
    required super.priority,
    required super.carpetArea,
    required super.insulationArea,
    required super.glueCount,
    required super.deliveredCarpetArea,
    required super.deliveredInsulationArea,
    required super.deliveredGlueCount,
    required super.taskNumber,
    required super.taskStatus,
    super.dueDate,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory MissionTaskModel.fromJson(Map<String, dynamic> json) {
    return MissionTaskModel(
      id: json['id'] as int,
      missionId: json['mission_id'] as int,
      mosqueId: json['mosque_id'] as int,
      priority: json['priority'] as String,
      carpetArea: (json['carpet_area'] as num).toDouble(),
      insulationArea: (json['insulation_area'] as num).toDouble(),
      glueCount: json['glue_count'] as int,
      deliveredCarpetArea: (json['delivered_carpet_area'] as num).toDouble(),
      deliveredInsulationArea: (json['delivered_insulation_area'] as num)
          .toDouble(),
      deliveredGlueCount: json['delivered_glue_count'] as int,
      taskNumber: json['task_number'] as int,
      taskStatus: MissionTaskStatus.fromName(json['task_status'] as String),
      dueDate: json['due_date'] == null
          ? null
          : DateTime.parse(json['due_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDeleted: (json['is_deleted'] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mission_id': missionId,
      'mosque_id': mosqueId,
      'priority': priority,
      'carpet_area': carpetArea,
      'insulation_area': insulationArea,
      'glue_count': glueCount,
      'delivered_carpet_area': deliveredCarpetArea,
      'delivered_insulation_area': deliveredInsulationArea,
      'delivered_glue_count': deliveredGlueCount,
      'task_number': taskNumber,
      'task_status': taskStatus.name,
      'due_date': dueDate == null
          ? null
          : DateTime(
              dueDate!.year,
              dueDate!.month,
              dueDate!.day,
            ).toIso8601String().split('T').first,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  @override
  MissionTaskModel copyWith({
    int? id,
    int? missionId,
    int? mosqueId,
    String? priority,
    double? carpetArea,
    double? insulationArea,
    int? glueCount,
    double? deliveredCarpetArea,
    double? deliveredInsulationArea,
    int? deliveredGlueCount,
    int? taskNumber,
    MissionTaskStatus? taskStatus,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MissionTaskModel(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      mosqueId: mosqueId ?? this.mosqueId,
      priority: priority ?? this.priority,
      carpetArea: carpetArea ?? this.carpetArea,
      insulationArea: insulationArea ?? this.insulationArea,
      glueCount: glueCount ?? this.glueCount,
      deliveredCarpetArea: deliveredCarpetArea ?? this.deliveredCarpetArea,
      deliveredInsulationArea:
          deliveredInsulationArea ?? this.deliveredInsulationArea,
      deliveredGlueCount: deliveredGlueCount ?? this.deliveredGlueCount,
      taskNumber: taskNumber ?? this.taskNumber,
      taskStatus: taskStatus ?? this.taskStatus,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
