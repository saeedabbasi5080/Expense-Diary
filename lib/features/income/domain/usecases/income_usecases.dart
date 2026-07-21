import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/core/usecases/usecase.dart';
import 'package:kharjam/features/expense/domain/usecases/expense_usecases.dart';
import 'package:kharjam/features/income/domain/entities/income_entity.dart';
import 'package:kharjam/features/income/domain/repositories/income_repository.dart';

class GetIncomesUseCase implements UseCase<List<IncomeEntity>, NoParams> {
  GetIncomesUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, List<IncomeEntity>>> call(NoParams params) =>
      _repository.getIncomes();
}

class AddIncomeParams {
  const AddIncomeParams({
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
  });

  final int categoryId;
  final double amount;
  final DateTime date;
  final String? note;
}

class AddIncomeUseCase implements UseCase<IncomeEntity, AddIncomeParams> {
  AddIncomeUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, IncomeEntity>> call(AddIncomeParams params) =>
      _repository.addIncome(
        categoryId: params.categoryId,
        amount: params.amount,
        date: params.date,
        note: params.note,
      );
}

class UpdateIncomeParams {
  const UpdateIncomeParams({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
  });

  final int id;
  final int categoryId;
  final double amount;
  final DateTime date;
  final String? note;
}

class UpdateIncomeUseCase implements UseCase<IncomeEntity, UpdateIncomeParams> {
  UpdateIncomeUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, IncomeEntity>> call(UpdateIncomeParams params) =>
      _repository.updateIncome(
        id: params.id,
        categoryId: params.categoryId,
        amount: params.amount,
        date: params.date,
        note: params.note,
      );
}

class DeleteIncomeUseCase implements UseCase<void, int> {
  DeleteIncomeUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, void>> call(int params) =>
      _repository.deleteIncome(params);
}

class GetIncomeByIdUseCase implements UseCase<IncomeEntity, int> {
  GetIncomeByIdUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, IncomeEntity>> call(int params) =>
      _repository.getIncomeById(params);
}

class GetIncomesByDateRangeUseCase
    implements UseCase<List<IncomeEntity>, DateRangeParams> {
  GetIncomesByDateRangeUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, List<IncomeEntity>>> call(DateRangeParams params) async {
    final result = await _repository.getIncomes();
    return result.map(
      (items) => items
          .where(
            (e) =>
                !e.date.isBefore(params.start) && !e.date.isAfter(params.end),
          )
          .toList(),
    );
  }
}

class GetIncomesByCategoryAndDateRangeUseCase
    implements UseCase<List<IncomeEntity>, CategoryDateRangeParams> {
  GetIncomesByCategoryAndDateRangeUseCase(this._repository);
  final IncomeRepository _repository;

  @override
  Future<Either<Failure, List<IncomeEntity>>> call(
    CategoryDateRangeParams params,
  ) async {
    final result = await _repository.getIncomes();
    return result.map(
      (items) => items
          .where(
            (e) =>
                e.categoryId == params.categoryId &&
                !e.date.isBefore(params.start) &&
                !e.date.isAfter(params.end),
          )
          .toList(),
    );
  }
}
