import 'package:bloc/bloc.dart';

import '../../domain/entities/cost_estimate_entity.dart';
import '../../domain/usecases/cost_estimate_usecases.dart';
import 'cost_estimate_state.dart';

class CostEstimateCubit extends Cubit<CostEstimateState> {
  final GetCostEstimateUseCase getCostEstimateUseCase;
  final AddCostEstimateUseCase addCostEstimateUseCase;
  final UpdateCostEstimateUseCase updateCostEstimateUseCase;

  CostEstimateCubit({
    required this.getCostEstimateUseCase,
    required this.addCostEstimateUseCase,
    required this.updateCostEstimateUseCase,
  }) : super(CostEstimateInitial());

  Future<void> fetchCostEstimate(int missionId) async {
    emit(CostEstimateLoading());
    final failureOrCostEstimate = await getCostEstimateUseCase(missionId);
    failureOrCostEstimate.fold(
      (failure) => emit(CostEstimateError(message: failure.message)),
      (costEstimate) => emit(CostEstimateLoaded(costEstimate: costEstimate)),
    );
  }

  Future<void> addCostEstimate(CostEstimateEntity costEstimate) async {
    emit(CostEstimateLoading());
    final failureOrId = await addCostEstimateUseCase(costEstimate);
    failureOrId.fold(
      (failure) => emit(CostEstimateError(message: failure.message)),
      (_) {
        emit(const CostEstimateActionSuccess(message: 'Cost estimate added successfully'));
        fetchCostEstimate(costEstimate.missionId);
      },
    );
  }

  Future<void> updateCostEstimate(CostEstimateEntity costEstimate) async {
    emit(CostEstimateLoading());
    final failureOrUnit = await updateCostEstimateUseCase(costEstimate);
    failureOrUnit.fold(
      (failure) => emit(CostEstimateError(message: failure.message)),
      (_) {
        emit(const CostEstimateActionSuccess(message: 'Cost estimate updated successfully'));
        fetchCostEstimate(costEstimate.missionId);
      },
    );
  }
}
