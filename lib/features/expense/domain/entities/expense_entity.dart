class ExpenseEntity {
  const ExpenseEntity({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    required this.note,
    required this.isSynced,
    required this.lastModified,
    required this.createdAt,
  });

  final int id;
  final int categoryId;
  final double amount;
  final DateTime date;
  final String? note;
  final bool isSynced;
  final int lastModified;
  final int createdAt;
}
