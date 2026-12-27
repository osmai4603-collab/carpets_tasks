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
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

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
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
