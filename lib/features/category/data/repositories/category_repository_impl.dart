import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/category/data/datasources/category_local_datasource.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/category/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._dataSource);
  final CategoryLocalDataSource _dataSource;

  @override
  Stream<List<CategoryEntity>> watchCategories() => _dataSource.watchCategories();

  @override
  Stream<List<CategoryEntity>> watchCategoriesByType(String type) =>
      _dataSource.watchCategoriesByType(type);

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      return right(await _dataSource.getCategories());
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> addCategory({
    required String name,
    required int colorValue,
    required String icon,
    required String type,
  }) async {
    try {
      return right(await _dataSource.addCategory(
        name: name,
        colorValue: colorValue,
        icon: icon,
        type: type,
      ));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(int id) async {
    try {
      await _dataSource.deleteCategory(id);
      return right(null);
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory({
    required int id,
    required String name,
    required int colorValue,
    required String icon,
  }) async {
    try {
      return right(await _dataSource.updateCategory(
        id: id,
        name: name,
        colorValue: colorValue,
        icon: icon,
      ));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> getCategoryById(int id) async {
    try {
      return right(await _dataSource.getById(id));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }
}
