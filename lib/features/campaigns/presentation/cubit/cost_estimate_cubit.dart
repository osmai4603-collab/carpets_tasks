import 'package:bloc/bloc.dart';

import '../../domain/entities/cost_estimate_entity.dart';
import '../../domain/usecases/cost_estimate_usecases.dart';
import 'cost_estimate_state.dart';

class CostEstimateCubit extends Cubit<CostEstimateState> {
  final GetCostEstimateUseCase getCostEstimateUseCase;
  final GetCostEstimateQuantitiesUseCase getCostEstimateQuantitiesUseCase;
  final AddCostEstimateUseCase addCostEstimateUseCase;
  final UpdateCostEstimateUseCase updateCostEstimateUseCase;

  CostEstimateCubit({
    required this.getCostEstimateUseCase,
    required this.getCostEstimateQuantitiesUseCase,
    required this.addCostEstimateUseCase,
    required this.updateCostEstimateUseCase,
  }) : super(CostEstimateInitial());

  Future<void> fetchCostEstimate(int missionId) async {
    emit(CostEstimateLoading());
    final failureOrCostEstimate = await getCostEstimateUseCase(missionId);
    await failureOrCostEstimate.fold(
      (failure) async => emit(CostEstimateError(message: failure.message)),
      (costEstimate) async {
        final failureOrQuantities = await getCostEstimateQuantitiesUseCase(
          missionId,
        );
        failureOrQuantities.fold(
          (failure) => emit(CostEstimateError(message: failure.message)),
          (quantities) => emit(
            CostEstimateLoaded(
              costEstimate: costEstimate,
              quantities: quantities,
            ),
          ),
        );
      },
    );
  }

  Future<void> addCostEstimate(CostEstimateEntity costEstimate) async {
    emit(CostEstimateLoading());
    final failureOrId = await addCostEstimateUseCase(costEstimate);
    await failureOrId.fold(
      (failure) async => emit(CostEstimateError(message: failure.message)),
      (_) async {
        emit(
          const CostEstimateActionSuccess(
            message: 'Cost estimate added successfully',
          ),
        );
        await fetchCostEstimate(costEstimate.missionId);
      },
    );
  }

  Future<void> updateCostEstimate(CostEstimateEntity costEstimate) async {
    emit(CostEstimateLoading());
    final failureOrUnit = await updateCostEstimateUseCase(costEstimate);
    await failureOrUnit.fold(
      (failure) async => emit(CostEstimateError(message: failure.message)),
      (_) async {
        emit(
          const CostEstimateActionSuccess(
            message: 'Cost estimate updated successfully',
          ),
        );
        await fetchCostEstimate(costEstimate.missionId);
      },
    );
  }
}
