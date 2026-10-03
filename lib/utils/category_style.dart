import 'package:flutter/material.dart';
import 'package:study_app/models/expense_category.dart';

// switch 식은 모든 카테고리를 다뤄야 컴파일된다.
// → 카테고리를 추가하고 여기를 빠뜨리면 에디터가 바로 알려준다.

/// 카테고리별 아이콘.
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

/// 카테고리별 차트 색. 서로 구분되도록 색상환에서 떨어진 색을 고른다.
Color categoryColor(ExpenseCategory category) {
  return switch (category) {
    ExpenseCategory.food => Colors.orange,
    ExpenseCategory.cafe => Colors.brown,
    ExpenseCategory.transport => Colors.blue,
    ExpenseCategory.shopping => Colors.pink,
    ExpenseCategory.living => Colors.teal,
    ExpenseCategory.culture => Colors.purple,
    ExpenseCategory.health => Colors.red,
    ExpenseCategory.etc => Colors.grey,
  };
}
