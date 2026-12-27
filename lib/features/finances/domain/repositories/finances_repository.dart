import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/financial_summary_entity.dart';
import '../entities/purchase_entity.dart';
import '../entities/transporter_transaction_entity.dart';
import '../entities/worker_transaction_entity.dart';

abstract class FinancesRepository {
  // Purchases
  Future<Either<Failure, List<PurchaseEntity>>> getPurchases(
    int missionId, {
    int limit = 20,
    int offset = 0,
  });
  Future<Either<Failure, int>> addPurchase(PurchaseEntity purchase);
  Future<Either<Failure, void>> updatePurchase(PurchaseEntity purchase);
  Future<Either<Failure, void>> deletePurchase(int id);

  // Worker Transactions
  Future<Either<Failure, List<WorkerTransactionEntity>>> getWorkerTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  });
  Future<Either<Failure, int>> addWorkerTransaction(
      WorkerTransactionEntity transaction);
  Future<Either<Failure, void>> updateWorkerTransaction(
      WorkerTransactionEntity transaction);
  Future<Either<Failure, void>> deleteWorkerTransaction(int id);

  // Transporter Transactions
  Future<Either<Failure, List<TransporterTransactionEntity>>>
      getTransporterTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  });
  Future<Either<Failure, int>> addTransporterTransaction(
      TransporterTransactionEntity transaction);
  Future<Either<Failure, void>> updateTransporterTransaction(
      TransporterTransactionEntity transaction);
  Future<Either<Failure, void>> deleteTransporterTransaction(int id);

  // Financial Summary
  Future<Either<Failure, FinancialSummaryEntity>> getMissionFinancialSummary(
      int missionId);
}
