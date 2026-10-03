import 'package:flutter/material.dart';
import 'package:study_app/models/expense_category.dart';

/// 카테고리별 아이콘.
///
/// switch 식은 모든 카테고리를 다뤄야 컴파일된다.
/// → 카테고리를 추가하고 여기를 빠뜨리면 에디터가 바로 알려준다.
IconData categoryIcon(ExpenseCategory category) {
  return switch (category) {
    ExpenseCategory.food => Icons.restaurant,
    ExpenseCategory.cafe => Icons.local_cafe,
    ExpenseCategory.transport => Icons.directions_bus,
    ExpenseCategory.shopping => Icons.shopping_bag,
    ExpenseCategory.living => Icons.home,
    ExpenseCategory.culture => Icons.movie,
    ExpenseCategory.health => Icons.local_hospital,
    ExpenseCategory.etc => Icons.more_horiz,
  };
}
