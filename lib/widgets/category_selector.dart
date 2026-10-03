import 'package:flutter/material.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/utils/category_style.dart';

/// 카테고리 선택 칩 묶음 (하나만 선택). 지출·정기 지출 입력 화면에서 함께 쓴다.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ExpenseCategory selected;
  final ValueChanged<ExpenseCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('카테고리', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in ExpenseCategory.values)
              ChoiceChip(
                avatar: Icon(categoryIcon(category), size: 18),
                label: Text(category.label),
                showCheckmark: false,
                selected: selected == category,
                onSelected: (_) => onChanged(category),
              ),
          ],
        ),
      ],
    );
  }
}
