import 'package:sqlite3/sqlite3.dart';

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
    return await _sqliteService.insert(table: table.tableName, data: map);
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
    throw StateError(
      'Worker transactions must be recorded through the settlement ledger.',
    );
  }

  @override
  Future<void> updateWorkerTransaction(
    WorkerTransactionModel transaction,
  ) async {
    throw StateError(
      'Worker transaction history is append-only; reverse and replace the entry.',
    );
  }

  @override
  Future<void> deleteWorkerTransaction(int id) async {
    throw StateError(
      'Worker transaction history cannot be deleted; reverse the entry instead.',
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
    return result
        .map((json) => TransporterTransactionModel.fromJson(json))
        .toList();
  }

  @override
  Future<int> addTransporterTransaction(
    TransporterTransactionModel transaction,
  ) async {
    throw StateError(
      'Transporter transactions must be recorded through the settlement ledger.',
    );
  }

  @override
  Future<void> updateTransporterTransaction(
    TransporterTransactionModel transaction,
  ) async {
    throw StateError(
      'Transporter transaction history is append-only; reverse and replace the entry.',
    );
  }

  @override
  Future<void> deleteTransporterTransaction(int id) async {
    throw StateError(
      'Transporter transaction history cannot be deleted; reverse the entry instead.',
    );
  }

  @override
  Future<FinancialSummaryEntity> getMissionFinancialSummary(
    int missionId,
  ) async {
    final db = await _sqliteService.database;

    // 1. Get total budget from missions
    final missionsTable = MissionsTable();
    final missionResult = db.select(
      'SELECT ${missionsTable.totalBudget}, ${missionsTable.currencyCode} '
      'FROM ${missionsTable.tableName} WHERE ${missionsTable.id} = ? LIMIT 1',
      [missionId],
    );
    double totalBudget = 0.0;
    var budgetCurrencyCode = 'YER';
    if (missionResult.isNotEmpty) {
      totalBudget =
          (missionResult.first[missionsTable.totalBudget] as num?)
              ?.toDouble() ??
          0.0;
      budgetCurrencyCode =
          missionResult.first[missionsTable.currencyCode] as String? ?? 'YER';
    }

    final purchasesTable = PurchasesTable();
    final purchasesResult = db.select(
      '''
      SELECT ${purchasesTable.currencyCode} AS currency_code,
        SUM(${purchasesTable.totalPrice}) AS total
      FROM ${purchasesTable.tableName}
      WHERE ${purchasesTable.missionId} = ? AND ${purchasesTable.isDeleted} = 0
      GROUP BY ${purchasesTable.currencyCode}
      ''',
      [missionId],
    );
    final workersTable = WorkerTransactionsTable();
    final workersResult = db.select(
      '''
      SELECT ${workersTable.currencyCode} AS currency_code,
        SUM(${workersTable.amount}) AS total
      FROM ${workersTable.tableName}
      WHERE ${workersTable.missionId} = ? AND ${workersTable.isDeleted} = 0
      GROUP BY ${workersTable.currencyCode}
      ''',
      [missionId],
    );
    final transporterTable = TransporterTransactionsTable();
    final transporterResult = db.select(
      '''
      SELECT ${transporterTable.currencyCode} AS currency_code,
        SUM(${transporterTable.amount}) AS total
      FROM ${transporterTable.tableName}
      WHERE ${transporterTable.missionId} = ? AND
        ${transporterTable.isDeleted} = 0
      GROUP BY ${transporterTable.currencyCode}
      ''',
      [missionId],
    );
    final purchasesByCurrency = _totalsByCurrency(purchasesResult);
    final expensesByCurrency = <String, double>{};
    for (final rows in [purchasesResult, workersResult, transporterResult]) {
      for (final row in rows) {
        final currencyCode = row['currency_code'] as String? ?? 'YER';
        final amount = (row['total'] as num?)?.toDouble() ?? 0;
        expensesByCurrency.update(
          currencyCode,
          (current) => current + amount,
          ifAbsent: () => amount,
        );
      }
    }

    return FinancialSummaryEntity(
      missionId: missionId,
      totalBudget: totalBudget,
      budgetCurrencyCode: budgetCurrencyCode,
      purchasesByCurrency: purchasesByCurrency,
      expensesByCurrency: expensesByCurrency,
    );
  }

  Map<String, double> _totalsByCurrency(ResultSet rows) => {
    for (final row in rows)
      row['currency_code'] as String:
          (row['total'] as num?)?.toDouble() ?? 0,
  };
}
