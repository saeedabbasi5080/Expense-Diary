import 'package:drift/drift.dart';
import 'package:kharjam/shared/database/database.dart';
import 'package:kharjam/shared/database/daos/expense_dao.dart';
import 'package:kharjam/shared/database/tables/categories_table.dart';
import 'package:kharjam/shared/database/tables/incomes_table.dart';

part 'income_dao.g.dart';

@DriftAccessor(tables: [Incomes, Categories])
class IncomeDao extends DatabaseAccessor<AppDatabase> with _$IncomeDaoMixin {
  IncomeDao(super.db);

  Stream<List<Income>> watchAll() => (select(incomes)
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<List<Income>> getAll() => (select(incomes)
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .get();

  Future<Income?> getById(int id) =>
      (select(incomes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertIncome(IncomesCompanion entry) =>
      into(incomes).insert(entry);

  Future<int> deleteIncome(int id) =>
      (delete(incomes)..where((t) => t.id.equals(id))).go();

  Future<void> updateIncome({
    required int id,
    required int categoryId,
    required double amount,
    required int dateMs,
    String? note,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(incomes)..where((t) => t.id.equals(id))).write(
      IncomesCompanion(
        categoryId: Value(categoryId),
        amount: Value(amount),
        date: Value(dateMs),
        note: Value(note),
        lastModified: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Stream<List<Income>> watchByDateRange(int startMs, int endMs) =>
      (select(incomes)
            ..where((t) => t.date.isBetweenValues(startMs, endMs))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<Income>> getByDateRange(int startMs, int endMs) =>
      (select(incomes)
            ..where((t) => t.date.isBetweenValues(startMs, endMs))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Stream<List<Income>> watchByDateRangeAndCategory(
    int startMs,
    int endMs,
    int categoryId,
  ) =>
      (select(incomes)
            ..where(
              (t) =>
                  t.date.isBetweenValues(startMs, endMs) &
                  t.categoryId.equals(categoryId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<Income>> getByDateRangeAndCategory(
    int startMs,
    int endMs,
    int categoryId,
  ) =>
      (select(incomes)
            ..where(
              (t) =>
                  t.date.isBetweenValues(startMs, endMs) &
                  t.categoryId.equals(categoryId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Future<List<CategoryTotal>> getTotalsByCategory(int startMs, int endMs) async {
    final query = selectOnly(incomes)
      ..addColumns([incomes.categoryId, incomes.amount.sum()])
      ..where(incomes.date.isBetweenValues(startMs, endMs))
      ..groupBy([incomes.categoryId]);

    final rows = await query.get();
    return rows
        .map(
          (row) => CategoryTotal(
            categoryId: row.read(incomes.categoryId)!,
            total: row.read(incomes.amount.sum()) ?? 0,
          ),
        )
        .toList();
  }

  Future<void> reassignCategory(int fromId, int toId) async {
    await (update(incomes)..where((t) => t.categoryId.equals(fromId))).write(
      IncomesCompanion(
        categoryId: Value(toId),
        lastModified: Value(DateTime.now().millisecondsSinceEpoch),
        isSynced: const Value(false),
      ),
    );
  }

  Future<double> getTotalInRange(int startMs, int endMs) async {
    final query = selectOnly(incomes)
      ..addColumns([incomes.amount.sum()])
      ..where(incomes.date.isBetweenValues(startMs, endMs));
    final row = await query.getSingleOrNull();
    return row?.read(incomes.amount.sum()) ?? 0;
  }
}
