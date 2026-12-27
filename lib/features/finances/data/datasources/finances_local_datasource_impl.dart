import '../../../../core/database/sqlite_service.dart';
import '../../../../core/tables/missions_table.dart';
import '../../../../core/tables/purchases_table.dart';
import '../../../../core/tables/transporter_transactions_table.dart';
import '../../../../core/tables/worker_transactions_table.dart';
import '../../domain/entities/financial_summary_entity.dart';
import '../models/purchase_model.dart';
import '../models/transporter_transaction_model.dart';
import '../models/worker_transaction_model.dart';
import 'finances_local_datasource.dart';

class FinancesLocalDataSourceImpl implements FinancesLocalDataSource {
  final SqliteService _sqliteService;

  FinancesLocalDataSourceImpl({required SqliteService sqliteService})
      : _sqliteService = sqliteService;

  @override
  Future<List<PurchaseModel>> getPurchases(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = PurchasesTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.purchaseDate} DESC LIMIT ? OFFSET ?',
      [missionId, limit, offset],
    );
    return result.map((json) => PurchaseModel.fromJson(json)).toList();
  }

  @override
  Future<int> addPurchase(PurchaseModel purchase) async {
    final table = PurchasesTable();
    final map = purchase.toJson();
    map.remove('id'); // DB auto-generates
    return await _sqliteService.insert(
      table: table.tableName,
      data: map,
    );
  }

  @override
  Future<void> updatePurchase(PurchaseModel purchase) async {
    final table = PurchasesTable();
    final map = purchase.toJson();
    final id = map.remove('id');
    map[table.updatedAt] = DateTime.now().toLocal().toIso8601String();
    
    await _sqliteService.update(
      table: table.tableName,
      data: map,
      where: {table.id: id},
    );
  }

  @override
  Future<void> deletePurchase(int id) async {
    final table = PurchasesTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isDeleted: 1,
        table.updatedAt: DateTime.now().toLocal().toIso8601String(),
      },
      where: {table.id: id},
    );
  }

  @override
  Future<List<WorkerTransactionModel>> getWorkerTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = WorkerTransactionsTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [missionId, limit, offset],
    );
    return result.map((json) => WorkerTransactionModel.fromJson(json)).toList();
  }

  @override
  Future<int> addWorkerTransaction(WorkerTransactionModel transaction) async {
    final table = WorkerTransactionsTable();
    final map = transaction.toJson();
    map.remove('id');
    return await _sqliteService.insert(
      table: table.tableName,
      data: map,
    );
  }

  @override
  Future<void> updateWorkerTransaction(WorkerTransactionModel transaction) async {
    final table = WorkerTransactionsTable();
    final map = transaction.toJson();
    final id = map.remove('id');
    map[table.updatedAt] = DateTime.now().toLocal().toIso8601String();

    await _sqliteService.update(
      table: table.tableName,
      data: map,
      where: {table.id: id},
    );
  }

  @override
  Future<void> deleteWorkerTransaction(int id) async {
    final table = WorkerTransactionsTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isDeleted: 1,
        table.updatedAt: DateTime.now().toLocal().toIso8601String(),
      },
      where: {table.id: id},
    );
  }

  @override
  Future<List<TransporterTransactionModel>> getTransporterTransactions(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _sqliteService.database;
    final table = TransporterTransactionsTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.missionId} = ? AND ${table.isDeleted} = 0 ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [missionId, limit, offset],
    );
    return result.map((json) => TransporterTransactionModel.fromJson(json)).toList();
  }

  @override
  Future<int> addTransporterTransaction(TransporterTransactionModel transaction) async {
    final table = TransporterTransactionsTable();
    final map = transaction.toJson();
    map.remove('id');
    return await _sqliteService.insert(
      table: table.tableName,
      data: map,
    );
  }

  @override
  Future<void> updateTransporterTransaction(TransporterTransactionModel transaction) async {
    final table = TransporterTransactionsTable();
    final map = transaction.toJson();
    final id = map.remove('id');
    map[table.updatedAt] = DateTime.now().toLocal().toIso8601String();

    await _sqliteService.update(
      table: table.tableName,
      data: map,
      where: {table.id: id},
    );
  }

  @override
  Future<void> deleteTransporterTransaction(int id) async {
    final table = TransporterTransactionsTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isDeleted: 1,
        table.updatedAt: DateTime.now().toLocal().toIso8601String(),
      },
      where: {table.id: id},
    );
  }

  @override
  Future<FinancialSummaryEntity> getMissionFinancialSummary(int missionId) async {
    final db = await _sqliteService.database;
    
    // 1. Get total budget from missions
    final missionsTable = MissionsTable();
    final missionResult = db.select(
      'SELECT ${missionsTable.totalBudget} FROM ${missionsTable.tableName} WHERE ${missionsTable.id} = ? LIMIT 1',
      [missionId],
    );
    double totalBudget = 0.0;
    if (missionResult.isNotEmpty) {
      totalBudget = (missionResult.first[missionsTable.totalBudget] as num?)?.toDouble() ?? 0.0;
    }

    // 2. Get total purchases
    final purchasesTable = PurchasesTable();
    final purchasesResult = db.select(
      'SELECT SUM(${purchasesTable.totalPrice}) as total FROM ${purchasesTable.tableName} WHERE ${purchasesTable.missionId} = ? AND ${purchasesTable.isDeleted} = 0',
      [missionId],
    );
    double totalPurchases = 0.0;
    if (purchasesResult.isNotEmpty && purchasesResult.first['total'] != null) {
      totalPurchases = (purchasesResult.first['total'] as num).toDouble();
    }

    // 3. Get total worker payments (assuming all transactions sum to total or we might need specific types if it's not simply an expense)
    // Wait, worker transactions can be 'advance' (سلفة) or 'payment' (دفعة). Both are expenses for the mission? Yes.
    final workersTable = WorkerTransactionsTable();
    final workersResult = db.select(
      'SELECT SUM(${workersTable.amount}) as total FROM ${workersTable.tableName} WHERE ${workersTable.missionId} = ? AND ${workersTable.isDeleted} = 0',
      [missionId],
    );
    double totalWorkerPayments = 0.0;
    if (workersResult.isNotEmpty && workersResult.first['total'] != null) {
      totalWorkerPayments = (workersResult.first['total'] as num).toDouble();
    }

    // 4. Get total transporter payments
    final transporterTable = TransporterTransactionsTable();
    final transporterResult = db.select(
      'SELECT SUM(${transporterTable.amount}) as total FROM ${transporterTable.tableName} WHERE ${transporterTable.missionId} = ? AND ${transporterTable.isDeleted} = 0',
      [missionId],
    );
    double totalTransporterPayments = 0.0;
    if (transporterResult.isNotEmpty && transporterResult.first['total'] != null) {
      totalTransporterPayments = (transporterResult.first['total'] as num).toDouble();
    }

    return FinancialSummaryEntity(
      missionId: missionId,
      totalBudget: totalBudget,
      totalPurchases: totalPurchases,
      totalWorkerPayments: totalWorkerPayments,
      totalTransporterPayments: totalTransporterPayments,
    );
  }
}
