import 'package:equatable/equatable.dart';

import '../../domain/entities/mission_donor_entity.dart';

abstract class MissionDonorsState extends Equatable {
  const MissionDonorsState();

  @override
  List<Object?> get props => [];
}

class MissionDonorsInitial extends MissionDonorsState {}

class MissionDonorsLoading extends MissionDonorsState {}

class MissionDonorsLoaded extends MissionDonorsState {
  final List<MissionDonorEntity> missionDonors;

  const MissionDonorsLoaded({required this.missionDonors});

  @override
  List<Object?> get props => [missionDonors];
}

class MissionDonorsError extends MissionDonorsState {
  final String message;

  const MissionDonorsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class MissionDonorActionSuccess extends MissionDonorsState {
  final String message;

  const MissionDonorActionSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
