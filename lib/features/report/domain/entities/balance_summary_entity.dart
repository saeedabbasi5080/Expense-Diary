class BalanceSummaryEntity {
  const BalanceSummaryEntity({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.expenseRatio,
  });

  final double totalIncome;
  final double totalExpense;
  final double balance;
  final double expenseRatio;
}
