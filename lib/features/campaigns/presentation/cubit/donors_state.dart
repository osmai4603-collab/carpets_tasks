import 'package:equatable/equatable.dart';

import '../../domain/entities/donor_entity.dart';

abstract class DonorsState extends Equatable {
  const DonorsState();

  @override
  List<Object?> get props => [];
}

class DonorsInitial extends DonorsState {}

class DonorsLoading extends DonorsState {}

class DonorsLoaded extends DonorsState {
  final List<DonorEntity> donors;

  const DonorsLoaded({required this.donors});

  @override
  List<Object?> get props => [donors];
}

class DonorsError extends DonorsState {
  final String message;

  const DonorsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class DonorActionSuccess extends DonorsState {
  final String message;

  const DonorActionSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
