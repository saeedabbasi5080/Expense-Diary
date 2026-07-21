import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/core/usecases/usecase.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/category/domain/repositories/category_repository.dart';

class GetCategoriesUseCase implements UseCase<List<CategoryEntity>, NoParams> {
  GetCategoriesUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(NoParams params) =>
      _repository.getCategories();
}

class AddCategoryParams {
  const AddCategoryParams({
    required this.name,
    required this.colorValue,
    required this.icon,
    required this.type,
  });

  final String name;
  final int colorValue;
  final String icon;
  final String type;
}

class AddCategoryUseCase implements UseCase<CategoryEntity, AddCategoryParams> {
  AddCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, CategoryEntity>> call(AddCategoryParams params) =>
      _repository.addCategory(
        name: params.name,
        colorValue: params.colorValue,
        icon: params.icon,
        type: params.type,
      );
}

class DeleteCategoryUseCase implements UseCase<void, int> {
  DeleteCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, void>> call(int params) =>
      _repository.deleteCategory(params);
}

class UpdateCategoryParams {
  const UpdateCategoryParams({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.icon,
  });

  final int id;
  final String name;
  final int colorValue;
  final String icon;
}

class UpdateCategoryUseCase implements UseCase<CategoryEntity, UpdateCategoryParams> {
  UpdateCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, CategoryEntity>> call(UpdateCategoryParams params) =>
      _repository.updateCategory(
        id: params.id,
        name: params.name,
        colorValue: params.colorValue,
        icon: params.icon,
      );
}
