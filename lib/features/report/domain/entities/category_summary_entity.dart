import 'package:kharjam/features/category/domain/entities/category_entity.dart';

class CategorySummaryEntity {
  const CategorySummaryEntity({
    required this.category,
    required this.amount,
  });

  final CategoryEntity category;
  final double amount;
}
