import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/category/data/datasources/category_local_datasource.dart';
import 'package:kharjam/features/report/domain/entities/balance_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/daily_expense_entity.dart';
import 'package:kharjam/features/report/domain/repositories/report_repository.dart';
import 'package:kharjam/shared/database/daos/expense_dao.dart';
import 'package:kharjam/shared/database/database.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._db, this._categoryDataSource);
  final AppDatabase _db;
  final CategoryLocalDataSource _categoryDataSource;

  Future<List<CategorySummaryEntity>> _mapTotals(
    List<CategoryTotal> totals,
  ) async {
    final categories = await _categoryDataSource.getCategories();
    final catMap = {for (final c in categories) c.id: c};

    return totals
        .map(
          (t) => CategorySummaryEntity(
            category: catMap[t.categoryId]!,
            amount: t.total,
          ),
        )
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  @override
  Future<Either<Failure, List<CategorySummaryEntity>>> getExpenseCategorySummary(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final totals = await _db.expenseDao.getTotalsByCategory(
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      );
      return right(await _mapTotals(totals));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<CategorySummaryEntity>>> getIncomeCategorySummary(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final totals = await _db.incomeDao.getTotalsByCategory(
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      );
      return right(await _mapTotals(totals));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, BalanceSummaryEntity>> getBalanceSummary(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final startMs = start.millisecondsSinceEpoch;
      final endMs = end.millisecondsSinceEpoch;
      final totalIncome = await _db.incomeDao.getTotalInRange(startMs, endMs);
      final totalExpense = await _db.expenseDao.getTotalInRange(startMs, endMs);
      final balance = totalIncome - totalExpense;
      final expenseRatio =
          totalIncome > 0 ? (totalExpense / totalIncome).clamp(0.0, 1.0) : 0.0;

      return right(
        BalanceSummaryEntity(
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          balance: balance,
          expenseRatio: expenseRatio,
        ),
      );
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<DailyExpenseEntity>>> getDailyExpenses(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final expenses = await _db.expenseDao.getByDateRange(
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      );

      final map = <String, double>{};
      var cursor = JalaliUtils.startOfDay(start);
      final endDay = JalaliUtils.startOfDay(end);
      while (!cursor.isAfter(endDay)) {
        map[cursor.toIso8601String().substring(0, 10)] = 0;
        cursor = cursor.add(const Duration(days: 1));
      }

      for (final e in expenses) {
        final d = DateTime.fromMillisecondsSinceEpoch(e.date);
        final key = JalaliUtils.startOfDay(d).toIso8601String().substring(0, 10);
        if (map.containsKey(key)) {
          map[key] = (map[key] ?? 0) + e.amount;
        }
      }

      final result = map.entries
          .map(
            (e) => DailyExpenseEntity(
              date: DateTime.parse(e.key),
              amount: e.value,
              label: JalaliUtils.formatJalaliShort(DateTime.parse(e.key)),
            ),
          )
          .toList();

      return right(result);
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }
}
