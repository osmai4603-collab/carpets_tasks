import 'package:equatable/equatable.dart';

class StatisticsEntity extends Equatable {
  final int campaignsCount;
  final int completedTasksCount;
  final int pendingTasksCount;
  final int inProgressTasksCount;
  final Map<String, double> budgetByCurrency;
  final Map<String, double> expensesByCurrency;

  const StatisticsEntity({
    required this.campaignsCount,
    required this.completedTasksCount,
    required this.pendingTasksCount,
    required this.inProgressTasksCount,
    required this.budgetByCurrency,
    required this.expensesByCurrency,
  });

  @override
  List<Object?> get props => [
        campaignsCount,
        completedTasksCount,
        pendingTasksCount,
        inProgressTasksCount,
        budgetByCurrency,
        expensesByCurrency,
      ];
}
