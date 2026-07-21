import 'package:drift/drift.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/features/income/data/models/income_model.dart';
import 'package:kharjam/features/income/domain/entities/income_entity.dart';
import 'package:kharjam/shared/database/database.dart';

class IncomeLocalDataSource {
  IncomeLocalDataSource(this._db);
  final AppDatabase _db;

  Stream<List<IncomeEntity>> watchIncomes() =>
      _db.incomeDao.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());

  Future<List<IncomeEntity>> getIncomes() async {
    final rows = await _db.incomeDao.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  Future<IncomeEntity> addIncome({
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.incomeDao.insertIncome(
      IncomesCompanion.insert(
        categoryId: categoryId,
        amount: amount,
        date: date.millisecondsSinceEpoch,
        note: Value(note),
        lastModified: now,
        createdAt: now,
      ),
    );
    final row = await _db.incomeDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Future<void> deleteIncome(int id) async {
    await _db.incomeDao.deleteIncome(id);
  }

  Future<IncomeEntity> updateIncome({
    required int id,
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    await _db.incomeDao.updateIncome(
      id: id,
      categoryId: categoryId,
      amount: amount,
      dateMs: date.millisecondsSinceEpoch,
      note: note,
    );
    final row = await _db.incomeDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Future<IncomeEntity> getById(int id) async {
    final row = await _db.incomeDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Stream<List<IncomeEntity>> watchByDateRange(DateTime start, DateTime end) =>
      _db.incomeDao
          .watchByDateRange(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch)
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  Stream<List<IncomeEntity>> watchByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  ) =>
      _db.incomeDao
          .watchByDateRangeAndCategory(
            start.millisecondsSinceEpoch,
            end.millisecondsSinceEpoch,
            categoryId,
          )
          .map((rows) => rows.map((r) => r.toEntity()).toList());
}
