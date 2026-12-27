import '../../../../core/database/sqlite_service.dart';
import '../models/statistics_model.dart';
import 'statistics_local_data_source.dart';

class StatisticsLocalDataSourceImpl implements StatisticsLocalDataSource {
  final SqliteService _sqliteService;

  StatisticsLocalDataSourceImpl(this._sqliteService);

  @override
  Future<StatisticsModel> getExecutiveStatistics() async {
    final db = await _sqliteService.database;

    // 1. Campaigns/Missions Count
    final campaignsCountResult = db.select(
      'SELECT COUNT(*) as count FROM missions WHERE is_deleted = 0',
    );
    final campaignsCount = (campaignsCountResult.first['count'] as num?)?.toInt() ?? 0;

    // 2. Tasks Count (Completed, Pending, Delayed)
    final tasksResult = db.select('''
      SELECT 
        SUM(CASE WHEN task_status = 'completed' THEN 1 ELSE 0 END) as completed_tasks,
        SUM(CASE WHEN task_status = 'pending' THEN 1 ELSE 0 END) as pending_tasks,
        SUM(CASE WHEN task_status = 'inProgress' THEN 1 ELSE 0 END) as delayed_tasks
      FROM mission_tasks 
      WHERE is_deleted = 0
    ''');

    // Note: Temporarily mapped 'inProgress' to 'delayed' or just as a placeholder since there is no 'delayed' status.
    final completedTasksCount =
        (tasksResult.first['completed_tasks'] as num?)?.toInt() ?? 0;
    final pendingTasksCount = (tasksResult.first['pending_tasks'] as num?)?.toInt() ?? 0;
    final delayedTasksCount = (tasksResult.first['delayed_tasks'] as num?)?.toInt() ?? 0;

    // 3. Total Budget
    final budgetResult = db.select(
      'SELECT SUM(total_budget) as total_budget FROM missions WHERE is_deleted = 0',
    );
    final totalBudget =
        (budgetResult.first['total_budget'] as num?)?.toDouble() ?? 0.0;

    // 4. Total Expenses
    final purchasesResult = db.select(
      'SELECT SUM(total_price) as total_purchases FROM purchases WHERE is_deleted = 0',
    );
    final totalPurchases =
        (purchasesResult.first['total_purchases'] as num?)?.toDouble() ?? 0.0;

    final workersResult = db.select(
      "SELECT SUM(amount) as total_worker_payments FROM worker_transactions WHERE is_deleted = 0",
    );
    final totalWorkerPayments =
        (workersResult.first['total_worker_payments'] as num?)?.toDouble() ??
        0.0;

    final transportersResult = db.select(
      "SELECT SUM(amount) as total_transporter_payments FROM transporter_transactions WHERE is_deleted = 0",
    );
    final totalTransporterPayments =
        (transportersResult.first['total_transporter_payments'] as num?)
            ?.toDouble() ??
        0.0;

    final totalExpenses =
        totalPurchases + totalWorkerPayments + totalTransporterPayments;
    final remainingBudget = totalBudget - totalExpenses;

    return StatisticsModel(
      campaignsCount: campaignsCount,
      completedTasksCount: completedTasksCount,
      pendingTasksCount: pendingTasksCount,
      delayedTasksCount: delayedTasksCount,
      totalBudget: totalBudget,
      totalExpenses: totalExpenses,
      remainingBudget: remainingBudget,
    );
  }
}
