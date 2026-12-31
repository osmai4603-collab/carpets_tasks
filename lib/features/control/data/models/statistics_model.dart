import 'package:carpets_tasks/features/control/domain/entities/statistics_entity.dart';

class StatisticsModel extends StatisticsEntity {
  const StatisticsModel({
    required super.campaignsCount,
    required super.completedTasksCount,
    required super.pendingTasksCount,
    required super.inProgressTasksCount,
    required super.budgetByCurrency,
    required super.expensesByCurrency,
  });

  factory StatisticsModel.fromMap(Map<String, dynamic> map) {
    return StatisticsModel(
      campaignsCount: map['campaigns_count']?.toInt() ?? 0,
      completedTasksCount: map['completed_tasks_count']?.toInt() ?? 0,
      pendingTasksCount: map['pending_tasks_count']?.toInt() ?? 0,
      inProgressTasksCount: map['in_progress_tasks_count']?.toInt() ?? 0,
      budgetByCurrency: _currencyTotals(map['budget_by_currency']),
      expensesByCurrency: _currencyTotals(map['expenses_by_currency']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'campaigns_count': campaignsCount,
      'completed_tasks_count': completedTasksCount,
      'pending_tasks_count': pendingTasksCount,
      'in_progress_tasks_count': inProgressTasksCount,
      'budget_by_currency': budgetByCurrency,
      'expenses_by_currency': expensesByCurrency,
    };
  }

  static Map<String, double> _currencyTotals(Object? value) {
    if (value is! Map) return const {};
    return {
      for (final entry in value.entries)
        if (entry.key is String && entry.value is num)
          entry.key as String: (entry.value as num).toDouble(),
    };
  }
}
