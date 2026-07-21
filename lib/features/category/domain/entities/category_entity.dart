import 'package:flutter/material.dart';

class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    required this.type,
    required this.isDefault,
    required this.isSynced,
    required this.lastModified,
    required this.createdAt,
  });

  final int id;
  final String name;
  final Color color;
  final String icon;
  final String type;
  final bool isDefault;
  final bool isSynced;
  final int lastModified;
  final int createdAt;
}
