import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/financial_summary_entity.dart';
import '../../domain/usecases/financial_summary_usecases.dart';

part 'financial_summary_state.dart';

class FinancialSummaryCubit extends Cubit<FinancialSummaryState> {
  final GetMissionFinancialSummaryUseCase _getMissionFinancialSummaryUseCase;

  FinancialSummaryCubit({
    required GetMissionFinancialSummaryUseCase getMissionFinancialSummaryUseCase,
  })  : _getMissionFinancialSummaryUseCase = getMissionFinancialSummaryUseCase,
        super(FinancialSummaryInitial());

  Future<void> getMissionFinancialSummary(int missionId) async {
    emit(FinancialSummaryLoading());
    final result = await _getMissionFinancialSummaryUseCase(
      params: GetMissionFinancialSummaryParams(missionId: missionId),
    );
    result.fold(
      (failure) => emit(FinancialSummaryError(failure.message)),
      (summary) => emit(FinancialSummaryLoaded(summary)),
    );
  }
}
