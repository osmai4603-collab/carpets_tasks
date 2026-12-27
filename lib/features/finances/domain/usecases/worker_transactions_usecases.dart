import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/worker_transaction_entity.dart';
import '../repositories/finances_repository.dart';

class GetWorkerTransactionsUseCase {
  final FinancesRepository _repository;

  const GetWorkerTransactionsUseCase(this._repository);

  Future<Either<Failure, List<WorkerTransactionEntity>>> call({required GetWorkerTransactionsParams params}) async {
    return await _repository.getWorkerTransactions(
      params.missionId,
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetWorkerTransactionsParams extends Equatable {
  final int missionId;
  final int limit;
  final int offset;

  const GetWorkerTransactionsParams({
    required this.missionId,
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [missionId, limit, offset];
}

class AddWorkerTransactionUseCase {
  final FinancesRepository _repository;

  const AddWorkerTransactionUseCase(this._repository);

  Future<Either<Failure, int>> call({required AddWorkerTransactionParams params}) async {
    return await _repository.addWorkerTransaction(params.transaction);
  }
}

class AddWorkerTransactionParams extends Equatable {
  final WorkerTransactionEntity transaction;

  const AddWorkerTransactionParams({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class UpdateWorkerTransactionUseCase {
  final FinancesRepository _repository;

  const UpdateWorkerTransactionUseCase(this._repository);

  Future<Either<Failure, void>> call({required UpdateWorkerTransactionParams params}) async {
    return await _repository.updateWorkerTransaction(params.transaction);
  }
}

class UpdateWorkerTransactionParams extends Equatable {
  final WorkerTransactionEntity transaction;

  const UpdateWorkerTransactionParams({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class DeleteWorkerTransactionUseCase {
  final FinancesRepository _repository;

  const DeleteWorkerTransactionUseCase(this._repository);

  Future<Either<Failure, void>> call({required DeleteWorkerTransactionParams params}) async {
    return await _repository.deleteWorkerTransaction(params.id);
  }
}

class DeleteWorkerTransactionParams extends Equatable {
  final int id;

  const DeleteWorkerTransactionParams({required this.id});

  @override
  List<Object?> get props => [id];
}
