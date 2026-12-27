part of 'transporter_transactions_cubit.dart';

abstract class TransporterTransactionsState extends Equatable {
  const TransporterTransactionsState();

  @override
  List<Object> get props => [];
}

class TransporterTransactionsInitial extends TransporterTransactionsState {}

class TransporterTransactionsLoading extends TransporterTransactionsState {}

class TransporterTransactionsLoaded extends TransporterTransactionsState {
  final List<TransporterTransactionEntity> transactions;

  const TransporterTransactionsLoaded(this.transactions);

  @override
  List<Object> get props => [transactions];
}

class TransporterTransactionsError extends TransporterTransactionsState {
  final String message;

  const TransporterTransactionsError(this.message);

  @override
  List<Object> get props => [message];
}
