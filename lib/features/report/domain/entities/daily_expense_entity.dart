class DailyExpenseEntity {
  const DailyExpenseEntity({
    required this.date,
    required this.amount,
    required this.label,
  });

  final DateTime date;
  final double amount;
  final String label;
}
