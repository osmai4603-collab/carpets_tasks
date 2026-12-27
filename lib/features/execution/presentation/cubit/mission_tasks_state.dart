import 'package:equatable/equatable.dart';
import '../../domain/entities/mission_task_entity.dart';

abstract class MissionTasksState extends Equatable {
  const MissionTasksState();

  @override
  List<Object?> get props => [];
}

class MissionTasksInitial extends MissionTasksState {}

class MissionTasksLoading extends MissionTasksState {}

class MissionTasksLoaded extends MissionTasksState {
  final List<MissionTaskEntity> tasks;

  const MissionTasksLoaded({required this.tasks});

  @override
  List<Object?> get props => [tasks];
}

class MissionTaskOperationSuccess extends MissionTasksState {
  final String message;

  const MissionTaskOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class MissionTasksError extends MissionTasksState {
  final String message;

  const MissionTasksError({required this.message});

  @override
  List<Object?> get props => [message];
}
