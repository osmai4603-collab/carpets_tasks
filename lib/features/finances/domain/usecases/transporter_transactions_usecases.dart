import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/transporter_transaction_entity.dart';
import '../repositories/finances_repository.dart';

class GetTransporterTransactionsUseCase {
  final FinancesRepository _repository;

  const GetTransporterTransactionsUseCase(this._repository);

  Future<Either<Failure, List<TransporterTransactionEntity>>> call({required GetTransporterTransactionsParams params}) async {
    return await _repository.getTransporterTransactions(
      params.missionId,
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetTransporterTransactionsParams extends Equatable {
  final int missionId;
  final int limit;
  final int offset;

  const GetTransporterTransactionsParams({
    required this.missionId,
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [missionId, limit, offset];
}

class AddTransporterTransactionUseCase {
  final FinancesRepository _repository;

  const AddTransporterTransactionUseCase(this._repository);

  Future<Either<Failure, int>> call({required AddTransporterTransactionParams params}) async {
    return await _repository.addTransporterTransaction(params.transaction);
  }
}

class AddTransporterTransactionParams extends Equatable {
  final TransporterTransactionEntity transaction;

  const AddTransporterTransactionParams({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class UpdateTransporterTransactionUseCase {
  final FinancesRepository _repository;

  const UpdateTransporterTransactionUseCase(this._repository);

  Future<Either<Failure, void>> call({required UpdateTransporterTransactionParams params}) async {
    return await _repository.updateTransporterTransaction(params.transaction);
  }
}

class UpdateTransporterTransactionParams extends Equatable {
  final TransporterTransactionEntity transaction;

  const UpdateTransporterTransactionParams({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class DeleteTransporterTransactionUseCase {
  final FinancesRepository _repository;

  const DeleteTransporterTransactionUseCase(this._repository);

  Future<Either<Failure, void>> call({required DeleteTransporterTransactionParams params}) async {
    return await _repository.deleteTransporterTransaction(params.id);
  }
}

class DeleteTransporterTransactionParams extends Equatable {
  final int id;

  const DeleteTransporterTransactionParams({required this.id});

  @override
  List<Object?> get props => [id];
}
