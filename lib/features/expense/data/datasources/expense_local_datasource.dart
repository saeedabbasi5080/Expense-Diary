import 'package:drift/drift.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/features/expense/data/models/expense_model.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';
import 'package:kharjam/shared/database/database.dart';

class ExpenseLocalDataSource {
  ExpenseLocalDataSource(this._db);
  final AppDatabase _db;

  Stream<List<ExpenseEntity>> watchExpenses() =>
      _db.expenseDao.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());

  Future<List<ExpenseEntity>> getExpenses() async {
    final rows = await _db.expenseDao.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  Future<ExpenseEntity> addExpense({
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.expenseDao.insertExpense(
      ExpensesCompanion.insert(
        categoryId: categoryId,
        amount: amount,
        date: date.millisecondsSinceEpoch,
        note: Value(note),
        lastModified: now,
        createdAt: now,
      ),
    );
    final row = await _db.expenseDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Future<void> deleteExpense(int id) async {
    await _db.expenseDao.deleteExpense(id);
  }

  Future<ExpenseEntity> updateExpense({
    required int id,
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    await _db.expenseDao.updateExpense(
      id: id,
      categoryId: categoryId,
      amount: amount,
      dateMs: date.millisecondsSinceEpoch,
      note: note,
    );
    final row = await _db.expenseDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Future<ExpenseEntity> getById(int id) async {
    final row = await _db.expenseDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Stream<List<ExpenseEntity>> watchByDateRange(DateTime start, DateTime end) =>
      _db.expenseDao
          .watchByDateRange(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch)
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  Future<List<ExpenseEntity>> getByDateRange(DateTime start, DateTime end) async {
    final rows = await _db.expenseDao.getByDateRange(
      start.millisecondsSinceEpoch,
      end.millisecondsSinceEpoch,
    );
    return rows.map((r) => r.toEntity()).toList();
  }

  Stream<List<ExpenseEntity>> watchByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  ) =>
      _db.expenseDao
          .watchByDateRangeAndCategory(
            start.millisecondsSinceEpoch,
            end.millisecondsSinceEpoch,
            categoryId,
          )
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  Future<List<ExpenseEntity>> getByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  ) async {
    final rows = await _db.expenseDao.getByDateRangeAndCategory(
      start.millisecondsSinceEpoch,
      end.millisecondsSinceEpoch,
      categoryId,
    );
    return rows.map((r) => r.toEntity()).toList();
  }

  Future<List<ExpenseEntity>> getUnsynced() async {
    final rows = await _db.expenseDao.getUnsynced();
    return rows.map((r) => r.toEntity()).toList();
  }
}
