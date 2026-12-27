import 'package:equatable/equatable.dart';

class FinancialSummaryEntity extends Equatable {
  final int missionId;
  final double totalBudget;
  final double totalPurchases;
  final double totalWorkerPayments;
  final double totalTransporterPayments;

  const FinancialSummaryEntity({
    required this.missionId,
    required this.totalBudget,
    required this.totalPurchases,
    required this.totalWorkerPayments,
    required this.totalTransporterPayments,
  });

  double get totalExpenses =>
      totalPurchases + totalWorkerPayments + totalTransporterPayments;

  double get remainingBudget => totalBudget - totalExpenses;

  @override
  List<Object?> get props => [
        missionId,
        totalBudget,
        totalPurchases,
        totalWorkerPayments,
        totalTransporterPayments,
      ];
}
