import 'package:drift/drift.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/features/category/data/models/category_model.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/shared/database/database.dart';

class CategoryLocalDataSource {
  CategoryLocalDataSource(this._db);
  final AppDatabase _db;

  Stream<List<CategoryEntity>> watchCategories() =>
      _db.categoryDao.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());

  Stream<List<CategoryEntity>> watchCategoriesByType(String type) => _db
      .categoryDao
      .watchByType(type)
      .map((rows) => rows.map((r) => r.toEntity()).toList());

  Future<List<CategoryEntity>> getCategories() async {
    final rows = await _db.categoryDao.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  Future<CategoryEntity> addCategory({
    required String name,
    required int colorValue,
    required String icon,
    required String type,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.categoryDao.insertCategory(
      CategoriesCompanion.insert(
        name: name,
        color: colorValue,
        icon: Value(icon),
        type: Value(type),
        lastModified: now,
        createdAt: now,
      ),
    );
    final row = await _db.categoryDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Future<void> deleteCategory(int id) async {
    final cat = await _db.categoryDao.getById(id);
    if (cat == null) throw const CacheException();
    if (cat.isDefault) throw const CacheException('دسته پیش‌فرض قابل حذف نیست');

    final other = await _db.categoryDao.getOtherCategory(cat.type);
    if (other == null) throw const CacheException();

    if (cat.type == CategoryType.expense) {
      await _db.expenseDao.reassignCategory(id, other.id);
    } else {
      await _db.incomeDao.reassignCategory(id, other.id);
    }
    await _db.categoryDao.deleteCategory(id);
  }

  Future<CategoryEntity> getById(int id) async {
    final row = await _db.categoryDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }

  Future<CategoryEntity> updateCategory({
    required int id,
    required String name,
    required int colorValue,
    required String icon,
  }) async {
    final cat = await _db.categoryDao.getById(id);
    if (cat == null) throw const CacheException();
    if (cat.isDefault) throw const CacheException('دسته پیش‌فرض قابل ویرایش نیست');

    await _db.categoryDao.updateCategoryFields(
      id: id,
      name: name,
      color: colorValue,
      icon: icon,
    );
    final row = await _db.categoryDao.getById(id);
    if (row == null) throw const CacheException();
    return row.toEntity();
  }
}
