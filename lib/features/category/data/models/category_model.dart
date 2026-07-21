import 'package:flutter/material.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/shared/database/database.dart';

extension CategoryModelX on Category {
  CategoryEntity toEntity() => CategoryEntity(
        id: id,
        name: name,
        color: Color(color),
        icon: icon ?? '📦',
        type: type,
        isDefault: isDefault,
        isSynced: isSynced,
        lastModified: lastModified,
        createdAt: createdAt,
      );
}
