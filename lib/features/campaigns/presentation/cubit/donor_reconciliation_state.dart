import 'package:equatable/equatable.dart';

import '../../domain/entities/donor_reconciliation_entity.dart';

abstract class DonorReconciliationState extends Equatable {
  const DonorReconciliationState();

  @override
  List<Object?> get props => [];
}

class DonorReconciliationInitial extends DonorReconciliationState {}

class DonorReconciliationLoading extends DonorReconciliationState {}

class DonorReconciliationLoaded extends DonorReconciliationState {
  final List<DonorReconciliationEntity> records;

  const DonorReconciliationLoaded({required this.records});

  @override
  List<Object?> get props => [records];
}

class DonorReconciliationError extends DonorReconciliationState {
  final String message;

  const DonorReconciliationError({required this.message});

  @override
  List<Object?> get props => [message];
}
