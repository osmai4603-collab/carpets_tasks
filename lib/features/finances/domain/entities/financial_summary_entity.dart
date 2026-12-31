import 'package:equatable/equatable.dart';

class FinancialSummaryEntity extends Equatable {
  final int missionId;
  final double totalBudget;
  final String budgetCurrencyCode;
  final Map<String, double> purchasesByCurrency;
  final Map<String, double> expensesByCurrency;

  const FinancialSummaryEntity({
    required this.missionId,
    required this.totalBudget,
    required this.budgetCurrencyCode,
    required this.purchasesByCurrency,
    required this.expensesByCurrency,
  });

  double get totalPurchases => purchasesByCurrency[budgetCurrencyCode] ?? 0;

  double get totalExpenses => expensesByCurrency[budgetCurrencyCode] ?? 0;

  double get remainingBudget => totalBudget - totalExpenses;

  @override
  List<Object?> get props => [
        missionId,
        totalBudget,
        budgetCurrencyCode,
        purchasesByCurrency,
        expensesByCurrency,
      ];
}
