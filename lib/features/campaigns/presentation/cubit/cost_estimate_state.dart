import 'package:equatable/equatable.dart';

import '../../domain/entities/cost_estimate_entity.dart';

abstract class CostEstimateState extends Equatable {
  const CostEstimateState();

  @override
  List<Object?> get props => [];
}

class CostEstimateInitial extends CostEstimateState {}

class CostEstimateLoading extends CostEstimateState {}

class CostEstimateLoaded extends CostEstimateState {
  final CostEstimateEntity? costEstimate;

  const CostEstimateLoaded({this.costEstimate});

  @override
  List<Object?> get props => [costEstimate];
}

class CostEstimateError extends CostEstimateState {
  final String message;

  const CostEstimateError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CostEstimateActionSuccess extends CostEstimateState {
  final String message;

  const CostEstimateActionSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
