import 'package:bloc/bloc.dart';

import '../../domain/usecases/donor_reconciliation_usecases.dart';
import 'donor_reconciliation_state.dart';

class DonorReconciliationCubit extends Cubit<DonorReconciliationState> {
  final GetLatestDonorReconciliationsUseCase getReconciliationsUseCase;
  final MarkDonorReconciliationReviewedUseCase markReviewedUseCase;

  DonorReconciliationCubit({
    required this.getReconciliationsUseCase,
    required this.markReviewedUseCase,
  }) : super(DonorReconciliationInitial());

  Future<void> fetchReconciliations() async {
    emit(DonorReconciliationLoading());
    final result = await getReconciliationsUseCase();
    result.fold(
      (failure) => emit(DonorReconciliationError(message: failure.message)),
      (records) => emit(DonorReconciliationLoaded(records: records)),
    );
  }

  Future<void> markReviewed({required int id, required String note}) async {
    emit(DonorReconciliationLoading());
    final result = await markReviewedUseCase(id: id, note: note);
    await result.match(
      (failure) async =>
          emit(DonorReconciliationError(message: failure.message)),
      (_) async {
        final refreshed = await getReconciliationsUseCase();
        refreshed.fold(
          (failure) => emit(DonorReconciliationError(message: failure.message)),
          (updated) => emit(DonorReconciliationLoaded(records: updated)),
        );
      },
    );
  }
}
