part of 'financial_summary_cubit.dart';

abstract class FinancialSummaryState extends Equatable {
  const FinancialSummaryState();

  @override
  List<Object> get props => [];
}

class FinancialSummaryInitial extends FinancialSummaryState {}

class FinancialSummaryLoading extends FinancialSummaryState {}

class FinancialSummaryLoaded extends FinancialSummaryState {
  final FinancialSummaryEntity summary;

  const FinancialSummaryLoaded(this.summary);

  @override
  List<Object> get props => [summary];
}

class FinancialSummaryError extends FinancialSummaryState {
  final String message;

  const FinancialSummaryError(this.message);

  @override
  List<Object> get props => [message];
}
