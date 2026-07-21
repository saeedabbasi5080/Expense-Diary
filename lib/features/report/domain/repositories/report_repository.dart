import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/report/domain/entities/balance_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/daily_expense_entity.dart';

abstract class ReportRepository {
  Future<Either<Failure, List<CategorySummaryEntity>>> getExpenseCategorySummary(
    DateTime start,
    DateTime end,
  );
  Future<Either<Failure, List<CategorySummaryEntity>>> getIncomeCategorySummary(
    DateTime start,
    DateTime end,
  );
  Future<Either<Failure, BalanceSummaryEntity>> getBalanceSummary(
    DateTime start,
    DateTime end,
  );
  Future<Either<Failure, List<DailyExpenseEntity>>> getDailyExpenses(
    DateTime start,
    DateTime end,
  );
}
