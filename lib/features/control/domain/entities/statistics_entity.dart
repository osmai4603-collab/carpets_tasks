import 'package:equatable/equatable.dart';

class StatisticsEntity extends Equatable {
  final int campaignsCount;
  final int completedTasksCount;
  final int pendingTasksCount;
  final int inProgressTasksCount;
  final double totalBudget;
  final double totalExpenses;
  final double remainingBudget;

  const StatisticsEntity({
    required this.campaignsCount,
    required this.completedTasksCount,
    required this.pendingTasksCount,
    required this.inProgressTasksCount,
    required this.totalBudget,
    required this.totalExpenses,
    required this.remainingBudget,
  });

  @override
  List<Object?> get props => [
        campaignsCount,
        completedTasksCount,
        pendingTasksCount,
        inProgressTasksCount,
        totalBudget,
        totalExpenses,
        remainingBudget,
      ];
}
