import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/financial_summary_entity.dart';
import '../../domain/entities/purchase_entity.dart';
import '../../domain/entities/transporter_transaction_entity.dart';
import '../../domain/entities/worker_transaction_entity.dart';
import '../../domain/repositories/finances_repository.dart';
import '../datasources/finances_local_datasource.dart';
import '../models/purchase_model.dart';
import '../models/transporter_transaction_model.dart';
import '../models/worker_transaction_model.dart';

class FinancesRepositoryImpl implements FinancesRepository {
  final FinancesLocalDataSource _localDataSource;

  FinancesRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, List<PurchaseEntity>>> getPurchases(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final purchases = await _localDataSource.getPurchases(
        missionId,
        limit: limit,
        offset: offset,
      );
      return Right(purchases);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get purchases: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, int>> addPurchase(PurchaseEntity purchase) async {
    try {
      final model = PurchaseModel.fromEntity(purchase);
      final id = await _localDataSource.addPurchase(model);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add purchase: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updatePurchase(PurchaseEntity purchase) async {
    try {
      final model = PurchaseModel.fromEntity(purchase);
      await _localDataSource.updatePurchase(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update purchase: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deletePurchase(int id) async {
    try {
      await _localDataSource.deletePurchase(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete purchase: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<WorkerTransactionEntity>>> getWorkerTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final transactions = await _localDataSource.getWorkerTransactions(
        missionId,
        limit: limit,
        offset: offset,
      );
      return Right(transactions);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get worker transactions: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, int>> addWorkerTransaction(
      WorkerTransactionEntity transaction) async {
    try {
      final model = WorkerTransactionModel.fromEntity(transaction);
      final id = await _localDataSource.addWorkerTransaction(model);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add worker transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateWorkerTransaction(
      WorkerTransactionEntity transaction) async {
    try {
      final model = WorkerTransactionModel.fromEntity(transaction);
      await _localDataSource.updateWorkerTransaction(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update worker transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteWorkerTransaction(int id) async {
    try {
      await _localDataSource.deleteWorkerTransaction(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete worker transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<TransporterTransactionEntity>>>
      getTransporterTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final transactions = await _localDataSource.getTransporterTransactions(
        missionId,
        limit: limit,
        offset: offset,
      );
      return Right(transactions);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get transporter transactions: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, int>> addTransporterTransaction(
      TransporterTransactionEntity transaction) async {
    try {
      final model = TransporterTransactionModel.fromEntity(transaction);
      final id = await _localDataSource.addTransporterTransaction(model);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add transporter transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateTransporterTransaction(
      TransporterTransactionEntity transaction) async {
    try {
      final model = TransporterTransactionModel.fromEntity(transaction);
      await _localDataSource.updateTransporterTransaction(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update transporter transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransporterTransaction(int id) async {
    try {
      await _localDataSource.deleteTransporterTransaction(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete transporter transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, FinancialSummaryEntity>> getMissionFinancialSummary(
      int missionId) async {
    try {
      final summary = await _localDataSource.getMissionFinancialSummary(missionId);
      return Right(summary);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get financial summary: ${e.toString()}'));
    }
  }
}
