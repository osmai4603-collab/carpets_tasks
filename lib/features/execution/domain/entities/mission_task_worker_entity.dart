import 'package:equatable/equatable.dart';

class MissionTaskWorkerEntity extends Equatable {
  final int id;
  final int missionTaskId;
  final int workerId;
  final double assignedArea;
  final double earnedAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const MissionTaskWorkerEntity({
    required this.id,
    required this.missionTaskId,
    required this.workerId,
    required this.assignedArea,
    required this.earnedAmount,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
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
