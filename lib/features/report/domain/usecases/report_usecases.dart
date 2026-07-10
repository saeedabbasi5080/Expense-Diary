import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/core/usecases/usecase.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/daily_expense_entity.dart';
import 'package:kharjam/features/report/domain/repositories/report_repository.dart';

class GetCategorySummaryUseCase
    implements UseCase<List<CategorySummaryEntity>, DateRangeParams> {
  GetCategorySummaryUseCase(this._repository);
  final ReportRepository _repository;

  @override
  Future<Either<Failure, List<CategorySummaryEntity>>> call(
    DateRangeParams params,
  ) =>
      _repository.getCategorySummary(params.start, params.end);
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
