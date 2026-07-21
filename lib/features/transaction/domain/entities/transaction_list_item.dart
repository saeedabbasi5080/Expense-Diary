import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';
import 'package:kharjam/features/income/domain/entities/income_entity.dart';

class TransactionListItem {
  const TransactionListItem({
    required this.kind,
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
  });

  final TransactionKind kind;
  final int id;
  final int categoryId;
  final double amount;
  final DateTime date;
  final String? note;

  factory TransactionListItem.fromExpense(ExpenseEntity expense) {
    return TransactionListItem(
      kind: TransactionKind.expense,
      id: expense.id,
      categoryId: expense.categoryId,
      amount: expense.amount,
      date: expense.date,
      note: expense.note,
    );
  }

  factory TransactionListItem.fromIncome(IncomeEntity income) {
    return TransactionListItem(
      kind: TransactionKind.income,
      id: income.id,
      categoryId: income.categoryId,
      amount: income.amount,
      date: income.date,
      note: income.note,
    );
  }
}

List<TransactionListItem> mergeTransactions({
  required List<ExpenseEntity> expenses,
  required List<IncomeEntity> incomes,
}) {
  final items = <TransactionListItem>[
    ...expenses.map(TransactionListItem.fromExpense),
    ...incomes.map(TransactionListItem.fromIncome),
  ]..sort((a, b) => b.date.compareTo(a.date));
  return items;
}

bool categoryMatchesTransaction(CategoryEntity category, TransactionKind kind) {
  final expectedType =
      kind == TransactionKind.expense ? CategoryType.expense : CategoryType.income;
  return category.type == expectedType;
}
