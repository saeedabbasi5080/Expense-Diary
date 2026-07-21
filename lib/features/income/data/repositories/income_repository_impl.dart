import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/income/data/datasources/income_local_datasource.dart';
import 'package:kharjam/features/income/domain/entities/income_entity.dart';
import 'package:kharjam/features/income/domain/repositories/income_repository.dart';

class IncomeRepositoryImpl implements IncomeRepository {
  IncomeRepositoryImpl(this._dataSource);
  final IncomeLocalDataSource _dataSource;

  @override
  Stream<List<IncomeEntity>> watchIncomes() => _dataSource.watchIncomes();

  @override
  Stream<List<IncomeEntity>> watchIncomesByDateRange(
    DateTime start,
    DateTime end,
  ) =>
      _dataSource.watchByDateRange(start, end);

  @override
  Stream<List<IncomeEntity>> watchIncomesByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  ) =>
      _dataSource.watchByDateRangeAndCategory(start, end, categoryId);

  @override
  Future<Either<Failure, List<IncomeEntity>>> getIncomes() async {
    try {
      return right(await _dataSource.getIncomes());
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, IncomeEntity>> addIncome({
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      return right(
        await _dataSource.addIncome(
          categoryId: categoryId,
          amount: amount,
          date: date,
          note: note,
        ),
      );
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, IncomeEntity>> updateIncome({
    required int id,
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      return right(
        await _dataSource.updateIncome(
          id: id,
          categoryId: categoryId,
          amount: amount,
          date: date,
          note: note,
        ),
      );
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteIncome(int id) async {
    try {
      await _dataSource.deleteIncome(id);
      return right(null);
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, IncomeEntity>> getIncomeById(int id) async {
    try {
      return right(await _dataSource.getById(id));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }
}
