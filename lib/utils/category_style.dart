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
    ExpenseCategory.fashion => Icons.checkroom,
    ExpenseCategory.goods => Icons.shopping_bag,
    ExpenseCategory.living => Icons.home,
    ExpenseCategory.culture => Icons.movie,
    ExpenseCategory.hobby => Icons.palette,
    ExpenseCategory.health => Icons.local_hospital,
    ExpenseCategory.savings => Icons.savings,
    ExpenseCategory.insurance => Icons.shield,
    ExpenseCategory.occasion => Icons.card_giftcard,
    ExpenseCategory.etc => Icons.more_horiz,
  };
}

/// 카테고리별 차트 색. 서로 구분되도록 색상환에서 떨어진 색을, 톤은 부드럽게 맞춘다.
Color categoryColor(ExpenseCategory category) {
  return switch (category) {
    ExpenseCategory.food => const Color(0xFFF2A65A),
    ExpenseCategory.cafe => const Color(0xFFB08968),
    ExpenseCategory.transport => const Color(0xFF5E9FB8),
    ExpenseCategory.fashion => const Color(0xFFE58FA6),
    ExpenseCategory.goods => const Color(0xFFE3C565),
    ExpenseCategory.living => const Color(0xFF81B29A),
    ExpenseCategory.culture => const Color(0xFF8D7CC4),
    ExpenseCategory.hobby => const Color(0xFFA7C957),
    ExpenseCategory.health => const Color(0xFFD96C6C),
    ExpenseCategory.savings => const Color(0xFF3E8E7E),
    ExpenseCategory.insurance => const Color(0xFF52677F),
    ExpenseCategory.occasion => const Color(0xFFC77DBB),
    ExpenseCategory.etc => const Color(0xFFA8A29E),
  };
}
