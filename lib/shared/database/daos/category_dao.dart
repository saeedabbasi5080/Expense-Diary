import 'package:drift/drift.dart';
import 'package:kharjam/shared/database/database.dart';
import 'package:kharjam/shared/database/tables/categories_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Stream<List<Category>> watchAll() =>
      (select(categories)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<List<Category>> getAll() =>
      (select(categories)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Future<Category?> getById(int id) =>
      (select(categories)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  Future<bool> updateCategory(CategoriesCompanion entry) =>
      update(categories).replace(entry);

  Future<int> deleteCategory(int id) =>
      (delete(categories)..where((t) => t.id.equals(id))).go();

  Future<void> updateCategoryFields({
    required int id,
    required String name,
    required int color,
    required String icon,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(categories)..where((t) => t.id.equals(id))).write(
      CategoriesCompanion(
        name: Value(name),
        color: Value(color),
        icon: Value(icon),
        lastModified: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<Category?> getOtherCategory() =>
      (select(categories)..where((t) => t.name.equals('سایر'))).getSingleOrNull();

  Future<void> seedDefaults() async {
    final count = await (select(categories)).get();
    if (count.isNotEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final defaults = [
      ('غذا', 0xFFE63946, '🍔'),
      ('حمل‌ونقل', 0xFF2A9DF4, '🚗'),
      ('خرید', 0xFF2EC4B6, '🛍'),
      ('قبوض', 0xFFFF9F1C, '🧾'),
      ('تفریح', 0xFF9B5DE5, '🎮'),
      ('سایر', 0xFF6C757D, '📦'),
    ];

    for (final (name, color, icon) in defaults) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          name: name,
          color: color,
          icon: Value(icon),
          isDefault: const Value(true),
          lastModified: now,
          createdAt: now,
        ),
      );
    }
  }
}
