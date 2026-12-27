import 'package:equatable/equatable.dart';
import '../../domain/entities/mission_task_worker_entity.dart';

abstract class TaskWorkersState extends Equatable {
  const TaskWorkersState();

  @override
  List<Object?> get props => [];
}

class TaskWorkersInitial extends TaskWorkersState {}

class TaskWorkersLoading extends TaskWorkersState {}

class TaskWorkersLoaded extends TaskWorkersState {
  final List<MissionTaskWorkerEntity> workers;

  const TaskWorkersLoaded({required this.workers});

  @override
  List<Object?> get props => [workers];
}

class TaskWorkerOperationSuccess extends TaskWorkersState {
  final String message;

  const TaskWorkerOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class TaskWorkersError extends TaskWorkersState {
  final String message;

  const TaskWorkersError({required this.message});

  @override
  List<Object?> get props => [message];
}
