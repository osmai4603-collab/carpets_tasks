import 'package:carpets_tasks/features/finances/data/models/purchase_model.dart';
import 'package:carpets_tasks/features/finances/data/models/transporter_transaction_model.dart';
import 'package:carpets_tasks/features/finances/data/models/worker_transaction_model.dart';

import '../../domain/entities/financial_summary_entity.dart';

abstract class FinancesLocalDataSource {
  // Purchases
  Future<List<PurchaseModel>> getPurchases(
    int missionId, {
    int limit = 20,
    int offset = 0,
  });
  Future<int> addPurchase(PurchaseModel purchase);
  Future<void> updatePurchase(PurchaseModel purchase);
  Future<void> deletePurchase(int id);

  // Worker Transactions
  Future<List<WorkerTransactionModel>> getWorkerTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  });
  Future<int> addWorkerTransaction(WorkerTransactionModel transaction);
  Future<void> updateWorkerTransaction(WorkerTransactionModel transaction);
  Future<void> deleteWorkerTransaction(int id);

  // Transporter Transactions
  Future<List<TransporterTransactionModel>> getTransporterTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  });
  Future<int> addTransporterTransaction(
    TransporterTransactionModel transaction,
  );
  Future<void> updateTransporterTransaction(
    TransporterTransactionModel transaction,
  );
  Future<void> deleteTransporterTransaction(int id);

  // Financial Summary
  Future<FinancialSummaryEntity> getMissionFinancialSummary(int missionId);
}
