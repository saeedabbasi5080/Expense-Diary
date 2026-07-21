import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/core/usecases/usecase.dart';
import 'package:kharjam/features/report/domain/entities/balance_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/daily_expense_entity.dart';
import 'package:kharjam/features/report/domain/repositories/report_repository.dart';

class GetExpenseCategorySummaryUseCase
    implements UseCase<List<CategorySummaryEntity>, DateRangeParams> {
  GetExpenseCategorySummaryUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Either<Failure, List<CategorySummaryEntity>>> call(
    DateRangeParams params,
  ) =>
      _repository.getExpenseCategorySummary(params.start, params.end);
}

class GetIncomeCategorySummaryUseCase
    implements UseCase<List<CategorySummaryEntity>, DateRangeParams> {
  GetIncomeCategorySummaryUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Either<Failure, List<CategorySummaryEntity>>> call(
    DateRangeParams params,
  ) =>
      _repository.getIncomeCategorySummary(params.start, params.end);
}

class GetBalanceSummaryUseCase
    implements UseCase<BalanceSummaryEntity, DateRangeParams> {
  GetBalanceSummaryUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Either<Failure, BalanceSummaryEntity>> call(DateRangeParams params) =>
      _repository.getBalanceSummary(params.start, params.end);
}

class GetDailyExpensesUseCase
    implements UseCase<List<DailyExpenseEntity>, DateRangeParams> {
  GetDailyExpensesUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Either<Failure, List<DailyExpenseEntity>>> call(
    DateRangeParams params,
  ) =>
      _repository.getDailyExpenses(params.start, params.end);
}

class DateRangeParams {
  const DateRangeParams({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}
