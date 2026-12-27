import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/transporter_transaction_entity.dart';
import '../../domain/usecases/transporter_transactions_usecases.dart';

part 'transporter_transactions_state.dart';

class TransporterTransactionsCubit extends Cubit<TransporterTransactionsState> {
  final GetTransporterTransactionsUseCase _getTransporterTransactionsUseCase;
  final AddTransporterTransactionUseCase _addTransporterTransactionUseCase;
  final UpdateTransporterTransactionUseCase _updateTransporterTransactionUseCase;
  final DeleteTransporterTransactionUseCase _deleteTransporterTransactionUseCase;

  TransporterTransactionsCubit({
    required GetTransporterTransactionsUseCase getTransporterTransactionsUseCase,
    required AddTransporterTransactionUseCase addTransporterTransactionUseCase,
    required UpdateTransporterTransactionUseCase updateTransporterTransactionUseCase,
    required DeleteTransporterTransactionUseCase deleteTransporterTransactionUseCase,
  })  : _getTransporterTransactionsUseCase = getTransporterTransactionsUseCase,
        _addTransporterTransactionUseCase = addTransporterTransactionUseCase,
        _updateTransporterTransactionUseCase = updateTransporterTransactionUseCase,
        _deleteTransporterTransactionUseCase = deleteTransporterTransactionUseCase,
        super(TransporterTransactionsInitial());

  Future<void> getTransporterTransactions(int missionId, {int limit = 20, int offset = 0}) async {
    emit(TransporterTransactionsLoading());
    final result = await _getTransporterTransactionsUseCase(
      params: GetTransporterTransactionsParams(missionId: missionId, limit: limit, offset: offset),
    );
    result.fold(
      (failure) => emit(TransporterTransactionsError(failure.message)),
      (transactions) => emit(TransporterTransactionsLoaded(transactions)),
    );
  }

  Future<void> addTransporterTransaction(TransporterTransactionEntity transaction) async {
    emit(TransporterTransactionsLoading());
    final result = await _addTransporterTransactionUseCase(params: AddTransporterTransactionParams(transaction: transaction));
    result.fold(
      (failure) => emit(TransporterTransactionsError(failure.message)),
      (_) => getTransporterTransactions(transaction.missionId),
    );
  }

  Future<void> updateTransporterTransaction(TransporterTransactionEntity transaction) async {
    emit(TransporterTransactionsLoading());
    final result = await _updateTransporterTransactionUseCase(params: UpdateTransporterTransactionParams(transaction: transaction));
    result.fold(
      (failure) => emit(TransporterTransactionsError(failure.message)),
      (_) => getTransporterTransactions(transaction.missionId),
    );
  }

  Future<void> deleteTransporterTransaction(int id, int missionId) async {
    emit(TransporterTransactionsLoading());
    final result = await _deleteTransporterTransactionUseCase(params: DeleteTransporterTransactionParams(id: id));
    result.fold(
      (failure) => emit(TransporterTransactionsError(failure.message)),
      (_) => getTransporterTransactions(missionId),
    );
  }
}
