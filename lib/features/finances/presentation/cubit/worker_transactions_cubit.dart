import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/worker_transaction_entity.dart';
import '../../domain/usecases/worker_transactions_usecases.dart';

part 'worker_transactions_state.dart';

class WorkerTransactionsCubit extends Cubit<WorkerTransactionsState> {
  final GetWorkerTransactionsUseCase _getWorkerTransactionsUseCase;
  final AddWorkerTransactionUseCase _addWorkerTransactionUseCase;
  final UpdateWorkerTransactionUseCase _updateWorkerTransactionUseCase;
  final DeleteWorkerTransactionUseCase _deleteWorkerTransactionUseCase;

  WorkerTransactionsCubit({
    required GetWorkerTransactionsUseCase getWorkerTransactionsUseCase,
    required AddWorkerTransactionUseCase addWorkerTransactionUseCase,
    required UpdateWorkerTransactionUseCase updateWorkerTransactionUseCase,
    required DeleteWorkerTransactionUseCase deleteWorkerTransactionUseCase,
  })  : _getWorkerTransactionsUseCase = getWorkerTransactionsUseCase,
        _addWorkerTransactionUseCase = addWorkerTransactionUseCase,
        _updateWorkerTransactionUseCase = updateWorkerTransactionUseCase,
        _deleteWorkerTransactionUseCase = deleteWorkerTransactionUseCase,
        super(WorkerTransactionsInitial());

  Future<void> getWorkerTransactions(int missionId, {int limit = 20, int offset = 0}) async {
    emit(WorkerTransactionsLoading());
    final result = await _getWorkerTransactionsUseCase(
      params: GetWorkerTransactionsParams(missionId: missionId, limit: limit, offset: offset),
    );
    result.fold(
      (failure) => emit(WorkerTransactionsError(failure.message)),
      (transactions) => emit(WorkerTransactionsLoaded(transactions)),
    );
  }

  Future<void> addWorkerTransaction(WorkerTransactionEntity transaction) async {
    emit(WorkerTransactionsLoading());
    final result = await _addWorkerTransactionUseCase(params: AddWorkerTransactionParams(transaction: transaction));
    result.fold(
      (failure) => emit(WorkerTransactionsError(failure.message)),
      (_) => getWorkerTransactions(transaction.missionId),
    );
  }

  Future<void> updateWorkerTransaction(WorkerTransactionEntity transaction) async {
    emit(WorkerTransactionsLoading());
    final result = await _updateWorkerTransactionUseCase(params: UpdateWorkerTransactionParams(transaction: transaction));
    result.fold(
      (failure) => emit(WorkerTransactionsError(failure.message)),
      (_) => getWorkerTransactions(transaction.missionId),
    );
  }

  Future<void> deleteWorkerTransaction(int id, int missionId) async {
    emit(WorkerTransactionsLoading());
    final result = await _deleteWorkerTransactionUseCase(params: DeleteWorkerTransactionParams(id: id));
    result.fold(
      (failure) => emit(WorkerTransactionsError(failure.message)),
      (_) => getWorkerTransactions(missionId),
    );
  }
}
