import 'package:drift/drift.dart';
import 'package:kharjam/shared/database/database.dart';
import 'package:kharjam/shared/database/tables/categories_table.dart';
import 'package:kharjam/shared/database/tables/expenses_table.dart';

part 'expense_dao.g.dart';

class CategoryTotal {
  CategoryTotal({
    required this.categoryId,
    required this.total,
  });

  final int categoryId;
  final double total;
}

@DriftAccessor(tables: [Expenses, Categories])
class ExpenseDao extends DatabaseAccessor<AppDatabase> with _$ExpenseDaoMixin {
  ExpenseDao(super.db);

  Stream<List<Expense>> watchAll() => (select(expenses)
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<List<Expense>> getAll() => (select(expenses)
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .get();

  Future<Expense?> getById(int id) =>
      (select(expenses)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertExpense(ExpensesCompanion entry) =>
      into(expenses).insert(entry);

  Future<int> deleteExpense(int id) =>
      (delete(expenses)..where((t) => t.id.equals(id))).go();

  Future<void> updateExpense({
    required int id,
    required int categoryId,
    required double amount,
    required int dateMs,
    String? note,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(expenses)..where((t) => t.id.equals(id))).write(
      ExpensesCompanion(
        categoryId: Value(categoryId),
        amount: Value(amount),
        date: Value(dateMs),
        note: Value(note),
        lastModified: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Stream<List<Expense>> watchByDateRange(int startMs, int endMs) =>
      (select(expenses)
            ..where((t) => t.date.isBetweenValues(startMs, endMs))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<Expense>> getByDateRange(int startMs, int endMs) =>
      (select(expenses)
            ..where((t) => t.date.isBetweenValues(startMs, endMs))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Stream<List<Expense>> watchByDateRangeAndCategory(
    int startMs,
    int endMs,
    int categoryId,
  ) =>
      (select(expenses)
            ..where(
              (t) =>
                  t.date.isBetweenValues(startMs, endMs) &
                  t.categoryId.equals(categoryId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<Expense>> getByDateRangeAndCategory(
    int startMs,
    int endMs,
    int categoryId,
  ) =>
      (select(expenses)
            ..where(
              (t) =>
                  t.date.isBetweenValues(startMs, endMs) &
                  t.categoryId.equals(categoryId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Future<List<CategoryTotal>> getTotalsByCategory(int startMs, int endMs) async {
    final query = selectOnly(expenses)
      ..addColumns([expenses.categoryId, expenses.amount.sum()])
      ..where(expenses.date.isBetweenValues(startMs, endMs))
      ..groupBy([expenses.categoryId]);

    final rows = await query.get();
    return rows
        .map(
          (row) => CategoryTotal(
            categoryId: row.read(expenses.categoryId)!,
            total: row.read(expenses.amount.sum()) ?? 0,
          ),
        )
        .toList();
  }

  Future<void> reassignCategory(int fromId, int toId) async {
    await (update(expenses)..where((t) => t.categoryId.equals(fromId))).write(
      ExpensesCompanion(
        categoryId: Value(toId),
        lastModified: Value(DateTime.now().millisecondsSinceEpoch),
        isSynced: const Value(false),
      ),
    );
  }

  Future<List<Expense>> getUnsynced() =>
      (select(expenses)..where((t) => t.isSynced.equals(false))).get();

  Future<double> getTotalInRange(int startMs, int endMs) async {
    final query = selectOnly(expenses)
      ..addColumns([expenses.amount.sum()])
      ..where(expenses.date.isBetweenValues(startMs, endMs));
    final row = await query.getSingleOrNull();
    return row?.read(expenses.amount.sum()) ?? 0;
  }
}
