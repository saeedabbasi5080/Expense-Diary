import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';

abstract class CategoryRepository {
  Stream<List<CategoryEntity>> watchCategories();
  Future<Either<Failure, List<CategoryEntity>>> getCategories();
  Future<Either<Failure, CategoryEntity>> addCategory({
    required String name,
    required int colorValue,
    required String icon,
  });
  Future<Either<Failure, void>> deleteCategory(int id);
  Future<Either<Failure, CategoryEntity>> updateCategory({
    required int id,
    required String name,
    required int colorValue,
    required String icon,
  });
  Future<Either<Failure, CategoryEntity>> getCategoryById(int id);
}
