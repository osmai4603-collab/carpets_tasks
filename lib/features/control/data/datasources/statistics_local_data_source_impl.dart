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

    // 2. Tasks Count by their persisted status.
    final tasksResult = db.select('''
      SELECT 
        SUM(CASE WHEN task_status = 'completed' THEN 1 ELSE 0 END) as completed_tasks,
        SUM(CASE WHEN task_status = 'pending' THEN 1 ELSE 0 END) as pending_tasks,
        SUM(CASE WHEN task_status = 'inProgress' THEN 1 ELSE 0 END) as in_progress_tasks
      FROM mission_tasks 
      WHERE is_deleted = 0
    ''');

    final completedTasksCount =
        (tasksResult.first['completed_tasks'] as num?)?.toInt() ?? 0;
    final pendingTasksCount = (tasksResult.first['pending_tasks'] as num?)?.toInt() ?? 0;
    final inProgressTasksCount =
        (tasksResult.first['in_progress_tasks'] as num?)?.toInt() ?? 0;

    // 3. Total Budget
    final budgets = db.select(
      '''
      SELECT currency_code, COALESCE(SUM(total_budget), 0) AS total
      FROM missions WHERE is_deleted = 0
      GROUP BY currency_code
      ''',
    );
    final budgetByCurrency = {
      for (final row in budgets)
        row['currency_code'] as String: (row['total'] as num).toDouble(),
    };
    final expensesByCurrency = <String, double>{};
    for (final table in [
      ('purchases', 'total_price'),
      ('worker_transactions', 'amount'),
      ('transporter_transactions', 'amount'),
    ]) {
      final totals = db.select(
        '''
        SELECT currency_code, COALESCE(SUM(${table.$2}), 0) AS total
        FROM ${table.$1}
        WHERE is_deleted = 0
        GROUP BY currency_code
        ''',
      );
      for (final row in totals) {
        final code = row['currency_code'] as String? ?? 'YER';
        final amount = (row['total'] as num).toDouble();
        expensesByCurrency.update(
          code,
          (current) => current + amount,
          ifAbsent: () => amount,
        );
      }
    }

    return StatisticsModel(
      campaignsCount: campaignsCount,
      completedTasksCount: completedTasksCount,
      pendingTasksCount: pendingTasksCount,
      inProgressTasksCount: inProgressTasksCount,
      budgetByCurrency: budgetByCurrency,
      expensesByCurrency: expensesByCurrency,
    );
  }
}
