part of 'worker_transactions_cubit.dart';

abstract class WorkerTransactionsState extends Equatable {
  const WorkerTransactionsState();

  @override
  List<Object> get props => [];
}

class WorkerTransactionsInitial extends WorkerTransactionsState {}

class WorkerTransactionsLoading extends WorkerTransactionsState {}

class WorkerTransactionsLoaded extends WorkerTransactionsState {
  final List<WorkerTransactionEntity> transactions;

  const WorkerTransactionsLoaded(this.transactions);

  @override
  List<Object> get props => [transactions];
}

class WorkerTransactionsError extends WorkerTransactionsState {
  final String message;

  const WorkerTransactionsError(this.message);

  @override
  List<Object> get props => [message];
}
