import 'package:equatable/equatable.dart';

import '../../domain/entities/mission_entity.dart';

abstract class MissionsState extends Equatable {
  const MissionsState();

  @override
  List<Object> get props => [];
}

class MissionsInitial extends MissionsState {}

class MissionsLoading extends MissionsState {}

class MissionsLoaded extends MissionsState {
  final List<MissionEntity> missions;

  const MissionsLoaded({required this.missions});

  @override
  List<Object> get props => [missions];
}

class MissionsError extends MissionsState {
  final String message;

  const MissionsError({required this.message});

  @override
  List<Object> get props => [message];
}

class MissionActionSuccess extends MissionsState {
  final String message;

  const MissionActionSuccess({required this.message});

  @override
  List<Object> get props => [message];
}
