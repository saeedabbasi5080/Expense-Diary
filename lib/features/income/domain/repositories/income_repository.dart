import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/income/domain/entities/income_entity.dart';

abstract class IncomeRepository {
  Stream<List<IncomeEntity>> watchIncomes();
  Stream<List<IncomeEntity>> watchIncomesByDateRange(DateTime start, DateTime end);
  Stream<List<IncomeEntity>> watchIncomesByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  );
  Future<Either<Failure, List<IncomeEntity>>> getIncomes();
  Future<Either<Failure, IncomeEntity>> addIncome({
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  });
  Future<Either<Failure, IncomeEntity>> updateIncome({
    required int id,
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  });
  Future<Either<Failure, void>> deleteIncome(int id);
  Future<Either<Failure, IncomeEntity>> getIncomeById(int id);
}
