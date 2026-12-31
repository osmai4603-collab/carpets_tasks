import 'package:equatable/equatable.dart';
import '../../../../core/enums/mosque_task_status.dart';

class MissionTaskEntity extends Equatable {
  final int id;
  final int missionId;
  final int mosqueId;
  final String priority;
  final double carpetArea;
  final double insulationArea;
  final int glueCount;
  final double deliveredCarpetArea;
  final double deliveredInsulationArea;
  final int deliveredGlueCount;
  final int taskNumber;
  final MissionTaskStatus taskStatus;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const MissionTaskEntity({
    required this.id,
    required this.missionId,
    required this.mosqueId,
    required this.priority,
    required this.carpetArea,
    required this.insulationArea,
    required this.glueCount,
    required this.deliveredCarpetArea,
    required this.deliveredInsulationArea,
    required this.deliveredGlueCount,
    required this.taskNumber,
    required this.taskStatus,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  MissionTaskEntity copyWith({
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
    return MissionTaskEntity(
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

  @override
  List<Object?> get props => [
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
