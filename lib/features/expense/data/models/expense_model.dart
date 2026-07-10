import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';
import 'package:kharjam/shared/database/database.dart';

extension ExpenseModelX on Expense {
  ExpenseEntity toEntity() => ExpenseEntity(
        id: id,
        categoryId: categoryId,
        amount: amount,
        date: DateTime.fromMillisecondsSinceEpoch(date),
        note: note,
        isSynced: isSynced,
        lastModified: lastModified,
        createdAt: createdAt,
      );
}
