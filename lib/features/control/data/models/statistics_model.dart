import 'package:carpets_tasks/features/control/domain/entities/statistics_entity.dart';

class StatisticsModel extends StatisticsEntity {
  const StatisticsModel({
    required super.campaignsCount,
    required super.completedTasksCount,
    required super.pendingTasksCount,
    required super.inProgressTasksCount,
    required super.totalBudget,
    required super.totalExpenses,
    required super.remainingBudget,
  });

  factory StatisticsModel.fromMap(Map<String, dynamic> map) {
    return StatisticsModel(
      campaignsCount: map['campaigns_count']?.toInt() ?? 0,
      completedTasksCount: map['completed_tasks_count']?.toInt() ?? 0,
      pendingTasksCount: map['pending_tasks_count']?.toInt() ?? 0,
      inProgressTasksCount: map['in_progress_tasks_count']?.toInt() ?? 0,
      totalBudget: map['total_budget']?.toDouble() ?? 0.0,
      totalExpenses: map['total_expenses']?.toDouble() ?? 0.0,
      remainingBudget: map['remaining_budget']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'campaigns_count': campaignsCount,
      'completed_tasks_count': completedTasksCount,
      'pending_tasks_count': pendingTasksCount,
      'in_progress_tasks_count': inProgressTasksCount,
      'total_budget': totalBudget,
      'total_expenses': totalExpenses,
      'remaining_budget': remainingBudget,
    };
  }
}
